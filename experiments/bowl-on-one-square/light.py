"""The same single square for U(1): H = -d^2/dt^2 + k (1 - cos t) on a circle.

U(1) has no copies to merge by turning, since conjugation does nothing. At the
far point t = pi, symmetry gives psi0' = 0 and psi0'' = (2k - E0) psi0, so the
curvature -2 (log psi0)'' is -2 (2k - E0). A constant trial state gives
E0 <= k, so the curvature there is at most -2k: negative for every k > 0.
"""
import numpy as np

n = np.arange(-60, 61)
hop = np.eye(len(n), k=1) + np.eye(len(n), k=-1)
for k in (1, 2, 5, 10, 100):
    e = np.linalg.eigvalsh(np.diag(n**2.0 + k) - k / 2 * hop)
    print(f"k={k:4}  gap={e[1] - e[0]:7.3f}  curvature at far point={-2 * (2 * k - e[0]):9.3f}")
