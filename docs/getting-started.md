# Getting started

## Install

1. Clone this repo (or your fork) inside your Obsidian vault folder and run the installer with `--yes`:

```bash
cd /path/to/your-vault
git clone https://github.com/philiplinden/minions.git
bash minions/scripts/launchme.sh --yes
```

`--yes` skips every prompt. It installs into the folder that contains the repo, and only if that folder has `.obsidian/` (open it once in Obsidian). To install somewhere else, add `--target /path/to/vault`. Without `--yes` the installer asks first. It needs `bash` and `jq`; on Windows, run it from Git Bash or WSL.

2. Open Claude Code in the vault folder and say anything. The dispatcher notices that `Meta/vault-map.md` or `Meta/user-profile.md` is missing and starts setup by itself (you can also say **"initialize the vault"**). Setup is short: terms, the seven folders, a vault map, a profile. It then offers an optional interview (your tools, optional boundaries, active threads, how you dictate, how you use Claude).

3. Try **`/braindump`** and talk.

## What gets installed

```
your-vault/
├── .claude/             agents, skills, hooks, references, settings.json
├── CLAUDE.md            the dispatcher (Claude Code reads this)
├── AGENTS.md            pointer for other agent tools (created once, yours to edit)
├── .mcp.json            Gmail and Google Calendar connectors (fresh installs only)
└── Meta/
    ├── protocol.md      what any Claude client may do (created once, yours to edit)
    ├── vault-map.md     role -> folder names
    ├── user-profile.md  you, in your words
    └── scripts/         vault-stats, vault-inbox
```

## Updating

```bash
git pull
bash scripts/updateme.sh --yes
```

The update replaces `.claude/` with a fresh build. `CLAUDE.md` is replaced only if you have not edited it; otherwise the new version is written to `.claude/CLAUDE.md.new`. `Meta/protocol.md`, `AGENTS.md` and `.mcp.json` are never touched. Removed agents, references and skills move to `.claude/deprecated/`.

## Other Claude clients

Claude desktop chat, the mobile app and claude.ai do not read `.claude/` or `CLAUDE.md`. They can still use the vault through a vault tool (an Obsidian MCP or filesystem connector) if you point them at `Meta/protocol.md`. The onboarding interview records the surfaces you use in your profile and gives you the one-line Project instruction to paste. For phone dictation into the full setup, see [mobile-access.md](mobile-access.md).

## Postman (optional)

Gmail and Calendar access: see [gws-setup-guide.md](gws-setup-guide.md).
