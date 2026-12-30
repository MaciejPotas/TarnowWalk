"""Tarnow Walk QA. A secondary window requires explicit preview mode."""
import argparse
import ctypes as C
from ctypes import wintypes as W
import json
import os
from pathlib import Path
import subprocess as sp
import sys
import time
from contextlib import contextmanager, ExitStack
if __package__:
    from . import render_queue660 as queue
else:
    import render_queue660 as queue

def command(args, mode="headless"):
    if mode == "interactive":
        return list(args)
    if mode not in ("headless", "background", "preview"):
        raise ValueError(mode)
    exe, *opts = map(str,args)
    cut = opts.index("--") if "--" in opts else len(opts)
    tail = opts[cut:]
    engine = [x for x in opts[:cut] if x not in ("--fullscreen","-f","--headless","--windowed")]
    if any(x in engine for x in ("--audio-driver","--display-driver","--resolution","--position","--max-fps","--wid","--screen","--maximized","--always-on-top","--path","--main-pack")):
        raise ValueError("QA owns display and audio flags")
    switches = ["--headless"] if mode=="headless" else ["--windowed","--resolution","1920x1080","--max-fps","30"]
    if mode=="preview":switches[2]="384x216"
    return [exe,*switches,"--audio-driver","Dummy",*engine,*tail]

def focus_test(report):
    """Strict test, run while the foreground application remains idle."""
    if "right_window" in report:
        keys=("foreground_samples","visible_samples","right_samples","right_focus_samples","exit")
        if any(type(report.get(k)) is not int for k in keys):return False
        return (report["right_window"] is True and report.get("preview") is True
                and report["exit"]==0 and report.get("secondary_verified") is True
                and "failure" in report and report["failure"] is None
                and report["right_samples"]==report["visible_samples"]>0
                and report["foreground_samples"]>0
                and 0<=report["right_focus_samples"]<=min(report["foreground_samples"],report["visible_samples"])
                and report.get("game_focused") is (report["right_focus_samples"]>0))
    if report.get("preview"):
        return (report["exit"]==0 and report["foreground_samples"]>0 and report.get("secondary_verified")
                and report.get("no_activate") and report.get("hidden_samples",1)>0
                and not report["game_focused"] and not report.get("failure"))
    return (report["exit"]==0 and report["embedded"] and not report["game_focused"]
            and report["foreground_samples"]>0 and report["same_foreground"] and report["changes"]==0)

def valid_display(row):
    # Old recordings retain their original fullscreen contract.
    return (row["fullscreen"]==0 and row["size"]==[1920,1080]
            if row.get("isolated") else row["fullscreen"] in (3,4))

class Startup(C.Structure):
    _fields_ = [("cb",W.DWORD),("reserved",W.LPWSTR),("desktop",W.LPWSTR),("title",W.LPWSTR),
                *((x,W.DWORD) for x in ("x","y","width","height","cols","rows","fill","flags")),
                ("show",W.WORD),("size",W.WORD),("data",W.LPVOID),
                ("stdin",W.HANDLE),("stdout",W.HANDLE),("stderr",W.HANDLE)]

class Handles(C.Structure):
    _fields_ = [("process",W.HANDLE),("thread",W.HANDLE),("pid",W.DWORD),("tid",W.DWORD)]

def api(lib,name,result,*args):
    f=getattr(lib,name)
    f.restype,f.argtypes=result,args
    return f

def isolated_desktop(k,u,stack):
    """Keep both the owner and Godot on a new non-input desktop, or fail closed."""
    from uuid import uuid4
    name="TW660_"+uuid4().hex
    current=api(k,"GetCurrentThreadId",W.DWORD)
    get=api(u,"GetThreadDesktop",W.HANDLE,W.DWORD)
    assign=api(u,"SetThreadDesktop",W.BOOL,W.HANDLE)
    close=api(u,"CloseDesktop",W.BOOL,W.HANDLE)
    create=api(u,"CreateDesktopW",W.HANDLE,W.LPCWSTR,W.LPCWSTR,W.LPVOID,W.DWORD,W.DWORD,W.LPVOID)
    before=get(current())
    if not before:raise OSError("PENDING_VISUAL: cannot identify original desktop")
    # Read, create windows/menus, enumerate and write objects. No switch access.
    desk=create(name,None,None,0,0xC7,None)
    if not desk:
        raise PermissionError("PENDING_VISUAL: CreateDesktopW failed, WinError "+str(C.get_last_error()))
    stack.callback(close,desk)
    if not assign(desk):raise OSError("PENDING_VISUAL: cannot attach QA thread")
    def restore():
        if not assign(before):raise OSError("cannot restore QA thread desktop")
    stack.callback(restore)
    if get(current())!=desk:raise OSError("PENDING_VISUAL: unexpected thread desktop")
    return name

