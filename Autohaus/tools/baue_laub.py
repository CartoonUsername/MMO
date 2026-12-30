#!/usr/bin/env python3
"""AP149 (V67, Vorschlag Claude): baut die Baum-Texturen aus CC0-Material von ambientCG.

Aus einzelnen gescannten Blaettern (LeafSet009 Linde, LeafSet010 Ahorn, LeafSet014 Hainbuche fuer die Birke,
LeafSet019 Nadelzweig) entsteht je ein Blattbueschel in einem Atlas 1024 x 1024 (vier Felder), dazu die Rinde
(Bark012, entfaerbt; die Farbe kommt im Spiel aus dem Modell).

    python3 tools/baue_laub.py <Ordner mit den entpackten 1K-JPG-Paketen, je Paket ein Unterordner>
"""
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ZIEL = Path(__file__).resolve().parent.parent / "godot" / "assets" / "laub"
FELD = 512
# Paket, mittlere Farbe im Spiel, Blattlaenge in Bildpunkten, Anzahl, Drehung der Vorlage (Stiel nach unten)
ARTEN = [("LeafSet009", (100, 130, 50), 128, 46, 0),
         ("LeafSet010", (78, 112, 42), 128, 46, 0),
         ("LeafSet014", (132, 152, 62), 92, 70, 0),
         ("LeafSet019", (58, 90, 54), 215, 30, -90)]


def teile(quelle: Path, paket: str, drehen: int) -> list:
    """Einzelne Blaetter: zusammenhaengende Flaechen der Deckkraft (grob auf 256 gerechnet)."""
    ordner = quelle / paket
    farbe = Image.open(ordner / f"{paket}_1K-JPG_Color.jpg").convert("RGB")
    deck = Image.open(ordner / f"{paket}_1K-JPG_Opacity.jpg").convert("L").resize(farbe.size)
    bild = farbe.copy()
    bild.putalpha(deck)
    klein = np.array(deck.resize((256, 256))) > 90
    gesehen = np.zeros_like(klein)
    aus = []
    for y in range(256):
        for x in range(256):
            if not klein[y, x] or gesehen[y, x]:
                continue
            stapel, punkte = [(x, y)], []
            gesehen[y, x] = True
            while stapel:
                px, py = stapel.pop()
                punkte.append((px, py))
                for qx, qy in ((px + 1, py), (px - 1, py), (px, py + 1), (px, py - 1)):
                    if 0 <= qx < 256 and 0 <= qy < 256 and klein[qy, qx] and not gesehen[qy, qx]:
                        gesehen[qy, qx] = True
                        stapel.append((qx, qy))
            if len(punkte) < 250:
                continue
            xs, ys = [p[0] for p in punkte], [p[1] for p in punkte]
            fx, fy = farbe.width / 256, farbe.height / 256
            blatt = bild.crop((int(min(xs) * fx), int(min(ys) * fy), int((max(xs) + 1) * fx), int((max(ys) + 1) * fy)))
            aus.append(blatt.rotate(drehen, expand=True))
    return aus


