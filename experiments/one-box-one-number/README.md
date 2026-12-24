# One box, one number

Compares the total weight of a small box of glue with that of a box twice as wide. The write-up is in `content/experiments/one-box-one-number.md`.

**Unfinished.** 121 of the 325 planned runs are done: SU(2) boxes 2, 3 and 4 squares wide, most of 8, and three points for light. Still to do: SU(2) boxes 6 and 12 wide, and nearly all of light.

```
pip install -r ../requirements.txt
python3 run.py               # every number on the page, in a second
python3 plot.py              # redraws content/images/one-box-one-number.svg
./resume.sh --count          # says how much is left
./resume.sh                  # does it, about 75 minutes on four cores
```

`resume.sh` adds its results to `runs.txt`. The random seed of each run is the last number on its line in `jobs.txt`. The program is built with `-march=native -ffast-math` and each run stops after a set number of seconds, so a repeat gives slightly different numbers, within the error bars.

| File | What it is |
|---|---|
| `box.c` | The simulation: Wilson's rule for SU(2) or U(1) on a four-dimensional periodic grid. Measures the average square |
| `jobs.txt` | The plan. One run per line: group, width, beta, seconds, seed |
| `runs.txt` | What came out: group, width, beta, average square, error, memory time, measurements |
| `run.py` | Turns the averages into the number. Checks the smallest box against the coarse-grid series |

The first runs of the full plan were made on 2026-12-24. Error bars come from cutting each run into 64 blocks.
