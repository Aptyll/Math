# One direction is enough

The numbers behind three pages: `content/proofs/one-direction-is-enough.md`, `content/notes/can-a-computer-cross-the-middle.md` and `content/questions/can-a-computer-certify-one-box.md`.

```
pip install -r ../requirements.txt
python3 run.py               # a few seconds
```

It does arithmetic. It simulates no glue, and none of its output is a strict bound.

| Part | What it does |
|---|---|
| The mark | Finds the largest left-over that still shrinks at every doubling |
| Made-up worlds | Tries the proof's steps on 5,000 invented worlds that obey its two rules (seed 20261224). Stops with an error if a step fails |
| Impostors | The same number for light, counting only ripples, and for SO(3) |
| Coarse grids | The first term of the strong-coupling series, next to values that others simulated |
| How big a box | A rough picture of glue as a thin gas of glueballs and wrapped strings |

Borrowed numbers:

- The simulated values are from section 16 of [SYLforge's one-box draft](https://github.com/SYLforge/yang-mills-spectral-tests/blob/main/papers/one-box.tex) at commit `6235f22`.
- The size of a square at grid setting 2.2 is from `content/experiments/one-box-one-number.md`.
- The glueball masses, 3.8 and 5.4 in units of the root of the string tension, are rounded and from memory. Changing them by 10% moves the box by about 5%.

The rough picture gives 0.93 fm for the short side. On coarse grids it comes out lower than what was simulated, so the pages say "about 1".