class ExtendedStartup(C.Structure):
    _fields_ = [("base", Startup), ("attributes", W.LPVOID)]


def launch_queued(k, args, cwd, flags, envblock, desktop, info, ticket):
    """Pass only the reservation to the child, atomically with process creation."""
    init=api(k,"InitializeProcThreadAttributeList",W.BOOL,W.LPVOID,W.DWORD,W.DWORD,C.POINTER(C.c_size_t))
    update=api(k,"UpdateProcThreadAttribute",W.BOOL,W.LPVOID,W.DWORD,C.c_size_t,
               W.LPVOID,C.c_size_t,W.LPVOID,W.LPVOID)
    destroy=api(k,"DeleteProcThreadAttributeList",None,W.LPVOID)
    launch=api(k,"CreateProcessW",W.BOOL,W.LPCWSTR,W.LPWSTR,W.LPVOID,W.LPVOID,W.BOOL,W.DWORD,
               W.LPVOID,W.LPCWSTR,C.POINTER(ExtendedStartup),C.POINTER(Handles))
    size=C.c_size_t()
    init(None,1,0,C.byref(size))
    attributes=C.create_string_buffer(size.value)
    if not init(attributes,1,0,C.byref(size)):raise C.WinError(C.get_last_error())
    try:
        # PROC_THREAD_ATTRIBUTE_HANDLE_LIST and EXTENDED_STARTUPINFO_PRESENT
        handle=W.HANDLE(ticket)
        if not update(attributes,0,0x20002,C.byref(handle),C.sizeof(handle),None,None):
            raise C.WinError(C.get_last_error())
        base=Startup(cb=C.sizeof(ExtendedStartup),desktop=desktop,flags=1,show=0)
        si=ExtendedStartup(base,C.cast(attributes,W.LPVOID))
        os.set_handle_inheritable(ticket,True)
        try:
            if not launch(str(Path(args[0]).resolve()),C.create_unicode_buffer(sp.list2cmdline(args)),
                          None,None,True,flags|0x80000,envblock,str(cwd),C.byref(si),C.byref(info)):
                raise C.WinError(C.get_last_error())
        finally:
            os.set_handle_inheritable(ticket,False)
    finally:
        destroy(attributes)


