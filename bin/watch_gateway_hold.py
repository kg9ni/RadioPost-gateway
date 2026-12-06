#!/usr/bin/env python3
"""INTERIM answering-window hold for RadioPost Gateway beside linbpq.

Target model (TARGET.md): Gateway stays Listening while linbpq keeps scanning;
hold only when inbound to KG9NI-2 appears, then release. That needs upstream
early-hold before Aether Connecting — see advocacy/feature-request-gateway-early-hold.md.

Hard timing fact (Aether radio_hold.rs): radio.hold is refused once the modem is
Connecting / Connected / Disconnecting. So holding only when gateway.log says
"{callsign} called" is usually **too late** for inbound.

This sidecar is the **interim** only (same idea as radiopost-aether listen-hold):
  hold while Gateway is **Listening**, release on Stop.
That parks linbpq scan for the whole answering window — not the always-on target.

Modes (env GATEWAY_HOLD_MODE)
-----------------------------
  listening  (default, interim)  hold on "listening as …"; release on "stopped answering"
  session    (experimental)      call/session log lines — often too late

Does **not** start/stop/restart linbpq, aetherd, or Gateway.
INTERLOCK watcher (watch_radio_hold_interlock.py) still ATTACHes PORT 5 on hold.

Usage
-----
  python3 watch_gateway_hold.py
  python3 watch_gateway_hold.py --once-hold
  GATEWAY_HOLD_MODE=session python3 watch_gateway_hold.py

Env
---
  AETHER_URL              default ws://127.0.0.1:8915/v1
  GATEWAY_LOG             default ~/.radiopost-gateway/gateway.log
  GATEWAY_HOLD_MODE       listening | session (default listening)
  GATEWAY_HOLD_AFTER_S    seconds after Stop/session end before release (default 5; 0=now)
"""

from __future__ import annotations

import argparse
import asyncio
import json
import os
import re
import sys
import time
from pathlib import Path

import websockets

AETHER_URL = os.environ.get("AETHER_URL", "ws://127.0.0.1:8915/v1")
GATEWAY_LOG = Path(
    os.environ.get(
        "GATEWAY_LOG",
        str(Path.home() / ".radiopost-gateway" / "gateway.log"),
    )
)
HOLD_AFTER_S = int(os.environ.get("GATEWAY_HOLD_AFTER_S", "5"))
HOLD_MODE = os.environ.get("GATEWAY_HOLD_MODE", "listening").strip().lower()

TS = re.compile(r"^\d{4}-\d{2}-\d{2}T[^ ]+Z\s+")

# listening mode
LISTEN_HOLD = re.compile(r"^listening as\s+", re.I)
LISTEN_RELEASE = re.compile(r"^stopped answering$", re.I)

# session mode (often too late for inbound)
SESSION_HOLD = [
    re.compile(r".+\scalled$", re.I),
    re.compile(r".+\scalled on\s+", re.I),
    re.compile(r"a call may be arriving", re.I),
    re.compile(r"a call arriving on\s+", re.I),
    re.compile(r"^calling\s+\S+", re.I),
    re.compile(r"the scan holds", re.I),
]
SESSION_RELEASE = [
    re.compile(r"the session with .+ is over", re.I),
    re.compile(r"the session with .+ ended:", re.I),
    re.compile(r"aborting the session with\s+", re.I),
    re.compile(r"^stopped answering$", re.I),
]
SESSION_IGNORE = [
    re.compile(r"^listening as\s+", re.I),
    re.compile(r"^status:\s+reported", re.I),
    re.compile(r"RadioPost Gateway .+ starts", re.I),
    re.compile(r"waiting for the modem", re.I),
    re.compile(r"keys and revocations kept", re.I),
    re.compile(r"called on .+ while another session", re.I),
]


def log(msg: str) -> None:
    print(f"{time.strftime('%H:%M:%S')}  {msg}", flush=True)


def body(line: str) -> str:
    return TS.sub("", line.strip())


def classify(line: str) -> str | None:
    text = body(line)
    if not text:
        return None

    if HOLD_MODE == "listening":
        if LISTEN_HOLD.search(text):
            return "hold"
        if LISTEN_RELEASE.search(text):
            return "release"
        return None

    # session mode
    for pat in SESSION_IGNORE:
        if pat.search(text):
            return None
    for pat in SESSION_HOLD:
        if pat.search(text):
            return "hold"
    for pat in SESSION_RELEASE:
        if pat.search(text):
            return "release"
    return None


async def recv_until_id(ws, want: str, timeout: float = 10.0) -> dict:
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        raw = await asyncio.wait_for(ws.recv(), timeout=max(0.1, deadline - time.monotonic()))
        msg = json.loads(raw)
        if msg.get("id") == want:
            return msg
    raise TimeoutError(f"no reply for id={want}")


