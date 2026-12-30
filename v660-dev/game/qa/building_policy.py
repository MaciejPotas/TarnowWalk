"""Use the same class for every alias of a physical property."""
import csv
import json
import re
from functools import lru_cache
from pathlib import Path

GAME = Path(__file__).resolve().parents[1]
DOCS = GAME / "docs/v660"
NAMES = {85: "Zabytek lub dominanta", 80: "Główna ulica lub plac",
         75: "Pozostała zabudowa", 70: "Zabudowa drugoplanowa"}
LANDMARKS = set("""
D719 D7D1 DF82 DB16 0755 11F6 11FA twB24 twB24a DDB9 DD1B DE03
osm-910126414 D678 DB86 D72B
""".split())
# Dedicated yard models in yards.gd and rear wings in eastern.json.
# Missing addresses or missing photography never qualify on their own.
BACKGROUND = set("""
E1CB E813 osm-1032365459 osm-1225949162
twL02w twS04 twS06 twL01e twL03e twSZ41 twSZ45 twSZ46 twSZ54
twB24b twB21w twF09 twF06w twF08w twPR1 twPR2 twPR4 twPR5 twLE10
D74F 11FC 11FD 1129 0EFF E198 DC6F DA5D E747 E9B5
osm-221182804 osm-221182839 osm-1034601496 osm-1034601498 osm-1034601499
osm-1034601500 osm-1034601521 osm-1036392811 osm-1036649359 osm-1037212970 osm-1445886827
osm-221182696 osm-221182899 osm-221182951 osm-221182959 osm-221183016
osm-1034298916 osm-1034298918 osm-1034298929 osm-1034601497
""".split())
MAIN = re.compile(r"\b(?:Rynek|Krakowska|Wałowa|Katedralna|Plac Katedralny|"
                  r"Plac Kazimierza Wielkiego|Plac Jana III Sobieskiego|"
                  r"Lwowska|Bernardyńska|Mościckiego|Piłsudskiego|Narutowicza|"
                  r"Bema|Legionów|Goldhammera|Targowa)\b", re.I)


def read(name):
    with (DOCS / name).open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def classify(physical, addresses):
    if physical in LANDMARKS:
        return 85
    if physical in BACKGROUND:
        return 70
    if (re.fullmatch(r"twL(?:E)?\d+", physical) or physical.startswith("twGH")
            or any(MAIN.search(address) for address in addresses)):
        return 80
    return 75


@lru_cache(maxsize=1)
def rules():
    ids = set(json.loads((GAME / "v660/revisit.json").read_bytes()))
    candidates = {x["physical_id"]: x["candidate"] for x in read("osm_address_candidates.csv")}
    aliases, addresses = {}, {}
    for row in read("building_inventory.csv"):
        physical = row["physical_id"]
        key = row["id"] if row["id"] in ids else physical
        if not physical or key in aliases:
            raise ValueError(f"Missing or ambiguous building: {key}")
        aliases[key] = physical
        addresses.setdefault(physical, set()).update([row["address"], candidates.get(physical, "")])
    if aliases.keys() != ids or LANDMARKS & BACKGROUND or (LANDMARKS | BACKGROUND) - addresses.keys():
        raise ValueError("Check survey IDs and building classes")
    return {key: classify(physical, addresses[physical]) for key, physical in aliases.items()}


def limit(key):
    return rules()[key]


def summary(points):
    below = {key: n for key, n in points.items() if n < limit(key)}
    return dict(reviewed=len(points), threshold=len(points)-len(below), below=below)


def qualified(ids, scores):
    return sorted(key for key in ids if all(scores[cat].get(key, -1) >= limit(key)
                  for cat in ("architecture", "visual")))


def check_basis(key, row):
    if not row.get("reference_urls", "").strip():
        raise ValueError(f"Missing architectural evidence: {key}")
    if row.get("architecture_gate") != "APPROXIMATE":
        return
    if limit(key) != 70:
        raise ValueError(f"Approximation outside the background class: {key}")
    for field in ("photo_search", "footprint", "height", "roof", "context", "evidence"):
        if not row.get(field, "").strip():
            raise ValueError(f"Missing {field} for approximate reconstruction: {key}")


def preview():
    """Recalculate the score gates without changing the historical decisions."""
    thresholds = rules()
    result = []
    for row in read("building_inventory.csv"):
        key = row["id"] if row["id"] in thresholds else row["physical_id"]
        n = thresholds[key]
        a, v = row["architecture"], row["visual"]
        result.append(dict(id=key, physical_id=row["physical_id"], address=row["address"],
                           category=NAMES[n], minimum=n, probe=row["probe_run"],
                           architecture=a, visual=v, prior_decision=row["validation"],
                           scores_met=bool(a and v and min(int(a), int(v)) >= n),
                           approximation_eligible=n == 70 and not a))
    with (DOCS/"building_policy.csv").open("w", encoding="utf-8-sig", newline="") as stream:
        writer=csv.DictWriter(stream, fieldnames=result[0].keys(), lineterminator="\n")
        writer.writeheader()
        writer.writerows(result)
    for n in NAMES:
        batch=[r for r in result if r["minimum"]==n]
        print(n, len(batch), len({r["physical_id"] for r in batch}),
              sum(r["scores_met"] for r in batch), sum(r["approximation_eligible"] for r in batch))


if __name__ == "__main__":
    preview()
