# Attempt 1: a row of magnets

Made 2026-12-23 by a fresh Claude agent that was given only the problem text and used no tools to solve it. Lightly condensed for layout. **This gives away the answers.**

**Recognition.** The agent said it knew this problem from memory (the one-dimensional Ising model) and knew the answers in advance.

Notation: $t=\tanh\beta$, so $0<t<1$ for finite $\beta>0$.

**A.** Set $b_k=s_ks_{k+1}$. The map $(s_1,\dots,s_n)\mapsto(s_1,b_1,\dots,b_{n-1})$ is a bijection and the weight becomes $\prod_k e^{\beta b_k}$. So the $b_k$ are independent with mean $t$. Since $s_is_j=b_i\cdots b_{j-1}$, we get $\langle s_is_j\rangle=t^{j-i}$. *Marked proved.*

**B.** $m=-\ln\tanh\beta$. It is positive for every finite $\beta>0$. It is strictly decreasing with limit $0$. With $x=e^{-2\beta}$, $m=\ln\frac{1+x}{1-x}=2x+\tfrac23x^3+\dots$, so $m\sim2e^{-2\beta}$. *Marked proved.*

**C.** $s_1s_3=b_1b_2$ and $s_4s_8=b_4b_5b_6b_7$. These are six distinct bonds, so the answer is $t^6$. *Marked proved.*

**D.** Take $L\ge3$. Let $T(s,s')=e^{\beta ss'}$, with eigenvectors $v_\pm=(1,\pm1)/\sqrt2$ and eigenvalues $\lambda_+=2\cosh\beta$, $\lambda_-=2\sinh\beta$. Then $Z=\lambda_+^L+\lambda_-^L$. With $S=\mathrm{diag}(1,-1)$, which swaps $v_+$ and $v_-$, $\langle s_is_{i+r}\rangle=\mathrm{Tr}(ST^rST^{L-r})/Z=\frac{t^r+t^{L-r}}{1+t^L}$. As $L\to\infty$ this tends to $t^r$, so $m=\ln(\lambda_+/\lambda_-)$, the spacing between two levels of $H=-\ln T$. On a finite ring the correlation is $\cosh(m(L/2-r))/\cosh(mL/2)$, not a pure exponential. *Marked proved.*

**E.** Inverting $2\,\mathrm{artanh}(e^{-2\beta})=Ma$ gives $e^{-2\beta}=\tanh(Ma/2)\approx Ma/2$, so $\beta=\tfrac12\ln\frac{2}{Ma}+O(a^2)$. If only $m/a\to M$ is asked, the same leading law follows. *Marked proved.*

**Holes named by the agent.** None. It noted that nothing here is new, and that the gap result says nothing by itself about higher dimensions.
