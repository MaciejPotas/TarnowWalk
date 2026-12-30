"""Annotate raw discrepancies without changing contact counts or awarding scores."""
import json
import math
import re
import sys
from collections import Counter

from buildings import digest, game, qa, rows, unique, verify
from edge_report import report
from targeted import check_shelters
from test_market_wings import check_market


def square(record):
    layer,=record["extra_layers"]
    verify(record["exists"] and not record["issues"] and record["node"]=="City/Survey backdrop 2 2"
           and layer["state"]=="DEMOLISHED" and layer["remaining_triangles"]==0
           and layer["samples"]==layer["clear"]==176 and abs(layer["old_height"]-12.05)<.001,
           "missing square clearance")
    return layer


def recess(key,edge,ring):
    x,z,yaw={("D7CC",7):(250.274,-122.108,.302495),
             ("D7CE",2):(229.087,-115.449,.3044151)}[key,edge]
    depths=[(x-u)*math.sin(yaw)+(z-v)*math.cos(yaw) for u,v in (ring[edge-1],ring[edge])]
    verify(all(8.0<d<8.4 for d in depths),"changed market footprint")
    return dict(plan_depth_m=depths,rear_wall_m=3.791,min_difference_m=min(depths)-3.791)


def cross_section(camera,profile):
    # Two adjacent sections give an estimate only, never a camera clearance test.
    x,y,z=camera
    axis=math.hypot(35.077,7.246)
    along=((x-150.636)*35.077-(z+52.845)*7.246)/axis
    across=((x-150.636)*7.246+(z+52.845)*35.077)/axis
    side=1 if across>=0 else -1
    points=sorted((u,w) for u,s,w,name in profile if s==side and name.endswith("/Approach walls"))
    for (a,w),(b,v) in zip(points,points[1:]):
        if a<=along<=b:
            return dict(section=[a,b],offset_m=across,vertical_offset_m=y-7.6,
                        margin_at_narrower_section_m=min(w,v)-abs(across))
    return None


def passage_crossings(a,b):
    length=math.hypot(35.077,7.246)
    def frame(pt):
        x,z=pt[0]-150.636,pt[1]+52.845
        return (x*35.077-z*7.246)/length,(x*7.246+z*35.077)/length
    u,v=frame(a)
    x,z=frame(b)
    result=[]
    for lane in (-.63,0.,.63):
        if not min(v,z)<lane<max(v,z):continue
        fraction=(lane-v)/(z-v)
        station=u+fraction*(x-u)
        if -16.<station<54.:
            result.append(dict(lane_m=lane,along_m=station,edge_fraction=fraction))
    return result


def group_edges(raw,rings,court,passage,arcade):
    groups={}
    for item in raw["edges"]:
        key,n=item["id"],item["edge"]
        row=dict(id=key,edge=n,reason=item["reason"])
        group="inspect_wall"
        if key=="D647":
            group="demolished_footprint"
        elif item["reason"]=="open shelter":
            group="inspect_posts_and_bays"
        elif (key,n) in [("D7CC",7),("D7CE",2)]:
            group="recessed_arcade"
            row.update(recess(key,n,rings[key]))
        elif court and key=="DE05" and n==2:
            group="low_eave"
            row.update(court["low_wall"])
        elif court and f"{key}-{n}" in court["aligned"]:
            group="translated_outline"
            target=court["aligned"][f"{key}-{n}"]
            row.update(measured_edge=target,profile=court["profiles"][target])
        if passage and key in passage["layers"] and group=="inspect_wall":
            intersections=passage_crossings(rings[key][n-1],rings[key][n])
            if intersections:
                group="crossed_by_passage"
                row.update(crossings=intersections,upper_layer=passage["layers"][key])
        if arcade and group=="inspect_wall" and f"{key}-{n}" in arcade["upper"]:
            group="upper_floor_profile"
            row.update(profile=arcade["upper"][f"{key}-{n}"])
        groups.setdefault(group,[]).append(row)
    return groups


