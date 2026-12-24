"""Numbers behind the experiment page "Bowl on two squares".

Two grid squares, group SU(2), with every arrangement that is the same up to symmetry merged
into one. The merged space has three coordinates: t1 and t2 (how far each square is turned,
from 0 to pi) and c (the cosine of the angle between the two turning axes).

twosq.py finds the lowest state. curvature.py turns it into the curvature of the merged
landscape: Ricci plus the Hessian of minus the log of the weight. This script prints

  1. three checks of the solver against answers found in other ways,
  2. the gap and the lowest merged curvature for a range of strengths k, for both layouts,
  3. the strength at which the lowest curvature crosses zero,
  4. for the shared corner, the same curvature from the exact lowest state.

The search for the lowest curvature is a grid over the whole box, then nine rounds of zooming
in on the best cell. It stops a thousandth short of the walls, where the formulas divide by
zero, and it skips points where the lowest state is under one part in ten billion of its peak,
where rounding errors swamp it. A search can miss a lower point, so every "lowest" here is an
upper bound for the true lowest.
"""
import numpy as np
from scipy.optimize import brentq

from curvature import Geometry, log_derivs
from one_square import energy_and_peak, product_state
from twosq import TwoSquares

SIZE = 22                                   # the basis holds turns up to SIZE on each square
STRENGTHS = (0.5, 1, 2, 3, 4, 5, 6, 8, 10, 20, 30)
LAYOUTS = (("shared corner", 0.0), ("shared edge", 1.0))
LOW, HIGH = np.array([1e-3, 1e-3, -0.99999]), np.array([np.pi - 1e-3, np.pi - 1e-3, 0.99999])


def grid(n=40, ng=22):
    """Points with t1 >= t2 (the two squares can be swapped), plus two sheets next to c = 1 and c = -1."""
    t = (np.arange(n) + 0.5) * np.pi / n
    angle = (np.arange(ng) + 0.5) * np.pi / ng
    c = np.concatenate([np.cos(angle), [0.9999, -0.9999]])
    weight_c = np.concatenate([np.sin(angle), [0, 0]])
    i, j, l = (index.ravel() for index in np.meshgrid(np.arange(n), np.arange(n), np.arange(len(c)), indexing="ij"))
    keep = i >= j
    points = np.column_stack([t[i[keep]], t[j[keep]], c[l[keep]]])
    return points, weight_c[l[keep]] * np.where(i[keep] > j[keep], 2.0, 1.0)


def pick(low, points):
    """Index of the lowest value. Among equal lowest values, the same one on every computer."""
    ties = np.flatnonzero(low <= low.min() + 1e-6)
    return ties[np.lexsort((points[ties, 1], points[ties, 0], points[ties, 2]))[-1]]


class Landscape:
    """The lowest state at strength k, and the curvature it gives the merged space."""

    def __init__(self, squares, geometry, k):
        self.squares, self.geometry = squares, geometry
        energies, states = squares.lowest(k)
        self.energy, self.gap = energies[0], energies[1] - energies[0]
        self.blocks = squares.coeff_blocks(states[:, 0])

    def curvature(self, points, tensors=None):
        """Lowest curvature at each point, and the value of the lowest state there."""
        values = self.squares.evaluate(self.blocks, points[:, 0], points[:, 1], points[:, 2])
        return self.geometry.bakry_emery(points, *log_derivs(values), tensors)[0], values[""]

    def lowest_curvature(self, points, weight, tensors):
        """(lowest found, where, lowest away from the walls, weight of the dent, state at the dent / its peak).

        tensors is the geometry at the grid points, which is the same for every strength."""
        low, state = self.curvature(points, tensors)
        peak = state.max()
        low = np.where(state > 1e-10 * peak, low, np.inf)
        inside = (points[:, 1] > 0.2) & (points[:, 0] < np.pi - 0.2) & (np.abs(points[:, 2]) < 0.9)
        measure = weight * (np.sin(points[:, 0]) * np.sin(points[:, 1]) * state) ** 2
        dent = measure[low < 0].sum() / measure.sum()
        best = pick(low, points)
        value, where, at_dent = low[best], points[best], state[best]
        cell = np.array([np.pi / 40, np.pi / 40, 0.07])
        steps = np.array(np.meshgrid(*[np.linspace(-1, 1, 7)] * 3, indexing="ij")).reshape(3, -1).T
        for _ in range(9):                  # three times finer each round
            trial = np.unique(np.clip(where + steps * cell, LOW, HIGH), axis=0)
            low_trial, state_trial = self.curvature(trial)
            low_trial = np.where(state_trial > 1e-10 * peak, low_trial, np.inf)
            i = pick(low_trial, trial)
            if low_trial[i] < value - 1e-6:
                value, where, at_dent = low_trial[i], trial[i], state_trial[i]
            cell = cell / 3
        return value, where, low[inside].min(), dent, at_dent / peak


