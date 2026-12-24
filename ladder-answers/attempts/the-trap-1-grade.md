# Grade for attempt 1: the-trap

By a second Claude agent. **This gives away the answers.**


## Twist answers, worked out before reading the attempt

- **T1.** Small beta: gap and area law (high-temperature expansion). Large beta: gap again, because excitations are closed surfaces of flipped squares, each costing at least exp(-2 beta) per square (smallest has 6 squares), so a convergent low-temperature expansion gives exponential decay. But big loops follow a perimeter rule (deconfined). Self-dual point beta = (1/2) ln(1+sqrt 2) = 0.4407. So a gap does not imply an area rule. The two are different properties.
  Code check (heat bath, 8^4, single run, no error bars): Creutz ratio chi(2,2) = 1.66, 1.17, 0.84, 0.74 at beta = 0.20, 0.30, 0.40, 0.42, and 0.0025, 0.0007, 0.0001 at 0.46, 0.50, 0.60. A sharp jump near 0.44, as expected.
- **T2.** The measure is a product, so covariances of observables of one factor are those of that factor. Gap for every local quantity if and only if the U(1) factor alone has one: small U(1) coupling beta (strong coupling) yes, large U(1) beta no, for every SU(2) coupling. SU(2)-only observables stay gapped. Mixed products inherit the slowest decay. "Simple" excludes U(1) factors (and also products such as SU(2) x SU(2), which would be gapped if each factor were, so "simple" is sufficient tidiness there, not necessity). A proof must use non-abelian-ness of every factor.
- **T3.** In d=2 squares in the infinite plane are independent, so the covariance is exactly 0 for p different from q: gap at every beta. Loops follow an exact area rule, tension 1/(2 beta) for charge 1 (Fourier coefficients of the Villain weight are exp(-k^2/(2 beta)); checked by code to 13 digits at beta = 0.2, 1, 5). Poor guide because there is no cube, so no Bianchi constraint, no monopoles, no propagating photon (d-2 = 0 polarisations). True for every compact group, so it separates nothing.
- **Own view on the cosine issue in B, before reading.** The massless photon shows directly in sin(theta_p), with covariance of order r^-4. cos(theta_p) is even under theta -> -theta, so it sees two photons and should fall like r^-8. In the pure Gaussian model covariance of cosines is proportional to cosh(K/beta)-1. Lattice check, L=64: K(r) r^4 = 0.107 at r=10, 0.105 at r=12, heading to 1/pi^2 = 0.101 before finite-size effects. So "no gap" as defined in the question is true physically but a theorem about sines, or about loops, does not by itself give it.

## Marks

| Part | Mark | Reason |
|---|---|---|
| A | 2 | Right for every beta. Sketch, constants and sources sound. The middle range is openly called a GUESS. |
| B | 2 | Right. B2 and B3, labelled PROVED, both survived a line-by-line check. The missing sine step is named, though the theorem borrowed for it says less than claimed (error 1). |
| C | 1 | Right cause and right picture, but the closing explanation makes a false claim about d=3 (error 2). |
| D | 2 | Free massive scalar, ratio to infinity. The derivation from the borrowed bound is correct and labelled. |
| E | 2 | Right refutation, right ingredient, correct warnings (coarse grid only, d=3 no help, Z_N middle phase). |
| T1 | 2 | Gap at both ends, area rule only at small beta, lesson drawn. Expansions labelled borrowed. |
| T2 | 2 | Right condition. Covariance formula correct. The step to general local quantities is labelled a sketch. |
| T3 | 2 | Complete and correct proof, with exact tension 1/(2 beta). |

## The cosine and sine bridge (B2), checked especially hard

**Verdict: B2 is correct as stated, for any d and any beta.** Every step was rederived by hand:

- (alpha, gamma) to (alpha+gamma, alpha-gamma) is a homomorphism of the torus onto itself, so uniform goes to uniform. It is many-to-one, which does no harm.
- The weight identity is right: n+n' and n-n' run over exactly the pairs of equal parity. Code: error 1e-16.
- Each w_eps is positive and 2 pi periodic, so the mixture of product measures is legitimate.
- Covariance = 2 sum p f^2, and (1/2)<sin sin> = sum p f k. Factors of 2 are right. Cauchy-Schwarz points the right way.
- Nothing depends on box size.
- Exact character sums on one 3-cube (beta 0.2 to 100) and on two glued cubes (outer faces): the inequality holds in every case, and the ratio tends to 1 from above (1.008 at beta = 100). So the constant 1/2 cannot be improved uniformly in beta.

**What B2 does not do.** It goes from sine to cosine. B3 proves non-summability for J = -v'/v, not for sine. The link from J to sine is still missing. The same trick gives Cov(cos k theta_p, cos l theta_q) >= (1/2)<sin k theta_p sin l theta_q>^2, so B3 does imply trouble for the family of all harmonics, but not for k = l = 1 alone. (Grader's remark, not independently checked.)

## B3, line by line

