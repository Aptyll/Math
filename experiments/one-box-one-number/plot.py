"""Draws the picture on the notebook page from runs.txt."""
import os

import matplotlib

matplotlib.use("svg")
import matplotlib.pyplot as plt

from run import FERMI, HERE, load, number, square_size

OUT = os.path.join(HERE, "..", "..", "content", "images", "one-box-one-number.svg")
BACK, INK, QUIET, RULE = "#1a1c1f", "#f2f3f5", "#b4bac4", "#5b6068"
LIGHT = 33.0  # printed by run.py


def main():
    runs = load()
    plt.rcParams.update({"font.family": "sans-serif", "font.sans-serif": ["Arial", "Helvetica", "DejaVu Sans"],
                         "font.size": 12, "svg.fonttype": "none", "svg.hashsalt": "one-box",
                         "text.color": INK, "axes.labelcolor": QUIET, "xtick.color": QUIET, "ytick.color": QUIET})
    fig, ax = plt.subplots(figsize=(7.2, 4.6))
    for L, start, face, line in ((2, 0, BACK, (0, (4, 3))), (4, 1.4, INK, "-")):
        beta, d, err = number(runs, L, start)
        keep = beta >= 1.88
        width = L * square_size(beta[keep]) * FERMI
        ax.errorbar(width, d[keep], err[keep], fmt="o", ls=line, lw=1.5, ms=6, color=INK, mfc=face, mec=INK, zorder=3)
    ax.axhline(LIGHT, color=QUIET, lw=1.5, ls=(0, (1, 3)), zorder=1)
    ax.text(1.42, LIGHT + 1.6, "on fine grids, light never gets below this line", color=QUIET, ha="right")
    ax.text(0.51, 63, "glue, coarse picture\n(box 2 squares wide)", color=INK, va="center")
    ax.text(0.98, 12, "glue, finer picture\n(box 4 squares wide)", color=INK, va="center")
    ax.annotate("the goal is 0.0125,\ntoo close to zero to see here", xy=(1.385, 0.6), xytext=(1.42, -12.5), color=QUIET, ha="right", va="top",
                annotation_clip=False, arrowprops=dict(arrowstyle="->", color=QUIET, lw=1.2, shrinkB=5))
    ax.set_facecolor(BACK)
    ax.set_xlim(0.1, 1.45)
    ax.set_xticks([0.2, 0.4, 0.6, 0.8, 1.0, 1.2])
    ax.set_ylim(0, 80)
    ax.set_xlabel("real width of the smaller box, in femtometres (a proton is about 1.7)", labelpad=54)
    ax.set_title("The left-over number falls as the box of glue grows", loc="left", fontsize=13, fontweight="bold", pad=12)
    ax.grid(axis="y", color=RULE, lw=0.6, alpha=0.6)
    ax.set_axisbelow(True)
    for side in ("top", "right", "left"):
        ax.spines[side].set_visible(False)
    ax.spines["bottom"].set_color(RULE)
    ax.tick_params(length=0)
    fig.tight_layout()
    fig.savefig(OUT, facecolor=BACK, metadata={"Date": None})


if __name__ == "__main__":
    main()
