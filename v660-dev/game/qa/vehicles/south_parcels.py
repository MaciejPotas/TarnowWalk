"""Approximate low houses facing the Szewska terminus, outside route P7.
Read from F68 at 1536 by 1086. The 11-point least-squares registration
in ref/audit/east.py was used unchanged. The low resolution permits
approximate footprints only. Roof elevations, paint and floors are estimates.
No street numbers inferred. Merge returned rows like other PLAN lots."""
from pathlib import Path
import json

source = 'https://tarnow.pl/content/download/211134/file/1_starowka_statut.pdf'
def at(i,j):
    q = complex(i,j)*(1.7212953939047881-.04030921912771553j) + complex(-1276.7781161929738,-799.7792862046607)
    return [round(q.real,2),round(q.imag,2)]

lots=[]
for n,(points,levels,eave,rise,hue,style) in enumerate([
    ([(930,690),(937,689),(938,698),(931,699)],2,6.8,2.1,'d8bc99','house'),
    ([(943,688),(950,687),(951,694),(944,695)],2,7.5,2.7,'cab19e','stone'),
    ([(954,685),(961,684),(962,691),(955,692)],2,7.1,3.3,'dbc597','house'),
    ([(965,685),(972,684),(973,691),(966,692)],1,4.2,2.6,'e0b281','house'),
    ([(976,683),(982,682),(983,689),(977,690)],2,7.6,2.4,'c79f87','stone'),
    ([(989,680),(996,679),(997,686),(990,687)],2,7.2,2.9,'c4c0ac','house'),
    ([(1004,680),(1011,679),(1012,686),(1005,687)],1,3.7,2.3,'d9b795','house')
],56):
    ring=[at(*p) for p in points]
    lots.append(['twSZ'+str(n),ring,0,eave,eave+rise,levels,'PLAN','',[],hue,style,source])
if __name__=='__main__':
    Path(__file__).with_name('south_parcels.json').write_text(json.dumps(lots,separators=(',',':')),encoding='utf-8')

