"""Audit the walkways, landing seams and tread-centre heights on the public mesh."""
import json
from pathlib import Path
import sys

MODEL=[10,.36,.158,1.36,1.164,4.68,3.10]
LANES=[('alley',0.,72)]+[('stairs',x,55) for x in (-.79,0.,.79)]+[
    (key,0.,size) for key,size in [('south',130),('lip',31),('join',136),('court',338),
                                    ('portal',159),('west',54),('cross',238),('island',46)]]

def check(log):
    def records(key):
        return [json.loads(row[len(key):]) for row in log.splitlines() if row.startswith(key)]
    if 'ERROR:' in log or records('TW_COURT ')!=[MODEL]:
        raise ValueError('court geometry or collision')
    rows=records('TW_COURT_WALK ')
    if [tuple(r[:3]) for r in rows]!=LANES:
        raise ValueError('missing or duplicate court path')
    for key,offset,count,step,low,high in rows:
        limit={'lip':.022,'join':.063,'stairs':.083,'cross':.024,'island':.092}.get(key,.075)
        if not (0<=step<limit and 2.67<low<high<5.54):
            raise ValueError('unexpected grade '+key)
        if key=='stairs' and not (low<3.01 and abs(high-4.68)<.005):
            raise ValueError('steps do not connect to Waska')
        if key=='lip' and not (low>4.63 and high<4.691):
            raise ValueError('sunken landing')
    furniture,=records("TW_COURT_SEATS ")
    if len(furniture)!=6 or not all(5.<h<7.8 for h in furniture[:5]) or not 8.6<furniture[5]<10.6:
        raise ValueError('bench, lamp or litter bin')
    steps,=records('TW_COURT_STEPS ')
    if len(steps)!=30 or not all(abs(v-(4.68-(i//3+.5)*.158))<.012 for i,v in enumerate(steps)):
        raise ValueError('ramp diverges from tread centres')
    return dict(furniture=furniture,capsules=sum(r[2] for r in rows),tread_centres=len(steps),paths=rows)

if __name__=='__main__':
    print(check(Path(sys.argv[1]).read_text('utf-8-sig')))
