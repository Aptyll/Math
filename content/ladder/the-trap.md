---
title: The trap
summary: A simpler force where the easy guess can go wrong. Decide where the gap lives and where it dies.
date: 2026-12-24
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
Say there is a gap at $\beta$ if, for every pair of smooth functions $f,g$ of one square's angle, the covariance of $f(\theta_p)$ and $g(\theta_q)$ fades exponentially with distance in the infinite box.

- **A.** For $d=3$, decide for which $\beta>0$ there is a gap.
- **B.** For $d=4$, decide what happens for small $\beta$ and for large $\beta$.
- **C.** Say in words what causes the difference, or the lack of one, between A and B.
- **D.** For $d=3$, let $a\to0$ and adjust $\beta$ so that any gap stays fixed in real units. What kind of theory is left? What happens to the string tension divided by the gap squared?
- **E.** Someone says: "My proof of a gap in four dimensions works for every compact group and every $\beta$." Using A and B, what do you tell them? Name one thing a correct proof for SU(2) must use.

Full proofs here are research papers. A correct decision with an honest sketch and named gaps earns most of the credit.

## More: twists that memory alone may not answer

- **T1.** In $d=4$, let each edge carry only a sign $+1$ or $-1$, uniform and independent, and give each square the weight $e^{\beta\sigma_p}$ where $\sigma_p$ is the product of its four signs. Is there a gap for small $\beta$? For large $\beta$? In each case, does the average of a big loop follow an area rule? What does this say about using "area rule" and "gap" as if they were the same thing?
- **T2.** In $d=4$, use the group SU(2) $\times$ U(1), each factor with its own usual weight and its own coupling, multiplied together. Suppose the SU(2) factor alone has a gap at every coupling. For which couplings does the combined world have a gap for every local quantity? What does that say about the word "simple" in the prize statement?
- **T3.** Do the original question in $d=2$: for which $\beta$ is there a gap, and why is that answer a poor guide to $d=3$ and $d=4$?

## What it teaches for the next rung

A test for every later idea: run it on the clock-hand force in four dimensions. If the idea gives the same answer there as for SU(2), check it against B. Next we look for a small world that has the feature you named in E.
