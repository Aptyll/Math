"""Print every measured number quoted on the notebook page from results/summary.json.

Quick and needs only NumPy. It does not repeat the simulation: run.sh and
analyze.py do that. The slide to squares of size zero is worked out again here,
separately from analyze.py.
"""
import json
import os

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
PUBLISHED_STRING = {4.5: (0.3524, 0.0013), 6.0: (0.25260, 0.00025), 9.0: (0.16082, 0.00016), 12.0: (0.11832, 0.00017)}


def main():
    with open(os.path.join(HERE, "results", "summary.json")) as fh:
        s = json.load(fh)
    runs = [r for r in s["runs"] if s["scaling_L"][str(r["beta"])] == r["L"]]

    print("beta  square size  gap per square   gap against string  string vs published")
    for r in runs:
        (a, da), (m, dm), (q, dq) = r["a_sqrt_sigma"], r["aM"], r["ratio"]
        p, dp = PUBLISHED_STRING[r["beta"]]
        print(f"{r['beta']:4.1f}  {a:.3f}        {m:.3f} +- {dm:.3f}  {q:.2f} +- {dq:.2f}        {(a - p) / np.hypot(da, dp):+.1f} error bars")

    x = [r["a_sqrt_sigma"][0] ** 2 for r in runs]
    y, e = np.array([r["ratio"] for r in runs]).T
    line, cov = np.polyfit(x, y, 1, w=1 / e, cov="unscaled")
    chi2 = (((y - np.polyval(line, x)) / e) ** 2).sum()
    zero, err = line[1], cov[1, 1] ** 0.5
    pub, dpub = s["published_continuum"]
    print(f"\nsquares of size zero: {zero:.2f} +- {err:.2f} (chi-squared {chi2:.1f} for {len(x) - 2} degrees of freedom)")
    print(f"published: {pub:.3f} +- {dpub:.3f}, so we are {100 * (zero / pub - 1):.0f}% high, or {(zero - pub) / np.hypot(err, dpub):.1f} error bars")

    print("\nbox width at beta 6, gap per square")
    for r in s["runs"]:
        if r["beta"] == 6:
            print(f"{r['L']:3d}  {r['aM'][0]:.2f} +- {r['aM'][1]:.2f}")


if __name__ == "__main__":
    main()
