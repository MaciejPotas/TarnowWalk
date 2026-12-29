"""Issue supplemental profiles for one immutable build, retaining every raw result."""
import argparse, json, os, re, subprocess, sys, time
from pathlib import Path
from evidence import base,sha,write

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("campaign")
    parser.add_argument("--lane",type=int,default=43)
    opts=parser.parse_args()
    key=opts.campaign
    if not key.isdecimal():raise SystemExit("Numeric campaign required")
    frozen=base/"campaigns"/key/"src"
    record=json.loads((frozen.parent/"freeze.json").read_bytes())
    for name,digest in record["files"].items():
        if sha(frozen/name)!=digest:raise SystemExit(f'Frozen asset changed {name}')
    folder=base/"supplementary"/key/str(time.time_ns())
    folder.mkdir(parents=True)
    print("CHECKS",folder,flush=True)
    report={}
    def invoke(label,script,*args):
        program=frozen/"qa"/"streets"/(script+".py")
        # These tools resolve the runtime root relative to their own files.
        live=Path(__file__).with_name(program.name)
        if sha(program)!=sha(live):raise ValueError("Check program changed "+program.name)
        cmd=[sys.executable,"-B",str(live),*map(str,args)]
        log=folder/(label+".log")
        with log.open("wb") as stream:
            result=subprocess.run(cmd,stdout=stream,stderr=subprocess.STDOUT)
        output=log.read_text(encoding="utf-8",errors="replace")
        capture=re.search(r"PROFILE .*[\\/](\d{19}) ",output)
        route=re.search(r"[\\/](\d+)[\\/]bin[\\/]([0-9a-f]{14}) cases ",output)
        target=capture.group(1) if capture else ("/bin/".join(route.groups()) if route else None)
        report[label]=dict(command=cmd,source=sha(program),log=sha(log),exit=result.returncode,output=target)
        write(folder/"results.json",dict(campaign=key,revision=record["revision"],runs=report))
        print(label,result.returncode,target,flush=True)
        return target if result.returncode==0 else None
    def profile(label,flags):
        return invoke(label,"clearance","--frozen",key,*flags.split())
    survey=profile("network","--all")
    profile("facades","--eave-ledger --probe-boxes --site 38 -3.1 -231 16 --site 42 -2 -213 14 --site 1 -4 -250 7")
    actors=profile("actors","--actors --signs --entries --drivers")
    if actors:invoke("posts","post_clearance","--frozen",key,"--actors",base/"clearance"/actors/"actors.jsonl","--input",frozen/"v660"/"signs.json")
    rider=profile("rider","--rider")
    if rider:invoke("pass","rider_review",rider)
    steps=profile("steps","--site 224 -3 34 14 --site 217 1 2 25 --site 209 4 -28 13 --site 207 11 -39 8")
    if steps:invoke("stairs","review_steps",steps)
    profile("seams","--seams")
    trips=[]
    for arg in ["school","campus-roads"]:
        for direction in ["forward","reverse"]:
            for name in ("reserved_until","render_until"):
                hold=base/(name+".txt")
                while hold.exists() and time.time()<float(hold.read_text("ascii")):time.sleep(5)
            if os.name=="nt":
                import ctypes
                mem=(ctypes.c_ulonglong*8)(64)
                while ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(mem)) and (mem[4]<8_500_000_000 or mem[2]<10_000_000_000):time.sleep(7)
            flags=["--"+arg,"--modes","walk","board"]
            if arg=="campus-roads":flags.append("car")
            if direction=="reverse":flags.append("--reverse")
            trips.append(invoke(arg+"-"+direction,"run","--frozen",key,"--supplementary","--lane",opts.lane,*flags))
    if all(trips):invoke("campus","campus_review",key,*trips)
    while not (frozen.parent/"results.json").exists():time.sleep(30)
    invoke("finalize","freeze_report",key)
    if survey:invoke("coverage","profile_motion",key,survey)
    invoke("impacts","impact_report",key)
    invoke("engine","contact_log",key)
    return int(any(row["exit"] for row in report.values()))

if __name__=="__main__":raise SystemExit(main())