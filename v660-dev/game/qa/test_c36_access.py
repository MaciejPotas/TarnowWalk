"""Use the live scene's instance transforms and two independent access profiles."""
import math
import unittest
from buildings import verify
from test_west_survey import read


def attic(stones):
    verify(all(all(math.isfinite(x) for x in row) and min(row[3:])>0 for row in stones),"invalid carving")
    heads=[pt for pt in stones if abs(pt[4]-.459)<.001]
    spires=[pt for pt in stones if abs(pt[4]-.067)<.001 and pt[1]>21.5]
    verify(len(heads)==5 and len(spires)==7,"attic silhouettes")
    # World coordinates, using the two independent facade directions.
    for x,z,dx,dz,bays in [(248.73,-92.38,-25.43,10.23,[.12,3.54,6.98,10.43,13.9]),
                           (248.73,-92.38,-25.43,10.23,[20.62,23.922,27.23]),
                           (254.765,-77.508,-6.08,-14.86,[.116,4.031,8.041,12.021])]:
        scale=math.hypot(dx,dz)
        for i,u in enumerate(bays):
            mask=i%2==1
            depth=.148 if mask else .114
            point=[x+(dx*u-dz*depth)/scale,6.47157+(14.623 if mask else 15.186),z+(dz*u+dx*depth)/scale]
            group=heads if mask else spires
            verify(sum(math.dist(p[:3],point)<.002 for p in group)==1,"missing crest station")
    return dict(masks=len(heads),finials=len(spires),instances=len(stones))


def gate_check(gate):
    verify(len(gate)==10,"gate sample count")
    for index,(x,y,owner) in enumerate(gate):
        verify(x==[-1.289,-.12,.644,1.36,3.][index//2] and y==[.34,1.27][index%2],"gate coordinates")
        verify(owner==("Katedralny_3_Leaf0" if index<2 else "Katedralny_3_FenceR" if index>=8 else None),
               "gate clearance or missing side collision")
    return dict(clear=6,solid=4)


def apron_check(samples):
    verify(len(samples)==85 and all(samples),"missing surface at Swit")
    errors=[]
    for index,(x,j,name,y,up) in enumerate(samples):
        verify(x==[22.,24.5,26.,28.65,29.72][index//17] and j==index%17,"apron grid")
        expected=.5445+(-50.51+.25*j+46.419)*.47/6.4
        verify(name=="SwitEastApron" and abs(up-1/math.hypot(1,.47/6.4))<.0002,"unexpected ramp")
        errors.append(abs(y-expected))
    verify(max(errors)<.001,"ramp profile")
    return dict(contacts=len(errors),peak_m=max(errors))


def join_check(top,profile):
    result=apron_check(profile)
    verify(len(top)==85 and all(top),"missing first contact")
    cover=0
    for (x,j,name,y,up),base in zip(top,profile):
        verify([x,j]==base[:2],"misaligned sample")
        if x==22 and j<=8:
            verify(name=="ground650650_7_col" and .393<y<.395 and up>.999,"missing terrain tie-in")
        elif x==24.5 and j<=4:
            verify(name=="Public_336_624_col" and .330<y<.336 and .968<up<.970,"missing sidewalk tie-in")
        else:
            verify([x,j,name,y,up]==base,"blocked concrete")
        if name!="SwitEastApron":
            verify(0<y-base[3]<.151,"invalid buried depth")
            cover+=1
        if j:verify(abs(y-previous)<.019,"step at apron")
        previous=y
    return dict(**result,covered=cover,exposed=len(top)-cover)


def check(log,graphics):
    stones,=read(graphics,"attic stones")
    counts,=read(log,"hall carvings")
    verify(counts==[5,7,len(stones)] and len(stones)==237,"different sculpture batches")
    gate,=read(log,"courtyard gate")
    ramp,=read(log,"apron surface")
    profile,=read(log,"apron profile")
    return dict(crest=attic(stones),gate=gate_check(gate),apron=join_check(ramp,profile))


class C36Tests(unittest.TestCase):
    def test_attic_requires_correct_positions_not_just_counts(self):
        stones=[]
        for x,z,yaw,stations in [(248.73,-92.38,math.atan2(-10.23,-25.43),[.12,3.54,6.98,10.43,13.9]),
                                 (248.73,-92.38,math.atan2(-10.23,-25.43),[20.62,23.922,27.23]),
                                 (254.765,-77.508,math.atan2(14.86,-6.08),[.116,4.031,8.041,12.021])]:
            c,s=math.cos(yaw),math.sin(yaw)
            for i,u in enumerate(stations):
                y,v,ry=(14.623,.148,.459) if i%2 else (15.186,.114,.067)
                stones.append([x+c*u+s*v,6.47157+y,z-s*u+c*v,.1,ry,.1])
        self.assertEqual(attic(stones)["masks"],5)
        stones[-1]=stones[-3][:]
        self.assertRaises(ValueError,attic,stones)

    def test_gate_requires_wings_and_walkway(self):
        samples=[[x,y,name] for x,name in zip([-1.289,-.12,.644,1.36,3.],
            ["Katedralny_3_Leaf0",None,None,None,"Katedralny_3_FenceR"]) for y in [.34,1.27]]
        self.assertEqual(gate_check(samples)["clear"],6)
        for i in [0,5,9]:
            copy=[s[:] for s in samples]
            copy[i][2]=None if copy[i][2] else "wall"
            self.assertRaises(ValueError,gate_check,copy)

    def test_apron_requires_support_on_each_track(self):
        samples=[[x,j,"SwitEastApron",.5445-(4.091-.25*j)*.47/6.4,.99731]
                 for x in [22.,24.5,26.,28.65,29.72] for j in range(17)]
        self.assertEqual(apron_check(samples)["contacts"],85)
        top=[s[:] for s in samples]
        for j in range(9):top[j][2:]=["ground650650_7_col",.394,.99999]
        for j in range(5):top[17+j][2:]=["Public_336_624_col",.335-.001*j,.969]
        self.assertEqual(join_check(top,samples)["exposed"],71)
        top[4][3]=.6
        self.assertRaises(ValueError,join_check,top,samples)
        top[4][3]=.394
        top[17][2]="wall"
        self.assertRaises(ValueError,join_check,top,samples)
        self.assertRaises(ValueError,apron_check,samples[:-1])
        samples[4][3]+=.005
        self.assertRaises(ValueError,apron_check,samples)
