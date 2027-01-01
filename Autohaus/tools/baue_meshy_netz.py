#!/usr/bin/env python3
"""AP171 (V89): Spielnetz eines Autos aus dem feinen Meshy-Original bauen, statt Meshys Vereinfachen zu kaufen.

Nach Lage verschweissen, mit Godot vereinfachen und neu abwickeln (meshy_netz.gd), dann Farbe, Metall/Rauheit und die
Normalen des Originals auf die neue Textur uebertragen. Das Ergebnis ist ein Rohmodell wie von Meshy: danach
tools/baue_meshy_autos.py (Zeichen, Lackmaske) und Godot neu importieren.

Aufruf: python3 tools/baue_meshy_netz.py auftraege.json   (braucht numpy, Pillow, node und Godot in $GODOT)
auftraege.json: [{"name": ..., "original": fein.glb, "ziel": neu.glb, "vorlage": altes.glb (optional, Masse uebernehmen)}]
Die Originale loescht Meshy nach 3 Tagen; ohne sie laesst sich ein Netz nicht neu bauen.
"""
import io
import json
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image

from baue_meshy_autos import ausweiten, ersetze_ansicht, feld, lage_je_texel, lies_glb, schreibe_glb, textur

HIER = Path(__file__).resolve().parent
DREIECKE = 24000
SEITE = 2048  # Farbbild; Metall/Rauheit und Relief werden halb so gross
GODOT = os.environ.get("GODOT", "godot")


def einheit(a):
    return a / np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-9)


