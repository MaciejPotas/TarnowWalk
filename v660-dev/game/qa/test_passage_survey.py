"""Verify the through passage in the extracted build independently of facade scores."""
import math
import unittest
from buildings import verify
from test_west_survey import read


GROUND={"approaches/Approach ground","Rynek/Market floor"}
WEST="approaches/A602 Plac Kazimierza Wielkiego 2"
LAYERS={"D887":("Rynek/Rynek 04",18,72),"D888":(WEST,10,96),"D889":(WEST,7,105)}


def mesh_check(key,data):
    owner,corners,count=LAYERS[key]
    name,visible,marks,low,high,total,hits,levels=data
    verify(name==owner and visible is True and sorted(marks)==list(range(corners)),"wrong mesh or missing corner")
    verify(4.<low<11. and 24.<high<31. and total==count and len(levels)==hits
           and all(19.<height<31. for height in levels),"passage height")
    verify(count-(1 if key=="D887" else 0)<=hits<=count,"overhead coverage")
    return dict(batch=name,corners=corners,covered=hits,samples=count,unconfirmed=count-hits,
                levels_m=[min(levels),max(levels)])


def lane_check(records):
    lanes={offset:[] for offset in (-.63,0.,.63)}
    for offset,first,part in records:
        verify(offset in lanes and first==len(lanes[offset]) and 0<=first<141
               and len(part)==min(12,141-first),"missing profile block")
        lanes[offset].extend(part)
    widths=[]
    steps=[]
    margins=[]
    for offset,data in lanes.items():
        verify(len(data)==141,"incomplete passage")
        for i,row in enumerate(data):
            verify(row and len(row)==7,"missing floor")
            x,y,up,owner,left,right,blocked=row
            verify(x==-16.+i*.5 and 4.8<y<7. and .99<up<=1.00001
                   and owner in GROUND and blocked==[],"obstructed passage or incorrect ground")
            if i:steps.append(abs(data[i-1][1]-y))
            for hit in (left,right):
                if hit:
                    verify(hit[1] and .75<hit[0]<=6.001,"lateral obstacle")
                    margins.append(hit[0])
            if -13.5<=x<=50.5:
                verify(left and right and left[1]==right[1]=="approaches/Approach walls",
                       "passage returns")
                widths.append(left[0]+right[0])
                if offset:
                    middle=lanes[0.][i]
                    verify(abs(left[0]-offset-middle[4][0])<.015 and
                           abs(right[0]+offset-middle[5][0])<.015,"inconsistent profile")
    verify(max(steps)<.04 and min(widths)>3.2 and max(widths)<7.1,"passage dimensions")
    return dict(length_m=70,lanes=3,stations=423,through_rays=1680,vertical_rays=423,
                sections=len(widths),minimum_width_m=min(widths),minimum_side_m=min(margins),
                highest_step_m=max(steps))


def check_passage(log):
    surfaces,=read(log,"passage mesh")
    verify(surfaces.keys()==LAYERS.keys(),"wrong passage parcels")
    return dict(lane_check(read(log,"passage lane")),layers={k:mesh_check(k,v) for k,v in surfaces.items()})


class PassageTests(unittest.TestCase):
    def test_intersections_must_be_inside_the_walk(self):
        from survey_context import passage_crossings
        a=[150.636,-54.845]
        b=[150.636,-50.845]
        self.assertEqual(len(passage_crossings(a,b)),3)
        self.assertEqual(passage_crossings([110.,-52.845],[110.,-36.]),[])
        self.assertEqual(passage_crossings(a,a),[])
        self.assertEqual(passage_crossings(a,[150.636,-53.9]),[])
        self.assertEqual(len(passage_crossings(a,[150.636,-53.])),1)

    def test_batch_does_not_substitute_for_coverage(self):
        sample=[WEST,True,list(range(7)),4.8,28.7,105,105,[25.]*105]
        self.assertEqual(mesh_check("D889",sample)["corners"],7)
        for index,value in [(0,"Rynek/Rynek 04"),(1,False),(2,[0]*7),(5,104),(6,104),(7,[34.]*105)]:
            row=sample.copy()
            row[index]=value
            self.assertRaises(ValueError,mesh_check,"D889",row)

    def test_missing_floor_obstacle_or_disagreement(self):
        records=[]
        for offset in [-.63,0.,.63]:
            wall="approaches/Approach walls"
            lane=[[-16.+i*.5,6.,1.,"Rynek/Market floor",[1.65+offset,wall],[1.65-offset,wall],[]]
                  for i in range(141)]
            records.extend([offset,j,lane[j:j+12]] for j in range(0,141,12))
        self.assertEqual(lane_check(records)["sections"],387)
        self.assertRaises(ValueError,lane_check,records[:-1])
        for index,value in [(6,[[1.43,"gate"]]),(1,6.12),(2,.9),(4,None),(5,[1.55,wall])]:
            row=records[-3][2][0]
            old=row[index]
            row[index]=value
            self.assertRaises(ValueError,lane_check,records)
            row[index]=old
