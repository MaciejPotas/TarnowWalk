"""Opt-in preview for an unoccupied corner of a secondary monitor."""
import ctypes as C
from ctypes import wintypes as W
from pathlib import Path
from contextlib import contextmanager

CONFIG=b"""[display]
window/size/mode=0
window/size/no_focus=true
window/size/always_on_top=false
window/size/borderless=false
window/size/viewport_width=1920
window/size/viewport_height=1080
window/size/window_width_override=384
window/size/window_height_override=216
window/stretch/mode="viewport"
window/stretch/aspect="keep"
"""

@contextmanager
def settings(folder):
    path=Path(folder)/"override.cfg"
    with path.open("xb") as f:
        f.write(CONFIG)
    try:
        yield
    finally:
        if path.is_file() and path.read_bytes()==CONFIG:
            path.unlink()

def choose(monitors, *, right_only=False):
    if right_only:
        primary=[b for main,b,_ in monitors if main]
        if len(primary)!=1:
            raise OSError("PENDING_VISUAL: primary display required")
        p=primary[0]
        monitors_right=[item for item in monitors if item[1][0]>=p[2] and
                        min(p[3],item[1][3])>max(p[1],item[1][1])]
    else:
        monitors_right=monitors
    options=[w for primary,b,w in monitors_right if not primary and w[2]-w[0]>=640 and w[3]-w[1]>=480]
    if not options:raise OSError("PENDING_VISUAL: second display required")
    work=max(options,key=lambda w:(w[2],w[3]))
    x=min(b[0] for _,b,_ in monitors)
    y=min(b[1] for _,b,_ in monitors)
    # Godot counts from the upper left of the virtual desktop.
    return work,(work[2]-x-440,work[3]-y-286)

class Monitor(C.Structure):
    _fields_=[("size",W.DWORD),("bounds",W.RECT),("work",W.RECT),("flags",W.DWORD)]

def monitors(u,api,stack, *, right_only=False):
    dpi=api(u,"SetThreadDpiAwarenessContext",W.HANDLE,W.HANDLE)
    old=dpi(-4)
    if not old:raise OSError("PENDING_VISUAL: cannot verify display coordinates")
    stack.callback(dpi,old)
    info=api(u,"GetMonitorInfoW",W.BOOL,W.HANDLE,C.POINTER(Monitor))
    callback=C.WINFUNCTYPE(W.BOOL,W.HANDLE,W.HDC,C.POINTER(W.RECT),W.LPARAM)
    walk=api(u,"EnumDisplayMonitors",W.BOOL,W.HDC,C.POINTER(W.RECT),callback,W.LPARAM)
    result=[]
    def rect(r):return r.left,r.top,r.right,r.bottom
    @callback
    def add(handle,dc,r,data):
        row=Monitor(C.sizeof(Monitor))
        if not info(handle,C.byref(row)):return False
        result.append((bool(row.flags&1),rect(row.bounds),rect(row.work)))
        return True
    if not walk(None,None,add,0):raise OSError("PENDING_VISUAL: monitor list")
    return choose(result,right_only=right_only)

def valid(area,bounds):
    left,top,right,bottom=bounds
    return (area[0]<=left<right<=area[2] and area[1]<=top<bottom<=area[3]
            and 0<right-left<=520 and 0<bottom-top<=360)


def right_guard(u,api,area):
    """Check current primary width and monitor work area on every visible sample."""
    metric=api(u,"GetSystemMetrics",C.c_int,C.c_int)
    locate=api(u,"MonitorFromWindow",W.HANDLE,W.HWND,W.DWORD)
    info=api(u,"GetMonitorInfoW",W.BOOL,W.HANDLE,C.POINTER(Monitor))
    def check(hwnd):
        primary_width,primary_height=metric(0),metric(1)
        handle=locate(hwnd,0)
        row=Monitor(C.sizeof(Monitor))
        if not handle or not info(handle,C.byref(row)) or row.flags&1:
            return False
        b,w=row.bounds,row.work
        return (0<primary_width<=b.left and primary_height>0 and
                min(primary_height,b.bottom)>max(0,b.top) and
                (w.left,w.top,w.right,w.bottom)==area)
    return check
