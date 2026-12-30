"""Verify that a paired test used both original polylines, without shortcuts."""


def exact_order(rows,manifest,tasks):
    observed=[[r["id"],r["mode"]] for r in rows]
    if (not observed or manifest["expected"]!=len(observed) or observed!=manifest["cases"]
            or observed!=[[t[0],t[2]] for t in tasks] or len({tuple(p) for p in observed})!=len(observed)
            or any(r["trace"]!=r["id"]+"-"+r["mode"]+".jsonl" for r in rows)):
        raise ValueError("Archived case mismatch")


def prefix(tasks,original,through):
    ends=[i+1 for i,t in enumerate(original) if t[0]==through]
    if not ends or tasks!=original[:ends[-1]]:
        raise ValueError("Changed order, geometry or incomplete prefix")


def directions(rows,manifest,tasks,ways,allowed):
    observed=[(r["id"],r["mode"]) for r in rows]
    exact_order(rows,manifest,tasks)
    if manifest["direction"]!="both":
        raise ValueError("Paired case mismatch")
    requested={(tag.partition("_")[2],mode) for tag,mode in observed}
    if not requested<=allowed:
        raise ValueError("Unknown paired ways")
    expected={(prefix+"_"+key,mode) for key,mode in requested for prefix in ("fwd","rev")}
    if set(observed)!=expected:
        raise ValueError("Missing direction")
    for case,task in zip(rows,tasks):
        prefix,_,key=case["id"].partition("_")
        name,kind,line,_=ways[key]
        if task[1]!=name or task[4]!=kind or task[3]!=(line[::-1] if prefix=="rev" else line):
            raise ValueError("Paired geometry mismatch")
        case["direction"]="reverse" if prefix=="rev" else "forward"
        case["paired_way"]=key
    return expected