class Background:
    def __init__(self,args,cwd,env,stack,ticket,preview=False,right_window=False):
        if sys.platform!="win32":
            raise RuntimeError("PENDING_VISUAL: Win32 host required")
        k=C.WinDLL("kernel32",use_last_error=True)
        u=C.WinDLL("user32",use_last_error=True)
        close=api(k,"CloseHandle",W.BOOL,W.HANDLE)
        self.preview=preview
        self.right_window=right_window
        self.right_samples=self.right_focus_samples=0
        self.no_activate=False
        self.positioned=set()
        self.hidden_samples=self.visible_samples=0
        self.hide_since={}
        self.area=None
        if preview:
            if __package__:from . import preview660
            else:import preview660
            self.area,coordinate=preview660.monitors(u,api,stack,right_only=right_window)
            if right_window:self.right_guard=preview660.right_guard(u,api,self.area)
            self.valid_preview=preview660.valid
            self.place=api(u,"SetWindowPos",W.BOOL,W.HWND,W.HWND,C.c_int,C.c_int,C.c_int,C.c_int,W.UINT)
            if Path(args[0]).resolve().parent!=Path(cwd).resolve():raise ValueError("unverified QA folder")
            stack.enter_context(preview660.settings(cwd))
            name=None
        else:
            name=isolated_desktop(k,u,stack)
        self.foreground=api(u,"GetForegroundWindow",W.HWND)
        self.owner=api(u,"GetWindowThreadProcessId",W.DWORD,W.HWND,C.POINTER(W.DWORD))
        self.start=self.foreground()
        self.changes=self.samples=0
        self.last=self.start
        self.stolen=False
        self.failure=None
        self.t0=time.perf_counter()
        # --wid may produce an owned popup. The separate desktop is mandatory.
        create=api(u,"CreateWindowExW",W.HWND,W.DWORD,W.LPCWSTR,W.LPCWSTR,W.DWORD,
                   C.c_int,C.c_int,C.c_int,C.c_int,W.HWND,W.HMENU,W.HINSTANCE,W.LPVOID)
        self.parent=create(0x08000080,"STATIC","TW660 GPU",0x80000000,
                           -30000,-30000,1920,1080,None,None,None,None)
        if not self.parent:raise C.WinError(C.get_last_error())
        stack.callback(api(u,"DestroyWindow",W.BOOL,W.HWND),self.parent)
        self.peek=api(u,"PeekMessageW",W.BOOL,C.POINTER(W.MSG),W.HWND,W.UINT,W.UINT,W.UINT)
        self.dispatch=api(u,"DispatchMessageW",C.c_ssize_t,C.POINTER(W.MSG))
        self.visible=api(u,"IsWindowVisible",W.BOOL,W.HWND)
        self.find=api(u,"FindWindowExW",W.HWND,W.HWND,W.HWND,W.LPCWSTR,W.LPCWSTR)
        self.rect=api(u,"GetWindowRect",W.BOOL,W.HWND,C.POINTER(W.RECT))
        self.monitor=api(u,"MonitorFromRect",W.HANDLE,C.POINTER(W.RECT),W.DWORD)
        self.embedded=False
        self.windows=set()
        self.getparent=api(u,"GetParent",W.HWND,W.HWND)
        self.getstyle=api(u,"GetWindowLongW",W.LONG,W.HWND,C.c_int)
        # Godot for Windows can implement --wid as an owned popup.
        # Watch its native bounds, including the first splash, not just children.
        callback=C.WINFUNCTYPE(W.BOOL,W.HWND,W.LPARAM)
        self.enum=api(u,"EnumThreadWindows",W.BOOL,W.DWORD,callback,W.LPARAM)
        self.handles=[]
        self.visit=callback(lambda hwnd,_: self.handles.append(hwnd) or True)
        if right_window:
            # Enumerate helper threads too. Never retain another process's windows.
            self.enum_all=api(u,"EnumWindows",W.BOOL,callback,W.LPARAM)
            self.visit=callback(self.collect_owned)
        if preview:
            args[1:1]=["--position","%d,%d"%coordinate,"--single-window","--accessibility","disabled"]
        else:
            area=W.RECT(-32400,-30400,-27600,-27600)
            if self.monitor(C.byref(area),0):raise RuntimeError("QA coordinates overlap a display")
            args[1:1]=["--wid",str(self.parent),"--position","-30000,-30000","--single-window","--accessibility","disabled"]
        self.info=Handles()
        envblock=C.create_unicode_buffer("".join(f"{key}={value}\0" for key,value in
                                            sorted(env.items(),key=lambda item:item[0].upper())))
        flags=sp.CREATE_NO_WINDOW|sp.BELOW_NORMAL_PRIORITY_CLASS|0x400
        self.args=args
        self.returncode=None
        self.wait_for=api(k,"WaitForSingleObject",W.DWORD,W.HANDLE,W.DWORD)
        self.exit_code=api(k,"GetExitCodeProcess",W.BOOL,W.HANDLE,C.POINTER(W.DWORD))
        self.terminate_process=api(k,"TerminateProcess",W.BOOL,W.HANDLE,W.UINT)
        self.receipt=Path(cwd)/"isolation.json"
        launch_queued(k,args,cwd,flags,envblock,name,self.info,ticket)
        close(self.info.thread)
        stack.callback(close,self.info.process)
        try:
            stack.enter_context(queue.authorize(env,self.info.pid))
        except BaseException:
            self.kill()
            raise

    def collect_owned(self,hwnd,data):
        owner=W.DWORD()
        self.owner(hwnd,C.byref(owner))
        if owner.value==self.info.pid:self.handles.append(hwnd)
        return True

    def poll(self):
        if self.returncode is not None:return self.returncode
        msg=W.MSG()
        while self.peek(C.byref(msg),self.parent,0,0,1):self.dispatch(C.byref(msg))
        self.handles.clear()
        if self.right_window:
            if not self.enum_all(self.visit,0):
                self.failure={"enumeration":False}
                self.kill()
                raise RuntimeError("Cannot verify all right-hand preview windows")
            child=None
        else:
            self.enum(self.info.tid,self.visit,0)
            child=self.find(self.parent,None,None,None)
        if child:self.handles.append(child)
        right_visible=set()
        for hwnd in self.handles:
            visible=self.visible(hwnd)
            if not visible and hwnd!=child and not self.preview:continue
            owner=W.DWORD()
            self.owner(hwnd,C.byref(owner))
            if self.right_window and owner.value!=self.info.pid:continue
            parent=self.getparent(hwnd)
            rect=W.RECT()
            ok=self.rect(hwnd,C.byref(rect))
            state=(hwnd,parent,owner.value,self.visible(hwnd),hex(self.getstyle(hwnd,-16)&0xffffffff),rect.left,rect.top,rect.right,rect.bottom)
            self.windows.add(state)
            if self.preview and owner.value==self.info.pid:
                style=self.getstyle(hwnd,-20)&0xffffffff
                if not visible:
                    if ok and self.valid_preview(self.area,state[-4:]) and style&0x08000000:
                        self.hidden_samples+=1
                        self.positioned.add(hwnd)
                        self.no_activate=True
                        self.hide_since.pop(hwnd,None)
                    continue
                self.visible_samples+=1
                if self.right_window:
                    if not ok or not self.valid_preview(self.area,state[-4:]) or not self.right_guard(hwnd):
                        self.failure={"invalid_right_window":state[-4:],"area":self.area}
                        self.kill()
                        raise RuntimeError("Small preview left the right-hand display")
                    self.right_samples+=1
                    self.positioned.add(hwnd)
                    right_visible.add(hwnd)
                    self.no_activate=bool(style&0x08000000)
                    continue
                if not ok or not self.valid_preview(self.area,state[-4:]) or not style&0x08000000:
                    self.failure={"bounds":state[-4:],"extended":hex(style),"area":self.area}
                    self.kill()
                    raise RuntimeError("Preview bounds or NOACTIVATE mismatch")
                # Godot may show its main window again after the splash.
                # HWND_BOTTOM + NOSIZE | NOMOVE | NOACTIVATE | HIDEWINDOW | ASYNCWINDOWPOS
                if hwnd not in self.hide_since:
                    if not self.place(hwnd,1,0,0,0,0,0x4093):
                        self.kill()
                        raise RuntimeError("Cannot hide preview")
                    self.hide_since[hwnd]=time.perf_counter()
                    self.positioned.add(hwnd)
                elif time.perf_counter()-self.hide_since[hwnd]>2.0:
                    self.failure={"visible_timeout":int(hwnd)}
                    self.kill()
                    raise RuntimeError("Preview did not hide")
                self.no_activate=True
                continue
            if owner.value==self.info.pid and parent==self.parent and ok:self.embedded=True
            if owner.value==self.info.pid and (not ok or self.visible(hwnd) and self.monitor(C.byref(rect),0) or self.visible(self.parent)):
                self.kill()
                raise RuntimeError("QA child became visible")
        window=self.foreground()
        pid=W.DWORD()
        if window:self.owner(window,C.byref(pid))
        self.samples+=1
        self.changes+=int(window!=self.last)
        self.last=window
        if pid.value==self.info.pid and window in right_visible:
            self.stolen=True
            self.right_focus_samples+=1
        elif pid.value==self.info.pid:
            self.failure={"ms":round((time.perf_counter()-self.t0)*1000),"window":int(window),"parent":self.getparent(window)}
            self.stolen=True
            self.kill()
            raise RuntimeError("Foreground isolation failed")
        if self.wait_for(self.info.process,0)==0:
            code=W.DWORD()
            if not self.exit_code(self.info.process,C.byref(code)):raise C.WinError(C.get_last_error())
            self.returncode=code.value
        return self.returncode

    def wait(self,timeout=None):
        deadline=time.monotonic()+timeout if timeout is not None else None
        while self.poll() is None:
            if deadline is not None and time.monotonic()>=deadline:raise sp.TimeoutExpired(self.args,timeout)
            if self.wait_for(self.info.process,20)==0xffffffff:raise C.WinError(C.get_last_error())
        return self.returncode

    def kill(self):
        self.terminate_process(self.info.process,1)
        self.wait_for(self.info.process,5000)

    terminate=kill

    def finish(self):
        if self.returncode is None and self.poll() is None:self.kill()
        result=dict(pid=self.info.pid,seconds=time.perf_counter()-self.t0,foreground_samples=self.samples,
                    same_foreground=self.start==self.last,changes=self.changes,game_focused=self.stolen,
                    exit=self.returncode,failure=self.failure,private_desktop=not self.preview,preview=self.preview,
                    hidden_samples=self.hidden_samples,visible_samples=self.visible_samples,
                    secondary_verified=bool(self.positioned),no_activate=self.no_activate,area=self.area,hidden_parent=True,embedded=self.embedded,windows=sorted(self.windows,key=str))
        if self.right_window:
            result.update(right_window=True,right_samples=self.right_samples,right_focus_samples=self.right_focus_samples)
        self.receipt.write_text(json.dumps(result,indent=2))
        if self.right_window and self.returncode==0 and not focus_test(result):
            raise RuntimeError("Cannot verify visible right-hand preview")
        print("TW660 isolation",result,flush=True)
        if not (self.embedded or self.positioned) and self.returncode==0:raise RuntimeError("Cannot verify offscreen render window")

