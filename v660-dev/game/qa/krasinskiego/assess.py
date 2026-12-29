"""Evaluate the recorded E193 facade and terrain survey without a game process."""
import argparse
import hashlib
import json
from pathlib import Path
from survey import plan, DEPTHS

TARGET = (-11.4,-11.2)
ROAD_ANCHOR = -11.112  # documented southern pavement, separate from the target band
EPS = .002


def near(value, expected, tolerance=EPS):
    return isinstance(value,(int,float)) and abs(value-expected)<=tolerance


def match(values, expected):
    return len(values)==len(expected) and all(near(a,b) for a,b in zip(values,expected))


def expected_xz(face,u,d):
    ax,az = face['a']
    bx,bz = face['b']
    c,s = (bx-ax)/face['length'],(bz-az)/face['length']
    return [ax+c*u-s*d,az+s*u+c*d]


def elevation(p,face,u,d):
    if not (near(p['u'],u) and near(p['d'],d) and match(p['xz'],expected_xz(face,u,d))):
        return None,'location'
    triangles = p['mesh']
    if not triangles or not all(n.startswith('OldTownEast/Public_') for n in triangles):
        return None,'no Public mesh'
    y = max(triangles.values())
    hits = [h for h in p['layers'] if h['body'].startswith('OldTownEast/Public_')]
    if not hits:
        return y,'no Public collision'
    if any(not near(v,y) for v in triangles.values()):
        return y,'conflicting meshes'
    for hit in hits:
        owner = hit['body'].rsplit('/',1)[0]
        if (owner not in triangles or not near(hit['y'],y) or hit['ny']<.90
                or not near(hit['x'],u) or not near(hit['z'],d)):
            return y,'collision mismatch'
    # A second ground mesh is not an entry step. Both rendered layers
    # and both physical surfaces must agree at the handover.
    old_mesh = p.get('legacy',{})
    old_hits = {h['body'].rsplit('/',1)[0]:h for h in p['layers']
                if h['body'].startswith(('Krakowska/ground650650_','Krakowska/sidewalk650_'))}
    if set(old_hits)!=set(old_mesh):
        return y,'legacy ground mesh/collision coverage'
    for name,height in old_mesh.items():
        h = old_hits[name]
        if not (near(h['x'],u) and near(h['z'],d) and h['ny']>.90 and near(h['y'],height)):
            return y,'legacy collider mismatch'
        if not near(height,y) or not near(h['y'],y):
            return y,'legacy/Public handover mismatch'
    return y,None


def target(y):
    return y is not None and TARGET[0]-EPS<=y<=TARGET[1]+EPS


def supported(y):
    return y is not None and TARGET[0]-EPS<=y<=ROAD_ANCHOR+EPS


def ground(row,face):
    positions = [(u,d) for u in face['stations'] for d in face.get('depths',DEPTHS)]
    heights = []
    issues = []
    covered = []
    deltas = []
    overlap = []
    for p,(u,d) in zip(row['ground'],positions):
        y,problem = elevation(p,face,u,d)
        if p.get('legacy'):
            overlap.append(dict(u=u,d=d,xz=p['xz'],public=y,legacy=p['legacy'],
                                hits=[h for h in p['layers'] if h['body'].startswith('Krakowska/')]))
        if problem:
            issues.append([round(u,3),d,problem])
        else:
            top = p['layers'][0]
            if (not top['body'].startswith('OldTownEast/Public_')
                    and top['body'].rsplit('/',1)[0] not in p.get('legacy',{})):
                # Keep the actual first hit. Exclusion is used to inspect ground
                # beneath portals, not to ignore a second displaced surface.
                covered.append([u,d,top['body'],top['y']])
                in_entry = any(abs(x-u)<=.99 and d<=1.2 for x in face['doors'])
                if not in_entry:
                    issues.append([round(u,3),d,'unexpected overlying collider',top['body']])
            deltas.append(max(abs(h['y']-y) for h in p['layers'] if '/Public_' in h['body']))
        if y is not None:
            heights.append(y)
    count = len(positions)
    valid = sum(target(v) for v in heights)
    inside = sum(supported(v) for v in heights)
    return dict(handover=overlap,points=len(row['ground']),expected=count,matched=len(deltas),
                y_min=min(heights,default=None),y_max=max(heights,default=None),
                relief=max(heights)-min(heights) if heights else None,
                peak_error_m=max(deltas,default=None),in_range=valid,nominal_all=(valid==count),
                within_road_limit=inside,overlying=covered,issues=issues,
                ok=len(row['ground'])==inside==count and len(deltas)==count and not issues)


