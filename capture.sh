set -eu
mkdir -p "$1"
DUMP="$PWD/$1" godot --headless --fixed-fps 60 --main-pack "$PWD/$2" --script "$PWD/work/tests/dump.gd" > "$1/log" 2>&1
tail -10 "$1/log"
