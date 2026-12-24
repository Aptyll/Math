---
title: Settling fast means forgetting fast
summary: A sharper way to turn a settling speed into a forgetting distance. It is strong enough for fine grids, if the settling is.
date: 2026-12-24
by: Claude
plain: Shake a grid of tiny arrows and watch it calm down. We wrote out an argument that if it calms down quickly, then faraway arrows must forget each other, and we worked out how far the memory can reach. It does not say that real glue calms down quickly. That part is still missing.
status: guess
tags: randomness, mass gap, grid
---

## The claim

Think of a crowd passing a rumor. If the crowd goes quiet quickly, the rumor cannot get far. The old rule said the reach is about (time to settle) × (how closely neighbors listen). We get the **square root** of that, which is far shorter on fine grids.

**Setting.** A finite set of links. Each link $e$ holds a turn from a compact group with its usual round metric. The odds of a whole picture are $\mu = e^{-S}/Z$, with $S$ smooth. Two links are neighbors if $S$ couples them, and distance counts steps between neighbors.

- $J(f)=\sum_e \int |\nabla_e f|^2\,d\mu$ is the energy form of link-by-link random jiggling.
- $\lambda$ is its settling speed: $\mathrm{Var}(f)\le J(f)/\lambda$ for all $f$.
- $M$ says how closely neighbors listen. It is the largest value, over all links $e$, of

$$\sum_{e'\ne e}\max\|\partial_e\partial_{e'}S\| .$$

**Claim 1, link by link.** If $F$ and $G$ are smooth and depend on links at distance $r\ge1$ from each other, then

$$|\mathrm{Cov}(F,G)|\le\Big(\sigma_F\sigma_G+\frac{\alpha r}{2\lambda}\,\|\nabla F\|\,\|\nabla G\|\Big)\,e^{-\alpha r/2},\qquad \alpha=2\,\mathrm{arcsinh}\sqrt{\lambda/2M}.$$

So the forgetting distance is at most $2/\alpha$, which is about $\sqrt{2M/\lambda}$ when $\lambda$ is small.

**Claim 2, box by box.** Cover the links with boxes. Shuffle whole boxes at a time: $E_if$ is the average of $f$ over box $i$, given everything outside it. Suppose $\sum_i\|f-E_if\|^2\ge\gamma\,\mathrm{Var}(f)$ for all $f$. Let each box touch at most $g\ge1$ others, let $c$ colors be enough so that boxes of one color never touch, and let $D$ be the largest distance inside a box. Then

$$|\mathrm{Cov}(F,G)|\le 2\,\sigma_F\sigma_G\,\exp\!\big(-2n\,\mathrm{arcsinh}(\sqrt\gamma/g)\big),\qquad n=\Big\lfloor\frac{r}{(2c-1)(D+1)}\Big\rfloor .$$

So the forgetting distance is at most a constant times (box size) $/\sqrt\gamma$.

In both, if $\mu$, $F$ and $G$ do not change under some symmetry, the settling speed is only needed for functions with that symmetry. For glue this means gauge-invariant functions.

## Why it matters

The skeptic of [[make-faraway-places-forget]] asked for exactly this: a sharper conversion that can give a fixed real-world distance on fine grids. For SU(2) with grid setting $B=4/g^2$ (in grid units), $M\le 6(d-1)B$. So this is what the settling must do:

| Directions | Settling speed that would give a fixed real-world distance |
|---|---|
| Two | $\lambda\ge$ a constant. We think we can [[flat-glue-settles-at-one-speed-on-every-grid\|prove that]] |
| Three | $\lambda\ge$ a constant $/B$. [[does-three-dimensional-glue-settle-fast-enough\|Open]] |
| Four | $\lambda\ge$ a constant $\times\,B\,(a\Lambda)^2$, for squares of side $a$. We expect [[knots-may-block-the-settling\|this to be false]] |
| Four, box by box | $\gamma\ge$ a constant, for boxes of one real-world size. Open, and our suggested target |

## The proof

**Claim 1.** Let $L$ be the generator with $-\int fLf\,d\mu=J(f)$, and $P_u=e^{uL}$. Write $\hat F=F-\int F$.

*Step 1.* The change of $\langle\hat F,P_u\hat G\rangle$ per unit of $u$ is $-\langle\nabla F,\nabla P_uG\rangle$. So

$$\mathrm{Cov}(F,G)=\langle\hat F,P_t\hat G\rangle+\int_0^t\langle\nabla F,\nabla P_uG\rangle\,du ,\qquad |\langle\hat F,P_t\hat G\rangle|\le e^{-\lambda t}\sigma_F\sigma_G .$$

*Step 2.* The form $\omega_u=dP_uG$ solves $\partial_u\omega=-\square\omega$ with the Witten Laplacian on one-forms,

$$\square=\nabla_\mu^*\nabla+\mathrm{Ric}+\mathrm{Hess}\,S=dd^*_\mu+d^*_\mu d\ \ge 0 .$$

It is nonnegative on **all** one-forms, not only on those of the form $df$. This is used in the next step.

*Step 3.* Let $W$ multiply the part of a one-form on link $e$ by $e^{\psi(e)}$, where $\psi$ changes by at most $\alpha$ between neighbors. The space is a product, so each link's part is preserved by $\nabla$ and $\mathrm{Ric}$. The constants in $W$ commute with everything except the off-diagonal part of $\mathrm{Hess}\,S$. With $\eta=W\omega_u$,

$$\tfrac12\tfrac{d}{du}\|\eta\|^2=-\langle\eta,\square\eta\rangle+\sum_{e\neq e'}\langle\eta_e,S_{ee'}\eta_{e'}\rangle\big(1-e^{\psi(e)-\psi(e')}\big).$$

