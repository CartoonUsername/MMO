#!/usr/bin/env python3
"""AP157 (V76, Vorschlag Claude): holt die CC0-Texturen der Welt und baut daraus die Dateien im Spiel.

Zwei Saetze zum Vergleichen: welt_a = die Texturen aus dem Bild des Inhabers (Poly Haven), welt_b = Auswahl von
Claude (ambientCG). Dazu die Grashalme (ambientCG Foliage001) und Grasrispen (ambientCG Foliage003).

    python3 tools/baue_welttexturen.py          # laedt herunter und schreibt nach godot/
    python3 tools/baue_welttexturen.py --quelle DIR   # DIR als Zwischenspeicher behalten

Braucht Pillow. Alle Quellen sind CC0 1.0 (Eintraege in daten/assets.json).
"""
import argparse
import io
import json
import os
import tempfile
import urllib.request
import zipfile

from PIL import Image

WURZEL = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUS = os.path.join(WURZEL, "godot", "texturen")
GRAS = os.path.join(WURZEL, "godot", "assets", "gras")
KOPF = {"User-Agent": "autohaus-assets"}
KANTE = 2048  # AP158 (V77): volle 2K statt 1K
POLYHAVEN = {"ziegel": "red_brick_03", "dach": "roof_tiles_14", "gehweg": "concrete_pavement",
             "holz": "wood_planks_grey", "putz": "painted_plaster_wall", "moos": "aerial_grass_rock",
             "kopf": "cobblestone_floor_08", "asphalt": "asphalt_02"}
AMBIENTCG = {"ziegel": "Bricks059", "dach": "RoofingTiles014A", "gehweg": "PavingStones128", "holz": "Planks023A",
             "putz": "PaintedPlaster017", "moos": "Ground037", "kopf": "PavingStones070", "asphalt": "Asphalt026C"}


def hole(url: str, ziel: str) -> str:
    if not os.path.exists(ziel):
        with urllib.request.urlopen(urllib.request.Request(url, headers=KOPF), timeout=120) as r:
            daten = r.read()
        with open(ziel, "wb") as f:
            f.write(daten)
    return ziel


def speichere(bild: Image.Image, ordner: str, name: str) -> None:
    os.makedirs(ordner, exist_ok=True)
    bild = bild.convert("RGB")
    if bild.size != (KANTE, KANTE):  # alle gleich gross, sonst laesst sich kein Texturstapel bauen
        bild = bild.resize((KANTE, KANTE), Image.LANCZOS)
    bild.save(os.path.join(ordner, name + ".jpg"), quality=88)


def polyhaven(tmp: str) -> None:
    for art, kennung in POLYHAVEN.items():
        for name, teil in (("albedo", "diff"), ("normal", "nor_gl"), ("rau", "rough")):
            url = f"https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/{kennung}/{kennung}_{teil}_2k.jpg"
            pfad = hole(url, os.path.join(tmp, f"{kennung}_{teil}_2k.jpg"))
            speichere(Image.open(pfad), os.path.join(AUS, "welt_a", art), name)


def ambientcg(tmp: str, kennung: str, stufe: str = "2K") -> dict:
    """{Teilname: Bild} aus dem JPG-Paket; nur bekannte Dateinamen werden gelesen, nichts entpackt."""
    paket = hole(f"https://ambientcg.com/get?file={kennung}_{stufe}-JPG.zip", os.path.join(tmp, f"{kennung}_{stufe}.zip"))
    aus = {}
    with zipfile.ZipFile(paket) as z:
        for teil in ("Color", "NormalGL", "Roughness", "Opacity"):
            datei = f"{kennung}_{stufe}-JPG_{teil}.jpg"
            if datei in z.namelist():
                aus[teil] = Image.open(io.BytesIO(z.read(datei)))
    return aus


def laeufe(belegt: list, mindest: int) -> list:
    """[(von, bis)] zusammenhaengender True-Werte mit Mindestlaenge."""
    aus, start = [], None
    for i, b in enumerate(belegt + [False]):
        if b and start is None:
            start = i
        elif not b and start is not None:
            if i - start >= mindest:
                aus.append((start, i))
            start = None
    return aus


