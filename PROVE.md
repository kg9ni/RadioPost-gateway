# Station proves — Gateway beside linbpq

**Target:** [TARGET.md](TARGET.md) — always-on Gateway Listening + always-scanning linbpq;
hold only when `KG9NI-2` traffic appears, then release.

**Hard rule:** nothing here restarts linbpq. Watch the air when Listening or holding.

---

## A — Stack check (anytime, safe)

```bash
/home/kg9ni/RadioPost-gateway/bin/check-gateway-stack.sh
```

Success: linbpq up, `8915`/`8900` listening, gateway.json shows `KG9NI-2`, modem
`ws://127.0.0.1:8915/v1`, `answer_at_start` false.

---

## B — Idle Listening without hold (target half; no caller)

Do **not** run the coexist sidecar for this prove (or stop `watch_gateway_hold.py` first).

1. Open Gateway:

```bash
/home/kg9ni/RadioPost/station-kg9ni/bin/start-radiopost-gateway.sh
```

2. Confirm: callsign **KG9NI-2**, modem **8915**, answer-on-open **off**, scan **off**.
3. Click **Start** while watching FLRig.
4. Leave **Listening** a few minutes, then **Stop**.

**Success:** badge Listening; linbpq **keeps scanning**.

**Result 2026-12-06:** dial **kept stepping**. Idle Listening alone does not park scan.

**Result 2026-12-06 ~17:01Z (gateway-early lease modem):** Listening as `KG9NI-2` on
`8915` **without** `watch_gateway_hold.py`; dial **kept stepping** (e.g. 10.143 → 10.147).
Stock linbpq unchanged. Inbound session-park still needs a caller or Air bench test (D / unit).

---

## C — Manual hold / release (mechanism; no caller)

```bash
/home/kg9ni/RadioPost-gateway/bin/prove-hold-release.sh
```

Type `YES`. Dial should **stop**; Enter → dial should **step** again.

**Result 2026-12-06:** hold/release works on this station.

---

## D — Inbound call to `KG9NI-2` (needs another station)

Use when a tester (or second radio) can call **`KG9NI-2`** on a registered channel
(~7.1013 MHz, Aether, 500 Hz here).

### D1 — Gap prove (shows why early-hold is needed)

1. Stop any `watch_gateway_hold.py` sidecar.
2. Gateway **Start** → Listening; confirm dial still **steps** (like B).
3. Caller calls `KG9NI-2` when the dial is on the registered channel.
4. Watch FLRig through connect/session.

**Record:** Did the dial keep stepping mid-session? Did the session complete?

### D2 — Interim prove (answering-window hold)

1. Stop Gateway answering.
2. Start coexist path:

```bash
/home/kg9ni/RadioPost-gateway/bin/start-gateway-coexist.sh
```

3. **Start** Gateway → dial should **park** (interim — not the target idle behavior).
4. Same inbound call to `KG9NI-2`.
5. After session / **Stop** → dial should **resume**.

**Record:** Session stable? Scan parked for whole Listening window? Sidecar log
`logs/watch-gateway-hold.log` and INTERLOCK watcher log look sane?

Optional aid only: SYSOP `RADIO 5 SCANSTOP` / `SCANSTART` — no linbpq restart.

---

## E — Interim answering-window hold (no caller)

**Not the target.** Parks scan for the whole Gateway Start→Stop window because
session-only hold is usually too late (Aether refuses hold when Connected).

```bash
/home/kg9ni/RadioPost-gateway/bin/start-gateway-coexist.sh
```

**Prove E:** Start → dial **stops**; Stop → dial **steps** again.

Sidecar: `bin/watch_gateway_hold.py` (default `GATEWAY_HOLD_MODE=listening`).  
Experimental: `GATEWAY_HOLD_MODE=session` (often refused mid-call).

---

## F — Not the end state yet

- True always-on dual-waiter (Listening + scanning together, hold only on `KG9NI-2` traffic)
  — needs upstream early-hold: [advocacy/feature-request-gateway-early-hold.md](advocacy/feature-request-gateway-early-hold.md)
- Leaving Gateway answering unattended for long periods
- Gateway “Scan these channels” beside BPQ scan
- Mercury/Data2G More modems (take-turns)
- Changing `bpq32.cfg` or restarting live modems
