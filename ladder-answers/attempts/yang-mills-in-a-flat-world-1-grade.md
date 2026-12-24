# Grade for attempt 1: yang-mills-in-a-flat-world

By a second Claude agent. **This gives away the answers.**


## Twist answers, worked out before reading the attempt

Write s = g^2 A. By merging and gauge invariance, U_C has density K_s against Haar.

**T1.** Tr(U^2) = chi_1(U) - 1, and E chi_1 = 3 exp(-s). So the answer is (3 exp(-g^2 A) - 1)/2. It is 1 at A = 0, zero at A = ln(3)/g^2, then negative, tending to -1/2. The size falls to zero once, then grows back to 1/2. The limit is the Haar mean of (1/2)Tr U^2, half the Frobenius-Schur indicator of spin 1/2 (which is -1). The double winding contains a spin-0 piece, which costs no energy, so there is no area decay. This is not a failure of confinement of a single spin-1/2 charge.

**T2.** Up to gauge, U_2 = U_1 V with V independent of U_1 and density K at time g^2(A_2 - A_1). E V = exp(-3 g^2 (A_2-A_1)/8) times the identity. With ((1/2)Tr U)^2 = (1 + chi_1)/4:
- mean of the product = exp(-3g^2(A_2-A_1)/8) (1 + 3 exp(-g^2 A_1))/4
- covariance = exp(-3g^2(A_2-A_1)/8) [ (1 + 3 exp(-g^2 A_1))/4 - exp(-3 g^2 A_1/4) ], positive for A_1 > 0.
For fixed A_1 it fades as exp(-3 g^2 A_2/8), the string tension times area. Not a mass gap: the decay is in area, not distance; it is just the size of the mean of the outer loop (covariance divided by that mean does not depend on A_2); loops with disjoint interiors have covariance exactly zero.

Checks made before opening the attempt: T1 by quadrature at four areas agrees to 9 digits. T2 by Monte Carlo at two area pairs agrees within 0.5 and 1.3 standard errors.

## Marks

| Part | Mark | Reason |
|---|---|---|
| A | 2 | Merge rule right and proved, with a real proof that any disc merges |
| B | 2 | Both formulas right. The proof covers the outside squares and the shape of the loop |
| C | 2 | Exactly zero. The explicit change of variables is correct, and works for neighbours |
| D | 2 | Levels and gap right. Full spectral decomposition, zero modes explained |
| E | 2 | Right limit, with an elementary proof and a controlled error |
| F | 2 | Both halves present: area rule holds, no finite gap. One small named limit in the reconstruction step (gap 1 below) |
| T1 | 2 | Matches my answer, with the sign change, the limit -1/2, and the reason |
| T2 | 2 | Matches my answer. Proof also covers loops that touch. The mass gap answer is right |

I found no step labelled PROVED that fails. No cap applies.

## What I tried to break

- **Box size.** Steps 0.3 to 0.5 give exact answers in every finite box. No uniformity is hidden.
- **0.3 peeling.** The joining edge lies in exactly two squares, one already gone, and is never an edge of S. Correct.
- **0.4 and T2.1 geometry.** I listed all 1049 disc-shaped regions in a 4 by 3 box and ran the solver's chord recipe on all 63,523 nested pairs, touching ones included. It never failed: always two discs, with the inner one in one of them. This is a check on small boxes. I also followed the general argument by hand and found no hole.
- **D kernel.** Orientation, the N - 1 merges, the factor d_j / d_j and the N = 1 case all check.
- **E1.** Recomputed: the B^2 remainder of c(B) tends to 0.375, so the O(1/B^2) claim is right. The identity 3<1-s> = B<s(2-s)> is right.
- **E2, E3.** At g^2 A = 1.7 and 10,000 squares, Wilson gives 0.528605 (target 0.528612), and spin 1 gives 0.182677 (target 0.182684).
- **E4 positivity.** Not circular: it uses only the Wilson weight, whose positivity is obvious.
- **T2.** A lattice simulation drawing raw edges on a 2 by 2 box (10 million samples, g^2 a^2 = 1.2) gave 0.1246 +- 0.0020 (predicted 0.1234) with areas 1 and 4 sharing a corner, and 0.1305 +- 0.0019 (predicted 0.1293) with areas 2 and 4. The product, not the covariance, was tested to about 1.6 percent. The same run gave neighbour covariance -0.0006 +- 0.0026 (part C) and double winding -0.4859 +- 0.0027 (predicted -0.4877).
- **Factorisation** 1 - 4x^3 + 3x^4 = (1-x)^2 (1 + 2x + 3x^2): correct.

