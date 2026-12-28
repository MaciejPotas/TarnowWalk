set -eu
bash verify.sh > /dev/null
bash check8.sh > /dev/null
for t in walk8 route plaza museum route10 route12 route14 curb14 e92 route16 route20 stairs20 winter; do bash run.sh "$t" > /dev/null; done
for l in test tour probe8 walk8 route plaza museum route10 route12 route14 curb14 e92 route16 route20 stairs20 winter;do
 if grep -E 'ERROR|FAIL|SCRIPT ERROR' "$l.log"; then exit 1;fi
 echo "$l $(grep -c ^PASS "$l.log" || true)"
done