def front(hits,u,y,z):
    return (len(hits)==1 and hits[0]['body'].startswith('OldTownEast/')
            and '/Public_' not in hits[0]['body'] and hits[0]['nz']>.995
            and match([hits[0][k] for k in ('x','y','z')],[u,y,z]))


def wall(row,face,tag):
    top = 4.659 if tag=='W' else 4.393
    width = face['length']+.023
    core = [face['length']*.5,(top-12.623)*.5,.2205,width,top+12.623]
    faces = sum(match(p,core) for p in row['rectangles'])
    plinth = [face['length']*.5,(-10.454-12.677)*.5,.288,face['length'],12.677-10.454]
    plinth_faces = sum(match(p,plinth) for p in row['rectangles'])
    problems = []
    ids = set()
    for station,u in zip(row['walls'],face['stations']):
        door = any(abs(x-u)<.9515 for x in face['doors'])
        for key,y,z in [('low',-10.07,.569 if door else .247),('high',1.67,.247)]:
            hit = station[key]
            if not near(station['u'],u) or not front(hit,u,y,z):
                problems.append([key,round(u,3),hit])
            elif z==.247:
                ids.add(hit[0]['body'])
    return dict(mesh_triangles=faces,plinth_triangles=plinth_faces,wall_bodies=sorted(ids),stations=len(row['walls']),
                design_y=top,survey_top_y=face['top'],max_eave_difference=max(abs(top-y) for y in face['top']),
                issues=problems,ok=faces==plinth_faces==2 and len(ids)==1 and len(row['walls'])==len(face['stations']) and not problems)


def windows(row,face,body):
    issues = []
    sills = []
    counts = [0]*5
    collision = 0
    for p,(u,y,w,h,level) in zip(row['windows'],face['openings']):
        if not near(p['u'],u) or not near(p['y'],y):
            issues.append([u,level,'wrong position'])
        if sum(match(rect,[u,y,.3885,w,h]) for rect in row['rectangles'])==2:
            counts[level]+=1
        else:
            issues.append([u,level,'missing casement'])
        if front(p['hit'],u,y,.247) and p['hit'][0]['body'] in body:
            collision+=1
        else:
            issues.append([u,level,'window obstruction or missing wall'])
        if level!=0: continue
        if len(p['jambs'])!=3:
            issues.append([u,level,'missing ground check'])
        for q,s in zip(p['jambs'],(-1,0,1)):
            grade,error = elevation(q,face,u+s*(w*.5-.02),.582)
            if error or not supported(grade):
                issues.append([u,s,error or 'grade',grade])
            if grade is not None:
                # Lowest exposed face of the stone projecting sill.
                clearance = y-h*.5-.062-.0305-grade
                sills.append(clearance)
                if clearance<.813:
                    issues.append([u,s,'buried sill',clearance])
    size = len(face['openings'])
    return dict(expected=size, casements_by_floor=counts,wall_hits=collision,sill_points=len(sills),
                min_sill_clearance=min(sills,default=None),issues=issues,
                ok=sum(counts)==size==len(row['windows']) and not issues)


def portals(row,face):
    result = []
    for p,u in zip(row['doors'],face['doors']):
        hits = p['hit']
        ok = near(p['u'],u) and front(hits,u,-10.07,.569)
        levels = []
        for slot,d in [('landing',.742),('step',1.042),('approach',1.378)]:
            q = p[slot]
            y,problem = elevation(q,face,u,d)
            hit = q['layers'][0] if q['layers'] else {}
            ok = ok and not problem and supported(y) and hit.get('ny',0)>.98
            levels.append(hit.get('y'))
        if None not in levels:
            a,b,c = levels
            ok = ok and near(a-b,.1265) and .02<b-c<.21
            ok = ok and p['approach']['layers'][0]['body'].startswith('OldTownEast/Public_')
            ok = ok and all(p[k]['layers'][0]['body'].startswith('OldTownEast/')
                            and '/Public_' not in p[k]['layers'][0]['body'] for k in ('landing','step'))
        result.append(dict(u=u,levels=levels,ok=bool(ok)))
    return dict(rows=result,ok=len(row['doors'])==len(face['doors']) and all(p['ok'] for p in result))


