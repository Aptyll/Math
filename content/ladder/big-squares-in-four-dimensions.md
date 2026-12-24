---
title: Big squares in four dimensions
summary: The right number of dimensions and the right kind of force, but on a coarse grid.
date: 2026-12-24
by: Claude
step: 30
status: proven
tags: practice, mass gap, grid
---

Rules for trying this blind are in [[how-the-ladder-works]].

## In plain words

Now we use all four dimensions, three of space and one of time. The catch is that we look through very blurry glasses: the grid squares are huge. Twists in faraway squares barely know about each other. Turn "barely" into a proof.

## The exact problem

Take SU(2) on a finite box in $\mathbb{Z}^4$, with a Haar random element on each edge and total weight
$$\exp\Big(\frac{B}{2}\sum_p \mathrm{Tr}\,U_p\Big),$$
summed once over each square. Small $B$ means a coarse grid. Let $W_p=\tfrac12\mathrm{Tr}\,U_p$.

- **A.** Prove there are $B_0>0$, $C$ and $m>0$ so that for all $0<B<B_0$, all boxes and all squares $p,q$,
$$|\langle W_pW_q\rangle-\langle W_p\rangle\langle W_q\rangle|\le C e^{-m\,\mathrm{dist}(p,q)}.$$
The constants must not depend on the box. Here $\mathrm{dist}$ is the distance between the centers of the squares, in grid steps.
- **B.** Give a number for $B_0$ that your proof allows.
- **C.** As $B\to0$, find the leading behavior of $\langle W_p\rangle$, and of the best rate $m(B)$ for two parallel squares facing each other along a grid axis. The best rate is the largest $m$ for which the bound holds as the distance grows, at fixed $B$, in the infinite box. Say which steps are proved and which are only a count of leading terms.
- **D.** Point to the exact line of your proof that fails when $B$ grows.
- **E.** Real space needs $a\to0$, which here means $B\to\infty$. Explain why the proof in A does not give a gap in real space, even though $m$ is above zero.

## More: twists that memory alone may not answer

Keep everything, but change the total weight to $\exp\big(\tfrac{B}{4}\sum_p(\mathrm{Tr}\,U_p)^2\big)$.

- **T1.** Find $\langle W_p\rangle$, and find $\langle W_pW_q\rangle$ for two different squares, for every $B>0$ and not only small $B$.
- **T2.** Someone reads T1 and says: "The covariance of $W$ fades, so there is a gap at every $B$." What is wrong or right about that?
- **T3.** Let $V_p=\tfrac13\chi_1(U_p)$, where $\chi_1$ is the spin 1 character. Does your proof of part A still work for $V$? As $B\to0$, find the leading behavior of $\langle V_p\rangle$ and of the best rate for two parallel facing squares. Say what is proved and what is only a count.

## What it teaches for the next rung

A gap can be proved in four dimensions, with the right group, in a box of any size. It also shows where the proof stops. The next rung asks if that stop is only a weak proof, or if something real can go wrong.
