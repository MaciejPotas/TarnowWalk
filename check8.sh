set -eu
timeout 50 godot --headless --fixed-fps 60 --main-pack "$PWD/test.pck" --script "$PWD/work/tests/k8_portal_verify.gd" > probe8.log 2>&1 || { cat probe8.log;exit 1; }
tail -10 probe8.log
