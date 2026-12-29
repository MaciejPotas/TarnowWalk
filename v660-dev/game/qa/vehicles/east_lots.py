"""Lwowska continuation, estimates from F68 and F75, west to east.
Reference https://k20.targeo.pl/i/cache/static/budyneksat/lw/tarnow%2B33-100%2Clwowska%2C14.jpg
Registration is the same as groves.py. The regional control image is
1000x563 px. Inferred heights, floors and colours require on-site checks.
Each point is a roof edge, not a measured cadastral vertex. No invented
addresses. Wings in the source image are kept separate for inspection.
"""
from pathlib import Path
import json
source = 'https://mapa.targeo.pl/lwowska-14--ul/tarnow-33-100/ulica'
def at(u,v):
    return [round(411.4+.394*(u-215)-.006*(v-396),2),
            round(-118.7+.006*(u-215)+.394*(v-396),2)]
lots=[]
for n,(points,levels,eave,rise,hue,style) in enumerate([
    ([(645,260),(693,250),(680,217),(646,225)],4,14.3,3.8,'c9ab91','modern'),
    ([(693,250),(758,234),(749,198),(721,205),(723,210),(680,217)],4,14.1,3.2,'c89076','modern'),
    ([(758,234),(837,216),(834,180),(805,185),(802,193),(749,198)],4,14.5,3.4,'dcc8b5','stone'),
    ([(646,225),(680,217),(674,69),(634,70),(635,144)],4,14.3,3.6,'d1b195','house'),
    ([(834,180),(838,98),(834,66),(802,70),(805,185)],4,14.48,3.2,'c9aba2','modern'),
    ([(634,70),(723,66),(721,29),(634,26)],4,14.1,3.6,'c8b9ac','modern'),
    ([(751,67),(834,66),(840,21),(751,25)],4,14.47,3.2,'e6b07f','modern'),
    ([(892,211),(994,189),(988,154),(939,163),(937,168),(885,177)],3,11.54,2.1,'d2af8d','cornice'),
    ([(669,312),(744,290),(748,332),(687,344),(677,353)],2,7.44,2.6,'cd9579','stone'),
    ([(744,290),(766,364),(745,370),(738,334),(748,332)],2,7.26,2.33,'cab896','yard'),
    ([(774,286),(811,273),(818,301),(832,327),(787,339)],3,10.96,2.81,'efc6a9','cornice'),
    ([(811,273),(867,258),(881,289),(818,301)],3,11.53,2.6,'b5ada4','stone'),
    ([(874,257),(909,249),(921,288),(887,296)],3,11.79,2.72,'d9ad98','cornice'),
    ([(909,249),(978,232),(983,266),(921,288)],3,11.52,2.24,'d2c3ad','stone'),
],1):
    if n in (8,14):continue  # beyond the world boundary
    ring=[at(*p) for p in points]
    lots.append(['twLE%02d'%n,ring,0,eave,round(eave+rise,2),levels,'PLAN','',[],hue,style,source])
if __name__=='__main__':
    Path(__file__).with_name('east_lots.json').write_text(json.dumps(lots,separators=(',',':')),encoding='utf-8')
    for row in lots:
        sep=min(abs(z+153.22+.235*(x-550.12)) for x,z in row[1])
        print(row[0], row[1][0], 'min road margin',round(sep,2))

