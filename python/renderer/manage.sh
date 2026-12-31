#!/usr/bin/env bash
set -euo pipefail

renderer_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd -- "$renderer_dir"

case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) renderer_python="$renderer_dir/.venv/Scripts/python.exe" ;;
    *) renderer_python="$renderer_dir/.venv/bin/python" ;;
esac

usage() {
    cat <<'EOF'
Usage: renderer <command>

  setup              Create .venv and install the renderer and test dependencies
  test [arguments]   Run pytest; arguments are relative to python/renderer
  render             Write output/cornell_wireframe.png
  python [arguments] Run the renderer environment's Python
  help               Show this help

Requires Python 3.12 or newer. To select a specific interpreter:
  RENDERER_PYTHON=/path/to/python renderer setup
EOF
}

supported_python() {
    "$@" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 12) else 1)' >/dev/null 2>&1
}

select_python() {
    renderer_bootstrap=()
    if [[ -n "${RENDERER_PYTHON:-}" ]]; then
        renderer_bootstrap=("$RENDERER_PYTHON")
        if ! supported_python "${renderer_bootstrap[@]}"; then
            echo "RENDERER_PYTHON must name an executable running Python 3.12 or newer." >&2
            return 1
        fi
        return
    fi

    case "$(uname -s)" in
        MINGW*|MSYS*|CYGWIN*)
            if command -v py >/dev/null 2>&1; then
                for renderer_version in -3.12 -3; do
                    if supported_python py "$renderer_version"; then
                        renderer_bootstrap=(py "$renderer_version")
                        return
                    fi
                done
            fi
            ;;
    esac

    for renderer_candidate in python3.12 python3 python; do
        if command -v "$renderer_candidate" >/dev/null 2>&1 && supported_python "$renderer_candidate"; then
            renderer_bootstrap=("$renderer_candidate")
            return
        fi
    done

    echo "Python 3.12 or newer was not found. Install it, or set RENDERER_PYTHON to its executable." >&2
    return 1
}

require_environment() {
    if [[ ! -x "$renderer_python" ]]; then
        echo "Renderer environment not found for this OS. Run 'renderer setup'." >&2
        return 1
    fi
    if ! supported_python "$renderer_python"; then
        echo "Renderer environment is unavailable or uses Python older than 3.12." >&2
        echo "Recreate python/renderer/.venv with a supported interpreter." >&2
        return 1
    fi
}

renderer_command="${1:-help}"
if (( $# > 0 )); then shift; fi

case "$renderer_command" in
    setup)
        if (( $# > 0 )); then usage >&2; exit 2; fi
        if [[ ! -d .venv ]]; then
            select_python
            "${renderer_bootstrap[@]}" -m venv .venv
        fi
        require_environment
        "$renderer_python" -m pip install -e '.[test]'
        echo "Renderer environment ready. Run 'renderer test' or 'renderer render'."
        ;;
    test)
        require_environment
        "$renderer_python" -m pytest "$@"
        ;;
    render)
        if (( $# > 0 )); then usage >&2; exit 2; fi
        require_environment
        "$renderer_python" -m render_cornell
        ;;
    python)
        require_environment
        "$renderer_python" "$@"
        ;;
    help|-h|--help)
        usage
        ;;
    *)
        usage >&2
        exit 2
        ;;
esac
