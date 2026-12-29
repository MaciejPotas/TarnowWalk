"""Compare actual world triangles and collision hits to the E191 GUGiK surfaces."""
from collections import Counter, defaultdict
from pathlib import Path
import hashlib
import json
import math
import struct
import sys


def cross(a,b,c):
    return (b[0]-a[0])*(c[1]-a[1]) - (c[0]-a[0])*(b[1]-a[1])


def area(poly):
    if len(poly)<3:
        return 0.
    return abs(sum(cross(poly[0],a,b) for a,b in zip(poly[1:],poly[2:])))*.5


def clipped(poly, triangle):
    """Signed clipping against three half-planes, including nonconvex subject rings."""
    sign = 1. if cross(*triangle)>0. else -1.
    for a,b in zip(triangle,triangle[1:]+triangle[:1]):
        if not poly:
            return []
        before,poly = poly,[]
        p=before[-1]
        left=sign*cross(a,b,p)
        for q in before:
            right=sign*cross(a,b,q)
            if (left<0)!=(right<0):
                r=left/(left-right)
                poly.append((p[0]+r*(q[0]-p[0]),p[1]+r*(q[1]-p[1])))
            if right>=0:
                poly.append(q)
            p,left=q,right
    return poly


def inside(p,ring):
    return sum((a[1]>p[1])!=(b[1]>p[1]) and
               (b[0]-a[0])*(p[1]-a[1])/(b[1]-a[1])+a[0]>p[0]
               for a,b in zip(ring,ring[1:]+ring[:1]))%2


def projection(tri):
    return [(x,z) for x,y,z in tri]


def height_at(tri,p):
    a,b,c=projection(tri)
    w=[cross(p,b,c),cross(p,c,a),cross(p,a,b)]
    den=cross(a,b,c)
    if min(v/den for v in w)<-.000001:
        return None
    return sum(q[1]*weight for q,weight in zip(tri,w))/den


def compare(rings, triangles):
    expected=area(rings[0])-sum(area(r) for r in rings[1:])
    observed=overlap=0.
    used=[]
    counts=Counter()
    for path,t in triangles:
        region=clipped(rings[0],t)
        amount=area(region)-sum(area(clipped(r,t)) for r in rings[1:])
        if amount<1e-8:
            continue
        observed+=amount
        counts[path]+=1
        for other in used:
            overlap+=area(clipped(region,other))-sum(area(clipped(clipped(r,t),other)) for r in rings[1:])
        used.append(t)
    return dict(expected_m2=expected, observed_m2=observed, overlaps_m2=max(0.,overlap), sources=counts)


