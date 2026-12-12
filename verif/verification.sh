#!/usr/bin/env bash
# Source from Bash. Parameters belong in each module's testbench.

echo "Setting up Verification commands..."

VERIF_BASE="${PROJ_BASE}/verif"

_verif_modules() {
  local file directory
  for file in "$VERIF_BASE"/*/filelist.f; do
    [[ -f "$file" ]] || continue
    directory="${file%/filelist.f}"
    printf '%s\n' "${directory##*/}"
  done
}

_verif_cases() {
  awk '
    { gsub(/^[ \t]+|[ \t]+$/, "") }
    $0 != "" && $0 !~ /^#/ { print }
  ' "$VERIF_BASE/$1/cases.list"
}

# Returns 0 for a listing, 1 for a normal invocation, 2 for an invalid module.
_verif_list() {
  if [[ $# -eq 1 && "$1" == --list ]]; then
    _verif_modules
    return 0
  fi

  if [[ -z "${1:-}" || ! -f "$VERIF_BASE/$1/filelist.f" ]]; then
    echo "Specify a module; use --list to list modules." >&2
    return 2
  fi

  if [[ $# -eq 2 && "$2" == --list ]]; then
    _verif_cases "$1"
    return $?
  fi

  return 1
}

_verif_compile() {
  local module="$1" directory="$2"
  iverilog -g2012 -Wall -s "tb_$module" \
    -o "$directory/test.vvp" -f "verif/$module/filelist.f" \
    > "$directory/compile.log" 2>&1
  local result=$?
  if (( result != 0 )); then
    cat "$directory/compile.log"
  fi
  return "$result"
}

lint() (
  _verif_list "$@"
  local result=$?
  (( result == 1 )) || return "$result"

  if [[ $# -ne 1 ]]; then
    echo "Usage: lint <module> | lint [module] --list" >&2
    return 2
  fi

  if ! command -v verilator >/dev/null 2>&1; then
    echo "lint requires Verilator; install it and ensure it is on PATH." >&2
    return 127
  fi

  cd "$PROJ_BASE" || return 1
  local directory="$PROJ_BASE/sim/$1/lint"
  mkdir -p "$directory" || return 1
  # Verilator includes source excerpts, line/column numbers, and carets.
  # Check the complete testbench; --timing supports its clock and task delays.
  verilator --lint-only --timing -Wall -Wno-fatal --error-limit 0 \
    --top-module "tb_$1" -f "verif/$1/filelist.f" \
    > "$directory/compile.log" 2>&1
  result=$?
  cat "$directory/compile.log"
  (( result == 0 )) || return "$result"
  echo "Lint passed: $1"
)

echo "  'lint' command created."

sim() (
  _verif_list "$@"
  local result=$?
  (( result == 1 )) || return "$result"

  if [[ $# -lt 2 || $# -gt 4 ]]; then
    echo "Usage: sim <module> <case> [seed] [--waves] | sim [module] --list" >&2
    return 2
  fi

  local module="$1" name="$2" seed=1 waves=0 seed_set=0 argument
  local -a wave_args=()
  shift 2
  for argument in "$@"; do
    if [[ "$argument" == --waves && "$waves" == 0 ]]; then
      waves=1
    elif [[ "$argument" =~ ^[0-9]+$ && "$seed_set" == 0 ]]; then
      seed="$argument"
      seed_set=1
    else
      echo "Usage: sim <module> <case> [seed] [--waves] | sim [module] --list" >&2
      return 2
    fi
  done

  if [[ ! "$seed" =~ ^[0-9]+$ ]] || (( seed > 2147483647 )); then
    echo "Seed must be an integer from 0 to 2147483647." >&2
    return 2
  fi

  local found directory
  found=$(awk -v name="$name" '
    { gsub(/^[ \t]+|[ \t]+$/, "") }
    $0 == name && $0 !~ /^#/ { print "yes"; exit }
  ' "$VERIF_BASE/$module/cases.list")

  if [[ -z "$found" ]]; then
    echo "Unknown case: $name. Use sim $module --list." >&2
    return 2
  fi

  directory="$PROJ_BASE/sim/$module/$name/seed_$seed"
  cd "$PROJ_BASE" || return 1
  mkdir -p "$directory" || return 1
  _verif_compile "$module" "$directory" || return $?

  if (( waves )); then
    wave_args=("+WAVES=$directory/waves.vcd")
  fi

  vvp -N "$directory/test.vvp" "+TEST=$name" "+SEED=$seed" "${wave_args[@]}" \
    > "$directory/simulation.log" 2>&1
  result=$?
  cat "$directory/simulation.log"
  echo "Logs: $directory"
  if (( waves )); then
    echo "Waves: $directory/waves.vcd"
  fi
  return "$result"
)

echo "  'sim' command created."

regress() (
  local usage="Usage: regress <module|all> | regress [module] --list | regress help"
  if [[ $# -eq 1 && ( "$1" == help || "$1" == --help || "$1" == -h ) ]]; then
    echo "$usage"
    return 0
  fi

  if [[ $# -eq 1 && "$1" == --list ]]; then
    _verif_modules
    return $?
  fi

  if [[ $# -lt 1 || $# -gt 2 || ( $# -eq 2 && ( "$1" == all || "$2" != --list ) ) ]]; then
    echo "$usage" >&2
    return 2
  fi

  if [[ "$1" != all && ! -f "$VERIF_BASE/$1/filelist.f" ]]; then
    echo "Unknown module: $1. Use regress --list to list modules." >&2
    echo "$usage" >&2
    return 2
  fi

  if [[ $# -eq 2 ]]; then
    _verif_cases "$1"
    return $?
  fi

  if [[ "${1:-}" == all ]]; then
    local module modules_total=0 modules_failed=0
    while IFS= read -r module; do
      [[ -z "$module" ]] && continue
      modules_total=$((modules_total + 1))
      echo "Running regression: $module"
      if regress "$module"; then
        echo "PASS: $module"
      else
        modules_failed=$((modules_failed + 1))
        echo "FAIL: $module"
      fi
    done < <(_verif_modules)

    echo "All regressions: $((modules_total - modules_failed)) modules passed, $modules_failed modules failed"
    (( modules_total > 0 && modules_failed == 0 ))
    return $?
  fi

  local name total=0 failed=0
  while IFS= read -r name; do
    [[ -z "$name" ]] && continue
    total=$((total + 1))
    sim "$1" "$name" 1 || failed=$((failed + 1))
  done < <(_verif_cases "$1")

  echo "Regression: $((total - failed)) passed, $failed failed"
  (( total > 0 && failed == 0 ))
)

echo "  'regress' command created."

clean() (
  _verif_list "$@"
  local result=$?
  (( result == 1 )) || return "$result"

  if [[ $# -ne 1 ]]; then
    echo "Usage: clean <module> | clean --list" >&2
    return 2
  fi

  rm -rf "$PROJ_BASE/sim/$1"
  echo "Cleaned: $1"
)

clean_all() (
  rm -rf "$PROJ_BASE/sim"
  echo "Cleaned all simulation directories."
)

echo "  'clean' and 'clean_all' commands created."
