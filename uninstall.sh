#!/usr/bin/env bash
set -euo pipefail

PREFIX="${HOME}/.local/bin"
CMD_NAME="j"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --prefix)
            PREFIX="$2"
            shift 2
            ;;
        --name)
            CMD_NAME="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: uninstall.sh [--prefix DIR] [--name CMD]"
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 2
            ;;
    esac
done

TARGET="${PREFIX}/${CMD_NAME}"
if [[ -f "$TARGET" ]]; then
    rm -f "$TARGET"
    echo "Removed ${TARGET}"
else
    echo "Nothing to remove at ${TARGET}"
fi
