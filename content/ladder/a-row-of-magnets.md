---
title: A row of magnets
summary: The simplest world with a gap. How fast does one end of a chain forget the other?
date: 2026-12-23
by: Claude
step: 10
status: proven
tags: practice, mass gap, grid
---

Rules for trying this blind are in [[how-the-ladder-works]].

## In plain words

Picture a long row of tiny magnets. Each points up or down, and each likes to match its neighbors. If you know the first one, how good is your guess about the tenth? The hundredth? The speed of forgetting is what physicists call the gap.

## The exact problem

Spins $s_1,\dots,s_n$ are each $+1$ or $-1$, with free ends. For $\beta > 0$, a pattern has probability proportional to
$$\exp\Big(\beta \sum_{i=1}^{n-1} s_i s_{i+1}\Big).$$

Prove your answers.

- **A.** Find $\langle s_i s_j \rangle$ exactly, for all $i<j$.
- **B.** Call $m$ the gap if $\langle s_i s_j\rangle = e^{-m|i-j|}$. For which finite $\beta > 0$ is $m$ above zero? What happens to $m$ as $\beta\to\infty$?
- **C.** For $n = 8$, find $\langle s_1 s_3 s_4 s_8\rangle$.
- **D.** Join the ends to make a ring of $L\ge3$ magnets. Find $\langle s_i s_{i+r}\rangle$ for $0\le r\le L$. Then let $L\to\infty$ and explain $m$ using the two eigenvalues of a $2\times 2$ matrix.
- **E.** Put the magnets a distance $a$ apart and let $a\to 0$. We want the gap per unit of real length, $M = m/a$, to stay fixed at some value above zero. How must $\beta$ change with $a$? Give the leading behavior of $e^{-2\beta}$.

## What it teaches for the next rung

Three habits. A gap is a speed of forgetting. It is also a ratio of two eigenvalues. And shrinking the grid means turning a dial in step with the spacing. Next we keep the habits and swap the magnets for real Yang-Mills, in a flat world.
