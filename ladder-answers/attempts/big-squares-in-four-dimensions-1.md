# Attempt 1: big-squares-in-four-dimensions

Made 2026-12-23 by a fresh Claude agent that saw only the problem text and used no web, code or other files. Saved word for word. "PROVED" is the solver's own label: no human expert has checked it. **This gives away the answers.** The question was tightened a little afterwards.


## What I recognised

| Part | Status before starting |
|---|---|
| A | Knew the result (Osterwalder and Seiler type strong coupling clustering) and the method: two copies plus an expansion. The details below were assembled here. |
| B | Worked out here from my own proof. |
| C | Knew B/4 and the tube count 4 ln(4/B). The proof that the count is right (C3 to C5) I worked out here, so it deserves the most checking. |
| D, E | Knew the ideas. |
| T1 | Saw at once (sign flip of one edge). |
| T2 | Knew the point. Worked out the counterexample here. |
| T3 | Knew the method, worked out the numbers here. |

Everything written by me here has had no independent check.

## Conventions

- *Square* = plaquette. Two different squares are *neighbours* if they share an edge. In the box (or a torus of side ≥ 8) two different squares share at most one edge. An edge lies in at most 6 squares, so a square has at most 4·5 = 20 neighbours.
- D(p,q) = ℓ¹ distance between the centres. For p ≠ q, D is an integer ≥ 1. Neighbours have D = 1 (coplanar: centres differ by one unit; perpendicular: by ½ in two directions). Euclidean distance, sup distance and distance between the squares as sets are all ≤ D, so a bound in D implies the same bound in any of them.
- dU is Haar measure. O(B^k) always means a constant independent of the box and of the squares.

I treat both weights at once. The weight is ∏ exp(Bφ(U_p)), and X is the observable.

| | φ | λ | d | β, where φ = βχ_λ | X = χ_λ/d |
|---|---|---|---|---|---|
| Case I (parts A to C) | W | spin ½ | 2 | 1/2 | W |
| Case II (twists) | W² − ¼ = ¾V | spin 1 | 3 | 1/4 | V |

In case II, (Tr U)² = 1 + χ₁, so (B/4)(Tr U)² = B/4 + (B/4)χ₁, and the constant drops out. In both cases φ is real, |φ| ≤ 1, ∫φ = 0, ∫X² = 1/d². The oscillation (max − min) of φ is 2 in case I and 1 in case II. Call it ω.

---

## A. Exponential decay. PROVED

**A1. Two copies.** Let U, U′ be independent copies of the system and write F′ for F(U′). Then
cov(X_p, X_q) = ½ ⟨⟨(X_p − X_p′)(X_q − X_q′)⟩⟩.
Adding a constant to the exponent, give each square s the doubled weight 1 + ρ_s with
ρ_s = exp(B(φ_s + φ_s′ − 2 min φ)) − 1, so 0 ≤ ρ_s ≤ e^{2ωB} − 1.

**A2. Expand.** For p ≠ q, the numerator is Σ_S N(S), over sets S of squares, with
N(S) = ∫ (X_p − X_p′)(X_q − X_q′) ∏_{s∈S} ρ_s.

**A3. Unconnected sets give zero.** Let K be the connected component of p in S ∪ {p,q} (links = "neighbours"). Suppose q ∉ K. The squares in K use no edge used by the others. Swap U_e ↔ U_e′ for all edges e of K. This preserves Haar measure and every ρ_s, changes the sign of X_p − X_p′, and leaves X_q − X_q′ alone. So N(S) = 0.

**A4. Connected sets contain a chain.** If q ∈ K take a shortest chain p = p₀, p₁, …, p_n = q in S ∪ {p,q}. Its interior squares p₁,…,p_{n−1} are distinct, differ from p and q, and so lie in S. Since each step changes D by at most 1, n ≥ D(p,q). Since it is shortest, p_{i−1} and p_{i+1} are not neighbours. So p_{i+1} does not contain the edge shared by p_{i−1} and p_i, and must use one of the other 3 edges of p_i: at most 3·5 = 15 choices. The first step has at most 20 choices and the last square is q, which is given. Hence the number of possible interiors with n steps is at most 1 for n = 1 and 20·15^{n−2} for n ≥ 2. In all cases it is ≤ (4/3)·15^{n−1}.

