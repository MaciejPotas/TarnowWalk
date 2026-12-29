"""Audit actual DF82 portal geometry. No colour/snow assumptions or raster sampling."""
from pathlib import Path
import json
import math
import struct
import sys


def scene(folder):
    result = {}
    with (folder/'faces.bin').open('rb') as f:
        for path, count in json.loads((folder/'scene.json').read_bytes())['entries']:
            row = result.setdefault(path, [])
            for _ in range(count):
                row.append([struct.unpack('<fff', f.read(12)) for i in range(3)])
        assert not f.read(1)
    return result


def plane(t):
    (x, y, z), (a, b, c), (u, v, w) = t
    det = (a-x)*(w-z) - (c-z)*(u-x)
    if abs(det) < 1e-8:
        return None
    dx = ((b-y)*(w-z)-(v-y)*(c-z))/det
    dz = ((a-x)*(v-y)-(u-x)*(b-y))/det
    return lambda p, q: y + dx*(p-x) + dz*(q-z)


def area(poly):
    if len(poly) < 3:
        return 0.
    x, _, z = poly[0]
    return .5 * sum((a-x)*(d-z)-(b-z)*(c-x)
                    for (a, _, b), (c, _, d) in zip(poly[1:], poly[2:]))


def clip(poly, side):
    result = []
    for a, b in zip(poly, poly[1:]+poly[:1]):
        p, q = side(a), side(b)
        if p >= 0:
            result.append(a)
        if (p >= 0) != (q >= 0):
            result.append(tuple(x+(y-x)*p/(p-q) for x, y in zip(a, b)))
    return result


def overlap(poly, footprint):
    direction = 1 if area(footprint) > 0 else -1
    for (x, _, z), (u, _, v) in zip(footprint, footprint[1:]+footprint[:1]):
        poly = clip(poly, lambda p: direction*((u-x)*(p[2]-z)-(v-z)*(p[0]-x)))
    return poly


# Camera logged in RynekL/view-0000.jsonl, views/DF82-detail.
CAMERA = (-604.590026855469, -10.7921714782715, 371.130004882813)
PITCH, YAW = .0456387437880039, .664349496364594
TARGETS = {
    'Krakowska/brick650_1492': [(1672,690), (1730,774)],
    'Krakowska/stairs650_8': [(593,930), (794,893), (1171,896), (1522,909), (87,888), (1603,868)]
}


def ray(px, py):
    f = 540/math.tan(math.radians(21.5))
    x, y, z = (px-960)/f, (540-py)/f, -1.
    y, z = math.cos(PITCH)*y-math.sin(PITCH)*z, math.sin(PITCH)*y+math.cos(PITCH)*z
    return (math.cos(YAW)*x+math.sin(YAW)*z, y, -math.sin(YAW)*x+math.cos(YAW)*z)


def sub(a,b):
    return (a[0]-b[0], a[1]-b[1], a[2]-b[2])


def dot(a,b):
    return a[0]*b[0]+a[1]*b[1]+a[2]*b[2]


def cross(a,b):
    return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])


def hit(d, triangle):
    a,b,c = triangle
    e1, e2 = sub(b,a), sub(c,a)
    q = cross(d,e2)
    det = dot(e1,q)
    if abs(det)<1e-10:
        return
    v = sub(CAMERA,a)
    u = dot(v,q)/det
    if not 0 <= u <= 1:
        return
    w = cross(v,e1)
    if not 0 <= dot(d,w)/det <= 1-u:
        return
    t = dot(e2,w)/det
    if t>0:
        return t


def visible(meshes):
    checks = []
    for expected, pixels in TARGETS.items():
        for px, py in pixels:
            d = ray(px,py)
            # Ignore the legacy terrain skirt discarded in district.gd.
            t, name = min((depth, name) for name,tris in meshes.items()
                          if not name.startswith('Krakowska/terrain650_')
                          for tri in tris if (depth:=hit(d,tri)) is not None)
            target = [x+t*y for x,y in zip(CAMERA,d)]
            checks.append(dict(pixel=[px,py], expected=expected, first=name, position=target))
    return checks


