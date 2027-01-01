"""Combined Kapitulna sidewalks. Validate collision positions and actual walks."""
import json
import math

SIDE=[(521,9.67013,7.40683),(521,9.66445,7.40815),(521,9.65831,7.40958),
      (311,9.31509,7.96913),(311,9.30764,7.96095),(311,9.30018,7.9544),
      (31,9.5576,9.57424),(31,9.53367,9.55626),(31,9.53173,9.53265)]


def check(log,walking=False):
    lines=log.splitlines()
    def data(prefix):
        row,=[json.loads(line[len(prefix):]) for line in lines if line.startswith(prefix)]
        return row
    if data('TW660 access totals ')!=[49,225,19] or 'Kapitulna_Post_' in log:
        raise ValueError('incomplete or blocked door survey')
    posts=data('TW_KAP_POSTS ')
    if len(posts)!=47:raise ValueError('missing post')
    for i,(x,z,dy,h) in enumerate(posts):
        if not abs(dy)<.003 or not abs(h-(2.93 if i==40 else .957))<.002:raise ValueError('post support')
        if i<27:
            ok=abs(x-217.02-1.977*i)<.66 and abs(z+174.681+.136*(x-215))<.01
        elif i<30:
            ok=math.dist([x,z],[(269.82,-182.39),(271.07,-183.97),(271.02,-185.91)][i-27])<.05
        else:
            ok=abs(x-229.35-1.96*(i-30))<(.9 if i<32 else .46) and abs(z+171.639+.172*(x-229))<.01
        if not ok or (i not in (0,30) and not 1.4<math.dist([x,z],posts[i-1][:2])<2.44):
            raise ValueError('curb alignment')
    tracks=data('TW_KAP_SIDE ')
    if len(tracks)!=9:raise ValueError('missing route')
    for values,(n,a,b) in zip(tracks,SIDE):
        if not (len(values)==n and abs(values[0]-a)<.002 and abs(values[-1]-b)<.002
                and all(abs(x-y)<.01 for x,y in zip(values,values[1:]))):
            raise ValueError('route grade')
    if walking:
        moves=data('TW_KAP_LONG ')
        if len(moves)!=4:raise ValueError('missing walks')
        for (frames,floor,miss,drift),expected in zip(moves,(1241,1241,746,746)):
            if not (type(frames) is int and abs(frames-expected)<26 and floor==frames and 0<=miss<.08 and 0<=drift<.08):
                raise ValueError('walk interrupted')
    return dict(posts=len(posts),capsules=sum(map(len,tracks)),walks=4 if walking else 0)
