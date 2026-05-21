import pandas as pd
import numpy as np
from scipy.interpolate import interp1d

# === 1. Sättigungsfunktion (in g/kg) definieren ===
# Temperatur in °C
temps_sat = np.arange(0, 31, 2)
# Max. Humidity in g/kg (aus Diagramm)
humidity_sat = [
    3.8, 4.6, 5.5, 6.5, 7.6, 8.8, 10.2, 11.6,
    13.2, 14.9, 16.8, 18.9, 21.2, 23.6, 26.2, 28.9
]

# Interpolationsfunktion mit Extrapolation
saturation_func = interp1d(
    temps_sat, humidity_sat, kind='cubic', fill_value='extrapolate'
)

# === 2. Temperatur- und Luftfeuchtedaten einlesen ===
df_temp = pd.read_excel("temperature_all_nodes_1994.xlsx", index_col=0) 
df_humid = pd.read_excel("humidity_gkg_all_nodes_1994.xlsx", index_col=0) * 1000

# === 3. Relative Luftfeuchtigkeit berechnen ===
# (RH in % = (aktueller g/kg / max g/kg) * 100)
def compute_relative_humidity(temp_series, humidity_series):
    saturation = saturation_func(temp_series)
    rh = (humidity_series / saturation) * 100
    rh = np.clip(rh, 0, 100)  # Begrenzen auf 0–100 %
    return rh

# Leeres DataFrame für Ergebnisse
df_rh = pd.DataFrame()

# Für jede Spalte (Ort) berechnen
for col in df_temp.columns:
    df_rh[col] = compute_relative_humidity(df_temp[col], df_humid[col])

# === 4. Ergebnis speichern ===
df_rh.to_excel("relative_humidity_1994.xlsx", index=False)
