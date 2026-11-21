---
name: tidy
description: >
  Check the vault and fix what is safe. "quick" runs the librarian's checks and writes a health report;
  "full" also archives done work, merges duplicates, repairs links, normalizes properties, then offers /distill
  for stale threads and maps. Triggers: "tidy", "tidy the vault", "vault health", "check the vault", "audit",
  "weekly tidy", "deep clean", "clean up tags", "the vault is a mess".
---

# Tidy

Before writing, read `Meta/vault-map.md` (its frontmatter maps `{{inbox}}`, `{{daily}}`, `{{threads}}`, `{{commitments}}`, `{{people}}`, `{{archive}}` and `{{meta}}` to folders and lists the areas; if it is missing, use the capitalised token names) and `{{meta}}/vault-rules.md`, the only rules file (if it is missing, `.platform/references/note-rules.md`). Respond in the user's language.

Mode: `quick` unless the user says full, weekly, deep or "clean up". Agents never delete: anything unwanted goes to `_to_delete/`.

## quick

1. Invoke the **librarian** agent and wait for its findings.
2. Write `{{meta}}/health-reports/YYYY-MM-DD.md` (create the folder if needed): frontmatter `type: meta`, `summary`, `status-as-of`; then the librarian's findings. If today's report exists, append a `## Run h:mm am` section instead.
3. Reply with the three problems that matter most, the report path, and an offer to run `full`.

## full

Run `quick`, then work through these in order. Apply `safe` fixes directly; ask before anything that moves or merges more than one note, one decision at a time, most important first.

1. **Archive.** Threads with `status: done`, and commitments `done` or `dropped`, move to `{{archive}}/`. Update links, and mark the commitment's line in its thread `(done)` or `(dropped)`.
2. **Duplicates.** For each pair, propose a keeper (more links, newer, readable name). On a yes, fold the other note's unique content into the keeper (logs merged in date order), move the other to `_to_delete/`, and re-point its links.
3. **Links.** Repair broken links that have exactly one matching target; list the rest.
4. **Properties.** Bring `type` and `status` into the vault-rules vocabulary, write missing `summary` lines from the note itself, set `status-as-of` from the source date, and replace area tags with `topics` where the area map has that topic. Show the whole set of value changes as one table (from, to, notes affected) and ask once.
5. **Inbox.** Captures older than 3 days: offer `/inbox-triage`.
6. **Synthesis.** List the stale threads and maps the librarian found and offer `/distill` for them (all, some, none).

Append `## Changes` to the report: what moved, merged and was fixed, and what waits for the user. Log each archive move and merge as one dated line in `{{meta}}/agent-log.md`.

## Example

Report excerpt after `full`:

```markdown
## Changes
- Archived: [[Kitchen remodel]] (done), [[Send Sam budget draft]] (done).
- Merged: `Jane D.md` into [[Jane Doe]]; the other copy is in `_to_delete/`.
- Properties: 14 notes `type: note` -> `reference`; tags `timekeeping` -> `topics: [timekeeping]` (9 notes).
- Waiting for the user: 3 broken links with several candidates; /distill offered for [[Vendor renewal]] and `Lunar/_index.md`.
```
