"""Independently replay exact party faces and all registered entrances, without Godot."""
from collections import Counter,defaultdict
import argparse
import hashlib
import json
import math
import re
from buildings import digest,game,qa,verify
from camera_clearance import prepare,distance
from test_west_survey import read


def fingerprint(rows):
    return hashlib.sha256(json.dumps(rows,sort_keys=True,separators=(",",":")).encode()).hexdigest()


def survey(tag):
    verify(re.fullmatch(r"W660C[0-9]+",tag),"revision")
    root=qa/tag
    path=root/"snapshot/game/v660/parcels.json"
    manifest=json.loads((root/"manifest.json").read_bytes())
    probe=qa/("probe"+tag)
    sha=digest(root/"unpacked/TarnowWalk.pck")
    verify(manifest["revision"]==tag and manifest["files"]["TarnowWalk.pck"]==sha==
           (probe/"pck.sha256").read_text().strip(),"wrong export")
    verify(digest(path)==manifest["source"]["v660/parcels.json"],"different plan")
    log=(probe/"engine.log").read_text("utf-8-sig")
    verify("TW660 measured 985 parcels" in log and "ERROR:" not in log and "WARNING:" not in log,"probe failed")
    rings={r[0]:r[1] for r in json.loads(path.read_bytes())}
    cells,bays,entries=[read(log,k) for k in ("cell","bay","access path")]
    verify(len(rings)==985 and read(log,"access totals")==[[len(cells),len(bays),len(entries)]] and
           all([cells,bays,entries]),"incomplete survey")
    return rings,cells,bays,entries,read(log,"enclosed"),read(log,"joinery"),dict(
        tag=tag,pck=sha,log=digest(probe/"engine.log"),parcels=digest(path),
        walls=len(cells),profiles=len(bays),entrances=len(entries))


def coverage(rings,cells,bays):
    table={}
    groups=defaultdict(list)
    for k,i,x,z,u,v,lo,hi,nx,nz,src in cells:
        verify((k,i) not in table and k in rings and lo<hi and
               abs(math.hypot(nx,nz)-1)<.0001,"cell")
        table[k,i]=((x,z),(u,v),lo,hi,nx,nz)
        groups[tuple(sorted(((x,z),(u,v))))].append((k,i))
    peers={}
    for pair in groups.values():
        if len(pair)!=2:continue
        one,two=pair
        if one[0]==two[0]:continue
        a,b=table[one],table[two]
        if math.hypot(a[4]+b[4],a[5]+b[5])>.0141:continue
        peers[one]=two
        peers[two]=one
    expected={}
    partial=Counter()
    seen=set()
    for k,i,f,j,door,x,z,y,w,h in bays:
        slot=k,i,f,j
        verify(slot not in seen and (k,i) in table and w>0 and h>0 and type(door)==bool,"bay")
        seen.add(slot)
        if (k,i) not in peers:continue
        other=peers[k,i]
        a,b,_,_,nx,nz=table[k,i]
        _,_,bottom,top,*_=table[other]
        if top<y-h/2 or bottom>y+h/2:continue
        # Both ends of the framed opening must fit on the measured segment.
        length=math.dist(a,b)
        station=((x-a[0])*(b[0]-a[0])+(z-a[1])*(b[1]-a[1]))/length
        if (min(station,length-station)<w/2+.15 or abs((x-a[0])*nx+(z-a[1])*nz)>.003 or
                bottom>y-h/2-.11 or top<y+h/2+.24):
            partial["door" if door else "window"]+=1
            continue
        for key,edge in ((k,i),other):
            face=table[key,edge]
            verify(0<=edge<len(rings[key]) and math.dist(face[0],rings[key][edge-1])<.001 and
                   math.dist(face[1],rings[key][edge])<.001,("survey not on parcel",key,edge))
        expected[slot]=other
    return expected,dict(partial),len(peers)//2


def buckets(cells):
    grid=defaultdict(list)
    for k,i,x,z,u,v,lo,hi,nx,nz,src in cells:
        for a in range(math.floor((min(x,u)-.25)/12),math.floor((max(x,u)+.25)/12)+1):
            for b in range(math.floor((min(z,v)-.25)/12),math.floor((max(z,v)+.25)/12)+1):
                grid[a,b].append((k,i))
    return grid


def alignment(cells,bays,tolerance=.025):
    grid=buckets(cells)
    walls={(k,i):(a,b,c,d,lo,hi,nx,nz) for k,i,a,b,c,d,lo,hi,nx,nz,_ in cells}
    aligned={}
    for k,i,f,j,door,x,z,y,w,h in bays:
        a,b,c,d,_,_,nx,nz=walls[k,i]
        if abs((x-a)*nx+(z-b)*nz)>.003:continue
        hits=[]
        for key,index in grid[math.floor(x/12),math.floor(z/12)]:
            if key==k:continue
            u,v,s,t,lo,hi,ox,oz=walls[key,index]
            if nx*ox+nz*oz>-.9999 or lo>y-h/2-.11 or hi<y+h/2+.24:continue
            length=math.dist((u,v),(s,t))
            if length<w+.3:continue
            for side in (-1,1):
                X=x+(w*.5+.15)*nz*side
                Z=z-(w*.5+.15)*nx*side
                along=(X-u)*(s-u)+(Z-v)*(t-v)
                if not 0<=along<=length*length or abs((X-u)*ox+(Z-v)*oz)>tolerance:break
            else:
                hits.append((key,index))
        if len(hits)==1:aligned[k,i,f,j]=hits[0]
    return aligned


