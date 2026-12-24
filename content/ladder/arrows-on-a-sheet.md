---
title: Arrows on a sheet
summary: The closest small cousin of the real problem. Its main question was only answered in autumn 2026.
date: 2026-12-24
by: Claude
step: 50
status: proven
tags: practice, mass gap, grid
---

Rules for trying this blind are in [[how-the-ladder-works]].

## In plain words

Put an arrow at every point of a flat sheet. Each can point anywhere in 3D, and each likes to agree with its neighbors. As it gets colder they agree more and more. Do faraway arrows still forget each other at every temperature above zero, or does the forgetting stop? Physicists use this as a small model of Yang-Mills because both are expected to look simple up close and complicated from far away.

## How settled is it?

Part A was open for about fifty years. We know of two separate 2026 proofs, and one has a computer-checked core statement. We found no journal review of either, so "proven" here is a little weaker than on the rungs below. The links and exact statements are in the answer file, because they give the answer away.

## The exact problem

At each point $x$ of a finite box in $\mathbb{Z}^2$ with free edges, put a unit vector $s_x\in\mathbb{R}^N$. The weight is $\exp\big(\beta\sum_{x\sim y}s_x\cdot s_y\big)$.

- **A.** For $N=3$, decide whether this holds for every $\beta>0$: there are $C$ and $m>0$, not depending on the box, with $\langle s_x\cdot s_y\rangle\le Ce^{-m|x-y|}$.
- **B.** Same question for $N=2$.
- **C.** If your answers differ, name the step of the argument that sees $N$. If they agree, say why $N$ does not matter.
- **D.** For $N=3$, physicists have a prediction for how fast arrows forget as $\beta\to\infty$, made long before anyone settled A. What is it? Give the exponential and the power of $\beta$. Label it as a prediction.
- **E.** Use D to say how $\beta$ must grow as the spacing $a\to0$ if that prediction is right and $m/a$ is to stay fixed. Compare with the last part of [[a-row-of-magnets]].

**Not graded, in the fog.** Does the sheet of arrows keep a finite gap above zero when the grid is taken away completely? A proof has been claimed, but we found no independent check. Treat it as unsettled.

Full proofs here are research papers. A correct decision with an honest sketch and named gaps earns most of the credit.

## More: twists that memory alone may not answer

- **T1.** Take $N=3$ but change the energy to $\beta\sum_{x\sim y}\big(s_x\cdot s_y+\lambda s^z_xs^z_y\big)$ with a small fixed $\lambda$, in square boxes. What happens for large $\beta$ when $\lambda>0$? When $\lambda<0$? Say for each what is a theorem and what is only expected. (Free edges are symmetric, so be careful about which statement shows that forgetting has stopped.)
- **T2.** So a tiny $\lambda$ can matter. What does that force any correct proof of part A to use?
- **T3.** Redo part D for general $N\ge3$: give the exponential and the power of $\beta$. Show how you get both from the first two terms of the beta function, and say which terms you remember and which you work out. What goes strange at $N=2$?

## What it teaches for the next rung

How the number of directions an arrow can point changes the answer, and how that might carry over to Yang-Mills. **This is the last rung with a known answer.** Above it is the open problem.