def assess(data,source):
    if (data['schema'] not in ('E193.v1','E193.v2') or data['source']!=source['ref_sha256'] or data['mask']!=7
            or set(data['sides'])!=set(source['faces']) or not match(data['depths'],DEPTHS)):
        raise ValueError('Unexpected survey or collision mask')
    summary = {}
    for tag,face in source['faces'].items():
        row = data['sides'][tag]
        walls = wall(row,face,tag)
        checks = dict(ground=ground(row,face),wall=walls,
                      windows=windows(row,face,walls['wall_bodies']),portals=portals(row,face))
        summary[tag] = dict(ok=all(r['ok'] for r in checks.values()),**checks)
    # The last two outer S rays cross the old pavement in AC1. Its surface
    # and collision must still exist at their independently recorded levels.
    known = [-11.2149085998535,-11.2076568603516]
    samples = data['sides']['S']['ground'][-4::3]
    joined = len(samples)==2 and all(near(p.get('legacy',{}).get('Krakowska/ground650650_6'),y)
                                     for p,y in zip(samples,known))
    summary['S']['ground']['original_pavement'] = joined
    if not joined:
        summary['S']['ok'] = summary['S']['ground']['ok'] = False
    ne = ground(data['northeast'],source['extension']) if data['schema']=='E193.v2' else None
    return dict(ok=all(r['ok'] for r in summary.values()) and bool(ne and ne['ok']),
                northeast=ne,id=source['id'],base_y=source['base'],
                target_y=TARGET,road_anchor_y=ROAD_ANCHOR,
                nominal_all=all(r['ground']['nominal_all'] for r in summary.values()),faces=summary)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder',type=Path)
    parser.add_argument('sha256')
    parser.add_argument('--save',action='store_true')
    args = parser.parse_args()
    folder = args.folder
    m = json.loads((folder/'manifest.json').read_bytes())
    source = plan()
    archived = json.loads((folder/'source.json').read_bytes())
    if 'extension' not in archived:
        source.pop('extension')
    if (m['production_pck']!=args.sha256.lower() or m['production_pck']==m['test_pck']
            or m['ref_sha256']!=source['ref_sha256']
            or archived!=source):
        raise ValueError('Unexpected PCK or survey')
    log = (folder/'engine.log').read_text(encoding='utf-8-sig')
    if 'QA_E193_COMPLETE 3 ' not in log or 'ERROR:' in log or 'WARNING:' in log:
        raise ValueError('Incomplete run or engine error')
    raw = (folder/'scene.json').read_bytes()
    result = assess(json.loads(raw),source)
    result.update(production_pck=m['production_pck'],data_sha256=hashlib.sha256(raw).hexdigest())
    for tag,r in result['faces'].items():
        g = r['ground']
        print(tag,{k:v['ok'] for k,v in r.items() if isinstance(v,dict)},
              'grade',g['y_min'],g['y_max'],'matches',g['matched'],'target',g['in_range'],'of',g['expected'],
              'windows',r['windows']['casements_by_floor'])
    ne = result['northeast']
    if ne:
        print('NE',ne['ok'],ne['y_min'],ne['y_max'],ne['matched'],'of',ne['expected'])
    if args.save:
        path = folder/'assessment.json'
        encoded = json.dumps(result,indent=2)
        if path.exists() and path.read_text(encoding='utf8')!=encoded:
            raise ValueError('Historical assessment preserved. Re-evaluate without --save.')
        if not path.exists():
            path.write_text(encoded,encoding='utf8')
    return 0 if result['ok'] else 1


if __name__=='__main__':
    raise SystemExit(main())
