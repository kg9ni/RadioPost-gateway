# Gateway More modems — clerk RP faces (nirvana)

Primary Modem: `ws://127.0.0.1:8915/v1`.

Gateway AppImage needs **RPMI host:port**, not `mercury://` URLs.

1. Clerks up, then: `/home/kg9ni/linbpq-coexist/bin/start-clerk-rpmi-adapters.sh`
2. More modems:

```
127.0.0.1:18620
127.0.0.1:18621
127.0.0.1:18622
127.0.0.1:18623
```

| RPMI | Clerk face |
| --- | --- |
| 18620 | Mercury `:28300` |
| 18621 | Data2G `:29200` |
| 18622 | OpenNMS `:29300` |
| 18623 | ION `:28700` |

Do **not** use `8620` — that is the RadioPost lease panel. `8615` is the Aether client adapter.

These `1862x` listeners are the **author’s** `radiopost-vara` / `radiopost-mercury`
binaries aimed at **our clerk faces** — not a second kind of RPMI, and not the old
exclusive adapters (`8612` → real `:9200`). Plain map:
[CLERK-RPMI-PORTS.txt](CLERK-RPMI-PORTS.txt)
(Desktop: **Modems/KG9NI-CLERK-RPMI-PORTS.txt**).

3. Gateway: Stop → Start Listening. Status should stay up (not “waiting for adapter”).
