# Attempt 1: arrows-on-a-sheet

Made 2026-12-23 by a fresh Claude agent that saw only the problem text and used no web, code or other files. Saved word for word. "PROVED" is the solver's own label: no human expert has checked it. **This gives away the answers.** The question was tightened a little afterwards.


## What I recognised

| Part | Status |
|---|---|
| A | I knew the expected answer (Polyakov 1975: yes). I do **not** recall the content of either 2026 proof, so I cannot reproduce or vouch for one. The problem's wording also hints that the question is settled in the direction physicists expected. |
| B | Knew the answer and the theorem (Fröhlich and Spencer 1981). |
| C | Knew the explanation. The "step" I name is from the heuristic argument, not from the 2026 papers. |
| D | Knew the answer. Rederived the powers from the beta function. |
| E | Worked out here. I did not open the linked page. |
| T1 | Knew both answers. The proof for $\lambda>0$ with free edges was worked out here. |
| T2 | Worked out from T1. |
| T3 | Knew the formula and the two-loop coefficient. Worked out the one-loop coefficient and the integration. |

## Short answers

- **A.** Yes, for every $\beta>0$. (95%. I do not prove it.)
- **B.** No. It holds for small $\beta$ and fails for large $\beta$. (99%)
- **C.** The step that sees $N$ is the change of stiffness with scale. It is proportional to $N-2$, the Ricci curvature of the sphere of directions, and is nonzero exactly when the rotation group is non-abelian. (93%)
- **D.** Prediction: $m\sim C\,\beta\,e^{-2\pi\beta}$. (98% that this is the prediction)
- **E.** $\beta(a)=\frac1{2\pi}\ln\frac1a+\frac1{2\pi}\ln\ln\frac1a+O(1)$. (97%, given D)
- **T1.** $\lambda>0$: true long-range order at large $\beta$, a theorem, proved below with free edges. $\lambda<0$: power-law decay expected (planar, BKT type). (99% and 95%)
- **T2.** The exact, full, non-abelian rotation symmetry, at every scale, in a way that is not stable uniformly in $\beta$. (92%)
- **T3.** $m\sim C_N\,\beta^{1/(N-2)}e^{-2\pi\beta/(N-2)}$. (98%)

---

## Part A: $N=3$

**Decision: yes, at every $\beta>0$.** What I can show is less.

### A1. Small $\beta$, any $N$. PROVED

Write each bond factor as $e^{\beta s\cdot s'}=e^{-\beta}(1+f)$, with $f=e^{\beta(s\cdot s'+1)}-1\ge0$. Expand: each bond is "closed" (factor 1) or "open" (factor $f$). This is a joint law of spins and bonds.

