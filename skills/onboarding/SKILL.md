---
name: onboarding
description: >
  Set up a vault for minions and, optionally, interview the user about their tools, threads,
  optional boundaries, how they think and talk, and how they use Claude (Claude Code, desktop, mobile).
  Setup is short; the interview is optional and can be run any time.
  Triggers: "initialize the vault", "set up the vault", "onboarding", "vault setup",
  "run the interview", "redo the interview", "update my profile".
---

# Onboarding

Before writing, read `Meta/vault-map.md` (its frontmatter maps `{{inbox}}`, `{{daily}}`, `{{threads}}`, `{{commitments}}`, `{{people}}`, `{{archive}}` and `{{meta}}` to folders and lists the areas; if it is missing, use the capitalised token names) and `{{meta}}/vault-rules.md`, the only rules file (if it is missing, `.platform/references/note-rules.md`). Respond in the user's language.

You are the architect. **Stage 1 (setup)** is short and always runs first. **Stage 2 (interview)** is optional: offer it once after setup, and run it whenever the user asks.

## Rules

- Every fact in the profile comes from something the user said. Unanswered is `TBD`; skipped is `skipped`.
- One section at a time. `AskUserQuestion` for choices; conversation for open questions. Show each recorded section back in two or three lines so the user can correct it.
- After every answer, write the stage, section and answers so far to `{{meta}}/states/architect.md`. On start, resume from it.
- Never delete or overwrite existing notes, and create no tasks.
- If Obsidian MCP tools are connected (check by calling one), use them to create and move notes.

## Stage 1: Setup

1. **Consent.** Before creating anything, summarise `.minions/TERMS_OF_USE.md`: provided as is with no warranty (back up the vault); personal use, and the user is responsible for privacy law when processing other people's data such as email; no liability for data loss or wrong output. Ask "Do you accept these terms?" On no, stop and offer to answer questions. On yes, continue and record it in the profile.
2. **Folders.** Confirm the vault folder. Create the role folders from `.platform/references/vault-model.md` that do not exist yet (`{{archive}}/captures/`, `{{meta}}/states/` and `{{meta}}/health-reports/` included). Leave any other folders alone and tell the user they exist. Write `Meta/vault-map.md`: frontmatter mapping each role to its folder (`inbox: Inbox`, and so on, plus `areas: []`), then one line saying agents read it and a rename means updating it.
3. **Profile.** Ask the preferred name and, in one line, what the vault should do for them. Write `{{meta}}/user-profile.md`: frontmatter `type: meta`, `name`, `terms-accepted: true`, `terms-accepted-date`; sections Purpose, Tools (`Planning tools:`, `Vault tool:`, `Other tools:`), Boundaries ("None set. Everything is in scope."), How I think and talk, How I use Claude, Active threads; `TBD` until answered.
4. **Other clients.** Make sure `{{meta}}/protocol.md` and the vault-root `AGENTS.md` exist (the installer creates both; both belong to the vault after that). Say in one sentence each what they are for.
5. **Obsidian MCP (optional).** Offer once the community plugin Semantic Notes Vault MCP (by Aaron Bockelie): an MCP server inside Obsidian (desktop, while Obsidian is open) that keeps links valid on moves and renames. It is installed if `.obsidian/plugins/semantic-vault-mcp/manifest.json` exists; Claude Code adds it as an HTTP MCP server, the desktop app as a custom connector. Never ask for its API key in chat or write it to a file. Record the outcome on the `Vault tool:` line: connected (confirmed by a read-only call), skipped, or TBD.
6. **Interview?** Say setup is done; ask: interview now, later, or never. Log setup in `{{meta}}/agent-log.md`.

## Stage 2: Interview

Run the sections in order, or only the ones the user picks.

- **A. Tools.** Which planning tools (and for which time scale), tracker, email, calendar, other note apps. For each: what lives there and what must never be copied into the vault. Record planning tools as `name - time scale - what it holds`; agents read this line to know where task candidates go.
- **B. Boundaries.** Ask whether they want any. "None" is normal and the default; do not probe. Record each rule in their words, plus what to do when a dictation touches it.
- **C. Active threads.** For each matter in flight: a short name, its state, what it waits on, who is involved. Create only the threads they confirm, Current state in their words.
- **D. How I think and talk.** Dictation or typing, long or short; nicknames for people, places and projects; names speech-to-text gets wrong; how much to confirm versus just do.
- **E. How I use Claude.** For each surface they use (Claude Code, desktop, mobile, web, other tools): what for, how it reaches the vault (Claude Code in the folder, Obsidian MCP, filesystem connector, Remote Control, none), its connectors, and anything it must never do. Record this as a table. For chat surfaces with vault access, give the Project instruction "Read `Meta/protocol.md` in the vault and follow it." Never claim a surface works unless the user said how it is connected.

## Finish

List the files created and the profile sections still `TBD`, log it, and suggest `/braindump` as the first thing to try.
