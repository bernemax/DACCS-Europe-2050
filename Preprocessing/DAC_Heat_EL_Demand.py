import pandas as pd
import numpy as np
from scipy.interpolate import RegularGridInterpolator

# === 1. Interpolationsfunktionen vorbereiten ===
temps = np.array([5, 15, 25, 35, 45])
rhs = np.array([10, 20, 30, 40, 50, 60, 70, 80, 90, 100])

thermal_demand = np.array([
    [2.0, 2.1, 2.2, 2.4, 2.6, 2.8, 3.0, 3.2, 3.6, 4.0],
    [2.0, 2.1, 2.3, 2.5, 2.8, 3.0, 3.3, 3.6, 4.0, 4.4],
    [2.1, 2.2, 2.4, 2.6, 2.9, 3.1, 3.4, 3.8, 4.2, 4.6],
    [2.2, 2.3, 2.5, 2.7, 3.0, 3.3, 3.6, 4.0, 4.4, 4.8],
    [2.3, 2.4, 2.6, 2.9, 3.2, 3.5, 3.9, 4.3, 4.7, 5.2],
])

electrical_demand = np.array([
    [0.15, 0.16, 0.17, 0.18, 0.19, 0.20, 0.21, 0.22, 0.23, 0.24],
    [0.16, 0.17, 0.18, 0.19, 0.20, 0.21, 0.23, 0.25, 0.28, 0.30],
    [0.18, 0.19, 0.21, 0.23, 0.26, 0.28, 0.30, 0.34, 0.38, 0.42],
    [0.22, 0.24, 0.26, 0.28, 0.31, 0.34, 0.38, 0.44, 0.50, 0.56],
    [0.26, 0.28, 0.30, 0.33, 0.36, 0.40, 0.45, 0.52, 0.60, 0.68],
])

thermal_interp = RegularGridInterpolator((temps, rhs), thermal_demand, bounds_error=False, fill_value=None)
electrical_interp = RegularGridInterpolator((temps, rhs), electrical_demand, bounds_error=False, fill_value=None)

# === 2. Dateien einlesen ===
# Passe hier die Dateipfade an
temp_df = pd.read_excel("temperature_all_nodes_1994.xlsx", index_col=0)
rh_df = pd.read_excel("relative_humidity_1994.xlsx")

# === 3. Interpolation für jede Zelle anwenden ===
# Leere DataFrames für Ergebnisse
q_th_df = pd.DataFrame(index=temp_df.index, columns=temp_df.columns)
e_el_df = pd.DataFrame(index=temp_df.index, columns=temp_df.columns)

for col in temp_df.columns:
    # Paare aus Temperatur & RH
    pairs = np.array(list(zip(temp_df[col], rh_df[col])))
    q_th_df[col] = thermal_interp(pairs)
    e_el_df[col] = electrical_interp(pairs)

# === 4. Ergebnisse speichern ===
q_th_df.to_excel("Q_th_MWh_pro_tCO2.xlsx", index=False)
e_el_df.to_excel("E_el_MWh_pro_tCO2.xlsx", index=False)
