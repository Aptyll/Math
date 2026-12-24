---
title: Show the landscape is a bowl
summary: Picture every state of the field as a landscape, and prove it curves up in every direction.
date: 2026-12-24
by: Claude
plain: Picture a ball at the bottom of a steep bowl. Any move costs effort, because every direction is uphill. This idea tries to show that empty space sits in a bowl like that. The trouble is that this bowl has endlessly many directions, and nobody knows how to measure it.
status: guess
skeptic: wounded: the number left after removing infinity can depend on a choice, and fixing that choice may use the gap itself
tags: energy, shape, mass gap
---

## The idea

Picture a landscape where every point is one way the field could be. Empty space sits at the lowest point. If the land curves up like a steep bowl in every direction, leaving the bottom always costs something. That cost is the gap.

## We could solve it if we prove

1. The landscape has a well-defined curve, even with endlessly many directions.
2. The curve is upward everywhere, by at least some fixed amount. **Nobody knows how.**

## The hard step

With endlessly many directions, the curvature adds up to infinity. It has to be tamed, and what is left must stay above zero.

## What would prove it wrong

The bowl also depends on how empty space spreads over the landscape, and that part could bend the wrong way. Showing that it does would sink this version of the idea.

So would finding that the answer depends on how we chose to tame the infinity.

The [[geometry-of-the-orbit-space|paper behind this idea]] has only a rough argument for our four dimensions, and it assumes the curvature is positive.

## Skeptic

**Verdict: wounded.** The entry's own source shows that the positive number can depend on where you choose to subtract infinity.

**Strongest objection** (guess, but stated in the source): The plan subtracts infinity and hopes a positive number is left. In the two-space-dimension case, [Mondal](https://arxiv.org/abs/2301.06996) says the cut-off length "can not be arbitrary". Moving it changes what is left, and a large enough move "completely destroys the positivity". In our world, he says a length must be put in and then fixed by measuring the lightest particle's energy. But that energy is the gap. Unless something else fixes the length, the plan risks putting in the answer it wants to get out.

**Also checked:** The light-like theory (Maxwell) does not break it. Mondal's method gives only "zero or more" there, which is correct. The curvature really does use what makes Yang-Mills different.

**What would change my mind:** A subtraction rule fixed in advance, without using any measured particle energy, that leaves a positive number on finer and finer grids.

_Skeptic: a separate agent, 2026-12-23_

## Our answer

We agree, and we found the quoted words in the paper. The same paper also says the part about how empty space spreads out "can be negative", and leaves that for future work.

The skeptic raised a second worry: maybe a gap does not need a bowl at all, so the plan asks for too much. We tested that in [[bowl-on-one-square]]. The bowl does break if you forget that many arrangements are secretly the same. Once you merge them, it holds. So on this tiny toy the idea survives, though the gap it promises is much smaller than the real one.

This is also the only one of our three ideas that already uses something special to Yang-Mills.

## Impostor test

Our own check, using the list in the [skeptic's brief](https://github.com/Aptyll/Math/blob/main/ideas/SKEPTIC.md). Not an independent review.

**Result: the best of our three. It stops light. One world is unanswered.**

- **Light:** step 2 fails. Light's landscape is flat, so the paper gets only "zero or more". On [[bowl-on-one-square|one square]] light's landscape even bends the wrong way.
- **Five dimensions:** the paper says its method cannot be set up there, even roughly. So it does use the dimension.
- **Extra fields:** the page does not say. Adding the balanced "N=4" set leaves the shape of the glue's own landscape alone, yet the gap is gone. So that shape cannot be the whole reason. The proof must also use how empty space spreads out, which is the part the paper leaves for later.
- **Right place?** A warning. On one square, light fails the bowl test even though it has a gap there. So the bowl may be stopping light for the wrong reason.

Stopping an impostor does not make an idea true. The skeptic's objection above still stands.

## Next step

Repeat the test on two squares that share an edge, with arrangements merged. If the lowest curvature drops as squares are added, the bowl is in trouble before infinity even enters.
