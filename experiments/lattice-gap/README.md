# Lattice gap

Measures the mass gap of SU(2) glue on a grid with two directions of space plus time, at four pixel sizes. The write-up is in `content/experiments/lattice-gap.md`.

```
pip install numpy scipy matplotlib
make test             # checks against known answers, about 20 seconds
./run.sh              # makes the data, about 2.5 CPU-hours, 4 jobs at a time
python3 analyze.py    # masses and error bars, writes results/summary.json
python3 plot.py       # redraws content/images/lattice-gap.svg
```

Run them in that order. The raw data (23 MB) is not in the repo, but the random seeds are fixed in `run.sh`, and the finished numbers are in `results/summary.json`. `run.sh` skips files that exist, so you can stop and resume it. The Makefile builds with `-march=native -ffast-math`, so another computer may give data that differs within the error bars.

| File | What it does |
|---|---|
| `lattice.cpp` | The simulation: Wilson action, heatbath plus overrelaxation, smeared loop operators. Works in 2, 3 or 4 dimensions |
| `analyze.py` | Variational method, cosh fits, jackknife errors. The recipe, and the one change made to it after seeing output, are at the top |
| `run.py` | Prints every number on the page from `results/summary.json`, in a second. `run.out` is what it printed |
| `test_lattice.py` | The checks |

We compare with [Athenodorou and Teper, arXiv:1609.03873](https://arxiv.org/abs/1609.03873), Table A7 and Table B3.
