"""Curvature of the merged two-square landscape, computed from the inverse metric.

Coordinates y = (t1, t2, c). The merged kinetic operator has inverse metric ginv(y), for a shared
corner (coupling 0) or a shared edge (coupling 1). The lowest state psi0 gives the measure
mu = sin^2 t1 sin^2 t2 psi0^2 dy. With e^{-f} = d mu / d vol_g, the curvature tensor is the
Bakry-Emery tensor BE = Ric(g) + Hess_g(f). We return its lowest eigenvalue relative to g.
"""
import numpy as np
import sympy as sp

t1, t2, c = sp.symbols('t1 t2 c', real=True)
Y = (t1, t2, c)


def inverse_metric(coupling):
    s1, s2 = sp.sin(t1), sp.sin(t2)
    cot1, cot2 = sp.cos(t1) / s1, sp.cos(t2) / s2
    G0 = sp.Matrix([[1, 0, 0], [0, 1, 0], [0, 0, (1 - c ** 2) * (1 / s1 ** 2 + 1 / s2 ** 2)]])
    Ct = sp.Matrix([[0, c / 2, (1 - c ** 2) * cot2 / 2],
                    [c / 2, 0, (1 - c ** 2) * cot1 / 2],
                    [(1 - c ** 2) * cot2 / 2, (1 - c ** 2) * cot1 / 2, (1 - c ** 2) * (1 - c * cot1 * cot2)]])
    return G0 - sp.Rational(1, 2) * coupling * Ct


class Geometry:
    def __init__(self, coupling):
        Ginv = inverse_metric(sp.nsimplify(coupling))
        d1 = [sp.diff(Ginv, v) for v in Y]
        d2 = [[sp.diff(Ginv, v, w) for w in Y] for v in Y]
        lam = lambda M: sp.lambdify(Y, list(M), 'numpy')     # list of the 9 entries, row by row
        self.f0 = lam(Ginv)
        self.f1 = [lam(m) for m in d1]
        self.f2 = [[lam(m) for m in row] for row in d2]

    @staticmethod
    def _stack(f, pts):
        """Evaluate a lambdified 3x3 matrix at points -> (npts, 3, 3)."""
        out = np.empty((pts.shape[0], 3, 3))
        raw = f(pts[:, 0], pts[:, 1], pts[:, 2])
        for i in range(3):
            for j in range(3):
                out[:, i, j] = np.broadcast_to(raw[3 * i + j], pts.shape[0])
        return out

    def tensors(self, pts):
        gi = self._stack(self.f0, pts)
        dgi = np.stack([self._stack(f, pts) for f in self.f1], axis=1)                 # (p, k, i, j)
        ddgi = np.stack([np.stack([self._stack(f, pts) for f in row], axis=1) for row in self.f2], axis=1)  # (p,k,l,i,j)
        g = np.linalg.inv(gi)
        dg = -np.einsum('pia,pkab,pbj->pkij', g, dgi, g)
        ddg = -(np.einsum('plia,pkab,pbj->pklij', dg, dgi, g)
                + np.einsum('pia,pklab,pbj->pklij', g, ddgi, g)
                + np.einsum('pia,pkab,plbj->pklij', g, dgi, dg))
        # Christoffel symbols Gam[p, i, j, k] = Gamma^i_{jk}
        S = np.einsum('pjlk->pljk', dg) + np.einsum('pklj->pljk', dg) - np.einsum('pljk->pljk', dg)   # S[p,l,j,k]
        Gam = 0.5 * np.einsum('pil,pljk->pijk', gi, S)
        # derivative dGam[p, m, i, j, k] = d_m Gamma^i_{jk}
        dS = np.einsum('pmjlk->pmljk', ddg) + np.einsum('pmklj->pmljk', ddg) - np.einsum('pmljk->pmljk', ddg)
        dGam = 0.5 * (np.einsum('pmil,pljk->pmijk', dgi, S) + np.einsum('pil,pmljk->pmijk', gi, dS))
        Ric = (np.einsum('piijk->pjk', dGam) - np.einsum('pjiik->pjk', dGam)
               + np.einsum('piil,pljk->pjk', Gam, Gam) - np.einsum('pijl,plik->pjk', Gam, Gam))
        # log det g and derivatives
        dlogdet = np.einsum('pij,pkji->pk', gi, dg)
        ddlogdet = np.einsum('plij,pkji->pkl', dgi, dg) + np.einsum('pij,pklji->pkl', gi, ddg)
        return g, gi, Gam, Ric, dlogdet, ddlogdet

    def bakry_emery(self, pts, dphi, ddphi, tensors=None):
        """pts (p,3); dphi (p,3) and ddphi (p,3,3): coordinate derivatives of phi = log psi0.
        Returns (lowest eigenvalue of BE relative to g, all eigenvalues, BE, g, Ric).
        Pass tensors=self.tensors(pts) to reuse the geometry at the same points."""
        g, gi, Gam, Ric, dlogdet, ddlogdet = tensors or self.tensors(pts)
        s1, c1 = np.sin(pts[:, 0]), np.cos(pts[:, 0]); s2, c2 = np.sin(pts[:, 1]), np.cos(pts[:, 1])
        dlw = np.zeros((pts.shape[0], 3)); ddlw = np.zeros((pts.shape[0], 3, 3))        # log(sin^2 t1 sin^2 t2)
        dlw[:, 0] = 2 * c1 / s1; dlw[:, 1] = 2 * c2 / s2
        ddlw[:, 0, 0] = -2 / s1 ** 2; ddlw[:, 1, 1] = -2 / s2 ** 2
        df = -dlw - 2 * dphi + 0.5 * dlogdet
        ddf = -ddlw - 2 * ddphi + 0.5 * ddlogdet
        Hess = ddf - np.einsum('pijk,pi->pjk', Gam, df)
        BE = Ric + Hess
        BE = 0.5 * (BE + np.swapaxes(BE, 1, 2))
        # eigenvalues of BE relative to g:  g^{-1/2} BE g^{-1/2}
        w, V = np.linalg.eigh(g)
        ghalf_inv = np.einsum('pij,pj,pkj->pik', V, 1 / np.sqrt(w), V)
        M = np.einsum('pij,pjk,pkl->pil', ghalf_inv, BE, ghalf_inv)
        ev = np.linalg.eigvalsh(M)
        return ev[:, 0], ev, BE, g, Ric


def log_derivs(val):
    """From a dict of value and derivatives of psi (keys '', '1', ..., '33') get derivatives of log psi."""
    p = val['']
    d = np.stack([val['1'], val['2'], val['3']], axis=1) / p[:, None]
    dd = np.empty((p.shape[0], 3, 3))
    keys = {(0, 0): '11', (0, 1): '12', (0, 2): '13', (1, 1): '22', (1, 2): '23', (2, 2): '33'}
    for (i, j), key in keys.items():
        dd[:, i, j] = dd[:, j, i] = val[key] / p - d[:, i] * d[:, j]
    return d, dd

