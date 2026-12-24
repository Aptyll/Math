"""Checks the numbers quoted on the page "Links that barely listen forget fast".

A "system" is a small grid of sites. Each site holds one of q values, and every
arrangement has a probability rho. Because the systems are tiny, every quantity
in the theorem can be computed exactly, by listing all arrangements. Nothing is
sampled except the systems and the test functions themselves.

    python3 run.py        about ten seconds
"""
import itertools
import math
import sys

import numpy as np

SEED = 1


def at_most_one(name, ratio):
    """Stops with an error if a ratio the theorem bounds by 1 comes out above 1."""
    if ratio > 1 + 1e-9:
        sys.exit(f"BROKEN: {name} is {ratio:.12f}, above 1")


def influence(rho):
    """C[i, j]: the most that changing site j alone can move the odds at site i.

    "Move the odds" is total variation distance: the largest change in the
    probability of any event. It is a number between 0 and 1.
    """
    n, q = rho.ndim, rho.shape[0]
    C = np.zeros((n, n))
    for i in range(n):
        law_i = np.moveaxis(rho / rho.sum(axis=i, keepdims=True), i, -1)
        others = [k for k in range(n) if k != i]
        for position, j in enumerate(others):
            by_j = np.moveaxis(law_i, position, 0)
            C[i, j] = max(
                0.5 * np.abs(by_j[a] - by_j[b]).sum(axis=-1).max()
                for a, b in itertools.combinations(range(q), 2)
            )
    return C


def mixed_swing(S):
    """Delta[i, j]: the largest value of |S(a,b) - S(a',b) - S(a,b') + S(a',b')|."""
    n, q = S.ndim, S.shape[0]
    Delta = np.zeros((n, n))
    pairs = list(itertools.combinations(range(q), 2))
    for i, j in itertools.permutations(range(n), 2):
        T = np.moveaxis(S, (i, j), (0, 1))
        Delta[i, j] = max(
            np.abs(T[a, b] - T[a2, b] - T[a, b2] + T[a2, b2]).max()
            for a, a2 in pairs
            for b, b2 in pairs
        )
    return Delta


def swing(f):
    """delta_i(f): the most f can change when only site i changes."""
    return np.array([(f.max(axis=i) - f.min(axis=i)).max() for i in range(f.ndim)])


def covariance(rho, f, g):
    return (rho * f * g).sum() - (rho * f).sum() * (rho * g).sum()


def random_dense(rng, n, q, strength):
    """Every site talks to every other site."""
    S = rng.normal(size=(q,) * n) * strength
    rho = np.exp(-S)
    return S, rho / rho.sum()


def random_chain(rng, n, q, strength):
    """Sites in a row. Each one talks only to its two neighbors."""
    S = np.zeros((q,) * n)
    for k in range(n - 1):
        table = rng.normal(size=(q, q)) * strength
        shape = [1] * n
        shape[k], shape[k + 1] = q, q
        S = S + table.reshape(shape)
    rho = np.exp(-S)
    return S, rho / rho.sum()


def only_site(f, i):
    """Average f over every site except i, so that it depends on site i alone."""
    axes = tuple(k for k in range(f.ndim) if k != i)
    return f.mean(axis=axes, keepdims=True) + 0 * f


