# Key: Yang-Mills in a flat world

- **A.** By character orthogonality, $\int K_s(UV)K_t(V^{-1}W)\,dV=K_{s+t}(UW)$. The merged tile has the same kind of weight with the areas added. So the grid answers do not depend on $a$ at all once the area is fixed. For B, also say why the squares outside the loop integrate to 1, and why a whole disc of tiles can be merged one edge at a time.
- **B.** $\langle\tfrac12\mathrm{Tr}\,U_C\rangle=e^{-3g^2A/8}$ and $\langle\tfrac13\chi_1(U_C)\rangle=e^{-g^2A}$. In general the rate is $\tfrac{g^2}{2}j(j+1)$.
- **C.** Exactly zero. In the plane with free edges, the square variables are independent.
- **D.** $E_j=\tfrac{g^2L}{2}\,j(j+1)$ for $j=0,\tfrac12,1,\dots$. The gap is $\tfrac{3g^2L}{8}$, which goes to infinity as $L\to\infty$. Only states that respect the symmetry count: these are the functions $\chi_j(H)$ of the product $H$ around the circle.
- **E.** $\langle\tfrac12\mathrm{Tr}\,U_p\rangle=I_2(B)/I_1(B)=1-\tfrac{3}{2B}+\dots$. With $A/a^2$ squares, the product tends to $\exp(-\tfrac{3}{2B}\cdot\tfrac{A}{a^2})=e^{-3g^2A/8}$.
- **F.** No. On an endless line there are no finite-energy ripples at all, so there is no finite gap to point at. Loops obey an area rule, yet there are no particles. Full marks need both halves: the area rule holds, and it does not hand us the finite gap that the prize asks for.

**Twists** (worked out by the grader before it read the attempt; the solver agreed. No human expert has checked them.)

- **T1.** $\tfrac12(3e^{-g^2A}-1)$, because $\mathrm{Tr}\,U^2=\chi_1-1$. It is 1 at $A=0$, zero at $A=\ln3/g^2$, and tends to $-\tfrac12$. The spin 0 part has no string tension. Full marks need the limit and the reason.
- **T2.** The mean of the product is $\tfrac14e^{-3g^2(A_2-A_1)/8}(1+3e^{-g^2A_1})$. The covariance is $\tfrac14e^{-3g^2(A_2-A_1)/8}(1+3e^{-g^2A_1}-4e^{-3g^2A_1/4})$. It fades like $e^{-3g^2A_2/8}$. That is not a mass gap: the fading is in area, not distance, and the outer loop's own mean fades at the same rate.

**Sources**
- Energy levels on a circle: [Hetrick, hep-lat/9212005](https://arxiv.org/pdf/hep-lat/9212005), eq. 23, gives $g^2L\,j(j+1)/2$. The same paper gives a second quantization that differs by a constant.
- Rigorous constructions: Driver (1989), Gross, King and Sengupta (1989), Sengupta (1992) and Lévy (2003), listed at [Two-dimensional Yang-Mills theory](https://en.wikipedia.org/wiki/Two-dimensional_Yang%E2%80%93Mills_theory). We read the list, not the papers.
- That a gap must also be finite: [working group assessment](https://github.com/yang-mills-group/YM), section 1, item 4.

A, C and F are standard arguments written out here. B and E were checked by computer.
