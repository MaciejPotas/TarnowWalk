"""Imported DCF2 corner. Keep both approaches and their surveyed walls."""
import json
import math

STOPS=[(5.661298,5.443813),(5.653369,5.443715),(5.649104,5.443607),
       (5.590062,5.565643),(5.588139,5.559719),(5.582507,5.54782),
       (5.387966,4.817968),(5.383139,4.806628),(5.378137,4.793892),
       (5.091036,5.061824),(5.081427,5.051639),(5.071351,5.041454)]
COUNTS=[82]*3+[17]*3+[189]*3+[17]*3
BAYS={(0,0):[(307.775848,-67.368858),(305.360016,-66.498001),(302.944183,-65.627136)],
      (0,1):[(307.83313,-67.389511),(305.360016,-66.498001),(302.928101,-65.621338)],
      (4,0):[(302.620789,-62.034424),(304.890564,-55.007938),(306.51239,-49.987389),(305.469696,-53.215157)],
      (4,1):[(302.60788,-62.07439),(304.061829,-57.573406),(305.067017,-54.461731),
             (305.743286,-52.368248),(306.680206,-49.467823)]}
DOORS={(0,1):([6.84,1.418,2.492],[5.596073,5.586907,5.573729]),
       (4,3):([6.211,1.166,2.22],[5.093498,5.080254,5.068833])}

def check(log,local=False):
    lines=log.splitlines()
    def data(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and sum(v.startswith('TW_W1_SURVEY 123 ') for v in lines)!=1:raise ValueError('survey lot')
    bays=[v for v in data('TW660 bay ') if v[0]=='DCF2' and v[1] in (0,4)]
    edges=[v for v in data('TW660 door paving ') if v[0]=='DCF2']
    paths=[v for v in data('TW660 access path ') if v[0]=='DCF2']
    profiles=[v for v in data('TW660 door clearance ') if v[0]=='DCF2']
    if len(profiles)!=2:raise ValueError('missing profile')
    if (len(bays),len(edges),len(paths))!=(15,2,2):raise ValueError('missing facade')
    for (side,k),positions in BAYS.items():
        for i,axis in enumerate(positions):
            entry=k==0 and (side,i) in DOORS
            bay,=[v for v in bays if v[1:5]==[side,k,i,entry]]
            if not math.dist(bay[5:7],axis)<.001:raise ValueError('bay')
            if not entry:continue
            profile,=[v for v in profiles if v[1:3]==[side,i]]
            if profile[3:]!=[[],[None]*15]:raise ValueError('obstruction')
            ref,heights=DOORS[side,i]
            if not math.dist(bay[7:],ref)<.001:raise ValueError('door')
            edge,=[v for v in edges if v[1:3]==[side,i]]
            if len(edge[4])!=5 or not all(p and abs(p[0])<.011 and p[1]>.99 and
                    0<=p[2]<len(edge[3]) and not p[3] for p in edge[4]):raise ValueError('threshold')
            path,=[v for v in paths if math.dist(v[1:5],[*axis,ref[0],ref[2]])<.001]
            if len(path[-1])!=3:raise ValueError('entry samples')
            for (height,node,miss,wall),expected in zip(path[-1],heights):
                if not (height is not None and abs(height-expected)<.004 and node and miss is not None
                        and 0<=miss<.002 and ('/Survey DCF2/' in wall if local else wall=='Rynek/Market walls')):raise ValueError('landing')
    tracks,=data('TW_W1_FOOT ')
    if list(map(len,tracks))!=COUNTS or any(not all(map(math.isfinite,t)) or
            abs(t[0]-a)+abs(t[-1]-b)>.006 for t,(a,b) in zip(tracks,STOPS)):raise ValueError('route')
    step=max(abs(a-b) for t in tracks for a,b in zip(t,t[1:]))
    if step>.011:raise ValueError('step')
    return dict(front=6,side=9,approaches=6,thresholds=10,capsules=sum(COUNTS),max_step=round(step,6))
