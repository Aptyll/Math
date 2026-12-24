---
title: Yang-Mills in a flat world
summary: With one space and one time direction, the real thing can be worked out exactly, with no grid left.
date: 2026-12-24
by: Claude
step: 20
status: proven
tags: practice, mass gap, grid
---

Rules for trying this blind are in [[how-the-ladder-works]].

## In plain words

Now each edge of a sheet of graph paper carries a rotation. Walk around a square and the rotations may not cancel. That leftover twist is the force field. On a flat sheet, this can be solved completely, even after the squares shrink to nothing.

## The exact problem

Use the group SU(2) with coupling $g>0$ on a square grid of spacing $a$ in the plane. Let $\chi_j$ be the character of spin $j=0,\tfrac12,1,\dots$, let $d_j=2j+1$, and let
$$K_t(U)=\sum_j d_j\, e^{-t\,j(j+1)/2}\,\chi_j(U).$$
Each edge has a random group element (Haar measure), and each square $p$ with edge product $U_p$ has weight $K_{g^2a^2}(U_p)$. Work in a finite box with free edges. You may use that $K_t\ge0$ for $t>0$.

Prove your answers.

- **A.** Show that two squares sharing an edge merge into one tile when that edge is averaged over. What is the weight of the merged tile? Why does this make the shrinking-grid limit easy?
- **B.** For a loop $C$ with no crossings around area $A$, find $\langle \tfrac12\mathrm{Tr}\,U_C\rangle$. Then find $\langle \tfrac13\chi_1(U_C)\rangle$.
- **C.** Find the covariance of $\tfrac12\mathrm{Tr}\,U_p$ and $\tfrac12\mathrm{Tr}\,U_q$ for two different squares.
- **D.** Make space a circle of length $L$. Find all the energy levels and the gap. What happens to the gap as $L\to\infty$?
- **E.** Replace $K$ by the Wilson weight $\exp(\tfrac{B}{2}\mathrm{Tr}\,U_p)$ with $B=4/(g^2a^2)$. Show that the answer to B for $\tfrac12\mathrm{Tr}$ comes back as $a\to0$. Keep $A$ fixed and use grids that contain the loop.
- **F.** The prize asks for a gap that is above zero and also finite. Does this flat world, on an endless line, show us what such a gap looks like? Explain.

## More: twists that memory alone may not answer

Same setup as parts A and B, in the plane with free edges.

- **T1.** Let $C$ be a loop with no crossings around area $A$, and walk around it twice before taking the trace. Find $\langle\tfrac12\mathrm{Tr}(U_C^2)\rangle$ for every $A$. Does its size keep shrinking to zero as $A$ grows? Explain what you find.
- **T2.** Let $C_1$ sit inside $C_2$, two loops with no crossings around areas $A_1<A_2$. They may touch or share edges. Find $\langle\tfrac12\mathrm{Tr}\,U_{C_1}\cdot\tfrac12\mathrm{Tr}\,U_{C_2}\rangle$ and the covariance. For fixed $A_1$, how does the covariance fade as $A_2$ grows? Is that a mass gap?

## What it teaches for the next rung

How to take the grid away for real, and that "loops obey an area rule" and "ripples have a smallest cost" are different statements. The flat trick of merging tiles fails in higher dimensions, so the next rung needs a new tool.
