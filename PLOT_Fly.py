import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import wilcoxon

# =========================
# SETTINGS
# =========================
results_file = r"Z:\Data\flies\3 vs 1 squares\results_2.csv"
pi_column = "preference_index"                
output_figure = r"Z:\Data\flies\PI_boxplot_22222222222222222.png"

# =========================
# LOAD DATA
# =========================
df = pd.read_csv(results_file)

if pi_column not in df.columns:
    raise ValueError(
        f"Column '{pi_column}' not found in file.\n"
        f"Available columns:\n{list(df.columns)}"
    )

# remove NaN just in case
PI = df[pi_column].dropna().values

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
# if all values are exactly 0, wilcoxon may fail
if np.allclose(PI, 0):
    stat = np.nan
    p_value = 1.0
else:
    stat, p_value = wilcoxon(PI)

print("\n" + "="*60)
print("PI STATISTICS")
print("="*60)
print(f"n = {n}")
print(f"Mean PI ± SD = {mean_pi:.3f} ± {sd_pi:.3f}")
print(f"Median PI = {median_pi:.3f}")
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
    flierprops=dict(marker='o', markerfacecolor='white', markeredgecolor='black', markersize=4)
)

# jittered points
np.random.seed(42)  # reproducible jitter
x_jitter = np.random.normal(loc=1, scale=0.05, size=n)
ax.scatter(
    x_jitter,
    PI,
    s=55,
    color="#f26b6b",
    edgecolor="black",
    linewidth=0.6,
    alpha=0.75,
    zorder=3
)

# chance line
ax.axhline(0, linestyle="--", color="gray", linewidth=1.2)

# significance stars
def p_to_stars(p):
    if p < 0.0001:
        return "****"
    elif p < 0.001:
        return "***"
    elif p < 0.01:
        return "**"
    elif p < 0.05:
        return "*"
    else:
        return "ns"

stars = p_to_stars(p_value)
ax.text(1, 1.05, stars, ha="center", va="bottom", fontsize=16, fontweight="bold")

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
    f"Mean population PI was significantly different from chance preference "
    f"(n = {n}, PI = {mean_pi:.2f} ± {sd_pi:.2f}, "
    f"Wilcoxon signed-rank test, p = {p_value:.2e})."
)