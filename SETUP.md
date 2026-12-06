# Setup checklist — KG9NI-2

Do these yourself in the Gateway window. Do **not** leave the gateway answering unattended
until you have watched a quiet period. This does not restart linbpq.

Station coexistence: [COEXISTENCE.md](COEXISTENCE.md). Target always-on model: [TARGET.md](TARGET.md).

## Before you start

1. Client enrolled ([RadioPost-learn](../RadioPost-learn/lessons/02-enroll-account.md) or
   `station-kg9ni/CLIENT-SETUP.md`).
2. Open the Gateway:

```bash
/home/kg9ni/RadioPost/station-kg9ni/bin/start-radiopost-gateway.sh
```

## Step 1 — The gateway

1. Click **Set up the gateway** if asked.
2. **Callsign:** `KG9NI-2` (SSID; not plain `KG9NI`, and not `KG9NI-1` — that is the linbpq BBS).
3. **Modem:** `ws://127.0.0.1:8915/v1` (**not** 8515).
4. **More modems:** leave empty (Aether only this pass).
5. **Country:** `US`.
6. Tick **The modem does not check the band rules: I do** (Aether profile is `none` here).
7. Clear **Answer calls when the app opens** until you are ready to watch. Use **Start** later.
8. Set reporting / copies as you prefer; click **Save**.

Success: a gateway key appears under the form (`~/.radiopost-gateway/key.hex` already may exist).

## Step 2 — Registration

1. Leave **RadioPost app's home** as default (`~/.radiopost`).
2. Pick your enrolled **Account**.
3. Add **Channels** you will guard (MHz, modem Aether, bandwidth 500 or 2300). Keep them legal.
4. Leave **Scan these channels** clear for now (linbpq/flrig already scan).
5. Click **Register with …** when the account is ready.

Success: gateway shows registered; post office lists `KG9NI-2`.

## Starting answering (when you choose)

1. Confirm linbpq is healthy.
2. Click **Start** in RadioPost Gateway only when you can watch the air.
3. Prefer dials that will not fight a BPQ scan you care about in that moment.

## Out of scope this pass

- Mercury / Data2G as More modems
- Changing `bpq32.cfg`
- Restarting aetherd or linbpq
- Enabling gateway scan beside BPQ scan
- Wiring Gateway through the client lease stack (`:8615`, interlock watcher) until we know it is needed
