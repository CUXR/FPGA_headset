#!/usr/bin/env bash

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    echo "Run: source env/login.sh" >&2
    exit 1
fi

PROJECT_ENV_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJ_BASE="$(cd -- "$PROJECT_ENV_DIR/.." && pwd)"
export PROJ_BASE

source "$PROJ_BASE/verif/verification.sh" || return 1

renderer() {
    bash "$PROJ_BASE/python/renderer/manage.sh" "$@"
}

unset PROJECT_ENV_DIR
echo "  'renderer' command created. Run 'renderer help' for usage."
echo "Project environment ready."
