# Bowl on two squares

Does the "bowl" picture survive on two grid squares with the group SU(2), once arrangements that are secretly the same are merged? It does not. Above a moderate strength the merged landscape has a dent. The write-up is in `content/experiments/bowl-on-two-squares.md`.

| File | What it does | Takes |
|---|---|---|
| `run.py` | Every number in the main tables: three checks of the solver, the gap and the lowest merged curvature for both layouts, and the strength where the dent opens | 25 seconds |
| `crosscheck.py` | Computes the curvature in two other ways and compares | 25 seconds |
| `where_it_matters.py` | The repair that was started: a bound that only asks for a bowl where the lowest state lives, on one square | 2 seconds |
| `twosq.py` | Finds the lowest state of two squares | |
| `curvature.py` | Turns a lowest state into the curvature of the merged landscape | |
| `one_square.py` | One square alone, accurate far from the peak of its lowest state | |

```
pip install -r ../requirements.txt
python3 run.py > run.out
python3 crosscheck.py > crosscheck.out
python3 where_it_matters.py > where_it_matters.out
```

Needs NumPy, SciPy and SymPy.

## The setup

Each square carries one turn, an element of SU(2), which is a point on a 3-sphere. Write it as a turn by the angle `2 t` about an axis `n`. The energy is

```
H = -Laplacian_1 - Laplacian_2 + coupling * T + k (2 - cos t1 - cos t2)
```

- Shared corner: `coupling = 0`. The squares have no link in common, so the lowest state is a product of two one-square states. This gives exact answers to compare with.
- Shared edge: `coupling = 1`. `T = (1/2) sum_a X^R_{1a} X^L_{2a}` comes from the link both squares use. With `k = 0` the energy levels are `3 j1 (j1 + 1) + 3 j2 (j2 + 1) + l (l + 1)`, which is Check 1.

The units are those of `bowl-on-one-square`: one square alone is `-Laplacian + k (1 - cos t)` on the unit 3-sphere. If the grid energy is written as `(g^2 / 2a) sum E^2 + (4 / (g^2 a)) sum (1 - cos t)`, then `k = 8 / g^4`, so a weak force means a large `k`.

Turning both squares by the same symmetry changes nothing. After merging such copies, three numbers are left: `t1`, `t2` and `c`, the cosine of the angle between the two axes. The weight on this merged space is `sin^2 t1 sin^2 t2 psi0^2 dt1 dt2 dc`.

## The inverse metric

In the coordinates `(t1, t2, c)`, with `s = sin t` and `cot = cos t / sin t`:

```
G0 = diag(1, 1, (1 - c^2) (1/s1^2 + 1/s2^2))

     |  0              c/2             (1 - c^2) cot2 / 2            |
Ct = |  c/2            0               (1 - c^2) cot1 / 2            |
     |  (same)         (same)          (1 - c^2) (1 - c cot1 cot2)   |

inverse metric = G0 - (coupling / 2) Ct
```

`crosscheck.py` uses the same operator in the coordinates `(p1, p2, d) = (cos t1, cos t2, sin t1 sin t2 c)`, where every entry is a polynomial and the weight of the flat state is `dp1 dp2 dd`.

## The three curvature formulas

1. `curvature.py`: Christoffel symbols and the Ricci tensor from the inverse metric above, plus the Hessian of minus the log of the weight. This is the Bakry-Emery tensor.
2. `crosscheck.py`, part 1: for a shared corner the merged space is a warped product, `dt1^2 + dt2^2 + h^2 dg^2`, and its curvature has a closed form.
3. `crosscheck.py`, part 2: the `Gamma_2` formula of Bakry and Emery in the polynomial coordinates, which needs neither Christoffel symbols nor the Ricci tensor.

## What is not here

- Nobody other than the agent that wrote this has rerun it or read the derivation of `T` and the inverse metric. The checks in `run.py` and `crosscheck.py` were written by the same agent.
- The search can miss a lower point, so each "lowest curvature" is an upper bound for the true lowest. The strengths where the dent opens are therefore upper bounds too.
- The bound in `where_it_matters.py` rests on an inequality that was derived here and not checked against a source. It was not run on two squares.
