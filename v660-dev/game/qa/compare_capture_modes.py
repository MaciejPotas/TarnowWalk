"""Compare separate and bundled inspections. Preserve raw diagnostic differences."""
from collections import defaultdict
import json
import math
import re
import sys

from buildings import digest,game,qa,rows,unique,verify


def compare_records(old, new):
    verify(old.keys()==new.keys(),"different parcel IDs")
    changes=defaultdict(list)
    max_delta=0.
    for key, a in old.items():
        b=new[key]
        verify(a.keys()==b.keys(),key)
        for field in a:
            if a[field]==b[field]:
                continue
            changes[field].append(key)
            # The first body hit at a party wall and the runner-up bounding
            # boxes may depend on insertion order. Do not mask changes to
            # actual confirmed contact counts, missing edges or materials.
            if field in ("colliders","bbox_candidates"):
                continue
            if field=="verified_bodies":
                verify(sum(a[field].values())==sum(b[field].values()),(key,field))
                continue
            if field=="wall_offset_m":
                verify(len(a[field])==len(b[field]),(key,field))
                for x,y in zip(a[field],b[field]):
                    if x==y:continue
                    verify(None not in (x,y) and math.isfinite(x-y),(key,field))
                    max_delta=max(max_delta,abs(x-y))
                continue
            raise ValueError((key,field))
    verify(max_delta<.0001,"wall measurement drift")
    return dict(parcels=len(old),max_offset_delta_m=max_delta,diagnostic_differences=changes)


def compare(before,after):
    docs=game/"docs/v660"
    probes=[]
    sources=[]
    checks=[]
    for tag in (before,after):
        verify(re.fullmatch(r"W660C[0-9]+",tag),"revision")
        probe=qa/("probe"+tag)
        combined=qa/("combined"+tag)
        manifest=json.loads((qa/tag/"manifest.json").read_bytes())
        audit=json.loads((docs/f"evidence-yard{tag}.json").read_bytes())
        verify(audit["pck"]==manifest["files"]["TarnowWalk.pck"]==
               (probe/"pck.sha256").read_text().strip()==(combined/"pck.sha256").read_text().strip(),"wrong build")
        flags=(combined/"plan.txt").read_text()
        verify(("--inspect-city" in flags)==(tag==after),"mode")
        verify((digest(probe/"engine.log")==digest(combined/"engine.log"))==(tag==after),"session")
        probes.append(probe)
        sources.append(manifest["source"])
        checks.append(audit)
    verify(sources[0].keys()==sources[1].keys(),"runtime files changed")
    changed={k for k in sources[0] if sources[0][k]!=sources[1][k]}
    verify("v660/verify.gd" in changed and changed<={"v660/verify.gd","v660/hall_crest.gd"},"runtime changes")
    if "v660/hall_crest.gd" in changed:
        original,updated=[(qa/tag/"snapshot/game/v660/hall_crest.gd").read_bytes() for tag in (before,after)]
        verify(updated==original.replace(b'if "--tw-probe" in OS.get_cmdline_user_args():',
               b'if "--tw-probe" in OS.get_cmdline_user_args() or "--inspect-city" in OS.get_cmdline_user_args():'),"unexpected crest change")
    a,b=checks
    verify(a["captures"].keys()==b["captures"].keys() and a["smoke"]==b["smoke"] and
           a["thresholds"]==b["thresholds"] and a["subjects"]==b["subjects"],"different checks")
    for test in checks:
        verify(not test["probe_issues"] and len(test["smoke"])==17 and
               not test["approach"]["driving"]["failures"],"failed checks")
    report=compare_records(*(unique(rows(p/"parcels.jsonl")) for p in probes))
    verify(report["parcels"]==985,"incomplete comparison")
    for name in ("surfaces.bin","surfaces.json","utility.csv"):
        stamp=digest(probes[0]/name)
        verify(stamp==digest(probes[1]/name),name)
        report[name]=stamp
    report.update(builds={r["tag"]:r["pck"] for r in checks},
                  images=len(a["captures"]),sessions=[2,1])
    out=docs/f"capture-comparison-{before}-{after}.json"
    text=json.dumps(report,indent=2,ensure_ascii=False)+"\n"
    if out.exists():verify(out.read_text("utf8")==text,"retain earlier evidence")
    else:out.write_text(text,encoding="utf8")
    print(report["max_offset_delta_m"],{k:len(v) for k,v in report["diagnostic_differences"].items()})


if __name__=="__main__":
    compare(*sys.argv[1:])
