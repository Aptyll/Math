"""Two more ways to compute the merged curvature, to catch mistakes in curvature.py.

Part 1, shared corner only. With angle g between the turning axes (c = cos g) the merged space is a
warped product: metric dt1^2 + dt2^2 + h^2 dg^2 with h = a b / sqrt(a^2 + b^2), a = sin t1,
b = sin t2, and weight sin(g) sqrt(a^2 + b^2) / (a b) u0(t1)^2 u0(t2)^2 against its volume. Warped
products have textbook curvature formulas, written out below by hand. They are compared with
curvature.py, which works from the inverse metric in the coordinates (t1, t2, c).

Part 2, both layouts. In the coordinates x = (p1, p2, d) = (cos t1, cos t2, sin t1 sin t2 cos g)
the merged kinetic operator has polynomial coefficients. The curvature in the direction xi is

    BE(xi, xi) = lowest value of Gamma_2(u, u) over functions u with du = xi at the point,
    Gamma_2(u, u) = (1/2) L Gamma(u, u) - Gamma(u, L u),   Gamma(u, v) = g^{ij} u_i v_j,
    L = g^{ij} d_i d_j + (d_j g^{ij} + 2 g^{ij} d_j log psi0) d_i.

This uses no Christoffel symbols and no Ricci tensor. Derivatives of log psi0 are finite
differences here, exact series in curvature.py.

Both parts share the solver (twosq.py) or the one-square state (one_square.py) with run.py.
They test the geometry, not the lowest state.
"""
import numpy as np
import sympy as sp

from curvature import Geometry, log_derivs
from one_square import product_state, slope_and_bend
from twosq import TwoSquares

# Part 1 ---------------------------------------------------------------------------------------

t1, t2 = sp.symbols("t1 t2", positive=True)
a, b = sp.sin(t1), sp.sin(t2)
h = a * b / sp.sqrt(a**2 + b**2)
f_geo = -sp.Rational(1, 2) * sp.log(a**2 + b**2) + sp.log(a) + sp.log(b)   # the part of f without g and u0
pieces = dict(h=h, h1=sp.diff(h, t1), h2=sp.diff(h, t2), h11=sp.diff(h, t1, 2), h22=sp.diff(h, t2, 2),
              h12=sp.diff(h, t1, t2), f1=sp.diff(f_geo, t1), f2=sp.diff(f_geo, t2),
              f11=sp.diff(f_geo, t1, 2), f22=sp.diff(f_geo, t2, 2), f12=sp.diff(f_geo, t1, t2))
pieces = {name: sp.lambdify((t1, t2), sp.simplify(expr), "numpy") for name, expr in pieces.items()}


def warped_product(k, points):
    """Curvature eigenvalues at points (t1, t2, g), in the frame (d/dt1, d/dt2, (1/h) d/dg)."""
    T1, T2, g = points.T
    w1, q1 = np.array([slope_and_bend(k, t) for t in T1]).T
    w2, q2 = np.array([slope_and_bend(k, t) for t in T2]).T
    v = {name: f(T1, T2) for name, f in pieces.items()}
    f1, f2 = v["f1"] - 2 * w1, v["f2"] - 2 * w2
    M = np.empty((len(points), 3, 3))
    M[:, 0, 0] = -v["h11"] / v["h"] + v["f11"] + 2 * q1
    M[:, 1, 1] = -v["h22"] / v["h"] + v["f22"] + 2 * q2
    M[:, 0, 1] = M[:, 1, 0] = -v["h12"] / v["h"] + v["f12"]
    M[:, 2, 2] = -(v["h11"] + v["h22"]) / v["h"] + 1 / (v["h"] * np.sin(g)) ** 2 + (v["h1"] * f1 + v["h2"] * f2) / v["h"]
    M[:, 0, 2] = M[:, 2, 0] = v["h1"] / np.tan(g) / v["h"] ** 2
    M[:, 1, 2] = M[:, 2, 1] = v["h2"] / np.tan(g) / v["h"] ** 2
    return np.linalg.eigvalsh(M)


print("Part 1. Shared corner: warped-product formulas against curvature.py, at 8 points")
rng = np.random.default_rng(1)
points = np.column_stack([rng.uniform(0.2, 3.0, 8), rng.uniform(0.2, 3.0, 8), rng.uniform(0.2, 2.9, 8)])
points[0] = [3.13, 1.58, 1.56]              # next to the far point of the first square
in_c = np.column_stack([points[:, 0], points[:, 1], np.cos(points[:, 2])])
corner = Geometry(0)
for k in (1, 10, 30):
    by_hand = warped_product(k, points)
    generic = corner.bakry_emery(in_c, *product_state(k, in_c))[1]
    print(f"strength {k:2}: largest difference {np.abs(by_hand - generic).max():.1e}   lowest curvature next to the far point {by_hand[0, 0]:.4f} and {generic[0, 0]:.4f}")

# Part 2 ---------------------------------------------------------------------------------------

p1, p2, d = X = sp.symbols("p1 p2 d", real=True)


def inverse_metric(coupling):
    D3 = (1 - p1**2) * (1 - p2**2) - d**2
    G0 = sp.Matrix([[1 - p1**2, 0, -p1 * d], [0, 1 - p2**2, -p2 * d], [-p1 * d, -p2 * d, (1 - p1**2) + (1 - p2**2) - 2 * d**2]])
    Ct = sp.Matrix([[0, d / 2, -p2 * (1 - p1**2) / 2], [d / 2, 0, -p1 * (1 - p2**2) / 2],
                    [-p2 * (1 - p1**2) / 2, -p1 * (1 - p2**2) / 2, p1 * p2 * d + D3]])
    return G0 - sp.Rational(1, 2) * sp.nsimplify(coupling) * Ct


