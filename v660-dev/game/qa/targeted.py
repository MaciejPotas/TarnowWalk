"""Verify an unpacked, targeted audit without overwriting the full-city report."""
import engine660
import json
import math
import re
import sys

import building_policy as policy
from buildings import digest, game, packaged, qa, rows, unique, verify
from camera_clearance import audit
from district import camera_overlap
from mesh_audit import one_survey

ANGLES = ("front", "left", "right", "detail", "control")


def check_shelters(canopy,gate):
    verify(canopy["posts"]==14 and canopy["spans"]==12 and canopy["roofs"]==6
           and len(canopy["clearance"])==6
           and all(math.isfinite(z) and 2<z<=5 for z in canopy["clearance"]),canopy)
    verify(gate["gate_posts"]==4 and gate["open_bays"]==3 and gate["parking_back_wall"] is True,"gate")
    return dict(carport=canopy,gate=dict(posts=gate["gate_posts"],open_bays=gate["open_bays"],wall=True))


@one_survey
def verify_package(tag,candidate=None):
    verify(re.fullmatch(r"W660C\d+",tag), "invalid version")
    root = qa/tag
    unpacked = root/"unpacked"
    manifest = json.loads((root/"manifest.json").read_bytes())
    verify(manifest["revision"]==tag, "wrong revision")
    archive = root/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"
    verify(digest(archive)==manifest["archive"], "ZIP changed")
    for filename,sha in manifest["files"].items():
        verify(digest(unpacked/filename)==sha, filename)
    sha=manifest["files"]["TarnowWalk.pck"]
    source=game
    if candidate is not None:
        verify(re.fullmatch(r"devC[0-9]+",candidate),"candidate name")
        source=(qa/candidate/"game").resolve()
        verify(source.is_relative_to(qa.resolve()) and source.is_dir(),"candidate directory")
        for key in ["parcels.json","eastern.json","revisit.json"]:
            verify(digest(source/"v660"/key)==digest(game/"v660"/key),"different survey "+key)
    resources=packaged(unpacked/"TarnowWalk.pck",source)
    verify({k:digest(path) for k,path in resources.items()}==manifest["source"],"manifest differs from source")
    probe,smoke,photos=(qa/(prefix+tag) for prefix in ("probe","smoke","yard"))
    for folder in (probe,smoke,photos):
        verify((folder/"pck.sha256").read_text().strip()==sha,folder)
        log=(folder/"engine.log").read_text(encoding="utf-8-sig")
        verify(not any(s in log for s in ("ERROR:","WARNING:","NO FLOOR"," FAIL")), folder)
    smoke_log=(smoke/"engine.log").read_text(encoding="utf-8-sig")
    combined=qa/("combined"+tag)
    if combined.exists():
        from capture_districts import check_combined
        verify((combined/"pck.sha256").read_text().strip()==sha,"stale plan")
        verify(digest(combined/"engine.log")==digest(smoke/"engine.log")==digest(photos/"engine.log"),
               "mixed logs")
        flags=(combined/"plan.txt").read_text()
        check_combined(smoke,flags,smoke_log,photos)
        if "--inspect-city" in flags.split():
            from capture_districts import verify_inventory
            verify(digest(probe/"engine.log")==digest(combined/"engine.log"),"mixed geometry and render logs")
            verify_inventory(probe,smoke_log.splitlines(),bundled=True)
    controls=set(re.findall(r"^QA660 (\w+) PASS$",smoke_log,re.M))
    expected={"startup","board","car","driving"}|{f"spawn{i}" for i in range(13)}
    verify(controls==expected and "QA660 END failures=0" in smoke_log, controls)
    samples=unique(rows(probe/"parcels.jsonl"))
    verify(samples.keys()==policy.rules().keys(),"incomplete survey")
    approach={}
    if "garage_fittings(" in resources["v660/inspect.gd"].read_text("utf8"):
        from test_service_garages import check as survey_garages
        survey_garages((probe/"engine.log").read_text("utf-8-sig"),resources["v660/parcels.json"])
    if "trace_kolbe(" in (root/"snapshot/game/v660/inspect.gd").read_text(encoding="utf-8-sig"):
        from test_urszulanki import check_stairs
        prefix="TW660 11F6 treads "
        probe_log=(probe/"engine.log").read_text(encoding="utf-8-sig")
        line,=[v for v in probe_log.splitlines() if v.startswith(prefix)]
        approach=check_stairs(json.loads(line[len(prefix):]))
        if "trace_carport(" in (root/"snapshot/game/v660/inspect.gd").read_text(encoding="utf-8-sig"):
            prefix="TW660 carport "
            line,=[v for v in probe_log.splitlines() if v.startswith(prefix)]
            canopy=json.loads(line[len(prefix):])
            gate=samples["osm-1225949162"]
            approach.update(check_shelters(canopy,gate))
    if "v660/market_wings.gd" in resources:
        from test_market_wings import check_market
        from test_shared import check_shared
        probe_log=(probe/"engine.log").read_text(encoding="utf-8-sig")
        approach.update(market=check_market(probe_log,samples,revision=int(tag[5:])),shared=check_shared(probe_log,samples))
        approach["foreground"]=[json.loads(line[len("TW660 foreground "):])
                                for line in smoke_log.splitlines() if line.startswith("TW660 foreground ")]
    frames=unique(rows(photos/"view-0000.jsonl"))
    if combined.exists() and "--survey-daylight" in (combined/"plan.txt").read_text().split():
        lighting=[f.get("lighting") for name,f in frames.items() if name.startswith("views/")]
        verify(lighting and all(v and len(v)==5 and v[:4]==[1,0,0,False] and
                               0<=v[4]<.05 for v in lighting),"daylight conditions")
        approach["summer_daylight"]=len(lighting)
    if "v660/door_audit.gd" in resources:
        from test_door_audit import check as survey_entries
        approach["entries"]=survey_entries(smoke_log,frames,resources["v660/door_audit.gd"])
        if ("D65C" in approach["entries"]["selected"] and
                "City/-049C-E053 D65C" in resources["v660/geometry_cache.gd"].read_text("utf8")):
            from test_shop_recess import check as survey_recess
            entry=approach["entries"]["selected"]["D65C"]["view"]
            approach["shop_recess"]=survey_recess(probe,probe_log,resources["v660/parcels.json"],
                                                   entry,frames["views/D65C-detail"])
        if ("views/DDF5-detail" in frames and "entrance_points" in
                resources["v660/glowackiego.gd"].read_text("utf8")):
            from test_tower_entries import check as survey_tower
            entry=approach["entries"]["selected"]["DDF5"]["view"]
            approach["tower_doors"]=survey_tower(probe,probe_log,resources["v660/parcels.json"],
                                                  entry,frames["views/DDF5-detail"])
    if "v660/court_survey.gd" in resources:
        from test_courts import check_courts
        approach["courts"]=check_courts(probe_log,samples,source/"v660")
    if "v660/planty_ticket.gd" in resources:
        from test_planty import check_planty
        approach["ticket"]=check_planty(probe_log,samples)
    if "v660/planty_stop.gd" in resources:
        from test_planty import check_stop
        approach["stop"]=check_stop(probe_log,require_vertices=tag!="W660C21")
    if "v660/passage_survey.gd" in resources:
        from test_passage_survey import check_passage
        approach["passage"]=check_passage(probe_log)
    if "v660/tertil.gd" in resources:
        from mesh_audit import audit as check_tertil
        approach["tertil"]=check_tertil(probe,probe_log,samples,resources["v660/parcels.json"])
        if "v660/gallery.gd" in resources:
            verify("leliwita" in approach["tertil"],"missing gallery survey")
        if "v660/rynek5_ground.gd" in resources and "join_shape(" in resources["v660/rynek5_ground.gd"].read_text("utf8"):
            verify("ground" in approach["tertil"]["rynek5"] and
                   "profiles" in approach["tertil"]["leliwita"]["tower"],"missing joint surveys")
        if "regrade_paving()" in resources["v660/tertil.gd"].read_text("utf8"):
            verify("finish" in approach["tertil"],"missing pavement evidence")
    if "v660/inspect.gd" in resources and "access_and_carvings(" in resources["v660/inspect.gd"].read_text("utf8"):
        from test_c36_access import check
        approach["courtyard_apron_and_crest"]=check(probe_log,smoke_log)
    if "v660/market_checks.gd" in resources:
        from test_burek import check as survey_stalls
        approach["market_and_entries"]=survey_stalls(probe,probe_log,smoke_log)
        if "Burek shops " in resources["v660/market_checks.gd"].read_text("utf8"):
            from test_burek import shop_views
            approach["shop_views"]=shop_views(probe_log,frames)
    if "TW660 Zakatna view " in resources["v660/views.gd"].read_text("utf8"):
        from test_zakatna import check as survey_zakatna
        approach["zakatna"]=survey_zakatna(smoke_log,frames,resources["v660/parcels.json"])
    if "v660/zakatna.gd" in resources:
        from test_zakatna import plinth
        approach["zakatna_plinth"]=plinth(probe_log,resources["v660/parcels.json"])
    if "v660/storefronts.gd" in resources:
        from test_storefronts import check as survey_storefronts
        approach["storefronts"]=survey_storefronts(smoke_log,frames,resources["v660/parcels.json"])
    if "v660/savings.gd" in resources:
        from test_savings import check as survey_savings
        approach["walowa_10"]=survey_savings(probe,probe_log,samples,resources["v660/parcels.json"])
    if "v660/office7.gd" in resources:
        from test_party_limits import check as survey_party
        whole="COMMON_WALLS" in resources["v660/district.gd"].read_text("utf8")
        approach["shared_limits"]=survey_party(probe,probe_log,samples,resources["v660/parcels.json"],whole)
    if "v660/smolik.gd" in resources:
        from test_smolik import check as survey_smolik
        code=resources["v660/smolik.gd"].read_text("utf8")
        approach["krasinskiego_8"]=survey_smolik(probe,probe_log,samples,resources["v660/parcels.json"],
                                                 "Smolik_Masonry" in code,"if i==5:" in code)
    if "v660/seminary.gd" in resources and "garden_portico(" in resources["v660/seminary.gd"].read_text("utf8"):
        from test_garden import check as survey_garden
        approach["seminary"]=survey_garden(probe,probe_log,samples)
        if "garden_planting(" in resources["v660/inspect.gd"].read_text("utf8"):
            from test_wsd_grounds import check as survey_grounds
            approach["seminary_grounds"]=survey_grounds(probe_log,resources)
        if "v660/wsd_roof.gdshader" in resources:
            from test_wsd_roof import check as survey_roof
            dedicated="WSD_StandingSeam" in resources["v660/seminary.gd"].read_text("utf8")
            approach["seminary_roof"]=survey_roof(probe,probe_log,
                smoke_log if dedicated and "views/DDB9-front" in frames and approach.get("summer_daylight") else None)
    if "v660/motion_academy.gd" in resources and "AcademyLantern" in resources["v660/motion_academy.gd"].read_text("utf8"):
        from test_academy import check as survey_academy
        approach["academy"]=survey_academy(smoke_log,samples)
    if "v660/geometry_cache.gd" in resources and "Bernardynska_24a_Apse" in resources["v660/geometry_cache.gd"].read_text("utf8"):
        from test_bernardynska import check as survey_bernardynska
        approach["bernardynska"]=survey_bernardynska(probe,probe_log,samples,resources["v660/parcels.json"],
                                                      "v660/sikorskiego_return.gd" in resources)
    if "v660/regrade_d760.gd" in resources:
        from test_west_survey import west,camera_checks,additional_cameras
        approach["west"]=west(probe_log,samples)
        approach["camera_gaps"]=camera_checks(smoke_log,frames,additional_cameras(resources))
    if "v660/drive_checks.gd" in resources:
        from drive_audit import audit_drive
        images=combined/"drive" if combined.exists() else smoke/"drive"
        required='qa.shot("drive/' in resources["v660/drive_checks.gd"].read_text("utf8")
        canopy="func _clear_canopy(" in resources["v660/mobility.gd"].read_text("utf8")
        sync="var hold_board=" in resources["v660/verify.gd"].read_text("utf8")
        approach["driving"]=audit_drive(smoke/"telemetry.jsonl",images if required else None,canopy,
                                        synchronized_board=sync)
    keys={name[6:-6] for name in frames if name.startswith("views/") and name.endswith("-front")}
    verify(keys and keys<=samples.keys(), "unknown views")
    verify(frames.keys()=={f"views/{key}-{angle}" for key in keys for angle in ANGLES},"incomplete views")
    evidence={}
    for name,row in frames.items():
        verify(row["renderer"]=="forward_plus" and row["size"]==[1920,1080]
               and engine660.valid_display(row) and row["profile"]==row["quality"]==2,name)
        image=photos/(name+".jpg")
        content=image.read_bytes()
        verify(len(content)>10000 and content.startswith(b"\xff\xd8") and content.endswith(b"\xff\xd9"),image)
        evidence[image.name]=digest(image)
    clearance=audit(frames)
    overlaps=camera_overlap(frames)
    lots={x[0]:x for x in json.loads((game/"v660/parcels.json").read_bytes())}
    plan={x[0]:x for x in json.loads((game/"v660/eastern.json").read_bytes())}
    subjects={}
    for key in sorted(keys):
        metrics=samples[key]
        item=dict(minimum=policy.limit(key), category=policy.NAMES[policy.limit(key)],
                  footprint=lots[key][1], height=lots[key][3], status="READY FOR REVIEW")
        for field in ("samples","ground","direct_contacts","issues","materials","unverified_edges"):
            item[field]=metrics[field]
        if key in plan:
            row=plan[key]
            verify(row[1]==item["footprint"] and abs(row[4]-item["height"])<.011,key)
            item.update(floors=row[5],eaves=row[3],source=row[11])
            if item["minimum"]==70 and row[10]=="yard":
                item.update(reconstruction="APPROXIMATE",roof="estimated ridge",finish=row[9])
        if (not item["samples"] or item["ground"]!=item["samples"] or item["direct_contacts"]!=item["samples"]
                or item["materials"] or item["unverified_edges"] or item["issues"]
                or any(name.startswith("views/"+key+"-") for name in overlaps)
                or any(report["blocked"] and name.startswith("views/"+key+"-")
                       for name,report in approach.get("camera_gaps",{}).items())):
            item["status"]="CHECK REQUIRED"
        subjects[key]=item
    return dict(tag=tag,archive=manifest["archive"],pck=sha,source_files=len(resources),
                smoke=sorted(controls),measured=len(samples),ground=sum(s["ground"] for s in samples.values()),
                probe_issues={k:s["issues"] for k,s in samples.items() if s["issues"]},
                camera_overlaps=overlaps,clearance=clearance,subjects=subjects,approach=approach,
                captures=evidence,thresholds={k:r["minimum"] for k,r in subjects.items()},
                count=len(keys),batch=photos.name,scores={},sheets={},both_scores_met=[],release="NOT VERIFIED")


