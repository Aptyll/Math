"""Print every number quoted on the page and in the two proofs.

Everything here is quick. The slow simulations live in slow/, and their finished
numbers are read from results/summary.json.
"""
import json
from pathlib import Path

import numpy as np
from scipy.special import ive

import carry

HERE = Path(__file__).resolve().parent


def one_square_gap(b, terms=60, points=2000):
    """Settling speed of one SU(2) square with weight exp(b cos t): smallest nonzero eigenvalue, by Galerkin.

    Functions of the angle t alone, and functions that point somewhere, are done separately.
    """
    x, w = np.polynomial.legendre.leggauss(points)
    t, w = (x + 1) * np.pi / 2, w * np.pi / 2
    rho = w * np.sin(t) ** 2 * np.exp(b * (np.cos(t) - 1))
    k = np.arange(terms)[:, None]
    cos, dcos = np.cos(k * t), -k * np.sin(k * t)
    found = []
    for phi, dphi, wall, skip in ((cos, dcos, 0 * t, 1),
                                  (np.sin(t) * cos, np.cos(t) * cos + np.sin(t) * dcos, 2 / np.sin(t) ** 2, 0)):
        u, s, _ = np.linalg.svd((phi * rho) @ phi.T)
        keep = s > s[0] * 1e-13
        p = u[:, keep] / np.sqrt(s[keep])
        found.append(np.linalg.eigvalsh(p.T @ ((dphi * rho) @ dphi.T + (phi * rho * wall) @ phi.T) @ p)[skip])
    return min(found)


def proved_constant(b):
    """The constant in the flat-world theorem, from inequalities that can be checked by hand."""
    poincare = 1 / max(2, b - 0.5)
    noise = b * b / (1.5 + np.sqrt(b * b + 2.25))
    if b <= 2.5:
        return poincare / (1 - np.sqrt(poincare * noise)) ** 2
    n = np.ceil(np.sqrt(b))
    a = 1 / ((1 + 1.5 / b) * (1 + 2.5 / b))
    r = (3 + 4 * a ** (n * n) + 2 * a ** (2 * n * n)) / 9
    return poincare * ((1 + n) ** 2 + (4 * n / 3) ** 2) / (1 - np.sqrt(poincare * noise * r)) ** 2


def main():
    print("1. One SU(2) square: speed, the bound we prove, noise I, colour memory a, and I / speed (must stay below 1)")
    for b in (1, 2, 4, 8, 16, 32, 64, 128):
        gap, noise, a = one_square_gap(b), b * ive(2, b) / ive(1, b), ive(3, b) / ive(1, b)
        print(f"   B={b:<4d} speed {gap:7.2f}   proved {max(2, b - 0.5):6.1f}   I {noise:7.2f}   a {a:.3f}   I/speed {noise / gap:.3f}")

    grid = np.concatenate([np.linspace(0.01, 100, 10_000), np.geomspace(100, 1e6, 2_000)])
    worst = max(proved_constant(b) for b in grid)
    print(f"\n2. Constant in the flat-world theorem, largest value on a fine list of B: {worst:.1f}")

    print("\n3. The carrying identity, left side against right side")
    for seed in (1, 2, 3):
        ((left, dl), (right, dr)), leak = carry.check(seed)
        print(f"   try {seed}: {left:+.4f} +- {dl:.4f}   {right:+.4f} +- {dr:.4f}   other squares untouched: {leak < 1e-7}")

    print("\n4. Light in the flat world: its speed is at most this")
    for b in (1, 2, 4, 6, 8, 10, 12):
        i0, ratio = ive(0, b) * np.exp(b), ive(1, b) / ive(0, b)
        print(f"   B={b:<3d} {4 * b * ratio / (i0 ** 2 - 1):.2e}")

    saved = json.loads((HERE / "results" / "summary.json").read_text())
    print("\n5. Sums of rectangles in a flat SU(2) box: smallest speed found (a guess of the truth from above)")
    for row in saved["quotients"]:
        print(f"   B={row['B']:<4.0f} box {row['box']}: {row['quotient']:.1f}")

    print("\n6. Settling time in sweeps, slowest square loop, and that time over B (flat) or B^2 (one direction more)")
    for row in saved["settling"]:
        power = row["dim"] - 1
        tau, err = row["tau"], row["err"]
        extra = f"   one square {row['square']:.4f}, exact {row['square exact']:.4f}" if row["dim"] == 2 else ""
        print(f"   {row['dim']}D B={row['B']:<4g} width {row['L']}: {tau:.2f} +- {err:.2f}   "
              f"{100 * tau / row['B'] ** power:.1f} +- {100 * err / row['B'] ** power:.1f} percent{extra}")


if __name__ == "__main__":
    main()
