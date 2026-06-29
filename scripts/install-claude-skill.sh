#!/bin/sh
# install-claude-skill.sh — symlink every skill in this repo into ~/.claude/skills/
# Layout: each skill is a top-level folder with SKILL.md.
# Usage: install-claude-skill.sh [--dest DIR]

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
DEST_DIR="${HOME}/.claude/skills"

usage() {
    echo "Usage: $0 [--dest DIR]"
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dest)
            shift
            if [ "$#" -eq 0 ]; then
                echo "Missing value for --dest" >&2
                exit 2
            fi
            DEST_DIR="$1"
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown arg: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
    shift
done

mkdir -p "$DEST_DIR"

installed=0
# Each subfolder directly under repo root that contains SKILL.md is a skill.
for skill_src in "$REPO_ROOT"/*/; do
    [ -f "$skill_src/SKILL.md" ] || continue
    skill_name=$(basename "$skill_src")
    target="$DEST_DIR/$skill_name"

    skill_src_clean="${skill_src%/}"
    if [ -L "$target" ] && [ "$(readlink "$target")" = "$skill_src_clean" ]; then
        echo "Already installed: $skill_name"
        installed=$((installed + 1))
        continue
    fi

    if [ -e "$target" ] || [ -L "$target" ]; then
        echo "Skipping $skill_name: $target already exists (not our symlink)" >&2
        continue
    fi

    ln -s "$skill_src_clean" "$target"
    echo "Installed $skill_name at $target"
    installed=$((installed + 1))
done

echo "Done. $installed skill(s) installed for Claude Code."
echo "Restart Claude Code to pick up new skills."