def local_report(result):
    """Keep the per-package review separate from the last full audit."""
    data=result["subjects"]
    stats=unique(rows(qa/("probe"+result["tag"])/"parcels.jsonl"))
    candidates={r["physical_id"]:r["candidate"] for r in policy.read("osm_address_candidates.csv")}
    listing=[]
    markers=[]
    areas={r[0]:r[1] for r in json.loads((game/"v660/parcels.json").read_bytes())}
    for row in policy.read("building_inventory.csv"):
        key=row["id"] if row["id"] in stats else row["physical_id"]
        metrics=stats[key]
        item=data.get(key,{})
        n=policy.limit(key)
        name=row["address"]
        if key=="11F6":name="Kościół św. Maksymiliana Kolbego"
        if key=="11FA":name="Klasztor Urszulanek"
        if key=="twB24a":name="Bernardyńska 24 - apsyda"
        approximate=item.get("reconstruction")=="APPROXIMATE"
        state="pending" if not item else "partial" if item["status"]=="READY FOR REVIEW" else "bad"
        note=policy.NAMES[n]
        if approximate:
            note+=f". Wysokość szacowana {item['height']} m, liczba kondygnacji {item['floors']}. Potrzebna ocena obrysu, dachu i otoczenia."
        ring=areas[key]
        markers.append([sum(x for x,z in ring)/len(ring),sum(z for x,z in ring)/len(ring),state,key])
        listing.append([key,name,"","",state,result["batch"] if item else "",item.get("source",row["reference"]),
                        note,row["physical_id"],[],metrics["direct_contacts"],metrics["samples"],
                        metrics["unverified_edges"]," | ".join(metrics["issues"]),candidates.get(row["physical_id"],""),
                        n,"APPROXIMATE" if approximate else "UNASSESSED"])
    report=dict(tag=result["tag"],pck=result["pck"],unique_captures=len(data),smoke=len(result["smoke"]),
                ground=result["ground"],targeted=True,groups={},verified=0,approximate=0,
                estimates=sum(r.get("reconstruction")=="APPROXIMATE" for r in data.values()))
    bundle=dict(rows=listing,markers=markers,report=report,streets=[],cars=[])
    template=(game/"qa/buildings.html").read_text(encoding="utf-8-sig")
    text=template.replace("/*DATA*/",json.dumps(bundle,ensure_ascii=False).replace("</","<\\/"))
    (policy.DOCS/("buildings-"+result["tag"]+".html")).write_text(text,encoding="utf8")


if __name__=="__main__":
    import argparse
    parser=argparse.ArgumentParser()
    parser.add_argument("tag")
    parser.add_argument("--candidate",help="Compare the archive to a named staging tree before integration.")
    args=parser.parse_args()
    result=verify_package(args.tag,args.candidate)
    target=policy.DOCS/("evidence-"+result["batch"]+".json")
    data=json.dumps(result,indent=2,ensure_ascii=False)+"\n"
    if target.exists():
        verify(target.read_text(encoding="utf8")==data,"retain previous evidence")
    else:
        target.write_text(data,encoding="utf8")
    local_report(result)
    print(result["tag"],result["count"],len(result["captures"]),result["camera_overlaps"],
          result["probe_issues"],result["pck"])
    failures=result["approach"].get("driving",{}).get("failures",[])
    verify(not failures,failures)