print("Check 1. Shared edge at strength 0 against the exact energy levels")
squares = TwoSquares(6, 1.0)
found = np.sort(np.linalg.eigvalsh(squares.K.toarray()))
exact = []
for n1 in range(7):
    for n2 in range(7):
        j1, j2 = n1 / 2, n2 / 2
        for l in np.arange(abs(j1 - j2), j1 + j2 + 0.5):
            exact.append(3 * j1 * (j1 + 1) + 3 * j2 * (j2 + 1) + l * (l + 1))
print(f"largest difference over {len(found)} levels: {np.abs(found - np.sort(exact)).max():.1e}")
print("lowest levels:", " ".join(f"{level:.1f}" for level in found[:8]))

print()
print("Check 2. Shared corner against twice the energy of one square alone")
corner = TwoSquares(SIZE, 0.0)
for k in (1, 5, 10, 30):
    print(f"strength {k:2}: two squares {corner.lowest(k)[0][0]:.7f}   twice one square {2 * energy_and_peak(k)[0]:.7f}")

print()
print("Check 3. Shared edge with a smaller and a larger basis")
points, weight = grid()
geometries = {name: Geometry(coupling) for name, coupling in LAYOUTS}
tensors = {name: geometries[name].tensors(points) for name, _ in LAYOUTS}
for size in (18, 26):
    squares = TwoSquares(size, 1.0)
    for k in (10, 30):
        land = Landscape(squares, geometries["shared edge"], k)
        low = land.lowest_curvature(points, weight, tensors["shared edge"])[0]
        print(f"basis {size}, strength {k}: energy {land.energy:.6f}  gap {land.gap:.6f}  lowest curvature {low:.3f}")

print()
print("The landscape with the squares switched off (strength 0, lowest state flat)")
flat = np.zeros((len(points), 3)), np.zeros((len(points), 3, 3))
for name, _ in LAYOUTS:
    print(f"{name}: lowest curvature on the grid {geometries[name].bakry_emery(points, *flat, tensors[name])[0].min():.3f}")

corner_rows = []
for name, coupling in LAYOUTS:
    squares = corner if coupling == 0 else TwoSquares(SIZE, coupling)
    print()
    print(f"Two squares, {name}")
    print("strength k      gap   lowest curvature   at (t1, t2, c)     away from walls   weight of dent   state there / peak")
    lowest = lambda k: Landscape(squares, geometries[name], k).lowest_curvature(points, weight, tensors[name])
    signs = []
    for k in STRENGTHS:
        land = Landscape(squares, geometries[name], k)
        low, where, inner, dent, ratio = land.lowest_curvature(points, weight, tensors[name])
        signs.append(low > 0)
        print(f"{k:10}  {land.gap:7.3f}  {low:17.3f}   ({where[0]:.1f}, {where[1]:.1f}, {where[2]:4.1f})  {inner:19.3f}  {dent:15.0e}  {ratio:19.0e}")
        if coupling == 0:
            corner_rows.append((k, low, where, land.energy))
    last = signs.index(False) - 1           # the last strength in the table without a dent
    crossing = brentq(lambda k: lowest(k)[0], STRENGTHS[last], STRENGTHS[last + 1], xtol=2e-3)
    print(f"the lowest curvature crosses zero at strength {crossing:.2f}")

print()
print("Check 4. Shared corner: the same point with the exact lowest state, a product of two one-square states")
print("strength k   from the solver   from the exact state   one square alone, far point, not merged")
for k, low, where, energy in corner_rows:
    exact = geometries["shared corner"].bakry_emery(where[None], *product_state(k, where[None]))[0][0]
    print(f"{k:10}  {low:16.3f}  {exact:21.3f}  {2 - (2 / 3) * (2 * k - energy / 2):39.3f}")