def halme(tmp: str) -> None:
    """Die Halme des Atlas einzeln gerade ziehen: je Zeile auf volle Breite gestreckt, Spitze oben, 8 nebeneinander."""
    teile = ambientcg(tmp, "Foliage001", "1K")
    farbe = teile["Color"].convert("RGB")
    maske = teile["Opacity"].convert("L").point(lambda v: 255 if v > 127 else 0)
    w, h = farbe.size
    spalten = [maske.crop((x, 0, x + 1, h)).getbbox() is not None for x in range(w)]
    streifen = []
    for von, bis in laeufe(spalten, 12):
        kasten = maske.crop((von, 0, bis, h)).getbbox()
        if kasten is None or kasten[3] - kasten[1] < h // 2 or bis - von > w // 6:
            continue  # zu kurz oder stark gebogen
        s = Image.new("RGB", (64, kasten[3] - kasten[1]))
        letzte = None
        for y in range(kasten[1], kasten[3]):
            zeile = maske.crop((von, y, bis, y + 1)).getbbox()
            if zeile:
                letzte = farbe.crop((von + zeile[0], y, von + zeile[2], y + 1)).resize((64, 1), Image.BILINEAR)
            if letzte:
                s.paste(letzte, (0, y - kasten[1]))
        streifen.append(s.resize((64, 512), Image.LANCZOS))
    if not streifen:
        raise SystemExit("Foliage001: keine Halme gefunden")
    bild = Image.new("RGB", (512, 512))
    for i in range(8):
        bild.paste(streifen[i % len(streifen)], (i * 64, 0))
    os.makedirs(GRAS, exist_ok=True)
    bild.save(os.path.join(GRAS, "halme.png"))


def rispen(tmp: str) -> None:
    """Vier Graeser mit Rispe (freigestellt) in je ein Viertel eines Streifens, Fuss unten mittig."""
    teile = ambientcg(tmp, "Foliage003", "1K")
    farbe = teile["Color"].convert("RGB")
    maske = teile["Opacity"].convert("L")
    w, h = farbe.size
    hart = maske.point(lambda v: 255 if v > 60 else 0)
    spalten = [hart.crop((x, 0, x + 1, h)).getbbox() is not None for x in range(w)]
    stuecke = sorted(laeufe(spalten, 30), key=lambda s: s[0] - s[1])[:4]
    if len(stuecke) < 4:  # Rispen ueberlappen: gleiche Viertel
        stuecke = [(i * w // 4, (i + 1) * w // 4) for i in range(4)]
    bild = Image.new("RGBA", (1024, 512))
    for i, (von, bis) in enumerate(sorted(stuecke)):
        kasten = hart.crop((von, 0, bis, h)).getbbox()
        ganz = Image.merge("RGBA", (*farbe.split(), maske)).crop((von + kasten[0], kasten[1], von + kasten[2], kasten[3]))
        k = min(256.0 / ganz.width, 512.0 / ganz.height)
        ganz = ganz.resize((max(1, int(ganz.width * k)), max(1, int(ganz.height * k))), Image.LANCZOS)
        bild.paste(ganz, (i * 256 + (256 - ganz.width) // 2, 512 - ganz.height))
    # Farbe unter die durchsichtigen Pixel ziehen, sonst zeigen die Mip-Stufen einen dunklen Saum
    mittel = farbe.resize((1, 1), Image.BOX, box=hart.getbbox()).getpixel((0, 0))
    grund = Image.new("RGB", bild.size, mittel)
    grund.paste(bild.convert("RGB"), (0, 0), bild.split()[3].point(lambda v: 255 if v > 20 else 0))
    bild = Image.merge("RGBA", (*grund.split(), bild.split()[3]))
    bild.save(os.path.join(GRAS, "rispen.png"))


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--quelle", help="Zwischenspeicher fuer die Downloads (sonst ein neues temporaeres Verzeichnis)")
    a = p.parse_args()
    tmp = a.quelle or tempfile.mkdtemp(prefix="welttex_")
    os.makedirs(tmp, exist_ok=True)
    polyhaven(tmp)
    for art, kennung in AMBIENTCG.items():
        teile = ambientcg(tmp, kennung)
        for name, teil in (("albedo", "Color"), ("normal", "NormalGL"), ("rau", "Roughness")):
            speichere(teile[teil], os.path.join(AUS, "welt_b", art), name)
    halme(tmp)
    rispen(tmp)
    print(json.dumps({"ziel": AUS, "gras": GRAS}))


if __name__ == "__main__":
    main()
