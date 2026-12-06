# Field note for Facundo / KK4ODA — KG9NI-2 Gateway beside always-on linbpq

**Audience:** Facundo (KK4ODA), RadioPost / Aether  
**Tone:** grateful field note — you owe nothing; no attribution or credit needed  
**Paste-ready body:** [paste-kg9ni-2-beside-linbpq-BODY.txt](paste-kg9ni-2-beside-linbpq-BODY.txt)  
**Optional title:** [paste-kg9ni-2-beside-linbpq-TITLE.txt](paste-kg9ni-2-beside-linbpq-TITLE.txt)

Use this when offering the station result as context (Discord, email, issue comment).
It is **not** a demand to change upstream. Longer gore lives in
`RadioPost-gateway/GATEWAY-ALWAYS-ON.md` and `PROVE.md` if ever useful.
Second-door drafts for other modems (Mercury, Data2G, …) live in
`RadioPost-learn/advocacy/` if he ever wants that detail later.

---

## Body (paste)

Hi Facundo — KG9NI here. Thanks again for being the **on-air test contact** today — you
called **KG9NI-2**, and that was the prove.

Quick field note from this OptiPlex station, in case any of it is useful. We work from
a **local fork / patch** for our own shack. You **owe us nothing** — not a reply, not a
design change, not a merge. **No attribution or credit needed** for anything below; take,
reshape, or set aside as you like.

### What we wanted

On one radio and one box:

1. **linbpq** stays up and keeps HF scanning / BBS work (`KG9NI-1` on Aether’s host door).
2. **RadioPost Gateway** stays **Listening** as **`KG9NI-2`** (control door).
3. A call to `KG9NI-2` is answered by Gateway (“oh, that’s me”).
4. The dial **parks** for that session, then **releases** so linbpq’s scan continues.
5. No restarting linbpq to “take turns.”

Aether’s two doors already make (1)–(3) possible. The sticky part was **dial ownership**:
idle Listening must not freeze the scan, but inbound to the Gateway claim must park in
time. Holding only after Gateway logs “someone called” was usually **too late** here —
`radio.hold` is refused once Connecting/Connected.

### What we did locally

- Gateway registered as **`KG9NI-2`** (BBS keeps **`KG9NI-1`**).
- Everyday modem for Gateway: Aether control **`ws://127.0.0.1:8915/v1`**; linbpq keeps host **`:8900`**.
- Extended our existing **radio-lease** Aether build so that when an inbound is for a
  callsign **claimed on the control API** (Gateway), the modem takes a **session lease**
  (host PENDING / park) early enough for the call, then **releases** when the session ends.
- Idle Listening with a claim but **no** call still leaves the dial free to step.

We are **not** asking you to ship that tomorrow. It is how this station runs today. If any
of the shape ever fits upstream Aether or Gateway, wonderful; if not, the fork stays our
problem.

### What we proved on air (2026-12-06 — your calls into `KG9NI-2`)

| Check | Result |
| --- | --- |
| Gateway Listening as `KG9NI-2` while linbpq scans | Dial kept stepping |
| Your inbound with our scanning on | Scan parked → session → scan resumed |
| Your non-scanning inbound + file attachment | Completed fine |

So on this box the utility is concrete: **unattended dual waiter** — BBS scan and
RadioPost Gateway both ready on Aether, without kicking linbpq offline.

### Other modems (same hope, not there yet)

**Aether** is the pattern that already works here for dual-waiter: two doors (host +
control) plus dial lease, so linbpq and Gateway can both listen and answer in Aether’s
language without kicking BPQ offline.

**Mercury, Data2G, and other VARA-style host ports** on this station today are usually
**one client at a time**. linbpq holds the command port; if RadioPost attaches, it steals
that port — take-turns, not side-by-side. That is the honest current reality. We are
**not** claiming those modems already coexist like Aether.

Long-term **hope**, if it ever fits those projects (or a thin station helper): a
**second door**, or clear busy/PENDING-style TX ownership in the same shape as Aether.
Then RadioPost could keep a small adapter per modem and **listen alongside** linbpq —
each answering traffic in that modem’s own protocol / “language” — without stopping BPQ.
Until then, take-turns or a local “rent never own” desk-clerk path is the only peaceful
option here. We are **not** asking anyone to redesign overnight.

RadioPost’s role in that picture stays small: adapters, plus the lease companion we
already use locally when a non-Aether modem carries the session. Soft drafts for
“second door” notes already live in our `RadioPost-learn/advocacy/` folder if you ever
want the longer gore later — optional, same terms: take / reshape / set aside; no credit
needed.

### Offer / where the work lives (optional)

Nothing here was pushed into your upstream trees. This stays on KG9NI forks / station
notes only. You owe nothing — look, ignore, or set aside as you like; no credit needed.

If you ever want to browse or try a copy:

- Aether radio-lease branch (session park for Gateway inbound beside scanning linbpq):
  https://github.com/kg9ni/aether-hf/tree/ernie/radio-lease
- RadioPost client branch (small lease-companion fix):
  https://github.com/kg9ni/RadioPost/tree/ernie/aether-radio-lease
- Station Gateway notes + this field note:
  https://github.com/kg9ni/RadioPost-gateway
- Local linbpq coexist experiments (extra context only):
  https://github.com/kg9ni/linbpq-coexist

Happy to share more detail or walk through any of it if useful — same terms.

73  
Ernie / KG9NI
