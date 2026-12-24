# Attempt 1: the-trap

Made 2026-12-23 by a fresh Claude agent that saw only the problem text and used no web, code or other files. Saved word for word. "PROVED" is the solver's own label: no human expert has checked it. **This gives away the answers.** The question was tightened a little afterwards.


## What I recognised

| Part | Status |
|---|---|
| A | Knew the answer and the source (Polyakov's picture; Göpfert and Mack's theorem). Did not re-prove it. |
| B | Knew the answer and sources (Osterwalder-Seiler; Guth; Fröhlich-Spencer). The two arguments in B2 and B3 I worked out here, using familiar tools (duplicate variables, a Peierls bound). |
| C | Knew it. |
| D | Knew it (Göpfert-Mack). Constants recomputed here. |
| E | Knew it. |
| T1 | Knew it (Wegner duality, low-temperature expansion). |
| T2 | Knew the idea, wrote the argument here. |
| T3 | Knew it, full proof here. |

## Short answers

- **A.** Gap for every $\beta>0$.
- **B.** Gap for small $\beta$. No gap for large $\beta$: a massless photon.
- **C.** Monopoles are points in $d=3$ and closed loops in $d=4$. Points always screen. Loops screen only if $\beta$ is small.
- **D.** A free scalar field of fixed mass. $\sigma/m^2\to\infty$.
- **E.** The proof is wrong: it would prove a false statement for U(1). A correct one must use that SU(2) does not commute.
- **T1.** Gap at both ends. Area rule at small $\beta$ only.
- **T2.** Gap exactly when the U(1) factor has one, whatever the SU(2) coupling.
- **T3.** Gap for all $\beta$, because the squares are exactly independent.

## 0. Set-up used in A to D

