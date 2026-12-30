"""Verify the five custom shop doors against parcel axes and physical hits."""
import json
import math
import unittest

from buildings import verify
from test_door_audit import margins
from test_west_survey import read


# Endpoints, fractional station or absolute distance, offset, clear width.
DOORS = {
    "DCF8": (1, 2, .57, .398, .943),
    "DCF9": (1, 2, .853, .398, 1.327),
    "DCFA": (1, 2, .191, .398, 1.039),
    "E08C": (2, 1, 5.568, .452, 1.162),
    "E08E": (0, 4, .5, .452, 1.367),
}


def anchor(key, ring):
    a, b, t, offset, width = DOORS[key]
    x, z = ring[a]
    length = math.dist(ring[a], ring[b])
    dx, dz = [(v-u)/length for u, v in zip(ring[a], ring[b])]
    distance = t if key == "E08C" else t*length
    return ((x+dx*distance-dz*offset, z+dz*distance+dx*offset),
            (dx, 0, dz), (-dz, 0, dx), width)


def check_hits(center, side, width, height, hits):
    verify(len(hits) == 9, "incomplete shop rays")
    owners = {owner for _, owner in hits}
    verify(len(owners) == 1 and next(iter(owners)).startswith("/root/Tarnow/OldTownEast/"),
           "wrong shop collider")
    grid = [(u, v) for u in (-.35, 0, .35) for v in (-.36, 0, .36)]
    for (point, _), (u, v) in zip(hits, grid):
        target = [center[i]+side[i]*u*width+(height*v if i == 1 else 0) for i in range(3)]
        verify(math.dist(point, target) <= .196, "obstructed shop ray")
    return next(iter(owners))


def check(log, frames, path):
    rings = {k: ring for k, ring, *_ in json.loads(path.read_bytes())}
    records = read(log, "shop leaf")
    expected = {key for key in DOORS if "views/"+key+"-detail" in frames}
    verify(len(records) == len(expected) and {r[0] for r in records} == expected,
           "missing or duplicate shop view")
    results = {}
    owners = set()
    for key, center, side, normal, width, height, eye, ground, hits in records:
        pos, axis, outward, span = anchor(key, rings[key])
        verify(max(math.dist(center[::2], pos), math.dist(axis, side),
                   math.dist(outward, normal), abs(span-width)) < .002, "shop anchor "+key)
        owner = check_hits(center, side, width, height, hits)
        verify(owner not in owners, "repeated shop collider")
        owners.add(owner)
        row = dict(camera=eye, ground=ground, height=height, normal=normal,
                   side=side, center=center, rays=len(hits))
        gap = margins(frames["views/"+key+"-detail"], row, half_width=width*.5)
        verify(gap > .06, "cropped shop "+key)
        results[key] = dict(margin=gap, rays=len(hits), width=width)
    return results


class StorefrontTests(unittest.TestCase):
    def test_rays(self):
        owner = "/root/Tarnow/OldTownEast/leaf"
        hits = [([u, v, 0], owner) for u in (-.35, 0, .35) for v in (-.72, 0, .72)]
        args = ([0, 0, 0], [1, 0, 0], 1, 2)
        self.assertEqual(check_hits(*args, hits), owner)
        for bad in (hits[:-1], hits[::-1], hits[:8]+[(hits[-1][0], owner+"x")]):
            with self.assertRaises(ValueError):
                check_hits(*args, bad)
