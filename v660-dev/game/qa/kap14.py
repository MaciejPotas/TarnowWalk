"""Kapitulna 14 and plac Rybny 2. Two storefront planes on sloping terrain."""
import json
import math

GATES={6:(263.357819,-183.074982,8.842411,1.026,2.453177,.134179,.990957),
       1:(269.004639,-192.051224,8.438231,1.28,3.357538,.999221,-.039472)}
TILES=[['Survey backdrop 2 2',2],['Survey backdrop 3 2',41]]


def check(log,local=False,walking=False):
    lines=log.splitlines()
    def rows(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and (rows('TW660 access totals ')!=[[25,164,11]] or rows('TW_KAP_TILE ')!=TILES):
        raise ValueError('incomplete corner')
    attic=[r[3:] for r in rows('TW660 bay ') if r[:3]==['E0B1',10,3]]
    if len(attic)!=1 or attic[0][:2]!=[1,False] or not math.dist(attic[0][2:],[267.38747,-198.41506,18.991,.817,1.053])<.002:
        raise ValueError('Rybna 2 gable above the corner roof')
    for edge,(x,z,y,w,h,nx,nz) in GATES.items():
        def face(prefix):
            return [r[2:] for r in rows('TW660 '+prefix+' ') if r[:2]==['E0B2',edge]]
        bays=face('bay')
        if edge==1:
            grille,=[v[3:] for v in bays if v[:3]==[0,1,False]]
            if not math.dist(grille,[268.84952,-195.97816,8.25485,1.673,3.33630])<.003:
                raise ValueError('grille must reach the step')
        required={(k,i) for k in range(3) for i in (range(3) if edge==6 else range(1,5) if k else range(2))}
        if len(bays)!=len(required) or {(v[0],v[1]) for v in bays}!=required:
            raise ValueError('missing or duplicated opening')
        if [v[:2] for v in bays if v[2]]!=[[0,0]] or not math.dist(next(v[3:] for v in bays if v[2]),[x,z,y,w,h])<.002:
            raise ValueError('door position')
        path,=[r for r in rows('TW660 access path ') if r[0]=='E0B2' and math.dist(r[1:7],[x,z,y,h,nx,nz])<.002]
        if len(path[-1])!=3 or not all(grade and abs(grade-(y-h*.5))<(.02 if edge==6 else .08) and support
                and miss is not None and 0<=miss<.002 and wall.endswith('/E0B2_Face_'+str(edge))
                for grade,support,miss,wall in path[-1]):
            raise ValueError('unsupported threshold')
        for key,target in [('grid',[None]*9),('clearance',[None]*15),('stance',[[]]*5)]:
            if face('door '+key)!=[[0,[],target]]:raise ValueError('blocked door')
        (i,owners,landing),=face('door paving')
        if i!=0 or len(landing)!=5 or not all(v and abs(v[0])<.049 and .99<v[1]<=1.001 and
                0<=v[2]<len(owners) and owners[v[2]] and v[3]==[] for v in landing):
            raise ValueError('landing')
    if walking:
        moves,=rows('TW_E0B2_WALK ')
        if len(moves)!=9:raise ValueError('missing walk')
        for j,(u,start,end,depth,height,count) in enumerate(moves):
            if not (abs(u-(1.817,7.273,11.203)[j//3])<.001 and start==(-.25,0.,.25)[j%3]
                    and abs(end-start)<.04 and abs(depth-.665)<.02 and abs(height-(7.616,6.759,6.583)[j//3])<(.06 if j<6 else .004)
                    and type(count) is int and (0 if j<6 else 5)<=count<=45):
                raise ValueError('controller missed entry')
    return dict(walks=9 if walking else 0,openings=19,entries=2,clearance=30,stations=10,approaches=6)
