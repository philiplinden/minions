# Agent registry

One row per agent. The dispatcher (`DISPATCHER.md`) routes from it. `/create-agent` adds custom agents to this table in the `.minions/` source; rows between the markers are kept across updates in an installed copy. Skills are listed in the dispatcher, not here.

| Name | Role | Input | Output | Status |
|------|------|-------|--------|--------|
| scribe | Capture | Dictation, pasted text, "save this" | One capture in `{{inbox}}/` | active |
| sorter | Filing | Unsorted captures | Notes filed, area maps updated, task candidates and stale current states listed | active |
| seeker | Search and answer (read-only) | "find", "what do I know about", "status of", "what's related to" | Cited answer, naming the layer it came from and its age | active |
| librarian | Checks (read-only) | Called by `/tidy`, or "quick health check" | Findings by check, safe fixes marked | active |
| architect | Structure, with approval | New folder or area, renames, vault map, profile, rules changes | Approved structural change, logged | active |
| postman | Gmail and Calendar (thin) | Email or calendar questions | Search results; capture, draft or event only on request and confirmation | active |
<!-- MBIFC:CUSTOM_AGENTS_START -->
<!-- MBIFC:CUSTOM_AGENTS_END -->

Custom agent names are lowercase with hyphens, one or two words, and never one of the core names above. Custom agents route after core agents. Status is `active` or `disabled`; the dispatcher skips `disabled` rows.
