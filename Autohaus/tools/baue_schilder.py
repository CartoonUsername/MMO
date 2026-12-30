#!/usr/bin/env python3
"""AP157 (V76, Vorschlag Claude): zeichnet die Schildflaechen der Welt in godot/assets/schilder/schilder.png.

Raster 4 x 2 Felder zu 512 px: Tempo 50, Fussgaengerueberweg, Haltestelle, dann die fuenf Ortstafeln
(Ortsnamen des Spiels, erfunden). Eigene Zeichnungen; Schrift DejaVu Sans Bold (freie Lizenz).

    python3 tools/baue_schilder.py

Braucht Pillow und die DejaVu-Schriften.
"""
import os

from PIL import Image, ImageDraw, ImageFont

WURZEL = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ZIEL = os.path.join(WURZEL, "godot", "assets", "schilder", "schilder.png")
SCHRIFTEN = ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "/Library/Fonts/DejaVuSans-Bold.ttf"]
S = 512
ROT = (193, 18, 28)
BLAU = (0, 82, 147)
GELB = (246, 190, 0)
GRUEN = (0, 111, 61)
SCHWARZ = (20, 20, 20)
WEISS = (244, 244, 240)
ORTE = ["Grauthal", "Walbek", "Lindhafen", "Seegrund", "Oberdorne"]  # Reihenfolge wie WeltBauer.SCHILD_ORTE


def schrift(groesse: int) -> ImageFont.FreeTypeFont:
    for pfad in SCHRIFTEN:
        if os.path.exists(pfad):
            return ImageFont.truetype(pfad, groesse)
    raise SystemExit("DejaVuSans-Bold.ttf nicht gefunden")


def mitte(d: ImageDraw.ImageDraw, x: float, y: float, text: str, groesse: int, farbe: tuple) -> None:
    d.text((x, y), text, font=schrift(groesse), fill=farbe, anchor="mm")


def tempo() -> Image.Image:
    b = Image.new("RGB", (S, S), WEISS)
    d = ImageDraw.Draw(b)
    d.ellipse((0, 0, S - 1, S - 1), fill=WEISS)
    d.ellipse((10, 10, S - 11, S - 11), fill=ROT)
    d.ellipse((76, 76, S - 77, S - 77), fill=WEISS)
    mitte(d, S / 2, S / 2 + 4, "50", 230, SCHWARZ)
    return b


def ueberweg() -> Image.Image:
    b = Image.new("RGB", (S, S), BLAU)
    d = ImageDraw.Draw(b)
    d.rectangle((14, 14, S - 15, S - 15), outline=WEISS, width=10)
    d.polygon([(256, 56), (470, 430), (42, 430)], fill=WEISS)
    # gehende Figur auf Zebrastreifen
    for x in (120, 190, 260, 330):
        d.polygon([(x, 410), (x + 40, 410), (x + 62, 360), (x + 30, 360)], fill=SCHWARZ)
    d.ellipse((246, 160, 290, 204), fill=SCHWARZ)
    d.line([(262, 210), (236, 292)], fill=SCHWARZ, width=36)
    d.line([(236, 290), (196, 362)], fill=SCHWARZ, width=28)
    d.line([(240, 290), (290, 318), (300, 372)], fill=SCHWARZ, width=28, joint="curve")
    d.line([(258, 222), (312, 262)], fill=SCHWARZ, width=18)
    d.line([(254, 222), (206, 270)], fill=SCHWARZ, width=18)
    return b


def haltestelle() -> Image.Image:
    b = Image.new("RGB", (S, S), GELB)
    d = ImageDraw.Draw(b)
    d.ellipse((10, 10, S - 11, S - 11), fill=GRUEN)
    d.ellipse((50, 50, S - 51, S - 51), fill=GELB)
    mitte(d, S / 2, S / 2, "H", 300, GRUEN)
    return b


def ortstafel(name: str) -> Image.Image:
    """Flaeche 3 : 2, in das quadratische Feld gestaucht (die Tafel im Spiel hat wieder 3 : 2)."""
    w, h = 768, 512
    b = Image.new("RGB", (w, h), GELB)
    d = ImageDraw.Draw(b)
    d.rounded_rectangle((16, 16, w - 17, h - 17), radius=36, outline=SCHWARZ, width=14)
    groesse = 150
    while schrift(groesse).getlength(name) > w - 110:
        groesse -= 6
    mitte(d, w / 2, h / 2 - 40, name, groesse, SCHWARZ)
    mitte(d, w / 2, h / 2 + 120, "Grauthal" if name != "Grauthal" else "Kreisstadt", 70, SCHWARZ)
    return b.resize((S, S), Image.LANCZOS)


def main() -> None:
    felder = [tempo(), ueberweg(), haltestelle()] + [ortstafel(o) for o in ORTE]
    atlas = Image.new("RGB", (4 * S, 2 * S), WEISS)
    for i, f in enumerate(felder):
        atlas.paste(f, ((i % 4) * S, (i // 4) * S))
    os.makedirs(os.path.dirname(ZIEL), exist_ok=True)
    atlas.save(ZIEL, optimize=True)
    print(ZIEL)


if __name__ == "__main__":
    main()
