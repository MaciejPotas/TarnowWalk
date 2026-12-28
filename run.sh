set -eu
timeout 130 godot --headless --fixed-fps 60 --main-pack "$PWD/test.pck" --script "$PWD/work/tests/$1.gd" > "$1.log" 2>&1 || { cat "$1.log"; exit 1; }
tail -20 "$1.log"
