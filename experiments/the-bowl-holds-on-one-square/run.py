"""Numbers behind the proof page "The bowl holds on one square".

One grid square, group SU(2). After merging arrangements that are the same, a state is a
function u(t) on [0, pi] with u(0) = u(pi) = 0, and the lowest state u0 solves

    u'' = (k (1 - cos t) - 1 - E0) u.

The merged curvature is 2 q(t) with q = -(log u0)''.

Part 1 finds the lowest value of 2 q for many strengths k. With w = (log u0)' the equation
reads w' = V - w^2, V = k (1 - cos t) - 1 - E0. We solve it inward from both walls, where w
is known, because that direction is numerically stable. Both runs stop at the peak of u0.

Part 2 checks the formula the proof rests on,

    u0(t)^2 q(t) = u0'(pi)^2 + k * integral from t to pi of sin(s) u0(s)^2 ds,

by computing both sides from the sine series of u0.
"""
import numpy as np


def lowest_state(k, size):
    """E0 and the coefficients of u0 = sum c_m sin(m t)."""
    m = np.arange(1, size + 1)
    off = np.full(size - 1, -k / 2)
    energies, vectors = np.linalg.eigh(np.diag(m**2 - 1.0 + k) + np.diag(off, 1) + np.diag(off, -1))
    return energies[0], vectors[:, 0] * np.sign(vectors[0, 0])


def lowest_curvature(k, E0, steps):
    """Smallest value of 2 q = 2 (w^2 - V) on (0, pi), and where it is."""
    V = lambda t: k * (1 - np.cos(t)) - 1 - E0
    h = np.pi / steps
    best = (np.inf, None)
    ends = []
    for wall, sign, v2 in ((0.0, 1, k / 2), (np.pi, -1, -k / 2)):
        v0 = V(wall)
        x = min(0.01, 0.05 / np.sqrt(abs(v0) + 1))
        # Near a wall at distance x: w = 1/x + v0 x / 3 + (v2 / 5 - v0^2 / 45) x^3.
        w = 1 / x + v0 * x / 3 + (v2 / 5 - v0**2 / 45) * x**3
        f = lambda x, w: V(wall + sign * x) - w * w
        trail = []
        while w > 0 and x < np.pi - 0.02:
            trail.append((wall + sign * x, 2 * (w * w - V(wall + sign * x))))
            a = f(x, w)
            b = f(x + h / 2, w + h * a / 2)
            c = f(x + h / 2, w + h * b / 2)
            d = f(x + h, w + h * c)
            w += h * (a + 2 * b + 2 * c + d) / 6
            x += h
        ends.append(wall + sign * x)
        t, q2 = np.array(trail).T
        i = int(np.argmin(q2))
        low, at = q2[i], t[i]
        if 0 < i < len(q2) - 1:  # fit a parabola through the three lowest points
            y0, y1, y2 = q2[i - 1 : i + 2]
            shift = 0.5 * (y0 - y2) / (y0 - 2 * y1 + y2)
            low, at = y1 - 0.25 * (y0 - y2) * shift, t[i] + shift * (t[i + 1] - t[i])
        if low < best[0]:
            best = (low, at)
    assert abs(ends[0] - ends[1]) < 0.01, ends  # the two runs meet at the peak of u0
    return best


print("Part 1. Lowest merged curvature on one square")
print("strength k          E0   lowest curvature   minus 2     at t")
for k in (0.1, 0.5, 1, 2, 5, 10, 30, 100, 300, 1000):
    size = int(40 + 6 * np.sqrt(k))
    E0, _ = lowest_state(k, size)
    assert abs(E0 - lowest_state(k, 2 * size)[0]) < 1e-9, "not converged"
    low, at = lowest_curvature(k, E0, 40000)
    low2, _ = lowest_curvature(k, E0, 80000)
    assert abs(low - low2) < 2e-10 * max(1, k), (low, low2)
    assert low > 2, "the curvature dropped below 2"
    print(f"{k:10}  {E0:10.6f}  {low:17.6f}  {low - 2:8.1e}  {at:7.3f}")

print()
print("Part 2. The formula behind the proof, at strength 5")
k = 5.0
E0, c = lowest_state(k, 80)
m = np.arange(1, 81)
t = np.linspace(0, np.pi, 20001)
u = np.sin(np.outer(t, m)) @ c
du = np.cos(np.outer(t, m)) @ (c * m)
ddu = -np.sin(np.outer(t, m)) @ (c * m * m)
left = du**2 - u * ddu                       # this is u0^2 q
g = np.sin(t) * u**2
tail = np.concatenate([[0], np.cumsum((g[1:] + g[:-1]) / 2 * (t[1] - t[0]))])
right = du[-1] ** 2 + k * (tail[-1] - tail)  # u0'(pi)^2 + k * integral from t to pi
print(f"largest difference between the two sides: {np.abs(left - right).max():.1e}")
print(f"the left side never increases: {bool(np.all(np.diff(left) <= 1e-12))}")
print(f"its smallest value {left.min():.6f} is at the far wall, where it equals u0'(pi)^2 = {du[-1]**2:.6f}")
