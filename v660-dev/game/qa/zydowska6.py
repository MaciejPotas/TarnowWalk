"""Private probes and integrated checks for the Żydowska 6 pharmacy."""
import json
import math

ENTRY=[5.568,6.565572,8.621572,.581,.349,.098,4.664,9.526572]
IRON=[[x,y,.666,.688] for x,y in [(1.235,7.587247),(3.493,7.543297),(8.438,7.433815),(10.943,7.352583)]]
TRACKS=[(154,6.627162,6.347367),(154,6.616943,6.339665),(154,6.599332,6.331962),
        (24,6.473277,6.521996),(24,6.469338,6.515388),(24,6.466775,6.50878)]

def check(log,local=False):
    lines=log.splitlines()
    def rows(prefix):
        return [json.loads(v[len(prefix):]) for v in lines if v.startswith(prefix)]
    if local and rows("TW_ARCH_SLOPES ")!=[{"E08C":2}]:
        raise ValueError("pharmacy survey")
    edges=[r[1] for r in rows("TW660 cell ") if r[0]=="E08C"]
    if sorted(edges)!=[0,1,2,3] or any(r[0]=="E08C" for key in ["bay","access path"]
                                        for r in rows("TW660 "+key+" ")):
        raise ValueError("pharmacy shell or automatic opening")
    entry,=rows("TW_E08C_ENTRY ")
    dormer,=rows("TW_E08C_DORMER ")
    iron=rows("TW_E08C_IRON ")
    depths,=rows("TW_E08C_DEPTH ")
    if not (math.dist(entry,ENTRY)<.002 and math.dist(dormer,[8.433,16.764,-2.079])<.002):
        raise ValueError("pharmacy arch or dormer")
    if len(iron)!=4 or not all(math.dist(a,b)<.002 for a,b in zip(iron,IRON)):
        raise ValueError("pharmacy grilles")
    if len(depths)!=9 or not all(abs(v-.349)<.002 for v in depths):
        raise ValueError("pharmacy portal rays")
    routes,=rows("TW_E08C_FOOT ")
    if len(routes)!=6:raise ValueError("missing pharmacy route")
    maximum=0.
    for heights,(n,a,b) in zip(routes,TRACKS):
        if not (len(heights)==n and abs(heights[0]-a)<.002 and abs(heights[-1]-b)<.002
                and all(math.isfinite(h) for h in heights)):
            raise ValueError("pharmacy samples")
        maximum=max(maximum,max(abs(y-x) for x,y in zip(heights,heights[1:])))
    if maximum>.006:raise ValueError("pharmacy pavement")
    return dict(capsules=sum(map(len,routes)),max_step=round(maximum,6),rays=9,
                grilles=4,reveal=round(entry[4]-entry[5],3),tracks=6)
