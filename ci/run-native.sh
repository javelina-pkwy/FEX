#!/bin/bash
# Runs each listed x86 test binary natively and reports how often it gives the expected exit code.
REPS=10
ROOT=$(pwd)
while IFS=$'\t' read -r suite name exp rel; do
  pass=0
  rcs=""
  for i in $(seq $REPS); do
    cd "$ROOT/$(dirname "$rel")"
    setsid -w timeout -k 2 15 "./$(basename "$rel")" >/dev/null 2>&1 </dev/null
    rc=$?
    cd "$ROOT"
    if [ "$rc" = "$exp" ]; then pass=$((pass + 1)); else rcs="$rcs $rc"; fi
  done
  printf 'RESULT\t%s\t%s\t%s/%s\t%s\n' "$suite" "$name" "$pass" "$REPS" "$rcs"
done < ci/tests.tsv
