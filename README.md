# RadioPost Gateway (KG9NI station)

Local project for **setting up and running RadioPost Gateway** on this OptiPlex.
Not for changing RadioPost / Aether / linbpq source. Do not restart linbpq or live modems
from this project unless Ernie asks.

## What RadioPost Gateway is

A **separate application** from the RadioPost client:

| Piece | Role |
| --- | --- |
| **RadioPost** (client) | Your mailbox: write, call, Listen for P2P |
| **RadioPost Gateway** | Answers other amateurs as `KG9NI-1`, passes sessions to their post offices |

Upstream docs:

- Manual Part 3: `/home/kg9ni/RadioPost/docs/manual/manual.md` (from §16)
- Operator guide: `/home/kg9ni/RadioPost/docs/user/gateway.md`
- Releases: https://github.com/KK4ODA/RadioPost/releases (installer **RadioPost Gateway**)

On this box it is already present as an AppImage and a launcher (see below).

## Findings (this station)

1. **App exists and is installed.**  
   - AppImage: `/home/kg9ni/RadioPost/station-kg9ni/apps/RadioPost.Gateway_0.1.0-beta.48_amd64.AppImage`  
   - Launcher: `radiopost-gateway` → `station-kg9ni/bin/start-radiopost-gateway.sh`  
   - CLI/tools binary: `station-kg9ni/tools/radiopost-tools-linux-x64/radiopost-gateway`  
   - Data home already started: `~/.radiopost-gateway/` (`gateway.json`, `key.hex`, log)

2. **Modem address on this box is not the default.**  
   Manual default is `ws://127.0.0.1:8515/v1`. Here Aether control is **`ws://127.0.0.1:8915/v1`**
   (8515 is used by ARDOP). linbpq uses Aether’s host port `8900`.

3. **Client must be enrolled first.** Gateway registers through `~/.radiopost` under your account.

4. **Aether regulatory profile is `none` here.** Tick **The modem does not check the band rules: I do**
   and keep channels legal yourself.

5. **Do not enable answering or dual scan until ready.** linbpq/flrig already move the dial;
   leave **Answer calls when the app opens** clear and **Scan these channels** clear on day one.

6. **Mercury/Data2G for the gateway** are optional later (More modems). First pass: Aether only.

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
