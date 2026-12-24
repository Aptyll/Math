"""Checks of the simulation and the analysis against answers known in advance.

Run with `make test` (well under a minute). A failure at 4 standard errors
should happen by chance about once in 10,000 runs, and the seeds are fixed.
"""
import math
import os
import subprocess

import numpy as np
from scipy.special import iv

import analyze

HERE = os.path.dirname(os.path.abspath(__file__))


def plaquette(*args):
    out = subprocess.run([os.path.join(HERE, "lattice"), *map(str, args)],
                         check=True, capture_output=True, text=True).stdout
    x = np.array([float(line) for line in out.splitlines() if not line.startswith("#")])
    return x.mean(), x.std(ddof=1) / len(x) ** 0.5


def check(name, got, err, want):
    pull = (got - want) / err
    print(f"{'ok  ' if abs(pull) < 4 else 'FAIL'} {name}: {got:.6f} +- {err:.6f}, expected {want:.6f} ({pull:+.1f} sigma)")
    return abs(pull) < 4


def main():
    ok = True
    # In two dimensions the plaquette is known exactly: I_2(beta) / I_1(beta).
    for beta in (1.0, 4.0):
        ok &= check(f"2D exact plaquette, beta {beta}",
                    *plaquette(2, 32, 32, beta, 200, 4000, 40, 1, 2, 1), iv(2, beta) / iv(1, beta))
    # Three dimensions against a published high-precision value.
    ok &= check("3D plaquette, beta 6 (arXiv:1609.03873)",
                *plaquette(3, 16, 16, 6.0, 200, 2000, 40, 1, 4, 1), 0.82477909)
    # Four dimensions, strong coupling series: beta/4 - beta^3/96 + O(beta^5).
    beta = 0.4
    ok &= check("4D strong-coupling plaquette, beta 0.4",
                *plaquette(4, 8, 8, beta, 50, 1000, 40, 1, 1, 1), beta / 4 - beta**3 / 96)

    # The analysis must recover masses that were put in by hand.
    rng = np.random.default_rng(0)
    t, T, true = np.arange(11), 32, np.array([0.55, 1.3, 2.1])
    amp = rng.normal(size=(4, 3))
    c = np.einsum("ik,kt,jk->tij", amp, np.exp(-np.outer(true, t)) + np.exp(-np.outer(true, T - t)), amp)
    c += 1e-9 * np.eye(4) * (t == 0)[:, None, None]
    noisy = c[None] * (1 + 1e-4 * rng.normal(size=(100, 11, 1, 1)))
    m, *_ = analyze.mass(analyze.jackknife_samples(noisy), T)
    good = abs(m[0] - true[0]) < 0.01
    print(f"{'ok  ' if good else 'FAIL'} analysis recovers an input mass of {true[0]}: {m[0]:.4f}")
    ok &= good
    L, sigma = 20, 0.06
    E = math.sqrt((sigma * L) ** 2 - math.pi * sigma / 3)
    good = abs(analyze.sigma_from_loop(E, L) - sigma) < 1e-12
    print(f"{'ok  ' if good else 'FAIL'} string tension formula inverts correctly")
    ok &= good
    raise SystemExit(0 if ok else 1)


if __name__ == "__main__":
    main()
