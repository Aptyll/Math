"""Turn the correlators written by lattice.cpp into masses with jackknife errors.

The recipe is fixed here, before looking at the answers, so the published
numbers we compare with cannot steer it:

  1. Solve C(1) v = lambda C(0) v and keep the eigenvector v with the largest
     lambda: the combination of operators that decays most slowly.
  2. Fit v.C(t).v to A cosh(m (T/2 - t)) for t in [t1, t1 + 2], weighting each
     point by its own jackknife error.
  3. t1 is the smallest t >= 1 where the effective masses at t and t + 1 agree
     within one standard error of their difference (at most T_MAX_START).
  4. Repeat all of 1 and 2 on every jackknife sample to get the error.

One change was made after seeing output: at beta 6, L 20, step 1 latched onto
floating-point noise and gave a nonsense mass (0.3 +- 0.9). Nearly duplicate
operators are now dropped before step 1 (KEEP below).

After the first pass the beta 4.5 and beta 6 (L 16, 20) runs were tripled, because
their errors were too large to say much. The size of the increase was fixed before
running it.

Usage: python3 analyze.py            (writes results/summary.json and prints)
"""
import glob
import gzip
import json
import math
import os

import numpy as np
from scipy.optimize import brentq, minimize_scalar

HERE = os.path.dirname(os.path.abspath(__file__))
T_MAX_START = 4
KEEP = 1e-6

# Athenodorou and Teper, arXiv:1609.03873, Table A7: beta -> (plaquette,
# (a sqrt(sigma), err), (a M(0++), err)). Continuum M / sqrt(sigma), Table B3.
PUBLISHED = {
    12.0: (0.91482126, (0.11832, 0.00017), (0.5594, 0.0014)),
    9.0: (0.88544949, (0.16082, 0.00016), (0.7624, 0.0015)),
    6.0: (0.82477909, (0.25260, 0.00025), (1.1908, 0.0026)),
    4.5: (0.7608386, (0.3524, 0.0013), (1.665, 0.006)),
}
PUBLISHED_CONTINUUM = (4.7367, 0.0055)


def load(path):
    with gzip.open(path, "rt") as f:
        head = f.readline().split()[1:]
        cut = head.index("levels")
        info = {k: float(v) for k, v in zip(head[:cut:2], head[1:cut:2])}
        rows = np.loadtxt(f, ndmin=2)
    ng, npl, nt = int(info["ng"]), int(info["np"]), int(info["tmax"]) + 1
    sizes = np.cumsum([1, ng, nt * ng * ng, nt * npl * npl])
    assert rows.shape[1] == sizes[-1], path
    return info, {
        "plaq": rows[:, 0],
        "vac": rows[:, 1:sizes[1]],
        "glue": rows[:, sizes[1]:sizes[2]].reshape(-1, nt, ng, ng),
        "loop": rows[:, sizes[2]:sizes[3]].reshape(-1, nt, npl, npl),
    }


def jackknife_samples(x):
    """Full mean first, then the leave-one-out means."""
    n = len(x)
    return np.concatenate([x.mean(0)[None], (x.sum(0)[None] - x) / (n - 1)])


def jackknife_error(samples):
    n = len(samples) - 1
    d = samples[1:] - samples[1:].mean(0)
    return np.sqrt((n - 1) / n * (d**2).sum(0))


def ground_state(c):
    """Project the correlator matrix c[t] on its slowest-decaying combination."""
    c = 0.5 * (c + c.transpose(0, 2, 1))
    s = 1 / np.sqrt(np.diag(c[0]))
    c = c * s[:, None] * s[None, :]
    # Some operators are nearly copies of each other. Combinations whose variance is
    # below KEEP times the largest are mostly floating-point rounding: drop them.
    lam, u = np.linalg.eigh(c[0])
    keep = lam > KEEP * lam[-1]
    u = u[:, keep] / np.sqrt(lam[keep])
    v = u @ np.linalg.eigh(u.T @ c[1] @ u)[1][:, -1]
    p = np.einsum("i,tij,j->t", v, c, v)
    return p / p[0]


def effective_mass(p, T):
    """m(t) solving p(t)/p(t+1) = cosh(m(T/2-t)) / cosh(m(T/2-t-1))."""
    out = np.full(len(p) - 1, np.nan)
    for t in range(len(out)):
        if p[t + 1] <= 0 or p[t] <= p[t + 1]:
            continue
        f = lambda m: math.log(p[t] / p[t + 1]) - (
            np.logaddexp(m * (T / 2 - t), -m * (T / 2 - t))
            - np.logaddexp(m * (T / 2 - t - 1), -m * (T / 2 - t - 1)))
        out[t] = brentq(f, 1e-9, 20)
    return out


def fit(p, err, T, t1):
    t = np.arange(t1, t1 + 3)
    y, w = p[t], 1 / err[t]

    def shape(m):
        return np.exp(-m * t) + np.exp(-m * (T - t))

    def chi2(m):
        s = shape(m)
        a = (w * w * y * s).sum() / (w * w * s * s).sum()
        return ((w * (y - a * s)) ** 2).sum()

    guess = math.log(y[0] / y[1])
    return minimize_scalar(chi2, bounds=(0.5 * guess, 1.5 * guess), method="bounded",
                           options={"xatol": 1e-10}).x