def annotate(tag):
    verify(re.fullmatch(r"W660C\d+",tag),"version")
    doc=game/"docs/v660"
    evidence=json.loads((doc/f"evidence-yard{tag}.json").read_bytes())
    raw=json.loads((doc/f"edges-{tag}.json").read_bytes())
    verify(tag==evidence["tag"] and raw==report(tag) and raw["pck"]==evidence["pck"],"mixed evidence")
    batch=qa/("yard"+tag)
    verify(batch.name==evidence["batch"] and (batch/"pck.sha256").read_text().strip()==raw["pck"],"images")
    frames=unique(rows(batch/"view-0000.jsonl"))
    probe=qa/("probe"+tag)
    lots=unique(rows(probe/"parcels.jsonl"))
    plan=qa/tag/"snapshot/game/v660/parcels.json"
    manifest=json.loads((qa/tag/"manifest.json").read_bytes())
    verify(digest(plan)==manifest["source"]["v660/parcels.json"] and
           manifest["files"]["TarnowWalk.pck"]==raw["pck"],"plan")
    rings={k:r for k,r,*_ in json.loads(plan.read_bytes())}
    log=(probe/"engine.log").read_text(encoding="utf-8-sig")
    layer=square(lots["D647"])
    wings=plan.with_name("market_wings.json")
    verify(digest(wings)==manifest["source"]["v660/market_wings.json"],"different wing survey")
    market=check_market(log,lots,wings,int(tag[5:]))
    cover,=[json.loads(line.split("carport ",1)[1]) for line in log.splitlines() if line.startswith("TW660 carport ")]
    shelters=check_shelters(cover,lots["osm-1225949162"])
    verify(evidence["approach"]["carport"]==shelters["carport"]
           and evidence["approach"]["market"]==market,"changed measurements")
    court=None
    if "ticket" in evidence["approach"]:
        from test_courts import check_courts
        from test_planty import check_planty
        court=check_courts(log,lots,plan.parent)
        verify(court==evidence["approach"]["courts"] and
               check_planty(log,lots)==evidence["approach"]["ticket"],"changed court survey")
    passage=evidence["approach"].get("passage")
    if "v660/passage_survey.gd" in manifest["source"]:
        from test_passage_survey import check_passage
        verify(check_passage(log)==passage,"changed through route")
    arcade=None
    if "v660/tertil.gd" in manifest["source"]:
        from mesh_audit import audit
        arcade=audit(probe,log,lots,plan)
        verify(arcade==evidence["approach"]["tertil"],"changed gallery evidence")
    groups=group_edges(raw,rings,court,passage,arcade)
    cameras={}
    for view,owners in evidence["camera_overlaps"].items():
        path=batch/(view+".jpg")
        verify(digest(path)==evidence["captures"][path.name],view)
        position=frames[view]["camera"]
        context="inspect"
        extra={}
        if owners==["D647"]:
            context="demolished_footprint"
        elif owners==["D888"]:
            context="inspect_passage"
            extra["nearby_sections"]=cross_section(position,lots["D888"]["passage_sections"])
        cameras[view]=dict(position=position,owners=owners,context=context,**extra)
    return dict(tag=tag,pck=raw["pck"],raw_count=raw["total"],counts={k:len(v) for k,v in groups.items()},
                groups=groups,square=layer,arcade_rays=market["arcade_rays"],shelters=shelters,
                camera_counts=dict(Counter(v["context"] for v in cameras.values())),cameras=cameras,
                note="Diagnostic groups only. Retain all original measurements and review decisions.")


if __name__=="__main__":
    result=annotate(sys.argv[1])
    target=game/"docs/v660"/("context-"+result["tag"]+".json")
    data=json.dumps(result,indent=2,ensure_ascii=False)+"\n"
    if target.exists():
        verify(target.read_text(encoding="utf-8")==data,"retain previous context")
    else:
        target.write_text(data,encoding="utf-8")
    print(result["counts"],result["camera_counts"])
