"""Run the built-in fleet cameras against an existing release or local export.
Usage: python fleet.py FOLDER_CONTAINING_TARNOWWALK_EXE EMPTY_NEW_FOLDER [--fleet-context]
Produces PCK and executable digests, telemetry, views and test outcomes.
"""
from pathlib import Path
import hashlib, json, os, shutil, subprocess, sys

def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()

def validate(out, include_context=False):
    photos = out / "captures/fleet"
    suffixes = "snow snow_2 front side side_2 rear rear_2 lights pilot wheel wheel_b driver brake".split()
    ids = {f"car{i}_{suffix}" for i in range(8) for suffix in suffixes}
    ids.update(f"skate_{suffix}" for suffix in "roll roll_b air trucks land".split())
    expected = {"fleet_display","fleet_climate_0","fleet_climate_2","skate_mode","board_rolling",
                "skate_ollie","skate_travel","skate_dismount"}
    expected.update(f"car{i}_{s}" for i in range(8) for s in "snow summer mode driving spinning motion wheel_frame wheel_frame_b cockpit distance".split())
    frames = [json.loads(row) for row in (out / "captures/telemetry.jsonl").read_text(encoding="utf-8").splitlines()]
    issues = []
    actual = {f.stem for f in photos.glob("*.jpg") if f.stat().st_size>10000}
    # Ignore the HUD margins. A clipped wall in the central area is
    # not a usable car photo even when the image file and HUD are valid.
    from PIL import Image, ImageStat
    spreads={}
    pictures = list(photos.glob("*.jpg"))
    if include_context:
        names = {f"Museum_{i:02}" for i in range(1,13)}
        names.update(f"Annex_{i:02}" for i in range(1,9))
        names.update(f"{lot}_{i:02}" for lot,number in [("DB2A",3),("DE02",2),("E190",2)] for i in range(1,number+1))
        names.update("car5_overhead car6_overhead Swit_gate Swit_kiosk Swit_rotunda Brodzinskiego Goldhammera Brodzinskiego_2 Goldhammera_2".split())
        context = sorted((out/"captures/context").glob("*.jpg"))
        present = {path.stem for path in context if path.stat().st_size>10000}
        tags = {r["id"][8:] for r in frames if r["id"].startswith("context/")}
        if present!=names:issues.append(f"unexpected context photos {sorted(present^names)}")
        if tags!=names:issues.append(f"unexpected context tags {sorted(tags^names)}")
        pictures.extend(context)
    for path in sorted(pictures):
        with Image.open(path) as image:
            w,h=image.size
            low=[ImageStat.Stat(image.crop((int(w*x), int(h*y), int(w*(1.-x)), int(h*(1.-y))))).stddev
                 for x,y in [(.15,.16),(.32,.33)]]
            spreads[path.name]=[round(max(band),2) for band in low]
            if any(max(band)<5.0 for band in low):
                issues.append("blocked view "+path.name)
    if ids != actual: issues.append(f"unexpected views {sorted(ids^actual)}")
    if len(frames)==0 or not all((r["fullscreen"],r["quality"],r["profile"])==(3,2,2) for r in frames):
        issues.append("display settings not verified")
    if any(r["id"].startswith("FAIL ") for r in frames):issues.append("runtime self-check failed")
    passed={r["id"][5:] for r in frames if r["id"].startswith("PASS ")}
    if passed!=expected:issues.append(f"unexpected checks {sorted(expected^passed)}")
    recorded={r["id"][6:] for r in frames if r["id"].startswith("fleet/")}
    if recorded!=ids:issues.append(f"unexpected frame tags {sorted(recorded^ids)}")
    braking={}
    for i in range(8):
        key=f"car{i}"
        before=[row for row in frames if row["id"]=="brake_begin/"+key]
        after=[row for row in frames if row["id"]=="fleet/"+key+"_brake"]
        if len(before)!=1 or len(after)!=1:
            issues.append("missing brake sample "+key)
            continue
        a,b=before[0],after[0]
        braking[key]={"mps_before":a["mps"],"mps_after":b["mps"],"elapsed_us":b["time_us"]-a["time_us"]}
        if not (a["mode"]==b["mode"]==1 and a["model"]==b["model"]==i and a["mps"]>.25 and
                b["mps"]<a["mps"]-.15 and b["time_us"]>a["time_us"]):
            issues.append("braking not confirmed "+key)
    log=(out / "fleet.log").read_text(encoding="utf-8")
    if "ERROR:" in log or " FAIL" in log or "QA_FLEET 0" not in log:issues.append("review engine log")
    return {"braking":braking,"deviations":spreads,"photos":len(actual),"passed":len(passed),"samples":len(frames),"issues":issues,
            "checksums":{f.name:digest(f) for f in sorted(photos.glob("*.jpg"))}}

if __name__=="__main__":
    source, dest = (Path(arg).resolve() for arg in sys.argv[1:3])
    dest.mkdir(parents=True,exist_ok=False)
    signed={}
    for name in ("TarnowWalk.pck","TarnowWalk.exe"):
        source_file=source/name
        signed[name]=digest(source_file)
        shutil.copy2(source_file,dest/name)
        assert digest(dest/name)==signed[name]
    for folder in ("licenses","music"):
        if (source/folder).is_dir():shutil.copytree(source/folder,dest/folder)
    (dest/"userdata").mkdir()
    env=dict(os.environ,APPDATA=str(dest/"userdata"))
    args=["TarnowWalk.exe","--fullscreen","--log-file",str(dest/"fleet.log"),"--quit-after","1300",
          "--","--qa660","--fleet-views"]
    if sys.argv[3:]==["--fleet-context"]:args.append("--fleet-context")
    elif sys.argv[3:]:sys.exit(__doc__)
    meta={"source":str(source),"digests":signed,"arguments":args}
    proof=dest/"fleet.json"
    proof.write_text(json.dumps(meta,indent=2),encoding="utf-8")
    run=subprocess.run([dest/args[0],*args[1:]],cwd=dest,env=env,timeout=170)
    meta.update(validate(dest, '--fleet-context' in args))
    if "--fleet-context" in args:
        proofs={f.name:digest(f) for f in sorted((dest/"captures/context").glob("*.jpg"))}
        if len(proofs)!=36:meta["issues"].append("missing context photos")
        meta["context"]=proofs
    proof.write_text(json.dumps(meta,indent=2),encoding="utf-8")
    print("FLEET",meta["photos"],"captures",meta["passed"],"checks",meta["issues"],flush=True)
    sys.exit(1 if run.returncode or meta["issues"] else 0)

