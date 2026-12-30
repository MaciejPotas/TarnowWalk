import copy
import unittest
from drive_audit import canopy_gap, check_car, check_mode, turn


class DriveTests(unittest.TestCase):
    def setUp(self):
        body="Car_02_2"
        def state(frame,x,speed,lights=False,brake=False):
            return dict(id=str(frame),body=body,model=2,mesh_index=2,frame=frame,mode=1,
                        drivers=[body],walker=[0,0],deck=[0,0,False],grounded=True,
                        mounted_camera=True,position=[x,0,0],camera=[x,1.3,0],mps=speed,
                        lights=lights,lamps=[lights]*4+[brake],braking=brake,cockpit=brake,
                        axle=[0,1-x,x],face=not brake,collisions=0,recoveries=0,
                        odometer=x,surface="asfalt")
        self.trial=[state(1,0,0),state(42,.6,2,True),state(47,.74,1.5,True,True),
                    state(65,.95,0),dict(id="out",position=[.95,0,1.6],mode=0,model=-1,
                        walker=[1,7],deck=[0,0,False],mounted_camera=False,body="",drivers=[])]

    def test_motion(self):
        self.assertAlmostEqual(check_car(2,self.trial)["braking_m"],.35)
        self.assertAlmostEqual(turn({"yaw":3.13},{"yaw":-3.13}),.023185307,places=6)

    def test_spruce_between_camera_and_car(self):
        frame=dict(position=[-544.18,-12,244.89],camera=[-543.04,-9.6,239.33])
        self.assertLess(canopy_gap(frame),.6)
        self.assertGreater(canopy_gap(dict(frame,camera=[-538.,-10.,243.])),3.1)
        self.assertRaises(ValueError,canopy_gap,dict(frame,camera=frame["position"]))

    def test_reject_false_positives(self):
        for i,k,v in [(0,"drivers",[]),(1,"mesh_index",0),(1,"body","Car_09_2"),
                      (1,"position",[0,0,0]),(1,"axle",[0,1,0]),(1,"odometer",1.3),
                      (2,"lamps",[True]*4+[False]),(2,"face",True),(2,"mps",2.5),
                      (3,"collisions",1),(4,"walker",[0,0]),(4,"deck",[1,7,True])]:
            with self.subTest(field=k):
                trial=copy.deepcopy(self.trial)
                trial[i][k]=v
                self.assertRaises(ValueError,check_car,2,trial)

    def test_skate_mode_keeps_pedestrian_disabled(self):
        state=dict(id="deck",model=-1,mode=2,walker=[0,0],deck=[1,7,True],drivers=[],
                   body="Skate",mounted_camera=True)
        check_mode(state,2)
        self.assertRaises(ValueError,check_mode,dict(state,walker=[1,7]),2)
        self.assertRaises(ValueError,check_mode,dict(state,deck=[1,0,True]),2)
