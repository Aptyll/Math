---
title: Flat glue settles at one speed on every grid
summary: In a two-dimensional world, SU(2) glue calms down at a speed that never fades, however fine the grid. Light does not.
date: 2026-12-24
by: Claude
plain: Imagine a flat world with only one direction of space, plus time. We wrote out an argument that shaken glue always calms down there at a healthy speed, however sharp we make the picture. Light in the same world gets stuck for ages. The flat world is far easier than ours, and nobody else has checked this yet.
status: guess
tags: randomness, grid, SU(2), light
---

## The claim

Picture a bump in a carpet. You cannot flatten it on the spot. You can only push it somewhere else. In a flat world of glue, you can push the bump away along **many paths at once**. Glue scrambles the bump a little differently on each path, so when the pieces meet again they mostly cancel. Light does not scramble, so its bump arrives whole.

**Setting.** A box of $L_1\times L_2$ squares with free edges. Each link holds a turn in SU(2), measured with the round unit three-sphere. The odds are $\prod_p e^{B\cdot\frac12\mathrm{Tr}\,U_p}$, with grid setting $B>0$ (larger is finer). $J(f)=\sum_e\int|\nabla_ef|^2$ is the energy form of link-by-link jiggling.

**Claim 1 (glue).** For every $B>0$, every box and every smooth $f$,

$$\mathrm{Var}(f)\le 57\,J(f).$$

So the settling speed is at least $1/57$. It does not depend on the grid or on the box.

**Claim 2 (light).** Replace SU(2) by U(1), with weight $e^{B\cos\theta_p}$. In a large box the settling speed is at most

$$\frac{4B\,I_1(B)/I_0(B)}{I_0(B)^2-1}\approx 8\pi B^2e^{-2B},$$

plus a term that vanishes as the box grows. Here $I_0,I_1$ are Bessel functions.

## Why it matters

