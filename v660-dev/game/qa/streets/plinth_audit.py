"""Compare measured mesh edges, installed stone faces, base grade and rays.
Run clearance.py --walls with the same campaign ID first.
"""
import argparse,csv,json,math,time
from collections import defaultdict, Counter
from evidence import src,base,sha,write
from post_clearance import terrain

def group(rows,key):
    result=defaultdict(list)
    for row in rows:result[key(row)].append(row)
    return result

def contains(section,p):
    # Reject the wrong side of any segment, including a rotated corner.
    pts=[complex(*section['corners'][i]) for i in [0,1,3,2]]
    signs=[((p-a)/(b-a)).imag for a,b in zip(pts,pts[1:]+pts[:1])]
    return min(signs)>=-1.e-6 or max(signs)<=1.e-6

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('campaign',type=int)
    parser.add_argument('measurement',type=int)
    opts=parser.parse_args()
    campaign=base/'campaigns'/str(opts.campaign)
    source=campaign/'src'
    here=base/'clearance'/str(opts.measurement)
    target=base/'plinths'/campaign.name/str(time.time_ns())
    target.mkdir(parents=True)
    metadata=json.loads((here/'manifest.json').read_bytes())
    frozen=json.loads((campaign/'freeze.json').read_bytes())
    assert metadata['revision']==frozen['revision']
    def read(name):
        return list(map(json.loads,(here/(name+'.jsonl')).read_bytes().splitlines()))
    stones=read("plinths")
    load_height=terrain(source)
    if not (here/'launch.json').exists() or '--render-profiles' not in json.loads((here/'launch.json').read_bytes())['command']:
        raise ValueError('GPU readback requires clearance.py --render-profiles --walls')
    if not any(row['origin']!=[0.,0.,0.] for row in stones):raise ValueError('No valid GPU transforms')
    walls=group(read("walls"),lambda r:(r['id'],r['edge']))
    surfaces=group(read("lodges"),lambda r:r['id'])
    assert len(stones)>100 and len(walls)>500
    summary=Counter()
    witness=[]
    used=set()
    for key,points,*_ in json.loads((source/'v660'/'parcels.json').read_bytes()):
        ring=list(map(lambda p:complex(*p),points))
        verts=[v for s in surfaces.get(key,[]) if s['material'].startswith("render ") for v in s['vertices']]
        if not verts:continue
        # The imported geometry and rounded rings differ slightly in XZ.
        # Only vertices actually coincident with survey corners are used.
        lower=[min((y for x,y,z in verts if abs(p-complex(x,z))<.06),default=None) for p in ring]
        for i,b in enumerate(ring):
            a=ring[i-1]
            if abs(a-b)<.08:continue
            profiles=walls.get((key,i))
            if not profiles:continue
            if lower[i] is None or lower[i-1] is None:
                summary['unmatched_edges']+=1
                continue
            candidates=[j for j,s in enumerate(stones)
                if abs(complex(s['origin'][0],s['origin'][2])-(a+b)*.5)<.081 and contains(s,a) and contains(s,b)]
            # Opposite plinths can share an exact party wall. Choose the
            # one with its centre behind the outward normal of this parcel.
            n=complex(*profiles[0]['unit'])
            if candidates:
                j=min(candidates,key=lambda k:((complex(stones[k]['origin'][0],stones[k]['origin'][2])-(a+b)*.5)/n).real)
                used.add(j)
            top=max(lower[i],lower[i-1])
            stone=stones[j] if candidates else None
            gmin=min(d['ground'] for d in profiles)
            if stone:
                summary['installed']+=1
                if stone['top']<top:summary['max_corner_above_stone']+=1
            for d in profiles:
                p=complex(*d['origin'])
                t=abs(p-a)/abs(b-a)
                y=lower[i-1]*(1.-t)+lower[i]*t
                gap=y-d['ground']
                # Distinguish photographed pavement .42 m away from the
                # terrain directly beneath the original mesh at the wall.
                local=load_height(p.real,p.imag)
                direct=y-local
                below=[bool(h) for z,h in zip([.18,.87,1.64,2.52,3.54],d['walls']) if z<gap]
                summary['rays_below_surface']+=len(below)
                summary['misses_below_surface']+=below.count(False)
                summary['samples']+=1
                status='SUPPORTED'
                if gap>0:
                    summary['exposed']+=1
                    if not stone and direct<=0 and not below:
                        status='GRADE_RISE'
                        summary['no_stone_at_offset']+=1
                    elif not stone:status='NO_STONE'
                    elif stone['bottom']>d['ground']:status='GROUND_GAP'
                    elif stone['top']<y:status='UPPER_GAP'
                    elif not all(below):status='WALL_MISS'
                    else:status='CLOSED'
                elif direct>0 and not stone:status='CHECK_GROUND_SUPPORT'
                summary[status]+=1
                witness.append(dict(parcel=key,edge=i,sample=d['sample'],contact=status,
                    x=p.real,z=p.imag,base_y=d['ground'],shell_y=y,raw_gap_m=gap,terrain_under_wall_y=local,vertical_gap_m=direct,
                    rays_in_gap=len(below),unresolved=below.count(False),
                    stone=j if stone else '',lower_overlap_m=d['ground']-stone['bottom'] if stone else '',
                    upper_overlap_m=stone['top']-y if stone else '',support=d['ground_source']))
    summary['stone_count']=len(stones)
    summary['distinct_matches']=len(used)
    with (target/'profiles.csv').open('w',newline='',encoding='utf8') as f:
        writer=csv.DictWriter(f,fieldnames=witness[0].keys())
        writer.writeheader()
        writer.writerows(witness)
    write(target/'analysis.json',dict(campaign=campaign.name,measurement=here.name,revision=frozen['revision'],measurements=summary,
        raw={n:sha(here/n) for n in ('walls.jsonl','lodges.jsonl','plinths.jsonl','manifest.json','engine.log')},
        profiles=sha(target/'profiles.csv')))
    print(target,dict(summary))
    if any(summary[k] for k in ['NO_STONE','GROUND_GAP','UPPER_GAP','WALL_MISS','CHECK_GROUND_SUPPORT']):raise SystemExit(1)

if __name__=='__main__':main()
