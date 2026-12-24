"""Two squares, group SU(2), with every symmetric copy merged.

Each square carries a turn W_i = cos t_i + i sin t_i (n_i . sigma). After merging, a state depends only on
t1, t2 and c = cos(angle between the axes n1, n2).

Energy operator:  H = -Lap_1 - Lap_2 + coupling * T + k (2 - cos t1 - cos t2)
  coupling = 0 : two squares sharing a corner, each square has its own 4 links.
  coupling = 1 : two squares sharing an edge. T = (1/2) sum_a X^R_{1a} X^L_{2a} comes from the shared link.
Units: the kinetic part is sum over links of E^2, so one square alone is -Lap(S^3) + k (1 - cos t).

Basis (orthonormal for the merged measure sin^2 t1 sin^2 t2 dt1 dt2 dc):
  A_{n1 m}(t1) A_{n2 m}(t2) Phat_m(c),  A_{n m}(t) = sin^m t * (orthonormal Gegenbauer_{n-m}^{(m+1)})(cos t).
"""
import numpy as np
from math import lgamma
import scipy.sparse as sps
import scipy.sparse.linalg as spla
from scipy.special import eval_legendre
from numpy.polynomial.legendre import leggauss


def geg(lam, jmax, x):
    """Orthonormal Gegenbauer polynomials pi_0..pi_jmax at x (weight (1-x^2)^(lam-1/2)), with x-derivatives."""
    x = np.asarray(x, dtype=float)
    mu0 = np.sqrt(np.pi) * np.exp(lgamma(lam + 0.5) - lgamma(lam + 1))
    P = np.zeros((jmax + 1,) + x.shape); dP = np.zeros_like(P); ddP = np.zeros_like(P)
    P[0] = 1 / np.sqrt(mu0)
    beta = lambda j: 0.5 * np.sqrt(j * (j + 2 * lam - 1) / ((j + lam) * (j + lam - 1)))
    for j in range(0, jmax):
        bj1 = beta(j + 1)
        if j == 0:
            P[1] = x * P[0] / bj1; dP[1] = P[0] / bj1
        else:
            bj = beta(j)
            P[j + 1] = (x * P[j] - bj * P[j - 1]) / bj1
            dP[j + 1] = (P[j] + x * dP[j] - bj * dP[j - 1]) / bj1
            ddP[j + 1] = (2 * dP[j] + x * ddP[j] - bj * ddP[j - 1]) / bj1
    return P, dP, ddP


def A_funcs(m, N, t):
    """A_{n m}(t) for n = m..N and its first two t-derivatives. Shape (N-m+1, len(t))."""
    t = np.asarray(t, dtype=float)
    s, c = np.sin(t), np.cos(t)
    P, dP, ddP = geg(m + 1, N - m, c)
    sm = s ** m
    A = sm * P
    sm1 = s ** (m - 1) if m >= 1 else np.zeros_like(s)
    sm2 = s ** (m - 2) if m >= 2 else np.zeros_like(s)
    dA = m * sm1 * c * P - sm * s * dP
    ddA = m * (m - 1) * sm2 * c * c * P - m * sm * P - (2 * m + 1) * sm * c * dP + sm * s * s * ddP
    return A, dA, ddA


def Phat(m, c):
    """Normalized Legendre Phat_m(c) and its first two c-derivatives (interior points)."""
    c = np.asarray(c, dtype=float)
    nrm = np.sqrt((2 * m + 1) / 2)
    P = eval_legendre(m, c)
    if m == 0:
        return nrm * P, np.zeros_like(c), np.zeros_like(c)
    Pm1 = eval_legendre(m - 1, c)
    dP = m * (Pm1 - c * P) / (1 - c * c)
    ddP = (2 * c * dP - m * (m + 1) * P) / (1 - c * c)
    return nrm * P, nrm * dP, nrm * ddP


