# Vault model (defaults)

If `{{meta}}/vault-rules.md` exists, it is the only rules file; ignore this one.

The default layout for a vault without its own rules file. Folder names come from `Meta/vault-map.md`.

| Role | Default | Holds |
|------|---------|-------|
| `{{inbox}}` | `Inbox/` | Raw captures waiting to be filed, one file each. |
| `{{daily}}` | `Daily/` | `YYYY-MM-DD.md`, an append-only log of the day. |
| `{{threads}}` | `Threads/` | One note per matter that runs for weeks: current state plus a dated log. |
| `{{commitments}}` | `Commitments/` | Deliverables owed to someone, one note each, linked from their thread. |
| `{{people}}` | `People/` | One note per person. |
| `{{archive}}` | `Archive/` | Finished threads and commitments; processed captures in `Archive/captures/`. |
| `{{meta}}` | `Meta/` | `vault-map.md`, `user-profile.md`, `agent-log.md`, `states/`, `health-reports/`, `scripts/`. |

Example: "The vendor needs the revised quote by Friday, and I owe Sam the budget draft" becomes a daily entry, a line in the `Vendor renewal` thread's log, and a commitment note `Budget draft for Sam` listed in its thread. The to-do itself goes to the task manager.

Adding a folder is a structural change: the architect proposes it, the user approves, and it is recorded in `{{meta}}/vault-rules.md` and `Meta/vault-map.md`.
