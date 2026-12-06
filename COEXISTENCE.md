# Gateway awareness: RadioPost beside linbpq

This project must stay informed by the **client** coexistence work on the OptiPlex.
Many of those pieces *may* also be needed for the Gateway. We do **not** assume they are
required yet — we track them here so bring-up does not reinvent or fight linbpq.

**Hard ops rule (same as client):** do not auto-restart, stop, or reconnect linbpq,
aetherd, Mercury, QtSoundModem, Signum, data2g, ionhf, or flrig while traffic may be
active. Launchers only open AppImages. Nothing in this repo may auto-cycle linbpq.

**Target model:** always-on Gateway Listening as `KG9NI-2` beside always-scanning linbpq;
hold only when `KG9NI-2` traffic appears, then release. Full write-up: [TARGET.md](TARGET.md).

**linbpq-side experiments:** `/home/kg9ni/linbpq-coexist/` — BUSY→scan lock
(**0001**) withdrawn on air; PTT bridge (**0002**) optional for TX gaps only.
Gateway always-on still needs **early PENDING/hold** for inbound to `KG9NI-2`
(see [GATEWAY-ALWAYS-ON.md](GATEWAY-ALWAYS-ON.md)).

Primary station source of truth:

- `/home/kg9ni/RadioPost/station-kg9ni/COEXISTENCE.md`
- `/home/kg9ni/RadioPost/station-kg9ni/MODEM-PROFILES.md`
- `/home/kg9ni/RadioPost-learn/lessons/06-aether-radio-lease.md`

---

## What already works for both client and Gateway (Aether two-door)

Same modem, two doors — the RMS Trimode-style design:

| Door | Address on this box | Who |
| --- | --- | --- |
| Aether **control** (WebSocket) | `ws://127.0.0.1:8915/v1` | RadioPost **client**, RadioPost **Gateway** |
| Aether **host** (VARA-style) | `127.0.0.1:8900` / `8901` | **linbpq PORT 5** |

Do **not** use `8515` here — that is ARDOP. Aether control was moved to **8915**.

Station facts that apply to Gateway setup today:

| Fact | What to do in Gateway |
| --- | --- |
| Aether `[regulatory] profile = "none"` | Tick **The modem does not check the band rules: I do** |
| Aether `[ptt] kind = "none"` (SignaLink VOX) | No “external program” PTT needed for Aether-only |
| linbpq/flrig already scan HF | Leave **Scan these channels** clear on day one |
| Live BPQ ops | Leave **Answer calls when the app opens** clear; use **Start** only when watching |
| Callsign | Gateway air name is **`KG9NI-2`** (client stays **`KG9NI`**; linbpq BBS keeps **`KG9NI-1`**) |
| More modems | Empty for pass 1 (Aether only) |

Mercury / Data2G are **take-turns** on this station (one program owns the TNC). They steal
linbpq’s command port until stopped. Not planned for Gateway pass 1. Client-side optional
**Aether lease companion** (`RADIOPOST_LEASE_AETHER=ws://127.0.0.1:8915`) parks scan/dial
while Modem is Mercury/Data2G — it does not share those TNCs. Station docs:
`station-kg9ni/MODEM-PROFILES.md`, `station-kg9ni/LEASE-COMPANION-PROVE.md`.

---

## Client coexistence stack (proven; Gateway unknown)

The client needed more than “share control port 8915” for **outbound** calls while linbpq
scans. That work lives outside this repo but informs Gateway decisions.

### Problem the client hit

linbpq owns host `:8900` and steps the dial with FLRig. RadioPost on control `:8915` could
start a call while the dial kept moving. Hand `RADIO R1 SCANSTOP` parks the dial; it does
not teach RadioPost to ask.

### What the client lease stack adds

| Piece | Role |
| --- | --- |
| Aether fork `ernie/radio-lease` | `radio.hold` / `radio.release` → host `PENDING` / `CANCELPENDING` |
| Optional `ptt.kind = flrig_dial` | Tune via FLRig without `set_ptt` (VOX still keys) |
| RadioPost fork `ernie/aether-radio-lease` | Adapter auto-hold before tune/connect; listen-before-call; hold-after-call |
| `radiopost-aether` on `:8615` | Lease-aware adapter in front of control `:8915` |
| `watch_radio_hold_interlock.py` | While lease held, BPQ `ATTACH` PORT 5 so INTERLOCK blocks Mercury/other HF ports |
| One-shot | `/home/kg9ni/AetherBench/radio-lease/start-for-ernie.sh` (does **not** stop linbpq) |

**INTERLOCK gap (air, 2026-12-05):** `PENDING` parks **scan** but is not a BPQ session.
Without the watcher, Mercury PORT 4 could still `ATT` and key the shared radio during a
RadioPost call. The watcher closes that hole for the client lease path.

Lesson write-up: `/home/kg9ni/RadioPost-learn/lessons/06-aether-radio-lease.md`

---

## Gateway: already decided vs maybe later

### Already decided (pass 1)