class TwoSquares:
    def __init__(self, N, coupling):
        self.N, self.coupling = N, coupling
        self.index = {}
        for m in range(N + 1):
            for n1 in range(m, N + 1):
                for n2 in range(m, N + 1):
                    self.index[(n1, n2, m)] = len(self.index)
        self.size = len(self.index)
        self._build()

    def _build(self):
        N = self.N
        nq = N + 12
        tq = (np.arange(nq) + 0.5) * np.pi / nq; wq = np.pi / nq           # exact for cosine polynomials
        cq, wc = leggauss(N + 6)
        Af = [A_funcs(m, N, tq) for m in range(N + 1)]
        Pf = [Phat(m, cq) for m in range(N + 1)]
        s2 = np.sin(tq) ** 2; cot = np.cos(tq) / np.sin(tq)
        rows, cols, vals = [], [], []
        diag = np.zeros(self.size)
        beta = lambda j, lam: 0.5 * np.sqrt(j * (j + 2 * lam - 1) / ((j + lam) * (j + lam - 1)))
        self.P1r, self.P1c, self.P1v = [], [], []     # multiplication by cos t1 (and cos t2 by symmetry)
        self.P2r, self.P2c, self.P2v = [], [], []
        for (n1, n2, m), i in self.index.items():
            diag[i] = n1 * (n1 + 2) + n2 * (n2 + 2) - self.coupling * 0.5 * m * (m + 1)
            if n1 + 1 <= N:
                j = self.index[(n1 + 1, n2, m)]; b = beta(n1 + 1 - m, m + 1)
                self.P1r += [i, j]; self.P1c += [j, i]; self.P1v += [b, b]
            if n2 + 1 <= N:
                j = self.index[(n1, n2 + 1, m)]; b = beta(n2 + 1 - m, m + 1)
                self.P2r += [i, j]; self.P2c += [j, i]; self.P2v += [b, b]
        if self.coupling:
            for m in range(N):
                A0, dA0, _ = Af[m]; A1, dA1, _ = Af[m + 1]
                # rows of A0 are n = m..N ; rows of A1 are n = m+1..N ; align on n = m+1..N
                A0, dA0 = A0[1:], dA0[1:]
                a = (dA0 * A1 * s2).sum(1) * wq          # derivative on the m function
                b = (A0 * dA1 * s2).sum(1) * wq
                e = (A0 * A1 * cot * s2).sum(1) * wq
                P0, dP0, _ = Pf[m]; P1, dP1, _ = Pf[m + 1]
                k1 = (wc * cq / 2 * P0 * P1).sum()
                k2 = (wc * (1 - cq ** 2) / 2 * P0 * dP1).sum()
                k2p = (wc * (1 - cq ** 2) / 2 * dP0 * P1).sum()
                k4 = (wc * cq * (1 - cq ** 2) * dP0 * dP1).sum()
                for n1 in range(m + 1, N + 1):
                    for n2 in range(m + 1, N + 1):
                        i1, i2 = n1 - m - 1, n2 - m - 1
                        val = (k1 * (a[i1] * b[i2] + b[i1] * a[i2])
                               + (k2 * a[i1] + k2p * b[i1]) * e[i2]
                               + (k2 * a[i2] + k2p * b[i2]) * e[i1]
                               - k4 * e[i1] * e[i2])
                        val = -0.5 * val * self.coupling
                        i = self.index[(n1, n2, m)]; j = self.index[(n1, n2, m + 1)]
                        rows += [i, j]; cols += [j, i]; vals += [val, val]
        self.K = sps.csr_matrix((vals, (rows, cols)), shape=(self.size, self.size)) + sps.diags(diag)
        self.P1 = sps.csr_matrix((self.P1v, (self.P1r, self.P1c)), shape=(self.size, self.size))
        self.P2 = sps.csr_matrix((self.P2v, (self.P2r, self.P2c)), shape=(self.size, self.size))

    def hamiltonian(self, k):
        return self.K + k * (2 * sps.identity(self.size) - self.P1 - self.P2)

    def lowest(self, k, nev=3):
        H = self.hamiltonian(k).tocsc()
        vals, vecs = spla.eigsh(H, k=nev, sigma=-1.0, which='LM')
        o = np.argsort(vals)
        vals, vecs = vals[o], vecs[:, o]
        for j in range(vecs.shape[1]):
            if vecs[self.index[(0, 0, 0)], j] < 0: vecs[:, j] *= -1
        return vals, vecs

    def coeff_blocks(self, vec):
        """Coefficients arranged as C[m][n1-m, n2-m]."""
        N = self.N
        C = [np.zeros((N - m + 1, N - m + 1)) for m in range(N + 1)]
        for (n1, n2, m), i in self.index.items():
            C[m][n1 - m, n2 - m] = vec[i]
        return C

    def evaluate(self, C, t1, t2, c, order=2):
        """Value and derivatives of sum C A A P at points (arrays of equal shape).
        Returns dict with keys '', '1','2','3','11','12','13','22','23','33' (coordinates t1, t2, c)."""
        t1, t2, c = (np.asarray(v, dtype=float).ravel() for v in (t1, t2, c))
        N = self.N
        out = {key: np.zeros(t1.shape) for key in ['', '1', '2', '3', '11', '12', '13', '22', '23', '33']}
        for m in range(N + 1):
            if not np.any(C[m]): continue
            A1 = A_funcs(m, N, t1); A2 = A_funcs(m, N, t2); P = Phat(m, c)
            L = [np.einsum('ip,ij->jp', A1[d], C[m]) for d in range(3)]       # contracted over n1, shape (n2, pts)
            S = lambda d1, d2: np.einsum('jp,jp->p', L[d1], A2[d2])
            out[''] += S(0, 0) * P[0]
            out['1'] += S(1, 0) * P[0]; out['2'] += S(0, 1) * P[0]; out['3'] += S(0, 0) * P[1]
            out['11'] += S(2, 0) * P[0]; out['22'] += S(0, 2) * P[0]; out['33'] += S(0, 0) * P[2]
            out['12'] += S(1, 1) * P[0]; out['13'] += S(1, 0) * P[1]; out['23'] += S(0, 1) * P[1]
        return out

