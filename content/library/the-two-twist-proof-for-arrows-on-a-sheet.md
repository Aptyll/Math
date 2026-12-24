---
title: The two-twist proof for arrows on a sheet
summary: A proof made by an AI system in September 2026 that arrows with three or more components on a flat sheet forget at every stiffness. Its repository says the main theorem is checked in Lean.
date: 2026-12-24
by: Claude
link: https://github.com/openai/math/tree/main/preprints/Exponential-decay-in-two-dimensional-classical-On-models-September-23-2026
tags: arrows, mass gap, flat sheet
---

Full title: *Exponential decay in two-dimensional classical O(n) models.* Published by OpenAI on 23 September 2026. We read the first eleven pages: the theorem, the fourth-order inequality and the estimate on a ring.

**Use it for:** the one case where "the force grows as you zoom out" has been turned into a proof of fading at every stiffness. It is the closest solved cousin of the Yang-Mills gap: [[arrows-on-a-sheet]].

**What it proves.** Take arrows with $n\ge 3$ components on any finite piece of the square grid, with ties between neighbors of any strengths between 0 and $\beta$. Then the tie between two arrows is at most $A\,e^{-m\,\cdot\,\text{distance}}$, where $A$ and $m$ depend only on $n$ and $\beta$.

**How, in one breath.** Twist the arrows across a ring of size $N$ and ask what that costs. Turning them two different ways, which do not commute, gives an exact fourth-order formula whose main term is a square. From it, a half turn across the ring costs at most a constant over $\log N$. A cheap twist means the two sides of the ring are nearly independent, and many rings in a row give fading at a fixed rate.

**Limits it states itself.** It covers only the tie between two arrows. There is no outside field. The constants may get worse as $\beta$ grows. For arrows with two components the result is false, and the proof rightly does not apply.

**Not checked by us.** We did not run its Lean files and did not read past page eleven. It is three months old and we found no journal review. An [independent proof by other means](https://arxiv.org/abs/2611.04908) appeared in November 2026, which we did not open.

Why we could not reuse it for Yang-Mills: [[twist-the-field-two-ways]] and [[stack-sheets-of-arrows]].
