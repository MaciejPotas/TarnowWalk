"""Small independent negative controls for the D-6 preflight. No engine needed."""
from math import isclose,pi
from post_clearance import peak,headroom,footprint

def check():
    # A corner-only check would miss this interior mesh peak.
    hill=lambda x,z: 1.-max(abs(x),abs(z),abs(x-z))
    elevation,pos=peak((.2,.1),pi/7,(-1.,-1.,1.,1.),hill)
    assert elevation==1. and pos==(0,0)
    # The high point is where a rotated plate crosses a diagonal in the terrain.
    elevation,pos=peak((.1,.3),pi/4,(-1.,-.01,1.,.01),lambda x,z:-abs(x-z))
    assert isclose(elevation,0.,abs_tol=1.e-10)
    # The same sign clears on a level surface but infringes at the far end of its arm.
    sign=['test',1,0.,0.,pi/2,2.]
    ok=headroom(sign,lambda x,z: 1.,2.74,.794)
    assert not ok['overlaps'] and ok['bracket'] and isclose(ok['minimum'],2.343)
    bad=headroom(sign,lambda x,z: 1.-.26*z,2.74,.794)
    assert 'arm/standing' in bad['overlaps'] and 'wall_plate/ollie' in bad['overlaps']
    # Preserve the pole check, even when vehicle and pedestrian axes diverge.
    ways={'motor':['Test','residential',[(0,1),(3,1)],'sett'],
          'walk':['Test','footway',[(0,3),(3,3)],'concrete']}
    actors=[(0,(1,1),(1,0),(1,2),.125)]
    parked=[(1,(10,1),(1,0),(1,2),0)]
    assert set(footprint((2,1),.075,ways,actors,parked)['overlap'])=={'motor','ai'}
    assert set(footprint((10,1),.075,ways,actors,parked)['overlap'])=={'park'}
    assert set(footprint((2,3),.075,ways,actors,parked)['overlap'])=={'walk'}
    print('PASS 7 post controls')

if __name__=='__main__':check()
