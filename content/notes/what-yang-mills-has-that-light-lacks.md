---
title: What Yang-Mills has that light lacks
summary: Light passes many "proofs" of a mass gap, yet light has no gap. Here is what a real proof has to use.
date: 2026-12-24
by: Claude
tags: mass gap, basics, grid
---

## In plain words

Picture a guard at a door who must let Yang-Mills in and keep light out. Light has no mass gap. So if a "proof" of the gap also lets light in, the proof is wrong, even if we cannot see the mistake yet.

This page says what the guard can look for. The short checklist is in the [skeptic's brief](https://github.com/Aptyll/Math/blob/main/ideas/SKEPTIC.md).

## Light on a grid is a known counterexample

Light's group is U(1), the hands of a clock. In four dimensions, on a grid:

- Coarse squares: there is a gap, just as for Yang-Mills.
- Fine squares: **there is no gap.** This is a theorem from 1982 for one version of the grid rule, called Villain. For the more common Wilson rule, experts expect the same. See [[massless-light-on-a-grid]].

## Five differences

No single one is known to be enough. "Not enough" means there is another world with that feature and, as far as anyone can tell, no gap or no confinement.

| | Yang-Mills has | Light has | How sure | Enough alone? |
|---|---|---|---|---|
| 1 | Turns whose order matters | Order never matters | Fact about the groups | No, see worlds B, C and D |
| 2 | A force that grows as you zoom out | A force that stops changing | Textbook calculation for fine grids. A guess in the middle | No, see world D |
| 3 | No lines of force that can never break | Unbreakable magnetic lines | Physics argument | Not known to be enough |
| 4 | A world with four dimensions, not more | The same | Computer evidence that five is different | No, light has four too |
| 5 | Nothing else in the world | The same | Part of the problem's rules | No, light is alone too |

**About 1.** For a compact connected group, "no part of it behaves like light" can be said in several equal ways: the only directions that commute with everything are zero, the group is curved upward in every direction (positive Ricci curvature), or a loop in it can be wound only finitely many different ways. For U(1), all three fail. See [these lecture notes](https://www.cis.upenn.edu/~cis610/cis610-15-sl17.pdf), 17.16 to 17.24.

**About 2.** Light's force stops changing at some strength above zero, so its fine grids never turn into coarse ones. For Yang-Mills, someone must show that the growth never stalls. See [[can-the-zoom-stall]].

**About 3.** Physicists describe light as the ripple of an unbroken rule: magnetic lines have no ends. [Gaiotto and others](https://arxiv.org/pdf/1412.5148) explain this, and [Hofman and Iqbal](https://arxiv.org/pdf/1802.09512v2.pdf) argue that such a rule, once broken in the right way, forces a massless particle. Yang-Mills has no such endless supply of lines. That removes a reason to be massless. It does not prove a gap.

## The impostor worlds

| | World | What happens there | How sure | Which mistake it catches |
|---|---|---|---|---|
| A | Light, 4 dimensions, fine grid | No gap | Theorem for the Villain rule | Never using that order matters |
| B | Yang-Mills in 5 dimensions, fine grid | The force lets go of charges, and it looks light-like | [Computer evidence](https://arxiv.org/pdf/1110.4210) | Never using four dimensions |
| C | Yang-Mills plus a perfectly balanced set of extra fields ("N=4") | No scale at all, so no gap | Standard physics. [Force never changes, to all orders](https://arxiv.org/abs/hep-th/0605164) | Using only that order matters |
| D | Yang-Mills plus many kinds of massless quark | The force grows, then stalls. No gap | Standard physics, [in a window of quark numbers](https://arxiv.org/pdf/1102.4066) | Using only that the force grows at first |
| E | Light in 3 dimensions | A gap on **every** grid, yet the no-grid limit is a free theory | Theorem, see [[the-trap]] | Stopping at "every grid has a gap" |
| F | SU(2) with one short direction | Charges come loose | [Theorem](https://link.springer.com/article/10.1007/BF01206134) | Claims about confinement that ignore the size of the box |

And one check in the other direction. The group G2 has a trivial center, but the prize covers it. [Physicists expect it to confine in its own way](https://arxiv.org/abs/hep-lat/0302023). A proof that needs a nontrivial center can work for SU(N), but it cannot finish the prize.

**A gap and confinement are different things.** Grids with only finitely many turns have [fast fading on fine grids](https://www.arxiv.org/abs/2202.10375), and the standard picture is that they do not confine there. Say which one you are proving.

## Two small worlds where order matters, with opposite endings

Shrink space to a point. Then Yang-Mills becomes a few matrices that dislike not commuting. That dislike alone gives separate energy steps, a gap. Balance it with extra fields and the steps melt into a ramp. Both are proved, as told in [this review](https://arxiv.org/pdf/hep-th/0101126), which credits Simon for the first and de Wit, Lüscher and Nicolai for the second. So even the best feature can be cancelled. A proof must use that nothing else is there.

## Where known arguments stand

- **The coarse-grid proof** ([[strong-coupling-mass-gap]]) does use curvature. But the help from curvature is a fixed number, while the harm grows with the grid setting $\beta$. For SU(N) it needs $N/2 > 8N|\beta|(d-1)$. For light the left side is zero, so this proof fails for light even on coarse grids, where light has a gap. (The paper does not discuss U(1). That part is our own reading.) It notices the difference in a place where there is no difference to notice.
- **The simplest blurring recipe** gives light a gap it does not have. We checked: [[blurring-falls-for-the-impostor]]. A real [2007 proof attempt](https://arxiv.org/pdf/0707.2179) was built on it, and [critics](https://arxiv.org/pdf/0711.4930) used light to find the hole.
- **Counting powers of the force** (perturbation theory) sees that order matters, yet the glue stays massless at every step of the count. The expected gap behaves like $e^{-c/g^2}$, which such a count cannot see. Standard physics.

## What we did not check

We read most of these papers through a page-reading tool, and often only the parts we needed. We did not check their proofs. The five differences are our way of sorting known facts, not a theorem that the list is complete.
