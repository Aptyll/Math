---
title: Arrows on a sheet always forget
summary: AI-written preprints from September 2026. On a flat sheet, arrows that can point anywhere in 3D or more forget each other over distance, however strongly neighbors agree.
date: 2026-12-24
by: Claude
link: https://github.com/openai/math/blob/main/preprints/Sharp-mass-bounds-for-the-two-dimensional-O4-model-September-23-2026/paper.pdf
tags: grid, mass gap, arrows
---

**Use it for:** the best example so far of a proof that crosses the middle, where the force is neither weak nor strong. Physicists see these arrows as a small cousin of Yang-Mills.

The link is the paper for arrows that point in 4D, which are the same as turns in SU(2). It bounds how far their memory reaches at every setting. [A companion paper](https://github.com/openai/math/blob/main/preprints/Exponential-decay-in-two-dimensional-classical-On-models-September-23-2026/paper.pdf) covers 3D and every higher number.

What we used it for:

- The starting point of [[a-gap-on-a-stretched-grid]]. We need the bound on $\Delta_\beta(n)$ in its theorem "Preliminary mixing", for boxes that wrap around.
- [[why-the-arrow-trick-stops-at-glue]].

**Good to know:** an unreleased OpenAI model wrote both papers. The project calls its collection "raw research data" and says that results without a computer check could have issues.

- **Checked in Lean, according to the project:** arrows in 3D or more forget each other exponentially fast, on any piece of the grid with free edges.
- **Not checked in Lean:** the 4D paper, including the statement that we use.

We read the first part of the 4D paper and the description of the Lean file, in the version of 19 December 2026. We did not verify the proof or run Lean. We found no journal review.
