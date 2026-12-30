import math
import unittest

from moscickiego.tour import DEPARTURES, check, check_departures


class TourEvidence(unittest.TestCase):
    def setUp(self):
        self.routes=[dict(offset=i,samples=1822,missing=0,issues=[]) for i in [-1,0,1]]
        self.runs=[]
        for direction in [-1,1]:
            for mode,side in [(0,-1),(0,1),(2,direction),(1,0)]:
                length=1783
                samples=[[i*60,length*i/700,length*(i/700 if direction==1 else 1-i/700),0,side,0]
                         for i in range(701)]
                stops=[]
                if mode==1:
                    if direction==1:
                        points=[(-168,57),(-349,24),(-436,55),(-720,83),(-982,71),(-1220,26),(-1599,-167),(-1604,-190),(-1610,-237),(-1610,-245),
                                (-1666,-252),(-1754,-242),(-1832,-254),(-1863,-261)]
                        stops=[[190,.7,60,0,-349,24],[282,.67,60,0,-436,55],[1610,.6,60,0,-1610,-245]]
                    else:
                        points=[(-1863,-256),(-1832,-251),(-1772,-232),(-1694,-210),
                                (-1608,-168),(-1220,26),(-985,72),(-710,84),(-448,62),(-411,51),(-359,34),(-309,20),(-289,22),(-209,51),(-204,48),(-204,39)]
                        stops=[[1480,.79,60,0,-448,62],[1550,.64,60,0,-359,34]]
                    samples=[[0,0,points[0][0],0,points[0][1],0]]
                    for a,b in zip(points,points[1:]):
                        n=math.ceil(math.dist(a,b)/3)
                        for j in range(1,n+1):
                            x,z=(u+(v-u)*j/n for u,v in zip(a,b))
                            samples.append([60*len(samples),samples[-1][1]+math.dist(a,b)/n,x,0,z,0])
                    length=samples[-1][1]
                self.runs.append(dict(mode=mode,side=side,direction=direction,reason='end',samples=samples,stops=stops,
                                      contacts=0,events=[],recoveries=0,length=length,distance=length,
                                      max_gap=0,ticks=(len(samples)-1)*60,end=dict(mode=mode,position=samples[-1][2:5])))

    def test_menu_departures(self):
        rows=[]
        for index,pair in DEPARTURES.items():
            for mode in [0,1,2]:
                a,b,length=pair[int(mode==1)]
                trace=[[i*60,(length+.23)*i/10,a[0]+(b[0]-a[0])*i/10,0,a[1]+(b[1]-a[1])*i/10,0]
                       for i in range(11)]
                rows.append(dict(start=index,mode=mode,reason='end',samples=trace,ticks=600,max_gap=.2,
                                 distance=length+.23,length=length+.33,events=[],contacts=0,recoveries=0,
                                 end=dict(mode=mode,position=[b[0],0,b[1]])))
        check_departures(rows)
        for key,value in [('start',25),('mode',0),('events',[1]),('contacts',1),('recoveries',1),
                          ('max_gap',2.),('distance',1.),('ticks',700),('reason','blocked')]:
            with self.assertRaises(ValueError):
                check_departures(rows[:-1]+[dict(rows[-1],**{key:value})])
        with self.assertRaises(ValueError):check_departures(rows[1:])
        rows[0]['samples'][6][2]+=12.
        with self.assertRaises(ValueError):check_departures(rows)

    def test_complete(self):
        check(self.routes,self.runs)

    def test_missing_and_duplicate(self):
        for runs in [self.runs[:-1],self.runs[:-1]+[self.runs[1]]]:
            with self.assertRaises(ValueError):
                check(self.routes,runs)

    def test_wrong_ending(self):
        for key,value in [('contacts',1),('recoveries',1),('reason','blocked'),('distance',500),('ticks',9001)]:
            run=dict(self.runs[0],**{key:value})
            with self.assertRaises(ValueError):
                check(self.routes,[run]+self.runs[1:])

    def test_discontinuous(self):
        for value in [float('nan'),500.0]:
            self.runs[0]['samples'][390][2]=value
            with self.assertRaises(ValueError):
                check(self.routes,self.runs)

    def test_car_stop_and_turn(self):
        for run in self.runs:
            if run['mode']!=1:continue
            for index,value in [(1,-.1),(2,59),(3,.24),(4,-502.)]:
                stop=run['stops'][0]
                old=stop[index]
                stop[index]=value
                with self.assertRaises(ValueError):check(self.routes,self.runs)
                stop[index]=old
            last=run['end']['position']
            run['end']['position']=[0,0,0]
            with self.assertRaises(ValueError):check(self.routes,self.runs)
            run['end']['position']=last

    def test_obstructed(self):
        self.routes[2]['issues']=['D-6']
        with self.assertRaises(ValueError):
            check(self.routes,self.runs)
