"""Turn the raw output of run.sh into ../results/summary.json.

Settling time: tau = 1/2 + sum of the autocorrelations of one square-loop size, in
sweeps, with the usual self-consistent window (stop at 5 tau) and the Madras-Sokal
error. We quote the slowest loop size. It is a lower bound for the true slowest time.

Smallest quotient: over all sums of rectangle loops, the smallest value of
(energy form) / (variance). It is an upper bound for the settling speed.
"""
import json
import sys
from pathlib import Path

import numpy as np
from scipy.linalg import eigh
from scipy.special import ive

HERE = Path(__file__).resolve().parent
RAW = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "raw"
WIDTH = {2: {4: 12, 8: 16, 16: 24, 32: 32, 64: 48}, 3: {3: 12, 4.5: 18, 6: 24, 9: 36}}


def settling(files, longest=200):
    runs = [np.loadtxt(f) for f in files]
    mean = np.concatenate(runs).mean(0)
    runs = [r - mean for r in runs]
    corr = np.array([np.mean([(r[: len(r) - t] * r[t:]).mean(0) for r in runs], axis=0) for t in range(longest)])
    corr /= corr[0]
    total = sum(map(len, runs))
    best = None
    for size in range(corr.shape[1]):
        tau = 0.5
        for t in range(1, longest):
            tau += corr[t, size]
            if t >= 5 * tau:
                break
        err = tau * np.sqrt(2 * (2 * t + 1) / total)
        if best is None or tau > best["tau"]:
            best = {"tau": tau, "err": err, "loop": size + 1}
    # exact mean of the one-square loop is only known in two dimensions
    best["square"] = float(mean[0])
    best["sweeps"] = total
    return best


def quotient(file):
    lines = file.read_text().split("\n")
    beta, width, samples, shapes = (float(x) for x in lines[0].split())
    n = int(shapes)
    grid = lambda k: np.array([[float(z) for z in row.split()] for row in lines[k : k + n]])
    cov, form = grid(1 + n), grid(1 + 2 * n)
    scale = 1 / np.sqrt(np.diag(form))
    top = eigh(cov * np.outer(scale, scale), form * np.outer(scale, scale), eigvals_only=True)[-1]
    return {"B": beta, "box": int(width), "samples": int(samples), "shapes": n, "quotient": 1 / top}


def main():
    out = {"settling": [], "quotients": []}
    for dim, widths in WIDTH.items():
        for beta, width in widths.items():
            row = settling(sorted(RAW.glob(f"d{dim}_{beta:g}_*.txt")))
            if dim == 2:
                row["square exact"] = float(ive(2, beta) / ive(1, beta))
            out["settling"].append({"dim": dim, "B": beta, "L": width, **row})
    for beta in (4, 8, 16, 32):
        out["quotients"].append(quotient(RAW / f"s{beta}.txt"))
    (HERE.parent / "results" / "summary.json").write_text(json.dumps(out, indent=1) + "\n")
    for row in out["settling"] + out["quotients"]:
        print(row)


if __name__ == "__main__":
    main()