- Register and run Gateway on **`ws://127.0.0.1:8915/v1`** (stock AppImage path).
- No Mercury/Data2G as More modems.
- No gateway channel scan beside BPQ scan.
- No answering until Ernie consciously clicks **Start** and can watch.
- No changes to `bpq32.cfg`, no service restarts from this project.

### Station proves (2026-12-06)

| Prove | Result |
| --- | --- |
| Idle **Listening** as `KG9NI-2` | Works; dial **keeps stepping** (no auto-hold) |
| Manual `radio.hold` / `radio.release` | Dial **stops**, then **resumes** — lease path works |

So hold/release **is** required for Gateway “business at hand,” and the station can do it.

### Target vs interim

| | Behavior |
| --- | --- |
| **Target** ([TARGET.md](TARGET.md)) | Listening idle + linbpq scanning; hold only when inbound to `KG9NI-2` |
| **Everyday (lease fork)** | `bin/start-gateway-everyday.sh` — **live PASS 2026-12-06**; see [STATION-EVERYDAY.md](STATION-EVERYDAY.md) |
| **Interim sidecar** | Hold for whole Gateway **Start→Stop** window — stopgap only now |
| **Why interim existed** | Stock-style hold after “called” was too late (Connecting/Connected) |

Prefer **everyday** + lease `aetherd-lease-test`. Keep `bin/start-gateway-coexist.sh` /
`watch_gateway_hold.py` only if you intentionally want whole-Listening park.
Upstream soft note: [advocacy/feature-request-gateway-early-hold.md](advocacy/feature-request-gateway-early-hold.md).


### May be needed for Gateway (confirmed or still open)

1. **Early `radio.hold` / PENDING for inbound to claimed Gateway callsign** — **Confirmed
   needed** for the target model. Interim answering-window hold is a stopgap, not the vision.
2. **INTERLOCK watcher while Gateway holds the radio** — Same gap as client if a lease is
   used and other HF INTERLOCK ports can still `ATT`.
3. **Modem `:8615` listen-hold for Gateway** — Same interim tradeoff as the sidecar
   (parks scan for whole Listening). Prefer raw `8915` + sidecar so policy stays local.
4. **`flrig_dial` for gateway tune checks** — Production aetherd is `ptt.kind = none`.
   Gateway dial/frequency checks may need lease Phase 2 on production later.
5. **When (if ever) to enable Gateway “Scan these channels”** — Upstream scan moves the
   dial via Aether; on this station that fights FLRig/BPQ unless there is a single scan
   owner / lease story.
6. **Client Listen for P2P + Gateway answering together** — Upstream allows distinct
   callsigns on one Aether; field policy here is watch first sessions only.
7. **Other VARA-family Gateway modems** — Borrow-on-business (session-length take-turns);
   Aether remains the lease switch. See [GATEWAY-BORROW-MODEMS.md](GATEWAY-BORROW-MODEMS.md).
   Second-door advocacy stays optional (`station-kg9ni/ADVOCACY-SECOND-PORT.md`).
8. **`start-gateway-coexist.sh`** — Exists for **interim** answering-window hold; not the
   target always-on dual-waiter path.

---

## Safe start (does not touch linbpq)

Window only (no interim hold):

```bash
/home/kg9ni/RadioPost/station-kg9ni/bin/start-radiopost-gateway.sh
```

Interim answering-window hold (scan parks while Listening):

```bash
/home/kg9ni/RadioPost-gateway/bin/start-gateway-coexist.sh
```

Operator checklist: [SETUP.md](SETUP.md). Target: [TARGET.md](TARGET.md). Proves: [PROVE.md](PROVE.md).

---

## Source map (read these when deciding)

| Path | Why it matters for Gateway |
| --- | --- |
| `station-kg9ni/COEXISTENCE.md` | Two-door ports, INTERLOCK gap, ops rule |
| `station-kg9ni/CLIENT-SETUP.md` | Client modem 8915 + sanity checks |
| `station-kg9ni/GATEWAY-SETUP.md` | Gateway checklist (callsign `KG9NI-2`) |
| `station-kg9ni/MODEM-PROFILES.md` | Aether vs take-turns Mercury/Data2G + lease companion |
| `station-kg9ni/LEASE-COMPANION-PROVE.md` | Later prove: companion parks dial on Mercury/Data2G trials |
| `station-kg9ni/ADVOCACY-SECOND-PORT.md` | Second-door ask for other modems |
| `RadioPost-learn/lessons/03-modem-aether.md` | 8915 vs 8900 teaching |
| `RadioPost-learn/lessons/05-gateway-basics.md` | Short gateway values |
| `RadioPost-learn/lessons/06-aether-radio-lease.md` | Lease phases + watcher |
| `RadioPost-learn/advocacy/feature-request-aether-radio-lease.md` | Lease shape (mentions gateway) |
| `AetherBench/radio-lease/start-for-ernie.sh` | Client lease stack orchestration |
| `~/.config/aether-hf/station.toml` | Live 8915/8900, PTT none, regulatory none |
| `~/linbpq/bpq32.cfg` | PORT 5 Aether, INTERLOCK, FLRIG |
