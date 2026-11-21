#!/usr/bin/env bash
# Consistency tests for the repo itself: what exists must match what the
# dispatcher, registry and docs say exists. Run through tests/run.sh.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

_agents() { for f in "$ROOT"/agents/*.md; do basename "$f" .md; done; }
_skills() { for d in "$ROOT"/skills/*/; do [[ -f "${d}SKILL.md" ]] && basename "$d"; done; }

test_registry_has_a_row_for_every_agent_and_nothing_else() {
  local reg="$ROOT/references/agents-registry.md" rc=0 a
  for a in $(_agents); do
    grep -q "^| $a |" "$reg" || { echo "registry missing agent: $a"; rc=1; }
  done
  # every row inside the core table (before the custom markers) must have a file
  local rows; rows="$(awk '/^\| [a-z-]+ \|/ && !/^\| Name/ {print $2}' "$reg")"
  for a in $rows; do
    [[ -f "$ROOT/agents/$a.md" ]] || { echo "registry lists agent with no file: $a"; rc=1; }
  done
  return $rc
}

test_dispatcher_mentions_every_skill_and_agent() {
  local d="$ROOT/DISPATCHER.md" rc=0 x
  for x in $(_skills); do grep -q "\`/$x\`" "$d" || { echo "dispatcher missing skill: /$x"; rc=1; }; done
  for x in $(_agents); do grep -qi "\*\*$x\*\*" "$d" || { echo "dispatcher missing agent: $x"; rc=1; }; done
  return $rc
}

test_every_skill_and_agent_has_name_matching_its_path() {
  local rc=0 x n
  for x in $(_agents); do n="$(awk '/^name:/{print $2; exit}' "$ROOT/agents/$x.md" | tr -d '\r')"; [[ "$n" == "$x" ]] || { echo "agent $x has name: $n"; rc=1; }; done
  for x in $(_skills); do n="$(awk '/^name:/{print $2; exit}' "$ROOT/skills/$x/SKILL.md" | tr -d '\r')"; [[ "$n" == "$x" ]] || { echo "skill $x has name: $n"; rc=1; }; done
  return $rc
}

test_no_references_to_removed_things_in_live_files() {
  local rc=0 hits
  hits="$(grep -rnEi '\btranscriber\b|\bhey (cli|\.com)\b|\{\{(areas|projects|resources|meetings|moc|templates)\}\}|\b0[0-7]-(Inbox|Projects|Areas|Resources|Archive|People|Meetings|Daily)\b|codex|gemini|opencode|connector (agent|\(links\))|\*\*connector\*\*|/(vault-audit|defrag|deep-clean|tag-garden|manage-agent)\b|agent-orchestration|agent-template|references/agents\.md|client-setup|wins where they conflict|rule (8|10)\b' \
    "$ROOT/agents" "$ROOT/skills" "$ROOT/references" "$ROOT/DISPATCHER.md" "$ROOT/hooks" "$ROOT/orchestra" "$ROOT/vault" 2>/dev/null || true)"
  [[ -z "$hits" ]] || { echo "stale references:"; echo "$hits" | head -20; rc=1; }
  return $rc
}

test_only_known_vault_tokens_are_used() {
  local ok="inbox daily threads commitments people archive meta" t rc=0
  for t in $(grep -rhoE '\{\{(inbox|daily|threads|commitments|people|archive|meta|[a-z]+)\}\}' "$ROOT/agents" "$ROOT/skills" "$ROOT/references" | sort -u | tr -d '{}'); do
    case " $ok date ISO " in *" $t "*) ;; *) echo "unknown lowercase token {{$t}}"; rc=1;; esac
  done
  return $rc
}