class Lease:
    def __init__(self) -> None:
        self.ws = None
        self.held = False
        self._drain_task: asyncio.Task | None = None
        self._id = 0

    def _next_id(self) -> str:
        self._id += 1
        return str(self._id)

    async def _drain(self) -> None:
        assert self.ws is not None
        try:
            while True:
                await self.ws.recv()
        except Exception:
            return

    async def connect(self) -> None:
        if self.ws is not None:
            return
        self.ws = await websockets.connect(AETHER_URL, ping_interval=20, ping_timeout=120)
        hid = self._next_id()
        await self.ws.send(
            json.dumps({"id": hid, "method": "hello", "params": {"app": "gateway-hold-watch"}})
        )
        hello = await recv_until_id(self.ws, hid)
        if "error" in hello or not hello.get("ok", True):
            await self.close()
            raise RuntimeError(f"hello failed: {hello}")
        self._drain_task = asyncio.create_task(self._drain())
        log(f"Aether control connected ({AETHER_URL})")

    async def _pause_drain(self) -> None:
        if self._drain_task:
            self._drain_task.cancel()
            try:
                await self._drain_task
            except asyncio.CancelledError:
                pass
            self._drain_task = None

    async def hold(self, reason: str) -> None:
        await self.connect()
        if self.held:
            log(f"already held ({reason})")
            return
        assert self.ws is not None
        await self._pause_drain()
        hid = self._next_id()
        await self.ws.send(
            json.dumps(
                {
                    "id": hid,
                    "method": "radio.hold",
                    "params": {"reason": reason[:120]},
                }
            )
        )
        reply = await recv_until_id(self.ws, hid)
        self._drain_task = asyncio.create_task(self._drain())
        if "error" in reply or not reply.get("ok", True):
            log(f"radio.hold refused: {reply}")
            return
        self.held = True
        log(f"radio.hold OK — {reason}")

    async def release(self, why: str) -> None:
        if not self.held or self.ws is None:
            log(f"release skipped (not held) — {why}")
            self.held = False
            return
        await self._pause_drain()
        try:
            hid = self._next_id()
            await self.ws.send(json.dumps({"id": hid, "method": "radio.release"}))
            reply = await recv_until_id(self.ws, hid)
            log(f"radio.release OK — {why} ({reply.get('ok', reply)})")
        except Exception as exc:
            log(f"radio.release via drop — {why} ({exc})")
        self.held = False
        await self.close()

    async def close(self) -> None:
        await self._pause_drain()
        if self.ws is not None:
            try:
                await self.ws.close()
            except Exception:
                pass
            self.ws = None
        if self.held:
            log("lease cleared by closing control socket")
        self.held = False


async def follow_log(lease: Lease) -> None:
    log(f"mode={HOLD_MODE} watching {GATEWAY_LOG}")
    if HOLD_MODE == "listening":
        log("INTERIM: Listening → hold (scan parks); Stop → release — not target early-hold")
    else:
        log("WARN: session mode often too late for inbound (hold refused when Connected)")

    GATEWAY_LOG.parent.mkdir(parents=True, exist_ok=True)
    GATEWAY_LOG.touch(exist_ok=True)
    release_task: asyncio.Task | None = None

    async def delayed_release(why: str) -> None:
        if HOLD_AFTER_S > 0:
            log(f"will release in {HOLD_AFTER_S}s — {why}")
            await asyncio.sleep(HOLD_AFTER_S)
        await lease.release(why)

    with GATEWAY_LOG.open("r", encoding="utf-8", errors="replace") as fh:
        fh.seek(0, os.SEEK_END)
        while True:
            line = fh.readline()
            if not line:
                await asyncio.sleep(0.25)
                continue
            action = classify(line)
            if action is None:
                continue
            text = body(line)
            log(f"log: {text}")
            if action == "hold":
                if release_task and not release_task.done():
                    release_task.cancel()
                    try:
                        await release_task
                    except asyncio.CancelledError:
                        pass
                    release_task = None
                    log("cancelled pending release — still answering / new business")
                await lease.hold(text)
            elif action == "release":
                if release_task and not release_task.done():
                    release_task.cancel()
                    try:
                        await release_task
                    except asyncio.CancelledError:
                        pass
                release_task = asyncio.create_task(delayed_release(text))


async def once_hold() -> int:
    lease = Lease()
    await lease.hold("watch_gateway_hold --once-hold")
    log("Press Enter to release…")
    await asyncio.to_thread(sys.stdin.readline)
    await lease.release("operator Enter")
    return 0


async def main_async(once: bool) -> int:
    if HOLD_MODE not in ("listening", "session"):
        log(f"bad GATEWAY_HOLD_MODE={HOLD_MODE!r} (use listening|session)")
        return 2
    if once:
        return await once_hold()
    lease = Lease()
    try:
        await follow_log(lease)
    except KeyboardInterrupt:
        await lease.release("watcher interrupted")
        return 0
    finally:
        if lease.held:
            await lease.release("watcher exit")
        await lease.close()
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--once-hold",
        action="store_true",
        help="take a live hold now; Enter releases (does not follow the log)",
    )
    args = ap.parse_args()
    try:
        return asyncio.run(main_async(args.once_hold))
    except KeyboardInterrupt:
        return 0


if __name__ == "__main__":
    raise SystemExit(main())
