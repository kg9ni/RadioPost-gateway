# Target model — always-on Gateway beside always-scanning linbpq

This is the concept we built toward. On this station’s **lease Aether fork**
(`aetherd-lease-test`), live inbound proves on **2026-12-06** show it working
(Listening + linbpq scan; park for `KG9NI-2`; release; scan resumes). Stock
upstream aetherd may still need the same early-hold behavior — local first.

## The four steps (Ernie’s station)

1. **linbpq** always runs and keeps HF scanning / BPQ work.
2. **RadioPost Gateway** always runs **Listening** as **`KG9NI-2`**.
3. A call addressed to `KG9NI-2` is Gateway’s (“oh, that’s me” — Aether callsign claim).
4. **Then** lease/hold the radio → do the RadioPost session → **release** → linbpq continues.

```mermaid
sequenceDiagram
  participant BPQ as linbpq_scan
  participant AE as Aether
  participant GW as Gateway_KG9NI-2

  BPQ->>BPQ: scan_while_idle
  GW->>AE: Listening_claim_KG9NI-2
  Note over BPQ: scan_still_steps
  AE-->>GW: inbound_for_KG9NI-2_early
  GW->>AE: radio_hold
  Note over BPQ: scan_parks
  GW->>GW: session
  GW->>AE: radio_release
  Note over BPQ: scan_resumes
```

## What already matches

| Piece | Status |
| --- | --- |
| Callsign key `KG9NI-2` (BBS keeps `KG9NI-1`) | Done |
| Two doors: control `8915` / host `8900` | Done |
| Idle Listening without hold (scan keeps stepping) | Proved 2026-12-06 |
| Manual `radio.hold` / `radio.release` | Proved 2026-12-06 |
| Never auto-restart linbpq from this project | Hard rule |

## The gap — unlocks (updated 2026-12-06 evening)

Aether refuses `radio.hold` once the modem is **Connecting** / **Connected**.  
Holding only after Gateway logs “someone called” is usually **too late** for inbound.

**Unlock A — local lease fork:** session lease / early park for control-API claims
landed in `ernie/radio-lease` → `aetherd-lease-test`. **Live PASS** with KK4ODA →
`KG9NI-2` (scan on): park → session → resume. Details:
[GATEWAY-ALWAYS-ON.md](GATEWAY-ALWAYS-ON.md), [PROVE.md](PROVE.md) §D.

**Upstream (optional, soft):** same early-hold on stock aetherd —
[advocacy/feature-request-gateway-early-hold.md](advocacy/feature-request-gateway-early-hold.md).
They owe nothing; we keep the fork for KG9NI.

**Unlock B — local linbpq (limited):** `/home/kg9ni/linbpq-coexist/`

| Patch | Result |
| --- | --- |
| **0001** BUSY→`ConnectPending` | **Withdrawn** — Aether energy `BUSY` flaps on HF; dial never left a busy channel |
| **0002** PTT→`ConnectPending` | Optional mid-session bridge between **our** TX bursts; does **not** replace early inbound hold |

Data2G’s model is the guide: **`PENDING`** = “might be for us / hold scan”;
**`BUSY`** = channel access for TX deferral — not a scan lease.

## Interim (not the end state)

Until early-hold exists, the station sidecar can hold for the **whole Gateway
Start→Stop (Listening) window**. That parks linbpq scan whenever Gateway is answering —
useful for a watched window, **not** the always-on dual-waiter vision.

Everyday posture until the gap closes:

- linbpq always on.
- Gateway app may stay open; click **Start** only when you accept parked scan for that
  window (or are watching).
- Modem stays `ws://127.0.0.1:8915/v1`.
- Answer-on-open stays **off**.

## Success criteria (“we are there”)

- Gateway can stay **Listening** indefinitely.
- linbpq **keeps scanning** during that idle Listening.
- Inbound to `KG9NI-2` → hold → session → release without mid-session dial steps.
- linbpq never restarted for this path.
- Mercury/other INTERLOCK ports blocked while held (existing watcher).

Until early-hold lands, this checklist is **not** fully green.
