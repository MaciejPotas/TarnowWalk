"""Replay checks for unmodified --all-places telemetry from the Windows export."""
import math
from buildings import digest, rows, unique, verify


def distance(a,b):
    p,q=a["position"],b["position"]
    return math.hypot(p[0]-q[0],p[2]-q[2])


def turn(a,b):
    return math.remainder(b["yaw"]-a["yaw"],math.tau)


def check_mode(r,mode,model=-1):
    key=r["id"]
    verify(r["mode"]==mode and r["model"]==model and r["mounted_camera"]==(mode!=0),key)
    verify(all(v>0 for v in r["walker"]) if not mode else r["walker"]==[0,0],key+" walker")
    verify(all(r["deck"]) if mode==2 else r["deck"]==[0,0,False],key+" deck")
    verify(r["drivers"]==([r["body"]] if mode==1 else []),key+" duplicate driver")
    if mode==1:
        verify(r["body"]==f"Car_{model:02}_{model}" and r["mesh_index"]==model,key+" car")
        verify(r["lamps"]==[r["lights"]]*4+[r["braking"]],key+" lamps")
        verify(not r["cockpit"] or not r["face"],key+" cockpit")
    else:
        verify(r["body"]==("Skate" if mode==2 else ""),key+" actor")


def check_car(i,stages):
    a,b,c,d,e=stages
    tag="car "+str(i)
    for r in stages[:-1]:
        check_mode(r,1,i)
        verify(r["grounded"],r["id"])
    check_mode(e,0)
    verify(b["frame"]-a["frame"]==41 and c["frame"]-b["frame"]==5,tag+" duration")
    verify(not a["lights"] and b["lights"] and c["lights"] and not d["lights"],tag+" lights")
    verify(not b["cockpit"] and c["cockpit"] and not d["cockpit"] and
           math.dist(c["camera"],c["position"])<2.1,tag+" view")
    verify(not b["braking"] and c["braking"] and not d["braking"],tag+" brake signal")
    verify(abs(a["mps"])<.05 and b["mps"]>.4 and 0<=c["mps"]<b["mps"] and
           abs(d["mps"])<.05,tag+" speed")
    moved=distance(a,b)
    verify(moved>.2 and abs(b["odometer"]-a["odometer"]-moved)<.05 and
           math.dist(a["axle"],b["axle"])>.1,tag+" wheel travel")
    verify(a["collisions"]==d["collisions"] and a["recoveries"]==d["recoveries"],tag+" impact")
    verify(1.<distance(d,e)<2.5,tag+" egress")
    return dict(model=i,speed_mps=b["mps"],distance_m=moved,braking_m=distance(b,d),
                egress_m=distance(d,e),face_visible=b["face"],surface=b["surface"])


def canopy_gap(frame):
    # Trunk position from the original entrance layout of the department store.
    # Closest horizontal distance to the entire boom, not just the lens.
    x,_,z=frame["position"]
    a,_,b=frame["camera"]
    dx,dz=a-x,b-z
    verify(math.hypot(x+544.18,z-244.89)<.1 and math.hypot(dx,dz)>3.5,"estate camera setup")
    t=max(0.,min(1.,((-543.8179-x)*dx+(240.7626-z)*dz)/(dx*dx+dz*dz)))
    return math.hypot(x+t*dx+543.8179,z+t*dz-240.7626)


def check_board_capture(samples,marks):
    shots=[marks[k] for k in ("board10","board21","board36","ollie","board")]
    verify([q["frame"]-p["frame"] for p,q in zip(shots,shots[1:])]==[11,15,14,37],"skate intervals")
    for r in shots:
        verify(0<r["frame"]<=len(samples),"skate frame")
        observed=samples[r["frame"]-1]
        verify(all(observed[k]==r[k] for k in ("frame","mode","position","grounded","yaw","mps","collisions")),
               "board moved during capture "+r["id"])


