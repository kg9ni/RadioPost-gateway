# RadioPost Gateway (KG9NI station)

Local project for **setting up and running RadioPost Gateway** on this OptiPlex.
Not for changing RadioPost / Aether / linbpq source. Do not restart linbpq or live modems
from this project unless Ernie asks.

## Target model (where we are headed)

**Always-on Gateway beside always-scanning linbpq** — see [TARGET.md](TARGET.md):

1. linbpq always runs and keeps scanning.
2. Gateway stays **Listening** as `KG9NI-2`.
3. A call to `KG9NI-2` is Gateway’s (“oh, that’s me”).
4. **Then** hold → session → release → linbpq continues.

We are **not** fully there yet. Aether refuses `radio.hold` once Connecting/Connected, so
session-only hold is usually too late for inbound. Today’s sidecar **interim** parks the
scan for the whole Gateway **Start→Stop** window — useful when watching, not the end state.

**How we move forward:** [GATEWAY-ALWAYS-ON.md](GATEWAY-ALWAYS-ON.md) (local early
PENDING on the lease Aether fork; linbpq BUSY lock withdrawn).

## Informed by the client coexistence work

Gateway bring-up sits beside the same linbpq station the **RadioPost client** already
shares with Aether. Read [COEXISTENCE.md](COEXISTENCE.md) and [TARGET.md](TARGET.md)
before changing modem, scan, answering, or lease-related settings.

Station twin docs (do not edit upstream RadioPost for station ops):

- `/home/kg9ni/RadioPost/station-kg9ni/COEXISTENCE.md`
- `/home/kg9ni/RadioPost/station-kg9ni/GATEWAY-SETUP.md`
- `/home/kg9ni/RadioPost-learn/lessons/06-aether-radio-lease.md`

## What RadioPost Gateway is

A **separate application** from the RadioPost client:

| Piece | Role |
| --- | --- |
| **RadioPost** (client) | Your mailbox: write, call, Listen for P2P |
| **RadioPost Gateway** | Answers other amateurs as `KG9NI-2`, passes sessions to their post offices |

Upstream docs:

- Manual Part 3: `/home/kg9ni/RadioPost/docs/manual/manual.md` (from §16)
- Operator guide: `/home/kg9ni/RadioPost/docs/user/gateway.md`
- Releases: https://github.com/KK4ODA/RadioPost/releases (installer **RadioPost Gateway**)

On this box it is already present as an AppImage and a launcher (see below).

## Findings (this station)

1. **App exists and is installed.**  
   - AppImage: `/home/kg9ni/RadioPost/station-kg9ni/apps/RadioPost.Gateway_0.1.0-beta.51_amd64.AppImage`  
   - Launcher: `radiopost-gateway` → `station-kg9ni/bin/start-radiopost-gateway.sh`  
   - CLI/tools binary: `station-kg9ni/tools/radiopost-tools-linux-x64/radiopost-gateway`  
   - Data home already started: `~/.radiopost-gateway/` (`gateway.json`, `key.hex`, log)

2. **Modem address on this box is not the default.**  
   Manual default is `ws://127.0.0.1:8515/v1`. Here Aether control is **`ws://127.0.0.1:8915/v1`**
   (8515 is used by ARDOP). linbpq uses Aether’s host port `8900`. Same two-door model as the client.

3. **Client must be enrolled first.** Gateway registers through `~/.radiopost` under your account.

4. **Aether regulatory profile is `none` here.** Tick **The modem does not check the band rules: I do**
   and keep channels legal yourself.

5. **Do not enable answering or dual scan until ready.** linbpq/flrig already move the dial;
   leave **Answer calls when the app opens** clear and **Scan these channels** clear on day one.

6. **Mercury/Data2G for the gateway** are optional later (More modems). First pass: Aether only.
   Client take-turns scripts steal those TNCs from linbpq — same constraint if Gateway ever uses them.

7. **Gateway needs hold for inbound; early-hold is the unlock.** Client lease + INTERLOCK
   watcher are proven. Gateway interim = hold for answering window; target = hold only when
   `KG9NI-2` traffic appears — see [TARGET.md](TARGET.md) and advocacy early-hold draft.

## Move forward (proves + interim)

Follow [PROVE.md](PROVE.md). You are **not** stuck without a caller for A–C and E:

| Step | What | Script / action |
| --- | --- | --- |
| A | Read-only stack check | `bin/check-gateway-stack.sh` |
| B | Idle **Listening** while linbpq scans (no sidecar hold) | Gateway **Start** while watching, then **Stop** |
| C | Hold → release (manual “business at hand”) | `bin/prove-hold-release.sh` |
| E | **Interim:** hold for whole answering window | `bin/start-gateway-coexist.sh` + sidecar |
| D | Real inbound to `KG9NI-2` | Arranged tester — checklist in PROVE.md §D |

**linbpq protection:** launchers and sidecars never restart the node. Interim hold parks
the dial for Gateway **Start→Stop** only when that coexist path is used — not the target
always-on dual-waiter model.

## Start the window (safe)

Does **not** restart linbpq or Aether:

```bash
/home/kg9ni/RadioPost/station-kg9ni/bin/start-radiopost-gateway.sh
```

Or menu / `radiopost-gateway` if that launcher points at the same script.

## Setup checklist

Follow [SETUP.md](SETUP.md) (station-specific). Official step-by-step is also in
`station-kg9ni/GATEWAY-SETUP.md` and the manual Part 3.

## Related folders

| Path | What |
| --- | --- |
| `/home/kg9ni/RadioPost` | Source + manual |
| `/home/kg9ni/RadioPost/station-kg9ni` | OptiPlex ops notes, AppImages, launchers |
| `/home/kg9ni/RadioPost-learn` | Learning lessons (client + gateway basics) |
| `~/.radiopost` | Client home (needed for registration) |
| `~/.radiopost-gateway` | Gateway home |