def run(folder):
    here=Path(__file__).resolve().parent
    original=here.parents[2]/'ref/kr650.json'
    source=json.loads((folder/'source.json').read_bytes())
    proof=json.loads((folder/'manifest.json').read_bytes())
    if hashlib.sha256(original.read_bytes()).hexdigest()!=proof['source']:
        raise ValueError('Survey file changed')
    lot,=(row for row in json.loads(original.read_bytes()) if '-E191-' in row[0])
    if source['lot']!=lot:
        raise ValueError('Survey data mismatch')
    scene=json.loads((folder/'scene.json').read_bytes())
    log=(folder/'engine.log').read_text(encoding='utf-8-sig')
    if 'QA_E191_COMPLETE' not in log or 'ERROR:' in log or 'WARNING:' in log:
        raise ValueError('Invalid run')
    grade=scene['grades'][0]
    if abs(grade+12.9)>.001:
        raise ValueError('Ground datum changed')
    base=lot[2][2]
    faces=defaultdict(list)
    with (folder/'faces.bin').open('rb') as f:
        for path,count in scene['entries']:
            for _ in range(int(count)):
                faces[path].append(list(struct.iter_unpack('<fff',f.read(36))))
        if f.read(1):
            raise ValueError('Bad triangle stream')
    surfaces=[]
    errors=[]
    body_path='OldTownEast/E191_Envelope'
    # Adjacent E190 has a common wall. Trim can project above the roof.
    # Measure all shared surfaces separately from the registered envelope.
    owned=scene.get('owned',scene['rays'])
    if len(owned)!=len(scene['rays']): raise ValueError('Missing solid rays')
    if len(faces.get(body_path,[]))!=38: errors.append('structural_triangle_count')
    surface_area_all={}
    raw_obstructions=[]
    wall_count=0
    roof_faces=[]
    for kind,polygons in lot[3]:
        rings=[[(x,grade+y-base,-z) for x,z,y in polygon] for polygon in polygons]
        triangles=[]
        points=rings[0]
        if kind=='Wall':
            label='wall_'+str(wall_count)
            index=wall_count
            wall_count+=1
            a,b=points[:2]
            length=math.hypot(b[0]-a[0],b[2]-a[2])
            dx=(b[0]-a[0])/length
            dz=(b[2]-a[2])/length
            targets=[[(0.,a[1]),(length,b[1]),(length,points[2][1]),(0.,points[3][1])]]
            near=Counter()
            for path,items in faces.items():
                for tri in items:
                    if max(abs((v[0]-a[0])*dz-(v[2]-a[2])*dx) for v in tri)>.19:
                        continue
                    aligned=[((x-a[0])*dx+(z-a[2])*dz,y) for x,y,z in tri]
                    if area(aligned)<.00001 or max(u for u,y in aligned)<0 or min(u for u,y in aligned)>length:
                        continue
                    near[path]+=1
                    if max(abs((v[0]-a[0])*dz-(v[2]-a[2])*dx) for v in tri)>.003:
                        continue
                    triangles.append((path,aligned))
            surface_area_all[label]=compare(targets,triangles)
            structural=[(path,t) for path,t in triangles if path==body_path]
            summary=compare(targets,structural)
            if len(structural)!=2 or any(cross(*t)>=0 for _,t in structural):
                errors.append(label+'_face_count_or_winding')
            summary['nearby_triangles']=near
            summary['edge_start_xz']=[a[0],a[2]]
            summary['edge_end_xz']=[b[0],b[2]]
            hits=scene['rays'][9*index:9*index+9]
            summary['physics_sources']=Counter(r[0] if r else 'none' for r in hits)
            verified=owned[9*index:9*index+9]
            own_hits=0
            for ray_i,(hit,owned_hit) in enumerate(zip(hits,verified)):
                raw=source['rays'][9*index+ray_i]
                center=[(u+v)*.5 for u,v in zip(raw[:3],raw[3:])]
                if not hit and label+'_missed_first_contact' not in errors:
                    errors.append(label+'_missed_first_contact')
                if owned_hit and 'E191_Solid' in owned_hit[0] and math.dist(owned_hit[1:],center)<.003:
                    own_hits+=1
                if hit and 'E191_Solid' not in hit[0]:
                    raw_obstructions.append(dict(wall=index,body=hit[0],distance_m=math.dist(hit[1:],center)))
            summary['solid_hits']=own_hits
            if len(hits)!=9 or own_hits!=9:
                errors.append(label+'_collision')
        else:
            label='roof_main' if len(rings)>1 else 'roof_upper'
            targets=[projection(r) for r in rings]
            lo=min(v[1] for v in points)-.01
            hi=max(v[1] for v in points)+.01
            surface_vertices=[]
            for path,items in faces.items():
                for tri in items:
                    if not all(lo<=p[1]<=hi for p in tri):
                        continue
                    projected=projection(tri)
                    if area(projected)<1e-8:
                        continue
                    if area(clipped(targets[0],projected))<1e-8:
                        continue
                    triangles.append((path,projected))
                    if path==body_path:
                        surface_vertices.extend(tri)
                        roof_faces.append(tri)
                        if cross(*projected)<=0: errors.append(label+'_winding')
            surface_area_all[label]=compare(targets,triangles)
            structural=[(path,t) for path,t in triangles if path==body_path]
            summary=compare(targets,structural)
            if len(structural)!=(12 if len(rings)>1 else 2):
                errors.append(label+'_face_count')
            summary['missing_xyz']=[p for r in rings for p in r if not any(math.dist(p,q)<.003 for q in surface_vertices)]
            summary['above_opening_m2']=sum(area(clipped(r,t)) for _,t in structural for r in targets[1:])
            if summary['missing_xyz'] or summary['above_opening_m2']>.003:
                errors.append(label+'_vertices_or_opening')
        summary['surface']=label
        if abs(summary['expected_m2']-summary['observed_m2'])>.006 or summary['overlaps_m2']>.003:
            errors.append(label+'_area')
        surfaces.append(summary)
    ring=[(x,-z) for x,z in lot[1]]
    valid=total=0
    ray_sources=Counter()
    if len(scene['rays'])!=len(source['rays']):
        raise ValueError('Incomplete ray set')
    for line,hit in zip(source['rays'][108:],scene['rays'][108:]):
        p=(line[0],line[2])
        if not inside(p,ring):
            continue
        total+=1
        ray_sources[hit[0] if hit else 'none']+=1
        ys=[y for tri in roof_faces if (y:=height_at(tri,p)) is not None]
        if hit and ys and 'E191_Solid' in hit[0] and abs(hit[2]-max(ys))<.004:
            valid+=1
    if raw_obstructions:
        errors.append("unexpected_first_contact")
    if valid!=total or total!=279:
        errors.append('roof_collision_or_coverage')
    if len(surfaces)!=14:
        errors.append("survey_surface_count")
    summary=dict(wall_rays=108,valid_solid_wall_rays=sum(s.get('solid_hits',0) for s in surfaces),
                 wall_first_contacts=sum(bool(r) and r[0].endswith('/E191_Solid') for r in scene['rays'][:108]),
                 pck=proof['production_pck'],gugik=lot[0],grade=grade,ring_grades=scene['grades'][1:],
                 source_base=base,roof_footprint_m2=area(ring),roof_rays=total,valid_roof_rays=valid,
                 roof_sources=ray_sources,surfaces=surfaces,errors=errors,
                 all_meshes_including_adjacent_and_trim=surface_area_all,
                 other_first_contacts=raw_obstructions,
                 scene={path:dict(triangles=len(tris),min_y=min(p[1] for tri in tris for p in tri),
                      max_y=max(p[1] for tri in tris for p in tri)) for path,tris in faces.items()})
    summary['assessor_sha256']=hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
    summary['inputs_sha256']={name:hashlib.sha256((folder/name).read_bytes()).hexdigest()
                              for name in ('manifest.json','source.json','scene.json','faces.bin','engine.log')}
    (folder/'result.json').write_text(json.dumps(summary,indent=2),encoding='utf8')
    print(folder,'errors',len(errors),'roof rays',valid,total)
    for surface in surfaces:
        print(surface['surface'], round(surface['observed_m2'],4),'/',round(surface['expected_m2'],4),surface.get('solid_hits',''))
    return int(bool(errors))


if __name__=='__main__':
    raise SystemExit(run(Path(sys.argv[1])))
