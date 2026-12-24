"""Prints every number that three pages quote:

    content/proofs/one-direction-is-enough.md
    content/notes/can-a-computer-cross-the-middle.md
    content/questions/can-a-computer-certify-one-box.md

It checks arithmetic. It does not simulate glue, and nothing here is a rigorous bound.
Exits with an error if the proof's inequalities fail in any of the made-up worlds.
"""
import random
import sys
from itertools import combinations
from math import ceil, exp, expm1, inf, log, log1p, pi, prod, sqrt

from scipy.optimize import brentq
from scipy.special import iv, kv


# The proof: how the loss along one side is carried from a box to one twice as wide.

def time_doubling(d):
    """Step 1. The most that can be lost at length 2n when d is lost at length n."""
    y = expm1(d) ** 2 / 2
    return -log1p(-y) if y < 1 else inf


def chain(z):
    """Steps 2 and 3. The most that the box twice as wide can lose when this one loses z."""
    a = time_doubling(z)
    b = time_doubling(2 * z + a)
    c = time_doubling(4 * z + 2 * a + b)
    return time_doubling(8 * z + 4 * a + 2 * b + c)


MARK = brentq(lambda z: chain(z) - z, 0.01, 0.05, xtol=1e-15)

print("THE MARK")
print(f"  chain(z) = z at z = {MARK:.6f}")
print(f"  chain(z)/z^2 is {chain(1e-6) / 1e-12:.2f} for tiny z and {chain(MARK) / MARK**2:.2f} at the mark")
for start in (0.0232, 0.02, 0.01, 0.001):
    path = [start]
    for _ in range(4):
        path.append(chain(path[-1]))
    print(f"  start at {start}: after 1, 2, 3, 4 doublings at most", ", ".join(f"{p:.1e}" for p in path[1:]))


# Made-up worlds that obey the proof's two rules, to catch a slip in the bookkeeping.

def world(rng):
    """A log-weight F that treats all four sides alike and has a positive spectrum along each.

    For every set of 1 to 4 sides it adds log(1 + v^area + ...), once for each place where a
    sheet spanning those sides can sit. In each direction exp(F) is then a sum of n-th powers.
    """
    levels = {size: [exp(-rng.uniform(0, 12)) for _ in range(rng.randint(0, 3))] for size in (1, 2, 3, 4)}

    def F(sides):
        total = 0.0
        for size, values in levels.items():
            for chosen in combinations(range(4), size):
                area = prod(sides[i] for i in chosen)
                total += prod(sides) // area * log1p(sum(v ** area for v in values))
        return total
    return F


def double(sides, i):
    return tuple(2 * s if j == i else s for j, s in enumerate(sides))


def loss(F, sides, i):
    return 2 * F(sides) - F(double(sides, i))


rng = random.Random(20261224)
tried, mismatch, closest_time, closest_chain = 0, 0.0, 0.0, 0.0
while tried < 5000:
    F, n = world(rng), rng.choice((1, 2, 3))
    small, big = (n, 2 * n, 2 * n, 2 * n), (2 * n, 4 * n, 4 * n, 4 * n)
    z = loss(F, small, 0)
    if not 1e-5 < z < MARK:
        continue
    tried += 1
    box = tuple(rng.choice((1, 2, 3, 4)) for _ in range(4))
    left = loss(F, double(box, 1), 0)
    right = 2 * loss(F, box, 0) + loss(F, double(box, 0), 1) - 2 * loss(F, box, 1)
    mismatch = max(mismatch, abs(left - right) / (1 + abs(F(box))))
    closest_time = max(closest_time, loss(F, double(small, 0), 0) / time_doubling(z))
    closest_chain = max(closest_chain, loss(F, big, 0) / chain(z))

print("\nMADE-UP WORLDS")
print(f"  worlds tried: {tried}")
print(f"  side doubling is an exact identity: {'yes' if mismatch < 1e-12 else 'NO'}")
print(f"  time doubling: the closest call used {100 * closest_time:.0f}% of what the proof allows")
print(f"  whole chain:   the closest call used {100 * closest_chain:.1f}% of what the proof allows")
if mismatch > 1e-12 or max(closest_time, closest_chain) > 1 + 1e-9:
    sys.exit("An inequality of the proof failed.")


# Light. Photons only: no magnetic charges, no constant fields. Both would add to the number.

light = sum(
    2 * log((1 + x) / (1 - x))
    for i in range(-12, 13) for j in range(-12, 13) for k in range(-12, 13)
    if (i, j, k) != (0, 0, 0)
    for x in [exp(-pi * sqrt(i * i + j * j + k * k))]
)
print("\nIMPOSTORS")
print(f"  light on fine grids: {light:.3f}, which is {light / MARK:.0f} times the mark")
print(f"  SO(3) in a big box with a gap: log 8 = {log(8):.2f}, which is {log(8) / MARK:.0f} times the mark")