test_install_into_a_temp_vault_produces_expected_layout() {
  command -v jq >/dev/null || { echo "jq missing, skipping"; return 0; }
  local v; v="$(mktemp -d)"
  bash "$ROOT/scripts/launchme.sh" --target "$v" >/dev/null 2>&1 || { echo "launchme failed"; rm -rf "$v"; return 1; }
  local rc=0 x
  for x in $(_agents); do [[ -f "$v/.claude/agents/$x.md" ]] || { echo "missing agent $x"; rc=1; }; done
  for x in $(_skills); do [[ -f "$v/.claude/skills/$x/SKILL.md" ]] || { echo "missing skill $x"; rc=1; }; done
  for x in CLAUDE.md AGENTS.md Meta/protocol.md .claude/settings.json .claude/references/note-rules.md .claude/references/vault-model.md Meta/scripts/vault-stats; do
    [[ -e "$v/$x" ]] || { echo "missing $x"; rc=1; }
  done
  # second run (update) must not fail
  bash "$ROOT/scripts/updateme.sh" --target "$v" <<< "c" >/dev/null 2>&1 || { echo "updateme failed"; rc=1; }
  rm -rf "$v"
  return $rc
}

test_regression_snapshot_matches_build() {
  bash "$ROOT/tests/regression/run.sh" >/dev/null 2>&1 || { echo "snapshot differs; run tests/regression/take-snapshot.sh if intended"; return 1; }
}

test_dispatcher_starts_onboarding_on_an_unset_up_vault() {
  grep -q '^## First session' "$ROOT/DISPATCHER.md" || { echo "dispatcher has no First session section"; return 1; }
  sed -n '/^## First session/,/^## What exists/p' "$ROOT/DISPATCHER.md" | grep -q '/onboarding' || { echo "First session does not invoke /onboarding"; return 1; }
}

# Copies the repo (without .git/dist) into a throwaway vault as <vault>/minions.
_stage_vault() {
  local v; v="$(mktemp -d)"
  mkdir -p "$v/minions"
  (cd "$ROOT" && tar --exclude=.git --exclude=dist -cf - .) | (cd "$v/minions" && tar -xf -)
  echo "$v"
}

test_yes_flag_installs_and_updates_without_a_terminal() {
  command -v jq >/dev/null || { echo "jq missing, skipping"; return 0; }
  local v rc=0; v="$(_stage_vault)"
  mkdir -p "$v/.obsidian"
  bash "$v/minions/scripts/launchme.sh" --yes </dev/null >/dev/null 2>&1 || { echo "launchme --yes failed"; rc=1; }
  [[ -f "$v/CLAUDE.md" && -f "$v/.claude/agents/sorter.md" ]] || { echo "install missing files"; rc=1; }
  # second run is an existing install: must continue without a prompt
  bash "$v/minions/scripts/launchme.sh" --yes </dev/null >/dev/null 2>&1 || { echo "re-run with --yes failed"; rc=1; }
  bash "$v/minions/scripts/updateme.sh" --yes </dev/null >/dev/null 2>&1 || { echo "updateme --yes failed"; rc=1; }
  rm -rf "$v"
  return $rc
}

test_yes_flag_refuses_a_folder_that_is_not_a_vault() {
  command -v jq >/dev/null || { echo "jq missing, skipping"; return 0; }
  local v rc=0; v="$(_stage_vault)"
  if bash "$v/minions/scripts/launchme.sh" --yes </dev/null >/dev/null 2>&1; then echo "installed into a folder with no .obsidian"; rc=1; fi
  [[ ! -e "$v/CLAUDE.md" ]] || { echo "wrote CLAUDE.md anyway"; rc=1; }
  rm -rf "$v"
  return $rc
}

test_without_yes_and_without_input_the_installer_stops() {
  command -v jq >/dev/null || { echo "jq missing, skipping"; return 0; }
  local v rc=0; v="$(_stage_vault)"
  mkdir -p "$v/.obsidian"
  if bash "$v/minions/scripts/launchme.sh" </dev/null >/dev/null 2>&1; then echo "installed with no input and no --yes"; rc=1; fi
  [[ ! -e "$v/CLAUDE.md" ]] || { echo "wrote CLAUDE.md anyway"; rc=1; }
  rm -rf "$v"
  return $rc
}

