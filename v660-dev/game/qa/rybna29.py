"""Audit the Wałowa 29 local geometry or the shared --inspect log."""
import json
import math
import sys
from pathlib import Path

ENTRIES = [(1, 2.308), (1, 8.314), (7, 1.973), (7, 5.083), (7, 8.243)]
PROBES = [(side, x, step) for side, x in ENTRIES for step in (.46, .85, 1.22)]
BAY = [3.6505, 9.7015, 1.22, 4, 19.2185]


def record(text, key):
    rows = [json.loads(s[len(key)+1:]) for s in text.splitlines() if s.startswith(key + ' ')]
    if len(rows) != 1 or not isinstance(rows[0], list):
        raise ValueError('missing or duplicate ' + key)
    return rows[0]


def check(log, local=True):
    bay = record(log, 'TW_29_BAY')
    if bay != BAY:
        raise ValueError('oriel dimensions or side lights')
    if local:
        samples = record(log, 'TW_29_APPROACH')
        if len(samples) != len(PROBES):
            raise ValueError('incomplete approaches')
        for row, expected in zip(samples, PROBES):
            if (not isinstance(row, list) or len(row) != 5 or tuple(row[:3]) != expected
                    or not all(type(x) in (float, int) and math.isfinite(x) for x in row)
                    or abs(row[3]) >= .18 or not 0 <= row[4] < .002):
                raise ValueError('invalid DBAB probe')
        return max(abs(r[3]) for r in samples)
    # The full game logs the door centres in world coordinates.
    block = next(b for b in json.loads((Path(__file__).resolve().parents[1] /
                 'v660/blocks.json').read_bytes()) if b[0] == 'DBAB')
    doors = [json.loads(line.split(' ', 3)[3]) for line in log.splitlines()
             if line.startswith('TW660 access path ["DBAB",')]
    for side, x in ENTRIES:
        a, b = block[1][side-1:side+1]
        point = [p + (q-p) * x / math.dist(a, b) for p, q in zip(a, b)]
        matches = [d for d in doors if math.dist(point, d[1:3]) < .002]
        if len(matches) != 1 or not any(hit[0] is not None and
                abs(hit[0] - matches[0][3] + matches[0][4] * .5) < .2 and
                hit[2] is not None and hit[2] < .1 for hit in matches[0][-1]):
            raise ValueError(('missing, duplicate or blocked entrance', side, x))
    return len(ENTRIES)


if __name__ == '__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig'), '--local' in sys.argv))
