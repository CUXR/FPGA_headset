#!/usr/bin/env bash
set -euo pipefail

debug_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd -- "$debug_dir"

case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) debug_python="$debug_dir/.venv/Scripts/python.exe" ;;
    *) debug_python="$debug_dir/.venv/bin/python" ;;
esac

usage() {
    cat <<'EOF'
Usage: debug <command>

  setup              Create .venv and install the debug and test dependencies
  test [arguments]   Run pytest; arguments are relative to python/debug
  python [arguments] Run the debug environment's Python
      read  ->       debug python -m headset_debug --port [port] read [reg]
      write ->       debug python -m headset_debug --port [port] write [reg] [value]
      help  ->       debug python -m headset_debug --help
  ports              List available serial ports
  help               Show this help

Requires Python 3.12 or newer. To select a specific interpreter:
  DEBUG_PYTHON=/path/to/python debug setup
EOF
}

supported_python() {
    "$@" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 12) else 1)' >/dev/null 2>&1
}

select_python() {
    debug_bootstrap=()
    if [[ -n "${DEBUG_PYTHON:-}" ]]; then
        debug_bootstrap=("$DEBUG_PYTHON")
        if ! supported_python "${debug_bootstrap[@]}"; then
            echo "DEBUG_PYTHON must name an executable running Python 3.12 or newer." >&2
            return 1
        fi
        return
    fi

    case "$(uname -s)" in
        MINGW*|MSYS*|CYGWIN*)
            if command -v py >/dev/null 2>&1; then
                for debug_version in -3.12 -3; do
                    if supported_python py "$debug_version"; then
                        debug_bootstrap=(py "$debug_version")
                        return
                    fi
                done
            fi
            ;;
    esac

    for debug_candidate in python3.12 python3 python; do
        if command -v "$debug_candidate" >/dev/null 2>&1 && supported_python "$debug_candidate"; then
            debug_bootstrap=("$debug_candidate")
            return
        fi
    done

    echo "Python 3.12 or newer was not found. Install it, or set DEBUG_PYTHON to its executable." >&2
    return 1
}

require_environment() {
    if [[ ! -x "$debug_python" ]]; then
        echo "Debug environment not found for this OS. Run 'debug setup'." >&2
        return 1
    fi
    if ! supported_python "$debug_python"; then
        echo "Debug environment is unavailable or uses Python older than 3.12." >&2
        echo "Recreate python/debug/.venv with a supported interpreter." >&2
        return 1
    fi
}

debug_command="${1:-help}"
if (( $# > 0 )); then shift; fi

case "$debug_command" in
    setup)
        if (( $# > 0 )); then usage >&2; exit 2; fi
        if [[ ! -d .venv ]]; then
            select_python
            "${debug_bootstrap[@]}" -m venv .venv
        fi
        require_environment
        "$debug_python" -m pip install -e '.[test]'
        echo "Debug environment ready. Run 'debug test'."
        ;;
    test)
        require_environment
        "$debug_python" -m pytest "$@"
        ;;
    python)
        require_environment
        "$debug_python" "$@"
        ;;
    ports)
        require_environment
        "$debug_python" -m serial.tools.list_ports -v
        ;;
    help|-h|--help)
        usage
        ;;
    *)
        usage >&2
        exit 2
        ;;
esac
