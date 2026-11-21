---
name: distill
description: >
  Write synthesis from what the vault already holds: rewrite a thread's current state and key decisions,
  regenerate an area map or the root _index.md, or digest a folder, tag or set of clippings into one note.
  Triggers: "distill", "update the current state", "where does X stand, write it up", "refresh the map",
  "regenerate the start page", "digest these notes", "what does this folder add up to".
---

# Distill

Before writing, read `Meta/vault-map.md` (its frontmatter maps `{{inbox}}`, `{{daily}}`, `{{threads}}`, `{{commitments}}`, `{{people}}`, `{{archive}}` and `{{meta}}` to folders and lists the areas; if it is missing, use the capitalised token names) and `{{meta}}/vault-rules.md`, the only rules file (if it is missing, `.platform/references/note-rules.md`). Respond in the user's language.

Targets: `thread <name>`, `area <name>`, `home`, `import <folder | tag | notes>`. If none is given, ask. "Everything stale" means the stale threads and maps in the latest `{{meta}}/health-reports/` report, plus the `/distill` suggestions in `{{meta}}/states/seeker.md` and `{{meta}}/states/sorter.md`.

**Interactive** (the user is here): show the proposed text, then write on a yes. **Bulk** (the orchestrator asked for several targets): write, then report one line per note.

Every target follows the "Stated, derived, unknown" and Journal sections of vault-rules: derived text is marked, nothing is invented, contradictions are listed rather than settled, and Journal content is never summarised.

## thread

Read the whole `## Log`, the daily entries that mention the thread, and the notes it links. Then:

- `## Current state`: first line `(derived, unconfirmed)`, then 5 to 10 lines: where it stands, the last decision, what is open, what it waits on.
- `## Key decisions`: `- YYYY-MM-DD: decision ([[source]])`, oldest first. Keep entries the user already confirmed.
- `## Open questions`: add each contradiction you found, naming both sources.
- Frontmatter: `derived-through:` and `status-as-of:` set to the date of the newest entry you read. Never touch the Log.

```markdown
---
type: thread
status: waiting
summary: Renewing the vendor contract; waiting on legal's redlines before the revised quote goes out.
status-as-of: 2026-11-21
derived-through: 2026-11-21
---
## Current state
(derived, unconfirmed)
- Waiting on legal's redlines (asked 2026-11-10, no reply logged).
- Last decision: renew for one year, not three (2026-10-30).
- Open: the revised quote is due to the vendor Friday.
- Waits on: legal; then Sam's budget sign-off.

## Key decisions
- 2026-10-30: Renew for one year ([[20261030 Vendor call]]).

## Open questions
- Log 2026-11-02 says the price is flat; [[20261030 Vendor call]] says +4%. Which is right?
```

When the user confirms the current state, remove the `(derived, unconfirmed)` line. Also set the thread's `summary` to the current state in one line and update `derived-through`; the root `_index.md` shows both.

## area

Regenerate the area's `_index.md` whole (and each topic subfolder's or topic list's `_index` when the area has them), in the shape vault-rules gives under Entry points: frontmatter (`type: map`, `status: current`, `summary`, `status-as-of`, `tags: [linker-exclude]`), an overview of two or three sentences, "Start here" (up to 5 notes), "Where things stand (derived)", cross-topic notes, and contradictions to resolve; then keep (or add) the `## All notes` Base block from vault-rules. Do not write per-note lists: the Base renders them from properties. Topic subfolders' `_index.md` are a one-line gist plus a Base. Read every note's `summary` and `topics`; where a summary is missing, write it into that note's frontmatter first. Keep existing topic names; add a topic only for three or more notes.

## home

Regenerate the written parts of the root `_index.md`: `## Needs Philip` (the most important open questions and contradictions from threads and area maps, one line each with a link) and `## Areas` (a link to every area `_index.md` with one line on what it holds). Keep its Base blocks (active threads, commitments, inbox): they render from thread and commitment properties, so keep each thread's `summary` (its current state in one line) and `flags` (`money`, `owed`) accurate instead of writing lists. Nothing from `Journal/`.

## import

Read the given notes, then write one `type: digest` note in the area that fits, titled for what it covers. Sections: `## Claims`, `## Numbers` (each with its source and date), `## Open questions`, all in the garden's own words. Frontmatter: `summary`, `topics`, `status-as-of` (the newest source date), `tags: [agent-written]`, and `source:` listing every note or URL used. Add it to the area map. For clippings, also tick `processed` and fill `processed-into` on each one.

## Finish

Tell the user what was written, what is still marked unconfirmed, and which contradictions need an answer.
