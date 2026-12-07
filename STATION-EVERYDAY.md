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

**One modem closed / restarted** (not a full reboot): Desktop **`Modems/KG9NI-MODEM-RESTART-CHEATSHEET.txt`**
(same text in this repo as [MODEM-RESTART-CHEATSHEET.txt](MODEM-RESTART-CHEATSHEET.txt)).

**Clerk RPMI vs real modem / old adapters:** Desktop **`Modems/KG9NI-CLERK-RPMI-PORTS.txt`**
([CLERK-RPMI-PORTS.txt](CLERK-RPMI-PORTS.txt) here).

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

## Clerk faces (everyday nirvana)

When second-door clerks are up ([linbpq-coexist/NIRVANA.md](/home/kg9ni/linbpq-coexist/NIRVANA.md)):

- linbpq answers **KG9NI-1** on clerk BPQ faces (and Aether `:8900`).
- Gateway answers **KG9NI-2** on Aether `:8915` **plus** More modems → clerk RP faces
  (see [GATEWAY-MORE-MODEMS-CLERKS.md](GATEWAY-MORE-MODEMS-CLERKS.md)).
- Optional: Desktop **RadioPost P2P All Clerk Faces** — one client window per modem as
  **KG9NI-3** Listen for P2P (companion off on clerk faces). Bare **KG9NI** stays with linbpq.
- **Only one TX at a time** (clerk owner + INTERLOCK). Many Listen doors are fine.

Port 7 Data2G 0.6.1 stays linbpq-only (no RadioPost).

## Other modem languages (borrow when clerks are down)

If a modem is **not** behind a clerk, idle default stays Aether dual-waiter. Borrow that
TNC for the contact only; **Aether** parks the dial / INTERLOCK.

| Desktop | Modem for the contact | After |
| --- | --- | --- |
| **RadioPost Borrow Modem (Aether lease)** | see banner / [GATEWAY-BORROW-MODEMS.md](GATEWAY-BORROW-MODEMS.md) | Modem → `127.0.0.1:8615` |
| **RadioPost Mercury Borrow** | `mercury://127.0.0.1:8300` | same |
| **RadioPost Data2G Borrow** | `data2g://127.0.0.1:9200` | same |

## AppImage updates

Desktop → **RadioPost AppImage UPD8** (`~/update-radiopost-appimages.sh`) installs
the newest GitHub release Gateway + Client AppImages into
`~/RadioPost/station-kg9ni/apps/`. Everyday / Gateway start scripts pick the newest
file. Does **not** restart linbpq. (Lease fork rebuild: **RadioPost Lease UPD8**.)

## Hard rules

- Do not restart linbpq from these scripts.
- Do not leave Gateway answering unwatched until you are comfortable with a soak.
- With clerks up, do **not** point Gateway/client at the **real** modem ports (`8300`,
  `9200`, …) — use clerk RP faces instead.
