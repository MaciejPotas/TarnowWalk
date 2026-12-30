"""Check the two custom returns against the plan, retained bays and gable."""
from collections import Counter
import json
import math
from pathlib import Path
import sys
import unittest

ASSETS=Path(__file__).resolve().parents[1]/'v660'
CORNER=next(x for x in json.loads((ASSETS/'eastern.json').read_bytes()) if x[0]=='twL02')
SQUARE=next(x for x in json.loads((ASSETS/'blocks.json').read_bytes()) if x[0]=='E093')

def read(lines):
    logs={}
    bays=[]
    for line in lines:
        if line.startswith(('ERROR:', 'SCRIPT ERROR:', 'QA FAIL', 'NO FLOOR')):
            raise ValueError('engine error')
        if line.startswith(('TW_47_FINISH ', 'TW_LWOWSKA_RETURN ')):
            key,raw=line.split(' ',1)
            if key in logs:raise ValueError('duplicate geometry')
            logs[key]=json.loads(raw)
        if line.startswith('TW660 bay ["twL02",'):
            bays.append(json.loads(line.split(' ',2)[2]))
    return logs,bays

def audit(lines,base=None):
    lines=list(lines)
    logs,bays=read(lines)
    if len(logs)!=2:raise ValueError('missing geometry')
    width,low,high,ridge,edge,n=logs['TW_47_FINISH']
    expected=math.dist(*SQUARE[1][:2])
    if n!=9 or abs(expected-width)>.002 or abs(high-sum(SQUARE[2:4]))>.002 or abs(ridge-SQUARE[2]-SQUARE[4])>.002:
        raise ValueError('wall differs from surveyed envelope')
    if low>=high or abs(edge-math.hypot(width*.5,ridge-high))>.002:
        raise ValueError('coping')
    length,end,split,windows,doors,_=logs['TW_LWOWSKA_RETURN']
    poly=CORNER[1]
    if abs(length-math.dist(poly[0],poly[-1]))>.002 or abs(end-math.dist(*poly[:2]))>.002:
        raise ValueError('frontage dimension')
    if abs(length-split-35.24)>.002 or len(windows)!=10 or sum(x<split for x in windows)!=3:
        raise ValueError('window rhythm')
    if not (len(set(doors))==len(doors)==5 and set(doors)<=set(windows)):
        raise ValueError('unaligned storefront')
    if min(b-a for a,b in zip([0]+windows,windows+[length]))<2.1:
        raise ValueError('opening separation')
    if min(abs(x-y) for x in windows for y in [.253,split,27.926,length-.534])<1.17:
        raise ValueError('pipe over opening')
    if base is not None:
        a,b=poly[0],poly[-1]
        dx,dz=[(j-i)/length for i,j in zip(a,b)]
        stations=[]
        for line in lines:
            if not line.startswith('TW660 access path ["twL02",'):continue
            _,x,z,y,h,nx,nz,hits=json.loads(line.split(' ',3)[3])
            if math.dist((nx,nz),(-dz,dx))>.002:continue
            if abs((x-a[0])*(-dz)+(z-a[1])*dx-.571)>.003:
                raise ValueError('door collision plane')
            if h<2.1 or len(hits)!=3 or not all(g is not None and abs(g-y+h/2)<.20 and
                              back is not None and back<.1 for g,_,back,_ in hits):
                raise ValueError(('door not accessible',x,z,hits))
            stations.append((x-a[0])*dx+(z-a[1])*dz)
        if len(stations)!=5 or math.dist(sorted(stations),doors)>.008:
            raise ValueError(('missing door readings',stations))
        original=read(base)[1]
        if Counter(row[1] for row in original) not in ({0:26,1:8,2:18,3:8,4:6,5:6},{2:18,3:8,4:6,5:6}):
            raise ValueError('expected C118 or later baseline with 38 yard bays')
        if bays!=[row for row in original if row[1] not in (0,1)]:
            raise ValueError('duplicate return or changed yard')
    return dict(frontage=round(length,3),end=round(end,3),doors=doors,windows=len(windows),
                gable_m=round(ridge-high,3),unchanged_yard_bays=len(bays) if base is not None else None)

class ReturnTest(unittest.TestCase):
    def setUp(self):
        a,b,*_,z=CORNER[1]
        length=math.dist(a,z)
        width=math.dist(*SQUARE[1][:2])
        self.roof=[width,1.2,13.53,18.65,math.hypot(width*.5,5.12),9]
        self.return_=[length,math.dist(a,b),length-35.24,
                      [2.876,6.253,9.547,13.827,17.989,22.304,26.328,30.187,36.211,42.514],
                      [2.876,9.547,17.989,30.187,36.211],None]

    def rows(self):
        return ['TW_47_FINISH '+json.dumps(self.roof),'TW_LWOWSKA_RETURN '+json.dumps(self.return_)]

    def test_return(self):
        self.assertEqual(audit(self.rows())['windows'],10)
        for log in ([], self.rows()*2, self.rows()+['ERROR: failed']):
            with self.assertRaises(ValueError):audit(log)
        with self.assertRaises(ValueError):audit(self.rows(),[])
        self.return_[4][-1]=30.187
        with self.assertRaises(ValueError):audit(self.rows())

    def test_roof(self):
        self.roof[3]-=.12
        with self.assertRaises(ValueError):audit(self.rows())

if __name__=='__main__':
    if len(sys.argv)>1 and not sys.argv[1].startswith('-'):
        print(audit(*(Path(file).read_text('utf-8-sig').splitlines() for file in sys.argv[1:])))
    else:unittest.main()