**A5. Resum.** All ρ ≥ 0. For a fixed interior γ,
Σ_{S⊇γ} ∏_{S} ρ = ∏_{γ} ρ · ∏_{s∉γ}(1+ρ_s) = ∏_γ [ρ/(1+ρ)] · (full doubled weight),
and ρ/(1+ρ) ≤ t := 1 − e^{−2ωB}. Dividing by the partition function, with M = sup|X_p − X_p′|,

|cov(X_p,X_q)| ≤ (M²/2) Σ_{n≥D} (4/3)·15^{n−1} t^{n−1}.   (★)

**A6. Sum.** If r = 15t < 1,
|cov(X_p,X_q)| ≤ (2M²/3) · r^{D−1}/(1−r).
In case I, M = 2 and t = 1 − e^{−4B}. Let B ≤ B₀ with r₀ = 15(1−e^{−4B₀}) < 1. As D ≥ 1, r may be replaced by r₀, giving the claim with
m = −ln r₀ > 0, C = (8/3)/(r₀(1−r₀)),
neither depending on the box. For p = q the covariance is ≤ 1 ≤ C. ∎

*Remark (used later).* Nothing changes if each square has its own coupling B_s ∈ [0,B], if the box is a torus, or if X_p is replaced by a bounded function of a few squares (then chains start at any of them, and C changes).

## B. A number. PROVED

The proof allows any B₀ < ¼ ln(15/14) ≈ 0.01725. A clean choice is

**B₀ = 1/60**, since 15(1−e^{−1/15}) ≈ 0.9674 < 1. Then m = 0.033 and C = 85 work.