def gamma_2(coupling, x0, dphi, ddphi):
    """Curvature eigenvalues at x0, given the first and second x-derivatives of phi = log psi0 there."""
    G = inverse_metric(coupling)
    drift = [sum(sp.diff(G[i, j], X[j]) for j in range(3)) for i in range(3)]   # the merged measure is dp1 dp2 dd
    xi, hs, cs = sp.symbols("xi0:3"), sp.symbols("h0:6"), sp.symbols("c0:10")
    pairs = [(0, 0), (0, 1), (0, 2), (1, 1), (1, 2), (2, 2)]
    H = sp.zeros(3, 3)
    for symbol, (i, j) in zip(hs, pairs):
        H[i, j] = H[j, i] = symbol
    dx = [X[i] - x0[i] for i in range(3)]
    triples = [(i, j, l) for i in range(3) for j in range(i, 3) for l in range(j, 3)]
    u = (sum(xi[i] * dx[i] for i in range(3)) + sp.Rational(1, 2) * sum(H[i, j] * dx[i] * dx[j] for i in range(3) for j in range(3))
         + sum(symbol * dx[i] * dx[j] * dx[l] for symbol, (i, j, l) in zip(cs, triples)))
    phi = sum(dphi[i] * dx[i] for i in range(3)) + sp.Rational(1, 2) * sum(ddphi[i][j] * dx[i] * dx[j] for i in range(3) for j in range(3))
    B = [drift[i] + 2 * sum(G[i, j] * sp.diff(phi, X[j]) for j in range(3)) for i in range(3)]
    L = lambda f: sum(G[i, j] * sp.diff(f, X[i], X[j]) for i in range(3) for j in range(3)) + sum(B[i] * sp.diff(f, X[i]) for i in range(3))
    Gamma = lambda f, g: sum(G[i, j] * sp.diff(f, X[i]) * sp.diff(g, X[j]) for i in range(3) for j in range(3))
    G2 = sp.expand((sp.Rational(1, 2) * L(Gamma(u, u)) - Gamma(u, L(u))).subs({X[i]: x0[i] for i in range(3)}))
    ones = {symbol: 1 for symbol in (*xi, *hs, *cs)}
    assert all(abs(sp.diff(G2, symbol).subs(ones)) < 1e-9 for symbol in cs), "third derivatives of u should cancel"
    half = lambda rows, cols: np.array([[float(sp.diff(G2, r, c)) / 2 for c in cols] for r in rows])
    Q, M, K = half(hs, hs), half(hs, xi), half(xi, xi)
    BE = K - M.T @ np.linalg.solve(Q, M)    # the lowest value over the second derivatives of u
    g0 = np.array(G.subs({X[i]: x0[i] for i in range(3)}), dtype=float)
    w, V = np.linalg.eigh(g0)
    root = V @ np.diag(1 / np.sqrt(w)) @ V.T
    return np.linalg.eigvalsh(root @ BE @ root)


def finite_differences(f, x0, h=2e-4):
    grad, hess, f0, E = np.zeros(3), np.zeros((3, 3)), f(x0), np.eye(3) * h
    for i in range(3):
        up, down = f(x0 + E[i]), f(x0 - E[i])
        grad[i], hess[i, i] = (up - down) / (2 * h), (up - 2 * f0 + down) / h**2
        for j in range(i + 1, 3):
            hess[i, j] = hess[j, i] = (f(x0 + E[i] + E[j]) - f(x0 + E[i] - E[j]) - f(x0 - E[i] + E[j]) + f(x0 - E[i] - E[j])) / (4 * h * h)
    return grad, hess


print()
print("Part 2. Both layouts at strength 10: the Gamma_2 formula against curvature.py, at 5 points")
points = np.array([[2.937, 1.648, 0.95], [2.937, 1.648, 0.5], [1.2, 2.0, -0.3], [3.0, 1.5, 0.0], [0.6, 0.9, 0.7]])
exact = lambda number: sp.Float(number, 30)
worst = 0.0
for name, coupling in (("shared corner", 0.0), ("shared edge", 1.0)):
    squares, geometry = TwoSquares(22, coupling), Geometry(coupling)
    blocks = squares.coeff_blocks(squares.lowest(10)[1][:, 0])

    def log_state(x):
        s1, s2 = np.sqrt(1 - x[0] ** 2), np.sqrt(1 - x[1] ** 2)
        return np.log(squares.evaluate(blocks, np.arccos(x[0]), np.arccos(x[1]), x[2] / (s1 * s2))[""][0])

    ricci_route = geometry.bakry_emery(points, *log_derivs(squares.evaluate(blocks, *points.T)))[1]
    for point, first in zip(points, ricci_route):
        x0 = np.array([np.cos(point[0]), np.cos(point[1]), np.sin(point[0]) * np.sin(point[1]) * point[2]])
        grad, hess = finite_differences(log_state, x0)
        second = gamma_2(coupling, [exact(v) for v in x0], [exact(v) for v in grad], [[exact(v) for v in row] for row in hess])
        worst = max(worst, np.abs(first - second).max())
        print(f"{name} at (t1, t2, c) = ({point[0]}, {point[1]}, {point[2]}): lowest curvature {first[0]:.4f} and {second[0]:.4f}")
assert worst < 2e-6, worst                  # the finite differences are good to about six decimals
print("largest difference over all points and all three directions: under 2e-06")
