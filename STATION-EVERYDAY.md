# Everyday dual-waiter (KG9NI)

**Goal:** linbpq keeps scanning; RadioPost Gateway stays Listening as **KG9NI-2**;
a call to `KG9NI-2` parks the dial, runs the session, then scan resumes.

**Live PASS:** 2026-12-06 with KK4ODA (scanning on + attachment). See [PROVE.md](PROVE.md) §D.

## What must be running

| Piece | Role |
| --- | --- |
| linbpq | BBS / scan (host door `:8900`) — you start this yourself |
| `aetherd-lease-test` | Lease Aether on `:8900` / `:8915` (session park for Gateway) |
| INTERLOCK watcher | Keeps PORT 5 attached while the radio is held |
| RadioPost Gateway | Listening as `KG9NI-2` on `ws://127.0.0.1:8915/v1` |

Do **not** run `watch_gateway_hold.py` for everyday use — that was the interim
“park scan for whole Listening” stopgap. The lease modem handles park on real
`KG9NI-2` traffic.

## Desktop launchers (after reboot)

Cheat sheet on the Desktop: **`KG9NI Dual-Waiter Reboot Order.txt`**

| Order | Desktop launcher |
| --- | --- |
| 1 | **flrig** |
| 2 | **linbpq64** |
| 3 | Your usual BPQ modems (Mercury, Data2G, …) |
| 4 | **Aether HF Lease Start** (not “Modem Only”) |
| 5 | **RadioPost Gateway Everyday** → then click **Start** in the window |
| Optional | **RadioPost Lease Start** (client mailbox) |
| Optional | **INTERLOCK Watcher Start** (also auto-started by Gateway Everyday) |

## Start from a terminal (safe — does not restart linbpq)

1. Make sure linbpq is already up.
2. Run:

```bash
/home/kg9ni/RadioPost-gateway/bin/start-gateway-everyday-desktop.sh
```

3. In Gateway: callsign **KG9NI-2**, modem **`ws://127.0.0.1:8915/v1`**, Answer-on-open **off**, Gateway scan **off**.
4. Click **Start** → badge **Listening**.
5. Success while idle: FLRig dial **keeps stepping**. Success on inbound: dial **parks**, session runs, dial **steps** again after.

Window-only (Aether already up):  
`/home/kg9ni/RadioPost/station-kg9ni/bin/start-radiopost-gateway.sh`

## What not to use for everyday

| Script | When |
| --- | --- |
| `bin/start-gateway-coexist.sh` | **Interim only** — holds for whole Start→Stop Listening window |
| Modem `127.0.0.1:8615` for Gateway | Same interim listen-hold tradeoff — prefer raw `8915` |

## Published copies (optional)

On GitHub under **kg9ni** only (not Facundo’s upstream):

- https://github.com/kg9ni/aether-hf/tree/ernie/radio-lease  
- https://github.com/kg9ni/RadioPost-gateway  
- https://github.com/kg9ni/linbpq-coexist  

## Hard rules

- Do not restart linbpq from these scripts.
- Do not leave Gateway answering unwatched until you are comfortable with a soak.
- Mercury/Data2G remain take-turns until those modems have a second door.
