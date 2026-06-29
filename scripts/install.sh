#!/bin/sh
# install.sh — install every skill in this repo for all three runtimes at once.
# Defaults to ~/.claude/skills, ~/.codex/skills, ~/.openclaw/skills.
# Override with --claude-dest DIR / --codex-dest DIR / --openclaw-dest DIR.

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

CLAUDE_DEST="$HOME/.claude/skills"
CODEX_DEST="${CODEX_HOME:-$HOME/.codex}/skills"
OPENCLAW_DEST="${OPENCLAW_SKILLS_DIR:-$HOME/.openclaw}/skills"

print_help() {
    echo "Usage: $0 [--claude-dest DIR] [--codex-dest DIR] [--openclaw-dest DIR]"
}

while [ $# -gt 0 ]; do
    case "$1" in
        --claude-dest)
            shift
            [ $# -gt 0 ] || { echo "missing value for --claude-dest" >&2; exit 2; }
            CLAUDE_DEST="$1"
            ;;
        --codex-dest)
            shift
            [ $# -gt 0 ] || { echo "missing value for --codex-dest" >&2; exit 2; }
            CODEX_DEST="$1"
            ;;
        --openclaw-dest)
            shift
            [ $# -gt 0 ] || { echo "missing value for --openclaw-dest" >&2; exit 2; }
            OPENCLAW_DEST="$1"
            ;;
        -h|--help)
            print_help
            exit 0
            ;;
        *)
            echo "Unknown arg: $1" >&2
            print_help >&2
            exit 2
            ;;
    esac
    shift
done

"$SCRIPT_DIR/install-claude-skill.sh"   --dest "$CLAUDE_DEST"
"$SCRIPT_DIR/install-codex-skill.sh"    --dest "$CODEX_DEST"
"$SCRIPT_DIR/install-openclaw-skill.sh" --dest "$OPENCLAW_DEST"
