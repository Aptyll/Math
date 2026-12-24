# How fast does glue settle?

Checks the numbers in `content/proofs/flat-glue-settles-at-one-speed-on-every-grid.md`, and times how fast shaken SU(2) glue settles in two and three dimensions. The write-up is in `content/experiments/how-fast-does-glue-settle.md`.

```
python3 run.py                # every number on the page, under a minute. run.out is what it printed
cd slow && ./run.sh           # makes the raw data again, on four cores
python3 analyze.py            # turns raw/ into ../results/summary.json
```

| File | What it does |
|---|---|
| `run.py` | One-square numbers, the constant in the proof, the bound for light, and the saved timings |
| `carry.py` | Tests the "carry the change away" identity (Step 2 of the proof) by random sampling |
| `slow/heatbath.c` | Heat bath for SU(2) in any dimension on a torus. One sweep updates every link once or twice, forward then backward. Seeds 1 to 4 |
| `slow/rectangles.c` | Exact sampling in a flat box with free edges. Variances and energy forms of sums of rectangle loops |
| `slow/analyze.py` | Settling times with error bars, and the slowest mix of rectangles |
| `slow/knots.c` | **Unfinished.** SU(2) in four dimensions, with the knot count after smoothing |

The raw data (39 MB) is not in the repo. `heatbath` gives the same numbers for the same seed on the same kind of processor. `rectangles` shares its random numbers between threads, so a new run agrees only within noise.

## Where to pick it up

- **Three dimensions:** only four grids, up to `B = 9`. The finest has a 15% error bar. Next would be `B = 12` with width 48, and more sweeps at `B = 6` and `9`.
- **Four dimensions:** we ran `./knots 8 2.4 300 20000 2 2 <seed>` for about 8,000 of 10,000 measurements per seed, then stopped. On that coarse grid the knot count settled in about 10 sweeps, faster than the smoothed energy (about 36). One coarse grid says nothing about the trend. The plan was to keep the real-world box the same with (width, grid setting, smoothing) = (8, 2.4, 2), (12, 2.5, 4), (16, 2.6, 8), (22, 2.7, 14), about an hour on four cores.
