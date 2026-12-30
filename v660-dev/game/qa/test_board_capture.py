import unittest
from drive_audit import check_board_capture


class CaptureTests(unittest.TestCase):
    def test_motion_during_readback(self):
        samples=[dict(frame=i,mode=2,position=[i,.2,0],grounded=i!=41,yaw=0,mps=1,collisions=0)
                 for i in range(1,79)]
        marks={k:dict(samples[i-1],id=k) for k,i in zip(
            ("board10","board21","board36","ollie","board"),(1,12,27,41,78))}
        check_board_capture(samples,marks)
        marks["ollie"]["grounded"]=True
        with self.assertRaisesRegex(ValueError,"moved during capture ollie"):check_board_capture(samples,marks)
        marks["ollie"]["grounded"]=False
        marks["board21"]["frame"]+=1
        with self.assertRaisesRegex(ValueError,"intervals"):check_board_capture(samples,marks)
