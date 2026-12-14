#!/usr/bin/env bash
# Install this workflow into Claude Code (~/.claude). Originals in this repo are
# never modified; installed texts get OpenCode notation translated by
# claude/translate.sed (`@make` -> `make`, `linear_*` -> `mcp__linear__*`, ...):
#   agents/*.md   -> agents/<name>.md : Claude Code frontmatter (claude/agents/<name>.yaml
#                    + name + original description) + original body
#   commands/*.md -> commands/<name>.md : same, with claude/commands/<name>.yaml
#   skills/<name>/ -> skills/<name>/ (SKILL.md translated)
#   multi-agent-workflow.md -> docs/
#   CLAUDE.md: replace block between <!-- Multi-agent-begin/end --> with the
#   fenced ```markdown blocks from agents-system-prompt.md and
#   claude/CLAUDE-system-prompt.md (append if markers absent).
# Only files shipped by this repo are touched; other agents/skills stay as is.
# Model choices survive reinstalls: `model:` and `effort:` already present in an
# installed agent/command file are kept and override the overlay's values. The
# overlay only seeds them on first install, or always with --reset-models.
#
# Usage: ./install-claude.sh [-n|--dry-run] [-d|--dest DIR] [--reset-models]
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${HOME}/.claude"
DRY=0
RESET_MODELS=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    -n|--dry-run) DRY=1 ;;
    -d|--dest) DEST="${2:?--dest needs a directory}"; shift ;;
    --reset-models) RESET_MODELS=1 ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    *) echo "unknown arg: $1" >&2; exit 1 ;;
  esac
  shift
done

BEGIN='<!-- Multi-agent-begin -->'
END='<!-- Multi-agent-end -->'
OVERLAY="$SRC/claude"

[[ -f "$SRC/multi-agent-workflow.md" && -d "$OVERLAY" ]] || { echo "error: run from a complete repo checkout" >&2; exit 1; }

run() { if ((DRY)); then echo "[dry] $*"; else "$@"; fi; }

# OpenCode -> Claude Code notation (stdin -> stdout).
translate() { sed -E -f "$OVERLAY/translate.sed"; }

# Write stdin to $1 (mode 644), or just report it in dry-run mode.
write() {
  local tmp; tmp="$(mktemp)"; cat > "$tmp"
  if ((DRY)); then echo "[dry] write $1"; rm -f "$tmp"; else chmod 644 "$tmp"; mv "$tmp" "$1"; echo "wrote $1"; fi
}

# Original frontmatter `description:` line (verbatim).
fm_description() { awk '/^---[[:space:]]*$/{c++; next} c==1 && /^description:/{print; exit}' "$1"; }

# Original body: everything after the closing frontmatter `---` (verbatim).
fm_body() { awk 'c>=2{print; next} /^---[[:space:]]*$/{c++}' "$1"; }

# Overlay without comment lines.
overlay() { grep -v '^[[:space:]]*#' "$1"; }

# Top-level `model:` / `effort:` lines of an already-installed file (user's choices
# to keep). Empty when the file is new or --reset-models is given.
installed_choices() {
  if ((RESET_MODELS)) || [[ ! -f "$1" ]]; then return 0; fi
  awk '/^---[[:space:]]*$/{c++; if (c==2) exit; next} c==1 && /^(model|effort):/' "$1"
}

# Build a Claude Code file: frontmatter (name? + description + kept choices +
# overlay minus the keys kept) + original body.
build() { # $1=original $2=overlay $3=output $4=with_name(1|0)
  local kept keys=''
  kept="$(installed_choices "$3")"
  if [[ -n "$kept" ]]; then
    keys="$(cut -d: -f1 <<<"$kept" | paste -sd'|' -)"
    echo "keep $(basename "$3"): $(paste -sd' ' - <<<"$kept")"
  fi
  {
    echo '---'
    if ((${4})); then echo "name: $(basename "$1" .md)"; fi
    fm_description "$1" | translate
    if [[ -n "$kept" ]]; then echo "$kept"; fi
    if [[ -f "$2" ]]; then
      if [[ -n "$keys" ]]; then overlay "$2" | grep -vE "^(${keys})[[:space:]]*:" || true
      else overlay "$2" || true; fi
    fi
    echo '---'
    fm_body "$1" | translate
  } | write "$3"
}