- Given the bonds, if $x$ and $y$ are not joined by open bonds, rotate all spins in the cluster of $x$ by a common rotation. The weight does not change, because closed bonds carry a constant. Averaging over the rotation gives $s_x\cdot s_y\to0$. So $|\langle s_x\cdot s_y\rangle|\le P(x\leftrightarrow y)$.
- Given the spins, bonds are independent and open with probability $f/(1+f)=1-e^{-\beta(s\cdot s'+1)}\le p:=1-e^{-2\beta}$.
- So $P(x\leftrightarrow y)\le\sum_{n\ge|x-y|_1}4\cdot3^{n-1}p^n$, by counting self-avoiding paths. This decays exponentially, uniformly in the box, if $3p<1$, that is $\beta<\frac12\ln\frac32\approx0.203$.

(BORROWED: Kesten's theorem, that bond percolation on $\mathbb Z^2$ decays exponentially for $p<\frac12$, improves this to $\beta<\frac12\ln2\approx0.347$.)

### A2. At least power-law forgetting, every $\beta$, every $N\ge2$. PROVED (the McBryan-Spencer method)

Write the first two components of $s_j$ as $r_j(\cos\theta_j,\sin\theta_j)$. By symmetry $\langle s_x\cdot s_y\rangle=\frac N2\langle r_xr_ye^{i(\theta_x-\theta_y)}\rangle$.

For fixed $r$ and fixed other components, the integrand is entire and $2\pi$-periodic in each $\theta_j$. So we may shift $\theta_j\to\theta_j+ia_j$ with real $a_j$. Since $\mathrm{Re}\cos(\theta+i\delta)=\cos\theta\cosh\delta$ and $r_ir_j\le1$,
$$\langle s_x\cdot s_y\rangle\le\tfrac N2\exp\Big(-(a_x-a_y)+\beta\sum_{i\sim j}(\cosh(a_i-a_j)-1)\Big).$$

Let $R=|x-y|_\infty\ge1$ and $a_z=\kappa\ln^+\frac{R+1}{1+|z-x|_\infty}$ with $\kappa=\min(1,\frac1{16\beta})$. Then:

- $a_x-a_y=\kappa\ln(R+1)$.
- Between shells $k$ and $k+1$ there are at most $4(2k+1)$ bonds, each with difference at most $\kappa/(k+1)\le1$. Also $\cosh u-1\le u^2$ for $|u|\le1$.
- So the sum is at most $8\kappa^2\sum_{k<R}\frac1{k+1}\le8\kappa^2(1+\ln(R+1))$. Since $8\beta\kappa\le\frac12$,

$$\langle s_x\cdot s_y\rangle\le\tfrac N2e^{\kappa/2}(R+1)^{-\kappa/2}.$$

So there is never long-range order. The real question in A and B is **power law or exponential**. This step does not see $N$.

### A3. From power law to exponential at large $\beta$, $N=3$. GUESS here (reported as proved in 2026)

The picture:

1. At large $\beta$ and short distance the arrows are nearly aligned, and the sheet is described by a stiffness $\beta$.
2. Average over small ripples out to scale $\ell$. The stiffness seen at that scale is $\beta(\ell)\approx\beta-\frac{1}{2\pi}\ln\ell$ (computed in T3).
3. At $\ell\sim e^{2\pi\beta}$ the stiffness is of order 1 or smaller. The blocks then behave like a hot magnet, and an argument like A1 applies to blocks.

**Named gaps.**

- *Gap 1.* Control step 2 rigorously over about $2\pi\beta$ units of log-scale, with errors that do not add up, including rare configurations with large gradients.
- *Gap 2, the hard one.* Expansion in $1/\beta(\ell)$ stops working when $\beta(\ell)$ is of order 1, while A1 only starts at small $\beta$. Something must carry the flow across the middle and exclude a stop at a fixed point there.
- *Gap 3.* Step 3 needs block interactions that are short range and a finite-size criterion for them. From memory, such criteria exist for $O(N)$ ferromagnets (Aizenman and Simon 1980, local Ward identities): roughly, sufficiently fast decay in one box forces exponential decay. I have not rechecked the exact form.

This is where I am stuck. Patrascioiu and Seiler argued for years that A might be false, so the heuristic picture alone was not accepted as closing it.

---

## Part B: $N=2$

**Decision: no.**

- **B1. Small $\beta$: exponential decay.** PROVED (A1).
- **B2. Large $\beta$: no exponential decay.** BORROWED: Fröhlich and Spencer 1981. For large $\beta$ there are $c,\,p(\beta)>0$ with $\langle s_x\cdot s_y\rangle\ge c|x-y|^{-p(\beta)}$ in infinite volume, and $p(\beta)\to0$ as $\beta\to\infty$.
- **B3. Free boxes.** BORROWED input: Ginibre's inequality says that $N=2$ correlations increase when bonds are added. So the free-box correlation increases with the box to its infinite-volume limit, which is the state B2 is about up to the choice of boundary condition. (The theorem's proof goes through the dual height model, which is natural with free edges. I name this match as something remembered, not checked.) If $C,m$ worked for all boxes, the limit would obey $\le Ce^{-m|x-y|}$, contradicting B2 at large distance. So A's statement fails.

With A2, the large-$\beta$ decay is squeezed between two power laws. The change happens at one $\beta_c$ (Ginibre monotonicity). This is the BKT transition.

---

## Part C: which step sees $N$

**Step 2 of A3, the change of stiffness with scale.** Label: the formula is a one-loop computation, so GUESS as a statement about the true model.
$$\beta(\ell)\approx\beta-\frac{N-2}{2\pi}\ln\ell .$$

- **$N=2$.** Directions form a circle, which is flat. Ripples add without interacting: $\cos(\theta-\theta')\approx1-\frac12(\theta-\theta')^2$ is Gaussian. Stiffness is not worn down by ripples at all. Only vortices can do it (whole turns, possible because $\pi_1(S^1)=\mathbb Z$). At large $\beta$ they come in tightly bound pairs and give only a finite correction. So the stiffness stops at a positive value and decay is a power law.
- **$N\ge3$.** Directions form a curved sphere with Ricci curvature $N-2>0$. The rotations do not commute, so ripples at one scale disturb ripples at another, and the stiffness drains at a steady rate per log-scale. It never stops at a positive value.

A1 and A2 do not see $N$. "There are no vortices for $N=3$" is true but is not by itself the reason: T1 shows a system on the same sphere that does not forget.

---

## Part D: the prediction for $N=3$

**PREDICTION, not a theorem (Polyakov 1975, with the two-loop term from Brézin and Zinn-Justin 1976):**
$$m(\beta)\sim C\,\beta\,e^{-2\pi\beta},\qquad \xi=1/m\sim C^{-1}\beta^{-1}e^{2\pi\beta}\qquad(\beta\to\infty).$$

Exponential: $2\pi\beta$. Power in $m$: $\beta^{+1}$. The derivation is in T3 with $N=3$.

*Remembered, not derived:* the constant is also predicted (Hasenfratz, Maggiore, Niedermayer 1990, through the Bethe ansatz): $m\approx80.1\,\Lambda_L$ with $\Lambda_L=2\pi\beta e^{-2\pi\beta}$. Here $80.1=\frac8e\cdot\sqrt{32}\cdot e^{\pi/2}$. (88%)

A theorem of the type of A need not give this rate. Whether the 2026 proofs do, I do not know.

---

## Part E: how $\beta$ must grow

Take $M=m/a$ fixed. Assuming D, solve $aM=C\beta e^{-2\pi\beta}$:
$$2\pi\beta=\ln\frac1{aM}+\ln\beta+\ln C .$$
The leading order is $\beta\approx\frac1{2\pi}\ln\frac1a$. Putting this back in,
$$\boxed{\beta(a)=\frac1{2\pi}\ln\frac1a+\frac1{2\pi}\ln\ln\frac1a+O(1)}$$
where the $O(1)$ carries $M$ and $C$. The algebra is PROVED given D. D itself is a prediction. Halving the spacing raises $\beta$ by only about $\frac{\ln2}{2\pi}\approx0.11$. The bare coupling $1/\beta$ goes to zero like $2\pi/\ln(1/a)$. That is asymptotic freedom.

**Comparison with a row (one dimension).** I was not allowed to open [[a-row-of-magnets]], so I give both likely versions. Both are PROVED by integrating spins from a free end.

| Row | $m$ | $\beta$ needed |
|---|---|---|
| Up/down magnets | $-\ln\tanh\beta\approx2e^{-2\beta}$ | $\beta\approx\frac12\ln\frac{2}{aM}$ |
| 3D arrows | $-\ln(\coth\beta-\frac1\beta)\approx\frac1\beta$ | $\beta\approx\frac{1}{aM}$ |

- Against a row of up/down magnets: also logarithmic, but with coefficient $\frac12$ instead of $\frac1{2\pi}$ and with no $\ln\ln$ term. The reason differs. There, $e^{-2\beta}$ is the price of one flip. In the sheet no single object pays $e^{-2\pi\beta}$: it is the distance over which stiffness slowly drains.
- Against a row of 3D arrows: a power of $1/a$ in the row, only a logarithm in the sheet. The sheet has no scale at leading order, because stiffness is dimensionless in 2D.
- In the row the formulas are exact theorems. In the sheet they are a prediction.

---

## Twist T1: a small anisotropy

The bond energy is now $s^\perp_x\cdot s^\perp_y+(1+\lambda)z_xz_y$, where $s^\perp$ is the part in the horizontal plane and $z=s^z$.

### $\lambda>0$ (likes the vertical axis)

**Which statement.** With free edges, $\langle z_x\rangle=0$ in every box by the flip $z\to-z$, so magnetization shows nothing. The right statement is $\langle z_xz_y\rangle\ge c>0$ uniformly in the box and in $x,y$.

**Theorem.** For each $\lambda\in(0,1]$ there is $\beta_0(\lambda)$ such that for $\beta\ge\beta_0$, in every square box with free edges and for all $x,y$: $\langle s_x\cdot s_y\rangle\ge\langle z_xz_y\rangle\ge\frac18$.

(BORROWED, for history: long-range order in anisotropic 2D classical Heisenberg models is due to Malyshev, to Kunz, Pfister and Vuillermot, and to Fröhlich and Lieb, all in the 1970s. Those I remember use periodic or fixed edges, so here is a direct argument for free ones.)

**Proof. PROVED.**

*Step 1, reduce to an up/down magnet.* Write $z_x=\sigma_xu_x$ with $\sigma_x=\pm1$, and $u_x=\cos\theta_x$, $\theta_x\in[0,\pi/2]$. Given $u$ and the horizontal parts, $\sigma$ is an Ising ferromagnet with couplings $J_b=\beta(1+\lambda)u_xu_y\ge0$. Summing over $\sigma$, the weight of the rest is
$$W=\exp\Big(\beta\sum_b\sin\theta_x\sin\theta_y\cos(\varphi_x-\varphi_y)\Big)\,Z_{\rm Ising}(J).$$
Call a bond **bad** if $u_xu_y\le\frac12$.

*Step 2, bad bonds are rare.* Claim: for every set $B$ of bonds, $P(\text{all of }B\text{ bad})\le\varepsilon^{|B|}$, with $\varepsilon=\varepsilon(\beta,\lambda)\to0$ as $\beta\to\infty$.

Let $V$ be the endpoints of $B$, $\eta=\lambda/4$, $e^{-\kappa}=1-\eta$, and $h_x=e^{-\kappa\,{\rm dist}(x,V)}$. Consider the map $T:\theta_x\to e^{-h_x}\theta_x$, with $\varphi$ fixed. It depends only on $B$ and is one-to-one. We follow it as $\theta_x(t)=e^{-th_x}\theta_x$, $0\le t\le1$.

(i) *Energy.* For one bond let $G=\sin\theta\sin\theta'\cos\varphi+(1+\lambda)\cos\theta\cos\theta'$, with $h\ge h'\ge(1-\eta)h$ without loss of generality. Put $\delta=\theta-\theta'$ and $X=\theta\sin\theta\cos\theta'+\theta'\sin\theta'\cos\theta\ge0$. Using $\cos\varphi\le1$,
$$\frac{dG}{dt}\ge(h\theta-h'\theta')\sin\delta+\lambda(1-\eta)hX,\qquad h\theta-h'\theta'=h\delta+(h-h')\theta'.$$
Now $\theta'|\sin\delta|\le X$. Indeed, if $\theta'\le\theta$ then $0\le\sin\delta\le\sin\theta\cos\theta'$ and $\theta'\le\theta$. If $\theta'>\theta$ then $|\sin\delta|\le\cos\theta\sin\theta'$. Hence
$$\frac{dG}{dt}\ge h\delta\sin\delta+(\lambda-2\eta)hX\ge\frac\lambda2hX\ge0,$$
where $\lambda(1-\eta)-\eta\ge\lambda-2\eta$ because $\lambda\le1$.

So no bond loses. If $b\in B$ is bad, then $h=h'=1$ and one angle, say $\theta$, starts at $\ge\pi/4$. For $t\in[\frac12,1]$ both angles are at most $\frac\pi2e^{-1/2}<0.96$, so their cosines exceed $0.57$, and $\theta(t)\ge\frac{\pi}{4e}>0.28$. So $X\ge0.28\cdot\sin(0.28)\cdot0.57>0.04$, and $G$ gains at least $\frac12\cdot\frac\lambda2\cdot0.04=\lambda/100$.

(ii) *The Ising factor is not quite $e^{\sum J}$.* Along the path every $J_b$ increases. By Griffiths' second inequality (BORROWED) $\partial\ln Z_{\rm Ising}/\partial J_b=\langle\sigma\sigma'\rangle\ge\tanh J_b$. So $\ln W$ rises by at least $\beta\sum_b\Delta G_b-\sum_b\int(1-\tanh J_b)\,dJ_b$. Each integral is at most $\ln2$, and also at most $\Delta J_b\le4\pi\beta\max(h,h')$. The number of bonds at distance $d$ from $V$ is at most a constant times $(d+1)|V|$, and $|V|\le2|B|$. Therefore the total loss is at most
$$\sum_b\min(\ln2,\;4\pi\beta\max(h,h'))\le C_\lambda(1+\ln\beta)^2|B|,$$
since only distances up to about $\kappa^{-1}\ln\beta$ matter.

(iii) *Volume factor.* On the sphere, the Jacobian at $x$ is $e^{-h_x}\sin(e^{-h_x}\theta_x)/\sin\theta_x\ge e^{-2h_x}$. The product is at least $e^{-2\sum h_x}\ge e^{-C_\lambda|B|}$.

Let $A$ be the event that all of $B$ is bad. Then $Z\ge\int_{T(A)}W=\int_A W(T\cdot)\,{\rm Jac}\ge e^{(\beta\lambda/100-C_\lambda(1+\ln\beta)^2-C_\lambda)|B|}\int_AW$. This is the claim.

*Step 3, contours.* Given the environment, if $\sigma_x\ne\sigma_y$ there is a cut $\gamma$ (a set of bonds separating the box into two connected sides, one holding $x$ and the other $y$) on which all neighbors disagree. Flipping one side shows that this has probability at most $\prod_{b\in\gamma}e^{-2J_b}$. A good bond has $J_b\ge\beta/2$. Averaging over the environment with Step 2,
$$E\prod_{b\in\gamma}e^{-2J_b}\le\sum_{B\subset\gamma}\varepsilon^{|B|}e^{-\beta(|\gamma|-|B|)}=(\varepsilon+e^{-\beta})^{|\gamma|}.$$

*Counting cuts of size $n$.* In a square of side $L$, the smaller side $S$ of the cut ($|S|\le L^2/2$) has $|S|\le2n^2$. Check: if no row or column is full, each nonempty row and column gives a cut bond, so $n\ge2\sqrt{|S|}$. If some row is full, every column is nonempty and at most half of them are full, so $n\ge L/2\ge\sqrt{|S|/2}$. Columns are the same. So the cut has a bond within distance $2n^2$ of $x$ or of $y$. By planarity the dual bonds of $\gamma$ form a simple path or loop, so there are at most $Cn^53^n$ cuts. The sum $\sum_{n\ge2}Cn^53^n(\varepsilon+e^{-\beta})^n$ is below $\frac1{16}$ for $\beta$ large.

*Step 4, finish.* If $u_x\le\frac12$ then every bond at $x$ is bad, so this has probability at most $\varepsilon$. Since $\langle\sigma_x\sigma_y\rangle_J\ge0$ (Griffiths),
$$\langle z_xz_y\rangle\ge\tfrac14E\big[\langle\sigma_x\sigma_y\rangle_J;\,u_x,u_y>\tfrac12\big]\ge\tfrac14\big(1-\tfrac18-2\varepsilon\big)\ge\tfrac18 .$$
The same sign trick on each horizontal component (fix its absolute values, use Griffiths) gives $\langle s^1_xs^1_y\rangle\ge0$ and $\langle s^2_xs^2_y\rangle\ge0$. So $\langle s_x\cdot s_y\rangle\ge\frac18$. $\square$

So for $\lambda>0$ forgetting stops completely. At small $\beta$ it still happens (A1 adapts), so there is a transition.

### $\lambda<0$ (likes the horizontal plane), $-1<\lambda<0$

- **No long-range order in the horizontal components, power-law upper bound.** PROVED: the argument of A2 uses only rotations in the horizontal plane, which are still symmetries, so it applies to $\langle s^\perp_x\cdot s^\perp_y\rangle$ word for word.
- **Large $\beta$: a power-law lower bound on the horizontal correlations, so no exponential forgetting.** EXPECTED (GUESS as labelled here). The arrows lie near the equator, a circle, and the model acts like $N=2$ with a BKT transition.
- **How close to a theorem.** Given the $z$'s, the horizontal parts are exactly an $N=2$ model with couplings $\beta\sqrt{1-z_x^2}\sqrt{1-z_y^2}$, and Ginibre applies. When the $z$ coupling is switched off ($\lambda=-1$) I believe this reduces to B2 by known comparison inequalities. For small $|\lambda|$ one would show that weak bonds are rare, as in Step 2 with the map pushing toward the equator, and then use a BKT theorem for $N=2$ with random sparse weak bonds. I recall work of that kind (Dario and Garban), but have not checked that it covers this dependent case. I do not recall a published theorem for every small $\lambda<0$.
- $\langle z_xz_y\rangle$ is expected to decay exponentially (GUESS).

**How cold is cold enough?** GUESS from scaling: $\lambda$ grows about like $\ell^2$, and matters once $|\lambda|\xi^2\sim1$ with $\xi\sim e^{2\pi\beta}$. So the change happens near $\beta\approx\frac1{4\pi}\ln\frac1{|\lambda|}$, for either sign, up to smaller corrections. A tiny $\lambda$ always wins in the end, but only at very low temperature.

---

## Twist T2: what a proof of A must use

Any correct proof must use the **exact full $O(3)$ symmetry**. If its argument also ran for $\lambda\neq0$, it would prove something false (by the theorem above, for $\lambda>0$). So the following are **not enough**, alone or together. The first claim is PROVED as a deduction from T1.

- "Spins are on $S^2$", "$N=3$", "there are no vortices", "the interaction is short range, ferromagnetic, reflection positive". All hold for $\lambda>0$.
- Rotation symmetry about one axis plus a flip. All hold for $\lambda>0$.
- An estimate with room to spare that is uniform in $\beta$. For any fixed $\lambda>0$, however small, the conclusion fails at large $\beta$.

Two refinements:

- At one fixed $\beta$, with a finite forgetting length, a small enough $\lambda$ should do no harm. The allowed size must shrink to zero as $\beta\to\infty$, presumably like $e^{-4\pi\beta}$ (GUESS). So a proof may be stable at each $\beta$, but not uniformly.
- A step-by-step averaging proof must keep the symmetry exactly at every step. An error that breaks it by a tiny amount is multiplied by about 4 at each doubling of scale. Identities that follow from the full symmetry (Ward identities) are natural tools.

From other cases: the proof must also use that the group is **non-abelian** (else it would prove B's false statement), and that the sheet is **two-dimensional** (BORROWED: Fröhlich, Simon and Spencer 1976 proved long-range order for $O(3)$ in three dimensions at large $\beta$).

*For Yang-Mills (analogy only):* gauge symmetry is the counterpart, and it too must be used exactly.

---

## Twist T3: general $N\ge3$

Let $T=1/\beta$. On smooth configurations $\beta\sum s\cdot s'=\text{const}-\frac1{2T}\int|\nabla s|^2$.

### One-loop term: worked out here (formal calculation, not a proof)

Split $s=\sqrt{1-|\phi|^2}\,n+\sum_{a=1}^{N-1}\phi_ae_a$, with $n$ slow, $e_a$ an orthonormal frame perpendicular to $n$, and $\phi$ the fast ripples. To second order in $\phi$, the part of $|\nabla s|^2$ that renormalizes $|\nabla n|^2$ is
$$|\nabla n|^2\big(1-\langle|\phi|^2\rangle\big)+\sum_{a,b}\langle\phi_a\phi_b\rangle(\nabla n\cdot e_a)(\nabla n\cdot e_b).$$
Ripples between scale 1 and $\ell$ have $\langle\phi_a\phi_b\rangle=\delta_{ab}g$ with $g=T\int\frac{d^2p}{(2\pi)^2p^2}=\frac T{2\pi}\ln\ell$. The total is $|\nabla n|^2[1-(N-1)g+g]=|\nabla n|^2[1-(N-2)g]$. The frame's own rotation contributes only frame-dependent terms that must cancel by symmetry. I use this and do not show it. So
$$\frac1{T(\ell)}=\frac1T-\frac{N-2}{2\pi}\ln\ell .$$

### Two-loop term: remembered

$$\ell\frac{dT}{d\ell}=b_1T^2+b_2T^3+\dots,\qquad b_1=\frac{N-2}{2\pi},\qquad b_2=\frac{N-2}{(2\pi)^2}.$$

A consistency check, also from memory: the general two-loop formula for a curved target is $\frac{T^2}{2\pi}R_{ij}+\frac{T^3}{8\pi^2}R_{iklm}R_j{}^{klm}$. On the unit sphere $R_{ij}=(N-2)g_{ij}$ and $R_{iklm}R_j{}^{klm}=2(N-2)g_{ij}$, which gives the same $b_1,b_2$.

### From these to $m$: worked out here

The forgetting length is the scale where $T(\ell)$ reaches some fixed value $T_*$ of order 1:
$$\ln\frac1m=\int_T^{T_*}\frac{dT'}{b_1T'^2+b_2T'^3+\dots}=\int_T^{T_*}\Big(\frac1{b_1T'^2}-\frac{b_2}{b_1^2T'}+O(1)\Big)dT'=\frac1{b_1T}+\frac{b_2}{b_1^2}\ln T+O(1).$$
So
$$m\sim C\,T^{-b_2/b_1^2}\,e^{-1/(b_1T)},\qquad \frac1{b_1T}=\frac{2\pi\beta}{N-2},\qquad \frac{b_2}{b_1^2}=\frac1{N-2},$$
$$\boxed{m\sim C_N\,\beta^{\frac1{N-2}}\,\exp\Big(-\frac{2\pi\beta}{N-2}\Big)}\qquad\text{(PREDICTION)}$$

- The exponential comes from the one-loop term, the power from the two-loop term. Later terms change only the constant and add factors $1+O(1/\beta)$.
- Redefining $T\to T+cT^2+\dots$ shifts $1/T$ by a constant, so the exponential rate and the power do not depend on the scheme. The constant $C_N$ does.
- $N=3$: $\beta e^{-2\pi\beta}$. $N=4$: $\beta^{1/2}e^{-\pi\beta}$.
- **Check at large $N$.** The spherical model has $\beta=N\int\frac{d^2p}{(2\pi)^2}\frac1{\hat p^2+m^2}\approx\frac N{4\pi}\ln\frac{32}{m^2}$, so $m\approx\sqrt{32}\,e^{-2\pi\beta/N}$. The exponential agrees with the formula, and the power tends to 0 as it should.

### What goes strange at $N=2$

- $b_1=b_2=0$. The circle is flat, so all perturbative terms vanish. $T$ does not run, the integral above has no meaning, and the exponents $\frac{2\pi\beta}{N-2}$ and $\frac1{N-2}$ blow up. The formula gives no answer. It does not give a small gap.
- Read as a hint, $\frac{2\pi\beta}{N-2}\to\infty$ suggests an infinite forgetting length. For large $\beta$ that agrees with B: a whole line of temperatures with power-law decay.
- But it misses small $\beta$, where forgetting is exponential. That comes from vortices, whose weight is like $e^{-\text{const}\cdot\beta}$ and which no power series in $T$ can see. Near the transition the known prediction is $\xi\sim\exp\big(c/\sqrt{\beta_c-\beta}\big)$, a different shape from the $N\ge3$ formula.

---

## What I would check first if someone doubted me

1. **Part A.** The direction rests on Polyakov's picture and on the problem's statement that it is now settled. Read exactly what the 2026 proofs state: every $\beta$, free edges, constants independent of the box, and this lattice action.
2. **T1, Step 2(i) and (ii).** This is the new-to-me argument, and nobody has checked it. Test $dG/dt\ge\frac\lambda2hX$ numerically over all angles, and recheck that the Ising loss is only $(\ln\beta)^2$ per bond of $B$.
3. **T1, box shape.** The cut counting uses square boxes. In a long thin box, a short cut across the middle breaks it, and the bound should fail.
4. **B3.** That the Fröhlich-Spencer lower bound is stated for, or transfers to, the free-edge state.
5. **$b_2$.** It is remembered. The power of $\beta$ in D, E and T3 depends on it.
6. **E.** Which version of the row [[a-row-of-magnets]] uses.
