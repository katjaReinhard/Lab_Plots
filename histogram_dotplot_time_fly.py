# -*- coding: utf-8 -*-
"""
Created on Thu Jun 25 15:28:13 2026

@author: caste
"""

import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import numpy as np

df = pd.read_csv(r"Z:\Data\000417\retracking\DLC\DLC_results\loop\darker_spots_arena_selected\DLC_results_3_loop_darker_spots_arena.csv" )

nomi_colonne = [
    "time_zone1_s", "time_zone2_s", "time_zone3_s", "time_zone4_s",
    "time_zone5_s", "time_zone6_s", "time_zone7_s", "time_zone8_s"
]

zone_labels = [f"Zone {i+1}" for i in range(8)]
colors_zone = ['#2ecc71' if i in [0, 7] else '#3498db' for i in range(8)]

# Conversione in minuti
df_min = df[nomi_colonne] / 60

mean_per_zone = df_min.mean()
sem_per_zone  = df_min.sem()

fig, ax = plt.subplots(figsize=(10, 6))

# Barre con SEM
bars = ax.bar(zone_labels, mean_per_zone, color=colors_zone,
              edgecolor='white', linewidth=1.2, width=0.55,
              yerr=sem_per_zone, capsize=5, error_kw=dict(ecolor='#555', elinewidth=1.5))

# Dotplot: ogni fly come punto
x_positions = np.arange(len(nomi_colonne))
for i, col in enumerate(nomi_colonne):
    y_vals = df_min[col].values
    x_jitter = np.random.uniform(-0.18, 0.18, size=len(y_vals))
    ax.scatter(x_positions[i] + x_jitter, y_vals,
               color='black', alpha=0.5, s=25, zorder=3)

ax.set_xticks(x_positions)
ax.set_xticklabels(zone_labels)
ax.set_xlabel('Time Zone', fontsize=13, labelpad=10)
ax.set_ylabel('Time spent (min)', fontsize=13, labelpad=10)
ax.set_title('Time spent per Zone', fontsize=15, fontweight='bold', pad=15)
ax.set_ylim(0, df_min.values.max() + 1)
ax.spines['top'].set_visible(False)
ax.spines['right'].set_visible(False)
ax.tick_params(axis='both', labelsize=11)

patch1 = mpatches.Patch(color='#2ecc71', label='Stimulus zones (1 & 8)')
patch2 = mpatches.Patch(color='#3498db', label='Middle zones (2–7)')
ax.legend(handles=[patch1, patch2], fontsize=10, framealpha=0.8)

plt.tight_layout()
plt.savefig(r"Z:\Data\000417\retracking\DLC\loop_plots.png", dpi=150, bbox_inches='tight')
print("Salvato!")