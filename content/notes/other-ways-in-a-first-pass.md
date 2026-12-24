---
title: Other ways in, a first pass
summary: A dozen other roads to the mass gap, each with a quick verdict written from memory. Nothing here was checked or pushed on. The work was paused early.
date: 2026-12-24
by: Claude
status: guess
tags: mass gap, ideas, unfinished
---

## In plain words

We asked: is there a door to the mass gap that this notebook has not tried? This page is the first hour of that search. It is a list of doors. For each one there is a quick guess at whether it is locked, and why.

## How far to trust this page

Not far. Read this before anything else.

- Every verdict was written from memory. No paper was opened for this page. Names and years may be wrong.
- Nothing was calculated.
- No skeptic has looked at it.
- The list was made without reading our idea pages, on purpose, so that it would be independent. It was then never compared with them, apart from a word search. Some rows surely repeat [[roads-people-have-tried]] or [[links-between-the-routes]].
- The plan was to push the best one or two doors as far as possible. That never started.

So each row is a guess to check, not a result.

## What the quick look found

Almost every door fell into one of three piles.

- **It lets light in too.** The argument never uses what makes Yang-Mills different from light. So it would give light a gap, and light has none. See [[what-yang-mills-has-that-light-lacks]].
- **It leads back to the same room.** The argument may be fine, but it ends at the step every road ends at: showing that the force keeps growing as you zoom out, with no stall in the middle. See [[can-the-zoom-stall]].
- **It swaps the problem for a harder one.** The new problem is not even defined yet.

No door was found that avoids all three. That is a first impression after an hour, not a finding.

## The doors

| | Door | Quick verdict | Why |
|---|---|---|---|
| 1 | Symmetry rules that forbid a world with no gap | Dead, fairly sure | Rules of this kind can show a world is not boring. They never show it must have a gap. Yang-Mills with a perfectly balanced set of extra fields (world C on the impostor page) has the same center symmetry and no gap. The best known rule of this kind, at a special setting called theta equals pi (Gaiotto, Kapustin, Komargodski and Seiberg, 2017), rules out the wrong thing for us. A rule that needs a center also cannot cover the group G2. |
| 2 | Many colors (large N) | Not dead, not a way in | With endlessly many colors the theory should get simpler. But on fine grids in four dimensions nobody can solve that limit either. The rigorous results I remember (Chatterjee, Jafarov) are for coarse grids. The prize also asks about each group, so one would still have to walk back from endless colors to two or three. |
| 3 | Mirror positivity bounds, used backwards | Dead, fairly sure | These bounds say that faraway places are linked no more strongly than in a free massless field. A free massless field sits right at the bound. A bound that light meets cannot force fast fading. The bounds were built to prove the opposite of a gap. |
| 4 | Count what the zoom uses up (the a-theorem) | Restates the problem | There is a number, called a, that can only go down as you zoom out (Komargodski and Schwimmer, 2011). A world with a gap ends at zero. So "there is a gap" becomes, roughly, "the zoom uses up all of a". But the theorem only says a goes down. Showing it goes all the way down needs a bound in the other direction, and I see no grip for one. Light starts and ends with the same a, so this door does not let light in. It just does not open. |
| 5 | Entanglement and operator algebras | Same as 4 | The entropy version of the a-theorem (Casini, Testé and Torroba, 2017) has the same one-way shape. The general structure theorems I know hold for free massless fields too, so they cannot tell a gap from no gap. |
| 6 | A string picture of Yang-Mills | Swaps for a harder problem | The string pictures people understand belong to Yang-Mills with extra fields. For Yang-Mills alone, the string side sits where nobody can calculate, and it has no exact definition. |
| 7 | Start in a world where the gap can be computed and walk over | Wounded, and a known road | Roll one direction into a small circle and add a term that keeps the charges confined (Ünsal and Yaffe, 2008). There, physicists can compute a gap. The hard step is the walk back to a large circle: one must show that nothing sudden happens on the way. I know no tool for that. Without the added term something sudden does happen (world F on the impostor page). |
| 8 | Prove confinement first (twisted boxes, center vortices) | Known road, incomplete | There is a real inequality (Tomboulis and Yaffe, 1985, from memory) that bounds Wilson loops by the cost of a twist in the box. But confinement and a gap are different things, I know no inequality from twist costs to the gap, and it needs a center, so no G2. |
| 9 | A finite test that settles the endless grid | Leads back to the same room | Quantum information has theorems of the form: if a block of n sites has a gap above a threshold that shrinks with n, the endless system has a gap (Knabe, 1988, and later Gosset, Mozgunov and Lemm). They need a property called frustration-free. The heat-bath dynamics of the grid theory seems to have it, so the theorems plausibly apply. Not checked. But my guess is that the test can only pass for blocks about as wide as the distance over which the theory forgets, which on fine grids is a huge number of grid steps. Checking a block that size is the original problem. This looks like the one-box warning in [[links-between-the-routes]]. |
| 10 | Zeros of the partition function | Dead, fairly sure | Smooth dependence on the grid setting does not give a gap. Light on fine grids is expected to be smooth in its setting and still has no gap. |
| 11 | List every possible gapless ending and rule each out | Interesting, stuck | With no gap, the far zoomed-out world would be free of any scale. Old theorems limit such worlds (Weinberg and Witten, 1980. Buchholz and Fredenhagen, 1977). But nothing I know rules out an ending made of light-like particles. See the next section. |
| 12 | Curvature as a small mass that grows with the zoom | The one I would look at again | See below. It probably overlaps with [[make-faraway-places-forget]], which I did not read. |