def kiste(pfad):
    kopf, binaer = lies_glb(Path(pfad))
    pos = feld(kopf, binaer, kopf["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
    return pos.min(0), pos.max(0)


def original(auftrag):
    """Netz des Originals, auf Wunsch in die Huellkiste der Vorlage gerueckt (Rad- und Emblemlagen bleiben gueltig)."""
    kopf, binaer = lies_glb(Path(auftrag["original"]))
    netz = kopf["meshes"][0]["primitives"][0]
    pos, nrm, uv = (feld(kopf, binaer, netz["attributes"][n]) for n in ("POSITION", "NORMAL", "TEXCOORD_0"))
    if auftrag.get("vorlage"):
        mn, mx = kiste(auftrag["vorlage"])
        a, b = pos.min(0), pos.max(0)
        pos = ((pos - a) / (b - a) * (mx - mn) + mn).astype(np.float32)
    return kopf, binaer, netz, pos, nrm, uv, feld(kopf, binaer, netz["indices"]).ravel().astype(np.int64)


def vorbereiten(auftrag, ordner):
    _, _, _, pos, nrm, uv, idx = original(auftrag)
    # nach Lage verschweissen: Texturnaehte duerfen das Vereinfachen nicht fesseln
    _, erste, wohin = np.unique(np.round(pos, 5), axis=0, return_index=True, return_inverse=True)
    wohin = wohin.ravel()
    summe = np.zeros((len(erste), 3), np.float32)
    np.add.at(summe, wohin, nrm)
    pos[erste].astype(np.float32).tofile(ordner / "wpos.bin")
    einheit(summe).astype(np.float32).tofile(ordner / "wnrm.bin")
    wohin[idx].astype(np.int32).tofile(ordner / "widx.bin")
    # dichte Punktwolke des Originals (Ecken, Kantenmitten, Dreiecksmitten) zum Abtasten
    t = idx.reshape(-1, 3)
    for datei, a in (("hpos", pos), ("hnrm", nrm), ("huv", uv)):
        np.concatenate([a, (a[t[:, 0]] + a[t[:, 1]]) / 2, (a[t[:, 1]] + a[t[:, 2]]) / 2,
                        (a[t[:, 2]] + a[t[:, 0]]) / 2, a[t].mean(1)]).astype(np.float32).tofile(ordner / (datei + ".bin"))


def abtasten(bild, uv):
    h, w = bild.shape[:2]
    x = np.clip(uv[:, 0] * w - 0.5, 0, w - 1.001)
    y = np.clip(uv[:, 1] * h - 0.5, 0, h - 1.001)
    x0, y0 = x.astype(int), y.astype(int)
    fx, fy = (x - x0)[:, None], (y - y0)[:, None]
    return ((bild[y0, x0] * (1 - fx) + bild[y0, x0 + 1] * fx) * (1 - fy)
            + (bild[y0 + 1, x0] * (1 - fx) + bild[y0 + 1, x0 + 1] * fx) * fy)


def packen(kopf, binaer, ansicht, rgb, seite, jpg):
    bild = Image.fromarray((np.clip(rgb, 0, 1) * 255 + 0.5).astype(np.uint8))
    if seite != bild.width:
        bild = bild.resize((seite, seite), Image.LANCZOS)
    puffer = io.BytesIO()
    if jpg:
        bild.save(puffer, "JPEG", quality=92, subsampling=0)
    else:
        bild.save(puffer, "PNG", optimize=True)
    for eintrag in kopf["images"]:
        if eintrag.get("bufferView") == ansicht:
            eintrag["mimeType"] = "image/jpeg" if jpg else "image/png"
    return ersetze_ansicht(kopf, binaer, ansicht, puffer.getvalue())


def backen(auftrag, ordner):
    lies = lambda n, t, k: np.fromfile(ordner / n, t).reshape(-1, k)
    pos, nrm, uv = lies("u_p.bin", np.float32, 3), lies("u_n.bin", np.float32, 3), lies("u_t.bin", np.float32, 2)
    idx = np.fromfile(ordner / "u_i.bin", np.int32)
    lage, normale = lage_je_texel(pos, nrm, uv, idx, SEITE, SEITE)
    belegt = ~np.isnan(lage[..., 0])
    qn = einheit(normale[belegt])
    lage[belegt].astype(np.float32).tofile(ordner / "qpos.bin")
    qn.astype(np.float32).tofile(ordner / "qnrm.bin")
    subprocess.run(["node", str(HIER / "meshy_netz_nah.mjs"), str(ordner)], check=True)
    nah = np.fromfile(ordner / "qnah.bin", np.uint32)
    huv, hn = lies("huv.bin", np.float32, 2)[nah], lies("hnrm.bin", np.float32, 3)[nah]

    # Tangenten des groben Netzes (je Ecke gemittelt), die Normalen des Originals dorthin umrechnen
    t = idx.reshape(-1, 3)
    e1, e2 = pos[t[:, 1]] - pos[t[:, 0]], pos[t[:, 2]] - pos[t[:, 0]]
    d1, d2 = uv[t[:, 1]] - uv[t[:, 0]], uv[t[:, 2]] - uv[t[:, 0]]
    det = d1[:, 0] * d2[:, 1] - d2[:, 0] * d1[:, 1]
    r = np.where(np.abs(det) > 1e-12, 1.0 / np.where(det == 0, 1, det), 0)[:, None]
    ecke_u, ecke_v = np.zeros_like(pos), np.zeros_like(pos)
    for k in range(3):
        np.add.at(ecke_u, t[:, k], einheit((e1 * d2[:, 1:2] - e2 * d1[:, 1:2]) * r))
        np.add.at(ecke_v, t[:, k], einheit((e2 * d1[:, 0:1] - e1 * d2[:, 0:1]) * r))
    tang_u, tang_v = lage_je_texel(einheit(ecke_u).astype(np.float32), einheit(ecke_v).astype(np.float32),
                                   uv, idx, SEITE, SEITE)
    tang_u = np.nan_to_num(tang_u[belegt])
    tu = einheit(tang_u - qn * (tang_u * qn).sum(1, keepdims=True))
    tv = np.cross(qn, tu)
    zeichen = np.sign((tv * -tang_v[belegt]).sum(1, keepdims=True))  # glTF: +Y im Relief zeigt gegen v
    tv *= np.where(zeichen == 0, 1, zeichen)
    relief = einheit(np.stack([(hn * tu).sum(1), (hn * tv).sum(1), np.maximum((hn * qn).sum(1), 0.2)], 1))

    kopf, binaer, netz, _, _, _, _ = original(auftrag)
    material = kopf["materials"][netz.get("material", 0)]

    def ins_bild(wert, grund):
        bild = np.empty((SEITE, SEITE, 3), np.float32)
        bild[:] = grund
        bild[belegt] = wert
        return ausweiten(bild, belegt, 10)

    for nr, seite, jpg in ((material["pbrMetallicRoughness"]["baseColorTexture"]["index"], SEITE, True),
                           (material["pbrMetallicRoughness"]["metallicRoughnessTexture"]["index"], SEITE // 2, False),
                           (material["normalTexture"]["index"], SEITE // 2, False)):
        alt, ansicht = textur(kopf, binaer, nr)
        if nr == material["normalTexture"]["index"]:
            neu = ins_bild(relief * 0.5 + 0.5, (0.5, 0.5, 1.0))
        else:
            wert = abtasten(alt, huv)
            neu = ins_bild(wert, wert.mean(0))
        binaer = packen(kopf, binaer, ansicht, neu, seite, jpg)
    for nr, a in ((netz["attributes"]["POSITION"], pos), (netz["attributes"]["NORMAL"], nrm),
                  (netz["attributes"]["TEXCOORD_0"], uv), (netz["indices"], idx.astype(np.uint32).reshape(-1, 1))):
        acc = kopf["accessors"][nr]
        binaer = ersetze_ansicht(kopf, binaer, acc["bufferView"], a.tobytes())
        acc["count"] = len(a)
        acc.pop("byteOffset", None)
        if nr == netz["indices"]:
            acc["componentType"] = 5125
            acc.pop("min", None)
            acc.pop("max", None)
        elif "min" in acc:
            acc["min"], acc["max"] = a.min(0).tolist(), a.max(0).tolist()
    schreibe_glb(Path(auftrag["ziel"]), kopf, binaer)
    print(f"{auftrag['name']}: {len(t)} Dreiecke, {Path(auftrag['ziel']).stat().st_size // 1024} KB", flush=True)


def stapel(auftraege):
    """Ein Stapel in einem eigenen Arbeitsordner: je Auto rund 250 MB Zwischendaten, die danach wegfallen."""
    with tempfile.TemporaryDirectory() as wurzel:
        projekt = Path(wurzel) / "projekt"
        projekt.mkdir()
        (projekt / "project.godot").write_text("", encoding="utf-8")
        ordner = []
        for i, a in enumerate(auftraege):
            ordner.append(Path(wurzel) / f"{i:03d}_{a['name']}")
            ordner[-1].mkdir()
        with ThreadPoolExecutor(3) as pool:
            list(pool.map(vorbereiten, auftraege, ordner))
            # ein einziger Godot-Prozess fuer alle Netze
            subprocess.run([GODOT, "--headless", "--path", str(projekt), "--script", str(HIER / "meshy_netz.gd"), "--",
                            str(DREIECKE)] + [str(o) for o in ordner], check=True)
            list(pool.map(backen, auftraege, ordner))


def main():
    auftraege = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    for i in range(0, len(auftraege), 6):
        stapel(auftraege[i:i + 6])


if __name__ == "__main__":
    main()