def main():
    rng = np.random.default_rng(SEED)

    # 1. The covariance bound, on systems where every site talks to every other.
    systems = passed = 0
    worst_cov = worst_tanh = largest_alpha = 0.0
    for n, q in [(3, 2), (4, 2), (3, 3), (5, 2), (4, 3)]:
        for strength in [0.05, 0.1, 0.15, 0.2, 0.3, 0.4]:
            for _ in range(20):
                S, rho = random_dense(rng, n, q, strength)
                C, Delta = influence(rho), mixed_swing(S)
                off = ~np.eye(n, dtype=bool)
                worst_tanh = max(worst_tanh, (C[off] / np.tanh(Delta[off] / 4)).max())
                systems += 1
                alpha = C.sum(axis=1).max()
                if alpha >= 1:
                    continue
                passed += 1
                largest_alpha = max(largest_alpha, alpha)
                D = np.linalg.inv(np.eye(n) - C)
                for _ in range(50):
                    f, g = rng.normal(size=rho.shape), rng.normal(size=rho.shape)
                    if rng.random() < 0.5:
                        f, g = only_site(f, 0), only_site(g, n - 1)
                    bound = 0.25 * swing(f) @ D @ swing(g)
                    worst_cov = max(worst_cov, abs(covariance(rho, f, g)) / bound)
    print("1. Covariance bound, every site talks to every other")
    print(f"   systems drawn: {systems}")
    print(f"   systems that meet the condition (alpha < 1): {passed}")
    print(f"   largest alpha among them: {largest_alpha:.3f}")
    print(f"   worst |covariance| / bound: {worst_cov:.3f}   (the theorem says at most 1)")
    print(f"   would the bound break with 1/8 in place of 1/4? {'yes' if worst_cov > 0.5 else 'no'}")
    print(f"   worst influence / tanh(mixed swing / 4): {worst_tanh:.3f}   (the theorem says at most 1)")
    at_most_one("covariance / bound", worst_cov)
    at_most_one("influence / tanh", worst_tanh)

    # 2. Fading with distance, on rows of six sites.
    kappa = 0.5
    n = 6
    distance = np.abs(np.subtract.outer(np.arange(n), np.arange(n)))
    chains = chains_passed = 0
    worst_far = worst_D = worst_rows = 0.0
    for q in [2, 3]:
        for strength in [0.1, 0.2, 0.3, 0.4, 0.5]:
            for _ in range(20):
                S, rho = random_chain(rng, n, q, strength)
                C = influence(rho)
                chains += 1
                alpha_kappa = (np.exp(kappa * distance) * C).sum(axis=1).max()
                if alpha_kappa >= 1:
                    continue
                chains_passed += 1
                D = np.linalg.inv(np.eye(n) - C)
                weighted = np.exp(kappa * distance) * D
                worst_D = max(worst_D, (weighted * (1 - alpha_kappa)).max())
                worst_rows = max(worst_rows, (weighted.sum(axis=1) * (1 - alpha_kappa)).max())
                for _ in range(50):
                    f = only_site(rng.normal(size=rho.shape), 0)
                    g = only_site(rng.normal(size=rho.shape), n - 1)
                    bound = swing(f)[0] * swing(g)[n - 1] * math.exp(-kappa * (n - 1)) / (4 * (1 - alpha_kappa))
                    worst_far = max(worst_far, abs(covariance(rho, f, g)) / bound)
    print("2. Fading with distance, rows of six sites, kappa = 0.5")
    print(f"   rows drawn: {chains}")
    print(f"   rows that meet the weighted condition (alpha_kappa < 1): {chains_passed}")
    print(f"   worst D[i, j] / (exp(-kappa d) / (1 - alpha_kappa)): {worst_D:.3f}   (at most 1)")
    print(f"   worst weighted row sum of D times (1 - alpha_kappa): {worst_rows:.3f}   (at most 1)")
    print(f"   worst end-to-end |covariance| / bound: {worst_far:.4f}   (at most 1)")
    at_most_one("D against its bound", worst_D)
    at_most_one("weighted row sum of D", worst_rows)
    at_most_one("end-to-end covariance / bound", worst_far)

    # 3. The two bounds on tilting one probability law by a positive function.
    worst_b1 = worst_b2 = 0.0
    for _ in range(20000):
        k = int(rng.integers(2, 7))
        P = rng.dirichlet(np.ones(k))
        g = np.exp(rng.normal(size=k) * rng.uniform(0.1, 3))
        Q = g * P / (g * P).sum()
        tv = 0.5 * np.abs(P - Q).sum()
        worst_b1 = max(worst_b1, tv / ((g.max() - g.min()) / (4 * (g * P).sum())))
        worst_b2 = max(worst_b2, tv / math.tanh(math.log(g.max() / g.min()) / 4))
    r = 7.0
    p = 1 / (math.sqrt(r) + 1)
    extreme = p * (1 - p) * (r - 1) / (p * r + 1 - p) / math.tanh(math.log(r) / 4)
    print("3. Tilting one law, 20000 random cases")
    print(f"   worst distance / (swing of g / (4 mean of g)): {worst_b1:.3f}   (at most 1)")
    print(f"   worst distance / tanh(swing of log g / 4): {worst_b2:.3f}   (at most 1)")
    print(f"   the case built to reach the tanh bound: {extreme:.6f}   (exactly 1)")
    at_most_one("tilt distance / first bound", worst_b1)
    at_most_one("tilt distance / tanh bound", worst_b2)

    # 4. The plain Wilson rule, in four dimensions.
    print("4. Plain Wilson rule in four dimensions, 18 neighbors per link")
    print(f"   18 tanh(beta) < 1 means beta < {math.atanh(1 / 18):.4f}")
    print(f"   leading-order guess with the exact distance: beta < {3 * math.pi / 72:.4f}")
    worst_trace = 0.0
    for _ in range(20000):
        a, a2, b, b2, V, W = (unit_quaternion(rng) for _ in range(6))
        mixed = trace(a, V, b, W) - trace(a2, V, b, W) - trace(a, V, b2, W) + trace(a2, V, b2, W)
        worst_trace = max(worst_trace, abs(mixed))
    a, b = unit_quaternion(rng), unit_quaternion(rng)
    one = np.array([1.0, 0, 0, 0])
    W = conjugate(multiply(a, b))
    reached = trace(a, one, b, W) - trace(-a, one, b, W) - trace(a, one, -b, W) + trace(-a, one, -b, W)
    print(f"   largest mixed swing of the trace in 20000 random tries: {worst_trace:.2f}   (at most 8)")
    at_most_one("mixed swing of the trace / 8", worst_trace / 8)
    print(f"   the case built to reach it: {reached:.6f}   (exactly 8)")


def unit_quaternion(rng):
    """A random element of SU(2), written as a point on the unit sphere in four dimensions."""
    v = rng.normal(size=4)
    return v / np.linalg.norm(v)


def multiply(x, y):
    a, b, c, d = x
    e, f, g, h = y
    return np.array([
        a * e - b * f - c * g - d * h,
        a * f + b * e + c * h - d * g,
        a * g - b * h + c * e + d * f,
        a * h + b * g - c * f + d * e,
    ])


def conjugate(x):
    return np.array([x[0], -x[1], -x[2], -x[3]])


def trace(*factors):
    """The trace of a product of SU(2) matrices: twice the first coordinate of the product."""
    product = factors[0]
    for factor in factors[1:]:
        product = multiply(product, factor)
    return 2 * product[0]


if __name__ == "__main__":
    main()
