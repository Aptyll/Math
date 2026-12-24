"""Works out the one-box number from runs.txt and prints every number the page quotes.

For a box L squares wide, with total weight Z(L), the number is
    D(L) = 16 log Z(L) - log Z(2L) = 96 L^4 * (integral over b from 0 to beta of P_L(b) - P_2L(b)),
where P is the average square that box.c measures. Takes about a second.
"""
import os
from collections import defaultdict

import numpy as np
from scipy.special import ive

HERE = os.path.dirname(os.path.abspath(__file__))
MARK = 1 / 80
FERMI = 0.197327 / 0.440  # one string length in femtometres, taking the string tension as (440 MeV)^2
# Published square sizes in string lengths: hep-lat/0307017 (Table 1) and hep-th/9812187 (Table 10).
SIZES = {1.88: 0.773, 2.1768: 0.5149, 2.2: 0.467, 2.2986: 0.3667, 2.3: 0.3687, 2.4: 0.2660, 2.5: 0.1881, 2.6: 0.1326}


def load():
    runs = defaultdict(dict)
    with open(os.path.join(HERE, "runs.txt")) as fh:
        for line in fh:
            group, L, beta, mean, err, *_ = line.split()
            runs[group, int(L)][round(float(beta), 3)] = float(mean), float(err)
    return runs


def spline_sums(x, y):
    """Area under the natural cubic spline through (x, y), from x[0] up to each x."""
    h, n = np.diff(x), len(x)
    a, b = np.eye(n), np.zeros((n,) + y.shape[1:])
    for i in range(1, n - 1):
        a[i, i - 1 : i + 2] = h[i - 1], 2 * (h[i - 1] + h[i]), h[i]
        b[i] = 6 * ((y[i + 1] - y[i]) / h[i] - (y[i] - y[i - 1]) / h[i - 1])
    m, h = np.linalg.solve(a, b), h.reshape((-1,) + (1,) * (y.ndim - 1))
    area = h * (y[:-1] + y[1:]) / 2 - h**3 * (m[:-1] + m[1:]) / 24
    return np.concatenate([0 * y[:1], np.cumsum(area, axis=0)])


def coarse(L, beta):
    """First term of the coarse-grid series: sheets wrapped once around the box."""
    return 96 * L**2 * (ive(2, beta) / ive(1, beta)) ** (L**2)


def number(runs, L, start):
    """D(L) for SU(2) with error bars. Below `start` it uses the coarse-grid series."""
    small, big = runs["su2", L], runs["su2", 2 * L]
    beta = np.array(sorted(b for b in small.keys() & big.keys() if b >= start))
    diff = np.array([small[b][0] - big[b][0] for b in beta])
    err = np.array([np.hypot(small[b][1], big[b][1]) for b in beta])
    if start:
        base = coarse(L, start)
    else:  # at beta = 0 both averages are exactly zero
        base, beta, diff, err = 0, np.insert(beta, 0, 0), np.insert(diff, 0, 0), np.insert(err, 0, 0)
    weights = spline_sums(beta, np.eye(len(beta)))
    scale = 96 * L**4
    return beta, base + scale * weights @ diff, scale * np.sqrt(weights**2 @ err**2)


def light(L, t):
    """The same number for light without monopoles, exactly. t = 2 pi / (charge squared)."""

    def log_weight(n):
        k = 2 - 2 * np.cos(2 * np.pi * np.arange(n) / n)
        pair = (k[:, None] + k).ravel()
        total = (pair[:, None] + pair).ravel()
        h = np.arange(-30, 31)
        return (-0.5 * (3 * n**4 - 3) * np.log(t) - np.log(total[total > 1e-9]).sum()
                + 2 * np.log(n) + 6 * np.log(np.exp(-np.pi * t * h**2).sum()))

    return 16 * log_weight(L) - log_weight(2 * L)


def square_size(beta):
    """Published sizes, joined by a smooth curve (a parabola in the logarithm)."""
    x, y = np.array(list(SIZES)), np.log(list(SIZES.values()))
    return np.exp(np.polyval(np.polyfit(x, y, 2), beta))


def main():
    runs = load()
    b2, d2, e2 = number(runs, 2, 0)
    b4, d4, e4 = number(runs, 4, 1.4)

    print("check: box of 2 on coarse grids, against the first term of the series")
    for b, d, e in zip(b2, d2, e2):
        if b in (0.3, 0.5, 0.7):
            print(f"  beta {b:.1f}: {d:.3f} +- {e:.3f}, series {coarse(2, b):.3f}")
    print(f"box of 4 at beta 1.4, series: {coarse(4, 1.4):.5f}")
    print(f"\nthe mark: {MARK:.4f}. The series puts the box of 2 there at beta {np.interp(MARK, [coarse(2, b) for b in np.arange(0.1, 1, 0.001)], np.arange(0.1, 1, 0.001)):.2f}")

    print("\nglue, SU(2)\nbeta   box of 2         box of 4         width of the box of 4 (fm)")
    for b, d, e in zip(b4, d4, e4):
        if round(b * 20) % 2 == 0 and b >= 1.9:
            i = np.argmin(abs(b2 - b))
            print(f"{b:.1f}   {d2[i]:6.2f} +- {e2[i]:.2f}   {d:6.2f} +- {e:.2f}   {4 * square_size(b) * FERMI:.2f}")

    print("\nsame real width, two grids")
    for b in (2.3, 2.4, 2.5):
        width = 4 * square_size(b)
        fine = np.linspace(1.9, 2.6, 701)
        twin = fine[np.argmin(abs(2 * square_size(fine) - width))]
        print(f"  {width * FERMI:.2f} fm: box of 2 gives {np.interp(twin, b2, d2):.0f}, box of 4 gives {d4[np.argmin(abs(b4 - b))]:.0f}")

    print("\nlight without monopoles, lowest over all charges")
    for L in (2, 4, 8):
        print(f"  box of {L}: {min(light(L, t) for t in np.linspace(0.8, 1.25, 10)):.1f}")
    n8, n16 = light(8, 1), light(16, 1)
    print(f"  endlessly many squares: {n16 + (n16 - n8) / 3:.1f}")


if __name__ == "__main__":
    main()
