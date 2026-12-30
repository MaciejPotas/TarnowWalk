import unittest
from check_scopes import conflicts, check
import tempfile
from pathlib import Path


class ScopeTests(unittest.TestCase):
    def test_overlap(self):
        script="func shot():\n var street=0\n if true:\n  var street=2\n"
        self.assertEqual(list(conflicts(script)),[("street",2,4)])

    def test_branches_functions_and_comments(self):
        script="func a():\n if ok:\n  var x=1\n else:\n  var x=2\n # var x=3\nfunc b():\n var x=4"
        self.assertFalse(list(conflicts(script)))

    def test_parameters_are_in_scope_in_nested_loops(self):
        script="func display(x,w:float,tall=false):\n for i in 12:\n  var w=.277\nfunc other():\n var w=2."
        self.assertEqual(list(conflicts(script)),[("w",1,3)])

    def test_skip_complex_defaults(self):
        script="static func point(x=Vector3(a,b,c)):\n var b=1"
        self.assertFalse(list(conflicts(script)))

    def test_shader_does_not_skip_other_functions(self):
        with tempfile.TemporaryDirectory() as tmp:
            scripts=Path(tmp)/"v660"
            scripts.mkdir()
            (scripts/"store.gd").write_text('func frag():\n var shader="""\n var x=1\n var x=2\n """\nfunc sale(w):\n var w=2\n')
            with self.assertRaisesRegex(ValueError,"store.gd:7 duplicate local w"):
                check(Path(tmp))