def audit_drive(path,images=None,canopy=False,*,synchronized_board=False):
    log=rows(path)
    sample=[r for r in log if r["id"]=="sample"]
    verify([r["frame"] for r in sample]==list(range(1,log[-1]["frame"]+1)),"lost physics frames")
    verify(all(a["time_us"]<=b["time_us"] and a["frame"]<=b["frame"] for a,b in zip(log,log[1:])),
           "unordered telemetry")
    marks=unique([r for r in log if r["id"]!="sample"])
    if synchronized_board:check_board_capture(sample,marks)
    stages=["board/free","board/coast","board/turn","board/stop","board/walk",
            "auto/locked","auto/left","auto/right","auto/brake","auto/still","auto/reverse","auto/stop","auto/out"]
    stages.extend(f"car{i}/{name}" for i in range(8) for name in ("enter","move","brake","stop","exit"))
    stages.extend(["contact/start","contact/end","contact/walk"])
    checkpoints=[r for k,r in marks.items() if k.startswith("motion/")]
    verify([r["id"][7:] for r in checkpoints]==stages,"missing or reordered manoeuvres")
    for r in checkpoints:
        s=sample[r["frame"]-1]
        # A photograph can add presentation frames between two physics samples.
        if images and r["id"].endswith("/enter"):
            shot=marks["drive/"+r["id"].split("/")[1]]
            verify(shot["frame"]==s["frame"] and distance(shot,s)<.01 and s["model"]==shot["model"],
                   "moved during stationary capture")
            s=shot
        verify(all(s[k]==r[k] for k in ("position","mode","model","mps","yaw","grounded","collisions",
                                        "camera","lights","cockpit","odometer","recoveries")),r["id"])
    p,q,r,air,landing,interior=[marks[k] for k in ("board10","board21","board36","ollie","board","interior")]
    verify(p["mode"]==q["mode"]==r["mode"]==air["mode"]==landing["mode"]==2 and
           q["mps"]>p["mps"]+.4 and distance(p,q)>.05,"push")
    rise=air["position"][1]-r["position"][1]
    verify(r["grounded"] and not air["grounded"] and landing["grounded"] and .18<rise<.5 and
           air["position"][1]-landing["position"][1]>.15,"ollie")
    free,coast,steer,stop,walk=checkpoints[:5]
    for state in checkpoints[:4]:check_mode(state,2)
    check_mode(walk,0)
    verify(free["push"]==coast["push"]==0 and free["mps"]>coast["mps"]>.3 and
           distance(free,coast)>.1 and not coast["braking"],"coast")
    verify(free["rider"] and coast["cockpit"] and not coast["rider"] and steer["rider"] and
           not steer["cockpit"] and math.dist(free["camera"],coast["camera"])>1,"deck camera")
    verify(turn(coast,steer)>.01 and steer["steering"]>0 and steer["mps"]>.25 and
           stop["braking"] and abs(stop["mps"])<.02 and distance(stop,walk)<.1,"skate stop")
    locked,left,right,brake,still,reverse,end,out=checkpoints[5:13]
    for state in checkpoints[5:12]:check_mode(state,1,0)
    check_mode(out,0)
    verify(interior["mode"]==1 and interior["cockpit"] and interior["lights"] and
           interior["mps"]>.6 and locked["mps"]>.6 and not locked["cockpit"] and
           math.dist(locked["camera"],interior["camera"])>1,"exit while moving")
    verify(turn(locked,left)>.01 and turn(left,right)<-.01 and left["steering"]>0>right["steering"],
           "steering")
    verify(right["mps"]>brake["mps"]>0 and brake["braking"] and abs(still["mps"])<.02 and
           reverse["mps"]<-.2 and reverse["odometer"]<still["odometer"]-.05 and
           distance(still,reverse)>.05 and abs(end["mps"])<.05,"service brake or reverse")
    cars=[check_car(i,checkpoints[13+i*5:18+i*5]) for i in range(8)]
    start,hit,after=checkpoints[-3:]
    check_mode(start,2)
    check_mode(hit,2)
    verify(hit["collisions"]==start["collisions"]+1 and hit["last_hit"]=="Car_00_0" and
           hit["impact"]>.3 and abs(hit["mps"])<.05 and 1.<distance(start,hit)<2.6,"board collision")
    failures=[]
    if after["mode"]==2:
        failures.append("skate_dismount_after_impact")
    else:
        check_mode(after,0)
        verify(distance(hit,after)<.45 and after["grounded"],"unsafe walk transition")
    result=dict(sha256=digest(path),samples=len(sample),observations=len(stages),cars=cars,
                ollie_rise_m=rise,coast_m=distance(free,coast),skate_turn_deg=math.degrees(turn(coast,steer)),
                skate_braking_m=distance(steer,stop),impact_mps=hit["impact"],step_m=distance(hit,after),
                reverse_m=distance(still,reverse),failures=failures)
    if images:
        expected={f"car{i}" for i in range(8)}|{"dismount"}
        verify({p.stem for p in images.glob("*.jpg")}==expected and
               {k[6:] for k in marks if k.startswith("drive/")}==expected,"driving photos")
        verify(marks["drive/dismount"]["mode"]==after["mode"],"dismount capture")
        result["captures"]={}
        for key in sorted(expected):
            image=images/(key+".jpg")
            data=image.read_bytes()
            verify(len(data)>10000 and data.startswith(b"\xff\xd8") and data.endswith(b"\xff\xd9"),key)
            result["captures"][key]=digest(image)
    if canopy:
        result["estate_boom_clearance_m"]=canopy_gap(marks["drive/car3"])
        verify(result["estate_boom_clearance_m"]>3.1,"chase camera passes through spruce")
    return result
