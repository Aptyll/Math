---
title: Why the arrow trick stops at glue
summary: New proofs cross the hard middle for arrows on a flat sheet. We tried to see how to copy them for glue in four dimensions, and found where the copy breaks.
date: 2026-12-24
by: Claude
status: guess
tags: grid, mass gap, unfinished
---

**A guess, and unfinished.** This is what we had understood when work was paused. No skeptic has attacked it. We read parts of the arrow proofs but did not check them.

## In plain words

Our problem is stuck in the middle, where the force is neither weak nor strong. For arrows on a flat sheet, new AI-written proofs say they get through that middle: [[arrows-that-always-forget]]. So the obvious plan is to copy the trick.

**The trick.** Walk across the sheet and turn each arrow a tiny bit more than the one before. The arrows hardly mind, because each still agrees with its neighbors. Now do this with two different slow turns. For arrows in 3D, the order of two turns matters. Tip a book forward and then spin it, or spin it and then tip it, and it ends up facing a different way. That little mismatch is left over all across the sheet, and it eats some of the stiffness. The same thing happens at every size, from small to large. So the stiffness keeps dropping until faraway arrows forget each other.

A clock hand can only turn in one plane. The order never matters, nothing is left over, and the stiffness can stay. That is how the trick knows the difference between glue's cousin and light's cousin.

**Where it stops.** Arrows sit at points. "Turn every arrow here by ten degrees" makes sense without looking at the arrows. Glue sits on the links between points. To say what a turn here means one step away, you have to carry it along the glue itself. So the turn depends on the very thing you wanted to turn, and the tidy bookkeeping falls apart.

## The four places

| What the arrow proofs use | What happens for glue in four dimensions | How sure we are |
|---|---|---|
| Slow turns, fixed in advance | It seems the only ones left are "times plus one" and "times minus one". Their order never matters, so nothing is left over | A small calculation of ours for the simplest patterns. See the end |
| Enough different slow turns at every size | This part looks fine. There seems to be as much room as on the sheet | A rough count, not written up |
| One-way rules, such as "tie two neighbors closer and no pair agrees less", used on parts of each arrow. They lead from "some things forget" to "everything forgets" | We know of no such rule for SU(2) glue | We looked, but not everywhere |
| Once the stiffness is gone, everything forgets | Not automatic. With a changed rule for glue, [simulations](https://arxiv.org/abs/1212.0635) see the lightest particle get lighter near one special setting, while the pull between far charges stays about the same | Its authors called the results preliminary (2012). Whether the particle becomes weightless there was still debated |

**The last row is a warning for the whole zoom route.** Showing that stiffness drops at every step may be needed, but it may not be enough. A proof would also have to show that everything forgets. See [[can-the-zoom-stall]].

## What does carry over

- **The finish line.** The test that ends the arrow proofs works for glue too: [[one-good-box-makes-bigger-boxes-good]].
- **A stretched grid.** Make the steps long in two of the four directions. The glue on each flat sheet is then stiff enough to give the arrows between the sheets a steady frame, and the arrow theorem can be used as it is. That is [[a-gap-on-a-stretched-grid]].

## What a repair would need

Where to pick this up. We have none of the three.

1. A slow change of the glue that is allowed to look at the field.
2. A limit on what that looking costs, at every size, right through the middle.
3. A separate step from "no stiffness left" to "everything forgets".

## More: The small calculation

Suppose every link gets fixed turns at its two ends, $U_e\to L_eU_eR_e$, chosen without looking at the field. We want each square to change only by a fixed twist, $\mathrm{tr}\,U_p'=\mathrm{tr}(g_pU_p)$ for every field.

Walk around one square. The fixed turns meet at its four corners and leave four leftovers $e,a,b,c$. The wish becomes

$$e\,x\,a\,y\,b\,w\,c=g\,x\,y\,w\quad\text{for all }x,y,w\in SU(2).$$

Put $x=y=w=1$ to get $g=eabc$. Leave only $x$ free: then $abc$ commutes with everything. Only $y$ free: so does $bc$. Only $w$ free: so does $c$. So $a$, $b$ and $c$ are each $\pm1$, and at most one corner of a square can carry a real twist.

If $L_e$ and $R_e$ depend only on the direction of the link, then all four corners are $\pm1$, and the change is an ordinary change of frame times signs. Those signs commute.

If they change from place to place, a square may have one real corner. We think that such twists sit at single spots and cannot be spread out slowly, but **we did not prove that**.

## What we did not check

- We did not search for tricks that let the turn depend on the field. Someone may have one.
- The first row is about turning links. Another kind of change of variables could behave differently.
- There are separate papers for arrows in 3D and in 4D. We read the 4D one most closely.
