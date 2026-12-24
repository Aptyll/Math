#!/bin/sh
# Generates every data file used by analyze.py: about 2.5 CPU-hours, run JOBS at a
# time (default 4). Files that already exist are skipped, so it can be resumed.
# Files named _b, _c are independent streams of the same lattice.
set -e
cd "$(dirname "$0")"
make -s lattice
mkdir -p results
xargs -P "${JOBS:-4}" -I{} sh -c '
  set -e -- {}
  name=$1; shift
  [ -e "results/$name.txt.gz" ] && exit 0
  ./lattice "$@" > "results/$name.tmp"
  gzip -n "results/$name.tmp"
  mv "results/$name.tmp.gz" "results/$name.txt.gz"
' <<JOBS
b12.0_L40_a 3 40 40 12.0 1500 3000 50 2 4 101 4 10 20 35 60
b12.0_L40_b 3 40 40 12.0 1500 3000 50 2 4 107 4 10 20 35 60
b9.0_L30 3 30 32 9.0 1000 10000 100 2 4 102 3 7 14 24 40
b6.0_L20 3 20 24 6.0 1000 20000 100 2 4 103 2 5 9 15 24
b6.0_L20_b 3 20 24 6.0 1000 20000 100 2 4 108 2 5 9 15 24
b6.0_L20_c 3 20 24 6.0 1000 20000 100 2 4 109 2 5 9 15 24
b6.0_L16 3 16 24 6.0 1000 20000 100 2 4 106 2 5 9 15 24
b6.0_L16_b 3 16 24 6.0 1000 20000 100 2 4 110 2 5 9 15 24
b6.0_L16_c 3 16 24 6.0 1000 20000 100 2 4 111 2 5 9 15 24
b6.0_L12 3 12 24 6.0 1000 20000 100 2 4 105 2 5 9 15 24
b4.5_L14 3 14 24 4.5 1000 20000 100 2 4 104 1 3 6 10 16
b4.5_L14_b 3 14 24 4.5 1000 20000 100 2 4 112 1 3 6 10 16
b4.5_L14_c 3 14 24 4.5 1000 20000 100 2 4 113 1 3 6 10 16
JOBS
