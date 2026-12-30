"""Join one build's survey reports. Preserve all raw gaps, never assign grades."""
from collections import Counter
import json
from pathlib import Path
import re
import sys

REPORTS = "edges context aliases mapped tower drum shop evidence-yard".split()


def require(ok, message):
    if not ok:
        raise ValueError(message)


def load(tag, folder):
    require(re.fullmatch(r"W660C[0-9]+", tag), "invalid build tag")
    return {name: json.loads((folder / (name + ("" if name == "evidence-yard" else "-")
                                        + tag + ".json")).read_bytes()) for name in REPORTS}


def key(row):
    return row["id"], row["edge"]


def check(tag, reports):
    yard = reports["evidence-yard"]
    require(yard["tag"] == tag and yard["pck"] == reports["edges"]["pck"], "mixed evidence: yard")
    return join(tag, reports, yard["approach"]["tertil"])


def join(tag, reports, survey):
    raw, context, aliases, mapped, tower, drum, shop = (reports[k] for k in REPORTS[:-1])
    pck = raw["pck"]
    require(re.fullmatch("[0-9a-f]{64}", pck), "invalid PCK digest")
    for name in REPORTS[:-1]:
        report = reports[name]
        require(report["tag"] == tag and report["pck"] == pck, "mixed evidence: " + name)
    rows = {key(r): r for r in raw["edges"]}
    require(len(rows) == len(raw["edges"]) == raw["total"], "duplicate or missing edge")
    for report in context, aliases, mapped:
        require(report["raw_count"] == len(rows), "raw count mismatch")
    groups = context["groups"]
    require(context["counts"] == {k: len(v) for k, v in groups.items()}, "context counts")
    labelled = [r for group in groups.values() for r in group]
    require(Counter(map(key, labelled)) == Counter(rows.keys()), "context coverage")
    require(all(r["reason"] == rows[key(r)]["reason"] for r in labelled), "changed reason")
    walls = set(map(key, groups["inspect_wall"]))
    sources = {}

    def add(pair, name):
        require(pair in walls and pair not in sources, f"unexpected or duplicate {pair}")
        sources[pair] = name
        return rows[pair]["measurements"]

    for site, data in aliases["sites"].items():
        require(data["profiles"] and data["canonical_contacts"] > 0, "missing canonical profile")
        for edge in data["osm_edges"]:
            add((site, edge), "aliases")
    for profile in mapped["profiles"]:
        hits = add((profile["source"], profile["edge"]), "mapped")
        dirs = profile["directions"]
        require(len(dirs) == 2, "missing direction")
        for i, direction in enumerate(dirs):
            require([x["actual_m"] for x in direction["stations"]] ==
                    [pair[i][0] for pair in hits], "mapped contacts")
    hits = add(key(shop), "shop")
    require([(r["station"], r["front_m"], r["rear_m"]) for r in shop["stations"]] ==
            [(i, a[0], b[0]) for i, (a, b) in enumerate(hits, 1)], "shop stations")
    require(sorted(tower["raw_edges"]) == [1, 4, 5, 7], "tower survey changed")
    plan = tower["edge_1"]
    require(plan["max_radius_in_plan_m"] < plan["minimum_drum_apothem_m"], "tower plan")
    add((tower["id"], 1), "tower")
    hits = add((tower["id"], 7), "tower")
    side = tower["edge_7"]
    require([(r["fraction"], r["hit_m"]) for r in side["contacts"]] ==
            [(i / 4, h[0]) for i, pair in enumerate(hits, 1)
             for h in pair if h and h[2] == side["owner"]], "tower returns")
    expected = []
    for edge in (4, 5):
        hits = add((tower["id"], edge), "drum")
        expected.extend((edge, i / 4, pair[0][0]) for i, pair in enumerate(hits, 1))
    require([(r["edge"], r["fraction"], r["contact_m"]) for r in drum["samples"]] ==
            expected, "drum samples")
    for edge in (4, 5, 6):
        add(("D7D1", edge), "hall")
        require(survey["hall"][str(edge)]["casts"] == 57, "incomplete hall profile")
    require(survey["junction"]["count"] == 18, "incomplete hall junction")
    require(walls == sources.keys(), f"unmatched walls: {sorted(walls - sources.keys())}")
    return dict(tag=tag, pck=pck, raw_count=len(rows), groups=context["counts"],
                wall_sources=dict(Counter(sources.values())),
                edges=[dict(id=r["id"], edge=r["edge"], source=sources.get(key(r), group))
                       for group, items in groups.items() for r in items])


if __name__ == "__main__":
    folder = Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).resolve().parents[1] / "docs/v660"
    print(json.dumps(check(sys.argv[1], load(sys.argv[1], folder)), indent=2))
