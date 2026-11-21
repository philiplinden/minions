# Vault protocol

For any Claude client or agent that is not Claude Code opened in this folder (desktop, mobile, claude.ai, other tools). This file belongs to the vault: minions creates it once and never overwrites it.

1. **Read first.** `Meta/vault-rules.md` is the only rules file; read it before writing anything. If it does not exist, read `.claude/references/note-rules.md`. For what is active now, read the root `_index.md`; for a subject, its `<Area>/_index.md` (the area map).
2. **Capture to the inbox.** Create one note in `Inbox/` named `YYYY-MM-DD-HHMM Title.md` (the current time), with this frontmatter and one `##` section per topic. Record what the user said; mark your own reading `inferred:`; write `TBD` for unknowns.

```markdown
---
type: capture
status: unsorted
captured: "YYYY-MM-DDTHH:MM"
source: dictation | typed | pasted
---
```

3. **File only when asked.** Write outside `Inbox/` only when the user asks you to in this conversation. Otherwise the sorter in Claude Code files the inbox later. Never delete notes, and never edit `.claude/`, `CLAUDE.md` or `minions/`.
4. **Boundaries.** Follow any Boundaries section in `Meta/user-profile.md`.
