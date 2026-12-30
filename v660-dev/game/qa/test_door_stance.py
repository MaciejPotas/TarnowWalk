"""Use capsule overlaps as a cross-check independent of the facade rays."""
import json
import sys
import unittest
from collections import Counter

from access_index import survey,door_key,alignment
from grid_doors import review
from mesh_audit import surfaces,section,levels
from buildings import game,qa,verify
from test_west_survey import read


def decode(records,expected):
    results={}
    for k,i,j,names,stances in records:
        key=f"{k}/{i}/{j}"
        verify(key not in results and len(stances)==5 and len(set(names))==len(names)
               and all(type(n) is str and n for n in names)
               and all(isinstance(s,list) and len(set(s))==len(s) for s in stances)
               and all(type(t) is int for s in stances for t in s)
               and {t for s in stances for t in s}==set(range(len(names))),("stance data",key))
        results[key]=[[names[t] for t in s] for s in stances]
    verify(results.keys()==expected,"stances differ from the door schedule")
    return results


def paving(records,expected,active):
    probes={}
    for k,i,j,names,rows in records:
        key=f"{k}/{i}/{j}"
        verify(key not in probes and len(rows)==5 and len(names)==len(set(names)),key)
        used=set()
        tests=[]
        for row in rows:
            if row is None:
                tests.append(None)
                continue
            dy,ny,ground,contacts=row
            verify(-.611<dy<.501 and abs(ny)<1.001 and len(set(contacts))==len(contacts)
                   and all(type(t) is int and 0<=t<len(names) for t in [ground,*contacts]),key)
            used.update([ground,*contacts])
            tests.append([dy,ny,names[ground],[names[t] for t in contacts]])
        verify(used==set(range(len(names))),key)
        probes[key]=tests
    verify(probes.keys()==expected,"missing ground profiles")
    review={}
    hist=Counter()
    clear=set()
    for key in sorted(active):
        hits=probes[key]
        count=sum(1 for v in hits if v and not v[3] and v[1]>=.93 and abs(v[0])<=.23)
        hist[str(count)]+=1
        if count==5:clear.add(key.split("/")[0])
        if not count:review[key]=hits
    return dict(positions=len(probes)*5,clear_positions=dict(hist),for_review=review),clear