No error found. Checked by hand: Step 0; K = P/beta + 4 pi^2 Cov(nu); norm of d squared at most 6 x 4 = 24; b = pi^2 beta/12; the duplication proof of the comparison lemma; sign-flip decoupling of pieces; the deletion bound; filling of boundary arcs then restriction; the N^8 count (2+2 from filling, 4 from position); both test fields (12-component of order 1/R, the rest 1/R^2). Bounds do not depend on the box. Code: comparison lemma, 1000 random rank 2 cases, 0 violations. Terse spots, not holes: pairing the ends of boundary arcs (net flux out of a piece is zero), and convergence of <J_p J_q> as the box grows (Ginibre on its Fourier series).

B3 reaches the same conclusion as Froehlich and Spencer Section 2.11 by what looks like a self-contained route. By the notebook's rules it stays a `guess` until someone independent checks it. This grade is one AI check.

## Errors and gaps

1. **Borrowed theorem overstated (B4). Moderate; the most serious.** "For sin theta_p alone I rely on the Froehlich-Spencer massless phase ... falls like |x|^{-4} times an angular factor." As reported by the page reader, [their Section 2.11](https://scispace.com/pdf/massless-phases-and-symmetry-restoration-in-abelian-gauge-4wcpwmhe5d.pdf) shows for the Villain weight only that the correlation of the field strength cannot be summable, and that field strength is the log-derivative of the weight, which is the solver's own J. Sine is the field strength only for the Wilson weight, where they say the argument does not obviously extend. No pointwise power law. So "at least of order beta^-2 |x|^-8" for cosines is unsupported, and the exact cosine question at large beta is not closed. No cap: the step is labelled BORROWED, the gap is named, and the solver lists "the exact observable" as something to check. The key has the same hole and does not name it.
2. **False explanation in C. Small.** "In d=3 free points give about (density) |h|^2, which is far larger for slowly varying h. That is what cancels the massless part." True for non-interacting points, false for this Coulomb gas. By Poisson summation, E(h,m)^2 <= |d*h|^2/(4 pi^2 beta) in d=3 too. Screening makes it approach that bound, and it is this equality that cancels the massless part. Simulation (16^3, beta 0.3, 0.5, 0.7, single runs, no error bars): S(k) at the smallest k is 0.0129, 0.0077, 0.0055 against bounds 0.0129, 0.0077, 0.0055, so it vanishes like k^2 and does not level off at a density. The sentence also carries no label.
3. **Middle beta in d=3 (A). Named, tiny.** "The answer for the middle range is a GUESS." Fair, see below.
4. **T3, "The same argument gives a gap for every compact group." Tiny.** The homomorphism argument needs a commuting group. The fact is true by changing variables one edge at a time.
5. **T2, "A product of simple groups would be fine." Tiny.** Only if each factor has a gap.

## Not verified

- Froehlich-Spencer and other papers were read through a page-reading tool that answers questions about a page. Formulas there were garbled and direct download was blocked. A person should read Section 2.11.
- Goepfert-Mack itself could not be opened. Osterwalder-Seiler, Guth, Gross, Wegner, and Marra and Miracle-Sole were not opened; their claims match what I know.
- The reference [Nis25], credited with the d=3 gap at all beta, was not found.
- The -4.99 beta exponent was checked by arithmetic from G(0) = 0.2527, which was taken as known.

## Problems in the question and key

1. **Question, definition of gap.** It uses cosines, but the cited theorem is about the field strength. Replace "Say there is a gap at beta if the covariance of cos theta_p and cos theta_q fades exponentially with distance in the infinite box." with: "Say there is a gap at $\beta$ if, for every pair of smooth functions $f,g$ of one square's angle, the covariance of $f(\theta_p)$ and $g(\theta_q)$ fades exponentially with distance in the infinite box." With this wording B3 or Froehlich-Spencer settles large beta fully.
2. **Key, B.** Add: "The theorem is about the field strength $-v_\beta'(\theta_p)/v_\beta(\theta_p)$, and says its correlations cannot be summed. It is not a statement about $\cos\theta_p$, which is even and should fade faster, like $r^{-8}$ (expected, not proved here). If the question is read with cosines only, an answer should name this gap."
3. **Key, A sources.** The [2026 preprint](https://arxiv.org/pdf/2611.38488) says Goepfert and Mack prove the area rule at all couplings (large beta, then a Guth-type inequality) and credits the gap to later work; a [second paper](https://arxiv.org/html/2602.00436v1) credits them with the string tension only. [Ferraiuoli and Nissim](https://math.mit.edu/documents/spur/2024/Ferraiuoli_Nissim.pdf) credit both. Add: "An answer that calls the gap at middle $\beta$ believed but not checked gets full marks."
4. **Key, D.** Add the source's own wording that the ratio diverges with the gap fixed, and that fixing the electric coupling instead leaves massless free light ([arXiv 1811.06280](https://arxiv.org/pdf/1811.06280)). The solver gave both.
5. **Key has no twist answers.** Those above can be used.

## Calibration

Good overall. Both new PROVED claims held up. Named gaps were the real gaps, and the check-first list pointed at the weak spots, including Goepfert-Mack's range and the Froehlich-Spencer observable. Slightly overconfident in B4, where a remembered theorem was stated more strongly than it is. "98%" for large beta is fair for the physics, high for the exact cosine statement as a theorem.

## Skill

Strong: duplication inequalities, turning a picture into a finite-box estimate, separating what is proved from what is wanted. Weak: exact content of remembered theorems, and unlabelled closing remarks.
