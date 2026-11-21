---
name: inbox-triage
description: >
  Interactive inbox sort: show how each capture will be filed, ask about ambiguous ones, then file.
  Triggers: "triage the inbox", "sort my notes", "clean up the inbox", "file my notes", "process the inbox".
---

# Inbox triage

Before writing, read `Meta/vault-map.md` (its frontmatter maps `{{inbox}}`, `{{daily}}`, `{{threads}}`, `{{commitments}}`, `{{people}}`, `{{archive}}` and `{{meta}}` to folders and lists the areas; if it is missing, use the capitalised token names) and `{{meta}}/vault-rules.md`, the only rules file (if it is missing, `.platform/references/note-rules.md`). Respond in the user's language.

The sorter's procedure (`.platform/agents/sorter.md`), done with the user.

1. List unsorted captures in `{{inbox}}/` with a count. If there are none, say so and stop.
2. For each capture, show one line per section: the section, its destination (daily, thread, commitment, person, area note, journal, new thread) and any `TBD`.
3. Ask only about ambiguous items and new threads (`AskUserQuestion`). File everything clear without asking.
4. File, set `status: filed`, and move processed captures to `{{archive}}/captures/`.
5. Report: filed items with links; task candidates, offered for the planning tool the way `/braindump` does (nothing created without a yes); threads whose Current state may be stale (offer `/distill`); anything left in the inbox and why.

Example line in step 2: `2026-11-21-1414 Vendor quote and budget draft: "Vendor renewal" -> [[Vendor renewal]] log + daily; "Budget draft for Sam" -> new commitment, due TBD (ask: which thread?)`.