def check_profile(rows,levels):
    heights = {}
    for lane, index, level, up, body in rows:
        key = (lane,index)
        if key in heights or not body.startswith('Krakowska/') or up < .94:
            raise ValueError(('invalid landing',key,level,up,body))
        heights[key] = level
    lanes = (-2.61,-1.,0.,1.,2.61)
    if set(heights)!={(lane,j) for lane in lanes for j in range(-10,30)}:
        raise ValueError('incomplete ramp')
    worst = max(abs(heights[lane,8*i]-y) for lane in lanes for i,y in enumerate(levels))
    rise = max(abs(heights[lane,j]-heights[lane,j-1]) for lane in lanes for j in range(-9,30))
    if worst > .002 or rise > .016:
        raise ValueError(('step outside ramp',worst,rise))
    return dict(samples=len(rows),max_center_error_m=worst,max_increment_m=rise)


def audit(folder):
    meshes = scene(folder)
    terrain = [t for name, tris in meshes.items() if name.startswith('OldTownEast/Public_') for t in tris]
    sidewalk = [t for t in meshes['Krakowska/sidewalk650_8'] if abs(area(t)-2)<.001]
    stairs = meshes['Krakowska/stairs650_8']
    # The unmodified two-metre paving courses are the reference, not the
    # heightfield being tested. The DF82 sidewalk is a single sloping plane.
    ref = max((t for t in sidewalk if abs(area(t))>1.0),
              key=lambda t: -sum((x+610)**2+(z-365)**2 for x, _, z in t))
    yref = plane(ref)
    samples = [(x,y,z) for t in sidewalk for x,y,z in t
               if -618 <= x <= -602 and 358 <= z <= 372 and
               abs(.589*(x+609.52205)+.808*(z-365.8926))<3.6]
    worst = max(abs(y-yref(x,z)) for x,y,z in samples)
    assert len(samples)>40 and worst < .001, (len(samples), worst)
    # Includes the side pedestals, tablet, threshold and both sides of
    # the Public_240_768 / Public_240_816 sector seam.
    pts = {(x,y,z) for t in terrain for x,y,z in t if
           -619 <= x <= -601 and 358 <= z <= 372 and
           abs(.589*(x+609.52205)+.808*(z-365.8926)+1.1) <= 2.5}
    assert len(pts) >= 70 and any(x == -607 and z == 362 for x,_,z in pts)
    delta = lambda p: p[1]-yref(p[0],p[2])+.052
    peak = max(pts, key=delta)
    residual = max(map(lambda p: abs(delta(p)), pts))
    # Freeze all four horizontal courses. Explicitly prevent positive or
    # coplanar overlap even on the first two courses and at either end.
    levels = (-12.421,-12.324,-12.226,-12.129)
    results = {}
    for h in levels:
        treads = [t for t in stairs if all(abs(y-h)<.0001 for x,y,z in t) and 1.8<area(t)<1.83]
        assert len(treads)==2, (h, len(treads))
        record = dict(area_m2=sum(abs(area(t)) for t in treads))
        assert abs(record['area_m2']-3.6326)<.002
        for key, tris in [('terrain',terrain), ('sidewalk',sidewalk)]:
            parts = [overlap(t, s) for t in tris for s in treads]
            parts = [p for p in parts if abs(area(p))>1e-8]
            record[key] = dict(
                overlap_m2=sum(abs(area(p)) for p in parts),
                above_m2=sum(abs(area(clip(p,lambda a:a[1]-h))) for p in parts),
                max_y_minus_tread_m=max((y-h for p in parts for x,y,z in p),default=None))
        results[str(h)] = record
    valid = (residual < .001 and
             all(results[str(h)][name]['above_m2'] < 1e-8
                 for name in ('terrain','sidewalk') for h in levels))
    clearance = results[str(levels[0])]['sidewalk']['max_y_minus_tread_m']
    valid = valid and clearance is not None and -.11 <= clearance <= -.04
    for tread in results.values():
        for key in ('terrain','sidewalk'):
            separation = tread[key]['max_y_minus_tread_m']
            valid = valid and (separation is None or separation < -.005)
    report = dict(vertices=len(pts), peak=peak, peak_error_m=delta(peak),
                  max_abs_error_m=residual, treads=results,
                  production_pck=json.loads((folder/'manifest.json').read_bytes())['production_pck'])
    report['ramp'] = check_profile(json.loads((folder/'scene.json').read_bytes())['ramp'],levels)
    report['line_of_sight'] = visible(meshes)
    valid = valid and all(r['first']==r['expected'] for r in report['line_of_sight'])
    report['pass_df82'] = valid
    output = json.dumps(report,indent=2)
    (folder/'assessment.json').write_text(output,encoding='utf8')
    print(output)
    return valid


if __name__ == '__main__':
    raise SystemExit(0 if audit(Path(sys.argv[1])) else 1)
