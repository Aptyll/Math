---
title: Big squares in four dimensions
summary: The right number of dimensions and the right kind of force, but on a coarse grid.
date: 2026-12-23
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
The constants must not depend on the box.
- **B.** Give a number for $B_0$ that your proof allows.
- **C.** As $B\to0$, find the leading behavior of $\langle W_p\rangle$, and of the best rate $m(B)$ for two parallel squares facing each other along a grid axis. Say which steps are proved and which are only a count of leading terms.
- **D.** Point to the exact line of your proof that fails when $B$ grows.
- **E.** Real space needs $a\to0$, which here means $B\to\infty$. Explain why the proof in A does not give a gap in real space, even though $m$ is above zero.

## What it teaches for the next rung

A gap can be proved in four dimensions, with the right group, in a box of any size. It also shows where the proof stops. The next rung asks if that stop is only a weak proof, or if something real can go wrong.
