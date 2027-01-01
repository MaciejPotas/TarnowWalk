"""Żydowska 13, Kręta 4 and the roof joint beside Kręta 2."""
import json
import math

PROFILES={
    "SHOP":[8.849556,8.349175,5.483246,6.670885,6.130777,10.374626],
    "JOIN":[.963355,-.268228,10.58799],
}
TRACKS=[(4.982642,5.444979),(4.98016,5.440827),(4.978233,5.437603),(4.975748,5.432906),
        (5.380725,5.007127),(5.366354,4.999221),(5.352323,4.992824),(5.332538,4.984805)]

def check(log,local=False,single=False):
    lines=log.splitlines()
    def read(prefix):
        item,=[json.loads(line[len(prefix):]) for line in lines if line.startswith(prefix)]
        return item
    roofs={'DCF9':13} if single else {'DCFA':21,'DCF9':13}
    if local and read('TW_ARCH_SLOPES ')!=roofs:raise ValueError('roofs')
    for key,ref in PROFILES.items():
        if single and key=='JOIN':continue
        if not math.dist(read('TW_DCF9_'+key+' '),ref)<.002:raise ValueError(key)
    routes=read('TW_DCF9_FOOT ')
    for t,(a,b) in zip(routes,TRACKS,strict=True):
        if len(t)!=108 or not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.004:
            raise ValueError('street or return')
    step=max(abs(a-b) for t in routes for a,b in zip(t,t[1:]))
    if step>.007:raise ValueError('paving')
    return dict(capsules=sum(map(len,routes)),max_step=round(step,6))