test_update_leaves_vault_owned_files_alone() {
  command -v jq >/dev/null || { echo "jq missing, skipping"; return 0; }
  local v rc=0; v="$(mktemp -d)"
  bash "$ROOT/scripts/launchme.sh" --target "$v" <<< "c" >/dev/null 2>&1 || { echo "launchme failed"; rm -rf "$v"; return 1; }
  echo "local protocol" > "$v/Meta/protocol.md"
  echo "local agents" > "$v/AGENTS.md"
  echo "# hand edit" >> "$v/CLAUDE.md"
  local before; before="$(cksum < "$v/CLAUDE.md")"
  rm -f "$v/.mcp.json"
  bash "$ROOT/scripts/updateme.sh" --yes --target "$v" </dev/null >/dev/null 2>&1 || { echo "updateme failed"; rc=1; }
  [[ "$(cat "$v/Meta/protocol.md")" == "local protocol" ]] || { echo "protocol.md overwritten"; rc=1; }
  [[ "$(cat "$v/AGENTS.md")" == "local agents" ]] || { echo "AGENTS.md overwritten"; rc=1; }
  [[ "$(cksum < "$v/CLAUDE.md")" == "$before" ]] || { echo "hand-edited CLAUDE.md overwritten"; rc=1; }
  [[ -f "$v/.claude/CLAUDE.md.new" ]] || { echo "no .claude/CLAUDE.md.new for the edited dispatcher"; rc=1; }
  ls "$v"/CLAUDE_ORIGINAL*.md >/dev/null 2>&1 && { echo "CLAUDE_ORIGINAL written at the vault root"; rc=1; }
  [[ ! -e "$v/.mcp.json" ]] || { echo "updateme created .mcp.json"; rc=1; }
  rm -rf "$v"
  return $rc
}

test_update_replaces_an_unedited_dispatcher() {
  command -v jq >/dev/null || { echo "jq missing, skipping"; return 0; }
  local v rc=0; v="$(mktemp -d)"
  bash "$ROOT/scripts/launchme.sh" --target "$v" <<< "c" >/dev/null 2>&1 || { echo "launchme failed"; rm -rf "$v"; return 1; }
  # simulate an older generated dispatcher that was never edited by hand
  echo "old generated dispatcher" > "$v/CLAUDE.md"
  sed -i.bak "/^\[dispatcher\]/,/^$/{s/^[0-9][0-9]*$/$(cksum < "$v/CLAUDE.md" | awk '{print $1}')/;}" "$v/.claude/.mbifc-manifest" && rm -f "$v/.claude/.mbifc-manifest.bak"
  bash "$ROOT/scripts/updateme.sh" --yes --target "$v" </dev/null >/dev/null 2>&1 || { echo "updateme failed"; rc=1; }
  grep -q '^# ROUTING RULES' "$v/CLAUDE.md" || { echo "unedited CLAUDE.md was not updated"; rc=1; }
  [[ ! -e "$v/.claude/CLAUDE.md.new" ]] || { echo "left a .new file for an unedited dispatcher"; rc=1; }
  rm -rf "$v"
  return $rc
}

test_update_retires_removed_skills() {
  command -v jq >/dev/null || { echo "jq missing, skipping"; return 0; }
  local v rc=0; v="$(mktemp -d)"
  bash "$ROOT/scripts/launchme.sh" --target "$v" <<< "c" >/dev/null 2>&1 || { echo "launchme failed"; rm -rf "$v"; return 1; }
  mkdir -p "$v/.claude/skills/old-skill" && echo "---" > "$v/.claude/skills/old-skill/SKILL.md"
  sed -i.bak 's/^\[skills\]$/[skills]\nold-skill/' "$v/.claude/.mbifc-manifest" && rm -f "$v/.claude/.mbifc-manifest.bak"
  bash "$ROOT/scripts/updateme.sh" --yes --target "$v" </dev/null >/dev/null 2>&1 || { echo "updateme failed"; rc=1; }
  [[ ! -e "$v/.claude/skills/old-skill" ]] || { echo "removed skill still installed"; rc=1; }
  [[ -f "$v/.claude/deprecated/skills/old-skill/SKILL.md" ]] || { echo "removed skill not moved to deprecated/"; rc=1; }
  rm -rf "$v"
  return $rc
}
