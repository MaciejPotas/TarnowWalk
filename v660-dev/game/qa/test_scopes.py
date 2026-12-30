import unittest
from check_scopes import conflicts


class ScopeTests(unittest.TestCase):
    def test_overlap(self):
        script="func shot():\n var street=0\n if true:\n  var street=2\n"
        self.assertEqual(list(conflicts(script)),[("street",2,4)])

    def test_branches_functions_and_comments(self):
        script="func a():\n if ok:\n  var x=1\n else:\n  var x=2\n # var x=3\nfunc b():\n var x=4"
        self.assertFalse(list(conflicts(script)))
