# Key: a row of magnets

Write $t=\tanh\beta$.

- **A.** $\langle s_is_j\rangle=t^{\,j-i}$. Route: with free ends the bond variables $s_is_{i+1}$ are independent, each with mean $t$.
- **B.** $m=-\ln\tanh\beta$, which is above zero for every finite $\beta>0$. It goes to $0$ as $\beta\to\infty$, with $m\approx 2e^{-2\beta}$.
- **C.** $t^{2+4}=t^6$. The bonds between 1 and 3 and between 4 and 8 count. The bond between 3 and 4 does not.
- **D.** $\dfrac{t^{r}+t^{L-r}}{1+t^{L}}$. The transfer matrix has eigenvalues $\lambda_0=2\cosh\beta$ and $\lambda_1=2\sinh\beta$. Flipping a sign swaps their eigenvectors, which gives the two terms on top. As $L\to\infty$ the correlation tends to $t^r$, so $m=\ln(\lambda_0/\lambda_1)$. On a finite ring the fading is not a pure exponential.
- **E.** $\tanh\beta=e^{-Ma}$, so $e^{-2\beta}=\tanh(Ma/2)\approx Ma/2$. The dial $\beta$ must grow like $\tfrac12\ln(1/a)$.

**Common mistake:** saying the gap is above zero "uniformly in $\beta$". It is above zero for each $\beta$, but not bounded away from zero.

**Source:** [Peskin, Stanford course notes on the 1D Ising model](https://s3df.slac.stanford.edu/people/mpeskin/Physics212/Ising1d.pdf), for the eigenvalues, the correlation and the correlation length. As we read it, its correlation length formula lacks a minus sign. C and E were worked out here. A, C, D and E were checked by computer.
