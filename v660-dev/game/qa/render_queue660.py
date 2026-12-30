"""Local FIFO for all Tarnow Walk GPU launchers. Never run with a private fallback."""
from contextlib import contextmanager, ExitStack
import ctypes as C
from ctypes import wintypes as W
import math
import os
from pathlib import Path
import re
import sys
import time
from uuid import uuid4

# Shared by checkouts, packaged tools and agents with different TEMP/APPDATA.
# The path must be on the same local filesystem for every participant.
ROOT = (Path(os.environ["SystemDrive"] + "/workspace") if os.name == "nt"
        else Path.home() / ".cache") / "TarnowWalk-RenderQueue"
TICKET = re.compile(r"[0-9]{16}-[0-9]+-(preview|background|interactive)-[0-9a-f]{32}\.ticket")
LEGACY = r"Local\TarnowWalk660Background"


@contextmanager
def _hold(path):
    """Exclusive open. The OS releases ownership on the last handle close."""
    if os.name == "nt":
        k = C.WinDLL("kernel32", use_last_error=True)
        create = k.CreateFileW
        create.argtypes = [W.LPCWSTR, W.DWORD, W.DWORD, W.LPVOID, W.DWORD, W.DWORD, W.HANDLE]
        create.restype = W.HANDLE
        # OPEN_ALWAYS, no sharing. A second opener can distinguish contention
        # from a missing permission. Do not follow reparse points.
        handle = create(str(path), 0xC0000000, 0, None, 4, 0x00200080, None)
        if handle == W.HANDLE(-1).value:
            error = C.get_last_error()
            if error != 32:
                raise C.WinError(error)
            yield None
            return
        try:
            yield handle
        finally:
            k.CloseHandle(W.HANDLE(handle))
    else:
        import fcntl
        with path.open("a+b") as f:
            try:
                fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                yield None
                return
            yield f.fileno()


def _pause(deadline, delay):
    if deadline is not None:
        delay = min(delay, deadline - time.monotonic())
        if delay <= 0:
            raise TimeoutError("Render queue timeout before launch")
    time.sleep(delay)


@contextmanager
def _gate(deadline):
    # Held only while assigning a number or inspecting the waiting list.
    ROOT.mkdir(parents=True, exist_ok=True)
    while True:
        with _hold(ROOT / "gate") as lock:
            if lock is not None:
                yield
                return
        _pause(deadline, 0.04)


def _live():
    active = []
    for path in ROOT.iterdir():
        if not TICKET.fullmatch(path.name):
            continue
        with _hold(path) as available:
            if available is None:
                active.append(path.name)
                continue
        # A dead launcher leaves a name, never a permanent lock. An inherited
        # ticket stays locked until the renderer itself has also exited.
        path.with_suffix(".ticket.pid").unlink(missing_ok=True)
        path.unlink(missing_ok=True)
    return sorted(active)


def status():
    with _gate(time.monotonic() + 5):
        return _live()


@contextmanager
def _compatibility(deadline):
    """Older Windows launchers test existence rather than mutex ownership."""
    if os.name != "nt":
        yield
        return
    k = C.WinDLL("kernel32", use_last_error=True)
    create = k.CreateMutexW
    create.argtypes = [W.LPVOID, W.BOOL, W.LPCWSTR]
    create.restype = W.HANDLE
    notified = False
    while True:
        C.set_last_error(0)
        guard = create(None, False, LEGACY)
        error = C.get_last_error()
        if not guard:
            raise C.WinError(error)
        try:
            if error != 183:
                yield
                return
        finally:
            k.CloseHandle(W.HANDLE(guard))
        if not notified:
            print("TW660 queue: waiting for legacy renderer", file=sys.stderr, flush=True)
            notified = True
        _pause(deadline, 0.25)


@contextmanager
def authorize(environment, pid):
    """Publish a grant bound to the exact child. Never trust a flag alone."""
    name = environment["TW660_RENDER_TICKET"]
    if not TICKET.fullmatch(name) or type(pid) is not int or pid <= 0:
        raise ValueError("Invalid GPU grant")
    with _gate(time.monotonic() + 5):
        live = _live()
        if not live or live[0] != name:
            raise RuntimeError("Renderer does not own the active ticket")
        proof = ROOT / (name + ".pid")
        with proof.open("x", encoding="ascii") as output:
            output.write(str(pid))
    try:
        yield
    finally:
        proof.unlink(missing_ok=True)


@contextmanager
def reserve(mode, timeout=None, *, environment=None):
    if mode not in ("preview", "background", "interactive"):
        raise ValueError(mode)
    if timeout is not None and (not math.isfinite(timeout) or timeout < 0):
        raise ValueError("Invalid queue timeout")
    start = time.monotonic()
    deadline = None if timeout is None else start + timeout
    path = None
    try:
        with ExitStack() as owner:
            with _gate(deadline):
                live = _live()
                number = int(live[-1].split("-")[0]) + 1 if live else 1
                name = f"{number:016d}-{os.getpid()}-{mode}-{uuid4().hex}.ticket"
                path = ROOT / name
                handle = owner.enter_context(_hold(path))
                if handle is None:
                    raise RuntimeError("Cannot reserve render ticket")
                live.append(name)
            previous = None
            while True:
                position = live.index(name) + 1
                if position != previous:
                    print(f"TW660 queue: pid={os.getpid()} ticket={number} position={position}",
                          file=sys.stderr, flush=True)
                    previous = position
                if position == 1:
                    break
                _pause(deadline, 0.25)
                with _gate(deadline):
                    live = _live()
            with _compatibility(deadline):
                waited = time.monotonic() - start
                print(f"TW660 queue: granted ticket={number} waited={waited:.3f}s",
                      file=sys.stderr, flush=True)
                if environment is not None:
                    environment["TW660_RENDER_TICKET"] = name
                yield handle, waited
    finally:
        if path is not None:
            # Only the OS knows if an orphaned renderer still holds this file.
            # Leave recovery to the next scan if we cannot enter the gate.
            try:
                with _gate(time.monotonic() + 1):
                    _live()
            except OSError as error:
                print(f"TW660 queue cleanup deferred: {error}", file=sys.stderr)
