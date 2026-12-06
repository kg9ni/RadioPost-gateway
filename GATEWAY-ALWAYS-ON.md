# Gateway always-on — how we move forward (2026-12-06)

Ernie’s pick: keep building toward **Listening as KG9NI-2** while linbpq
**keeps scanning**, and only park the dial when a call for us appears.

## What we already know

| Fact | Meaning |
| --- | --- |
| Idle Listening + scanning | **Works** — dial keeps stepping (proved) |
| Manual `radio.hold` / release | **Works** — dial parks / resumes |
| Hold after “someone called” | **Too late** — Aether refuses hold once Connecting |
| Whole-Listening hold (sidecar) | **Works as interim** — but parks scan whenever Gateway is Started |
| linbpq BUSY→scan lock (coexist 0001) | **Failed on air** — Aether energy BUSY flaps; dial never leaves a busy channel |
| linbpq PTT bridge (coexist 0002) | **Helps mid-TX gaps** — does **not** replace early hold for inbound |

So Unlock B in the old TARGET sense (treat every BUSY like PENDING) is **withdrawn**.
The missing piece remains: **PENDING / hold at the first inbound moment for a
control-API claimed callsign (`KG9NI-2`)**, while the modem is still Idle (or
before Connecting refuses hold).

## The real unlock (local first)

We already run a modified Aether: `aetherd-lease-test` (branch `ernie/radio-lease`
in `/home/kg9ni/src/aether-hf`) with `radio.hold` → host `PENDING`.

**Next build:** extend that lease modem so that when an **inbound** call is for a
callsign **claimed on the control API** (Gateway’s `KG9NI-2`):

1. Acquire the same lease semantics as `radio.hold` (host `PENDING`) **early** —
   while hold is still allowed.
2. Keep the dial parked for the session.
3. Release (CANCELPENDING) when the Gateway session / claim ends.
4. Idle Listening with a claim but **no** call must **not** hold (scan keeps stepping).

That is the same ask as [advocacy/feature-request-gateway-early-hold.md](advocacy/feature-request-gateway-early-hold.md),
done first on **our fork** so the station can move without waiting on upstream.

Upstream advocacy paste stays optional / soft (see station external-fork stance).

## What Ernie can do while that is built

No radio traffic required for the coding work. When ready to prove:

1. Everyday stock linbpq scanning (visible terminal).
2. Lease Aether on 8900/8915 (already usual on this box when lease stack is up).
3. Gateway **Listening** as `KG9NI-2` on `ws://127.0.0.1:8915/v1` — **without**
   the interim `watch_gateway_hold.py` listen-hold sidecar.
4. Confirm dial **still steps** while Listening idle.
5. When someone calls `KG9NI-2` (or a controlled bench inbound): dial should park
   in time; after session, dial resumes.

Until the fork emits early PENDING, step 5 will still fail the same way as before.

## Code hooks (lease Aether fork) — landed in tree

Tree: `/home/kg9ni/src/aether-hf` branch `ernie/radio-lease`  
Live binary today: `/home/kg9ni/AetherBench/radio-lease/aetherd-lease-test`  
**New build (not swapped yet):** `…/aetherd-lease-test.gateway-early`

| Area | Change |
| --- | --- |
| `radio_hold.rs` | `radio_hold_for_session` — control owner may hold while Connecting/Connected; `auto_session` clears on session end |
| `claims.rs` `note_owner` | Inbound for a control claim → session lease (host PENDING) |
| `claims.rs` `connect_for` | Control outbound → session lease |
| `station.rs` `session_ended` | `radio_release_auto_session` so Idle Listening does not keep the dial parked |

Unit tests in `radio_hold` passed (4/4).

### Quiet-window swap (needs Ernie OK — restarts Aether lease modem only, not linbpq)

```bash
# 1. Confirm linbpq stays up (do not stop it)
pgrep -a -f 'linbpq64'

# 2. Install staged binary over the live lease name, then restart lease Aether only
cd /home/kg9ni/AetherBench/radio-lease
cp -a aetherd-lease-test aetherd-lease-test.bak-$(date -u +%Y%m%dT%H%M%SZ)
install -m 0755 aetherd-lease-test.gateway-early aetherd-lease-test
bash swap-out.sh   # or stop lease modem only
bash swap-in.sh    # brings lease modem back on 8900/8915

# 3. Gateway Listening as KG9NI-2 on ws://127.0.0.1:8915/v1
#    Do NOT run watch_gateway_hold.py listen-hold for this prove.
# 4. Idle: dial should still step. Inbound to KG9NI-2: dial should park for the session.
```

**Honest limit:** session lease starts when the session/call is owned (Connected / outbound Connecting). Host arrival `PENDING` (scans=true) still covers much of the inbound frame; the new lease covers the **session** so the dial does not walk after CANCELPENDING of the arrival.

### Proved on air (2026-12-06)

| Check | Result |
| --- | --- |
| Idle Gateway Listening + linbpq scan (no listen-hold sidecar) | **PASS** — dial stepped |
| Inbound to `KG9NI-2` parks dial for session | **PASS** — KK4ODA; scan parked, session OK, scan resumed |
| Non-scanning inbound + file attachment | **PASS** |
| First hearability tip | If scan is mid-hop, a manual `SCANSTOP` can help catch the first call; with scanning on, the lease path still parked correctly on the live try |

Bench without HF (still useful): `cargo test -p aetherd a_program_on_the_control_api_speaks_for_the_station_too`.

**Everyday path now:** lease `aetherd-lease-test` + Gateway on `8915` as `KG9NI-2` + stock
linbpq. Prefer **not** running the interim `watch_gateway_hold.py` listen-hold sidecar —
that was the stopgap before session lease / early park worked on air.

## Not next

- Re-applying BUSY→ConnectPending as the Gateway solution.
- Making listen-hold the permanent always-on mode.
- Auto-restarting linbpq from this project.
