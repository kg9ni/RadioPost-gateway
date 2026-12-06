# Feature request draft — early hold for Gateway inbound beside linbpq

**Where to file:** https://github.com/KK4ODA/aether-hf/issues/new  
(and a matching RadioPost issue once the Aether shape is agreed)  
**Suggested title:** Early radio.hold / PENDING for inbound to a claimed Gateway callsign (beside always-on linbpq scan)

Related: existing lease ask in `RadioPost-learn/advocacy/feature-request-aether-radio-lease.md`
(outbound + general lease). This note is specifically the **Gateway always-Listening** gap.

---

## Body (paste into GitHub)

Hi — KG9NI here.

### Ask

Please consider **early radio lease** (or host `PENDING`) when an **inbound** call is for a
callsign **claimed on the control API** by RadioPost Gateway — early enough that linbpq’s
FLRig scan parks **before** dial drift — then **release** when the Gateway session ends.

Goal on a shared OptiPlex station:

1. linbpq always runs and keeps scanning.
2. RadioPost Gateway stays **Listening** as e.g. `KG9NI-2` (BBS keeps `KG9NI-1`).
3. A call to `KG9NI-2` is answered by Gateway (“oh, that’s me”).
4. **Then** hold → session → release → linbpq continues.

No restart of linbpq or aetherd.

### What we proved on this station (2026-12-06)

| Prove | Result |
| --- | --- |
| Gateway Listening on `ws://127.0.0.1:8915/v1` as `KG9NI-2` | Works; dial **keeps stepping** (linbpq scan continues) |
| Manual `radio.hold` / `radio.release` on lease Aether | Dial **stops**, then **resumes** |
| Hold only after Gateway logs “N0CALL called” | Usually **too late**: Aether refuses `radio.hold` once **Connecting / Connected** (`radio_hold.rs`) |

So the “both always waiting” half already works. The missing piece is **hold at the first
inbound moment for a claimed callsign**, not after the session is up, and not by holding for
the entire Listening window (which parks BPQ scan whenever Gateway is Started).

### Why listen-hold is not enough for this station

`radiopost-aether` taking `radio.hold` on `listen(true)` parks the dial for **all** of
Listening. That is a workable interim for a watched answering window. It is **not** the
always-on Gateway + always-scanning linbpq model.

### Proposed shape (names flexible)

**Aether**

1. When an inbound call is destined for a callsign **held by a control-API claim** (Gateway),
   acquire the same lease semantics as `radio.hold` (host `PENDING` / park linbpq scan)
   **before** or as Connecting begins — while hold is still allowed.
2. Release when that claim’s session ends or the claim drops (same spirit as claim teardown).
3. Idle claim + listen **without** a call must **not** require a hold (so BPQ can keep scanning).
4. Keep refusing a second hold when already Connecting/Connected for unrelated owners.

**RadioPost Gateway**

1. Prefer Aether/adapter doing early hold automatically for inbound to its claimed callsign; or
2. Expose an early “arriving for us” signal so a host can `radio.hold` while still Idle.
3. Document coexistence with a scanning linbpq host (no Gateway channel scan required).

### What I am not asking

- Restarting or stopping linbpq when Gateway runs.
- Dual scan (Gateway “Scan these channels” + linbpq FLRig scan) as the solution.
- A new G8BPQ scan API (SYSOP `RADIO 5 SCANSTOP` remains an operator interim only).

### Bench success criteria

1. Gateway Listening as `KG9NI-2`; linbpq keeps scanning (dial steps).
2. Inbound to `KG9NI-2`: scan parks in time; session completes without mid-session dial jumps.
3. Session end / Stop: scan resumes; linbpq and Aether never restarted.
4. INTERLOCK: other HF ports cannot key during the hold (we use a PORT 5 ATTACH companion today).

Happy to retest on Linux (PipeWire / shared SignaLink, linbpq 6.x, Aether + RadioPost beta)
and send logs.

73  
Ernie, KG9NI

### Station evidence (local paths)

- Target write-up: `/home/kg9ni/RadioPost-gateway/TARGET.md`
- Proves: `/home/kg9ni/RadioPost-gateway/PROVE.md` (B, C, D, E)
- Hold refusal: Aether `core/aetherd/src/station/radio_hold.rs` (Busy when Connecting/Connected)
- Interim sidecar (not the ask): `/home/kg9ni/RadioPost-gateway/bin/watch_gateway_hold.py`
