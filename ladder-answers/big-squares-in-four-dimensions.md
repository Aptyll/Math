# Key: big squares in four dimensions

- **A.** True. Two standard routes: a convergent cluster (polymer) expansion in small $B$, or a curvature and random-motion argument. Look for a bound that is uniform in the box.
- **B.** Any correctly proved number earns full marks. For comparison, Shen, Zhu and Zhu need $|\beta|<\frac{1}{16(d-1)}=\frac1{48}$ with weight $\exp(N\beta\,\mathrm{Re}\sum\mathrm{Tr}\,U_p)$. For SU(2) that is $B=4\beta$, so $B<\tfrac1{12}$. This conversion is ours.
- **C.** $\langle W_p\rangle\approx B/4$ and $m(B)\approx-4\ln(B/4)$. The 4 comes from a square tube joining the two squares, with four new squares per step. The first is easy to prove. The second is the leading term of a known series. It becomes a proof only if all other terms are bounded. Attempt 1 claims to do that for small $B$, with a cluster bound one way and reflection positivity the other. Two AI graders found no break in it. Treat it as a guess until a person checks it.
- **D.** In an expansion: the sum over clusters stops converging, because the number of shapes grows faster than their weights shrink. In the random-motion proof: the curvature bound $K>0$ turns negative.
- **E.** Two reasons. The proof covers only small $B$, while $a\to0$ needs $B\to\infty$. And if $m$ stayed fixed in grid units, the real gap $m/a$ would run off to infinity. A finite real gap needs $m(B)\to0$ in step with $a$.

**Twists** (worked out by the grader before it read the attempt; the solver agreed. No human expert has checked them.)

- **T1.** Both are exactly 0 for every $B>0$ and $p\ne q$. Flip the sign of one edge that lies in $p$ and not in $q$: the weight does not change and $W_p$ does.
- **T2.** The covariance is zero by symmetry, so it says nothing about a gap. The same argument works for a mixture of two worlds, which never forgets. Test something the sign flip cannot see, such as $V_p$.
- **T3.** Yes, with other constants. $\langle V_p\rangle=B/12+O(B^2)$ and the leading rate is $4\ln(12/B)$, again from a tube with four squares per step.

**Sources**
- [Shen, Zhu and Zhu, arXiv 2204.12737](https://arxiv.org/pdf/2204.12737), for the mass gap, the condition on $\beta$ and the weight.
- Osterwalder and Seiler, *Gauge field theories on a lattice* (1978), for the original strong-coupling results. We could not open the paper. Its area rule is described in [Chatterjee, arXiv 2006.16229](https://arxiv.org/pdf/2006.16229), which also calls the gap easy at large coupling strength.
- [Langelage, Münster and Philipsen, arXiv 0805.1163](https://ar5iv.labs.arxiv.org/html/0805.1163), for $u=I_2/I_1\approx B/4$ and the leading term $-4\ln u$.
