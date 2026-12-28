set -eu
export OPENBLAS_NUM_THREADS=1
python work/facade.py dump > "$1.gen"
bash test.sh > "$1.txt"
bash qa.sh > "$1.validation" &
s=$!
bash view.sh "$@"
wait "$s"
