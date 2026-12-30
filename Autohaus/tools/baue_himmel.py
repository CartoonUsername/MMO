#!/usr/bin/env python3
"""AP150 (V68, Vorschlag Claude): baut die Himmelsbilder aus den "Pure Sky"-Panoramen von Poly Haven (CC0).

Genommen wird nur die obere Haelfte (Zenit bis Horizont), auf 4096 x 1024 verkleinert. Ausserdem wird die Spalte der
Sonne ausgegeben (Anteil 0..1 der Breite); sie gehoert nach godot/daten/licht.json unter himmel.sonne_u, damit das
Spiel die Sonne im Bild in dieselbe Richtung dreht wie das Sonnenlicht.

    python3 tools/baue_himmel.py <Ordner mit den "Tonemapped JPG" der drei Panoramen>
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ZIEL = Path(__file__).resolve().parent.parent / "godot" / "assets" / "himmel"
BILDER = {"tag": "kloofendal_48d_partly_cloudy_puresky", "abend": "kloppenheim_06_puresky",
          "regen": "overcast_soil_puresky"}


def main() -> None:
    quelle = Path(sys.argv[1])
    ZIEL.mkdir(parents=True, exist_ok=True)
    Image.MAX_IMAGE_PIXELS = None  # die Panoramen sind 8192 breit
    for name, datei in BILDER.items():
        bild = Image.open(quelle / f"{datei}.jpg").convert("RGB")
        oben = bild.crop((0, 0, bild.width, bild.height // 2)).resize((4096, 1024), Image.LANCZOS)
        oben.save(ZIEL / f"{name}.jpg", quality=88)
        hell = np.array(oben.resize((512, 128))).astype(float).sum(axis=2)
        spalten = np.where(hell >= np.percentile(hell, 99.7))[1]
        winkel = spalten / 512 * 2 * np.pi  # Mittel auf dem Kreis, die Bildraender haengen zusammen
        u = (np.arctan2(np.sin(winkel).mean(), np.cos(winkel).mean()) / (2 * np.pi)) % 1.0
        print(f"{name}: Sonne bei u = {u:.3f}")
    (ZIEL / "LIZENZ.txt").write_text(
        "Himmelspanoramen von Poly Haven (polyhaven.com), Lizenz CC0 1.0 (gemeinfrei):\n"
        + "".join(f"- {d}\n" for d in BILDER.values()) + "Beschnitten und verkleinert mit tools/baue_himmel.py.\n",
        encoding="utf-8")


if __name__ == "__main__":
    main()
