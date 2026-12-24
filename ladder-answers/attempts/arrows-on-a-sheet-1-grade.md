# Grade for attempt 1: arrows-on-a-sheet

By a second Claude agent. **This gives away the answers.**


## Twist answers, worked out before reading the attempt

**T1, lambda > 0 (easy axis).** The symmetry drops from O(3) to O(2) x Z2. For beta large (depending on lambda) the discrete flip s^z -> -s^z breaks and there is long-range order. This is a theorem (from memory: Malyshev 1975; Kunz, Pfister, Vuillermot 1976; Frohlich and Lieb 1978, any fixed anisotropy, low temperature). With free edges <s_x> = 0 always, so a magnetisation statement shows nothing. The right statement is <s^z_x s^z_y> >= c > 0 for all x, y, with c not depending on the box; or a + boundary magnetisation bounded below. The transverse components should decay exponentially.

**T1, lambda < 0 (easy plane).** O(2) symmetry stays. Theorem: no long-range order at any beta (Mermin-Wagner), with an upper bound that is a power law (McBryan-Spencer type). Expected: a BKT phase at large beta with power-law decay of the xy components, so no exponential forgetting. Frohlich-Spencer 1981 is a theorem for the plane rotor (N = 2), and does not literally state this 3-component model for small fixed |lambda|. The exponential part is expected and would only become a theorem with an extra argument (given z, the angles form a rotor with random ferromagnetic couplings).

**T2.** The full, exact O(3) symmetry (that the spin has at least two independent rotation generators that do not commute, with none singled out), at each large beta. A proof that survives an arbitrarily small fixed lambda, uniformly in beta, is wrong. At one fixed beta, decay is stable for |lambda| < lambda_0(beta), but lambda_0(beta) must go to 0 (expected scale about xi^-2, that is e^{-4 pi beta} up to powers). "Compact", "continuous symmetry", "two dimensional" and "Mermin-Wagner" are each not enough.

**T3.** With t = 1/beta: dt/dl = (N-2) t^2/(2 pi) + (N-2) t^3/(4 pi^2) + ... towards long distance. So xi ~ C exp(2 pi beta/(N-2)) beta^{-1/(N-2)} and m ~ C' beta^{1/(N-2)} exp(-2 pi beta/(N-2)). Exponential from 1/b0, power from b1/b0^2 = 1/(N-2). Checked by scratch-50/rg.py. At N = 2 both terms vanish, the exponent blows up: coupling does not run in perturbation theory, line of fixed points, and what ends it is vortices (BKT), unseen by the series.

**D, E.** m ~ C beta exp(-2 pi beta). beta = (1/2pi)[log(1/a) + log log(1/a) + O(1)]. In one dimension beta ~ 1/(m a), a power.

**Correction made after grading, from sources.** My "expected only" for lambda < 0 is out of date. See "Question and key fixes".

## Marks

| Part | Mark | Reason |
|---|---|---|
| A | 2 | Right decision. Small-beta decay and the power-law bound are really proved. The hard step is labelled GUESS with three named gaps. |
| B | 2 | Right. Froehlich-Spencer and Ginibre borrowed correctly, and the boundary-condition match is named as unchecked. |
| C | 2 | Names the running of the stiffness, proportional to N - 2, and ties it to non-commuting rotations. Labelled as heuristic. |
| D | 2 | beta e^{-2 pi beta}, labelled a prediction. |
| E | 2 | Right leading term, right log log term, right comparison (1/2 against 1/(2 pi)). |
| T1 | 2 | The proof for lambda > 0 survived every check below. lambda < 0 is right and honestly labelled, but its status is out of date. |
| T2 | 2 | Exact full O(3), not stable uniformly in beta, with correct refinements. |
| T3 | 2 | Both exponents right. Remembered and worked-out terms are separated. N = 2 handled well. |

## T1, lambda > 0, line by line (labelled PROVED)

I tried to break each step and could not. This is one reader plus numerics, not an independent expert check, so on the site it should still be a `guess`.

- *Step 1.* Given |z| and the horizontal parts, the signs are a free-edge Ising ferromagnet. Correct.
- *Step 2(i).* Derivative recomputed by hand. The coefficient of cos(phi) is never positive, so cos(phi) <= 1 is used in the right direction. Neighbouring h differ by at most a factor 1 - eta. Checked on 4 million random and corner cases: dG/dt >= (lambda/2) h X always held (smallest ratio 1.095). Gain on a bad bond was at least 0.419 lambda in the sample, against the claimed 0.01 lambda.
- *Step 2(ii).* Griffiths gives the direction claimed. Integral of 1 - tanh is ln 2. The loss is summable over distance, so there is no hidden volume factor: every constant is per bond of B. This was the most likely place for hidden box dependence, and it is clean.
- *Step 2(iii).* sin(e^{-h} t) >= e^{-h} sin t by concavity. Correct. Combined (ii) bound compared with exact Ising sums on a 3 x 3 free box, 40,000 trials: never violated.
- *Step 3.* Flip bound, average over bad sets and binomial sum are correct. |S| <= 2 n^2 re-derived by hand, and confirmed by listing every two-sided connected cut for L = 2, 3, 4. The n^5 3^n count holds with a constant below 1 there.
- *Step 4.* 1/4 (1 - 1/8 - 2 eps) >= 1/8 needs eps <= 3/16, fine for large beta. The sign trick for the horizontal parts is correct.
- *Box shape.* The solver correctly restricts to squares and says why long thin boxes fail.