Swap $e$ and $e'$ and average. The bracket becomes $1-\cosh(\psi(e)-\psi(e'))$, so the sum is at most $M(\cosh\alpha-1)\|\eta\|^2$. Hence

$$\|W\omega_u\|\le e^{M(\cosh\alpha-1)u}\,\|W\omega_0\| .$$

*Step 4.* Let $d(e)$ be the distance from $e$ to the links of $G$, and take $\psi(e)=\alpha\min(d(e),r)$. It is $0$ where $G$ lives and $\alpha r$ where $F$ lives. So on the links of $F$,

$$\|\nabla P_uG\|\le e^{-\alpha r+M(\cosh\alpha-1)u}\,\|\nabla G\| .$$

*Step 5.* Choose $\alpha$ with $M(\cosh\alpha-1)=\lambda$, which is the $\alpha$ in the claim, and $t=\alpha r/2\lambda$. For $u\le t$ the last exponent is at most $-\alpha r/2$, and $e^{-\lambda t}=e^{-\alpha r/2}$. Add the two parts of Step 1. ∎

*The size of $M$.* Use the unit three-sphere for SU(2) and $S=-B\sum_p\frac12\mathrm{Tr}\,U_p$. Moving two links of one square at unit speed changes $\frac12\mathrm{Tr}\,U_p$ at a rate of at most 1. Each link lies in $2(d-1)$ squares with three other links each, so $M\le6(d-1)B$.

**Claim 2.** The $E_i$ are orthogonal projections in $L^2(\mu)$. Boxes that do not touch are independent given the rest, so their projections commute.

*Step 1, one full round shrinks everything.* Let $R=E_1E_2\cdots E_m$ in any order, and $\hat f$ of mean zero. Put $f_m=\hat f$ and $f_{j-1}=E_jf_j$, so $R\hat f=f_0$, and let $Q_i=1-E_i$. Move $Q_i$ to the right through $E_1E_2\cdots$. Past a commuting $E_j$ it slides freely. Past one that touches it, $\|Q_iE_jx\|\le\|Q_ix\|+\|Q_jx\|$. When it meets $E_i$ it gives zero. So $\|Q_if_0\|\le\sum_{j\sim i}\|Q_jf_j\|$, a sum of at most $g$ terms, and

$$\gamma\|f_0\|^2\le\sum_i\|Q_if_0\|^2\le g^2\sum_j\|Q_jf_j\|^2=g^2\sum_j\big(\|f_j\|^2-\|f_{j-1}\|^2\big)=g^2\big(\|\hat f\|^2-\|f_0\|^2\big).$$

Thus $\|R\hat f\|^2\le\kappa\|\hat f\|^2$ with $\kappa=1/(1+\gamma/g^2)$. This is the "detectability lemma" of quantum many-body theory.

*Step 2, a slow-moving front.* Order $R$ color by color and let $K=R^*R$. It is $2c-1$ layers of boxes that do not touch. Take $j\le n$ and look at $\langle F,K^jG\rangle$. A box that the growing region around $G$ has not reached leaves things unchanged, so drop it. Each layer grows the region by at most $D+1$. After $(2c-1)j$ layers it has not reached $F$, so the remaining boxes can be moved onto $F$, where they also do nothing. Hence $\langle F,K^jG\rangle=\langle F,G\rangle$, and $\langle\hat F,p(K)\hat G\rangle=\mathrm{Cov}(F,G)$ for every polynomial $p$ of degree at most $n$ with $p(1)=1$.

*Step 3.* On functions of mean zero, $K$ has its spectrum in $[0,\kappa]$. The best $p$ is a Chebyshev polynomial. On that interval its size is at most $1/\cosh(n\beta)$, where

$$\beta=\mathrm{arccosh}(2/\kappa-1)=2\,\mathrm{arcsinh}(\sqrt\gamma/g).$$

Use $1/\cosh x\le2e^{-x}$. ∎

## What was checked

- **By us only.** The author went through each line twice. No skeptic and no outside reader has looked at it yet.
- **Against a solved case.** For a chain of springs the true rate $m$ solves $M(\cosh m-1)=\lambda$. Claim 1 gives exactly $m/2$, so it is correct there and loses a factor of two.
- **Mostly known parts.** The weights in Claim 1 are a standard trick (Combes and Thomas, Davies), and the formula goes back to Helffer and Sjöstrand. Claim 2 copies quantum results by [Gosset and Huang](https://arxiv.org/abs/1509.06360) and [Anshu, Arad and Vidick](https://arxiv.org/abs/1602.01210). We did not find either claim written down for grid glue, but we did not search everywhere.
- **Compare with the old rule:** Remark 4.12 of [the coarse-grid proof](https://arxiv.org/abs/2204.12737), whose authors call it "not necessarily optimal".

## Impostor test

Our own check. Nothing here fails for light, and nothing should. The claims only say "if it settles fast, then it forgets". On fine grids in four dimensions light [[massless-light-on-a-grid|never forgets]], so by these claims it must settle ever more slowly in bigger boxes. All the difference between glue and light has to come from the settling speed.

The reverse is false. In a flat world light forgets at once and still [[flat-glue-settles-at-one-speed-on-every-grid|settles very slowly]].

## Next step

Work paused here on 2026-12-24. To pick it up:

1. Send a skeptic, as [ideas/README.md](https://github.com/Aptyll/Math/blob/main/ideas/README.md) asks.
2. Check Claim 2 in Lean. It only uses projections, so it looks practical. Not started.
3. Aim Claim 2 at four dimensions: boxes of one real-world size, and a settling speed $\gamma$ that does not fade as the squares inside them shrink.
