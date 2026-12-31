#!/usr/bin/env bash
# Tests for hooks/*.sh, fed the neutral JSON the wrappers produce.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

_neutral() { # <tool> <file> <cwd>
  jq -cn --arg t "$1" --arg f "$2" --arg c "$3" \
    '{event:"after-tool-use", tool:$t, args:{file_path:$f}, cwd:$c, framework:"claude-code", platform_dir:".claude", dispatcher_name:"CLAUDE.md"}'
}

test_validate_frontmatter_blocks_unclosed_frontmatter() {
  local v rc=0 out; v="$(mktemp -d)"; mkdir -p "$v/Garden"
  printf -- '---\ntype: reference\nsummary: x\n# Note\n' > "$v/Garden/Note.md"
  out="$(_neutral Write "$v/Garden/Note.md" "$v" | bash "$ROOT/hooks/validate-frontmatter.sh" 2>&1 >/dev/null)"; local code=$?
  [[ $code -eq 2 ]] || { echo "expected exit 2, got $code"; rc=1; }
  [[ "$out" == *"closing"* ]] || { echo "no error on stderr: $out"; rc=1; }
  rm -rf "$v"; return $rc
}

test_validate_frontmatter_warns_on_missing_summary() {
  local v rc=0 err out; v="$(mktemp -d)"; mkdir -p "$v/Garden"
  printf -- '---\ntype: reference\n---\n# Note\n' > "$v/Garden/Note.md"
  out="$(_neutral Edit "$v/Garden/Note.md" "$v" | bash "$ROOT/hooks/validate-frontmatter.sh" 2>"$v/err")"; local code=$?
  err="$(cat "$v/err")"
  [[ $code -eq 0 ]] || { echo "expected exit 0, got $code"; rc=1; }
  [[ "$err" == *"summary"* ]] || { echo "no warning on stderr: $err"; rc=1; }
  echo "$out" | jq -e '.hookSpecificOutput.additionalContext | test("summary")' >/dev/null || { echo "no additionalContext: $out"; rc=1; }
  rm -rf "$v"; return $rc
}

test_validate_frontmatter_is_quiet_for_good_notes_and_plumbing() {
  local v rc=0 out; v="$(mktemp -d)"; mkdir -p "$v/Garden" "$v/Inbox" "$v/.claude/agents"
  printf -- '---\ntype: reference\nsummary: "A note: with a quoted colon."\n---\n# Note\n' > "$v/Garden/Note.md"
  printf -- '---\ntype: capture\nstatus: unsorted\n---\n## x\n' > "$v/Inbox/2026-11-21-1414 X.md"
  printf -- '---\nname: x\n' > "$v/.claude/agents/x.md"
  for f in "$v/Garden/Note.md" "$v/Inbox/2026-11-21-1414 X.md" "$v/.claude/agents/x.md"; do
    out="$(_neutral Write "$f" "$v" | bash "$ROOT/hooks/validate-frontmatter.sh" 2>&1)" || { echo "non-zero exit for $f"; rc=1; }
    [[ -z "$out" ]] || { echo "unexpected output for $f: $out"; rc=1; }
  done
  rm -rf "$v"; return $rc
}

test_protect_system_files_blocks_generated_files_with_a_pointer_to_source() {
  local rc=0 err
  err="$(_neutral Edit "/v/.claude/agents/sorter.md" "/v" | bash "$ROOT/hooks/protect-system-files.sh" 2>&1 >/dev/null)"; local code=$?
  [[ $code -eq 2 ]] || { echo "expected exit 2, got $code"; rc=1; }
  [[ "$err" == *"minions/agents/sorter.md"* ]] || { echo "message does not point to the source: $err"; rc=1; }
  _neutral Edit "/v/.claude/agents/my-custom.md" "/v" | bash "$ROOT/hooks/protect-system-files.sh" >/dev/null 2>&1 || { echo "custom agent blocked"; rc=1; }
  _neutral Edit "/v/minions/agents/sorter.md" "/v" | bash "$ROOT/hooks/protect-system-files.sh" >/dev/null 2>&1 || { echo "source edit blocked"; rc=1; }
  return $rc
}

test_built_wrappers_run_end_to_end() {
  command -v jq >/dev/null || { echo "jq missing, skipping"; return 0; }
  local d v rc=0; d="$(mktemp -d)"; v="$(mktemp -d)"
  ( source "$ROOT/adapters/lib.sh"; source "$ROOT/adapters/claude-code/adapter.sh"; adapter_translate_hooks "$ROOT/hooks" "$d" ) || { echo "translate failed"; rc=1; }
  grep -q $'\r' "$d"/.claude/hooks/*.sh && { echo "CR in generated hook scripts"; rc=1; }
  mkdir -p "$v/Garden"; printf -- '---\ntype: reference\n---\n# T\n' > "$v/Garden/T.md"
  local out code
  out="$(jq -cn --arg f "$v/Garden/T.md" --arg c "$v" '{tool_name:"Write", tool_input:{file_path:$f}, cwd:$c}' | bash "$d/.claude/hooks/validate-frontmatter-wrapper.sh" 2>/dev/null)"; code=$?
  [[ $code -eq 0 ]] || { echo "validate wrapper exit $code"; rc=1; }
  [[ "$out" == *additionalContext* ]] || { echo "validate wrapper gave no additionalContext: $out"; rc=1; }
  jq -cn --arg f "$v/.claude/skills/x/SKILL.md" --arg c "$v" '{tool_name:"Edit", tool_input:{file_path:$f}, cwd:$c}' | bash "$d/.claude/hooks/protect-system-files-wrapper.sh" >/dev/null 2>&1; code=$?
  [[ $code -eq 2 ]] || { echo "protect wrapper exit $code, expected 2"; rc=1; }
  rm -rf "$d" "$v"; return $rc
}
