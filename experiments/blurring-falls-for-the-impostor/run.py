"""Does the simplest blurring recipe (Migdal-Kadanoff) tell SU(2) from U(1)?

One step doubles the square size in d dimensions. The square's weight f is a
class function on the group, with character coefficients c_r (c_trivial = 1).
  tile : glue 4 small squares into one big one,  c_r -> c_r ** 4
  move : stack 2**(d-2) parallel squares,        f   -> f ** (2 ** (d-2))
Stacking is the uncontrolled shortcut: it is not what the true theory does.

"Stiffness" k = -(log f)''(0) in the angle t, where U(1) is e^{it} and SU(2)
has eigenvalues e^{+-it}. Large k means a fine grid (weak coupling), small k a
coarse one. For the usual Wilson weight exp(B cos t), k = B.
"""
import numpy as np

M = 512                                   # angles
MODES = 200                               # characters kept


class U1:
    name = "U(1)"
    t = 2 * np.pi * np.arange(M) / M
    r = np.arange(MODES)
    mult = np.where(r == 0, 1.0, 2.0)     # n and -n together
    chi = np.cos(np.outer(t, r))
    haar = np.full(M, 1.0 / M)
    chi0, bend = mult, mult * r**2        # value and minus second derivative at 0
    synth = chi * mult

    def smooth(self, k):                  # heat kernel (Villain weight)
        return np.exp(-self.r**2 / (2 * k))


class SU2:
    name = "SU(2)"
    t = np.pi * (np.arange(M) + 0.5) / M
    r = np.arange(1, MODES + 1)           # dimension of the representation
    chi = np.sin(np.outer(t, r)) / np.sin(t)[:, None]
    haar = 2.0 / M * np.sin(t) ** 2
    chi0, bend = r**2.0, r**2.0 * (r**2 - 1) / 3
    synth = chi * r
    chi = chi / r                         # so the coefficients are f-hat / dim

    def smooth(self, k):
        return np.exp(-(self.r**2 - 1.0) / (2 * k))


def coefficients(g, f):
    c = g.chi.T @ (g.haar * f)
    return np.maximum(c / c[0], 0.0)      # true values are never negative


def wilson(g, B):
    return coefficients(g, np.exp(B * (np.cos(g.t) - 1)))


def stiffness(g, c):
    return (g.bend @ c) / (g.chi0 @ c)


def step(g, c, d):
    f = g.synth @ c**4
    return coefficients(g, np.maximum(f / f.max(), 0.0) ** (2 ** (d - 2)))


def fate(g, B, d, most=2000):
    c = wilson(g, B)
    for n in range(most):
        k = stiffness(g, c)
        if k < 0.05:
            return "coarse", n
        if k > 150:
            return "fine", n
        c = step(g, c, d)
    return "still fine", most


def drop(g, k, d=4, settle=3):
    """Loss of stiffness in one doubling, after a few steps to forget the start."""
    c = g.smooth(k)
    for _ in range(settle):
        c = step(g, c, d)
    a = stiffness(g, c)
    return a, a - stiffness(g, step(g, c, d))


if __name__ == "__main__":
    groups = [U1(), SU2()]
    print("1. Where each world ends up")
    for d in (3, 4, 5):
        for g in groups:
            row = [f"B={B}: {fate(g, B, d)}" for B in (0.5, 1, 2, 3, 4, 6, 10, 20)]
            print(f"  d={d} {g.name:6}", "; ".join(row))
    print("2. Four dimensions: stiffness lost per doubling")
    for g in groups:
        for k in (1.5, 2, 3, 4, 5, 6, 8, 10, 15, 20, 30, 40):
            a, x = drop(g, k)
            print(f"  {g.name:6} k={a:8.4f}  drop={x: .3e}")
    print("3. Five dimensions: where the two fates split")
    for g in groups:
        lo, hi = 0.1, 20.0
        for _ in range(30):
            mid = (lo + hi) / 2
            lo, hi = (mid, hi) if fate(g, mid, 5)[0] == "coarse" else (lo, mid)
        print(f"  {g.name:6} B about {lo:.4f}")
