"""Reject partial initialization even if Godot exits successfully."""
import json
import re
import sys
from buildings import digest, qa, verify
from edge_report import report
from test_hall_profile import origins, junction
from test_west_survey import read


def check_log(log):
    verify(not any(s in log for s in ("ERROR:", "WARNING:", " FAIL", "NO FLOOR")), "engine diagnostics")
    for marker in ("TW660 sectors loaded ", "TW660 WSD returns ", "TW660 monastery twB24 ",
                   "TW660 Lwowska ", "TW660 Goldhammera ", "TW_DECF grade=", "MENU "):
        verify(any(line.startswith(marker) for line in log.splitlines()), marker)
    verify(sorted(re.findall(r"^PLACE (\d+) true$", log, re.M),key=int)==list(map(str,range(13))), "starts")
    for marker in ("BOARD 2","CAR 1","DONE bad=0"):
        verify(log.splitlines().count(marker)==1, marker)
    speed,=re.findall(r"^DRIVING ([0-9.]+)$",log,re.M)
    verify(float(speed)>1., "drive")
    return float(speed)


def inspect(tag):
    verify(re.fullmatch(r"W660C[0-9]+",tag),"tag")
    root=qa/tag
    manifest=json.loads((root/"manifest.json").read_bytes())
    raw=report(tag)
    verify(manifest["revision"]==tag and raw["pck"]==manifest["files"]["TarnowWalk.pck"],"mixed build")
    path=root/"snapshot/game/v660/parcels.json"
    verify(digest(path)==manifest["source"]["v660/parcels.json"],"different outline")
    ring,=[row[1] for row in json.loads(path.read_bytes()) if row[0]=="D7D1"]
    log=(qa/("probe"+tag)/"engine.log").read_text(encoding="utf-8-sig")
    speed=check_log(log)
    side,=read(log,"hall junction")
    starts,=read(log,"hall origins")
    edge,=[hits for n,hits in read(log,"hall profile") if n==4]
    verify(len(edge)==57 and [i for i,h in enumerate(edge) if h is None]==list(range(51,57)),
           "review changed tower cross section")
    return dict(tag=tag,pck=raw["pck"],speed=speed,raw_count=raw["total"],
                junction=junction(side,ring),origins=origins(starts,ring))


def join_geometry(tag):
    """Use live measurements alone. Do not generate a graphics receipt."""
    from buildings import rows, unique
    from survey_context import group_edges, square
    from edge_crosscheck import join
    from mesh_audit import audit
    from test_courts import check_courts
    from test_passage_survey import check_passage
    import test_west_aliases, test_mapped_edges, test_tower_join, test_drum_offsets, test_shop_offsets
    result=inspect(tag)
    raw=report(tag)
    probe=qa/("probe"+tag)
    plan=qa/tag/"snapshot/game/v660/parcels.json"
    rings={k:ring for k,ring,*rest in json.loads(plan.read_bytes())}
    lots=unique(rows(probe/"parcels.jsonl"))
    square(lots["D647"])
    log=(probe/"engine.log").read_text(encoding="utf-8-sig")
    arcade=audit(probe,log,lots,plan)
    groups=group_edges(raw,rings,check_courts(log,lots,plan.parent),check_passage(log),arcade)
    counts={k:len(v) for k,v in groups.items()}
    identity=dict(tag=tag,pck=result["pck"])
    context=dict(**identity,groups=groups,counts=counts,raw_count=raw["total"])
    reports=dict(edges=raw,context=context,aliases=test_west_aliases.audit(tag),
                 mapped=test_mapped_edges.audit(tag),tower=test_tower_join.audit(tag),
                 drum=test_drum_offsets.audit(tag),shop=test_shop_offsets.audit(tag))
    joined=join(tag,reports,arcade)
    result.update(walls=joined["wall_sources"],groups=counts,edges=joined["edges"],
                  hall=arcade["hall"]["4"],scope="geometry only")
    return result


if __name__=="__main__":
    print(json.dumps(join_geometry(sys.argv[1]),indent=2))
