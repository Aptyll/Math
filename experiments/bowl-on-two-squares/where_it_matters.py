"""A repair that was started: ask for a bowl only where the lowest state lives.

One square, group SU(2), before merging, so the space is the whole 3-sphere and no symmetry
is used up. The curvature there is 2 + Hess(-2 log psi0). At a point turned by t it has one
value along the turn and another across it. rho(t) is the lower of the two.

A guess of ours, not checked against a source: the gap over all states is at least

    E0(H + rho) - E0(H),

the amount by which the lowest energy rises when rho is added to the energy as a potential.
A dent then costs only as much as the lowest state visits it. The table compares this bound
with the true gap.

The last columns ask what happens with many squares that do not talk to each other. The
curvature of the whole is then the lowest rho among the squares, and the bound is at most the
average of that lowest value over the lowest state. We print the number of squares at which
this average turns negative, which makes the bound useless.
"""
import numpy as np
import scipy.sparse as sps
import scipy.sparse.linalg as spla

from one_square import energy_and_peak

NODES = 4000                                # t = (i + 1/2) pi / NODES
FINE = 10                                   # the slope is followed with a step FINE times smaller


def profile(k):
    """t, u0^2 (not normalized), w = (log u0)' and q = -(log u0)'' at the nodes."""
    E0, peak = energy_and_peak(k)
    h = np.pi / (NODES * FINE)
    t = (np.arange(NODES) + 0.5) * np.pi / NODES
    w = np.empty(NODES)
    for wall, sign, v2 in ((0.0, 1, k / 2), (np.pi, -1, -k / 2)):
        V = lambda x: k * (1 - np.cos(wall + sign * x)) - 1 - E0
        v0 = V(0.0)
        series = lambda x: 1 / x + v0 * x / 3 + (v2 / 5 - v0**2 / 45) * x**3
        f = lambda x, y: V(x) - y * y
        start = max(1, int(min(0.01, 0.05 / np.sqrt(abs(v0) + 1)) / h))
        step, y = start, series(start * h)
        nodes = np.arange(NODES) if sign == 1 else np.arange(NODES)[::-1]
        for node, x_steps in zip(nodes, FINE * np.arange(NODES) + FINE // 2):   # this node is x_steps fine steps from the wall
            if (t[node] - peak) * sign > 0:
                break
            if x_steps <= start:
                w[node] = sign * series(x_steps * h)
                continue
            while step < x_steps:
                x = step * h
                a = f(x, y)
                b = f(x + h / 2, y + h * a / 2)
                c = f(x + h / 2, y + h * b / 2)
                d = f(x + h, y + h * c)
                y += h * (a + 2 * b + 2 * c + d) / 6
                step += 1
            w[node] = sign * y
    q = w * w - (k * (1 - np.cos(t)) - 1 - E0)
    log_u = np.cumsum(w) * (t[1] - t[0])
    return E0, t, np.exp(2 * (log_u - log_u.max())), w, q


def lowest_in_sector(k, spin, size=120):
    """Lowest two energies of one square among states that turn with the given spin under the symmetry."""
    n = np.arange(spin, size + 1)
    j = np.arange(1, size - spin + 1)
    lam = spin + 1
    beta = 0.5 * np.sqrt(j * (j + 2 * lam - 1) / ((j + lam) * (j + lam - 1)))
    return np.linalg.eigvalsh(np.diag(n * (n + 2.0) + k) - k * (np.diag(beta, 1) + np.diag(beta, -1)))[:2]


def lowest_energy(t, potential):
    """Lowest energy of -u'' + potential u with u = 0 at both walls, on the grid of nodes."""
    h = t[1] - t[0]
    main = 2 / h**2 + potential
    main[0] += 1 / h**2                     # the walls are half a cell away
    main[-1] += 1 / h**2
    side = -np.ones(len(t) - 1) / h**2
    return spla.eigsh(sps.diags([main, side, side], [0, 1, -1]).tocsc(), k=1, sigma=potential.min() - 1)[0][0]


def average_of_lowest(rho, chance, squares):
    """Average over the lowest state of the lowest rho among this many independent squares."""
    order = np.argsort(rho)
    below = np.minimum(np.cumsum(chance[order]), 1 - 1e-16)        # chance that one square sits at or below this rho
    none_below = np.exp(squares * np.log1p(-below))
    none_below[-1] = 0
    return (rho[order] * (np.concatenate([[1.0], none_below[:-1]]) - none_below)).sum()


print("One square before merging: the true gap against the bound E0(H + rho) - E0(H)")
print("strength k   gap, merged states   gap, all states   lowest curvature   bound   chance of a dent   squares until useless")
for k in (0.5, 1, 2, 3, 5, 10, 20, 50, 100):
    E0, t, u2, w, q = profile(k)
    s, c = np.sin(t), np.cos(t)
    along = 2 - 2 * (-q + 1 / s**2)         # log psi0 = log u0 - log sin t
    across = 2 - 2 * (c / s) * (w - c / s)
    rho = np.minimum(along, across)
    V = k * (1 - c) - 1
    plain = lowest_energy(t, V)
    assert abs(plain - E0) < 2e-5, (plain, E0)                    # the grid reproduces the lowest energy
    bound = lowest_energy(t, V + rho) - plain
    gap_merged = lowest_in_sector(k, 0)[1] - E0
    gap_all = min(gap_merged, lowest_in_sector(k, 1)[0] - E0)
    assert bound < gap_all
    chance = u2 / u2.sum()
    useless = next((f"{10**e:.0e}" for e in np.arange(0, 60.01, 0.25) if average_of_lowest(rho, chance, 10**e) < 0), "never")
    print(f"{k:10}  {gap_merged:19.3f}  {gap_all:16.3f}  {rho.min():17.3f}  {bound:6.3f}  {chance[rho < 0].sum():17.0e}  {useless:>22}")
