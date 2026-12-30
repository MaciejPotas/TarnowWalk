"""Replay the export surveys without Godot. Keep diagnostics separate from acceptance."""
from collections import Counter
import json
import sys
from buildings import digest,game,verify
from edge_report import report
from survey_context import annotate
import shared_edges
import test_drum_offsets
import test_hall_offsets
import test_mapped_edges
import test_shop_offsets
import test_tower_join
import test_west_aliases


def combine(raw,groups,extra):
    rows={}
    for r in raw["edges"]:
        key=r["id"],r["edge"]
        verify(key not in rows,"duplicate survey edge")
        rows[key]=dict(id=key[0],edge=key[1],reason=r["reason"])
    verify(len(rows)==raw["total"],"incomplete survey")
    for category,items in groups.items():
        for item in items:
            key=item["id"],item["edge"]
            verify(key in rows and "context" not in rows[key] and
                   rows[key]["reason"]==item["reason"],"unexpected or repeated context")
            rows[key].update(context=category,evidence="context")
    verify(all("context" in r for r in rows.values()),"missing context")
    for key,source in extra:
        verify(key in rows and rows[key]["context"]=="inspect_wall" and
               rows[key]["evidence"]=="context","unexpected or repeated wall")
        rows[key]["evidence"]=source
    missing=[key for key,r in rows.items() if r["context"]=="inspect_wall" and r["evidence"]=="context"]
    verify(not missing,("still unexamined",missing))
    return list(rows.values())


def save(name,result):
    path=game/"docs/v660"/f"{name}-{result['tag']}.json"
    if path.exists():
        verify(json.loads(path.read_bytes())==result,"changed "+name+" evidence")
    else:
        with path.open("x",encoding="utf-8") as file:
            file.write(json.dumps(result,ensure_ascii=name not in ("edges","context","aliases"),indent=2)+"\n")
    return digest(path)


def audit(tag):
    raw=report(tag)
    receipts={"edges":save("edges",raw)}
    data={}
    for name,run in [("shared",shared_edges.audit),("context",annotate),
                     ("aliases",test_west_aliases.audit),("mapped",test_mapped_edges.audit),
                     ("tower",test_tower_join.audit),("drum",test_drum_offsets.audit),
                     ("shop",test_shop_offsets.audit),("hall",test_hall_offsets.audit)]:
        item=run(tag)
        verify(item["tag"]==tag and item["pck"]==raw["pck"],"mixed versions")
        receipts[name]=save(name,item)
        data[name]=item
    extra=[((key,n),"aliases") for key,site in data["aliases"]["sites"].items() for n in site["osm_edges"]]
    extra.extend(((p["source"],p["edge"]),"mapped") for p in data["mapped"]["profiles"])
    tower=data["tower"]
    extra.extend(((tower["id"],n),"tower") for n in tower["raw_edges"] if "edge_"+str(n) in tower)
    for name,field in [("drum","samples"),("hall","stations")]:
        record=data[name]
        counts=Counter(r["edge"] for r in record[field])
        verify(counts and set(counts.values())=={3},"missing stations")
        extra.extend(((record.get("id",tower["id"]),n),name) for n in sorted(counts))
    shop=data["shop"]
    extra.append(((shop["id"],shop["edge"]),"shop"))
    items=combine(raw,data["context"]["groups"],extra)
    return dict(tag=tag,pck=raw["pck"],raw_count=raw["total"],raw_records=raw["unresolved_buildings"],
                receipts=receipts,counts=dict(Counter(r["evidence"] for r in items)),edges=items,
                note="Each row links to supplementary measurements. No map gaps removed or PASS awarded.")


if __name__=="__main__":
    result=audit(sys.argv[1])
    print(result["counts"],save("edge-index",result))
