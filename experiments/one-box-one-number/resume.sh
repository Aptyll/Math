#!/bin/sh
# Runs every line of jobs.txt that runs.txt does not have yet, four at a time.
# Stop it whenever you like and start it again later. Finished runs are kept.
cd "$(dirname "$0")" || exit 1
cc -O3 -march=native -ffast-math -o box box.c -lm || exit 1
awk 'NR == FNR { done[$1, $2, $3 + 0]; next } !(($1, $2, $3 + 0) in done)' runs.txt jobs.txt > left.txt
echo "$(wc -l < left.txt) runs left, about $(awk '{ s += $4 } END { printf "%.0f", s / 240 }' left.txt) minutes"
[ "$1" = --count ] || xargs -P 4 -L 1 ./box < left.txt >> runs.txt
rm -f left.txt