@contextmanager
def process(args,*,cwd,env=None,mode=None,right_window=False,queue_timeout=None,**kwargs):
    if right_window and mode!="preview":raise ValueError("--right-window requires --mode preview")
    mode=mode or ("background" if "--headless" not in args and ("--qa660" in args or "--render-profiles" in args) else "headless")
    cmd=command(args,mode)
    options=dict(os.environ if env is None else env)
    if mode!="interactive":
        if options.get("APPDATA")==os.environ.get("APPDATA"):
            options["APPDATA"]=str(Path(cwd).resolve()/"qa-user")
        options["LOCALAPPDATA"]=options["APPDATA"]
        options["TW660_ISOLATED"]="1"
    with ExitStack() as stack:
        waited=0.0
        if mode!="headless":
            ticket,waited=stack.enter_context(queue.reserve(mode,queue_timeout,environment=options))
        if mode in ("preview","background"):
            try:
                child=Background(cmd,cwd,options,stack,ticket,preview=mode=="preview",right_window=right_window)
            except OSError as exc:
                pending=dict(status="PENDING_VISUAL",reason=str(exc),launched=False,exit=None,
                             embedded=False,private_desktop=False,game_focused=False,foreground_samples=0,
                             same_foreground=False,changes=0)
                (Path(cwd)/"isolation.json").write_text(json.dumps(pending,indent=2))
                raise
            child.queue_wait=waited
            try:yield child
            finally:child.finish()
        else:
            if mode=="interactive":
                if os.name=="nt":
                    si=sp.STARTUPINFO(lpAttributeList={"handle_list":[ticket]})
                    kwargs["startupinfo"]=si
                    os.set_handle_inheritable(ticket,True)
                else:
                    kwargs["pass_fds"]=(*kwargs.get("pass_fds",()),ticket)
            try:
                child=stack.enter_context(sp.Popen(cmd,cwd=cwd,env=options,
                                          creationflags=sp.CREATE_NO_WINDOW if os.name=="nt" else 0,**kwargs))
            finally:
                if mode=="interactive" and os.name=="nt":os.set_handle_inheritable(ticket,False)
            child.queue_wait=waited
            try:
                if mode=="interactive":
                    stack.enter_context(queue.authorize(options,child.pid))
                yield child
            finally:
                if child.poll() is None:child.kill()

def run(args,*,timeout=None,check=False,**kwargs):
    with process(args,**kwargs) as child:
        result=sp.CompletedProcess(child.args,child.wait(timeout))
        result.queue_wait=child.queue_wait
    if check:result.check_returncode()
    return result

if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--mode",choices=["background","headless","interactive","preview"],default="headless")
    p.add_argument("--right-window",action="store_true",help="Permit visibility and focus only in the small preview on the right monitor")
    p.add_argument("--timeout",type=float,default=420)
    p.add_argument("--queue-timeout",type=float,help="seconds waiting for GPU (default: unlimited)")
    p.add_argument("--queue-status",action="store_true",help="list live GPU tickets and exit")
    p.add_argument("folder",type=Path,nargs="?")
    p.add_argument("flags",nargs=argparse.REMAINDER)
    opt=p.parse_args()
    if opt.queue_status:
        print(json.dumps(queue.status()))
        sys.exit(0)
    if not opt.folder:p.error("folder is required for launch")
    folder=opt.folder.resolve()
    run([str(folder/"TarnowWalk.exe"),*opt.flags],mode=opt.mode,right_window=opt.right_window,cwd=folder,timeout=opt.timeout,queue_timeout=opt.queue_timeout,check=True)
