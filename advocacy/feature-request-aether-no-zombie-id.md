# Feature request draft — Aether HF: identify with setup TX (clean Cancel)

**Where to file:** https://github.com/KK4ODA/aether-hf/issues/new  
**Related:** radio lease issue https://github.com/KK4ODA/aether-hf/issues/23  
**Paste files:** [paste-aether-no-zombie-id-TITLE.txt](paste-aether-no-zombie-id-TITLE.txt), [paste-aether-no-zombie-id-BODY.txt](paste-aether-no-zombie-id-BODY.txt)

**Tone:** grateful field note from a fork; author owes nothing; invite correction; offer options; no expectation of action.

## Ask in one line

Identify during (or with) each setup transmission that already went on the air, so Cancel / abort can fully release the radio without a later setup-ID key/retune — especially beside linbpq scan.

## Spec pointers (upstream)

| ADR | What it does today | Why it matters here |
| --- | --- | --- |
| [ADR-0055](https://github.com/KK4ODA/aether-hf/blob/master/docs/adr/0055-nothing-that-sets-up-a-contact-carries-the-identifier.md) | Setup frames carry no ID; unanswered setup identified after idle wait; §6 one ID per dial used | Careful Part 97; on a shared radio, post-cancel multi-dial TX |
| [ADR-0075](https://github.com/KK4ODA/aether-hf/blob/master/docs/adr/0075-the-morse-identifier-is-the-last-thing-a-session-sends.md) | Session ID once, at end | Fine for real sessions; setup deferral still from 0055 |
| [ADR-0127](https://github.com/KK4ODA/aether-hf/blob/master/docs/adr/0127-identify-in-the-data-signal.md) | Data-signal ID allowed; end only by design | Mechanism exists; timing policy is the open question |

## Field evidence (KG9NI, 2026-12-06)

Lease aetherd log (`AetherBench/radio-lease/aetherd-live-prove.log`):

1. Calls + aborts on more than one band while `Connecting` keyed/released in tries.
2. Last abort `14:05:56` → `radio.release` → Idle.
3. Then Idle identifier sequence: **7.101 → 14.107 → 3.590**, each with PTT, while linbpq was free to change frequency again.

Operator experience: call sequences after cancelling, then ID follow-ups; SignaLink VOX still keyed for those bursts.

## Preferred fix vs smaller step

- **Preferred:** (A) legal ID as part of every radiated setup attempt → no deferred queue.
- **Smaller step:** (B) operator `abort` clears owed setup IDs (or one immediate ID on current dial only), and lease stays until that finishes.

## Local note

Lease fork still helps *during* a call. It does not by itself remove owed IDs after `radio.release`. Both ideas complement each other.