def audit(tag):
    rings,cells,bays,entries,removed,_,meta=survey(tag)
    log=(qa/("probe"+tag)/"engine.log").read_text("utf-8-sig")
    slots={f"{k}/{i}/{j}":door_key(k,x,z,y,h)
           for k,i,f,j,door,x,z,y,w,h in bays if door}
    live={door_key(k,x,z,y,h) for k,x,z,y,h,*_ in entries}
    active={slot for slot,key in slots.items() if key in live}
    measured={f"{k}/{i}/{j}":peer for k,i,f,j,peer,edge in removed if edge==-1}
    stairs={f"{k}/{i}/{j}":peer for k,i,f,j,peer,edge in removed if edge==-2 and f==0
            and f"{k}/{i}/{j}" in slots}
    import test_grand_wall as stair
    verify(stairs==(stair.DOORS if stair.enabled(qa/tag) else {}),"invalid stair schedule")
    # Hand-modelled entrances are registered too, but do not use automatic bays.
    custom=live-set(slots.values())
    verify(len(active)+len(custom)==len(entries) and active.isdisjoint(measured),"entry mapping")
    samples=decode(read(log,"door stance"),active|measured.keys()|stairs.keys())
    floor_samples=read(log,"door paving")
    ground,alternates=None,set()
    if int(tag[5:])>=93:
        ground,alternates=paving(floor_samples,samples.keys(),active)
    histogram=Counter()
    blocked={}
    clear=set()
    for slot in sorted(active):
        hits=samples[slot]
        count=hits.count([])
        histogram[str(count)]+=1
        if count==5:clear.add(slot.split("/")[0])
        if not count:blocked[slot]=sorted(set(sum(hits,[])))
    docs=game/"docs/v660"
    access=json.loads((docs/f"access-{tag}.json").read_bytes())
    verify(all(access[key]==value for key,value in meta.items()),"different access report")
    if stairs:
        verify(access["stair_openings"]==22 and access["stair_minimum_margin_m"]>.01,"stair evidence")
        for slot,owner in stairs.items():
            verify(slot not in active and slot.split("/")[0] in alternates,("no clear alternate",slot))
            verify(all("OldTownEast/"+owner in hits for hits in samples[slot]),("stair wall",slot))
    # Isolate the pedestrian rule on this same export. Require a clear alternate door.
    before=review(tag,rings,cells,bays,alignment(cells,bays),check_clearance=True,
                  split_tiles=True,backing=True)
    verify(all(measured.get(slot)==row[0] for slot,row in before.items()),"other exclusions changed")
    changed={}
    mesh_checks={}
    for slot,peer in measured.items():
        if slot in before:continue
        verify(slot.split("/")[0] in clear|alternates,("no clear alternate door",slot))
        owner="OldTownEast/Lot_"+peer
        if peer=="osm-913610792":
            # A zero-gap concave mesh has no solid interior. A capsule placed
            # .325 m away can lie entirely inside it without touching a face.
            # Check the wall and the roof above all five positions directly.
            data=surfaces(qa/("probe"+tag),log)
            skin=owner+"/Envelope"
            k,edge,j=slot.split("/")
            edge=int(edge)
            (x,z,y,w,h),=[r[5:] for r in bays if r[:5]==[k,edge,0,int(j),True]]
            (nx,nz),=[r[8:10] for r in cells if r[:2]==[k,edge]]
            positions=[(x+.325*nx+t*(w/2-.31)*nz,z+.325*nz-t*(w/2-.31)*nx)
                       for t in (-1,-.5,0,.5,1)]
            roof=levels(data,[skin],positions)
            verify(all(row and row[0][0]>y+h/2 for row in roof),"outside gallery roof")
            wall=section(data,skin,data[skin][0][0],rings[k],edge,[y-h/2+t for t in (.54,1.05,1.53)])
            mesh_checks[slot]=dict(wall=wall,roof=[row[0][0] for row in roof],overlaps=samples[slot])
            changed[slot]=skin
            continue
        if peer=="osm-213811939":owner="OldTownEast/Foundation_Rynek_06_5"
        if peer=="D99E":owner="City/District walls"
        if peer=="E16F":
            names={n for n in samples[slot][0] if n.startswith("OldTownEast/@StaticBody3D@")}
            verify(len(names)==1,"plinth not identified")
            owner=names.pop()
        verify(all(owner in hits for hits in samples[slot]),("expected wall not detected",slot,owner))
        changed[slot]=owner
    if tag=="W660C92":verify(len(changed)==6,"unexpected set of changes relative to C91")
    if tag=="W660C93":verify(len(changed)==9,"unexpected set of changes relative to C91")
    report=dict(**meta,positions=len(samples)*5,custom_outside_grid=len(custom),mesh_checks=mesh_checks,
                clear_positions_per_door=dict(histogram),
                blocked_for_review=blocked,confirmed=changed)
    if ground is not None:report["pavement"]=ground
    if stairs:report["stair_returns"]=stairs
    path=docs/f"stances-{tag}.json"
    if path.exists():verify(json.loads(path.read_bytes())==report,"preserve stance report")
    else:
        with path.open("x",encoding="utf8") as file:json.dump(report,file,indent=2,sort_keys=True)
    print(tag,len(samples),dict(histogram),len(changed))


class StanceTests(unittest.TestCase):
    def test_paving_height_and_slope(self):
        door={"B/1/1"}
        def replay(sample):
            return paving([["B",1,1,["floor"],[sample]*5]],door,door)
        self.assertEqual(replay([.15,.99,0,[]])[1],{"B"})
        for bad in ([.24,1,0,[]],[.09,.9,0,[]],[.02,1,0,[0]]):
            self.assertIn("B/1/1",replay(bad)[0]["for_review"])
        for bad in ([.53,1,0,[]],[.1,1,-1,[]],[.1,1,0,[1]]):
            with self.assertRaises(ValueError):replay(bad)

    def test_partial_clearance(self):
        rows=[["A",0,2,["B","C"],[[],[0],[1],[1,0],[]]]]
        self.assertEqual(decode(rows,{"A/0/2"})["A/0/2"],[[],["B"],["C"],["C","B"],[]])
        for bad in ([],rows+rows,[["A",0,2,[],[[]]*4]],[["A",0,2,["B"],[[-1]]*5]],
                    [["A",0,2,["B"],[[0,0]]*5]],[["A",0,2,["B"],[[False]]*5]]):
            with self.assertRaises(ValueError):decode(bad,{"A/0/2"})


if __name__=="__main__":
    audit(*sys.argv[1:])
