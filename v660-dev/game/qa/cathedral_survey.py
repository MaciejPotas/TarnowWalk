"""Run a read-only physics survey with a temporary instrumented export."""
from pathlib import Path
import json
import math
import shutil
import sys
import tempfile

import engine660
GAME=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(GAME))
import build660

def survey(base):
    with tempfile.TemporaryDirectory(prefix="TW660-probe-") as tmp:
        scratch=Path(tmp)
        stage=scratch/"game"
        for folder in ("v660","k63","citylife"):
            shutil.copytree(GAME/folder,stage/folder)
        for f in ("Diagnostyka.cmd","qa/diag_metrics.cjs","qa/diag_geometry.cjs","DIAGNOSTYKA.txt"):
            (stage/f).parent.mkdir(exist_ok=True)
            shutil.copyfile(GAME/f,stage/f)
        script=stage/"v660/startup_test.gd"
        text=script.read_text("utf-8-sig")
        hook=" await wait_physics(20)\n"
        if text.count(hook)!=1: raise ValueError("unexpected startup hook")
        script.write_bytes(text.replace(hook,hook+' preload("res://v660/cathedral_survey.gd").collect(self)\n').encode())
        shutil.copyfile(Path(__file__).with_suffix('.gd'),stage/"v660/cathedral_survey.gd")
        out=scratch/"run"
        old=build660.root
        try:
            build660.root=stage
            build660.build(base,out)
        finally:
            build660.root=old
        engine660.run([out/"TarnowWalk.exe","--fixed-fps","60","--log-file","survey.log","--quit-after","6000","--","--qa-startup"],cwd=out,mode="headless",timeout=180)
        text=(out/"survey.log").read_text("utf-8-sig")
        errors=[s[:160] for s in text.splitlines() if s.startswith(("SCRIPT ERROR:","ERROR:","TW_START FAIL"))]
        if errors or "TW_START END 72 failures []" not in text: raise ValueError(errors[:4] or "incomplete startup")
        rows=[json.loads(s.split(' ',1)[1]) for s in text.splitlines() if s.startswith("TW_D719_RAYS ")]
        if len(rows)!=1:raise ValueError("missing survey")
        return rows[0]

def metrics(rows, *, stairs=False):
    """Validate approach samples. Missing upper hits do not prove optical visibility."""
    def require(ok,message):
        if not ok: raise ValueError(message)
    require(len(rows)==72,"missing approach positions")
    grid={}
    for row in rows:
        require(len(row)==7,"ground or targets missing")
        d,o,eye,blocked,*hits=row
        require((d,o) not in grid and o in [-.48,0,.48] and d*2 in range(2,26),"bad sample coordinates")
        require(len(eye)==3 and all(math.isfinite(x) for x in eye),"invalid location")
        length=math.hypot(1.78,.2)
        expected=(146.565+(d*1.78+o*.2)/length,-128.938+(-.2*d+1.78*o)/length)
        require(math.dist(expected,(eye[0],eye[2]))<.01 and 8<eye[1]<11,"off axis")
        require(not blocked,"obstructed approach")
        for hit in hits[:2]:
            require(hit and hit[0]=="Market walls" and abs(hit[1])<.025,"doorway ray missed the recess")
        if hits[2]:
            require(abs(hits[2][1])<.025 and hits[2][0]=="Market walls","upper obstruction")
        grid[d,o]=eye
    step=max(abs(eye[1]-grid[d-.5,o][1]) for (d,o),eye in grid.items() if d>1)
    if stairs:
        # Match each designed tread, not a blanket increase in grade tolerance.
        for (d,o),eye in grid.items():
            if d<=2.5:
                expected={1.:8.10,1.5:8.10,2.:7.95,2.5:7.80}[d]+1.63
                require(abs(eye[1]-expected)<.01,"unexpected stair height")
            elif d==3.:
                require(.08<grid[2.5,o][1]-eye[1]<.195,"lowest riser")
            else:require(abs(eye[1]-grid[d-.5,o][1])<.075,"step on route")
    else:
        require(step<.075,"step on route")
    return dict(ground=len(grid),vertical_clear=len(grid),lower_rays=len(grid)*2,
                upper_misses=sum(not row[-1] for row in rows),max_step_m=round(step,5),
                proposed_eye=grid[9.5,0],target=[147.555,10.689,-129.048])

if __name__=="__main__":
    import argparse
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output",type=Path)
    parser.add_argument("--replay",type=Path)
    args=parser.parse_args()
    rows=json.loads(args.replay.read_bytes()) if args.replay else survey(GAME.parent/"base")
    stairs=not args.replay
    if isinstance(rows,dict):
        stairs=rows.get("stairs",False)
        rows=rows["samples"]
    result=metrics(rows,stairs=stairs)
    with args.output.open("x",encoding="utf-8") as file:
        json.dump(dict(metrics=result,samples=rows,stairs=stairs),file,ensure_ascii=False)
    print(result)