(Remark, BORROWED and not used: Dobrushin's uniqueness theorem says that decay holds if the total influence on one edge is below 1. Here 18 neighbouring edges each have influence at most tanh B, suggesting B < 0.055. None of these numbers is close to optimal.)

---

## C. Leading behaviour

**Answers.** ⟨W_p⟩ = B/4 + O(B²), and m(B) = 4 ln(4/B) + O(B).

### C1. The mean. PROVED (both cases)

*Lemma.* If |f| ≤ 1 and ∫ f dU_e = 0 for some edge e, then |⟨f⟩| ≤ e^{12B} − 1. Reason: given all other edges, the density of U_e lies in [e^{−12B}, e^{12B}], because at most 6 squares contain e and |φ| ≤ 1.

Pick an edge e of p. Given the others, U_e has density 1 + B Σ_{s∋e} φ_s + O(B²), using ∫φ_s dU_e = 0. Therefore
⟨X_p⟩ = B Σ_{s∋e} ⟨∫ X_p φ_s dU_e⟩ + O(B²).
- s = p gives B·dβ∫X² = Bβ/d.
- s ≠ p: by ∫χ(UA)χ(UA′)dU = χ(AA′^{−1})/d the integral is a constant times the character of the 6-edge loop around p ∪ s. Each of its edges is used once, so it integrates to zero over any of them, and the Lemma makes its mean O(B). It contributes O(B²).

So **⟨X_p⟩ = (β/d)B + O(B²)**, uniformly in the box. Case I: **⟨W_p⟩ = B/4 + O(B²)**.

### C2. The count of leading terms (a COUNT, not a proof)

Write e^{Bφ} = c₀(1 + d u χ_λ + …), with u = (β/d)B + O(B²). The cheapest surface joining two facing squares at distance R is the straight tube of 4R squares. Its value is u^{4R}/d². Case I: cov ≈ ¼(B/4)^{4R}, suggesting m ≈ 4 ln(4/B). By itself this ignores all other surfaces, whose number grows with R. The next three steps deal with them.

**What "best rate" means.** Let a(R) be the infinite volume covariance for parallel squares p at height x₁ = 0 and q at height x₁ = R, p directly under q. m(B) is the largest m such that |a(R)| ≤ C_ε e^{−(m−ε)R} for every ε > 0.

*The infinite volume value exists and is the same for boxes and tori.* PROVED for B ≤ B₀: a box of L points per side is the torus of side L with the couplings of the wrapping squares set to 0. Turn them on with s ∈ [0,1]. For p, q near the middle, d/ds⟨F⟩_s = B Σ_{wrapping s′} cov_s(F, φ_{s′}), which by the Remark after A6 is at most const(R)·L⁴e^{−m₀(L/2−R−4)} → 0. The same argument compares two boxes, one inside the other.

### C3. Setup for the sharp bound. PROVED

Take B small. Normalise the doubled weight as w_s = 1 + G_s = e^{B(φ_s+φ_s′)}/c₀², with c₀ = ∫e^{Bφ}. Since e^{−B} ≤ c₀ ≤ e^{B}, w_s ∈ [e^{−4B}, e^{4B}], so |G_s| ≤ 5B. Also ∫G_s dU_e dU_e′ = 0 for each edge e of s.

Expand ∏(1+G_s) over sets S. As in A3 only sets where p, q are in one component T of S ∪ {p,q} count. The squares of S outside T share no edge with T, so summing over them gives a partition function Z_rest in which T and its neighbours (at most 21|T| squares) are removed. As w_s ≥ e^{−4B}, Z ≥ e^{−84B|T|}Z_rest. Similarly Z ≤ e^{84B|T|}Z_rest. So

cov = ½ Σ_{T, S_T} I(T,S_T)·Z_rest/Z, with I = ∫(X_p−X_p′)(X_q−X_q′)∏_{S_T}G_s, and Z_rest/Z between e^{−84B|T|} and e^{84B|T|}.   (1)

Here S_T is T with p, q each either kept or left out (at most 4 choices per T).

**No lonely edges.** If I ≠ 0, every edge of every square of T lies in at least two squares of T. Suppose e lies only in the square s.
- s ≠ p,q: ∫G_s dU_e dU_e′ = 0.
- s = p, p ∉ S_T: ∫(X_p−X_p′) = 0.
- s = p, p ∈ S_T: integrating over U_e, U_e′ makes U_p, U_p′ independent Haar elements, and (X_p−X_p′)G_p is odd under swapping them, so the integral is 0. The same holds for q.

**At least four squares per layer.** Layer k means k ≤ x₁ ≤ k+1. *Vertical* squares are e×[k,k+1] with e an edge of ℤ³. *Horizontal* ones sit at one height. T is connected and joins height 0 to height R, so each layer 0 ≤ k < R contains a vertical square of T (else T would split into a part with x₁ ≤ k and a part with x₁ ≥ k+1, which share no edge). A vertical edge v×[k,k+1] lies only in vertical squares of layer k. No lonely edges means the graph formed by the edges e has all degrees ≥ 2, so it contains a cycle, and cycles in ℤ³ have length ≥ 4. Hence S_T has at least 4 squares in each layer, and |S_T| = 4R + j with j ≥ 0.

### C4. Lower bound on m: m(B) ≥ 4 ln(1/u) − O(B). PROVED

*Good and bad.* A layer in 0..R−1 is good if it has exactly 4 squares of T (then they form a 4-cycle × interval). A height 0 < k < R is good if T has no horizontal square there. A *run* is a maximal stack of consecutive good layers with good heights between them. At a good height between two good layers, each horizontal edge of T lies only in vertical squares just above and just below it, and must be in both. So the 4-cycle is the same all along a run: a run is a straight tube.

The excess j is the sum over layers in 0..R−1 of (number − 4), plus 1 for every horizontal square in S_T and every square outside 0 ≤ x₁ ≤ R. So #bad layers + #bad heights ≤ j, which gives
- number of runs ρ ≤ j+1,
- number n₀ of squares of S_T not in runs ≤ 5j (a bad layer with 4+i squares, i ≥ 1, has at most 5i).

*Integrate the runs exactly.* The vertical edges in a run, and the horizontal edges at its interior heights, belong only to squares of the run, and not to p or q. On the group SU(2)×SU(2) write G = Σ_{σ≠0} d_σ a_σ χ_σ, where σ = (j₁,j₂), a_σ = a_{j₁}a_{j₂}, a₀ = 1, and d_j a_j = c₀^{-1}∫e^{Bφ}χ_j. (The series converges absolutely by the bound below.) Using ∫χ_σ(AV)χ_τ(V^{−1}A′)dV = δ_{στ}χ_σ(AA′)/d_σ and ∫χ_σ(AVA′V^{−1})dV = χ_σ(A)χ_σ(A′)/d_σ, one layer integrates to Σ_σ a_σ⁴ χ_σ(C)χ_σ(C′), where C, C′ are the holonomies of the bottom and top cycles. (Powers of d_σ: 4 from the squares, −3 from joining them in a strip, −1 from closing it.) Stacking ℓ layers gives

k_ℓ = Σ_{σ≠0} a_σ^{4ℓ} χ_σ(C)χ_σ(C′).

*Bound k_ℓ.* Let n = 2j₁ in case I and n = j₁ in case II (half integer spins do not occur there). χ_{j₁} appears in χ_λ^k only for k ≥ n. As c₀ ≥ 1 (Jensen) and |φ| ≤ 1, |a_{j₁}| ≤ Σ_{k≥n}B^k/k! ≤ e^B B^n ≤ (2B)^n for n ≥ 1. The first coefficient is u := a_λ = (β/d)B + O(B²), so B/13 ≤ u ≤ B for small B. The two σ with n₁+n₂ = 1 contribute at most 2d²u^{4ℓ} ≤ 18u^{4ℓ}. Those with N = n₁+n₂ ≥ 2 have |a_σ|/u ≤ 26(2B)^{N−1} ≤ 1, so together they contribute at most u^{4ℓ} Σ_{N≥2}(N+1)(2N+1)⁴·26(2B)^{N−1} ≤ u^{4ℓ} for B small. So |k_ℓ| ≤ 19u^{4ℓ}.

*One term.* Bound every square not in a run by 5B ≤ 65u. With ℓ_tot = total length of runs, 4ℓ_tot + n₀ = 4R + j, so
|I| ≤ 4·19^{ρ}·65^{n₀}·u^{4R+j} ≤ K₁^{j+1} B^j u^{4R}.

*Count the T with excess j.* Squash each run to length 1, sliding down what lies above it. Neighbours go to neighbours or to the same square, so the image T̂ is connected. It contains p and has at most n₀ + 4ρ + 2 ≤ 9j+6 squares. T is recovered from T̂, from the list of which layers of T̂ are squashed runs, and from the run lengths. There are at most 2·400^{9j+6} connected sets T̂ (walk around a spanning tree, 20 choices a step), at most 2^{9j+6} lists, and at most binom(R,ρ) choices of lengths (positive integers with sum ≤ R). For every θ > 0, binom(R,ρ) ≤ θ^{−ρ}(1+θ)^R ≤ θ^{−ρ}e^{θR}.

*Sum.* By (1), with |T| ≤ 4R+j+2 and θ ≤ 1 (so θ^{−ρ} ≤ θ^{−(j+1)}),
|cov| ≤ e^{84B(4R+2)} u^{4R} e^{θR} Σ_j K₂^{j+1} B^j e^{84Bj} θ^{−(j+1)}.
Choose θ = 4K₂B, with B so small that θ ≤ 1 and e^{84B} ≤ 2. The sum over j is then geometric with ratio ≤ ½, so

**|cov(X_p,X_q)| ≤ (K/B)·u^{4R}·e^{KBR}**, for all boxes and all R ≥ 1.

So m(B) ≥ 4 ln(1/u) − KB. ∎

### C5. Upper bound on m: m(B) ≤ 4 ln(1/u) + O(B). PROVED

Work on a torus of even side L ≥ 8. Write a_L(R) for the covariance at separation R. The bounds below are uniform in L.

*Reflection.* Reflect x₁ → −x₁. The fixed heights are 0 and L/2. Given the edges lying in those two heights, the two halves are independent mirror images. Let φ_r be the conditional mean of X for the square at height r, 0 ≤ r ≤ L/2. The mirror square at −r has the same conditional mean. So a_L(r+s) = Cov(φ_r,φ_s) and a_L(2r) = Var(φ_r) ≥ 0. Cauchy–Schwarz gives a_L(r+s)² ≤ a_L(2r)a_L(2s).
- (r,s) = (0,1): a_L(1)² ≤ a_L(0)a_L(2).
- (r,s) = (n−1,n+1): a_L(2n)² ≤ a_L(2n−2)a_L(2n+2).

Let L → ∞. The same inequalities hold for a(R). If a(1) ≠ 0, then b(n) = a(2n) is positive and log-convex, so
**a(2n) ≥ a(0)·(|a(1)|/a(0))^{2n}** for all n.
Hence m(B) ≤ ln(a(0)/|a(1)|).

*a(0).* Conditioning on an edge as in C1, ⟨X_p²⟩ = 1/d² + O(B) and ⟨X_p⟩ = O(B). So a(0) = 1/d² + O(B).

*a(1).* Use (1) on the torus with R = 1. T must occupy either the layer between p and q, or all the L−1 ≥ 7 other layers, with at least 4 squares in each. So |S_T| ≥ 4. If |S_T| = 4, all four squares are in the layer between p and q and form a 4-cycle × interval, with no horizontal square in S_T. Each bottom edge of it needs a second square of T, which can only be p, so it is the straight tube. Its term is
½Σ_σ a_σ⁴(∫(X−X′)χ_σ)² = ½u⁴(1/d² + 1/d²) = u⁴/d²,
times Z_rest/Z = 1 + O(B). (Only σ = (λ,0) and (0,λ) have a nonzero integral, namely ±1/d.) The terms with |S_T| = s ≥ 5 sum to at most 2Σ_{s≥5} 4·2·400^{s+2}(5B)^s e^{84B(s+2)} = O(B⁵). So a(1) = (u⁴/d²)(1+O(B)), uniformly in L, and it is positive for small B.

Together m(B) ≤ 4 ln(1/u) + O(B). ∎

### C6. Conclusion

With u = (β/d)B(1+O(B)): **m(B) = 4 ln(d/(βB)) + O(B)**. Case I: **m(B) = 4 ln(4/B) + O(B)**.

- PROVED (C1, C3 to C5): both leading statements, for B small enough. This small range is not computed, and is far smaller than B₀ = 1/60.
- COUNT only (C2): the form cov ≈ ¼(B/4)^{4R} with prefactor ¼ for all R. I proved the prefactor only for R = 1.
- Part A alone gives a much weaker rate, about ln(1/(60B)). It uses single chains, not tubes.

---

## D. The line that fails

It is the first line of **A6: "If r = 15t < 1"**, that is, summing the series in (★). There t = 1 − e^{−4B}, which tends to 1 as B grows. Once 15t ≥ 1 (B ≥ ¼ ln(15/14)), the bound on the number of chains, 15^n, beats the bound on the cost of a chain, t^n, and the right side of (★) is infinite as the box grows.

Steps A1 to A5 are true for every B. So this is a failure of the *bound*, not a proof that decay fails. In particular the proof neither finds nor rules out a real phase transition.

## E. Why this is not a gap in real space

- m is a rate *per grid step*. If one step has length a, then x = na and e^{−mn} = e^{−(m/a)x}. The physical gap is **M = m(B)/a**. (PROVED, just units.)
- To reach real space, a → 0 with M finite and nonzero. So we need m(B) ≈ M·a → 0: the correlation length in grid steps must become infinite. The grid must be tuned along B = B(a).
- BORROWED (perturbative asymptotic freedom, not a rigorous theorem about this model): B = 4/g² and a(B) ≈ Λ^{−1}·(power of B)·e^{−3π²B/11}. So a → 0 needs B → ∞.
- Part A only covers B < 1/60, on the wrong side. There m is not small (by C it even grows as B → 0). Holding B fixed there and sending a → 0 by decree gives M = m/a → ∞. All correlations at positive real distance vanish, and nothing is left to have a gap.
- What is needed is a bound like m(B) ≥ c·a(B)Λ for *all* large B, with c > 0, together with the existence of a nontrivial limit of the correlations. "m > 0 at each B" would not be enough, since m(B)/a(B) could still tend to 0. Nor can one extrapolate from small B: a transition in between has not been excluded by this proof.

---

# Twists

## T1. PROVED for every B > 0

The weight depends only on (Tr U_p)². Replace U_e by −U_e for one edge e. Haar measure and the weight are unchanged, and W_s changes sign exactly for squares s containing e.
- Take e in p: ⟨W_p⟩ = −⟨W_p⟩, so **⟨W_p⟩ = 0**.
- Two different squares share at most one edge, so choose e in p and not in q: **⟨W_pW_q⟩ = 0 for all p ≠ q**.

This holds in every box. For p = q, ⟨W_p²⟩ > 0.

## T2. What is right and wrong

**Right.** The covariance of W is exactly 0 for p ≠ q at every B, so it certainly "fades". It is also consistent with a gap.

**Wrong.** It is no evidence for a gap.
1. A gap is a statement about *all* allowed local observables. W is one that a local sign symmetry forces to have zero correlation. It vanishes even for neighbouring squares, so there is no decay rate to read off. In the language of time evolution, W_p acting on the vacuum gives a state killed after one step. That says nothing about the other states. One must test sign-blind observables such as V_p or W_p².
2. The argument proves too much. It uses only the sign symmetry of the weight, so it applies to systems that have no decay. *Example, PROVED:* let μ₁, μ₂ be the infinite volume measures of this model at two different small couplings B₁ ≠ B₂, and take ν = ½μ₁ + ½μ₂. T1 holds word for word for ν. But V_p has different means v₁ ≠ v₂ (T3: v = B/12 + O(B²), so take B₁ small and B₂ = 2B₁), and since each μ_i clusters (part A), cov_ν(V_p,V_q) → ¼(v₁−v₂)² > 0. So W has zero covariance while V has infinitely long memory.
3. This is not only a toy. BORROWED (computer simulations, from memory, not a theorem): SU(2) with a pure spin 1 weight in four dimensions has a first-order bulk transition at some finite B. At such a point two phases coexist, and V in the mixture behaves as in item 2, while T1 still holds.

So: at small B decay for V is true, because of T3 and not because of T1. At other B, T1 leaves the question open.

## T3. V = χ₁/3

**Does the proof of A work? Yes. PROVED.** Part A was written for both cases. Here φ = W² − ¼ has oscillation 1, so t = 1 − e^{−2B}. Also V ∈ [−⅓,1], so M = 4/3 and
|cov(V_p,V_q)| ≤ (32/27)·r^{D−1}/(1−r), r = 15(1−e^{−2B}).
It allows any B₀ < ½ ln(15/14) ≈ 0.0345. For example **B₀ = 1/30**, with m = 0.033 and C = 38.

**Leading mean. PROVED** (C1, case II: β/d = (1/4)/3): **⟨V_p⟩ = B/12 + O(B²)**.

**Best rate.** The tube still needs four walls per layer, now carrying spin 1, each costing u = B/12 + O(B²). The count gives cov ≈ (1/9)(B/12)^{4R}, so

**m_V(B) = 4 ln(12/B) + O(B)**.

- PROVED: this rate, by C3 to C5 in case II. The four-walls-per-layer step uses only "no lonely edges", not which spin is carried.
- COUNT only: the prefactor 1/9 for general R (proved for R = 1).
- One difference from W: three spin 1 sheets can meet at an edge, so a tube may have one extra floor inside at the cost of a single extra factor of order B. This changes the rate only at order B, and C4 covers it (it is a bad height, excess 1).

---

## How sure I am

| Answer | Confidence |
|---|---|
| A, decay with box-free constants | 98% |
| B, B₀ = 1/60 (m = 0.033, C = 85) | 97% |
| C, ⟨W_p⟩ = B/4 + O(B²) | 99% |
| C, m = 4 ln(4/B) + O(B), as a true statement | 97% |
| C, that my proof of it in C3 to C5 has no gap | 88% |
| D | 97% |
| E | 96% |
| T1 | 99.9% |
| T2 | 97% (item 3 as a fact about simulations: 90%) |
| T3, decay with B₀ = 1/30 | 97% |
| T3, ⟨V_p⟩ = B/12 + O(B²) | 99% |
| T3, m_V = 4 ln(12/B) + O(B) | 95% |

## What I would check first if someone doubted me

1. **C4, the squashing count.** That T can be recovered from the squashed set, the marked layers and the run lengths, and that non-run squares number at most 5j. The sharp constant inside the logarithm rests on this. If it failed, the cruder count (at most 400^{|T|} sets, each square costing 5B) still gives m ≥ 4 ln(1/B) − const from C3 alone, and C5 is separate.
2. **C3, "no lonely edges" when p itself is in S.** The swap argument there is easy to overlook.
3. **C4, the powers of d_σ in the tube formula.** Quick test: capping a tube with W at both ends must give u^{4ℓ}/4, and at ℓ = 0 this is ∫W² = ¼.
4. **A4, the count 15.** With the plain count 20 the proof still works with B₀ = 1/80.
5. **Numerically:** a small-box simulation at B around 0.5 should show ⟨W_p⟩ near B/4 for the first weight, and ⟨V_p⟩ near B/12 with ⟨W_p⟩ = 0 for the second.
