# Links that barely listen forget fast

Checks the numbers quoted on the proof page `content/proofs/links-that-barely-listen-forget-fast.md`.

```
python3 run.py > run.out
```

Needs NumPy. Takes about three seconds. The random seed is 1, fixed at the top of `run.py`.

## What it does

The theorem bounds how strongly two faraway parts of a system are tied, when no site listens much to the others. The script builds small systems, where every arrangement can be listed, and computes both sides of each inequality exactly. Only the systems and the test functions are random.

1. **The covariance bound.** 600 systems of 3 to 5 sites with 2 or 3 values per site, where every site talks to every other. For each one that meets the condition, 50 random pairs of functions.
2. **Fading with distance.** 200 rows of six sites, where each site talks only to its two neighbors.
3. **Tilting one law.** The two bounds of Step 1 of the proof, on 20000 random cases, plus one case built to reach the second bound.
4. **The plain Wilson rule.** The two thresholds quoted on the page, and the largest mixed swing of the trace of a square for SU(2).

If any ratio that the theorem bounds by 1 comes out above 1, the script stops with the word BROKEN.

## What it cannot show

- It uses sites with 2 or 3 values. Links of a real grid hold a whole group of values. For those, only the written proof speaks.
- Passing on a few hundred random systems is evidence that the proof has no slip in its constants. It is not a proof.
- The test could have failed: the worst case uses 97% of the bound, so a constant half as large would have been caught.