## Other PROVED steps checked

- A1: f/(1+f) = 1 - e^{-beta(s.s'+1)}, threshold (1/2) ln(3/2) = 0.2027, Kesten version 0.3466. Correct and uniform in the box.
- A2: factor N/2, contour shift, 4(2k+1) bonds between shells, cosh u - 1 <= u^2, final exponent kappa/2. All correct.
- E: both row formulas and the inversion are correct. ln 2/(2 pi) = 0.110.
- T3: exponents checked by rg.py. Large-N check correct. 8/e * sqrt(32) * e^{pi/2} = 80.09, as claimed.

## Errors and gaps found

1. *"I do not recall a published theorem for every small lambda < 0."* Out of date, minor. Garban and de Montgolfier, [arXiv 2610.16824](https://arxiv.org/pdf/2610.16824) (October 2026 preprint) state a power-law lower bound in the horizontal plane for free edges. Their z coefficient is our 1 + lambda, anywhere in (-1, 1), so they cover every -2 < lambda < 0. They credit Dunlop 1985 with the range far from isotropic (z coefficient small). The solver's sketched route (condition on z, compare with a plane rotor with random couplings) is the viewpoint also described in [Dario and Garban](https://arxiv.org/pdf/2311.16546). No mark lost: this rung gives 2 for a right decision with named gaps.
2. *"At small beta it still happens (A1 adapts)"* for lambda > 0. No label and no argument. True: replace the common rotation by flips of single components. Trivial.
3. *Step 3, "a cut (a set of bonds separating the box into two connected sides...)"* and *"By planarity the dual bonds form a simple path or loop"*. Stated, not argued. Both standard and true. Trivial.
4. *Step 2* uses C_lambda without a value and silently takes beta >= 1. Trivial. beta_0(lambda) is not explicit.
5. *Part C, "they come in tightly bound pairs"* has no label of its own, but sits under a GUESS heading. Trivial.

## Not verified

- The 2026 proofs of A. I did not check them.
- Papers were read through a summarising web tool, since direct download was blocked. Quotes should be rechecked before they go on the site.
- The original texts of Froehlich-Spencer, Ginibre, Malyshev, Kunz-Pfister-Vuillermot and Dunlop. The [Froehlich-Lieb abstract](https://collaborate.princeton.edu/en/publications/phase-transitions-in-anisotropic-lattice-spin-systems/) confirms a reflection-positivity Peierls method and low-temperature order in five of six 2D models.
- The two-loop coefficient was compared with my memory, not recomputed from diagrams.

## Question and key fixes

Nothing in the key looks wrong. It is missing twist answers, and C names a fact and not a step. Suggested wording:

- **T1.** "For lambda > 0 and large beta, order is a theorem (Malyshev 1975; Kunz, Pfister and Vuillermot 1976; Froehlich and Lieb 1978). With free edges the statement to give is <s^z_x s^z_y> >= c > 0 for all pairs, uniformly in square boxes. For lambda < 0 there is no long-range order (Mermin-Wagner), and an October 2026 preprint, arXiv 2610.16824, claims a power-law lower bound for every -2 < lambda < 0 at large beta. Before that it was only expected for small |lambda|. 'Expected' earns full marks if the gap is named."
- **T2.** "The exact O(3) symmetry. No argument that survives a fixed small lambda uniformly in beta can be right. At one fixed beta a small enough lambda is harmless (preprint, arXiv 2611.01532), but the allowed size must shrink to zero as beta grows."
- **T3.** "m ~ C beta^{1/(N-2)} exp(-2 pi beta/(N-2)), from b_1 = (N-2)/(2 pi) and b_2 = (N-2)/(2 pi)^2. At N = 2 both vanish."
- **C, add:** "The step is the change of stiffness with scale, at rate (N-2)/(2 pi) per unit of log-distance. This is a heuristic, not a step quoted from the 2026 proofs."
- **A, add after checking the paper:** "Ding, Huang and Yang state the free-edge bound for points in the inner half of the box." The question asks for all pairs, so for that the key leans on the OpenAI statement.
- **Question, T1:** say "in square boxes". In long thin boxes a uniform lower bound fails.

## Calibration

Very good. Every PROVED held. The one new argument was flagged as unchecked, with the right weak points named first. The confidence figures fit the results. The 88% on the mass-gap constant was a little low.

## Skill

Strong: choosing the right statement for free edges, building a uniform estimate from scratch, separating remembered from derived. Weak: recent literature, and no real progress on the hard middle of A, which it says itself.
