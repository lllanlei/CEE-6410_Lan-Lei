"""Compare relief logistics results by deadline and road damage level.

Read the "result" sheet in results.xlsx and create one figure with three
side-by-side plots. For each deadline and damage level, the script counts
the nonempty k1–k4 cells as developed helicopter sites, plots the percentage
of relief sent by helicopter, and converts total cost from dollars to
thousands of dollars. All three panels share one road damage legend.

"""

import argparse
from pathlib import Path

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
from matplotlib import font_manager
from openpyxl import load_workbook


DEADLINES = (11, 13, 15, 17, 24)
DAMAGE_STYLES = {
    "low": dict(label="Low", color="#73B6E3", linewidth=1.7, linestyle="-.",
                marker="o", markersize=4.4, zorder=5),
    "med": dict(label="Medium", color="#2879B8", linewidth=2.2, linestyle="--",
                marker="s", markersize=6.0, zorder=4),
    "high": dict(label="High", color="#456BA0", linewidth=2.6, linestyle="-",
                 marker="^", markersize=9.5, zorder=3),
}


def read_results(workbook_path):
    workbook = load_workbook(workbook_path, read_only=True, data_only=True)
    try:
        rows = workbook["result"].iter_rows(max_col=8, values_only=True)
        next(rows)  # Row 1 contains the column headings.
        results = {}
        for damage, deadline, k1, k2, k3, k4, heli_share, total_cost in rows:
            key = (damage.strip().lower(), int(deadline))
            if key in results:
                raise ValueError(f"Duplicate scenario: {key}")
            sites = sum(value not in (None, "") for value in (k1, k2, k3, k4))
            results[key] = (sites, float(heli_share), float(total_cost) / 1000)
    finally:
        workbook.close()

    expected = {(damage, hour) for damage in DAMAGE_STYLES for hour in DEADLINES}
    if results.keys() != expected:
        raise ValueError(f"Missing scenarios: {expected - results.keys()}; "
                         f"unexpected scenarios: {results.keys() - expected}")
    return results


def plot_results(results, output_dir):
    # Use the installed Times New Roman font and embed it in the PDF.
    font_manager.findfont("Times New Roman", fallback_to_default=False)
    plt.rcParams.update({
        "font.family": "Times New Roman",
        "font.size": 11,
        "pdf.fonttype": 42,
        "text.parse_math": False,
    })

    fig, axes = plt.subplots(1, 3, figsize=(10.5, 3.3), sharex=True)
    fig.subplots_adjust(left=0.066, right=0.982, bottom=0.325, top=0.895, wspace=0.32)

    y_labels = (
        "Developed helicopter sites",
        "Relief sent by helicopter (%)",
        "Total cost ($ thousands)",
    )
    y_ticks = (range(5), range(0, 81, 20), range(0, 801, 200))

    for metric_index, (ax, panel, label, ticks) in enumerate(
        zip(axes, "abc", y_labels, y_ticks)
    ):
        for damage, style in DAMAGE_STYLES.items():
            values = [results[damage, hour][metric_index] for hour in DEADLINES]
            ax.plot(DEADLINES, values, **style, markeredgewidth=0)

        ax.set_title(f"({panel})", loc="left", fontsize=11, pad=5)
        ax.set(xlabel="Deadline (hours)", ylabel=label, xlim=(10.4, 24.6),
               ylim=(ticks[0], ticks[-1]), xticks=DEADLINES, yticks=ticks)
        ax.grid(axis="y", color="#E0E5EA", linewidth=0.65)
        ax.spines[["right", "top"]].set_visible(False)
        for side in ("left", "bottom"):
            ax.spines[side].set_linewidth(0.75)
        ax.tick_params(length=3, width=0.75)

    handles, labels = axes[0].get_legend_handles_labels()
    fig.legend(
        handles, labels, title="Road damage", loc="lower center",
        bbox_to_anchor=(0.5, 0.018), ncol=3, frameon=False,
        handlelength=2.8, columnspacing=1.65,
    )

    for ext in ("png", "pdf"):
        fig.savefig(output_dir / f"road_damage_results.{ext}", dpi=300)
    plt.close(fig)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("workbook", type=Path, help="Path to results.xlsx")
    args = parser.parse_args()
    plot_results(read_results(args.workbook), Path(__file__).resolve().parent)
