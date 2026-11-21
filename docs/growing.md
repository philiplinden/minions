# Growing minions

minions starts small on purpose. This file is how it grows.

## Adding something new

- Say **"create a new agent"**. The `/create-agent` skill interviews you, writes `agents/<name>.md` and its registry row, and reinstalls. It also lists, edits and removes custom agents.
- For a skill (a conversational flow like `/braindump`), copy `skills/inbox-triage/SKILL.md` as a starting point, add a row to the skill table in `DISPATCHER.md`, and rebuild with `bash scripts/updateme.sh --yes`. Keep it short and in English; point to `Meta/vault-rules.md` instead of restating rules.
- Vault conventions (note shapes, folders, naming) belong in the vault's `Meta/vault-rules.md`, not in this repo.
- Run `bash tests/run.sh` before committing. It checks that the dispatcher and registry match what exists, and that an install and an update leave vault-owned files alone.

## Things that were removed and can come back

The upstream capabilities below exist in the fork's git history at the `pre-prune` tag (`git checkout pre-prune -- <path>`, then fix vault paths and add the agent or skill to `DISPATCHER.md` and `references/agents-registry.md`). The 2026-11-21 overhaul removals are in the vault's history as of that date.

| Capability | Paths | Notes |
|------------|-------|-------|
| Connector agent (link passes, orphans, "what's related") | `agents/connector.md` | Removed 2026-11-21. "What's related to X" moved to the seeker; orphans of synthesis notes are a librarian check. Link passes conflicted with the vault's link rules. |
| `/vault-audit`, `/defrag`, `/deep-clean`, `/tag-garden` | `skills/<name>` | Replaced 2026-11-21 by `/tidy` (`quick` and `full`). Old log relocation and alias gardening were not carried over. |
| `/manage-agent` | `skills/manage-agent` | Folded into `/create-agent` 2026-11-21. |
| Orchestration and agent template references | `references/agent-orchestration.md`, `references/agents.md`, `references/agent-template.md` | Collapsed into `DISPATCHER.md` (Orchestration) and `/create-agent` 2026-11-21. |
| Audio and transcript processing | `agents/transcriber.md`, `skills/transcribe` | Meeting and lecture transcripts. |
| Email triage to notes | `skills/email-triage` | Needs postman changes too. Hey-specific parts removed. |
| Meeting prep, weekly agenda, deadline radar | `skills/meeting-prep`, `skills/weekly-agenda`, `skills/deadline-radar` | Built on postman. |
| Contact sync | `skills/contact-sync` | Needs an `apple-contacts` MCP. |
| Hey mail support | `orchestra/hey-*`, `orchestra/tracker-*`, Hey sections of the old postman | Dropped. |
| Other platforms | other adapters under `adapters/` | Dropped. Claude Code only. |
| Desktop notification hook | `hooks/notify.*` | Dropped. |
| Original postman (nine modes, Hey) | `agents/postman.md` at `pre-prune` | Replaced with a thin gws agent. |

## Ideas not built yet

A Griply specialist (planning-tool agent with its own scope) was discussed as a direction for custom agents. Start with `/create-agent` once you know what it should own.
