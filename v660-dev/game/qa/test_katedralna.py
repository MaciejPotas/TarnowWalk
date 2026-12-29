"""Cross-check street profiles and both lobby landings from the running game."""
import json
import unittest
from math import isclose

from test_arcades import check_impacts, need


def profiles():
    xs=[.75,2.41,2.79,3.14,3.566,4.104,5.51]
    ys=[2.31,3.23,4.35,5.12,5.76,6.11]
    gate=[.259,1.008,1.008,1.008,0.,0.]
    return {(x,y):('City/District walls',gate[j] if i in (2,3,4) else 0.)
            for i,x in enumerate(xs) for j,y in enumerate(ys)}


def landings(rows):
    need(len(rows)==2 and {r[0] for r in rows}=={3,9},'each stairwell once')
    for axis,foot,head,canopy,first,last,eave in rows:
        need(isclose(foot,{3:-8.0569,9:-6.1251}[axis],abs_tol=.002),'street grade')
        need(isclose(head-foot,2.199,abs_tol=.001) and canopy>head+.11,'door height')
        need(first-canopy>.26 and last>first+15 and eave>last+.5,'window clearance')


def treads(rows):
    need(len(rows)==6 and {(c,s) for c,s,_ in rows}==
         {(c,s) for c in [.279,.774] for s in [-.56,0.,.56]},'approaches')
    for axis,shift,track in rows:
        need([p[0] for p in track]==[1.71,1.48,1.327,1.18,.99,.87,.701,.588],'stair stations')
        need(all(p[2]>.93 for p in track),'tread support')
        need(all(-.015<=b[1]-a[1]<=.18 for a,b in zip(track,track[1:])),'step rise')
        need(abs(track[-1][1]-(-8.0569 if axis==.279 else -6.1251))<.002,'landing height')


def street_contacts(steps,rear):
    need(len(steps)==18 and {(x,s,d) for x,s,d,*_ in steps}==
         {(x,s,d) for x in [9.089,20.72] for s in [-.67,0.,.67] for d in [.633,.782,.852]},'No 2 stations')
    for x,s,d,y,ny,name in steps:
        need(name.startswith('OldTownEast/') and ny>.99 and
             abs(y-(6.567 if x==9.089 else 6.007))<.002,'No 2 bearing')
    need(len(rear)==25 and {(x,y) for x,y,*_ in rear}==
         {(x,y) for x in [.081,1.311,5.017,8.936,9.97] for y in [4.739,5.62,8.11,14.01,18.19]},'No 3 stations')
    need(len({name for x,y,name,z in rear})==1 and
         all(name.startswith('OldTownEast/') and abs(z-.008)<.001 for x,y,name,z in rear),'No 3 back wall')


def inspect(log,samples):
    def read(prefix):
        return [json.loads(l[len(prefix):]) for l in log.splitlines() if l.startswith(prefix)]
    data,=read('TW660 K4 return ')
    check_impacts(data,profiles())
    tracks,=read('TW660 E01B treads ')
    treads(tracks)
    steps,=read('TW660 K2 treads ')
    rear,=read('TW660 K3 rear ')
    street_contacts(steps,rear)
    landings(read('TW660 E01B stair '))
    for key,count in [('D88A',11),('D88B',9),('D772',7),('E01B',4)]:
        row=samples[key]
        need(row['samples']==row['ground']==row['direct_contacts']==count
             and not row['unverified_edges'] and not row['issues'],key)
    (changed,west,north_axes,west_axes),=read('TW660 Katedralna 2 ')
    need(changed==1528 and abs(west-13.712)<.002 and (north_axes,west_axes)==(7,5),'No 2')
    (length,eave,left,right),=read('TW660 Katedralna 3 ')
    need(abs(length-17.692)<.002 and abs(eave-18.316)<.002 and .4<right-left<.5,'No 3')
    (width,left,right),=read('TW660 Katedralna 4 ')
    need(abs(width-6.278)<.01 and .08<left-right<.24,'No 4')
    return dict(treads=sum(len(e[2]) for e in tracks),steps=len(steps),rear=len(rear),return_profile=len(data),lobbies=2,side_axes=north_axes,front_axes=west_axes)


class TestKatedralna(unittest.TestCase):
    def test_stair_track_cannot_skip_a_step(self):
        rows=[]
        for axis,foot in [(.279,-8.0569),(.774,-6.1251)]:
            for shift in [-.56,0.,.56]:
                rows.append([axis,shift,[[z,foot-dy,1.] for z,dy in zip(
                    [1.71,1.48,1.327,1.18,.99,.87,.701,.588],[.45,.42,.34,.34,.17,.17,0.,0.])]])
        treads(rows)
        self.assertRaises(ValueError,treads,rows[1:])
        rows[0][2][2][1]+=.14
        self.assertRaises(ValueError,treads,rows)

    def test_return_requires_threshold_door_and_masonry(self):
        points=profiles()
        data=[[x,y,n,z] for (x,y),(n,z) in points.items()]
        check_impacts(data,points)
        for i in [0,12,13,16]:
            bad=[row[:] for row in data]
            bad[i][-1]=.5
            self.assertRaises(ValueError,check_impacts,bad,points)

    def test_local_grade_and_headroom(self):
        a=[3,-8.0569,-5.8579,-5.7259,-4.178,19.599,21.744]
        b=[9,-6.1251,-3.9261,-3.7941,-3.363,19.599,21.744]
        landings([a,b])
        self.assertRaises(ValueError,landings,[a,a])
        for i,value in [(1,a[1]),(2,-4.55),(3,-4.421),(4,-4.023)]:
            bad=b[:]
            bad[i]=value
            self.assertRaises(ValueError,landings,[a,bad])
