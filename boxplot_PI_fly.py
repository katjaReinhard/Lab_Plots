# -*- coding: utf-8 -*-
"""
Created on Fri Jul 17 14:08:32 2026

@author: caste
"""

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import wilcoxon

# =========================
# SETTINGS
# =========================
results_file = r"Z:\Data\000417\retracking\DLC\DLC_results\loop\darker_spots_arena_selected\DLC_results_1_loop_darker_spots_arena.csv"
pi_column = "preference_index_weighted"
output_figure = r"Z:\Data\flies\PI_boxplot_darker_spots.png"
decimals = 2  # Numero di cifre decimali per l'arrotondamento

# =========================
# LOAD DATA
# =========================
df = pd.read_csv(results_file)
if pi_column not in df.columns:
    raise ValueError(
        f"Column '{pi_column}' not found in file.\n"
        f"Available columns:\n{list(df.columns)}"
    )

# Rimozione NaN e arrotondamento dei valori PI
PI = df[pi_column].dropna().values
PI = np.round(PI, decimals)

if len(PI) == 0:
    raise ValueError("No PI values found after removing NaN.")

# =========================
# STATISTICS
# =========================
n = len(PI)
mean_pi = np.mean(PI)
sd_pi = np.std(PI, ddof=1)   # sample SD
median_pi = np.median(PI)

# Wilcoxon signed-rank test against 0
if np.allclose(PI, 0):
    stat = np.nan
    p_value = 1.0
else:
    stat, p_value = wilcoxon(PI)

print("\n" + "=" * 60)
print("PI STATISTICS")
print("=" * 60)
print(f"n = {n}")
print(f"Mean PI +/- SD = {mean_pi:.{decimals}f} +/- {sd_pi:.{decimals}f}")
print(f"Median PI = {median_pi:.{decimals}f}")
print(f"Wilcoxon signed-rank test vs 0: p = {p_value:.4e}")

# =========================
# PLOT
# =========================
fig, ax = plt.subplots(figsize=(3.2, 5.5))

# boxplot
ax.boxplot(
    PI,
    positions=[1],
    widths=0.5,
    patch_artist=True,
    boxprops=dict(facecolor="white", edgecolor="black", linewidth=1.8),
    medianprops=dict(color="black", linewidth=2),
    whiskerprops=dict(color="black", linewidth=1.5),
    capprops=dict(color="black", linewidth=1.5),
    flierprops=dict(marker="o", markerfacecolor="white", markeredgecolor="black", markersize=4),
)

# jittered points
np.random.seed(42)
x_jitter = np.random.normal(loc=1, scale=0.05, size=n)
ax.scatter(
    x_jitter,
    PI,
    s=55,
    color="#f26b6b",
    edgecolor="black",
    linewidth=0.6,
    alpha=0.75,
    zorder=3,
)

# chance line
ax.axhline(0, linestyle="--", color="gray", linewidth=1.2)

# Titolo con il p-value formattato
ax.set_title(f"p = {p_value:.3e}" if p_value < 0.001 else f"p = {p_value:.{decimals}f}", fontsize=14, fontweight="bold")

# aesthetics
ax.set_ylabel("PI", fontsize=13)
ax.set_xticks([])
ax.set_xlim(0.6, 1.4)
ax.set_ylim(-1.05, 1.1)

# cleaner look
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

plt.tight_layout()
plt.savefig(output_figure, dpi=300, bbox_inches="tight")
plt.show()

print(f"\nFigure saved to:\n{output_figure}")

# =========================
# OPTIONAL: PAPER-LIKE SENTENCE
# =========================
print("\nSuggested sentence:")
print(
    f"Mean population PI was {'' if p_value < 0.05 else 'not '}significantly different from chance preference "
    f"(n = {n}, PI = {mean_pi:.{decimals}f} +/- {sd_pi:.{decimals}f}, "
    f"Wilcoxon signed-rank test, p = {p_value:.2e})."
)