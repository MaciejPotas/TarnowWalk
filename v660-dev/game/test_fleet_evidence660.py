"""Run with python -m unittest test_fleet_evidence660 from game."""
import hashlib
import json
import unittest
from pathlib import Path

from fleet_evidence660 import classify, verified_vehicle, check_braking


class FleetEvidenceTests(unittest.TestCase):
    def setUp(self):
        self.audit = Path('audit')
        self.row = dict(etap='fleetL', id='car1', wyglad='82', status='PASS')
        self.record = dict(id='car1', runtime='build1', modes='[0, 1]')
        self.proofs = {'fleetL/'+name: 'good' for name in
                       ('fleet.log', 'fleet.json', 'telemetry.jsonl', 'checks.csv',
                        'scores.csv', 'fleet/car1_side.jpg')}
        self.sign()

    def sign(self):
        self.record['sha256'] = hashlib.sha256(json.dumps(self.row, sort_keys=True).encode()).hexdigest()
        self.record['proofs'] = json.dumps(self.proofs)

    def verify(self, build='build1'):
        return verified_vehicle(self.row, self.record, build, self.audit, lambda p: 'good')

    def test_separate_ledgers(self):
        self.assertEqual('fleet', classify(Path('fleetL/decisions.csv'), [self.record]))
        self.assertEqual('fleet', classify(Path('fleet2/decisions.csv'), [self.record]))
        building = dict.fromkeys(('id','audit_stage','capture_stage','physics_stage','pck_sha256','status'))
        self.assertEqual('building', classify(Path('recheckL/decisions.csv'), [building]))
        with self.assertRaises(ValueError):
            classify(Path('recheckL/decisions.csv'), [self.record])

    def test_pre_brake_on_long_departure(self):
        begin = dict(id='brake_begin/car3', mode=1, model=3, mps=6., frame=264, time_us=1000)
        end = dict(begin,id='fleet/car3_brake',mps=5.25,frame=268,time_us=4000)
        cockpit = dict(begin,id='fleet/car3_driver',mps=2.64,frame=200,time_us=10)
        self.assertTrue(check_braking([cockpit,begin,end],'car3',.75))
        for rows in ([cockpit,end], [begin,begin,end], [begin,dict(end,model=2)],
                     [begin,dict(end,mps=6.1)], [begin,dict(end,frame=250)]):
            self.assertFalse(check_braking(rows,'car3',.75))
        self.assertFalse(check_braking([begin,end],'car3',-2.61))

    def test_requires_matching_build_and_score(self):
        self.assertTrue(self.verify())
        self.assertFalse(self.verify('build2'))
        self.row['wyglad'] = '79'
        self.assertFalse(self.verify())
        self.sign()
        self.assertFalse(self.verify())

    def test_missing_image_or_wrong_digest(self):
        self.proofs['fleetL/fleet/car1_side.jpg'] = 'changed'
        self.sign()
        self.assertFalse(self.verify())
        del self.proofs['fleetL/fleet/car1_side.jpg']
        self.sign()
        self.assertFalse(self.verify())

    def test_board_modes(self):
        self.row['id'] = self.record['id'] = 'board'
        self.proofs['fleetL/fleet/skate_air.jpg'] = 'good'
        self.sign()
        self.assertFalse(self.verify())
        self.record['modes'] = '[2]'
        self.assertTrue(self.verify())

    def test_preserve_rejection(self):
        self.row.update(status='REJECTED', wyglad='71')
        self.sign()
        self.assertTrue(self.verify())
        self.assertEqual('REJECTED', self.row['status'])

