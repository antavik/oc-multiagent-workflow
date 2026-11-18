#!/usr/bin/env bash
# Sync this workflow into the opencode config dir.
#   agents/*.md, commands/*.md, skills/<name>/, multi-agent-workflow.md -> docs/
#   AGENTS.md: replace block between <!-- Multi-agent-begin/end --> with the
#   fenced ```markdown blocks from agents-system-prompt.md (append if markers absent).
# Only files shipped by this repo are touched; other agents/skills stay as is.
#
# Usage: ./install-opencode.sh [-n|--dry-run] [-d|--dest DIR]
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${HOME}/.config/opencode"
DRY=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    -n|--dry-run) DRY=1 ;;
    -d|--dest) DEST="${2:?--dest needs a directory}"; shift ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "unknown arg: $1" >&2; exit 1 ;;
  esac
  shift
done

BEGIN='<!-- Multi-agent-begin -->'
END='<!-- Multi-agent-end -->'

[[ -f "$SRC/multi-agent-workflow.md" ]] || { echo "error: run from a complete repo checkout" >&2; exit 1; }

run() { if ((DRY)); then echo "[dry] $*"; else "$@"; fi; }

# --- agents, commands, docs -------------------------------------------------
run mkdir -p "$DEST/agents" "$DEST/commands" "$DEST/skills" "$DEST/docs"

for f in "$SRC"/agents/*.md; do
  run cp -v "$f" "$DEST/agents/"
done
for f in "$SRC"/commands/*.md; do
  run cp -v "$f" "$DEST/commands/"
done
run cp -v "$SRC/multi-agent-workflow.md" "$DEST/docs/multi-agent-workflow.md"

# --- skills (replace each shipped skill dir; removes stale files) -----------
for d in "$SRC"/skills/*/; do
  name="$(basename "$d")"
  run rm -rf "$DEST/skills/$name"
  run cp -Rv "$d" "$DEST/skills/$name"
done

# --- AGENTS.md patch --------------------------------------------------------
PROMPT="$SRC/agents-system-prompt.md"
AGENTS="$DEST/AGENTS.md"

# Body = contents of every ```markdown fenced block, blank line between blocks.
body="$(awk '
  /^```markdown[[:space:]]*$/ { inblk=1; if (n++) print ""; next }
  /^```[[:space:]]*$/         { inblk=0; next }
  inblk                       { print }
' "$PROMPT")"

if [[ -z "$body" ]]; then
  echo "error: no \`\`\`markdown blocks found in $PROMPT" >&2
  exit 1
fi

block="$BEGIN"$'\n'"$body"$'\n'"$END"

[[ -f "$AGENTS" ]] || { ((DRY)) && AGENTS=/dev/null || : > "$AGENTS"; }

has_begin=0; has_end=0
grep -qF "$BEGIN" "$AGENTS" && has_begin=1
grep -qF "$END" "$AGENTS" && has_end=1
if ((has_begin != has_end)); then
  echo "error: $AGENTS has only one of the Multi-agent markers; fix it by hand" >&2
  exit 1
fi

new="$(mktemp)"
trap 'rm -f "$new"' EXIT

if ((has_begin)); then
  BLOCK="$block" awk -v b="$BEGIN" -v e="$END" '
    index($0, b) { print ENVIRON["BLOCK"]; skip=1; next }
    skip && index($0, e) { skip=0; next }
    !skip { print }
  ' "$AGENTS" > "$new"
else
  { cat "$AGENTS"; [[ -s "$AGENTS" ]] && echo; echo "$block"; } > "$new"
fi

if cmp -s "$AGENTS" "$new"; then
  echo "AGENTS.md: already up to date"
elif ((DRY)); then
  echo "[dry] AGENTS.md would change:"
  diff "$AGENTS" "$new" || true
else
  cp "$AGENTS" "$AGENTS.bak"
  cat "$new" > "$AGENTS"   # keeps original file mode
  echo "AGENTS.md: patched (backup: $AGENTS.bak)"
fi
