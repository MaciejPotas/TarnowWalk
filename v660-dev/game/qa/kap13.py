"""Kapitulna 13, rear wing of Rynek 19."""
import json
import math

PATHS=[(16,8.270319,8.318686),(68,8.318686,8.566362),(75,8.288454,8.562547),(75,8.280883,8.558530),
       (24,8.468277,8.502838),(24,8.484585,8.517516),(24,8.500738,8.529617)]


def check(log,local=False):
    def data(prefix):
        row,=[json.loads(line[len(prefix):]) for line in log.splitlines() if line.startswith(prefix)]
        return row
    if local:
        wings=data('TW660 market wings ')
        if set(wings)!={'D7CC'}:raise ValueError('unexpected wings')
        wing=wings['D7CC']
        if not (abs(wing['coverage']-72.340)<.03 and wing['roof_planes']==2 and wing['wall_panels']==9
                and wing['openings']==10 and wing['edges']==[3,18,19,0]):
            raise ValueError('wing geometry')
    if not abs(data('TW_K13_CORNER ')-.444711)<.001:raise ValueError('missing neighbouring return')
    if not math.dist(data('TW_K13_ARCH '),[.035]*3+[.106]*3)<.001:raise ValueError('arch depth')
    tracks=data('TW_K13_FOOT ')
    if len(tracks)!=len(PATHS):raise ValueError('missing walk')
    maximum=0.
    for values,(n,a,b) in zip(tracks,PATHS):
        if not (len(values)==n and abs(values[0]-a)<.002 and abs(values[-1]-b)<.002
                and all(math.isfinite(h) for h in values)):
            raise ValueError('walk endpoints')
        maximum=max(maximum,max(abs(x-y) for x,y in zip(values,values[1:])))
    if maximum>.005:raise ValueError('Kapitulna paving')
    return dict(capsules=sum(n for n,_,_ in PATHS),max_step=round(maximum,6),rays=7,tracks=len(PATHS))
