import pandas as pd
import os

# Einstellungen
map_file = "MAP_Node_Nuts2.xlsx"
temperature_folder = "temperatur"
output_excel = "temperature_all_nodes_1994.xlsx"
year_filter = 1994

# Zuordnung laden
map_df = pd.read_excel(map_file)

# Gruppieren nach node
grouped = map_df.groupby("node")

# Hilfsfunktion zum Laden der CSV-Dateien
def load_temperature_file(filepath):
    return pd.read_csv(
        filepath,
        skiprows=4,  # Kommentare überspringen
        parse_dates=["time"],
        index_col="time",
        quotechar='"',
    )

# Gesamtergebnis-DataFrame
all_nodes_df = pd.DataFrame()

# Für jeden Node die Temperaturdaten sammeln
for node, group in grouped:
    node_data = pd.DataFrame()
    
    for _, row in group.iterrows():
        nuts2 = row["Nuts2"]
        file_name = row["file"]
        file_path = os.path.join(temperature_folder, file_name)
        
        try:
            df = load_temperature_file(file_path)
        except Exception as e:
            print(f"Fehler beim Laden von {file_path}: {e}")
            continue

        if nuts2 not in df.columns:
            print(f"{nuts2} nicht in Datei {file_name}")
            continue

        # Nur Jahr 1980
        df = df[df.index.year == year_filter]

        # Einzelne Spalte extrahieren
        df = df[[nuts2]].rename(columns={nuts2: f"{nuts2}"})
        node_data = pd.concat([node_data, df], axis=1)

    if not node_data.empty:
        # Mittelwert über alle zugeordneten Regionen
        node_mean = node_data.mean(axis=1)
        all_nodes_df[f"{node}"] = node_mean
    else:
        print(f"Keine Daten für Knoten {node}")

# Gesamte Tabelle in eine Excel-Datei schreiben
if not all_nodes_df.empty:
    all_nodes_df.to_excel(output_excel)
    print(f"✅ Alle Daten gespeichert in: {output_excel}")
else:
    print("⚠️ Keine Temperaturdaten verfügbar.")

