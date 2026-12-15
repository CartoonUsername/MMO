#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""AP129: verkleinert die Texturen eines Meshy-GLB auf hoechstens N Pixel Kantenlaenge (Standard 1024).

Meshy liefert 2k-PNG-Texturen (rund 7,6 MB je Teil). Fuer ein Requisit am Hof reichen 1k.
Geometrie und Materialien bleiben unveraendert, nur die eingebetteten Bilder werden neu kodiert.

    python3 tools/meshy_verkleinern.py EINGABE.glb AUSGABE.glb [--kante 1024]
"""
import argparse
import io
import json
import struct
import sys

from PIL import Image


def lese(pfad):
    d = open(pfad, "rb").read()
    if d[:4] != b"glTF":
        sys.exit("keine GLB-Datei")
    laenge_json = struct.unpack("<I", d[12:16])[0]
    j = json.loads(d[20:20 + laenge_json])
    start = 20 + laenge_json
    laenge_bin = struct.unpack("<I", d[start:start + 4])[0]
    daten = d[start + 8:start + 8 + laenge_bin]
    return j, daten


def verkleinern(j, daten, kante):
    ansichten = j["bufferViews"]
    ersetzt = {}
    for bild in j.get("images", []):
        bv = bild["bufferView"]
        a = ansichten[bv]
        roh = daten[a.get("byteOffset", 0):a.get("byteOffset", 0) + a["byteLength"]]
        im = Image.open(io.BytesIO(roh))
        if max(im.size) > kante:
            faktor = kante / max(im.size)
            im = im.resize((max(1, round(im.width * faktor)), max(1, round(im.height * faktor))), Image.LANCZOS)
        aus = io.BytesIO()
        im.save(aus, "PNG", optimize=True)
        ersetzt[bv] = aus.getvalue()
    neu = bytearray()
    for i, a in enumerate(ansichten):
        while len(neu) % 4:
            neu.append(0)
        stueck = ersetzt.get(i, daten[a.get("byteOffset", 0):a.get("byteOffset", 0) + a["byteLength"]])
        a["byteOffset"] = len(neu)
        a["byteLength"] = len(stueck)
        neu += stueck
    while len(neu) % 4:
        neu.append(0)
    j["buffers"][0]["byteLength"] = len(neu)
    return bytes(neu)


def schreibe(pfad, j, daten):
    js = json.dumps(j, separators=(",", ":")).encode("utf-8")
    while len(js) % 4:
        js += b" "
    gesamt = 12 + 8 + len(js) + 8 + len(daten)
    with open(pfad, "wb") as f:
        f.write(b"glTF" + struct.pack("<II", 2, gesamt))
        f.write(struct.pack("<I", len(js)) + b"JSON" + js)
        f.write(struct.pack("<I", len(daten)) + b"BIN\x00" + daten)


def main():
    p = argparse.ArgumentParser()
    p.add_argument("eingabe")
    p.add_argument("ausgabe")
    p.add_argument("--kante", type=int, default=1024)
    a = p.parse_args()
    j, daten = lese(a.eingabe)
    neu = verkleinern(j, daten, a.kante)
    schreibe(a.ausgabe, j, neu)
    print("geschrieben:", a.ausgabe, len(neu), "Bytes Nutzdaten")


if __name__ == "__main__":
    main()