# Coarse grids. The first term of the strong-coupling series, by counting closed sheets.

def u(beta):
    return iv(2, beta) / iv(1, beta)


def first_term(n, beta):
    """Tubes around one square, and flat sheets, that wrap the short side of n x (2n)^3."""
    return 48 * n**3 * u(beta) ** (4 * n) + 24 * n**2 * u(beta) ** (2 * n * n)


# Simulated by others: SYLforge, papers/one-box.tex, section 16, corrected column.
MEASURED = [(2, 1.2, .02111, .00164), (2, 1.3, .03476, .00146), (2, 1.3, .03997, .00190), (2, 1.4, .07103, .00277),
            (3, 1.6, .01119, .00623), (3, 1.8, .02431, .00558), (3, 1.9, .05480, .00708), (3, 2.0, .12974, .01047)]
print("\nCOARSE GRIDS: the loss of the box n x (2n)^3")
print("  n  beta  first term  simulated by others")
for n, beta, value, error in MEASURED:
    print(f"  {n}  {beta}   {first_term(n, beta):.3f}       {value:.3f} +- {error:.3f}")
for n, mark in ((2, 0.044), (3, 0.049)):
    print(f"  n = {n}: the first term passes {mark} at beta = {brentq(lambda b: first_term(n, b) - mark, 0.5, 3):.2f}")


# Size. A rough picture: a thin gas of glueballs, and strings of flux wrapped around the box.
# Unit of length: 1/sqrt(string tension). Masses rounded from published tables, from memory.

FM = 0.1973 / 0.44        # the unit in femtometres, for sqrt(string tension) = 0.44 GeV
BALLS = [(3.8, 1), (5.4, 5)]


def strings(length, time):
    """Per unit of room to drift: strings wrapped around `length`, waiting for `time`."""
    energy = sqrt(length**2 - 2 * pi / 3)
    return (energy / time + 1 / time**2) * exp(-time * energy) / (2 * pi)


def balls(time, scale):
    return sum(g * (scale * m) ** 2 / (2 * pi**2 * time) * kv(2, scale * m * time) for m, g in BALLS)


def one_side(x, scale=1.0):
    """The loss of the box x by (2x)^3."""
    def gas(time):
        return 3 * (2 * x) ** 2 * strings(2 * x, time) + (2 * x) ** 3 * balls(time, scale)
    return 2 * gas(x) - gas(2 * x)


def all_sides(x, scale=1.0):
    """16 log Z(x) - log Z(2x), the number on the page one-box-one-number."""
    def cube(s):
        return 6 * s**2 * strings(s, s) + 4 * s**3 * balls(s, scale)
    return 16 * cube(x) - cube(2 * x)


def width(number, mark, scale=1.0):
    return FM * brentq(lambda x: number(x, scale) - mark, 1.6, 6)


print("\nHOW BIG A BOX: a rough picture, not a measurement")
for name, number, mark in (("one side", one_side, 0.0232), ("one side", one_side, 0.052), ("one side", one_side, 0.058),
                           ("all sides", all_sides, 1 / 80)):
    low, high = sorted(width(number, mark, s) for s in (0.9, 1.1))
    print(f"  {name}, mark {mark:.4f}: small box {width(number, mark):.2f} fm"
          f" ({low:.2f} to {high:.2f} if the glueballs were 10% lighter or heavier)")
print("  the same picture against our own first simulation of the all-sides number:")
for fm, seen in ((1.04, "2.0 +- 0.3"), (1.22, "0.5 +- 0.2"), (1.37, "0.3 +- 0.2")):
    print(f"    width {fm} fm: picture {all_sides(fm / FM):.2f}, simulated {seen}")

SQUARE = 0.85 / 4         # fm at beta = 2.2, from the page one-box-one-number
print("\nHOW MANY NUMBERS TO ADD UP OVER: the bigger box, (2n)^4 with 4 links per corner and 3 numbers per link")
need = ceil(width(one_side, 0.0232) / SQUARE)
print(f"  at beta = 2.2 the short side needs {width(one_side, 0.0232) / SQUARE:.1f} squares, so {need}")
for n in (2, 3, need):
    print(f"  n = {n}: {4 * (2 * n)**4} links, {12 * (2 * n)**4} numbers")
fine = ceil(width(one_side, 0.0232) / 0.05)
print(f"  with squares of 0.05 fm: n = {fine}, {12 * (2 * fine)**4 / 1e6:.0f} million numbers")
print(f"  a rule known only up to an error eps per corner shifts the loss by at most 32 n^4 eps = {32 * need**4} eps for n = {need}")

print("\nHOW EXACT THE CROSSING MUST BE")
rate = 3 * pi**2 / 11
print(f"  SU(2) squares shrink like exp(-{rate:.3f} beta), one factor e for every {1 / rate:.4f} of beta")
print(f"  widest strip without zeros that this allows: pi / (2 x {rate:.3f}) = {pi / (2 * rate):.3f}")