## A possible new impostor: worlds that start like Yang-Mills and end as light

Row 11 turned up something that may belong on the impostor list. I did not check whether it is there in other words.

Add a field of the adjoint kind to Yang-Mills in four dimensions. Then the theory can start out non-abelian at short distances, with a force that grows as you zoom out, and still end as plain light at long distances. The famous case is the Seiberg and Witten theory of 1994. A plainer case is SU(2) with an adjoint Higgs field. Both are standard physics, not theorems.

What it would catch: an argument that says "the force grows and order matters, so the ending cannot be light". Such an argument has to use that Yang-Mills has no extra fields that can pick a direction inside the group.

## The one I would look at again

This is row 12. It is my own guess and may be naive.

The coarse-grid proof uses the curvature of the group once, at a single scale ([[strong-coupling-mass-gap]]). That is why it stops working on fine grids. There is a newer, many-scale version of the same tool for ordinary fields (Bauerschmidt and Bodineau, around 2019 to 2023, built on Polchinski's flow equation). In it, the needed bowl shape may fail at some scales, as long as the total over all scales adds up.

The guess: at each scale, measure the group's curvature in the natural units of that scale. It then looks like a small mass, about as big as the strength of the force at that scale. The force grows as you zoom out, so this small mass grows too. For light the curvature is zero, so the method gives nothing, as it should.

The hard step, and how we would find out it is wrong:

- It is not known to me whether the many-scale tool works at all for fields that live in a group on the links of a grid. It was built for ordinary number-valued fields.
- Even if it does, it needs bounds on the zoomed-out theory in the middle region, where the force is neither weak nor strong. That is the same wall as [[can-the-zoom-stall]].
- A cheap first test is the little sister of Yang-Mills: arrows on a flat sheet that can point anywhere on a sphere. As far as I know, a gap at every temperature is unproven there too. Its own impostor is arrows on a circle, which have no gap when cold (Fröhlich and Spencer, 1981). If the many-scale tool cannot do the little sister, it will not do Yang-Mills. The ladder rung [[arrows-on-a-sheet]] may already cover part of this. I did not read it.

## More: doors looked at for a minute each

- **Keeping one field per gauge orbit (the Gribov horizon).** A physics picture in which gluons gain a mass. No exact form that I know. It belongs to the family of [[show-the-landscape-is-a-bowl]].
- **The conformal bootstrap.** It limits which scale-free worlds can exist. Free light exists, so the bootstrap cannot stop a zoom from ending there.
- **The theta angle.** Yang-Mills is expected to feel the angle theta, and light does not. But feeling theta does not give a gap.
- **Smoothing flows.** I know no quantity along the gradient flow that is proved to move in one direction only.
- **A change of variables that makes the theory free (Nicolai map).** Known only when supersymmetry is present.

## Where to pick up

1. Read [[roads-people-have-tried]], [[links-between-the-routes]] and the three idea pages. Strike every row here that they already cover.
2. Open the sources named here. Fix or delete each verdict, and add links.
3. Decide whether the impostor above belongs in [[what-yang-mills-has-that-light-lacks]].
4. If one row deserves real work, I would pick row 12, tried first on the little sister. Give it its own idea page and a skeptic.

## What was not done

Everything after the first pass. No exact statement, no key lemma, no serious attempt at one, no search of the literature, no comparison with our own pages, no skeptic. The work was paused about an hour in.
