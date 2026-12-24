# Blurring falls for the impostor

Runs the Migdal-Kadanoff recipe for U(1) and SU(2) in three, four and five dimensions. `python3 run.py`, needs NumPy, about a second. The write-up is in `content/experiments/blurring-falls-for-the-impostor.md`.

## Why the loss is half the Ricci curvature

A leading-order hand calculation for very fine grids, in four dimensions. It is checked by the numbers for U(1) and SU(2) only, so treat the general formula as a guess.

1. Let the square's weight be the heat kernel on the group at time `s`. Gluing four squares gives exactly the heat kernel at time `4s`.
2. At short times the heat kernel at distance `t` is about `J(t)^(-1/2) exp(-t^2 / (2 time))`, where `J` is the volume density. For small `t`, `J^(-1/2)` is about `exp(Ric t^2 / 12)`. For SU(2), `J^(-1/2) = t / sin t`.
3. Stacking four copies gives `J^(-2) exp(-t^2 / (2s))`. Compared with the heat kernel at time `s`, there is an extra `J^(-3/2)`, about `exp(3 Ric t^2 / 12)`.
4. Stiffness is minus the second derivative of the log at zero, so it falls by `Ric / 2`.

With this distance SU(2) is the unit 3-sphere, so `Ric = 2` and the loss is 1. For U(1), `Ric = 0`. What U(1) does lose comes from wrapping around the circle, which this expansion leaves out.

## The textbook value

At one loop, `1/g^2` falls by `2 b0 ln 2` per doubling, with `b0 = 11 N / (48 pi^2)`. For SU(2) with `B = 4 / g^2` that is 0.257.
