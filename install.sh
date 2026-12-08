#!/usr/bin/env bash
set -euo pipefail

# slurm-j installer
# Usage:
#   ./install.sh [--prefix DIR] [--name CMD]
#   curl -fsSL https://raw.githubusercontent.com/<owner>/slurm-j/main/install.sh | bash

PREFIX="${HOME}/.local/bin"
CMD_NAME="j"
REPO_RAW_URL="${SLURM_J_RAW_URL:-}"

usage() {
    cat <<EOF
Usage: install.sh [OPTIONS]

Options:
  --prefix DIR   Installation directory (default: ~/.local/bin)
  --name CMD     Command name (default: j)
  -h, --help     Show this help message
EOF
}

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
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: python3 (>= 3.6) is required but not found in PATH." >&2
    exit 1
fi

mkdir -p "$PREFIX"
TARGET="${PREFIX}/${CMD_NAME}"

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [[ -n "$SCRIPT_DIR" && -f "${SCRIPT_DIR}/bin/j" ]]; then
    cp "${SCRIPT_DIR}/bin/j" "$TARGET"
elif [[ -n "$REPO_RAW_URL" ]]; then
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "${REPO_RAW_URL%/}/bin/j" -o "$TARGET"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$TARGET" "${REPO_RAW_URL%/}/bin/j"
    else
        echo "Error: neither curl nor wget is available." >&2
        exit 1
    fi
else
    echo "Error: run ./install.sh from a cloned repository or set SLURM_J_RAW_URL." >&2
    exit 1
fi

chmod +x "$TARGET"
echo "Installed ${CMD_NAME} -> ${TARGET}"

# Check PATH
case ":${PATH}:" in
    *":${PREFIX}:"*) ;;
    *)
        echo ""
        echo "Note: ${PREFIX} is not currently in your PATH."
        echo "Add this line to your ~/.bashrc or ~/.zshrc:"
        echo "  export PATH=\"${PREFIX}:\$PATH\""
        ;;
esac

# Check for conflicting shell alias in ~/.bashrc / ~/.zshrc
for rc in "${HOME}/.bashrc" "${HOME}/.zshrc"; do
    if [[ -f "$rc" ]] && grep -Eq "^[[:space:]]*alias[[:space:]]+${CMD_NAME}=" "$rc"; then
        echo ""
        echo "Warning: found an existing 'alias ${CMD_NAME}=...' in ${rc}."
        echo "Shell aliases take precedence over executables in PATH."
        echo "Remove that alias and run 'unalias ${CMD_NAME}' in your current shell."
    fi
done

echo ""
echo "Done! Run '${CMD_NAME}' to view your Slurm jobs, or '${CMD_NAME} --help' for options."
