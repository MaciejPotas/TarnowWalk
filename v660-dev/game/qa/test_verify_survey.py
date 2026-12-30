import unittest
from verify_survey import check_log


class StartupTests(unittest.TestCase):
    def test_partial_district_must_fail_even_if_movement_succeeds(self):
        log="\n".join(["TW660 sectors loaded 176 footprints", "TW660 WSD returns []",
                       "TW660 monastery twB24 []", "TW660 Lwowska {}", "TW660 Goldhammera []",
                       "TW_DECF grade=-12.65", "MENU 10", "BOARD 2", "CAR 1",
                       "DRIVING 3.0", "DONE bad=0"]+[f"PLACE {i} true" for i in range(13)])
        self.assertEqual(check_log(log),3.)
        for broken in (log+"\nSCRIPT ERROR: invalid access",log.replace("sectors loaded",""),
                       log.replace("PLACE 12 true","PLACE 11 true"),log.replace("TW_DECF",""),
                       log.replace("TW660 monastery twB24",""), log.replace("DRIVING 3.","DRIVING 0.")):
            self.assertRaises(ValueError,check_log,broken)