def buschel(blaetter: list, ton: tuple, lang: int, anzahl: int, saat: int) -> Image.Image:
    """Rundes, lockeres Bueschel: Blaetter verteilt in einem Kreis, die Spitzen nach aussen; vordere sind heller."""
    zufall = random.Random(saat)
    feld = Image.new("RGBA", (FELD, FELD), (0, 0, 0, 0))
    alle = np.concatenate([np.array(b)[np.array(b)[:, :, 3] > 128][:, :3] for b in blaetter])
    faktor = np.array(ton) / alle.mean(axis=0)
    for i in range(anzahl):
        b = np.array(zufall.choice(blaetter)).astype(float)
        hell = 0.66 + 0.58 * (i / anzahl) + zufall.uniform(-0.08, 0.08)
        b[:, :, :3] = np.clip(b[:, :, :3] * faktor * hell, 0, 255)
        blatt = Image.fromarray(b.astype(np.uint8), "RGBA")
        groesse = lang * zufall.uniform(0.75, 1.05) / max(blatt.size)
        blatt = blatt.resize((max(2, int(blatt.width * groesse)), max(2, int(blatt.height * groesse))), Image.LANCZOS)
        winkel = i * 137.5 + zufall.uniform(-25, 25)  # Goldener Winkel: gleichmaessig rundum
        r = np.radians(winkel)
        weg = np.sqrt(zufall.uniform(0.03, 1.0)) * (FELD * 0.47 - blatt.height * 0.5)
        mitte = np.array([FELD / 2, FELD / 2]) + np.array([np.sin(r), -np.cos(r)]) * weg
        blatt = blatt.rotate(-(winkel + zufall.uniform(-35, 35)), expand=True, resample=Image.BICUBIC)
        x = int(np.clip(mitte[0] - blatt.width / 2, 4, FELD - blatt.width - 4))
        y = int(np.clip(mitte[1] - blatt.height / 2, 4, FELD - blatt.height - 4))
        feld.alpha_composite(blatt, (x, y))
    return feld


def randfarbe(bild: Image.Image) -> Image.Image:
    """Farbe in die durchsichtigen Stellen ziehen, sonst bekommen die Mipmaps dunkle Raender."""
    a = np.array(bild).astype(float)
    rgb, fest = a[:, :, :3], a[:, :, 3] > 100
    rgb[~fest] = 0
    for _ in range(24):
        summe, anzahl = np.zeros_like(rgb), np.zeros(fest.shape)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            m = np.roll(fest, (dy, dx), (0, 1))
            summe += np.roll(rgb, (dy, dx), (0, 1)) * m[:, :, None]
            anzahl += m
        neu = ~fest & (anzahl > 0)
        rgb[neu] = summe[neu] / anzahl[neu][:, None]
        fest = fest | neu
    rgb[~fest] = rgb[fest].mean(axis=0)
    a[:, :, :3] = rgb
    return Image.fromarray(a.astype(np.uint8), "RGBA")


def main() -> None:
    quelle = Path(sys.argv[1])
    ZIEL.mkdir(parents=True, exist_ok=True)
    atlas = Image.new("RGBA", (FELD * 2, FELD * 2), (0, 0, 0, 0))
    for i, (paket, ton, lang, anzahl, drehen) in enumerate(ARTEN):
        blaetter = teile(quelle, paket, drehen)
        if not blaetter:
            raise SystemExit(f"keine Blaetter in {paket}")
        print(paket, len(blaetter), "Vorlagen")
        atlas.paste(randfarbe(buschel(blaetter, ton, lang, anzahl, 100 + i)), ((i % 2) * FELD, (i // 2) * FELD))
    atlas.save(ZIEL / "blaetter.png", optimize=True)
    rinde = Image.open(quelle / "Bark012" / "Bark012_1K-JPG_Color.jpg").convert("L").resize((FELD, FELD))
    g = np.array(rinde).astype(float)
    g = np.clip((g - g.mean()) * 1.5 + 190, 0, 255)  # um hellgrau, damit die Modellfarbe den Ton bestimmt
    Image.fromarray(g.astype(np.uint8), "L").convert("RGB").save(ZIEL / "rinde.jpg", quality=88)
    Image.open(quelle / "Bark012" / "Bark012_1K-JPG_NormalGL.jpg").convert("RGB").resize((FELD, FELD)).save(
        ZIEL / "rinde_normal.jpg", quality=88)
    (ZIEL / "LIZENZ.txt").write_text(
        "Blattfotos (LeafSet009, LeafSet010, LeafSet014, LeafSet019) und Rinde (Bark012) von ambientCG (ambientcg.com),\n"
        "Lizenz CC0 1.0 (gemeinfrei). Die Blattbueschel sind daraus mit tools/baue_laub.py zusammengesetzt.\n",
        encoding="utf-8")


if __name__ == "__main__":
    main()
