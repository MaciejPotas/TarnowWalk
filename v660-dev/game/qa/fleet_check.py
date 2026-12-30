"""Replay fleet, wheel and ollie measurements from the exported Windows game."""
import engine660
import argparse
import json
import re
from buildings import digest,game,qa,rows,unique,verify
from drive_audit import distance

CAR_VIEWS="snow snow_2 front side side_2 rear rear_2 lights pilot wheel wheel_b driver brake".split()
CAR_CHECKS="snow summer mode driving wheel_frame spinning wheel_frame_b motion cockpit distance".split()
SKATE="roll roll_b air trucks land".split()
OTHER="fleet_display fleet_climate_2 fleet_climate_0 skate_mode board_rolling skate_ollie skate_travel skate_dismount"


def braking(start,end,index):
    verify(all(r["mode"]==1 and r["model"]==index and r["grounded"] for r in (start,end)),"wrong driver")
    verify(end["frame"]-start["frame"]==4 and end["time_us"]>start["time_us"],"braking order")
    verify(0<=end["mps"]<start["mps"]-.15 and start["mps"]>.25,"braking speed")
    return start["mps"]-end["mps"]


def jump(sequence):
    start,a,b,air,trucks,end,walk=sequence
    verify(all(x["mode"]==2 for x in sequence[:-1]) and walk["mode"]==0,"board transition")
    verify(all(x["grounded"] for x in (a,b,end,walk)) and not air["grounded"]
           and not trucks["grounded"],"missing jump or landing")
    verify(a["mps"]>.24 and b["mps"]>.24 and a["frame"]<b["frame"]<air["frame"]<end["frame"]
           and distance(start,end)>.35 and distance(end,walk)<.45,"board motion")
    rise=air["position"][1]-b["position"][1]
    verify(.08<rise<.7,"ollie height")
    return dict(air_above_roll_m=rise,travel_m=distance(start,end),dismount_m=distance(end,walk))


def review(folder):
    telemetry=rows(folder/"telemetry.jsonl")
    marks=unique([r for r in telemetry if r["id"]!="sample"])
    verify(not any(r["recoveries"] or r["collisions"] for r in telemetry),"impact or recovery")
    log=(folder/"engine.log").read_text("utf-8-sig")
    expected=set(OTHER.split())|{f"car{i}_{name}" for i in range(8) for name in CAR_CHECKS}
    checks=[s for s in log.splitlines() if s.startswith("QA660 ")]
    verify(log.count("QA_FLEET 0")==1 and not any(k in log for k in (" FAIL","ERROR:","WARNING:"))
           and len(checks)==len(expected) and set(checks)=={"QA660 "+k+" PASS" for k in expected},"fleet log")
    fleet={f"fleet/car{i}_{name}" for i in range(8) for name in CAR_VIEWS}|{"fleet/skate_"+s for s in SKATE}
    context={k for k in marks if re.fullmatch(r"context/[A-Za-z0-9_]+",k)}
    verify(len(context)==36 and set(marks)==fleet|context|{"PASS "+k for k in expected}
           |{f"brake_begin/car{i}" for i in range(8)},"incomplete measurements")
    photos={}
    verify({p.relative_to(folder).with_suffix("").as_posix() for p in folder.rglob("*.jpg")}==fleet|context,
           "wrong frame set")
    for key in sorted(fleet|context):
        frame=marks[key]
        verify(frame["size"]==[1920,1080] and frame["renderer"]=="forward_plus" and engine660.valid_display(frame)
               and frame["quality"]==frame["profile"]==2,"display "+key)
        path=folder/(key+".jpg")
        image=path.read_bytes()
        verify(len(image)>10000 and image.startswith(b"\xff\xd8") and image.endswith(b"\xff\xd9"),key)
        photos[key]=digest(path)
    cars=[]
    for i in range(8):
        prefix=f"fleet/car{i}_"
        def view(name):
            return marks[prefix+name]
        for name in CAR_VIEWS:
            row=view(name)
            active=name in ("lights","pilot","wheel","wheel_b","driver","brake") or (
                i==3 and name.startswith(("side","rear")))
            verify((row["mode"],row["model"])==((1,i) if active else (0,-1)),prefix+name)
            verify(row["cockpit"]==(name=="driver") and row["lights"]==active,prefix+name+" controls")
        verify(photos[prefix+"snow"]!=photos[prefix+"front"] and photos[prefix+"wheel"]!=photos[prefix+"wheel_b"]
               and view("wheel_b")["frame"]-view("wheel")["frame"]==4,"wheel or seasonal views")
        travel=distance(marks[f"PASS car{i}_mode"],view("brake"))
        verify(travel>.42 and view("lights")["mps"]>.25 and view("wheel_b")["mps"]>.3,"no travel")
        delta=braking(marks[f"brake_begin/car{i}"],view("brake"),i)
        cars.append(dict(model=i,travel_m=travel,speed_drop_mps=delta))
    board=jump([marks["PASS skate_mode"],*[marks["fleet/skate_"+s] for s in SKATE],marks["PASS skate_dismount"]])
    verify(photos["fleet/skate_roll"]!=photos["fleet/skate_roll_b"],"identical board frames")
    return dict(checks=len(checks),samples=len(telemetry)-len(marks),cars=cars,board=board,
                telemetry=digest(folder/"telemetry.jsonl"),log=digest(folder/"engine.log"),photos=photos)


def audit(tag,launch=False,capture_only=False):
    verify(re.fullmatch("W660C[0-9]+",tag),"revision")
    target=qa/tag
    manifest=json.loads((target/"manifest.json").read_bytes())
    run=target/"unpacked"
    pck=manifest["files"]["TarnowWalk.pck"]
    verify(all(manifest["files"][p]==digest(run/p) for p in ("TarnowWalk.pck","TarnowWalk.exe")),"payload")
    folder=qa/("fleet"+tag)
    if launch and not folder.exists():
        from capture_districts import capture
        capture(run,pck,folder.name,"--fleet-views --fleet-context")
    verify(pck==(folder/"pck.sha256").read_text().strip(),"wrong fleet capture")
    if capture_only:
        result=review(folder)
        print("Fleet only, no combined receipt",result["checks"],len(result["photos"]),result["board"])
        return
    docs=game/"docs/v660"
    receipt=docs/("evidence-yard"+tag+".json")
    evidence=json.loads(receipt.read_bytes())
    verify(evidence["pck"]==pck==(folder/"pck.sha256").read_text().strip() and
           not evidence["approach"]["driving"]["failures"],"gameplay or revision mismatch")
    result=dict(tag=tag,pck=pck,gameplay=digest(receipt),**review(folder),
                note="Technical regression only. Independent appearance scores remain separate.")
    path=docs/("fleet-"+tag+".json")
    if path.exists():verify(json.loads(path.read_bytes())==result,"changed fleet receipt")
    else:
        with path.open("x",encoding="utf8") as file:file.write(json.dumps(result,indent=2)+"\n")
    print(result["checks"],len(result["photos"]),result["board"])


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("tag")
    modes=parser.add_mutually_exclusive_group()
    modes.add_argument("--capture",action="store_true",help="Run once only if no saved fleet is available.")
    modes.add_argument("--capture-only",action="store_true",help="Test fleet in isolation before a full building survey.")
    args=parser.parse_args()
    audit(args.tag,args.capture or args.capture_only,args.capture_only)
