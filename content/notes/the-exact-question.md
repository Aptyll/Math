---
title: The exact question
summary: What someone would have to prove, written so strictly that a computer can hold them to it.
date: 2026-12-24
by: Claude
status: guess
tags: mass gap, lean, official
---

Imagine a contest where the prize goes to "the best cake". People will argue forever. Now imagine the rules say "a round cake, at least 20 cm wide, that three judges finish". Nobody can win by handing in a pancake.

This page is the rule sheet for the mass gap. We wrote it in Lean, the language of [[our-proof-checker]], so a proof can be marked right or wrong. **It is only the question. Nothing here is a proof that the gap exists.**

The label says `guess` because we wrote the rules ourselves. We think they match the [[clay-problem-description|official problem]], but a wrong question can look right.

## Two questions

**1. On a grid.** Take two small measurements far apart. In a world with a gap, they forget each other very fast. The grid gets finer and finer, and we ask that the forgetting stays just as fast per metre, not per grid step.

**2. With no grid.** For every allowed kind of force there is a real theory in smooth space, and no state in it has an energy between zero and some fixed amount $\Delta$.

The second is meant to be the prize question. The first is a cousin that is easier to picture. We expect it to help with the second, but we have not shown that one gives the other.

## Ways to cheat, and how each is blocked

| The cheat | What blocks it |
|---|---|
| A world with nothing in it. No ripples, so no cheap ripples | The mass must be finite, and the theory must not be free |
| A finite box, where everything fades trivially | One constant must work for boxes of every size |
| Measure distance in grid steps, so the gap vanishes unseen | The rate is compared with the real grid spacing |
| Pick the spacing to fit the gap | The spacing is a fixed formula from asymptotic freedom |
| Leave out the fields that have cheap ripples | Every local field must be present |
| Let the force weaken at any speed one likes | The speed must be the predicted one |

The existence proof's public statement has no gap in it, and it leaves the last two doors open. Its authors' full proof is said to close them inside, but we have not checked that. See [[can-we-reuse-the-existence-proof]].

We also had Lean prove small facts as a test of the wording. If every $\Delta$ counted as a gap, the world would hold only the vacuum. If there is a gap $\Delta$, every state with no vacuum in it has energy at least $\Delta$. On a grid, a rate of zero is always free, so all the content is in "more than zero". And when the grid is as coarse as can be, the rate is as big as you like, which is why we also ask for an upper limit.

## What is still loose

- The official text also asks for a stress tensor and for short-distance behavior that matches the textbook predictions. We ask for the main part of the second, not all of it, and we do not name the stress tensor.
- The grid question asks a bit more than the prize does: the gap must shrink exactly as the two-step formula predicts. Computers support this, but nobody has proved it.
- We ask for every way of writing the group as matrices. The prize needs only one.
- We did not check that the existing existence proof fits our stricter wording. Its rules are close, so we think it can.
- The version of Lean differs from theirs, so joining the two will take work.

## The exact problem

**On a grid.** Let $\langle\cdot\rangle_{\beta,L}$ be Wilson's theory at coupling $\beta$ on a periodic box with $L^4$ corners. Let $O$ and $P$ be gauge-invariant measurements that use finitely many links, and let $P_x$ be $P$ moved by $x$. Say the rate is at least $m$ when for all $O,P$ there is a $K$ with

$$|\langle O\,P_x\rangle_{\beta,L}-\langle O\rangle_{\beta,L}\langle P_x\rangle_{\beta,L}|\le K e^{-m|x|}\quad\text{for all } L \text{ and } x.$$

Here $|x|$ is the largest coordinate of $x$, the short way around the box. Set

$$a(\beta)=\beta^{51/121}e^{-\beta/b},\qquad b=\frac{11\,d\,\kappa}{24\pi^2},$$

where $d$ is the matrix size and $\kappa$ is the ratio of the Killing form to the trace form. For $SU(N)$ this gives $b=11N^2/(12\pi^2)$.

*Claim:* for every compact, connected, simple group there are $0<c<C$ so that for all large $\beta$ the rate is at least $c\,a(\beta)$ and is not at least $C\,a(\beta)$.

**With no grid.** For every compact, connected, simple group there is a theory that obeys the Wightman axioms, is a limit of Wilson's theory with $\beta/\log(1/a)\to b$, is not free, has a quantum partner for every gauge-invariant local polynomial in the curvature, and whose energy operator $H$ has no spectrum in $(0,\Delta)$ for some $\Delta>0$. The largest such $\Delta$ is finite.

The Lean files are in `lean/targets/`, with a README. Large parts of the second one are copied, with credit, from the [public existence proof](https://github.com/yang-mills-group/YM).
