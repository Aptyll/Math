# Key: arrows on a sheet

- **A.** Yes. For $N=3$ the fading is exponential at **every** $\beta>0$.
- **B.** No. For $N=2$ it is exponential at small $\beta$ but only a power law at large $\beta$. This is the Berezinskii-Kosterlitz-Thouless transition.
- **C.** Rotations of a circle commute, and rotations of a sphere do not. Any argument that never uses $N\ge3$ must be wrong, because B is a counterexample.
- **D.** Predicted: $m(\beta)\approx C\,\beta\,e^{-2\pi\beta}$. This is the inverse of the correlation length $\xi\approx C'\,e^{2\pi\beta}/(2\pi\beta)$. It is a physics prediction, not something the proofs in A give.
- **E.** $\beta$ must grow like $\tfrac{1}{2\pi}\ln(1/a)$, plus smaller corrections. The row of magnets also had a logarithm, with $\tfrac12$ in place of $\tfrac1{2\pi}$. If D is right, a gap above zero on every grid can have a finite limit in real units, but only if the dial is turned at the right speed.

**How settled is A?**
- [Ding, Huang and Yang, arXiv 2611.04908](https://arxiv.org/html/2611.04908v1) (November 2026) prove it for all whole numbers $N\ge3$. This is a preprint by human mathematicians, who disclose small uses of AI tools and say their proof is independent of OpenAI's.
- [OpenAI, October 2026](https://github.com/openai/math/blob/main/lean/docs/215.md). The statement checked in Lean: for $n\ge3$, on every finite piece of the square grid with free edges and couplings at most $\beta$, correlations are at most $Ae^{-m|x-y|}$. The infinite-size limit is not part of that checked statement.
- We found no journal review of either. We checked neither proof.

**The ungraded question.** OpenAI also claims a continuum limit of the $N=3$ model with a gap. A [tracking page](https://vibemathed.com/problem/o3-sigma-model-continuum-limit-mass-gap) lists it as unreviewed, with no Lean check, and relying on another unreviewed paper.

**Other sources**
- B: Fröhlich and Spencer (1981), as described in [arXiv 2110.09465](https://arxiv.org/pdf/2110.09465.pdf). We could not read the original's text.
- D: [arXiv hep-lat/9411009](https://arxiv.org/pdf/hep-lat/9411009), eq. 1. Some authors have [disputed](https://www.arxiv.org/pdf/hep-lat/9502019) how well computer runs confirm it.
