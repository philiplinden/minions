# minions

A small Claude Code setup for an Obsidian vault. You dictate or type; Claude files it into long-running threads, commitments and people, and keeps a dated log. Tasks stay in your task manager.

It is a personal fork of [gnekt/My-Brain-Is-Full-Crew](https://github.com/gnekt/My-Brain-Is-Full-Crew), pruned down and reshaped. It is not tied to home or work; the pattern fits either, and it starts minimal and grows with use. The agent/skill/dispatcher machinery and the installer come from upstream (MIT, see `LICENSE`). The note rules are adapted from [eugeniughelbur/obsidian-second-brain](https://github.com/eugeniughelbur/obsidian-second-brain/blob/main/AI-FIRST.md).

Status: first pass. The structure is in place; the pieces have not had long use.

## The idea

Keeping a note system tidy takes time that busy weeks don't have, and the system then falls apart. Here the user only talks (the chef); Claude tends the garden: filing, linking, archiving, tidying, so that a later lookup finds the current answer quickly.

Three things to know:

- **Flat vault.** Seven folders: `Inbox`, `Daily`, `Threads`, `Commitments`, `People`, `Archive`, `Meta`. No PARA tree, no maps of content, no template folder.
- **Rules for notes.** What the user said is marked as stated and Claude's reading as inferred. Unknowns are `TBD`. Logs are append-only. Each thread has a "current state" with an as-of date. See [`references/note-rules.md`](references/note-rules.md).
- **Tasks live in your planning tools** (a daily planner like Sunsama, a longer-range tracker, Linear; whatever the profile names). Notes reference them. Claude lists task candidates and creates them only after confirmation.
- **No boundaries by default.** Onboarding asks if you want any (topics or systems to keep out); the default is none, and you can add them later.

## Use

| Say | What happens |
|-----|--------------|
| `/braindump` | Dictate. Claude captures, files notes automatically, lists task candidates, asks before sending anything to the task manager. |
| "save this" | The scribe writes a capture to `Inbox/`. |
| "sort the inbox" / `/inbox-triage` | Files captures into daily notes, threads, commitments, people. |
| "what's the status of the vendor renewal?" | The seeker answers from the thread note and says how old the status is. |
| "check the vault" / `/vault-audit` | Broken links, stale threads, overdue commitments, duplicates. |
| `/defrag`, `/deep-clean`, `/tag-garden` | Keep the vault findable: archive done work, relocate old logs, merge duplicates, clean tags, add aliases for your own words. |
| "connect the notes" | The connector adds missing links and finds orphans. |
| "initialize the vault" | Short setup, then an optional interview. |
| "create a new agent" | Adds a custom agent. |

Agents: architect, scribe, sorter, seeker, connector, librarian, postman (a thin Gmail/Calendar layer over `gws`). Skills: braindump, onboarding, inbox-triage, vault-audit, defrag, deep-clean, tag-garden, create-agent, manage-agent. The dispatcher is [`DISPATCHER.md`](DISPATCHER.md) (installed as `CLAUDE.md`).

## Install

One step, no prompts. In a vault folder (one Obsidian has opened, so it has `.obsidian/`):

```bash
git clone https://github.com/philiplinden/minions.git
bash minions/scripts/launchme.sh --yes
```

Then open Claude Code in the vault folder and say anything. On a vault that has not been set up, Claude offers to start setup by itself (terms, the folders, a vault map, a profile, then an optional interview). Or try `/braindump` once setup is done.

Needs `bash` and `jq` (on Windows, Git Bash or WSL). Without `--yes` the installer asks before it writes. To install into a vault elsewhere: `bash minions/scripts/launchme.sh --yes --target /path/to/vault`. Update later with `git pull && bash scripts/updateme.sh --yes`. Details in [`docs/getting-started.md`](docs/getting-started.md).

## Other Claude clients

Agents, skills, hooks and `CLAUDE.md` work in Claude Code only. Other clients (desktop chat, mobile app, claude.ai, other agent tools) can still read and add to the vault through a vault tool such as an Obsidian MCP server or a filesystem connector. The installer puts a plain-markdown `Meta/protocol.md` and a vault-root `AGENTS.md` in the vault for them; the onboarding interview asks how you use Claude and writes `Meta/client-setup.md` for your setup. Phone dictation into the full setup can go through Claude Code Remote Control ([`docs/mobile-access.md`](docs/mobile-access.md)), which relies on upstream's documentation and has not been tested here.

## Growing it

See [`docs/growing.md`](docs/growing.md): how to add skills and agents, and a table of what was removed from upstream with the command to restore each (`git checkout pre-prune -- <path>`).

## Layout

```
agents/       seven agents
skills/       nine skills
references/   vault-model, note-rules, registry, orchestration, agent template
vault/        files copied into the vault (protocol.md, AGENTS.md)
hooks/        protect system files, validate frontmatter
orchestra/    vault-stats, vault-inbox
adapters/     builds the Claude Code output
scripts/      launchme.sh, updateme.sh, build.sh
mcp/          Gmail and Google Calendar connector definitions
tests/        bash tests and a build snapshot
```

## License and terms

MIT, copyright upstream author (see `LICENSE`). `TERMS_OF_USE.md` and `docs/DISCLAIMERS.md` are inherited from upstream and have not been revised for this fork. The onboarding still presents the terms summary.
