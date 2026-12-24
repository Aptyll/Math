#!/bin/bash
# Makes the raw data for analyze.py, about 20 minutes on four cores. Skips files that exist.
set -e
cd "$(dirname "$0")"
make -s
mkdir -p raw
heatbath() { # dimensions, grid setting B, box width, warm-up sweeps, sweeps, loop sizes
  for seed in 1 2 3 4; do
    out=raw/d$1_$2_$seed.txt
    [ -s "$out" ] || { ./heatbath "$1" "$3" "$2" "$4" "$5" "$6" "$seed" > "$out.part" && mv "$out.part" "$out"; } &
  done
  wait
}
heatbath 2 4 12 200 40000 4
heatbath 2 8 16 200 30000 6
heatbath 2 16 24 300 16000 8
heatbath 2 32 32 300 9000 10
heatbath 2 64 48 600 5000 14
heatbath 3 3 12 200 6000 4
heatbath 3 4.5 18 200 3000 5
heatbath 3 6 24 200 1200 6
heatbath 3 9 36 250 1600 8

rectangles() { # grid setting B, box width, samples, rectangles
  [ -s "raw/s$1.txt" ] || OMP_NUM_THREADS=4 ./rectangles "$@" > "raw/s$1.txt"
}
rectangles 4 16 4000 1x1 1x2 2x2 2x3 3x3 3x4 4x4 5x5 6x6
rectangles 8 24 4000 1x1 1x2 2x2 2x3 3x3 3x4 4x4 4x5 5x5 6x6 7x7
rectangles 16 32 3000 1x1 1x2 2x2 2x3 3x3 4x4 5x5 6x6 7x7 8x8 10x10
rectangles 32 44 1500 1x1 1x2 2x2 3x3 4x4 5x5 6x6 7x7 8x8 10x10 12x12 14x14
