"""Kręta 2 and the shallow court behind Żydowska 9."""
import json
import math

if __package__:
    from . import zydowska9
else:
    import zydowska9

PROFILES={
    "LOW":[5.631403,8.051403],
    "BALCONY":[12.414,4.719324,17.51,5.511596],
    "RETURN":[-.962216,.272288,10.319932],
    "WALL":[.588426,.603345,.621019],
}
TRACKS=[(5.446486,5.690748),(5.443149,5.684064),(5.438518,5.678041),
        (5.591446,5.381387),(5.576807,5.371897),(5.556485,5.35103)]

def check(log,local=False):
    yard=zydowska9.check(log)
    lines=log.splitlines()
    def read(prefix):
        item,=[json.loads(line[len(prefix):]) for line in lines if line.startswith(prefix)]
        return item
    if local and read('TW_ARCH_SLOPES ')!={'DCFA':21,'D828':7}:raise ValueError('roof pair')
    for key,ref in PROFILES.items():
        if not math.dist(read('TW_DCFA_'+key+' '),ref)<.002:raise ValueError(key)
    routes=read('TW_DCFA_FOOT ')
    for t,(a,b) in zip(routes,TRACKS,strict=True):
        if len(t)!=59 or not all(map(math.isfinite,t)) or abs(t[0]-a)+abs(t[-1]-b)>.004:
            raise ValueError('street or return')
    step=max(abs(a-b) for t in routes for a,b in zip(t,t[1:]))
    if step>.007:raise ValueError('paving')
    return dict(capsules=sum(map(len,routes)),max_step=round(step,6),yard=yard)
