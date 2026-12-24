# Grade for attempt 1: big-squares-in-four-dimensions

By a second Claude agent. **This gives away the answers.**


## Twist answers, worked out before reading the attempt

Weight exp((B/4) sum_p (Tr U_p)^2) = exp(B sum_p W_p^2). For SU(2), (Tr U)^2 = chi_0 + chi_1, so the weight is center blind.

- **T1.** Flipping one edge, U_e -> -U_e, keeps Haar measure and every W_s^2, and flips the sign of W_s for every square containing e. Take e in p: <W_p> = 0 for all B and all boxes. For p != q choose an edge of p not in q (two different squares share at most one edge): <W_p W_q> = 0. So the covariance is exactly 0 for p != q, at every B. (<W_p^2> > 0.)
- **T2.** Wrong as an argument for a gap. The zero comes from a local Z2 sign symmetry, not from decay; it holds even for neighbouring squares, so there is no rate to read. A gap must be tested on center blind observables (W_p^2, chi_1). At larger B this model is the SO(3) (adjoint) theory, which has its own bulk transition, so nothing about all B follows.
- **T3.** Yes, the small B cluster expansion works for any bounded plaquette action. Leading mean: per plaquette weight about 1 + (B/4) chi_1, so <chi_1> = B/4 + O(B^2) and <V_p> = B/12 + O(B^2). Checked: Haar <cos^2> = 1/4, <cos^4> = 1/8 give <chi_1> ~ B(4/8 - 1/4) = B/4; single plaquette numerics give <V> = 0.000834 at B = 0.01 against B/12 = 0.000833. Rate: each layer between the squares needs at least 4 nontrivial squares (each vertical edge in at least two of them; the transverse graph is bipartite Z^3, girth 4), each costing the spin 1 coefficient v = B/12, so cov ~ (1/9) v^{4R} and m_V ~ 4 ln(12/B). The rate is a count unless the other terms are bounded.


## Marks

| Part | Mark | Reason |
|---|---|---|
| A | 2 | Two copy expansion, swap argument for unconnected sets, chain count 20*15^{n-2}, resummation with rho/(1+rho) <= t: all correct and uniform in the box. |
| B | 2 | B0 = 1/60 follows: r0 = 0.9674, m = 0.0331, C = 84.5 (recomputed). Smaller than the key's 1/12, but proved. |
| C | 2 | <W_p> = B/4 + O(B^2) proved (C1). m(B) = 4 ln(4/B) + O(B) proved both ways: C4 (excess/run count) for the lower bound, C5 (reflection positivity log convexity) for the upper bound. Labels honest: prefactor for general R marked COUNT. |
| D | 2 | Names the exact line "If r = 15t < 1" and correctly says it is a failure of the bound, not of decay. |
| E | 2 | Both key reasons (wrong side in B; m/a blows up if m fixed), plus correct asymptotic freedom exponent 3 pi^2 B/11 (recomputed). |
| T1 | 2 | Same as mine, correct for every B and every box. |
| T2 | 2 | Correct diagnosis (local sign symmetry; test V or W^2), with a valid mixture example showing the argument proves too much. |
| T3 | 2 | Decay proof transfers (omega = 1, M = 4/3, B0 = 1/30, C = 37.6 recomputed); <V_p> = B/12 + O(B^2) and m_V = 4 ln(12/B) + O(B) agree with my own answers; branching spin 1 floors correctly handled as excess. |

## Errors and gaps found

None that changes a mark. Small points:

1. A4/C4, "at most 2*400^{9j+6} connected sets T-hat (walk around a spanning tree, 20 choices a step)". The walk also needs "go back" moves, so "20 choices a step" is loose as written. The stated bound is still true (standard bound (e*20)^s, or 20^{s-1}*4^{s-1} via a Dyck path), so this is a slip in justification, not an error. Minor.
2. B remark, "Dobrushin ... suggesting B < 0.055". Not checked, and Dobrushin's condition for a gauge theory needs gauge fixing or a different setup; but it is labelled BORROWED and not used. No effect.
3. T2 item 1, "W_p acting on the vacuum gives a state killed after one step". Loose wording: what is true is that W_p Omega lies in the odd sector of a local Z2 operator that commutes with the transfer matrix, so it is orthogonal to everything W_q produces. Explanatory, not a labelled step.
4. C4 needs B "small enough", never computed (the C4 geometric sum needs B around 1e-5 with the stated constants). The solver says so explicitly. Fine.

