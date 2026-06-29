#!/bin/sh
# install.sh — install every skill in this repo for all three runtimes at once.
# Default: Claude (~/.claude/skills), Codex (~/.codex/skills), OpenClaw (~/.openclaw/skills).
# Override with --claude-dest / --codex-dest / --openclaw-dest.

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)

CLAUDE_DEST="${HOME}/.claude/skills"
CODEX_DEST="${CODEX_HOME:-$HOME/.codex}/skills"
OPENCLAW_DEST="${OPENCLAW_SKILLS_DIR:-$HOME/.openclaw/skills"

while [ "$#" -gt 0 ]; do
    case "$1" in
        --claude-dest) shift; [ "$#" -gt 0 ] || { echo "missing value"; exit 2; }; CLAUDE_DEST="$1" ;;
        --codex-dest) shift; [ "$#" -gt 0 ] || { echo "missing value"; exit 2; }; CODEX_DEST="$1" ;;
        --openclaw-dest) shift; [ "$#" -gt 0 ] || { echo "missing value"; exit 2; }; OPENCLAW_DEST="$1" ;;
        -h|--help)
            cat <<EOF
Usage: $0 [--claude-dest DIR] [--codex-dest DIR] [--openclaw-dest DIR]
EOF
            exit 0 ;;
        *) echo "Unknown arg: $1" >&2; exit 2 ;;
    esac
    shift
done

"$(dirname "$0")/install-claude-skill.sh"  --dest "$CLAUDE_DEST"
"$(dirname "$0")/install-codex-skill.sh"   --dest "$CODEX_DEST"
"$(dirname "$0")/install-openclaw-skill.sh" --dest "$OPENCLAW_DEST"
