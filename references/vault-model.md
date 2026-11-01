# Vault Model

The user cooks (dictates, decides, does the work); the agents tend the garden so that anything can be found again quickly and the first result is the current one. Tidying is part of the job, not an extra: see `/defrag`, `/deep-clean`, `/tag-garden` and the connector.

The vault is flat on purpose. Seven role folders, plus any extra folders that `{{meta}}/vault-rules.md` adds, no more. Claude files everything; the user does not maintain structure by hand. Folder names are resolved through `Meta/vault-map.md`.

| Role | Default folder | What lives there |
|------|----------------|------------------|
| `{{inbox}}` | `Inbox/` | Raw captures (dictation, pasted text) waiting to be filed. One file per capture. |
| `{{daily}}` | `Daily/` | One note per day, `YYYY-MM-DD.md`. An append-only log of what happened and what was said that day. |
| `{{threads}}` | `Threads/` | One note per long-running matter, holding current state plus a dated log. Two kinds: a **hub thread** is an ongoing domain with no end that ties sub-threads together; a **project thread** is a matter with an end (a vendor renewal, a remodel, a hiring push, a budget). A thread lists the deliverables it produces in an optional `## Commitments` section. |
| `{{commitments}}` | `Commitments/` | Deliverables the user owes someone else (an essay, a report, a file, a reply): who it is owed to, what, and a due date. One note each, linked from its thread's `## Commitments` section. The work behind it lives in the thread. |
| `{{people}}` | `People/` | One note per person, for relationship context. |
| `{{archive}}` | `Archive/` | Finished threads and commitments, and processed captures (`Archive/captures/`). Nothing is deleted. |
| `{{meta}}` | `Meta/` | `vault-map.md`, `user-profile.md`, `agent-log.md`, `states/` (agent post-its), `health-reports/`, `scripts/`. |

## Where does X go?

- "I talked to the vendor today and they need the revised quote" → today's daily entry, the `vendor-renewal` thread's log, and the `People/` note if the person matters.
- "I need to send Sam the budget draft by Friday" → `Commitments/send-sam-budget-draft.md` (links to Sam and the budget thread; the thread lists it under `## Commitments`). The to-do itself is for the task manager.
- "The vendor renewal is waiting on legal" → `Threads/vendor-renewal.md`, update `status` and `Current state` (the user said it).
- Anything unclear stays in the inbox until the user confirms.

## Kept out of the vault

- **Tasks.** They live in the user's task manager. Notes reference a task by name; they do not copy task lists.
- **Anything the user excludes.** Boundaries are opt-in. By default nothing is excluded. Rules, if any, are in the Boundaries section of `Meta/user-profile.md`.

## Changing the model

Only the architect changes this file, and only with the user's approval. Changes that belong to one vault (extra folders, reference areas, examples from the user's notes) go in `{{meta}}/vault-rules.md`, which the updater never overwrites.
