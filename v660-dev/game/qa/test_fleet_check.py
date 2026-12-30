import unittest
from fleet_check import braking,jump


class FleetTests(unittest.TestCase):
    def test_require_the_same_car_and_the_immediate_brake_window(self):
        a=dict(mode=1,model=3,grounded=True,mps=5.,frame=70,time_us=1000)
        b=dict(a,mps=4.5,frame=74,time_us=1500)
        self.assertAlmostEqual(braking(a,b,3),.5)
        for change in (dict(mps=5.),dict(mps=-.4),dict(frame=73),dict(time_us=900),
                       dict(mode=0),dict(model=4),dict(grounded=False)):
            self.assertRaises(ValueError,braking,a,{**b,**change},3)

    def test_ollie_needs_both_air_and_landing(self):
        seq=[dict(mode=2 if k<6 else 0,mps=1,frame=k,grounded=k not in (3,4),
                  position=[k*.1,.23 if k in (3,4) else 0,0]) for k in range(7)]
        self.assertAlmostEqual(jump(seq)["air_above_roll_m"],.23)
        for index,change in [(3,dict(grounded=True)),(5,dict(grounded=False)),
                             (3,dict(position=[.3,0,0])),(6,dict(mode=2))]:
            broken=seq.copy()
            broken[index]={**seq[index],**change}
            self.assertRaises(ValueError,jump,broken)
