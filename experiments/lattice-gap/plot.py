"""Draw results/summary.json as the picture used on the notebook page."""
import json
import os

import matplotlib

matplotlib.use("svg")
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "content", "images", "lattice-gap.svg")
BACK, INK, QUIET, RULE = "#1a1c1f", "#f2f3f5", "#b4bac4", "#5b6068"


def main():
    with open(os.path.join(HERE, "results", "summary.json")) as fh:
        s = json.load(fh)
    runs = [r for r in s["runs"] if s["scaling_L"][str(r["beta"])] == r["L"]]
    size = [r["a_sqrt_sigma"][0] for r in runs]
    plt.rcParams.update({"font.family": "sans-serif", "font.sans-serif": ["Arial", "Helvetica", "DejaVu Sans"],
                         "font.size": 11, "svg.fonttype": "none", "svg.hashsalt": "lattice-gap",
                         "text.color": INK, "axes.labelcolor": QUIET, "xtick.color": QUIET, "ytick.color": QUIET})
    fig, axes = plt.subplots(1, 2, figsize=(9.6, 4.3))
    dots = dict(fmt="o", ms=7, color=INK, mec=BACK, mew=0.5, elinewidth=2, ecolor=INK, zorder=3)

    a, b = axes
    a.errorbar(size, [r["aM"][0] for r in runs], [r["aM"][1] for r in runs], **dots)
    a.set_title("Counted in pixels, the gap melts away", loc="left", fontsize=12, fontweight="bold", pad=12)
    a.set_ylabel("gap, per pixel")
    a.set_ylim(0, 2)
    a.set_yticks([0, 0.5, 1, 1.5, 2])

    pub, _ = s["published_continuum"]
    b.axhline(pub, color=QUIET, lw=1.5, ls=(0, (5, 4)), zorder=1)
    b.text(0.41, pub + 0.3, f"published answer with no pixels: {pub:.2f}", color=QUIET, ha="right", fontsize=10)
    b.errorbar(size, [r["ratio"][0] for r in runs], [r["ratio"][1] for r in runs], **dots)
    b.set_title("Measured with a real ruler, it stays put", loc="left", fontsize=12, fontweight="bold", pad=12)
    b.set_ylabel("gap ÷ pull of the glue string")
    b.set_ylim(0, 6)
    b.set_yticks([0, 2, 4, 6])

    for ax in axes:
        ax.set_facecolor(BACK)
        ax.set_xlim(0, 0.42)
        ax.set_xlabel("pixel size (smaller is closer to real space)")
        ax.grid(axis="y", color=RULE, lw=0.6, alpha=0.6)
        ax.set_axisbelow(True)
        for side in ("top", "right", "left"):
            ax.spines[side].set_visible(False)
        ax.spines["bottom"].set_color(RULE)
        ax.tick_params(length=0)
    fig.tight_layout(w_pad=3)
    fig.savefig(OUT, facecolor=BACK, metadata={"Date": None})


if __name__ == "__main__":
    main()
