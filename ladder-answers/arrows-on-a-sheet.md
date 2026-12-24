# Key: arrows on a sheet

- **A.** Yes. For $N=3$ the fading is exponential at **every** $\beta>0$.
- **B.** No. For $N=2$ it is exponential at small $\beta$ but only a power law at large $\beta$. This is the Berezinskii-Kosterlitz-Thouless transition.
- **C.** Rotations of a circle commute, and rotations of a sphere do not. Any argument that never uses $N\ge3$ must be wrong, because B is a counterexample. The place where it shows: the stiffness drops by about $\tfrac{N-2}{2\pi}$ per unit of log-distance (a physics calculation, not a theorem).
- **D.** Predicted: $m(\beta)\approx C\,\beta\,e^{-2\pi\beta}$. This is the inverse of the correlation length $\xi\approx C'\,e^{2\pi\beta}/(2\pi\beta)$. It is a physics prediction, not something the proofs in A give.
- **E.** $\beta$ must grow like $\tfrac{1}{2\pi}\ln(1/a)$, plus $\tfrac1{2\pi}\ln\ln(1/a)$ and a bounded term. The row of magnets also had a logarithm, with $\tfrac12$ in place of $\tfrac1{2\pi}$. If D is right, a gap above zero on every grid can have a finite limit in real units, but only if the dial is turned at the right speed.

**Twists** (worked out by the grader before it read the attempt; the solver agreed. No human expert has checked them.)

- **T1.** $\lambda>0$: at large $\beta$ the arrows lock along one axis and $\langle s^z_xs^z_y\rangle$ stays above a fixed positive number. This is a known kind of theorem from the 1970s. $\lambda<0$: only a power law at large $\beta$, like $N=2$. A [2026 preprint](https://arxiv.org/abs/2610.16824) claims this for every fixed small $\lambda<0$. "Expected" also gets full marks.
- **T2.** The exact symmetry under all rotations, in a way that cannot be stable uniformly in $\beta$. At one fixed $\beta$ a small enough $\lambda$ is harmless, according to [another 2026 preprint](https://arxiv.org/abs/2611.01532).
- **T3.** Predicted: $m\approx C_N\,\beta^{1/(N-2)}e^{-2\pi\beta/(N-2)}$. The first term of the beta function gives the exponential, the second gives the power. At $N=2$ both terms vanish and the formula says nothing.

**How settled is A?**
- [Ding, Huang and Yang, arXiv 2611.04908](https://arxiv.org/html/2611.04908v1) (November 2026) prove it for all whole numbers $N\ge3$. This is a preprint by human mathematicians, who disclose small uses of AI tools and say their proof is independent of OpenAI's.
- [OpenAI, October 2026](https://github.com/openai/math/blob/main/lean/docs/215.md). The statement checked in Lean: for $n\ge3$, on every finite piece of the square grid with free edges and couplings at most $\beta$, correlations are at most $Ae^{-m|x-y|}$. The infinite-size limit is not part of that checked statement. This is the statement that matches the question: as far as our page reader shows, the free-edge bound of Ding, Huang and Yang covers only points in the inner half of the box.
- We found no journal review of either. We checked neither proof.

**The ungraded question.** OpenAI also claims a continuum limit of the $N=3$ model with a gap. A [tracking page](https://vibemathed.com/problem/o3-sigma-model-continuum-limit-mass-gap) lists it as unreviewed, with no Lean check, and relying on another unreviewed paper.

**Other sources**
- B: Fröhlich and Spencer (1981), as described in [arXiv 2110.09465](https://arxiv.org/pdf/2110.09465.pdf). We could not read the original's text.
- D: [arXiv hep-lat/9411009](https://arxiv.org/pdf/hep-lat/9411009), eq. 1. Some authors have [disputed](https://www.arxiv.org/pdf/hep-lat/9502019) how well computer runs confirm it.