Work in a finite box with free boundary, then let it grow. The limit exists and is translation invariant (BORROWED: Ginibre's inequality makes averages of cosines monotone when squares are added).

Treat the $n_p$ in the Villain weight as random too, and put $X_p=\theta_p-2\pi n_p$, so $X=d\theta-2\pi n$. Let $m=dn$, an integer on each 3-cube. It obeys $dm=0$. This is the monopole charge.

**Step 0 (PROVED).** *$X=Y-2\pi\nu_m$. Here $Y$ is Gaussian with covariance $\beta^{-1}P$, where $P$ is the orthogonal projection onto $\operatorname{im} d$ (exact 2-cochains). It is independent of $m$. $\nu_m$ is the unique 2-cochain in $\operatorname{im} d^*$ with $d\nu_m=m$, and $m$ has weight $\exp(-2\pi^2\beta|\nu_m|^2)$.*

Proof. A box has no cohomology in degrees 1, 2, 3, over the integers or the reals. So given $m$, the field $n$ is fixed up to $dk$ with $k$ an integer 1-cochain. Summing over $k$ unwraps $\theta\in[0,2\pi)^E$ to a real 1-cochain $A$, up to gauge. So $X=dA-2\pi n_m$ with weight $e^{-\frac\beta2|X|^2}$. Split $n_m$ into its exact part, which is absorbed into $dA$, and the part orthogonal to $\operatorname{im}d=\ker d$. That second part lies in $\operatorname{im}d^*$ and is $\nu_m$. The square splits by Pythagoras. $\square$

So the theory is **light waves ($Y$) times a gas of monopoles ($m$) with Coulomb forces**. In $d=3$, $|\nu_m|^2=(m,Gm)$ with $G$ the lattice Green function.

## A. Three dimensions: gap for all $\beta>0$

**A1. Small $\beta$ (BORROWED: the convergent strong-coupling expansion, Osterwalder-Seiler 1978).** By Poisson summation $v_\beta(\theta)\propto 1+2\sum_{k\ge1}e^{-k^2/2\beta}\cos k\theta$. This is within $O(e^{-1/2\beta})$ of a constant. Expand $\prod_p(1+\rho_p)$ with $\rho_p$ uniformly small. Only connected clusters of squares joining $p$ to $q$ contribute to the covariance, and each square costs a small factor. This gives exponential decay, in every dimension.

**A2. Large $\beta$, the picture (heuristic, so GUESS as a derivation).** The charge $m$ is an unconstrained integer on each cube, since there are no 4-cubes. One monopole costs a finite amount, so its fugacity is
$$z=e^{-2\pi^2\beta G(0)},\qquad G(0)\approx0.2527 .$$
The volume is unlimited, so there is a positive density of monopoles however large $\beta$ is. A plasma of free charges screens. In sine-Gordon form the action is
$$\frac1{2(4\pi^2\beta)}(\nabla\varphi)^2-2z\cos\varphi,$$
so
$$m_D^2\approx 8\pi^2\beta\,e^{-2\pi^2\beta G(0)}\approx 8\pi^2\beta\,e^{-4.99\beta}>0 .$$
The gap is tiny but not zero.

**A3. The theorem (BORROWED: Göpfert and Mack, about 1982).** For exactly this Villain model in $d=3$: the string tension is positive for every $\beta$. For large $\beta$ it is at least $\text{const}\cdot m_D/\beta$. In the scaling limit the model has mass $m_D$ and becomes a massive free field. The method is an iterated Mayer expansion with Debye screening, in the line of Brydges and Brydges-Federbush.

**Named gap.** From memory, their statement for *all* $\beta$ is the area rule, and their statement about mass is for large $\beta$. I did not prove exponential decay of this particular covariance at *intermediate* $\beta$. Monotonicity in $\beta$ moves the area rule across the middle range, but I found no such argument for truncated correlations. So the answer for the middle range is a GUESS in this write-up, though a strongly believed one: no transition is expected.

**Decision: every $\beta>0$. Sure: 97%.**

## B. Four dimensions: small $\beta$ gap, large $\beta$ no gap

**B1. Small $\beta$: gap (BORROWED).** Same as A1.

**B2. A photon in $\sin\theta$ forces slow decay in $\cos\theta$ (PROVED).** Any $d$, any $\beta$:
$$\operatorname{Cov}(\cos\theta_p,\cos\theta_q)\ \ge\ \tfrac12\,\langle\sin\theta_p\sin\theta_q\rangle^2 .$$

Proof. Take an independent copy $\theta'$. Write $\theta=\alpha+\gamma$, $\theta'=\alpha-\gamma$ on edges, with $\alpha,\gamma$ independent and uniform. This gives the right law, because $(\alpha,\gamma)\mapsto(\alpha+\gamma,\alpha-\gamma)$ is a homomorphism of the torus onto itself. With $a,g$ the plaquette sums of $\alpha,\gamma$,
$$v_\beta(a+g)\,v_\beta(a-g)=\sum_{n,n'}e^{-\beta(a-\pi(n+n'))^2-\beta(g-\pi(n-n'))^2}=\sum_{\epsilon\in\{0,1\}}w_\epsilon(a)w_\epsilon(g),$$
$$w_\epsilon(a)=\sum_{k\equiv\epsilon\ (2)}e^{-\beta(a-\pi k)^2}>0 .$$
So the joint law of $(\alpha,\gamma)$ is a mixture $\sum_\epsilon p_\epsilon\,\mu_\epsilon\otimes\mu_\epsilon$ over $\epsilon\in\{0,1\}^{\text{squares}}$. Let $f_\epsilon=\mu_\epsilon(\sin a_p\sin a_q)$ and $k_\epsilon=\mu_\epsilon(\cos a_p\cos a_q)$.

- Since $\cos\theta_p-\cos\theta'_p=-2\sin a_p\sin g_p$, the covariance is $\frac12\cdot4\sum p_\epsilon f_\epsilon^2=2\sum p_\epsilon f_\epsilon^2$.
- Since $\sin a_p\cos g_p=\frac12(\sin\theta_p+\sin\theta'_p)$, and cross terms vanish by independence and the symmetry $\theta\to-\theta$, we get $\frac12\langle\sin\theta_p\sin\theta_q\rangle=\sum p_\epsilon f_\epsilon k_\epsilon$.
- As $|k_\epsilon|\le1$, Cauchy-Schwarz gives $\frac14\langle\sin\theta_p\sin\theta_q\rangle^2\le\sum p_\epsilon f_\epsilon^2$.

Combine, then let the box grow. $\square$

So if the cosine covariance fades exponentially, so does $\langle\sin\theta_p\sin\theta_q\rangle$.

**B3. At large $\beta$ in $d=4$ the electric field is massless (PROVED, for the field $J$ below).** Let $J_p=J(\theta_p)=-v_\beta'(\theta_p)/v_\beta(\theta_p)=\beta\,E[X_p\mid\theta]$. This is a smooth odd function of $\theta_p$.

*Claim. For $\beta$ large, $\sum_q|\langle J_pJ_q\rangle|=\infty$ for some $p$. So this local correlation does not fade exponentially.*

Let $K_{pq}=E[X_pX_q]$. Given $\theta$ the $n_p$ are independent, so $K_{pq}=\beta^{-2}\langle J_pJ_q\rangle$ for $p\ne q$. By Step 0, $K=\beta^{-1}P+4\pi^2\operatorname{Cov}(\nu_m)$.

*(i) Exact test fields.* If $g=dA$ then $(g,Kg)=\beta^{-1}|g|^2$, because $\nu_m\perp\operatorname{im}d$.

*(ii) Coexact test fields.* If $g=d^*h$ then $(g,\nu_m)=(h,m)$, so $(g,Kg)=4\pi^2E(h,m)^2$. I show $E(h,m)^2\le\delta(\beta)|d^*h|^2$ with $\beta\,\delta(\beta)\to0$.

- *Comparison with a local model.* Each 3-cube has 6 faces and each square lies in at most 4 cubes, so $\|d\|^2\le24$ and $|\nu_m|^2\ge|m|^2/24$. For a discrete Gaussian $e^{-Q(m)/2}$ on a lattice, $E(h,m)^2$ goes down when $Q$ goes up. Reason: along a path with $\dot Q=\sum_i(a_i,\cdot)^2$ the derivative is $-\frac12\sum_i\operatorname{Cov}((h,m)^2,(a_i,m)^2)$. With $u=m+m'$ and $w=m-m'$ (independent and identically distributed given their common class mod 2), each covariance equals $\frac12\sum_cp_c\langle(h,u)(a_i,u)\rangle_c^2\ge0$. So we may replace the true weight by $e^{-b|m|^2}$ with $b=\pi^2\beta/12$.
- *Loops.* On the dual lattice $m$ is an integer flow with no sources inside the box. It may leave through the boundary. Split it into connected pieces $m_\gamma$, joined through interior dual vertices. The local weight is a product over pieces, and flipping the sign of one piece changes nothing. So cross terms vanish: $E(h,m)^2=E\sum_\gamma(h,m_\gamma)^2$. Deleting a piece shows that a given $m_\gamma$ appears with probability at most $e^{-bN}$, $N=|m_\gamma|^2$.
- *Filling.* A flow of total size at most $N$ is $dn_\gamma$ for an integer $n_\gamma$ with $|n_\gamma|_1\le CN^2$, living within distance $CN$ of $\gamma$. (Break it into closed loops and cone each one off with coordinate paths. For arcs ending on the boundary, first close them outside the box by a path of comparable length, fill in $\mathbb{Z}^4$, then restrict.) So $(h,m_\gamma)=(d^*h,n_\gamma)$, and $(g,n_\gamma)^2\le|n_\gamma|_1\sum_p|n_\gamma(p)|g_p^2$.
- *Counting.* At most $C_0^N$ connected flows of size $N$ pass through a given place. So $E(h,m)^2\le|g|^2\sum_{N\ge1}C N^{8}C_0^Ne^{-bN}$. This is $O(e^{-b})|g|^2$ for large $\beta$.

So for $\beta$ large, $(g,Kg)\le\frac12\beta^{-1}|g|^2$ for coexact $g$. Bounds (i) and (ii) do not depend on the box, so they survive in the limit for test fields of finite support.

*(iii) Contradiction.* Suppose $K$ is absolutely summable. Then for a slowly varying field $g$ pointing mostly along the 12-plane, $(g,Kg)/|g|^2\to\kappa:=\sum_qK_{pq}$, summed over squares $q$ parallel to $p$. Use two such fields, with $\chi$ a smooth bump:
- $g=dA$ with $A=\chi(x_1/R)\prod_{i\ne1}\chi(x_i/R^2)\,dx_2$;
- $g=d^*h$ with $h=\chi(x_3/R)\prod_{i\ne3}\chi(x_i/R^2)\,dx_1dx_2dx_3$.

In both, the 12-component is of order $1/R$ and the others of order $1/R^2$. The first gives $\kappa=\beta^{-1}$, the second gives $\kappa\le\frac12\beta^{-1}$. Impossible. $\square$

**B4. From $J$ to the exact quantity asked about (BORROWED: Fröhlich and Spencer 1982; Guth 1980 for the deconfined phase).** B3 concerns $J(\theta_p)$, which mixes $\sin\theta_p,\sin2\theta_p,\dots$. For $\sin\theta_p$ alone I rely on the Fröhlich-Spencer massless phase: at large $\beta$ the long-distance behaviour is that of a free photon with a slightly changed coupling, so $\langle\sin\theta_p\sin\theta_q\rangle$ falls like $|x|^{-4}$ times an angular factor. By B2 the cosine covariance is then at least of order $\beta^{-2}|x|^{-8}$ along suitable directions, so it is not exponential. **Named gap:** I did not derive the $\sin\theta$ statement myself, and I quote the paper from memory.

The expected exact rate for cosines is $|x|^{-8}$, not $|x|^{-4}$, because $\cos\theta\approx1-\theta^2/2$ emits two photons (GUESS as an asymptotic law).

**In between.** Ginibre monotonicity (BORROWED) makes loop averages increase with $\beta$, so the area-rule region is one interval. I do not decide what happens near the transition.

**Sure: small $\beta$ gap 99%. Large $\beta$ no gap 98%.**

## C. What causes the difference

The mechanism is the same in both: monopoles, which exist because the angle is wound on a circle. If they float freely they scramble the field and give the photon a mass. What differs is their shape.

- **In $d=3$ a monopole is a point.** It has a fixed price, about $5\beta$. The number of places to put it grows with the volume. For any $\beta$, however large, a big enough region contains some. So they always screen.
- **In $d=4$ a monopole is a closed loop** (the condition $dm=0$ now says something). A loop of length $L$ costs about $c\beta L$, and there are about $e^{c'L}$ loops. Both are proportional to $L$, so $\beta$ decides. For small $\beta$ huge loops are everywhere and screen. For large $\beta$ only tiny loops survive. Each looks neutral from afar, so they only adjust the photon's strength.

B3 shows this exactly. In $d=4$, $E(h,m)^2\le\delta|d^*h|^2$: loops feel only the *variation* of $h$. In $d=3$ free points give about $(\text{density})\cdot|h|^2$, which is far larger for slowly varying $h$. That is what cancels the massless part.

## D. Continuum limit in $d=3$

**D1 (BORROWED: Göpfert-Mack).** Keep $M=m(\beta)/a$ fixed as $a\to0$. The lattice gap must go to zero, so $\beta\to\infty$, roughly $\beta\approx0.40\log(1/a)$ by A2. The limit exists and is a **free scalar field of mass $M$**: Gaussian, with particles that do not interact. (That a vanishing lattice gap forces $\beta\to\infty$ also uses that the gap stays away from 0 on bounded ranges of $\beta$. See the named gap in A.)

**D2. Ratio (follows from the BORROWED bound).** $\sigma\ge c\,m/\beta$ in lattice units, so
$$\frac{\sigma}{m^2}\ \ge\ \frac{c}{\beta\,m(\beta)}\ \longrightarrow\ \infty,$$
since $m(\beta)$ is exponentially small. The ratio has no units, so it is the same in real units.

The semiclassical value (GUESS): the sheet spanning the loop is a sine-Gordon wall across which $\varphi$ jumps by $2\pi$. Its tension is $8m/(4\pi^2\beta)=2m/(\pi^2\beta)$, so $\sigma/m^2\approx2/(\pi^2\beta m)$.

**Meaning.** With the gap fixed, the string becomes infinitely strong and no finite-energy trace of the charges is left. The theory has a gap but is trivial. If one instead fixes the electric coupling $e^2=1/(\beta a)$, the gap vanishes in real units and what remains is free massless light (BORROWED: Gross, 1983). No choice keeps both mass and tension finite and non-zero. For SU(2) one hopes for a finite ratio and particles that interact.

**Sure: 96% on both.**

## E. What to tell the person

"Your proof has an error. U(1) is a compact group. In four dimensions at large $\beta$ it has a massless photon and no gap (B). Your argument claims a gap there, so some step is false, even if we have not found it. Run each step on U(1) at large $\beta$ and see which one breaks."

Three warnings:

- A proof valid only for small $\beta$ is not refuted, but it is old, and it says nothing about the continuum limit, which needs large $\beta$.
- The $d=3$ result does not help. It works for a reason special to $d=3$: point monopoles.
- Finite groups do not rescue "every $\beta$". $\mathbb{Z}_N$ with $N$ large has a massless middle phase in $d=4$ (BORROWED: Fröhlich-Spencer).

**One thing a proof for SU(2) must use:** the group does not commute, $[A_\mu,A_\nu]\ne0$. The gluons carry charge and act on each other. This is what makes the effective coupling grow at long distance (asymptotic freedom), so that large $\beta$ on small squares flows toward small $\beta$ on big ones. In U(1), without monopole loops, the coupling does not flow at all. Non-commutativity is necessary, not sufficient: see T2.

**Sure: 99%.**

## T1. Signs only, $d=4$

**Small $\beta$: gap and area rule (BORROWED: strong-coupling expansion, as in A1).** Each square is $\cosh\beta(1+\sigma_p\tanh\beta)$. The loop average needs a sheet of squares filling the loop, which gives about $(\tanh\beta)^{\text{area}}$.

**Large $\beta$: gap but no area rule (BORROWED: Wegner 1971; low-temperature cluster expansion, Marra and Miracle-Solé).**

- *Gap.* Squares with $\sigma_p=-1$ form closed surfaces on the dual lattice, and each such square costs $e^{-2\beta}$. The smallest surface comes from flipping one edge and has 6 squares. The number of surfaces of size $A$ through a point is at most $C^A$. So at large $\beta$ it is a dilute gas of small surfaces, the expansion converges, and local correlations fade exponentially. There is no continuous wave to carry a photon, because a sign cannot be changed a little.
- *Loop.* The loop average is the average of $(-1)^{\text{linking}}$. Small surfaces far from the loop do not link it. Only those near it count, so $-\log\langle W\rangle\le C e^{-12\beta}\cdot\text{perimeter}$. This is a perimeter rule.
- *Duality check.* The model is dual to itself under $\tanh\beta^*=e^{-2\beta}$, with fixed point $\beta=\frac12\log(1+\sqrt2)\approx0.44$. Square-type correlations map to each other, so a gap at small $\beta$ matches a gap at large $\beta$. The loop does not map to a loop, so its rule may change.

**Lesson.** Large $\beta$ here has a gap without an area rule. So "gap" does not imply "area rule", and they are different questions. A gap is about whether local ripples fade. The area rule is about whether static charges are bound. T2 suggests the reverse failure too: if the SU(2) factor also has an area rule, then at large U(1) coupling parameter an SU(2) loop keeps it while the combined world has no gap.

**Sure: 98%.**

## T2. SU(2) $\times$ U(1), $d=4$

The weight is a product and so is Haar measure, so the two factors are **independent**.

**No gap when U(1) has none (PROVED, given B).** A quantity built only from U(1) angles is a local quantity of the combined world, with the same covariance as in U(1) alone. So for large $\beta_1$ there is no gap, for any $\beta_2$.

**Gap when both have one (PROVED for finite sums of products).** For $F=fg$ and $F'=f'g'$, with $f,f'$ from SU(2) and $g,g'$ from U(1),
$$\operatorname{Cov}(F,F')=\operatorname{Cov}(f,f')\operatorname{Cov}(g,g')+\operatorname{Cov}(f,f')\langle g\rangle\langle g'\rangle+\langle f\rangle\langle f'\rangle\operatorname{Cov}(g,g').$$
Each term fades exponentially. For general local quantities use the transfer matrix $T_1\otimes T_2$: with top values set to 1, its next value is the larger of the two next values (sketch, relying on the BORROWED reflection positivity and a uniform rate in each factor).

**Answer.** The combined world has a gap for every local quantity exactly when the U(1) factor does. So: all $\beta_2$ when $\beta_1$ is small, no $\beta_2$ when $\beta_1$ is large. In the middle the U(1) factor decides, and I do not locate the boundary.

**On "simple".** The word is not decoration. SU(2) $\times$ U(1) is compact and does not commute, and it still fails. "Simple" forbids a commuting factor in which a photon can hide. It also leaves one coupling, not several. A product of simple groups would be fine by the formula above, so the real enemy is the U(1) factor. "Simple" here allows a finite centre, such as $\pm1$ in SU(2).

**Sure: 98%.**

## T3. Two dimensions

**Gap for every $\beta>0$ (PROVED).** Take a finite box. The map from edge angles to square angles is a homomorphism of tori. It is onto: go through the squares row by row, left to right, and fix each one with its right-hand edge, which no earlier square uses. So it sends uniform measure to uniform measure. The $\theta_p$ are therefore independent, each with density proportional to $v_\beta$. For $p\ne q$ the covariance is **exactly zero**, in every box and in the limit. $\square$

Also PROVED: the average of a loop around area $A$ is $\langle e^{i\theta_p}\rangle^A=e^{-A/(2\beta)}$, an exact area rule.

**Why it is a poor guide.** There are no 3-cubes, so there is no constraint tying squares together, no monopoles, and no direction for a wave to be transverse to. No photon exists that could be massless. The gap is there because nothing travels, not because something acquired a mass. The same argument gives a gap for every compact group, so $d=2$ cannot tell U(1) from SU(2). It "supports" the false claim in E. In $d\ge3$ the squares of each cube are tied together, light waves exist, and one must explain what stops them.

**Sure: 99.9%.**

## What is not proved here

1. A: exponential decay in $d=3$ at large and middle $\beta$. Large is borrowed. For the middle I am sure only of the borrowed area rule.
2. B: the $\sin\theta$ power law at large $\beta$, borrowed. My own proof covers $J(\theta_p)$, not $\cos\theta_p$ alone.
3. D: existence of the limit and the tension bound, borrowed.
4. T1: convergence of the expansions, borrowed.
5. All citations are from memory. Years and exact wording may be slightly off.

## What I would check first if someone doubted me

1. **B3(ii)**, since it is new here: the comparison lemma (does $E(h,m)^2$ really fall as $Q$ rises?) and the filling bound for arcs that end on the boundary. A small computer test of the lemma on a rank 2 lattice would be quick.
2. **B2**, by direct numerical integration on one 3-cube: is $\operatorname{Cov}(\cos,\cos)\ge\frac12\langle\sin\sin\rangle^2$?
3. The Göpfert-Mack paper: whether the *mass gap*, and not only the area rule, is stated for all $\beta$.
4. The Fröhlich-Spencer paper: the exact observable for which the power law is shown.
