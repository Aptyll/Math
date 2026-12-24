# Key: the trap

- **A.** $d=3$: a gap for **every** $\beta>0$. It becomes extremely small, roughly $e^{-c\beta}$, but does not vanish. An answer that says the middle range of $\beta$ is believed but not checked gets full marks.
- **B.** $d=4$: a gap for small $\beta$, by the same kind of proof as the rung before. **No gap for large $\beta$.** Correlations of the field do not fade fast enough to be summed, which means a massless particle, like light. The theorem (section 2.11 of the source) is about the field strength $-v_\beta'(\theta_p)/v_\beta(\theta_p)$. It is not a statement about $\cos\theta_p$ alone. The first version of this rung defined the gap by cosines only, and this key missed that. The definition now covers all smooth functions, so the theorem applies directly.
- **C.** Magnetic defects. In three dimensions they are points that spread through space at every $\beta$ and screen the field, like a salty liquid. In four dimensions they are closed loops, and at large $\beta$ long loops are too costly, so the field stays free.
- **D.** A free theory of massive particles. The string tension divided by the gap squared goes to infinity. So a gap that survives on every grid can still leave a theory with nothing interesting in it.
- **E.** The claim is false, since U(1) is a compact group and B is a counterexample. A correct proof must use something SU(2) has and U(1) lacks, such as that its elements do not commute. The coarse-grid proof does not see the difference, so it must break down somewhere for U(1).

**Twists** (worked out by the grader before it read the attempt; the solver agreed. No human expert has checked them.)

- **T1.** A gap for small $\beta$ and again for large $\beta$. Small $\beta$ gives an area rule. Large $\beta$ gives a perimeter rule, although there is a gap. So a gap and an area rule are different properties.
- **T2.** The two factors are independent, so there is a gap for every local quantity only where U(1) alone has one: small U(1) coupling $\beta$, not large, whatever the SU(2) coupling is. "Simple" shuts out such light-like factors.
- **T3.** A gap at every $\beta$, since different squares are independent and the covariance is exactly 0. In two dimensions there are no cubes, so no magnetic defects and no moving light. It is true for every compact group, so it separates nothing.

**Sources**
- $d=3$: Göpfert and Mack, *Commun. Math. Phys.* 82 (1982), 545 to 606. We could not open it. [Ferraiuoli and Nissim](https://math.mit.edu/documents/spur/2024/Ferraiuoli_Nissim.pdf), Theorems 2.6 and 2.7, credit it with both the area rule and the gap at all $\beta$. A [2026 preprint](https://arxiv.org/pdf/2611.38488) credits the gap at all $\beta$ to later work instead. The sources agree on the result, not on who gets the credit.
- $d=4$, no confinement at large $\beta$: [Guth, Phys. Rev. D 21, 2291 (1980)](https://link.aps.org/doi/10.1103/PhysRevD.21.2291).
- $d=4$, massless at large $\beta$: [Fröhlich and Spencer, Commun. Math. Phys. 83 (1982), 411 to 454](https://scispace.com/pdf/massless-phases-and-symmetry-restoration-in-abelian-gauge-4wcpwmhe5d.pdf). The full proof is for the Villain weight used in the question.
- Part D: [arXiv 1811.06280](https://arxiv.org/pdf/1811.06280), which says these conclusions can be made rigorous and cites Göpfert and Mack among others.

The pictures in C are the usual explanation, written in our words.
