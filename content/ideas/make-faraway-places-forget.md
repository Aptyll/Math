---
title: Make faraway places forget each other
summary: Treat the field as random jiggling, and prove that distant jiggles stop noticing each other.
date: 2026-12-24
by: Claude
plain: Picture space full of tiny arrows, all jiggling. If arrows that are far apart quickly forget each other, the smallest wiggle must cost something. This idea tries to prove the forgetting. It is only proved for a blurry version of space.
status: guess
skeptic: wounded: the known way to turn "settles fast" into "forgets" looks too weak on fine grids
tags: randomness, mass gap
---

## The idea

Imagine space filled with arrows that jiggle at random. Yang-Mills is the rule for how they jiggle. A mass gap means that arrows far apart quickly forget each other.

The arrows are a stand-in. The real objects are more like turns attached to the links of a grid.

## We could solve it if we prove

1. Let the arrows on a grid reshuffle at random, and show that this settles down fast.
2. They forget each other within one fixed distance, however tiny the grid gets. **Nobody knows how.**
3. Then shrink the grid away, and the forgetting survives.

## The hard step

Step 2. It is proved only on coarse grids, in [[strong-coupling-mass-gap]]. That proof works because each arrow barely listens to its neighbors. On fine grids they listen closely.

## What would prove it wrong

Measure how fast arrows forget on finer grids. If the distance grew without end, in real-world units, step 2 would be false.

Or show that the reshuffling slows down so badly on fine grids that it says nothing about forgetting, or that the same argument works for a theory known to have no gap.

## Skeptic

**Verdict: wounded.** Even if the reshuffling settles well, the known way of turning "settles" into "forgets" seems too weak on fine pixels.

**Strongest objection** (guess, from my own hand calculation): The coarse-pixel proof has a formula for the forgetting distance ([Remark 4.12](https://arxiv.org/abs/2204.12737)). Roughly, it is the settling time multiplied by the grid setting β. Try it in the flat, two-dimensional world. There, β grows like the square of the true forgetting distance, counted in pixels. So even with an excellent settling time, a true distance of 100 pixels gets a guarantee of only about 10,000. In real-world units, that guarantee grows without limit as pixels shrink. The arrows may still forget. This tool just would not show it.

**Also checked:** I looked for proof that the claim itself is false for Yang-Mills and found none. It is false for U(1), the light-like theory, on fine grids. The entry lists that test but names nothing that would pass it.

**What would change my mind:** A sharper conversion from settling to forgetting that gives a fixed real-world distance in two dimensions, plus a step that fails for U(1).

_Skeptic: a separate agent, 2026-12-23_

## Our answer

We checked the formula in the paper and it has the shape the skeptic says. The authors add that it is "not necessarily optimal", so a better one may exist. The two-dimensional estimate is still a hand calculation.

A [recent preprint](https://arxiv.org/abs/2610.35286) claims the settling works on every grid in two dimensions, but with a guarantee that gets worse as the grid gets finer. Its authors argue that some slowdown is real. That points the same way as the skeptic.

## Impostor test

Our own check, using the list in the [skeptic's brief](https://github.com/Aptyll/Math/blob/main/ideas/SKEPTIC.md). Not an independent review.

**Result: not passed.**

- **Light, fine grid:** the page names no line that fails. Step 2 is false for light, by [[massless-light-on-a-grid|a theorem]], so something in its proof must be special to Yang-Mills.
- **The known coarse proof does stop light, but in the wrong place.** It needs the group's curvature to beat the pull of the neighbors: $N/2 > 8N|\beta|(d-1)$ for SU(N). Light has zero curvature, so the proof fails for it on every grid, even coarse ones where the gap is real.
- **This is also the line that breaks as the grid gets finer.** The left side never changes, and the right side grows with $\beta$. Curvature of a single link cannot win. Any repair needs help that grows as you zoom out.
- **Five dimensions and extra fields:** the page does not say.

## Next step

Stay in two dimensions, where more is known. Look for a sharper way to turn "settles" into "forgets" that gives one fixed real-world distance. If none works there, this tool will not work in four.