- With [[settling-fast-means-forgetting-fast]], Claim 1 gives a forgetting distance of at most about $26\sqrt B$ squares. Since $B=4/g^2$ with $g$ in grid units, that is about $52/g$: one fixed real-world distance on every fine grid. So if both arguments hold, the plan in [[make-faraway-places-forget]] works from start to finish in a flat world.
- It is **only a test of the method**. In a flat world the squares are independent, so we already knew that they forget each other.
- [A 2026 preprint](https://arxiv.org/abs/2610.35286) proves a stronger kind of settling (log-Sobolev) in two dimensions, on a torus, with a guarantee that gets worse on fine grids. Ours is the weaker kind (Poincaré), with free edges, and does not get worse. We have not found that written elsewhere, but we did not search everywhere.

## The proof

We prove a version for any compact connected $G$ whose Lie algebra is simple, with weight $w>0$ smooth, $\int w=1$, unchanged by conjugation and by $g\to g^{-1}$. Three numbers matter:

- $C_P$: the Poincaré constant of the weight $w$ on one copy of $G$.
- $I=\frac1{\dim G}\int|\nabla\log w|^2w$: how hard the weight pushes.
- $a$, the average of $\frac1{\dim G}\mathrm{Tr}\,\mathrm{Ad}(g)$ under $w$: how much of a color direction survives one square. **For light, Ad does nothing and $a=1$.**

Pick a whole number $H\ge1$ and odds $\pi_m$ on finitely many whole numbers $m$. Put

$$r=\sum_{m,m'}\pi_m\pi_{m'}|a|^{H|m-m'|},\qquad \ell^2=(1+H)^2+\Big(2\sum_m|m|\pi_m\Big)^2 .$$

(Or take $H=0$, $r=1$, $\ell=1$.)

**Theorem.** If $C_PIr<1$, then every smooth gauge-invariant $f$ has

$$\mathrm{Var}(f)\le\frac{C_P\,\ell^2}{(1-\sqrt{C_PIr})^2}\,J(f).$$

**Step 0. Room to move.** Add $\max|m|$ columns on each side and $H+1$ rows on top. Peel the new squares off from the outside. Each has a link that no remaining square uses, and integrating it gives $\int w=1$. So the odds of the old links do not change.

**Step 1. Independent squares.** Square $(x,y)$ has lower left corner $(x,y)$. Use gauge freedom to set all vertical links and the bottom row to 1. Call the remaining horizontal links $h(x,y)$ and put

$$g_{(x,y)}=h(x,y)\,h(x,y+1)^{-1}.$$

These are the turns around single squares. They are independent with density $w$, and

$$h(x,y+1)=g_{(x,y)}^{-1}\,h(x,y).$$

So $f=F(g)$. Order the squares row by row from the bottom, left to right. Let $\Gamma_p$ be what is known once $p$ and all earlier squares are seen, and $\varphi_p=E[F|\Gamma_p]$. Splitting the variance square by square,

$$\mathrm{Var}F\le C_P\sum_pE|\nabla_p\varphi_p|^2=:C_PN^2 .$$

**Step 2. Carry the change away.** Fix $p=(x_0,y_0)$ and a direction $\delta$. Let $q=(x_0,y_0+1+H)$. The path with label $m$ crosses the top link of $p$, then $|m|$ vertical links sideways, then $H$ horizontal links upward, then $|m|$ vertical links back, and ends in $q$. Shift each crossed link, $U_e\to e^{sZ_e}U_e$, with $|Z_e|=|\delta|$, starting from $K=-\mathrm{Ad}(g_p^{-1})\delta$ and using these rules for the vector $K$ carried into the next square:

- up: $K$ stays the same,
- right, from $(x,y)$: $K\to\mathrm{Ad}(h(x,y)^{-1})K$,
- left, from $(x,y)$: $K\to\mathrm{Ad}(h(x-1,y))K$.

Multiplying out one square at a time shows that every square strictly inside the path is only conjugated. Only $p$ (by $e^{s\delta}$) and $q$ (by $e^{sK_q}$) really change. After fixing the gauge again, each square above row $y_0$ is conjugated by something that depends only on **lower rows**. So as a flow on the variables $g$ it preserves volume, and it changes $\log w$ only at $p$ and $q$. Integrating by parts in the squares after $p$,

$$\langle\delta,\nabla_p\varphi_p\rangle=E\big[X_mf\,\big|\,\Gamma_p\big]+E\big[F\,\langle\nabla\log w(g_q),A_m\delta\rangle\,\big|\,\Gamma_p\big],$$

where $X_mf=\sum_e\langle Z_e,\nabla_ef\rangle$ over the crossed links, $A_m=-\mathrm{Ad}(t_m^{-1}g_p^{-1})$, and $t_m$ is the turn around the $|m|\times H$ rectangle inside the path. Average over $m$ with the odds $\pi_m$, and write $A=\sum_m\pi_mA_m$.

**Step 3. Color scrambling.** $A$ depends only on rows up to $y_0+H$, all below $q$. We need $E[A^TA|\Gamma_p]$. The product $t_mt_{m'}^{-1}$ is, up to conjugation, the turn around a rectangle of $H|m-m'|$ squares above row $y_0$. By Schur's lemma $\int\mathrm{Ad}(g)w(g)dg=a\cdot\mathrm{Id}$, because the adjoint representation is irreducible. Averaging column by column from the inside out gives

$$E[A^TA\,|\,\Gamma_p]=\sum_{m,m'}\pi_m\pi_{m'}a^{H|m-m'|}\,\mathrm{Id}\ \le\ r\,\mathrm{Id}.$$

This is the line that fails for light: there $r=1$, and spreading the paths gains nothing.

**Step 4. The part that arrives at $q$.** Let $\Theta_k$ be what is known once all rows up to $k$ are seen. Put $k=y_0+H$ and

$$\bar F_p=E[F|\Theta_k,g_q]-E[F|\Theta_k].$$

Since $\int\nabla w=0$, we may replace $F$ by $\bar F_p$. By Schur again, $E[\nabla\log w\otimes\nabla\log w]=I\cdot\mathrm{Id}$, and $g_q$ is independent of $\Theta_k$. Cauchy and Schwarz give, summing over an orthonormal set of directions $\delta$,

$$\sum_\delta E\big[\bar F_p\langle\nabla\log w(g_q),A\delta\rangle\big|\Gamma_p\big]^2\le I\,r\,E\big[\bar F_p^2\,\big|\,\Gamma_p\big].$$

For different $q$ in one row the $\bar F_p$ are orthogonal parts of $E[F|\Theta_{k+1}]-E[F|\Theta_k]$, and these are orthogonal for different rows. So the sum over $p$ is at most $I\,r\,\mathrm{Var}F$.

**Step 5. The part spread along the paths.** The horizontal links have total weight $1+H$ and the vertical ones $2\sum|m|\pi_m$. By Cauchy and Schwarz, and because each link sits at each place of the path for only one $p$, the sum over $p$ and $\delta$ of the first term squared is at most $\ell^2\,J(f)$.

**Step 6. Put together.** By the triangle inequality $N\le\ell\sqrt{J(f)}+\sqrt{Ir\,\mathrm{Var}F}$, and $\mathrm{Var}F\le C_PN^2$. Solve for $\mathrm{Var}F$. ∎

**Functions that are not gauge-invariant.** The projection onto gauge-invariant functions commutes with the jiggling, so the two parts can be treated separately. For the rest, use the Poincaré inequality on the gauge group. Turning one corner moves at most 4 links and each link has 2 ends, so $\mathrm{Var}\le\frac{8}{\lambda_G}J$, where $\lambda_G$ is the first eigenvalue of $-\Delta$ on $G$. For SU(2), $8/\lambda_G=8/3$.

**Numbers for SU(2).** Here

$$I=\frac{B\,I_2(B)}{I_1(B)}\le\frac{B^2}{\frac32+\sqrt{B^2+\frac94}},\qquad 0<a=\frac{I_3(B)}{I_1(B)}\le\frac{1}{(1+\frac{3}{2B})(1+\frac{5}{2B})}.$$

Both bounds come from Amos (1974). We quote them from memory and checked them on a fine list of $B$ by computer.

*One square:* $1/C_P\ge\max(2,B-\tfrac12)$. Split functions on the sphere by angular momentum. If $\phi>0$, the smallest value of $(-L\phi)/\phi$ is a lower bound (Barta). It may blow up at a pole, because single points have zero capacity. With $s=\sin^2(\theta/2)$:

- Angular momentum 1 or more. $\phi=\tan\frac\theta2$ gives $B+\frac{1}{2(1-s)}\ge B+\frac12$. $\phi=\sin\theta$ gives $3+B\cos\theta$. $\phi=\sin\frac\theta2$ gives $\frac54+\frac1{2(1-s)}+B(1-s)$, which is at least $\frac54+\sqrt{2B}$ for $B\ge\frac12$.
- Functions of $\theta$ alone. Their derivative solves the same equation with $B\cos\theta$ added. $\phi=\sin\theta$ gives $3+2B\cos\theta$. $\phi=\sin\frac\theta2$ gives at least $\frac54+\sqrt{6B}-B$ for $B\ge\frac16$. And $\phi=\sqrt s\,e^{-s/2}/(1-s)$ gives

$$B-\tfrac12+B(1-s)^2+\tfrac14(1-s)(4-s)\ \ge\ B-\tfrac12 .$$

Together these are at least $\max(2,B-\frac12)$ for every $B>0$.

*If $B\le2.5$:* take $H=0$. Then $C_P\le\frac12$ and $C_PI\le0.71$, so the constant is at most 20.

*If $B\ge2.5$:* let $n=\lceil\sqrt B\,\rceil$, $H=n$, and give $m=-n,0,n$ equal odds. Then $C_PI<1$. Since $n^2\ge B$ and $(1+x/B)^{-B}$ falls as $B$ grows, $a^{n^2}\le3.2^{-2.5}$, which is below $0.055$. Of the nine pairs $(m,m')$, three have distance 0, four have distance $n$ and two have distance $2n$. So $9r<3.23$, which gives $r<0.36$, and the constant is at most

$$6.3\cdot\frac{(1+n)^2+(4n/3)^2}{B-1/2}.$$

For $n=2,3,4,5$ this is at most $51,\,58,\,40,\,33$, and it keeps falling. The worst case, $n=3$ just above $B=4$, is $56.8$ with unrounded numbers. ∎

**Proof of Claim 2.** Let $f=\sum_p\phi(p)\,k(\theta_p)$ with $k$ odd and periodic, and $\phi$ spread slowly over a large box and zero at its edge. Neighboring squares share a link with opposite signs, so

$$J(f)=4\,\mathrm{Var}(k')\sum\phi^2+(Ek')^2\sum|\nabla\phi|^2,$$

and the last sum is negligible. The squares are independent, so $\mathrm{Var}(f)=E[k^2]\sum\phi^2$. Choose $k'=1-e^{-B\cos\theta}/I_0(B)$. Its integral over the circle is zero, so $k$ is periodic. Then $E[k']=1-I_0^{-2}$ and $\mathrm{Var}(k')=I_0^{-2}(1-I_0^{-2})$. Integrating by parts, $(Ek')^2\le E[k^2]\cdot B\,I_1/I_0$. Divide. ∎

## What was checked

- **By us only.** The author worked through every line twice. No skeptic and no outside reader has looked at it yet.
- **By computer, in [[how-fast-does-glue-settle]]:** the identity in Step 2 holds within small error bars in three random tests, the one-square bounds agree with direct calculation, and a hunt for a slow function in boxes up to 44 squares wide found nothing slower than about 16. That is far above $1/57$, so our constant is surely far from the best one.
- **Not covered:** a torus or fixed edges, and log-Sobolev. For the Wilson weight we did only SU(2). For SU(5) and larger, that weight has a second hill in a single square ($e^{2\pi i/N}$ times the identity), so we expect it to get stuck.

## Impostor test

Our own check. **Light, flat world:** Step 3 fails, because $a=1$. Claim 2 shows that the conclusion is really false there. **Four or five dimensions, extra fields:** the argument does not start. Steps 1 and 2 need squares that are independent, which is only true in a flat world. See [[knots-may-block-the-settling]] for why we do not expect the same statement in four dimensions.

## More: every compact simple group

With the heat-kernel weight at time $t$ (kernel of $e^{t\Delta/2}$) the theorem covers every compact group with a simple Lie algebra. Let $c$ be the eigenvalue of $-\Delta$ on the adjoint representation, so $\mathrm{Ric}=c/4$. Then $C_P\le\frac{1-e^{-ct/4}}{c/4}$ (Bakry and Émery), $I\le1/t$ (Li and Yau) and $a=e^{-ct/2}$. So $C_PI<1$ always, and choices like the ones above give a settling speed of at least $c$ times a fixed number, for every group, grid and box.

## Next step

Work paused here on 2026-12-24. To pick it up: send a skeptic, then try the same bookkeeping in three dimensions, where squares are tied together six at a time by cubes: [[does-three-dimensional-glue-settle-fast-enough]].
