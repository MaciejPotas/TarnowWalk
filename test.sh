set -eu
python work/build.py base.pck test.pck
timeout 95 godot --headless --main-pack "$PWD/test.pck" --script "$PWD/work/tests/photographic_profile.gd" --fixed-fps 60 > test.log 2>&1 || { tail -35 test.log; exit 1; }
head -25 test.log
