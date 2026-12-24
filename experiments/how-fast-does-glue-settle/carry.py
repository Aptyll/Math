"""Test the "carry the change away" identity in the flat-world proof by random sampling.

SU(2), a box of 4 x 4 squares, grid setting B = 3. The squares up to p = (1, 1) are
held fixed. The change in p is carried up one row, sideways by m, up H = 1 row and back,
so that it lands in q = (1, 3). The identity says

    d/ds E[f]  when p is turned by exp(s d)
        =  E[ change of f along the paths ]  +  E[ f * <grad log w(g_q), K_q> ].

The left side is measured directly, the right side from the paths. Turns are unit
quaternions stored as arrays (..., 4).
"""
import numpy as np

SIDE, B, P, H = 4, 3.0, (1, 1), 1
PATHS = {0: 0.4, 1: 0.35, -1: 0.25}
D = np.array([0.6, -0.5, 0.3])
STEP = 1e-4


def mul(a, b):
    w1, x1, y1, z1 = np.moveaxis(a, -1, 0)
    w2, x2, y2, z2 = np.moveaxis(b, -1, 0)
    return np.stack([w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2, w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2,
                     w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2, w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2], -1)


def inv(a):
    return a * np.array([1, -1, -1, -1.0])


def exp(x):
    n = np.linalg.norm(x, axis=-1, keepdims=True)
    return np.concatenate([np.cos(n), np.sinc(n / np.pi) * x], -1)


def rotate(u, x):
    """Ad(u) x for a tangent vector x."""
    return mul(mul(u, np.concatenate([np.zeros(x.shape[:-1] + (1,)), x], -1)), inv(u))[..., 1:]


def one_square(rng, n):
    """n random turns with density proportional to exp(B cos t)."""
    t = np.linspace(0, np.pi, 20001)
    cdf = np.cumsum(np.sin(t) ** 2 * np.exp(B * (np.cos(t) - 1)))
    angle = np.interp(rng.random(n), cdf / cdf[-1], t)[:, None]
    axis = rng.normal(size=(n, 3))
    return np.concatenate([np.cos(angle), np.sin(angle) * axis / np.linalg.norm(axis, axis=-1, keepdims=True)], -1)


def links(g, n):
    """Comb gauge: vertical links and the bottom row are 1, and h(x, y+1) = g(x, y)^-1 h(x, y)."""
    one = np.tile([1.0, 0, 0, 0], (n, 1))
    h = {(x, 0): one for x in range(SIDE)}
    for y in range(SIDE):
        for x in range(SIDE):
            h[x, y + 1] = mul(inv(g[x, y]), h[x, y])
    return h, {(x, y): one for x in range(SIDE + 1) for y in range(SIDE)}


def loop(h, v, x0, y0, x1, y1):
    """Turn around the rectangle, starting at its lower left corner."""
    u = 1.0 * np.tile([1.0, 0, 0, 0], (len(h[0, 0]), 1))
    for x in range(x0, x1):
        u = mul(u, h[x, y0])
    for y in range(y0, y1):
        u = mul(u, v[x1, y])
    for x in reversed(range(x0, x1)):
        u = mul(u, inv(h[x, y1]))
    for y in reversed(range(y0, y1)):
        u = mul(u, inv(v[x0, y]))
    return u


def f(h, v):
    """Some gauge-invariant function: a tangled mix of loops."""
    a, b, c = (loop(h, v, *box)[:, 0] for box in ((1, 1, 2, 4), (1, 3, 2, 4), (1, 1, 2, 2)))
    return 3 * a * a + 2 * a * b + np.sin(3 * a) * c + loop(h, v, 1, 0, 3, 3)[:, 0] * a


def path(h, g_p, m):
    """Link shifts [(kind, place, vector)] that carry the change from p to q, and what arrives at q."""
    x, y = P[0], P[1] + 1
    k = -rotate(inv(g_p), np.broadcast_to(D, (len(g_p), 3)))
    shifts = [("h", (x, y), k)]

    def sideways(steps):
        nonlocal x, k
        for _ in range(abs(steps)):
            if steps > 0:
                k = rotate(inv(h[x, y]), k)
                x += 1
                shifts.append(("v", (x, y), -k))
            else:
                shifts.append(("v", (x, y), k))
                x -= 1
                k = rotate(h[x, y], k)

    sideways(m)
    for _ in range(H):
        y += 1
        shifts.append(("h", (x, y), k))
    sideways(-m)
    return shifts, k


def slope(minus, plus):
    return (plus - minus) / (2 * STEP)


def check(seed, n=100_000):
    """Both sides of the identity with error bars, and the largest change seen in any square but p and q."""
    rng = np.random.default_rng(seed)
    squares = [(x, y) for y in range(SIDE) for x in range(SIDE)]
    fixed = squares[: squares.index(P) + 1]
    g = {s: np.broadcast_to(one_square(rng, 1), (n, 4)) if s in fixed else one_square(rng, n) for s in squares}

    left = slope(*(f(*links({**g, P: mul(exp(s * np.broadcast_to(D, (n, 3))), g[P])}, n)) for s in (-STEP, STEP)))

    h, v = links(g, n)
    q = (P[0], P[1] + 1 + H)
    along, arrived, leak = 0.0, 0.0, 0.0
    for m, weight in PATHS.items():
        shifts, k = path(h, g[P], m)
        values = []
        for s in (-STEP, STEP):
            new = {"h": dict(h), "v": dict(v)}
            for kind, place, x in shifts:
                new[kind][place] = mul(exp(s * x), new[kind][place])
            values.append(f(new["h"], new["v"]))
        for x, y in set(squares) - {P, q}:
            box = (x, y, x + 1, y + 1)
            leak = max(leak, np.abs(loop(new["h"], new["v"], *box)[:, 0] - loop(h, v, *box)[:, 0]).max())
        along = along + weight * slope(*values)
        arrived = arrived + weight * k
    score = -B * (loop(h, v, q[0], q[1], q[0] + 1, q[1] + 1)[:, 1:] * arrived).sum(-1)
    right = along + f(h, v) * score
    return [(z.mean(), z.std() / np.sqrt(n)) for z in (left, right)], leak
