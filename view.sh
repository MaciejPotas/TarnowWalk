set -eu
d="$1"
shift
mkdir -p "$d"
cp -n dump/*.png "$d"/
bash capture.sh "$d" test.pck
OPENBLAS_NUM_THREADS=1 python work/render.py "$d" "views/$d" "$@"