def door_key(k,x,z,y,h):
    return (k,round(x,4),round(z,4),round(y,4),round(h,4))


def check_entries(entries,rings):
    keys=set()
    for k,x,z,y,h,nx,nz,scans in entries:
        item=door_key(k,x,z,y,h)
        verify(item not in keys and k in rings and h>0 and abs(math.hypot(nx,nz)-1)<.001 and len(scans)==3,"entry")
        keys.add(item)
        for grade,ground,back,owner in scans:
            verify((grade is None and not ground or grade is not None and math.isfinite(grade) and ground) and
                   (back is None and not owner or back is not None and 0<=back<=1.47 and owner),"cast")
    return keys


def comparison(bays,prior,current,removed):
    before=set(prior)
    after=set(current)
    discard=set()
    for k,i,f,j,door,x,z,y,w,h in bays:
        if not door:continue
        key=door_key(k,x,z,y,h)
        verify(key in before,"opening missing from original scene")
        if (k,i,f,j) in removed:discard.add(key)
    verify(after==before-discard,("unexpected door changes",len(after-before),len((before-discard)-after)))
    return sorted(discard)


def blocked_in_plan(entries,rings):
    # A footprint crossing is a lead for review. An arcade may be open.
    bounds=list(prepare(list(rings.items())))
    flags=[]
    for k,x,z,y,h,nx,nz,scans in entries:
        for other,x0,x1,z0,z1,edges in bounds:
            if x0-1.6<x<x1+1.6 and z0-1.6<z<z1+1.6:
                samples=[round(distance(x+nx*t,z+nz*t,edges),4) for t in (.46,.85,1.22)]
                if min(samples)<.31:
                    flags.append([k,round(x,4),round(z,4),other,samples])
    return flags


def audit(tag,original=None):
    rings,cells,bays,entries,removed,totals,result=survey(tag)
    expected,partial,pairs=coverage(rings,cells,bays)
    if "const CELL_WIDTH=" in (qa/tag/"snapshot/game/v660/district.gd").read_text("utf8"):
        extended=alignment(cells,bays)
        verify(expected.items()<=extended.items(),"previously enclosed opening changed")
        by_edge={tuple(row[:2]):row for row in cells}
        for wall in {part for slot,peer in extended.items() for part in (slot[:2],peer)}:
            k,i=wall
            row=by_edge[wall]
            verify(math.dist(rings[k][i-1],row[2:4])<.001 and math.dist(rings[k][i],row[4:6])<.001,
                   ("misaligned parcel",wall))
        result["shorter_or_offset"]=len(extended)-len(expected)
        expected=extended
    if (qa/tag/"snapshot/game/v660/closed_doors.gd").is_file():
        from grid_doors import checked
        measured=checked(tag,rings,cells,bays,expected)
        verify(not expected.keys()&measured.keys(),"double suppression")
        result["measured_doors"]=len(measured)
        expected.update(measured)
    import test_grand_wall as stair
    if stair.enabled(qa/tag):
        extra,clearances=stair.checked(tag,cells,bays)
        verify(not expected.keys()&extra.keys(),"stair returns double-counted")
        expected.update(extra)
        result["stair_openings"]=len(extra)
        result["stair_minimum_margin_m"]=min(clearances.values())
    live=check_entries(entries,rings)
    plan=Counter(tuple(sorted((tuple(a),tuple(b)))) for ring in rings.values() for a,b in zip(ring,ring[1:]+ring[:1]))
    result.update(shared_plan=sum(v==2 for v in plan.values()),pairs=pairs,partial=partial,
                  eligible=len(expected),candidates=fingerprint(sorted(expected.items())),
                  removed=len(removed),plan_review=blocked_in_plan(entries,rings))
    if totals:
        verify(totals==[[len(bays),len(expected)]] and len(removed)==len(expected) and
               {tuple(r[:4]):tuple(r[4:]) for r in removed}==expected,"incorrectly hidden opening")
        expected_access={door_key(k,x,z,y,h):(k,i,f,j) not in expected
                         for k,i,f,j,door,x,z,y,w,h in bays if door}
        verify(all((key in live)==present for key,present in expected_access.items()),"render versus door list")
    else:
        verify(not removed and not original,"missing joinery audit")
    if original:
        old,faces,profiles,prior,hidden,previous,meta=survey(original)
        verify(not hidden and not previous and old==rings and faces==cells and profiles==bays,
               "different coordinates, materials input, or panel layout")
        gone=comparison(bays,check_entries(prior,rings),live,expected)
        result.update(original=meta,removed_doors=len(gone),removed_windows=len(expected)-len(gone),
                      affected_lots=sorted({k for k,*_ in expected}),
                      no_remaining_registered_entry=sorted({r[0] for r in prior}-{r[0] for r in entries}))
    return result


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("tag")
    parser.add_argument("--original")
    args=parser.parse_args()
    report=audit(args.tag,args.original)
    path=game/"docs/v660"/("access-"+args.tag+".json")
    if path.exists():verify(json.loads(path.read_bytes())==report,"preserve previous access report")
    else:
        with path.open("x",encoding="utf-8") as file:json.dump(report,file,indent=2,ensure_ascii=False)
    print({k:len(v) if isinstance(v,list) else v for k,v in report.items() if not isinstance(v,dict)})
