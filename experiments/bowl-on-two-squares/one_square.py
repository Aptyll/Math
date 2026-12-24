"""One square alone: its lowest energy, and the slope and bend of the log of its lowest state.

After merging, the lowest state of one square is a function u0(t) on [0, pi] with
u0'' = (k (1 - cos t) - 1 - E0) u0 and u0 = 0 at both walls. Far from its peak u0 is too small
for a sum of sines in ordinary precision. So slope_and_bend follows w = u0'/u0 inward from the
nearer wall instead, a direction in which errors shrink.
"""
import math

import numpy as np


def energy_and_peak(k):
    """Lowest energy E0, and the place where u0 is largest."""
    size = int(40 + 6 * np.sqrt(k))
    m = np.arange(1, size + 1)
    off = np.full(size - 1, -k / 2)
    energies, vectors = np.linalg.eigh(np.diag(m**2 - 1.0 + k) + np.diag(off, 1) + np.diag(off, -1))
    t = np.linspace(0, np.pi, 4001)
    return energies[0], t[np.argmax(np.abs(np.sin(np.outer(t, m)) @ vectors[:, 0]))]


def slope_and_bend(k, t, steps=20000):
    """(log u0)' and -(log u0)'' at the point t."""
    E0, peak = energy_and_peak(k)
    wall, sign, v2 = (0.0, 1, k / 2) if t < peak else (math.pi, -1, -k / 2)
    V = lambda x: k * (1 - math.cos(wall + sign * x)) - 1 - E0
    v0 = V(0.0)
    # Near a wall at distance x: w = 1/x + v0 x / 3 + (v2 / 5 - v0^2 / 45) x^3.
    series = lambda x: 1 / x + v0 * x / 3 + (v2 / 5 - v0**2 / 45) * x**3
    target = abs(t - wall)
    x = min(target, 0.01, 0.05 / math.sqrt(abs(v0) + 1))
    w = series(x)
    h = (target - x) / steps
    f = lambda x, w: V(x) - w * w
    for _ in range(steps if h > 0 else 0):
        a = f(x, w)
        b = f(x + h / 2, w + h * a / 2)
        c = f(x + h / 2, w + h * b / 2)
        d = f(x + h, w + h * c)
        w += h * (a + 2 * b + 2 * c + d) / 6
        x += h
    return sign * w, w * w - V(target)


def product_state(k, points):
    """First and second derivatives of log psi0 for two squares that do not talk to each other.

    psi0 = u0(t1) u0(t2) / (sin t1 sin t2) at points (t1, t2, c). It does not depend on c.
    """
    first, second = np.zeros((len(points), 3)), np.zeros((len(points), 3, 3))
    for row, point in enumerate(points):
        for i in (0, 1):
            w, q = slope_and_bend(k, point[i])
            first[row, i] = w - 1 / math.tan(point[i])
            second[row, i, i] = -q + 1 / math.sin(point[i]) ** 2
    return first, second
