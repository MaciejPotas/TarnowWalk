"""Reconcile the physical bay spacing with rendered garage fittings."""
import json
import math
import unittest

from buildings import verify
from test_west_survey import read


GARAGES={"11FD":{2:9},"osm-1036392811":{2:5,3:3},"osm-1034298929":{4:2}}


def describe(items):
    profile=tuple(items.count(k) for k in ("lock","handle","hinge","vent","pane"))
    kinds={(1,1,4,0,0):"hinged",(1,1,0,8,0):"ventilated",(1,1,0,0,2):"glazed"}
    verify(profile in kinds,("unpaired hardware",profile))
    return kinds[profile]


def check(log,parcels):
    rings={key:ring for key,ring,*_ in json.loads(parcels.read_bytes())}
    fixtures,=read(log,"garage fittings")
    report={}
    for key,edges in GARAGES.items():
        ring=rings[key]
        sign=math.copysign(1,sum(ring[j-1][0]*pt[1]-ring[j-1][1]*pt[0] for j,pt in enumerate(ring)))
        styles=[]
        for edge,n in edges.items():
            a,b=ring[edge-1],ring[edge]
            length=math.dist(a,b)
            step=length/n
            u,v=(b[0]-a[0])/length,(b[1]-a[1])/length
            for j in range(n):
                x,z=a[0]+u*step*(j+.5),a[1]+v*step*(j+.5)
                details=[]
                for kind,px,py,pz in fixtures:
                    along=u*(px-x)+v*(pz-z)
                    depth=(v*(px-x)-u*(pz-z))*sign
                    if not (.30<depth<.42 and abs(along)<step*.49):continue
                    if kind=="lock":verify(abs(along)<=.104 and abs(depth-.362)<.002,"offset latch")
                    if kind=="handle":verify(abs(along)<=.104 and abs(depth-.403)<.002,"offset pull")
                    details.append(kind)
                styles.append(describe(details))
        verify(len(set(styles))>=2,("repeating garage doors",key))
        report[key]=styles
    verify(set(sum(report.values(),[]))=={"hinged","ventilated","glazed"},"missing door style")
    return report


class FixtureTests(unittest.TestCase):
    def test_strict_matching(self):
        pair=["lock","handle"]
        self.assertEqual(describe(pair+["pane"]*2),"glazed")
        self.assertEqual(describe(pair+["hinge"]*4),"hinged")
        self.assertEqual(describe(pair+["vent"]*8),"ventilated")
        for extra in ([],["pane"],["hinge"]*3,["vent"]*7,["pane"]*2+["hinge"]*4):
            with self.assertRaises(ValueError):
                describe(pair+extra)


if __name__=="__main__":
    import re
    import sys
    from buildings import digest,game,qa
    tag,=sys.argv[1:]
    verify(re.fullmatch(r"W660C[0-9]+",tag),"revision")
    docs=game/"docs/v660"
    evidence=json.loads((docs/f"evidence-yard{tag}.json").read_bytes())
    access=json.loads((docs/f"access-{tag}.json").read_bytes())
    log=qa/("probe"+tag)/"engine.log"
    plan=qa/tag/"snapshot/game/v660/parcels.json"
    verify(evidence["pck"]==access["pck"]==digest(qa/tag/"unpacked/TarnowWalk.pck") and
           access["log"]==digest(log) and access["parcels"]==digest(plan),"different package")
    result=check(log.read_text("utf-8-sig"),plan)
    photos={}
    for key in result:
        for angle in ("front","left","right","detail","control"):
            name=f"{key}-{angle}.jpg"
            photos[name]=digest(qa/("yard"+tag)/"views"/name)
            verify(photos[name]==evidence["captures"][name],name)
    entry=dict(tag=tag,pck=evidence["pck"],log=access["log"],styles=result,captures=photos)
    target=docs/f"garages-{tag}.json"
    text=json.dumps(entry,indent=2)+"\n"
    if target.exists():verify(target.read_text("utf8")==text,"retain older audit")
    else:target.write_text(text,encoding="utf8")
    print(sum(map(len,result.values())),len(photos),digest(target))
