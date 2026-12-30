"""Screen unmodified full-size review frames offline. A flag requests review only."""
from collections import defaultdict
from io import BytesIO
import hashlib
import json
import math
import re
import sys

from buildings import game,qa,verify


def metrics(hist):
    verify(len(hist)==768 and all(n>=0 for n in hist),"RGB histogram")
    channels=[hist[i:i+256] for i in (0,256,512)]
    n=sum(channels[0])
    verify(n and all(sum(ch)==n for ch in channels),"channel totals")
    dominance=sum(sum(sorted(ch,reverse=True)[:3]) for ch in channels)/(3*n)
    deviations=[]
    for ch in channels:
        mean=sum(i*w for i,w in enumerate(ch))/n
        deviations.append(math.sqrt(sum(w*(i-mean)**2 for i,w in enumerate(ch))/n))
    spread=max(deviations)
    return dict(concentration=round(dominance,5),spread=round(spread,3),
                review=dominance>=.72 or spread<6.)


def audit(names,folder):
    from PIL import Image
    verify(names,"empty capture list")
    flags={}
    repeated=defaultdict(list)
    worst=(0.,"")
    for name,expected in sorted(names.items()):
        verify(re.fullmatch(r"[a-zA-Z0-9_-]+[.][jJ][pP][gG]",name),name)
        path=folder.parent/name if name.startswith("proof-") else folder/name
        raw=path.read_bytes()
        verify(hashlib.sha256(raw).hexdigest()==expected,name)
        repeated[expected].append(name)
        with Image.open(BytesIO(raw)) as im:
            verify(im.format=="JPEG" and im.mode=="RGB" and im.size==(1920,1080),name)
            info=metrics(im.histogram())
        if info["review"]:
            flags[name]=info
        worst=max(worst,(info["concentration"],name))
    return dict(count=len(names),review=flags,highest=list(worst),
                duplicates=[group for group in repeated.values() if len(group)>1])


def run(tag):
    verify(re.fullmatch(r"(yardW660C[0-9]+|(?:Rynek|sector)[A-Za-z0-9]+)",tag),"unknown batch")
    docs=game/"docs/v660"
    data=json.loads((docs/f"evidence-{tag}.json").read_bytes())
    report=audit(data["captures"],qa/tag/"views")
    report.update(batch=tag,pck=data["pck"])
    out=docs/f"frames-{tag}.json"
    if out.exists():
        verify(json.loads(out.read_bytes())==report,"inconsistent previous report")
    else:
        with out.open("x",encoding="utf8") as file:
            json.dump(report,file,indent=2)
            file.write("\n")
    print(tag,report["count"],report["highest"],list(report["review"]),report["duplicates"])


if __name__=="__main__":
    for item in sys.argv[1:]:
        run(item)
