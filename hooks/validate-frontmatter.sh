#!/usr/bin/env bash
# =============================================================================
# Hook: Validate Frontmatter (after Write or Edit on a .md file)
# =============================================================================
# Errors (frontmatter Obsidian cannot parse) exit 2 with the message on stderr,
# so the model sees it and fixes the note.
# Warnings (a note without `type`, or without `summary` where one is expected)
# exit 0 with the message on stderr; on Claude Code the same message is also
# returned as additionalContext on stdout, which is how a PostToolUse hook
# reaches the model when it exits 0.
# Toolkit and config files (the platform dir, minions/, CLAUDE.md, AGENTS.md)
# are not notes and are skipped.
# =============================================================================

INPUT=$(cat)
PLATFORM_DIR=$(echo "$INPUT" | jq -r '.platform_dir // ".claude"' 2>/dev/null)
FRAMEWORK=$(echo "$INPUT" | jq -r '.framework // ""' 2>/dev/null)
FILE=$(echo "$INPUT" | jq -r '.args.file_path // ""' 2>/dev/null)
CWD=$(echo "$INPUT" | jq -r '.cwd // ""' 2>/dev/null)

[[ -z "$FILE" ]] && exit 0
[[ "$FILE" == *.md ]] || exit 0
[[ -f "$FILE" ]] || exit 0

REL="$FILE"
[[ -n "$CWD" && "$FILE" == "$CWD/"* ]] && REL="${FILE#"$CWD"/}"
NAME=$(basename "$FILE")

# ── Plumbing: not notes ─────────────────────────────────────────────────────
case "$REL" in
  "$PLATFORM_DIR"/*|*/"$PLATFORM_DIR"/*|minions/*|*/minions/*|.obsidian/*|.git/*|_to_delete/*) exit 0 ;;
  CLAUDE.md|CLAUDE_ORIGINAL*.md|AGENTS.md|README.md) exit 0 ;;
esac

err() { echo "Frontmatter error in $REL: $1" >&2; exit 2; }

# ── Errors: frontmatter that will not parse ─────────────────────────────────
FM=""
FIRST_LINE=$(head -1 "$FILE" | tr -d '\r')
if [[ "$FIRST_LINE" == "---" ]]; then
  CLOSE=$(awk 'NR > 1 { sub(/\r$/, "") } NR > 1 && /^---$/ { print NR; exit }' "$FILE")
  [[ -n "$CLOSE" ]] || err "no closing '---' line, so Obsidian will not read any property."
  FM=$(sed -n "2,$((CLOSE - 1))p" "$FILE" | tr -d '\r')

  if printf '%s\n' "$FM" | grep -q "$(printf '\t')"; then
    err "tabs in the frontmatter; YAML indents with spaces. Lines: $(printf '%s\n' "$FM" | grep -n "$(printf '\t')" | head -3 | tr '\n' ' ')"
  fi

  # An unquoted value that itself contains ": " breaks YAML (title: Part 1: Intro).
  BAD=$(printf '%s\n' "$FM" | grep -nE "^[A-Za-z0-9_-]+: [^\"'[{|>].*: " | head -3 | tr '\n' ' ')
  [[ -z "$BAD" ]] || err "a value contains ': ' and is not quoted; wrap it in double quotes. Lines: $BAD"
fi

# ── Warnings: the recall properties ─────────────────────────────────────────
# Folder names come from Meta/vault-map.md when it exists.
role() {
  local v=""
  [[ -n "$CWD" && -f "$CWD/Meta/vault-map.md" ]] && \
    v=$(awk -v k="$1" '/^---/ { n++; next } n == 1 && $1 == k":" { print $2; exit }' "$CWD/Meta/vault-map.md" | tr -d '\r"')
  echo "${v:-$2}"
}
INBOX=$(role inbox Inbox); DAILY=$(role daily Daily); META=$(role meta Meta)

has() { printf '%s\n' "$FM" | grep -qE "^$1:[[:space:]]*[^[:space:]]"; }

MISSING=""
has type || MISSING="type"
case "$REL" in
  "$INBOX"/*|"$DAILY"/*|"$META"/*|Clippings/*|Journal/*|_index.md|*/_index.md) ;;
  *) has summary || MISSING="${MISSING:+$MISSING and }summary" ;;
esac

if [[ -n "$MISSING" ]]; then
  MSG="Note $REL has no $MISSING property. Add it (see Properties in Meta/vault-rules.md)."
  echo "Warning: $MSG" >&2
  if [[ "$FRAMEWORK" == "claude-code" ]]; then
    jq -cn --arg m "$MSG" '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $m}}'
  fi
fi
exit 0