run mkdir -p "$DEST/agents" "$DEST/commands" "$DEST/skills" "$DEST/docs"

# --- agents, commands, docs -------------------------------------------------
for f in "$SRC"/agents/*.md; do
  name="$(basename "$f" .md)"
  build "$f" "$OVERLAY/agents/$name.yaml" "$DEST/agents/$name.md" 1
done
for f in "$SRC"/commands/*.md; do
  name="$(basename "$f" .md)"
  build "$f" "$OVERLAY/commands/$name.yaml" "$DEST/commands/$name.md" 0
done
translate < "$SRC/multi-agent-workflow.md" | write "$DEST/docs/multi-agent-workflow.md"

# --- skills (replace each shipped skill dir; removes stale files) -----------
for d in "$SRC"/skills/*/; do
  name="$(basename "$d")"
  run rm -rf "$DEST/skills/$name"
  run cp -R "$d" "$DEST/skills/$name"
  translate < "$d/SKILL.md" | write "$DEST/skills/$name/SKILL.md"
done

# --- CLAUDE.md patch --------------------------------------------------------
MEMORY="$DEST/CLAUDE.md"

# Body = contents of every ```markdown fenced block, blank line between blocks.
blocks() { awk '
  /^```markdown[[:space:]]*$/ { inblk=1; if (n++) print ""; next }
  /^```[[:space:]]*$/         { inblk=0; next }
  inblk                       { print }
' "$1"; }

body="$(blocks "$SRC/agents-system-prompt.md" | translate)"
[[ -n "$body" ]] || { echo "error: no \`\`\`markdown blocks found in $SRC/agents-system-prompt.md" >&2; exit 1; }
body+=$'\n\n'"$(blocks "$OVERLAY/CLAUDE-system-prompt.md")"

block="$BEGIN"$'\n'"$body"$'\n'"$END"

existed=0; [[ -f "$MEMORY" ]] && existed=1
((existed)) || { ((DRY)) && MEMORY=/dev/null || : > "$MEMORY"; }

has_begin=0; has_end=0
grep -qF "$BEGIN" "$MEMORY" && has_begin=1
grep -qF "$END" "$MEMORY" && has_end=1
if ((has_begin != has_end)); then
  echo "error: $MEMORY has only one of the Multi-agent markers; fix it by hand" >&2
  exit 1
fi

new="$(mktemp)"
trap 'rm -f "$new"' EXIT

if ((has_begin)); then
  BLOCK="$block" awk -v b="$BEGIN" -v e="$END" '
    index($0, b) { print ENVIRON["BLOCK"]; skip=1; next }
    skip && index($0, e) { skip=0; next }
    !skip { print }
  ' "$MEMORY" > "$new"
else
  { cat "$MEMORY"; [[ -s "$MEMORY" ]] && echo; echo "$block"; } > "$new"
fi

if cmp -s "$MEMORY" "$new"; then
  echo "CLAUDE.md: already up to date"
elif ((DRY)); then
  echo "[dry] CLAUDE.md would change:"
  diff "$MEMORY" "$new" || true
else
  ((existed)) && cp "$MEMORY" "$MEMORY.bak"
  cat "$new" > "$MEMORY"   # keeps original file mode
  echo "CLAUDE.md: patched$( ((existed)) && echo " (backup: $MEMORY.bak)")"
fi

echo
echo "Next: merge claude/settings.example.json into $DEST/settings.json (global safety rails),"
echo "then restart Claude Code. Run /workflow from the bare repo root."
