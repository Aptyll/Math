# The bowl holds on one square

The numbers behind the proof page `content/proofs/the-bowl-holds-on-one-square.md`. On one grid square with the group SU(2), after merging arrangements that are the same, the curvature of the landscape is `2 q(t)` with `q = -(log u0)''`. The proof says `q > 0` everywhere, for every strength. The numbers say more: the lowest value of `2 q` stays above 2.

Run `python3 run.py > run.out` (needs NumPy, takes about four seconds).

- Part 1 finds the lowest merged curvature for strengths from 0.1 to 1000. It follows the slope of `log u0` inward from both walls, the same method as `bowl-on-one-square/run.py`, with a finer step and a fit for the exact lowest point.
- Part 2 checks the formula the proof rests on, by computing both of its sides from the sine series of `u0`.

An earlier run of Part 1 used 60-digit arithmetic and the sine series instead. It gave the same values to every digit shown. That script is not kept here, because it needs a package the other experiments do not use.

What is not here: a proof that the lowest value is at least 2. That is a guess, supported only by these numbers.