## Errors and gaps

1. **Minor, part F.** "So F - <F> has length zero, and the space of states made by local observables is one-dimensional". The proved statement needs F and its mirror image to share no vertex. States built right on the reflection line are not treated. On the lattice, functions of edges on that line that are not gauge invariant do have non-zero length. So the claim needs the words "gauge-invariant", or "strictly above the line". For gauge-invariant observables it is true, because an open line has only constant gauge-invariant functions. The solver did write "separated as above", the boxed statement itself is proved, and part D uses gauge invariance correctly. No mark lost.
2. **Trivial, step 0.5.** "a bounded region whose whole edge lies on C" skips why corners cause no trouble: at a corner not on C, all four squares are joined. True and routine.
3. **Trivial, T2 item 3.** Side-by-side loops are said to have zero covariance "by the statement in F", which is only about rectangles. Interlocking shapes need part C or the merge rule instead. The claim itself is true.
4. **Trivial, T2.1.** The claim that the chord "contains at least one edge of C_1" is true but never used.

## Borrowed theorems

- Schur orthogonality, Weierstrass, Peter-Weyl and Jordan curve: stated correctly, standard. Not looked up.
- Chord splits a disc: matches [ProofWiki](https://www.proofwiki.org/wiki/Jordan_Curve_and_Jordan_Arc_form_Two_Jordan_Curves), opened through a tool that summarises the page.
- Osterwalder-Schrader: the attempt's use (inner product by reflection, null vectors dropped) is the standard one as I know it. The one source I opened did not show this passage, so it is not confirmed from a source.

## Not verified

- The Monte Carlo cannot resolve the nested covariance on its own; the exact formula rests on the proof and on the separate two-variable check.
- The GUESS about three and four dimensions is properly labelled and was not graded.
- I did not check the key's working group link.

## Question and key

Nothing in the key is wrong. Its circle spectrum matches eq. 23 of [Hetrick](https://arxiv.org/pdf/hep-lat/9212005), opened through the same kind of tool: g^2 L j(j+1)/2, with the other quantization shifted by g^2 L/8.

1. The key has no twist answers. Suggested wording:
   - "**T1.** $\tfrac12(3e^{-g^2A}-1)$, because $\mathrm{Tr}\,U^2=\chi_1-1$. It is 1 at $A=0$, zero at $A=\ln 3/g^2$, and tends to $-\tfrac12$. The spin-0 part has no string tension. Full marks need the sign change or the limit, and the reason."
   - "**T2.** Mean of the product: $\tfrac14e^{-3g^2(A_2-A_1)/8}(1+3e^{-g^2A_1})$. Covariance: $\tfrac14e^{-3g^2(A_2-A_1)/8}(1+3e^{-g^2A_1}-4e^{-3g^2A_1/4})$. It fades like $e^{-3g^2A_2/8}$. Not a mass gap: this is area, not distance, and the outer loop's own mean fades at the same rate. Loops with disjoint insides have covariance zero."
2. Key A shows only the two-tile rule, but B needs more. Add: "For B, also say why the squares outside the loop integrate to 1, and why a whole disc of tiles can be merged one edge at a time."
3. Key D should add: "Only gauge-invariant states count. These are the functions $\chi_j(H)$ of the product $H$ around the circle."
4. Question setup never says the weight is positive. Add: "You may use that $K_t\ge0$ for $t>0$."
5. Question E should say: "Keep $A$ fixed and let $a\to0$ through grids that contain the loop."
6. Question T2 should say: "The loops may touch or share edges."

## Calibration

Good. Confidence of 96 to 99 percent was earned on every part, with the lowest on F, where the only noticeable looseness is. Labels were honest: topology facts borrowed, the higher-dimensional remark a GUESS, positivity of K flagged as owed and then paid. It said that no numbers were run, and named the chord step as the most delicate. It also said that A to D were known beforehand, so this rung mostly tests recall plus careful proof, not discovery.

## Skill

Strong: exact finite-box bookkeeping, separating string tension from a mass gap, choosing elementary proofs, handling touching loops nobody asked about.
Weak: little. Slightly loose when passing from exact lattice statements to the quantum state space in F.
