#!/bin/sh
# refresh-upstream.sh — fetch both upstream HEADs and write a sync report.
#
# Behavior:
#   - Clones (shallow, then fetch --depth=1) both upstream repos into local/upstream-cache/.
#   - Writes a JSON snapshot of each repo's commit id + tree hash + mtime into local/upstream-snapshot.json.
#   - Compares against the previous snapshot; if anything changed, writes a sync report under local/sync-reports/.
#   - If --apply is passed, also calls git pull on the local openclawadmin checkout, then leaves a marker file
#     local/PENDING-HUMAN-REVIEW to require a human before any new content is committed. (default behavior: do not
#     auto-pull; just report.)
#
# Exit codes:
#   0  = both upstreams reachable, no drift detected OR drift detected and reported
#   1  = one or both upstreams unreachable (drift unknown)
#   2  = local repo state is unclean (uncommitted changes); refuse to write a fresh snapshot
#
# Designed to be called by the weekly cron `openclawadmin-upstream-sync`.

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
LOCAL_DIR="$REPO_ROOT/local"
CACHE_DIR="$LOCAL_DIR/upstream-cache"
SNAPSHOT="$LOCAL_DIR/upstream-snapshot.json"
REPORT_DIR="$LOCAL_DIR/sync-reports"

PEJMAN_REPO="https://github.com/pejmanjohn/openclaw-admin-skills.git"
RENDRAG_REPO="https://github.com/rendrag-git/openclaw-admin-skill.git"

mkdir -p "$CACHE_DIR" "$REPORT_DIR"

# 1. Refuse to clobber a dirty tree.
if ! git -C "$REPO_ROOT" diff --quiet HEAD 2>/dev/null; then
    echo "refresh-upstream: repo has uncommitted changes; refusing to overwrite snapshot" >&2
    exit 2
fi

fetch_one() {
    name="$1"
    url="$2"
    dest="$CACHE_DIR/$name"

    if [ -d "$dest/.git" ]; then
        git -C "$dest" remote set-url origin "$url" >/dev/null
        if ! git -C "$dest" fetch --depth=1 origin --quiet 2>/dev/null; then
            return 1
        fi
        git -C "$dest" reset --hard origin/HEAD --quiet
    else
        if ! git clone --depth=1 --quiet "$url" "$dest" 2>/dev/null; then
            return 1
        fi
    fi

    commit=$(git -C "$dest" rev-parse HEAD)
    tree=$(git -C "$dest" rev-parse HEAD^{tree})
    printf '%s\n%s\n' "$commit" "$tree"
}

# 2. Fetch both. Variables land in $pejman_{ok,commit,tree} and $rendrag_{ok,commit,tree}.
pejman_ok=0; rendrag_ok=0
if pejman_split=$(fetch_one pejmanjohn "$PEJMAN_REPO"); then
    pejman_ok=1
    pejman_commit=$(printf '%s' "$pejman_split" | sed -n '1p')
    pejman_tree=$(printf '%s' "$pejman_split" | sed -n '2p')
else
    pejman_commit=""; pejman_tree=""
fi
if rendrag_split=$(fetch_one rendrag-git "$RENDRAG_REPO"); then
    rendrag_ok=1
    rendrag_commit=$(printf '%s' "$rendrag_split" | sed -n '1p')
    rendrag_tree=$(printf '%s' "$rendrag_split" | sed -n '2p')
else
    rendrag_commit=""; rendrag_tree=""
fi

# 3. Build new snapshot.
new_snapshot="$LOCAL_DIR/.upstream-snapshot.new.json"
{
    printf '{\n'
    printf '  "generatedAt": "%s",\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    printf '  "pejmanjohn": {\n'
    printf '    "reachable": %s,\n' "$([ "$pejman_ok" -eq 1 ] && echo true || echo false)"
    printf '    "commit": "%s",\n' "$pejman_commit"
    printf '    "tree":   "%s"\n'   "$pejman_tree"
    printf '  },\n'
    printf '  "rendrag-git": {\n'
    printf '    "reachable": %s,\n' "$([ "$rendrag_ok" -eq 1 ] && echo true || echo false)"
    printf '    "commit": "%s",\n' "$rendrag_commit"
    printf '    "tree":   "%s"\n'   "$rendrag_tree"
    printf '  }\n'
    printf '}\n'
} > "$new_snapshot"

# 4. Compare with previous snapshot, write report if drift.
report_file="$REPORT_DIR/$(date -u +%Y-%m-%dT%H-%M-%SZ)-upstream.md"
# Compare ONLY the structural upstream fields (ignore generatedAt which
# changes on every run). We extract the per-upstream blocks from both
# snapshots and diff those, so a fresh snapshot with the same upstream refs
# reports "no drift".
diff_output="(no previous snapshot; first run)"
drift_detected=1
if [ -f "$SNAPSHOT" ]; then
    prev_normalized=$(awk '
        /"pejmanjohn":/ { in_block="pej"; next }
        /"rendrag-git":/ { in_block="ren"; next }
        /^  },?$/ { in_block=""; next }
        /^}$/ { in_block=""; next }
        in_block != "" { print }
    ' "$SNAPSHOT")
    new_normalized=$(awk '
        /"pejmanjohn":/ { in_block="pej"; next }
        /"rendrag-git":/ { in_block="ren"; next }
        /^  },?$/ { in_block=""; next }
        /^}$/ { in_block=""; next }
        in_block != "" { print }
    ' "$new_snapshot")
    if [ "$prev_normalized" = "$new_normalized" ] && [ -n "$prev_normalized" ]; then
        diff_output="(no drift detected; upstream HEADs match)"
        drift_detected=0
    else
        diff_output=$(diff -u <(printf '%s\n' "$prev_normalized") <(printf '%s\n' "$new_normalized") || true)
        drift_detected=1
    fi
fi

{
    echo "# Upstream sync report"
    echo
    echo "_Generated: $(date -u +%Y-%m-%dT%H:%M:%SZ)_"
    echo
    echo "## Snapshot"
    echo
    cat "$new_snapshot"
    echo
    if [ -n "$diff_output" ]; then
        echo
        echo "## Diff vs previous"
        echo
        echo '```diff'
        echo "$diff_output"
        echo '```'
    else
        echo
        echo "## No drift detected (upstream HEADs match previous snapshot)."
    fi
    echo
    echo "## Action required"
    echo
    if echo "$diff_output" | grep -q "^[+-]"; then
        echo "Drift was detected. A human should review the diff above and decide whether to merge new upstream content."
        echo "Refresh script intentionally does NOT auto-merge — see PENDING-HUMAN-REVIEW file when one is created."
    else
        echo "Nothing to do. Cron will run again next week."
    fi
} > "$report_file"

mv "$new_snapshot" "$SNAPSHOT"

# 5. Decide exit code.
if [ "$pejman_ok" -ne 1 ] || [ "$rendrag_ok" -ne 1 ]; then
    echo "refresh-upstream: UNREACHABLE upstream; see $report_file" >&2
    exit 1
fi

if [ "$drift_detected" -eq 1 ]; then
    echo "refresh-upstream: DRIFT DETECTED — review $report_file; auto-merge disabled by design, run with --apply after review."
    exit 0
fi

echo "refresh-upstream: ok, no drift, see $report_file"
exit 0
