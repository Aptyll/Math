---
title: Stack sheets of arrows
summary: An old bridge turns glue in a flatter world into a stack of sheets of arrows, and a 2026 theorem says such a sheet forgets. The bridge needs more than the theorem gives, and probably more than is true.
date: 2026-12-24
by: Claude
plain: This autumn it was proved that arrows on a flat sheet always forget faraway arrows. An old paper shows that glue in a flatter world is a stack of such sheets, each one pushed around by its neighbors. We hoped the new theorem would hand us a gap for that flatter world. It does not. The theorem covers a sheet left alone, and the old paper needs every sheet to forget no matter how it is pushed.
status: failed
tags: grid, mass gap, arrows, three dimensions
---

## The idea

Take glue in a flatter world: two directions of space and one of time. Cut time into layers. The links that join one layer to the next form a sheet, with one turn at each point. For SU(2) a turn is the same thing as an arrow with four components. The squares that stand upright between the two layers tie neighboring arrows together, just as in the puzzle [[arrows-on-a-sheet]], with one change: the links inside the two layers act on the sheet as an outside field that twists those ties.

So glue in three dimensions is a stack of sheets of arrows, each one living in an outside field made by the layers next to it. [[a-bridge-from-glue-to-sheets-of-arrows|Durhuus and Fröhlich]] made this exact in 1980. They showed that if every such sheet forgets at one fixed rate, whatever the outside field, then the charges of the glue are locked together in the flatter world.

In autumn 2026 came [[the-two-twist-proof-for-arrows-on-a-sheet|a proof]] that arrows with three or more components on a flat sheet forget at every stiffness. Four components is the case of SU(2).

**The one claim it stands on:** the new theorem can be fed into the old bridge.

## The hard step

The bridge needs the sheet to forget **for every outside field, at one rate**. The 2026 theorem is about a sheet with **no outside field**. It does allow the ties between neighbors to have different strengths, but not to be twisted.

The authors of the bridge saw this gap themselves. For general outside fields they could not show forgetting. What they did prove, for one family of groups in three dimensions, is a much weaker locking of charges, one that grows like a logarithm.

## What would prove it wrong

It failed, for three reasons. Only the first is proven.

1. **The theorem does not cover the case** (certain). The engine of the 2026 proof is turning all arrows on one side of a wall, which costs nothing away from the wall. An outside field that twists the ties destroys exactly that freedom. See [[twist-the-field-two-ways]] for the engine.
2. **The needed statement is probably false** (our guess, not proven). Put the same steady twist field on both layers, turning about one fixed axis. Two of the four arrow components do not feel it. The other two do, and are held down by it. What is left behaves like arrows with two components, the kind that points like a clock hand. Those do not forget quickly when stiff: their memory fades only like a power of the distance. That is a theorem from 1981 for clock-hand arrows by themselves. That our sheet really reduces to them is a calculation we did to leading order only.
3. **Even if repaired, it explains the wrong thing** (standard physics plus our own data). A stiff sheet of four-component arrows forgets over a length that grows exponentially with the stiffness. Glue in the flatter world forgets over a length that grows only in proportion to it: in [[lattice-gap]] the gap per square times the stiffness stays near 7 over all four grids. So the fast forgetting of the glue cannot come from the sheet's own slow forgetting. It must come from the layers pushing each other at random. A bridge built on the worst outside field misses that.

What would bring it back: a form of the bridge that only needs sheets in **typical** outside fields, the ones the glue itself produces. We do not know one. It may be as hard as the problem it came from.

## Skeptic

Not reviewed by a separate agent. The reasons above are our own.

## Our answer

Nothing to answer yet.

## Impostor test

Our own check, using the list in the [skeptic's brief](https://github.com/Aptyll/Math/blob/main/ideas/SKEPTIC.md).

- **Four dimensions.** The plan never reaches the real case. In four dimensions the sheets become three-dimensional blocks of arrows, and stiff arrows in three dimensions line up and never forget. That is a theorem from 1976, quoted from memory. So the bridge's condition fails there even with no outside field.
- **Light in three dimensions (E).** Light does lock its charges in the flatter world. But its sheets hold clock-hand arrows, which do not forget quickly when stiff. So here the bridge's condition is false while its conclusion is true. The bridge is not how the locking happens.
- **Light in four dimensions (A).** The same line as for four dimensions above fails, so the plan claims nothing false about light.

## Next step

None planned. If someone picks this up: study one sheet of four-component arrows in a **random** outside field drawn from the glue itself, in the flatter world, and ask whether the randomness alone makes it forget.