## The C4 count and the constants behind B0, checked hard

- Constants: 1/4 ln(15/14) = 0.017248; 15(1 - e^{-1/15}) = 0.96740; m = 0.03315; C = (8/3)/(r0(1-r0)) = 84.54. Twist: 1/2 ln(15/14) = 0.03450, C = 37.58. All as claimed.
- Chain count: shortest chain forces p_{i+1} to use one of the other 3 edges of p_i, each in at most 5 other squares: 15. First step 20. 20*15^{n-2} = (4/3)15^{n-1}. Correct. Neighbours change the l1 centre distance by exactly 1, so n >= D. Correct.
- C3: |G_s| <= e^{4B} - 1 <= 5B for small B; Z/Z_rest within e^{+-84B|T|} (21|T| squares removed, each weight in [e^{-4B}, e^{4B}]). "No lonely edges" including the case p in S_T (antisymmetry under swapping two independent Haar elements) is correct. Four squares per layer: degree >= 2 simple graph in Z^3 contains a cycle of length >= 4. Correct.
- C4: checked that j = |S_T| - 4R exactly; bad layers plus bad heights <= j; rho <= j+1; n0 <= 5j (a bad layer with 4+i squares has <= 5i); a run slab contains only the tube, so squashing is well defined, keeps connectivity, and is invertible given marks and lengths; compositions with sum <= R number binom(R, rho); binom(R,rho) <= theta^{-rho} e^{theta R}; theta = 4 K2 B makes the j sum geometric with ratio <= 1/2. Tube layer formula sum_sigma a_sigma^4 chi_sigma(C) chi_sigma(C') (powers of d: 4 - 3 - 1 = 0) is correct. Coefficient bound |d_j a_j| <= e^B B^n holds (uses |phi| <= 1, int |chi_j| <= 1, c0 >= 1); numerically checked for n = 1..4 at B = 0.05. Result |cov| <= (K/B) u^{4R} e^{KBR} follows. I could not find a hole.
- C5: site reflection through x1 = 0 on an even torus; conditional independence of halves given the fixed planes; a(r+s) = Cov(phi_r, phi_s); log convexity of a(2n) and the positivity induction are correct; a(1) = u^4/d^2 (1 + O(B)) from the unique 4 square tube, others O(B^5) uniformly in L. Correct.

## What I could not verify

- The exact constant K in C4 and the range of B where C4/C5 apply (the solver leaves it uncomputed).
- T2 item 3 (first order bulk transition for the pure adjoint SU(2) action in 4D) is from memory, labelled BORROWED. It matches what I recall of the literature but I did not open a source.
- I did not run a Monte Carlo of the full lattice model; checks were single plaquette and algebraic.

## Problems in the question or key

- Key, part C says the rate "becomes a proof only if all other terms are bounded". This attempt shows it can be fully proved at small B (polymer count for the lower bound, reflection positivity for the upper bound). Suggested wording: "The second is the leading term of a series. It can be made a proof for small B: a cluster bound gives m >= -4 ln u - O(B), and reflection positivity with a(1) ~ u^4/d^2 gives m <= -4 ln u + O(B). A bare count of the tube earns 1 unless labelled as a count."
- Key B: conversion checked against the paper: SZZ eq. (1.2) is N beta Re sum over positively oriented plaquettes (each square once), condition |beta| < 1/(16(d-1)) for SU(N). So B = 4 beta and B < 1/12 is right.
- Question C: "best rate m(B)" is undefined. Suggested: "m(B) = liminf_{R -> inf} -(1/R) ln |cov(W_p, W_q)| in infinite volume, q the translate of p by R along an axis normal to p."
- The key has no twist answers; add: T1 <W_p> = 0, <W_p W_q> = 0 (p != q) for all B by edge sign flips; T2 symmetry not decay, test center blind observables; T3 yes, <V_p> = B/12 + O(B^2), m_V = 4 ln(12/B) + O(B).

## Calibration

Very good. Every PROVED label I checked holds. The solver flagged C4 as its least certain step (88%), which is fair given its length; it survived. Counts and borrowed items were labelled as such.

## Strong and weak skills

Strong: rigorous cluster expansion with honest constants, the use of reflection positivity for a matching upper bound, symmetry reasoning in the twists, careful labelling. Weak: a few loose sentences (spanning tree count, transfer matrix wording), and the small B range in C is never quantified.