def mass(corr_samples, T):
    p = np.array([ground_state(c) for c in corr_samples])
    err = jackknife_error(p)
    good = 1 + int(np.argmax(np.append(p[0][1:] < 3 * err[1:], True)))  # signal range
    m = np.array([effective_mass(q[:good], T) for q in p])
    m_err = jackknife_error(m)
    t1 = 1
    while t1 < T_MAX_START and t1 + 3 < good:
        d = m[:, t1] - m[:, t1 + 1]
        if abs(d[0]) <= jackknife_error(d):
            break
        t1 += 1
    fits = np.array([fit(q, err, T, t1) for q in p])
    return fits, t1, m[0], m_err


def sigma_from_loop(E, L):
    """String tension from a closed string of length L in 3D (Nambu-Goto).

    E^2 = (sigma L)^2 - pi sigma / 3.
    """
    return (math.pi / 3 + np.sqrt(math.pi**2 / 9 + 4 * L**2 * E**2)) / (2 * L**2)


def analyze(paths):
    """Analyze one lattice; several files are independent streams of the same run."""
    parts = [load(p) for p in paths]
    info = dict(parts[0][0], nmeas=sum(i["nmeas"] for i, _ in parts))
    assert len({(i["beta"], i["L"], i["T"], i["nmeas"] / i["bins"]) for i, _ in parts}) == 1, paths
    d = {k: np.concatenate([x[k] for _, x in parts]) for k in parts[0][1]}
    T, L = int(info["T"]), int(info["L"])
    vac = jackknife_samples(d["vac"])
    glue = jackknife_samples(d["glue"]) - np.einsum("bi,bj->bij", vac, vac)[:, None]
    M, t_glue, meff, meff_err = mass(glue, T)
    E, t_loop, eeff, eeff_err = mass(jackknife_samples(d["loop"]), T)
    rs = np.sqrt(sigma_from_loop(E, L))
    ratio = M / rs
    plaq = jackknife_samples(d["plaq"])
    pair = lambda s: [float(s[0]), float(jackknife_error(s))]
    clean = lambda v: [None if np.isnan(x) else float(x) for x in v]
    return {
        "beta": info["beta"], "L": L, "T": T, "nmeas": int(info["nmeas"]),
        "plaquette": pair(plaq), "aM": pair(M), "aE_loop": pair(E),
        "a_sqrt_sigma": pair(rs), "ratio": pair(ratio), "box_in_strings": float(L * rs[0]),
        "fit_start": {"glue": t_glue, "loop": t_loop},
        "effective_mass": {"glue": clean(meff), "glue_err": clean(meff_err),
                           "loop": clean(eeff), "loop_err": clean(eeff_err)},
    }


def continuum(rows):
    """Weighted straight-line fit of M/sqrt(sigma) against a^2 sigma, read off at a = 0."""
    x = np.array([r["a_sqrt_sigma"][0] ** 2 for r in rows])
    y, e = np.array([r["ratio"] for r in rows]).T
    A = np.stack([np.ones_like(x), x], 1) / e[:, None]
    cov = np.linalg.inv(A.T @ A)
    coef = cov @ A.T @ (y / e)
    chi2 = float((((y - coef[0] - coef[1] * x) / e) ** 2).sum())
    return {"value": float(coef[0]), "err": float(cov[0, 0] ** 0.5), "slope": float(coef[1]),
            "chi2": chi2, "dof": len(x) - 2}


def main():
    groups = {}
    for p in sorted(glob.glob(os.path.join(HERE, "results", "*.txt.gz"))):
        groups.setdefault("_".join(os.path.basename(p)[:-len(".txt.gz")].split("_")[:2]), []).append(p)
    runs = [analyze(g) for g in groups.values()]
    runs.sort(key=lambda r: (r["beta"], r["L"]))
    # The scaling study uses the box closest to 5 string lengths at each beta.
    scaling = [min((r for r in runs if r["beta"] == b), key=lambda r: abs(r["box_in_strings"] - 5))
               for b in sorted({r["beta"] for r in runs})]
    print(" beta  L   plaquette        a*sqrt(sigma)  published   a*M           published   M/sqrt(sigma)  t1")
    for r in runs:
        pub = PUBLISHED[r["beta"]]
        f = lambda p, n: f"{p[0]:.{n}f}({p[1]:.{n}f})"
        print(f"{r['beta']:5.1f} {r['L']:3d}  {f(r['plaquette'], 6)}  {f(r['a_sqrt_sigma'], 4)}  {pub[1][0]:.4f}"
              f"      {f(r['aM'], 4)}  {pub[2][0]:.4f}      {f(r['ratio'], 3)}  {r['fit_start']['glue']},{r['fit_start']['loop']}")
    out = {"runs": runs, "scaling_L": {str(r["beta"]): r["L"] for r in scaling},
           "published_continuum": PUBLISHED_CONTINUUM}
    if len(scaling) > 2:
        out["continuum"] = c = continuum(scaling)
        print(f"\ncontinuum M/sqrt(sigma) = {c['value']:.3f} +- {c['err']:.3f}  (chi2/dof {c['chi2']:.2f}/{c['dof']});"
              f" published {PUBLISHED_CONTINUUM[0]} +- {PUBLISHED_CONTINUUM[1]}")
    with open(os.path.join(HERE, "results", "summary.json"), "w") as fh:
        json.dump(out, fh, indent=1)


if __name__ == "__main__":
    main()
