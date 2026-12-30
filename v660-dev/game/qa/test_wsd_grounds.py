"""Cross-check rendered tree positions and physics against the access route and DEM."""
import json
import math
import struct
import unittest

from buildings import verify
from test_west_survey import read


def distance(x, z, points):
    best = math.inf
    for (a, b), (c, d) in zip(points, points[1:]):
        u, v = c-a, d-b
        if u or v:
            t = min(1., max(0., ((x-a)*u+(z-b)*v)/(u*u+v*v)))
            best = min(best, math.hypot(x-a-t*u, z-b-t*v))
    return best


def check_stem(row, route, loop, ground):
    x, y, z, radius, body_shift, crown_shift, hit = row
    verify(-141 < x < -89 and -389 < z < -285 and .05 < radius < .24, row)
    verify(hit is True and 0 <= body_shift < .001 and 0 <= crown_shift < .001, row)
    verify(abs(y-ground) < .02, ("floating root", row))
    road = distance(x,z,route)-radius
    walk = min(distance(x,z,loop),distance(x,z,[(-97,-337),(-86,-337)]),
               distance(x,z,[(-115,-389),(-115,-375)]),
               distance(x,z,[(-115,-299),(-115,-284)]))-radius
    verify(road > 5.2 and walk > 2.1, ("blocked path", row, road, walk))
    return road, walk


def check(log, resources):
    (record,) = read(log,"WSD planting")
    records, beds = record
    verify(len(records)==19 and len({(r[0],r[2]) for r in records})==19, "WSD trees")
    verify(len(beds)==2 and beds[0]>10000 and beds[1]>40000, "WSD borders")
    route = json.loads(resources["v660/ways.json"].read_bytes())["190640259"][2]
    loop = [(-115+18*math.cos(t*math.tau/720),-337+38*math.sin(t*math.tau/720))
            for t in range(721)]
    data = resources["v660/terrain.bin"].read_bytes()
    left, top, width, _ = struct.unpack_from("<4i", data)
    clearances = []
    for r in records:
        index = (round(r[2])-top)*width + round(r[0])-left
        height, margin, _ = struct.unpack_from("<3f",data,16+12*index)
        verify(margin < -1.5, ("road margin",r,margin))
        clearances.append(check_stem(r,route,loop,height))
    road, walk = map(min,zip(*clearances))
    return dict(stems=len(records),road_axis_m=road,path_axis_m=walk,bed_vertices=beds)


class GroundTests(unittest.TestCase):
    def test_projection(self):
        self.assertAlmostEqual(distance(1,3,[(0,1),(3,1)]),2)
        self.assertAlmostEqual(distance(6,5,[(0,1),(3,1)]),5)

    def test_contact_and_paths(self):
        row = [-110,-10,-320,.12,0,0,True]
        route = [(-86,-370),(-86,-310)]
        loop = [(-97,-370),(-97,-310)]
        check_stem(row,route,loop,-10)
        for field,value in [(0,-97),(1,-11),(4,.1),(5,.1),(6,False)]:
            with self.subTest(field=field), self.assertRaises(ValueError):
                check_stem(row[:field]+[value]+row[field+1:],route,loop,-10)
        with self.assertRaises(ValueError):
            check_stem(row,[(-110,-370),(-110,-310)],loop,-10)
