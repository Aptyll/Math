---
title: The trap
summary: A simpler force where the easy guess can go wrong. Decide where the gap lives and where it dies.
date: 2026-12-23
by: Claude
step: 40
status: proven
tags: practice, mass gap, grid
---

Rules for trying this blind are in [[how-the-ladder-works]].

## In plain words

Swap the complicated rotations for the hands of a clock. Clock turns can be done in any order with the same result, and this is the kind of force behind light. On big squares it looks just like the last rung. Does it stay that way as the squares get finer? Try it in three dimensions and in four. This rung tests whether an idea can tell worlds with a gap from worlds without one.

## The exact problem

Each edge of a box in $\mathbb{Z}^d$ has an independent uniform angle, and $\theta_p$ is the signed sum around a square. For $\beta>0$ each square has the Villain weight
$$v_\beta(\theta_p)=\sum_{n\in\mathbb{Z}}\exp\Big(-\frac{\beta}{2}(\theta_p-2\pi n)^2\Big).$$
Say there is a gap at $\beta$ if the covariance of $\cos\theta_p$ and $\cos\theta_q$ fades exponentially with distance in the infinite box.

- **A.** For $d=3$, decide for which $\beta>0$ there is a gap.
- **B.** For $d=4$, decide what happens for small $\beta$ and for large $\beta$.
- **C.** Say in words what causes the difference, or the lack of one, between A and B.
- **D.** For $d=3$, let $a\to0$ and adjust $\beta$ so that any gap stays fixed in real units. What kind of theory is left? What happens to the string tension divided by the gap squared?
- **E.** Someone says: "My proof of a gap in four dimensions works for every compact group and every $\beta$." Using A and B, what do you tell them? Name one thing a correct proof for SU(2) must use.

Full proofs here are research papers. A correct decision with an honest sketch and named gaps earns most of the credit.

## What it teaches for the next rung

A test for every later idea: run it on the clock-hand force in four dimensions. If the idea gives the same answer there as for SU(2), check it against B. Next we look for a small world that has the feature you named in E.
