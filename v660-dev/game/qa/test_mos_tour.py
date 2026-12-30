import unittest

from moscickiego.tour import check


class TourEvidence(unittest.TestCase):
    def setUp(self):
        self.routes=[dict(offset=i,samples=1822,missing=0,issues=[]) for i in [-1,0,1]]
        self.runs=[]
        for direction in [-1,1]:
            for mode,side in [(0,-1),(0,1),(2,direction),(1,0)]:
                length=1578 if mode==1 else 1783
                samples=[[i*60,length*i/700,length*(i/700 if direction==1 else 1-i/700),0,side,0]
                         for i in range(701)]
                self.runs.append(dict(mode=mode,side=side,direction=direction,reason='end',samples=samples,
                                      contacts=0,events=[],recoveries=0,length=length,distance=length,
                                      max_gap=0,ticks=42000,end=dict(mode=mode,position=samples[-1][2:5])))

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

    def test_obstructed(self):
        self.routes[2]['issues']=['D-6']
        with self.assertRaises(ValueError):
            check(self.routes,self.runs)
