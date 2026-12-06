# RadioPost Gateway (KG9NI station)

Local project for **setting up and running RadioPost Gateway** on this OptiPlex.
Not for changing RadioPost / Aether / linbpq source. Do not restart linbpq or live modems
from this project unless Ernie asks.

## Target model (met locally on lease Aether)

**Always-on Gateway beside always-scanning linbpq** — see [TARGET.md](TARGET.md):

1. linbpq always runs and keeps scanning.
2. Gateway stays **Listening** as `KG9NI-2`.
3. A call to `KG9NI-2` is Gateway’s (“oh, that’s me”).
4. **Then** hold → session → release → linbpq continues.

**Live PASS 2026-12-06** (KK4ODA → `KG9NI-2`): idle Listening + scan; inbound parked;
session (incl. attachment) OK; scan resumed — on `aetherd-lease-test`, **without** the
interim listen-hold sidecar. Everyday how-to: [STATION-EVERYDAY.md](STATION-EVERYDAY.md).

Stock upstream aetherd may still need the same session-lease shape; we keep the fork.
Old interim: `bin/start-gateway-coexist.sh` + `watch_gateway_hold.py` (whole Listening hold).

Details: [GATEWAY-ALWAYS-ON.md](GATEWAY-ALWAYS-ON.md), [PROVE.md](PROVE.md) §D.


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

## Everyday start (preferred)

Does **not** restart linbpq. Brings lease Aether + INTERLOCK if needed, opens Gateway,
**no** interim listen-hold sidecar:

```bash
/home/kg9ni/RadioPost-gateway/bin/start-gateway-everyday.sh
```

Window only (stack already up):

```bash
/home/kg9ni/RadioPost/station-kg9ni/bin/start-radiopost-gateway.sh
```

## Proves (reference)

Follow [PROVE.md](PROVE.md). §D live inbound **PASS** 2026-12-06.

| Step | What | Script / action |
| --- | --- | --- |
| Everyday | Dual waiter | `bin/start-gateway-everyday.sh` |
| A | Read-only stack check | `bin/check-gateway-stack.sh` |
| B | Idle Listening while linbpq scans | Gateway **Start** (no sidecar) |
| C | Manual hold → release | `bin/prove-hold-release.sh` |
| D | Real inbound to `KG9NI-2` | **PASS** — see PROVE.md §D |
| E | **Interim** whole-Listening hold | `bin/start-gateway-coexist.sh` (stopgap only) |

**linbpq protection:** launchers never restart the node.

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
