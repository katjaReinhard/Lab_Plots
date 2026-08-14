# -*- coding: utf-8 -*-
"""
Created on Thu Jun 25 15:48:36 2026

@author: caste
"""

import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import numpy as np

df = pd.read_csv(r"Z:\Data\000417\retracking\DLC\DLC_results\loop\DLC_results_2_loop.csv")

nomi_colonne_visits = [
    "visits_zone1", "visits_zone2", "visits_zone3", "visits_zone4",
    "visits_zone5", "visits_zone6", "visits_zone7", "visits_zone8"
]

zone_labels = [f"Zone {i+1}" for i in range(8)]
colors_zone = ['#2ecc71' if i in [0, 7] else '#3498db' for i in range(8)]

mean_per_zone = df[nomi_colonne_visits].mean()
sem_per_zone  = df[nomi_colonne_visits].sem()

fig, ax = plt.subplots(figsize=(10, 6))

# Barre con SEM
bars = ax.bar(zone_labels, mean_per_zone, color=colors_zone,
              edgecolor='white', linewidth=1.2, width=0.55,
              yerr=sem_per_zone, capsize=5, error_kw=dict(ecolor='#555', elinewidth=1.5))

# Dotplot: ogni fly come punto
x_positions = np.arange(len(nomi_colonne_visits))
for i, col in enumerate(nomi_colonne_visits):
    y_vals = df[col].values
    x_jitter = np.random.uniform(-0.18, 0.18, size=len(y_vals))
    ax.scatter(x_positions[i] + x_jitter, y_vals,
               color='black', alpha=0.5, s=25, zorder=3)

ax.set_xticks(x_positions)
ax.set_xticklabels(zone_labels)
ax.set_xlabel('Time Zone', fontsize=13, labelpad=10)
ax.set_ylabel('Number of Visits', fontsize=13, labelpad=10)
ax.set_title('Number of Visits per Zone', fontsize=15, fontweight='bold', pad=15)
ax.set_ylim(0, df[nomi_colonne_visits].values.max() + 2)
ax.spines['top'].set_visible(False)
ax.spines['right'].set_visible(False)
ax.tick_params(axis='both', labelsize=11)

patch1 = mpatches.Patch(color='#2ecc71', label='Stimulus zones (1 & 8)')
patch2 = mpatches.Patch(color='#3498db', label='Middle zones (2–7)')
ax.legend(handles=[patch1, patch2], fontsize=10, framealpha=0.8)

plt.tight_layout()
plt.savefig(r"Z:\Data\000417\retracking\DLC\loop_plots_visits.png", dpi=150, bbox_inches='tight')
print("Salvato!")