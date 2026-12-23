"""One grid square, group SU(2): compare the energy gap with the curvature.

SU(2) is a 3-sphere. States that respect the symmetry depend only on the angle
t in [0, pi]. The energy operator is H = -Laplacian + k (1 - cos t).
With psi = u / sin t it becomes -u'' - u + k (1 - cos t) u, u(0) = u(pi) = 0,
which is a small matrix in the basis sin(m t).

Curvature here is Bakry-Emery: Ric + Hess(-2 log psi0), with Ric = 2.
At the far point t = pi, symmetry and the energy equation give
psi0'' = psi0 (2k - E0) / 3, so the curvature there is 2 - 2 (2k - E0) / 3.

Points with the same t are the same arrangement (they differ by a symmetry).
Merging them leaves the line [0, pi] with weight u0^2, whose curvature is
-2 (log u0)''. With w = (log u0)' the energy equation reads w' = V - w^2,
V = k (1 - cos t) - 1 - E0. We solve it inward from both ends, where w is
known, because that direction is numerically stable.
"""
import numpy as np


def solve(k, size):
    m = np.arange(1, size + 1)
    off = np.full(size - 1, -k / 2)
    H = np.diag(m**2 - 1.0 + k) + np.diag(off, 1) + np.diag(off, -1)
    e = np.linalg.eigvalsh(H)
    return e[0], e[1] - e[0], 2 - 2 * (2 * k - e[0]) / 3


def lowest_merged_curvature(k, E0, steps):
    """Smallest value of -2 (log u0)'' = 2 (w^2 - V) on (0, pi)."""
    V = lambda t: k * (1 - np.cos(t)) - 1 - E0
    h = np.pi / steps
    lowest, ends = np.inf, []
    for start, sign in ((0.0, 1), (np.pi, -1)):
        # Near an end at distance x: w = sign * (1/x + V(end) x / 3).
        x = 0.01
        w = 1 / x + V(start) * x / 3
        f = lambda x, w: V(start + sign * x) - w * w
        while w > 0 and x < np.pi - 0.02:
            lowest = min(lowest, 2 * (w * w - V(start + sign * x)))
            a = f(x, w)
            b = f(x + h / 2, w + h * a / 2)
            c = f(x + h / 2, w + h * b / 2)
            d = f(x + h, w + h * c)
            w += h * (a + 2 * b + 2 * c + d) / 6
            x += h
        ends.append(start + sign * x)
    # Both runs stop at the peak of u0, so together they cover the whole line.
    assert abs(ends[0] - ends[1]) < 0.01, ends
    return lowest


print("strength k      gap   far point, unmerged   lowest anywhere, merged")
for k in (1, 2, 5, 10, 100):
    E0, gap, far = solve(k, 80)
    assert np.allclose((E0, gap, far), solve(k, 160)), "not converged"
    low = lowest_merged_curvature(k, E0, 20000)
    assert abs(low - lowest_merged_curvature(k, E0, 40000)) < 0.01
    print(f"{k:10}  {gap:7.2f}  {far:20.2f}  {low:24.2f}")
