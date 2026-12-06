# Gateway: session-length borrow of other VARA-family modems

**Goal:** When there is **KG9NI-2** business in Mercury / Data2G / VARA / (later) ION
language, borrow that modem for the contact. **Aether** remains the radio-lease switch
(park dial / INTERLOCK). Idle default stays Aether dual-waiter + linbpq holding the TNCs.

**Station rule:** only one modem speaks at a time. Borrow only for the contact, then give
the modem back.

## Extensible pattern (all linbpq `DRIVER=VARA` ports)

| linbpq PORT | Modem | Command port | Gateway / client Modem string today |
| --- | --- | --- | --- |
| 5 | Aether | host `8900` + control `8915` | Everyday: `ws://127.0.0.1:8915/v1` (no borrow) |
| 4 | Mercury | `8300` | `mercury://127.0.0.1:8300` |
| 9 | Data2G 1.0 beta1 | `9200` | `data2g://127.0.0.1:9200` |
| 3 | OpenNMS / VARA | `9300` | `vara-hf://127.0.0.1:9300` (client/Gateway when quiet) |
| 7 | Data2G 0.6.1 | `8600` | BPQ only (RadioPost needs Data2G 1.0+) |
| 8 | ION | `8700` | No RadioPost adapter string yet — same borrow pattern when one exists |

Same story for any future `DRIVER=VARA` port: linbpq keeps the host door idle;
RadioPost names that modem for the contact; Aether companion / lease parks the shared dial.

## Client path (proven 2026-12-06)

Use Desktop **RadioPost Borrow Modem (Aether lease)** or:

```bash
/home/kg9ni/RadioPost/station-kg9ni/bin/start-radiopost-borrow-modem.sh
```

Set **Modem** to the string for that contact. Companion env is
`RADIOPOST_LEASE_AETHER=ws://127.0.0.1:8915`. After the contact: Modem back to
`127.0.0.1:8615`.

Field notes: [station-kg9ni/NOTES.md](/home/kg9ni/RadioPost/station-kg9ni/NOTES.md),
[LEASE-COMPANION-PROVE.md](/home/kg9ni/RadioPost/station-kg9ni/LEASE-COMPANION-PROVE.md).

## Gateway path (watched, session-length)

Stock Gateway AppImage has **no** `RADIOPOST_LEASE_AETHER` companion. For other languages:

1. Keep everyday Gateway Listening on **Aether** `8915` as the idle default.
2. For a **watched** contact in another language: Stop Gateway answering (or leave Aether
   Listening stopped for that window), set Gateway **Modem** (or **More modems**) to the
   borrow string (`mercury://…` / `data2g://…` / `vara-hf://…`), Start only while you watch.
3. Expect that TNC to leave linbpq for the window (take-turns). One speaker.
4. When done: Gateway Modem back to `ws://127.0.0.1:8915/v1`, resume everyday Listening.

**Product gap:** Gateway does not yet auto-park via Aether companion while Modem is
Mercury/Data2G. Prefer the **client** borrow path when you need Aether dial park for a
non-Aether TNC. Optional: run lease Aether + INTERLOCK as usual so a manual
`radio.hold` / client companion still protects the dial.

Do **not** leave Gateway permanently on Mercury/Data2G/VARA while expecting linbpq to keep
those ports.

## When second-door clerks are up

Prefer clerk RP faces + Gateway **More modems** (always-on beside linbpq) over
take-turns borrow. See [GATEWAY-MORE-MODEMS-CLERKS.md](GATEWAY-MORE-MODEMS-CLERKS.md)
and `/home/kg9ni/linbpq-coexist/NIRVANA.md`. Borrow remains for days when clerks are
down or a port has no clerk (e.g. Port 7 Data2G 0.6.1).

## Not in scope here

- Filing second-door asks (drafts exist; ask before outbound).
