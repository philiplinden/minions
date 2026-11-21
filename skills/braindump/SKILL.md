---
name: braindump
description: >
  Take a spoken or typed brain dump, file it into the vault, and list the task candidates for the user to confirm into their task manager.
  Notes are filed automatically. The task manager is touched only after the user confirms.
  Triggers: "braindump", "brain dump", "dump", "let me dump", "I have a lot on my mind", "get this out of my head".
---

# Braindump

Before writing, read `Meta/vault-map.md` (its frontmatter maps `{{inbox}}`, `{{daily}}`, `{{threads}}`, `{{commitments}}`, `{{people}}`, `{{archive}}` and `{{meta}}` to folders and lists the areas; if it is missing, use the capitalised token names) and `{{meta}}/vault-rules.md`, the only rules file (if it is missing, `.platform/references/note-rules.md`). Respond in the user's language.

The user is clearing their head, usually by dictation. Get everything out, file it, and let them stop carrying it. Do not interrupt a dump with questions.

## Flow

1. **Listen.** Say "Go ahead, I'm listening" and nothing more. Keep collecting until the user says they are done ("that's it", "done") or stops.
2. **Capture.** Run `date`, then write one capture in `{{inbox}}/` following `.platform/agents/scribe.md`: the user's words cleaned, one `##` section per topic, `TBD` for gaps, nothing invented.
3. **File.** Follow `.platform/agents/sorter.md` without asking: daily note, thread logs, commitments, people, area notes and their map lines, journal material to `Journal/`. Keep in the inbox anything where two threads could fit or a new thread might duplicate one, and ask about it at the end.
4. **Task candidates.** List every to-do-like item as a numbered line: the user's wording and its thread. Create nothing yet. Ask which to send (all, some numbers, none). Ask once for anything the planning tool needs (a date, a project), then create the chosen ones there. Never create a task from something you only inferred. If no planning tool is connected, leave the list in the reply.
5. **Report**, short and in this order: what was filed where (links); task candidates and what was sent; questions left (ambiguous items, threads whose Current state may now be stale, `TBD` gaps worth filling).

## Example

Dump: "...and the vendor needs the revised quote by Friday, oh and I have to call the bank about the escrow thing."

Report:

> Filed: daily note, [[Vendor renewal]] log (quote due Friday).
> Task candidates: 1. "Send the vendor the revised quote" (Vendor renewal) 2. "Call the bank about escrow" (no thread). Send which?
> Open: [[Vendor renewal]] Current state predates this; `/distill thread Vendor renewal` would refresh it.
