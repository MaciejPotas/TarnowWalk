set -eu
timeout 95 godot --headless --fixed-fps 60 --main-pack "$PWD/test.pck" --script "$PWD/work/tests/tour.gd" > tour.log 2>&1 || { tail -30 tour.log; exit 1; }
cat tour.log
