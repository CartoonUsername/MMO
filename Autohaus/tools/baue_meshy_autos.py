#!/usr/bin/env python3
"""AP146: Embleme der Meshy-Autos uebermalen und je Modell eine Lackmaske bauen.

Liest daten/meshy_autos.json, aendert die Grundfarben-Textur im GLB, glaettet an denselben Stellen Normalen- und
Metall/Rauheits-Textur (sonst bleibt das Zeichen als Relief stehen) und schreibt
godot/assets/meshy/<id>_maske.png: R = Lack, G = Helligkeit des Lacks / 2, B = Glas. Ein bereinigtes GLB traegt eine
Marke und wird uebersprungen; zum Neubauen erst das Original holen (git show <Commit vor AP146>:<Pfad>).
Aufruf: python3 tools/baue_meshy_autos.py  (braucht Pillow und numpy; danach Godot neu importieren)
"""
import io
import json
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image

WURZEL = Path(__file__).resolve().parent.parent
ORDNER = WURZEL / "godot" / "assets" / "meshy"


def lies_glb(pfad):
    daten = pfad.read_bytes()
    n = struct.unpack("<I", daten[12:16])[0]
    kopf = json.loads(daten[20:20 + n])
    return kopf, daten[20 + n + 8:]


def schreibe_glb(pfad, kopf, binaer):
    text = json.dumps(kopf, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    binaer += b"\0" * (-len(binaer) % 4)
    gesamt = 12 + 8 + len(text) + 8 + len(binaer)
    pfad.write_bytes(struct.pack("<4sII", b"glTF", 2, gesamt) + struct.pack("<I4s", len(text), b"JSON") + text
                     + struct.pack("<I4s", len(binaer), b"BIN\0") + binaer)


def ersetze_ansicht(kopf, binaer, ansicht, neu):
    """Tauscht den Inhalt einer bufferView und rueckt alle folgenden nach."""
    teile, lage = [], 0
    for i, v in enumerate(kopf["bufferViews"]):
        stueck = neu if i == ansicht else binaer[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]]
        v["byteOffset"], v["byteLength"] = lage, len(stueck)
        stueck += b"\0" * (-len(stueck) % 4)
        teile.append(stueck)
        lage += len(stueck)
    kopf["buffers"][0]["byteLength"] = lage
    return b"".join(teile)


def feld(kopf, binaer, nr):
    a = kopf["accessors"][nr]
    v = kopf["bufferViews"][a["bufferView"]]
    typ = {5126: np.float32, 5123: np.uint16, 5125: np.uint32}[a["componentType"]]
    spalten = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
    start = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    assert v.get("byteStride") in (None, spalten * typ().itemsize), "verschachtelte Daten werden nicht gelesen"
    return np.frombuffer(binaer, typ, a["count"] * spalten, start).reshape(a["count"], spalten)


def falten_glaetten(kopf, binaer, nr, pos, nrm, embleme):
    """Unter neu gemalten Grills hat das Netz noch die Falten der alten Streben: Eckennormalen dort angleichen."""
    neu = nrm.copy()
    mn, mx = pos.min(0), pos.max(0)
    for e in embleme:
        if not e.get("matt"):
            continue
        vorn = e["ende"] == "vorn"
        nah = pos[:, 0] < mn[0] + 0.2 * (mx[0] - mn[0]) if vorn else pos[:, 0] > mx[0] - 0.2 * (mx[0] - mn[0])
        p = e.get("potenz", 2)
        form = (np.abs((pos[:, 2] - e["z"]) / e["rz"]) ** p + np.abs((pos[:, 1] - e["y"]) / e["ry"]) ** p) ** (1.0 / p)
        anteil = np.where(nah, np.clip((1.5 - form) / 0.35, 0, 1), 0)[:, None]
        blick = neu[nah & (form <= 1.15)]
        blick = blick[(blick[:, 0] < 0) == vorn]  # nur nach aussen zeigende bestimmen die Richtung
        if not len(blick):
            continue
        mittel = blick.sum(0) / np.linalg.norm(blick.sum(0))
        neu = neu * (1 - anteil) + mittel * anteil
        neu /= np.maximum(np.linalg.norm(neu, axis=1, keepdims=True), 1e-9)
    a = kopf["accessors"][nr]
    start = kopf["bufferViews"][a["bufferView"]].get("byteOffset", 0) + a.get("byteOffset", 0)
    daten = neu.astype(np.float32).tobytes()
    return binaer[:start] + daten + binaer[start + len(daten):]


def lage_je_texel(pos, nrm, uv, ecken, breite, hoehe):
    """3D-Lage und Normale je Texel (NaN, wo die Textur nicht benutzt wird)."""
    lage = np.full((hoehe, breite, 3), np.nan, np.float32)
    normale = np.zeros((hoehe, breite, 3), np.float32)
    px = uv * np.array([breite, hoehe], np.float32) - 0.5
    for d in ecken.reshape(-1, 3):
        a, b, c = px[d]
        x0, y0 = np.floor(np.minimum(np.minimum(a, b), c)).astype(int) - 1
        x1, y1 = np.ceil(np.maximum(np.maximum(a, b), c)).astype(int) + 1
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, breite - 1), min(y1, hoehe - 1)
        nenner = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if x1 < x0 or y1 < y0 or abs(nenner) < 1e-9:
            continue
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1))
        u = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / nenner
        v = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / nenner
        w = 1.0 - u - v
        innen = (u >= -0.02) & (v >= -0.02) & (w >= -0.02)
        g = np.stack([u[innen], v[innen], w[innen]], 1).astype(np.float32)
        lage[ys[innen], xs[innen]] = g @ pos[d]
        normale[ys[innen], xs[innen]] = g @ nrm[d]
    return lage, normale


def farbraum(rgb):
    l = rgb @ np.array([0.299, 0.587, 0.114], np.float32)
    return l, rgb[..., 2] - l, rgb[..., 0] - l


def ausweiten(werte, gefuellt, schritte=8):
    """Zieht Werte ueber die Inselraender, damit kleine Mip-Stufen keine Saeume zeigen."""
    werte, gefuellt = werte.copy(), gefuellt.copy()
    for _ in range(schritte):
        for achse, weg in ((0, 1), (0, -1), (1, 1), (1, -1)):
            nachbar, da = np.roll(werte, weg, achse), np.roll(gefuellt, weg, achse)
            neu = da & ~gefuellt
            werte[neu] = nachbar[neu]
            gefuellt |= neu
    return werte


def kasten_mittel(a, r):
    """Mittelwert im Quadrat mit Halbkante r (ueber Summentabelle, ohne scipy)."""
    n = 2 * r + 1
    s = np.pad(a.astype(np.float64), ((r + 1, r), (r + 1, r)), mode="edge").cumsum(0).cumsum(1)
    return (s[n:, n:] - s[:-n, n:] - s[n:, :-n] + s[:-n, :-n]) / (n * n)


def scheiben_schliessen(glas, frei, belegt):
    """Gemalte Spiegelungen gelten oft als Lack und lassen Flecken und Strichellinien in den Scheiben: Loecher schliessen."""
    anteil = lambda a, r: kasten_mittel(a & belegt, r) / np.maximum(kasten_mittel(belegt, r), 1e-9)
    weit = (kasten_mittel(glas, 4) > 1e-6) & frei
    zu = glas | (frei & (anteil(weit | ~frei & glas, 4) > 0.999))
    return zu | (frei & (anteil(zu, 8) > 0.6))


def verlaufen(bild, ort, belegt, schritte=300):
    """Fuellt ort weich aus seinen Raendern, damit eine uebermalte Stelle nicht als Fleck stehen bleibt."""
    neu = bild.copy()
    ys, xs = np.nonzero(ort)
    if not len(ys):
        return neu
    f = (slice(max(ys.min() - 1, 0), ys.max() + 2), slice(max(xs.min() - 1, 0), xs.max() + 2))
    teil, innen, gilt = neu[f], ort[f], (belegt | ort)[f].astype(np.float32)[..., None]
    wege = ((0, 1), (0, -1), (1, 1), (1, -1))
    zahl = sum(np.roll(gilt, w, a) for a, w in wege)
    for _ in range(schritte):
        mittel = sum(np.roll(teil * gilt, w, a) for a, w in wege) / np.maximum(zahl, 1.0)
        teil[innen] = mittel[innen]
    return neu


def textur(kopf, binaer, nr):
    """Bild einer Textur als Feld 0..1, dazu seine bufferView."""
    bild_nr = kopf["textures"][nr]["source"]
    ansicht = kopf["images"][bild_nr]["bufferView"]
    v = kopf["bufferViews"][ansicht]
    bild = Image.open(io.BytesIO(binaer[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]])).convert("RGB")
    return np.asarray(bild, np.float32) / 255.0, ansicht


def schreibe_textur(kopf, binaer, ansicht, rgb):
    """Schreibt im Format der Vorlage: JPEG bleibt JPEG (AP168, sonst waechst das Repo je Auto um Megabytes), sonst PNG."""
    anfang = kopf["bufferViews"][ansicht].get("byteOffset", 0)
    jpg = bytes(binaer[anfang:anfang + 2]) == b"\xff\xd8"
    puffer = io.BytesIO()
    bild = Image.fromarray((rgb * 255 + 0.5).astype(np.uint8))
    if jpg:
        bild.save(puffer, "JPEG", quality=92, subsampling=0)
    else:
        bild.save(puffer, "PNG", optimize=True)
    for eintrag in kopf["images"]:
        if eintrag.get("bufferView") == ansicht:
            eintrag["mimeType"] = "image/jpeg" if jpg else "image/png"
    return ersetze_ansicht(kopf, binaer, ansicht, puffer.getvalue())


def ort_und_ring(e, mn, mx, x, y, z, belegt, normale, weit=1.0):
    """Texel eines Zeichens (weit > 1 greift ueber den Rand) und der Ring darum."""
    vorn = e["ende"] == "vorn"
    nah = x < mn[0] + 0.2 * (mx[0] - mn[0]) if vorn else x > mx[0] - 0.2 * (mx[0] - mn[0])
    schwelle = e.get("blick", 0.15)  # negativ: auch Falten, die zur Seite oder nach hinten zeigen
    blick = normale[..., 0] < -schwelle if vorn else normale[..., 0] > schwelle
    dz, dy = (z - e["z"]) / e["rz"], (y - e["y"]) / e["ry"]
    if e.get("form") == "kasten":
        form = np.maximum(np.abs(dz), np.abs(dy))
    else:  # "potenz" 2 = Ellipse, groesser = abgerundetes Rechteck
        p = e.get("potenz", 2)
        form = (np.abs(dz) ** p + np.abs(dy) ** p) ** (1.0 / p)
    return belegt & nah & blick & (form <= weit), belegt & nah & (form > weit) & (form < weit + 1.0)


def saum(bild, ort, belegt, schritte=4):
    """Zieht die Bemalung ueber den Inselrand, sonst blitzt dort an den Naehten der alte Inhalt durch."""
    neu, gefuellt = bild.copy(), ort.copy()
    for _ in range(schritte):
        for achse, weg in ((0, 1), (0, -1), (1, 1), (1, -1)):
            nachbar, da = np.roll(neu, weg, achse), np.roll(gefuellt, weg, achse)
            frei = da & ~gefuellt & ~belegt
            neu[frei] = nachbar[frei]
            gefuellt |= frei
    return neu


def glaette(kopf, binaer, material, netzdaten, embleme):
    """Nimmt das Relief der Zeichen aus Normalen- und Metall/Rauheits-Textur (AP164, V4)."""
    pos, nrm, uv, ecken = netzdaten
    mn, mx = pos.min(0), pos.max(0)
    ziele = [("normal", material.get("normalTexture")),
             ("metall", material["pbrMetallicRoughness"].get("metallicRoughnessTexture"))]
    for art, eintrag in ziele:
        if eintrag is None:
            continue
        rgb, ansicht = textur(kopf, binaer, eintrag["index"])
        h, b = rgb.shape[:2]
        lage, normale = lage_je_texel(pos, nrm, uv, ecken, b, h)
        belegt = ~np.isnan(lage[..., 0])
        x, y, z = (np.nan_to_num(lage[..., i]) for i in range(3))
        neu = rgb.copy()
        for e in embleme:
            ort, _ = ort_und_ring(e, mn, mx, x, y, z, belegt, normale, e.get("weit", 1.35))
            if not e.get("matt"):  # weich aus dem Rand: eine platt gesetzte Stelle steht sonst als Fleck im Glanz
                neu = verlaufen(neu, ort, belegt)
                continue
            if art == "normal":
                neu[ort] = np.array([128, 128, 255], np.float32) / 255.0  # glatte Flaeche
            else:  # Kunststoff: Rauheit (G) 0,55, Metall (B) 0,05
                neu[ort, 1:] = np.array([0.55, 0.05], np.float32)
            neu = saum(neu, ort, belegt)
        binaer = schreibe_textur(kopf, binaer, ansicht, neu)
    return binaer


def ebnen(pos, nrm, embleme):
    """Nimmt das Relief kleiner Zeichen auch aus dem Netz (AP171: die selbst gebauten Netze sind fein genug, um es zu
    zeigen): Die Flaeche wird aus dem Ring ringsum geschaetzt, die Ecken darunter wandern darauf. Gibt neue
    Positionen, Normalen und die Zahl der bewegten Ecken zurueck."""
    ort, richtung, bewegt = pos.copy(), nrm.copy(), 0
    mn, mx = pos.min(0), pos.max(0)
    for e in embleme:
        if e["fuellung"] == "lamellen" or e["rz"] > 0.065 or e["ry"] > 0.06:
            continue  # Grills und Kennzeichenfelder behalten ihre Form
        seite = -1.0 if e["ende"] == "vorn" else 1.0
        x, y, z = ort[:, 0], ort[:, 1], ort[:, 2]
        nah = x * seite > (seite * (mx[0] if seite > 0 else mn[0])) - 0.2 * (mx[0] - mn[0])
        dz, dy = (z - e["z"]) / e["rz"], (y - e["y"]) / e["ry"]
        form = np.maximum(np.abs(dz), np.abs(dy))
        ring = nah & (form > 1.35) & (form < 3.0) & (richtung[:, 0] * seite > 0.6)
        if ring.sum() < 5:
            continue
        glieder = 6 if ring.sum() >= 14 else 3  # bei wenigen Ecken ringsum nur eine Ebene

        def reihen(w):
            u, v = y[w] - e["y"], z[w] - e["z"]
            return np.stack([np.ones_like(u), u, v, u * u, v * v, u * v][:glieder], 1)

        gilt = ring.copy()
        for _ in range(3):  # Ausreisser (Fugen, Leisten) zaehlen nicht mit
            k = np.linalg.lstsq(reihen(gilt), x[gilt], rcond=None)[0]
            ab = np.abs(reihen(ring) @ k - x[ring])
            gilt = ring.copy()
            gilt[ring] = ab <= max(2.0 * float(np.median(ab)), 0.002)
        innen = nah & (form <= 1.35)
        soll = reihen(innen) @ k
        dazu = np.abs(soll - x[innen]) < 0.025  # nur die Aussenhaut, nichts aus dem Inneren
        nr = np.nonzero(innen)[0][dazu]
        u, v = y[nr] - e["y"], z[nr] - e["z"]
        ort[nr, 0] = soll[dazu]
        k6 = np.zeros(6)
        k6[:glieder] = k
        n = np.stack([np.ones_like(u), -(k6[1] + 2 * k6[3] * u + k6[5] * v), -(k6[2] + 2 * k6[4] * v + k6[5] * u)], 1)
        n[:, 0] *= seite
        richtung[nr] = n / np.linalg.norm(n, axis=1, keepdims=True)
        bewegt += len(nr)
    return ort, richtung, bewegt


def schreibe_feld(kopf, binaer, nr, werte):
    """Schreibt ein gleich grosses Feld an seine Stelle zurueck (bei Positionen samt Grenzen)."""
    a = kopf["accessors"][nr]
    anfang = kopf["bufferViews"][a["bufferView"]].get("byteOffset", 0) + a.get("byteOffset", 0)
    daten = werte.astype(np.float32).tobytes()
    if "min" in a:
        a["min"], a["max"] = werte.min(0).tolist(), werte.max(0).tolist()
    return binaer[:anfang] + daten + binaer[anfang + len(daten):]


def ebne_netz(kopf, binaer, embleme):
    netz = kopf["meshes"][0]["primitives"][0]
    p, n = netz["attributes"]["POSITION"], netz["attributes"]["NORMAL"]
    ort, richtung, bewegt = ebnen(feld(kopf, binaer, p).astype(np.float32), feld(kopf, binaer, n).astype(np.float32), embleme)
    return schreibe_feld(kopf, schreibe_feld(kopf, binaer, p, ort), n, richtung), bewegt


def baue(name, eintrag, cfg):
    pfad = ORDNER / f"{name}.glb"
    kopf, binaer = lies_glb(pfad)
    if kopf["asset"].get("extras", {}).get("autohaus_bereinigt"):
        print(f"{name}: schon bereinigt, uebersprungen")
        return
    netz = kopf["meshes"][0]["primitives"][0]
    pos = feld(kopf, binaer, netz["attributes"]["POSITION"])
    nrm = feld(kopf, binaer, netz["attributes"]["NORMAL"])
    uv = feld(kopf, binaer, netz["attributes"]["TEXCOORD_0"])
    ecken = feld(kopf, binaer, netz["indices"]).ravel()
    material = kopf["materials"][netz.get("material", 0)]
    bild_nr = kopf["textures"][material["pbrMetallicRoughness"]["baseColorTexture"]["index"]]["source"]
    ansicht = kopf["images"][bild_nr]["bufferView"]
    v = kopf["bufferViews"][ansicht]
    bild = Image.open(io.BytesIO(binaer[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]])).convert("RGB")
    rgb = np.asarray(bild, np.float32) / 255.0
    h, b = rgb.shape[:2]
    lage, normale = lage_je_texel(pos, nrm, uv, ecken, b, h)
    x, y, z = lage[..., 0], lage[..., 1], lage[..., 2]
    belegt = ~np.isnan(x)
    x, y, z = np.nan_to_num(x), np.nan_to_num(y), np.nan_to_num(z)
    mn, mx = pos.min(0), pos.max(0)
    anteil_y = (y - mn[1]) / (mx[1] - mn[1])

    # Lackfarbe: Median der Seitenflaechen zwischen Schweller und Guertellinie
    seite = belegt & (np.abs(normale[..., 2]) > 0.85) & (anteil_y > 0.35) & (anteil_y < 0.55)
    lack = np.median(rgb[seite], 0)
    if "lackfarbe" in eintrag:  # AP168: wo an der Seite mehr Anbauteile als Lack liegen, steht die Farbe in den Daten
        lack = np.array(eintrag["lackfarbe"], np.float32) / 255.0
    l, cb, cr = farbraum(rgb)
    l0, cb0, cr0 = farbraum(lack)
    helligkeit = l / max(float(l0), 0.05)
    bunt = abs(cb0) + abs(cr0) > 0.08
    if bunt:
        ist_lack = (np.hypot(cb - cb0 * helligkeit, cr - cr0 * helligkeit) < 0.075) & (helligkeit > 0.35) & (helligkeit < 1.8)
        # dunkle Fugen und Kanten im Lack: gleicher Farbton, sonst blieben sie in der Modellfarbe stehen
        kraft = np.hypot(cb, cr)
        gleich = (cb * cb0 + cr * cr0) / np.maximum(kraft * np.hypot(cb0, cr0), 1e-6) > 0.96
        ist_lack |= gleich & (kraft > 0.07) & (helligkeit > 0.12) & (helligkeit < 1.8)
    else:
        ist_lack = (np.abs(cb) + np.abs(cr) < 0.06) & (helligkeit > 0.8) & (helligkeit < 1.22)

    # Embleme: Kasten oder Ellipse auf der Vorder- oder Rueckseite (Front = -x)
    neu = rgb.copy()
    lack_bereich = ist_lack.copy()
    for e in eintrag.get("embleme", []):
        ort, ring = ort_und_ring(e, mn, mx, x, y, z, belegt, normale)
        art = e["fuellung"]
        if art == "glatt":  # nur Relief, Farbe bleibt
            continue
        if art == "lack":
            ring &= ist_lack
            neu[ort] = np.median(rgb[ring], 0) if ring.any() else lack
            neu = verlaufen(neu, ort, belegt)
            lack_bereich |= ort
        else:
            lack_bereich &= ~ort
            if art == "farbe":
                neu[ort] = np.array(e["farbe"], np.float32) / 255.0
            elif art == "lamellen":  # wenige breite Querlamellen mit weicher Kante (AP165)
                n = e["anzahl"]
                mitten = e["y"] + e["ry"] * (np.linspace(-0.5, 0.5, n) if n > 1 else np.zeros(1))
                abstand = np.min([np.abs(y[ort] - m) for m in mitten], 0)
                anteil = np.clip((e["breite"] / 2 - abstand) / 0.0025 + 0.5, 0, 1)[:, None]
                grund, steg = (np.array(e[k], np.float32) / 255.0 for k in ("farbe", "steg"))
                neu[ort] = grund + (steg - grund) * anteil
            else:
                raise ValueError(f"{name}: unbekannte Fuellung {art}")
        if e.get("matt"):
            neu = saum(neu, ort, belegt)

    # Raeder sind nie Lack; Naben und Radius je Modell (AP168: der feste Radius liess Radlaeufe in der Modellfarbe stehen)
    if "rad" in eintrag:
        lage_rad = eintrag["rad"]
        naben, r, nabe_y = (lage_rad["vorn"], lage_rad["hinten"]), lage_rad["radius"], lage_rad["y"]
    else:
        boden = pos[pos[:, 1] < mn[1] + 0.015]
        r = cfg["rad_radius"]
        naben, nabe_y = [float(boden[w, 0].mean()) for w in (boden[:, 0] < 0, boden[:, 0] > 0)], mn[1] + r
    for cx in naben:
        lack_bereich &= ~((np.hypot(x - cx, y - nabe_y) < r * cfg["rad_anteil_ohne_lack"]) & (np.abs(z) > 0.55 * mx[2]))
    # Glas: oberhalb der Guertellinie alles Unbunte, das kein Lack ist
    oben = belegt & (anteil_y > eintrag.get("glas_ab_anteil", cfg["glas_ab_anteil"]))
    # AP168: Spiegelungen in Scheiben haben die Farbe grauen Lacks, aber nicht seine Glaette (Rauheit = Gruenkanal)
    mr = material["pbrMetallicRoughness"].get("metallicRoughnessTexture")
    probe = seite & ist_lack
    if mr is not None and probe.any():
        rau = textur(kopf, binaer, mr["index"])[0][..., 1]
        rau = np.asarray(Image.fromarray((rau * 255).astype(np.uint8)).resize((b, h), Image.BILINEAR), np.float32) / 255.0
        lack_bereich &= ~(oben & (rau > float(np.percentile(rau[probe], 75)) + cfg["scheibe_rauer_als_lack"]))
    glas = oben & ~lack_bereich & (np.abs(cb) + np.abs(cr) < 0.09)
    glas = scheiben_schliessen(glas, oben, belegt)
    if "frontscheibe" in eintrag:  # AP168: gemalte Spiegelungen in der Frontscheibe, an geraden Frontbildern gemessen
        yu, yo, zu, zo = eintrag["frontscheibe"]
        breite = zu + (zo - zu) * np.clip((y - yu) / (yo - yu), 0, 1)
        glas |= belegt & (normale[..., 0] < -0.15) & (normale[..., 1] > 0.15) & (x < 0.05) & (y > yu) & (y < yo) & (np.abs(z) < breite)
    lack_bereich &= belegt & ~glas

    _l, _cb, _cr = farbraum(neu)
    schatten = np.clip(_l / max(float(l0), 0.05) * 0.5, 0, 1)
    maske = np.stack([ausweiten(lack_bereich.astype(np.float32), belegt), ausweiten(schatten, belegt),
                      ausweiten(glas.astype(np.float32), belegt)], 2)
    Image.fromarray((maske * 255 + 0.5).astype(np.uint8)).save(ORDNER / f"{name}_maske.png", optimize=True)

    netzdaten = (pos.copy(), nrm.copy(), uv.copy(), ecken.copy())
    binaer = falten_glaetten(kopf, binaer, netz["attributes"]["NORMAL"], netzdaten[0], netzdaten[1], eintrag.get("embleme", []))
    binaer = schreibe_textur(kopf, binaer, ansicht, neu)
    binaer = glaette(kopf, binaer, material, netzdaten, eintrag.get("embleme", []))
    binaer = ebne_netz(kopf, binaer, eintrag.get("embleme", []))[0]
    kopf["asset"].setdefault("extras", {})["autohaus_bereinigt"] = True
    schreibe_glb(pfad, kopf, binaer)
    print(f"{name}: Lack {np.round(lack * 255).astype(int).tolist()} {100 * lack_bereich.sum() / belegt.sum():.0f} % Lack, "
          f"{100 * glas.sum() / belegt.sum():.0f} % Glas")


def nur_embleme(name, eintrag):
    """Fahrzeuge ohne Lackmaske und Radlage (noch nicht im Spiel): nur Zeichen und Schrift entfernen."""
    pfad = ORDNER / f"{name}.glb"
    kopf, binaer = lies_glb(pfad)
    if kopf["asset"].get("extras", {}).get("autohaus_bereinigt"):
        print(f"{name}: schon bereinigt, uebersprungen")
        return
    netz = kopf["meshes"][0]["primitives"][0]
    netzdaten = tuple(feld(kopf, binaer, netz["attributes"][n]).copy() for n in ("POSITION", "NORMAL", "TEXCOORD_0")) \
        + (feld(kopf, binaer, netz["indices"]).ravel().copy(),)
    material = kopf["materials"][netz.get("material", 0)]
    rgb, ansicht = textur(kopf, binaer, material["pbrMetallicRoughness"]["baseColorTexture"]["index"])
    h, b = rgb.shape[:2]
    lage, normale = lage_je_texel(*netzdaten, b, h)
    belegt = ~np.isnan(lage[..., 0])
    x, y, z = (np.nan_to_num(lage[..., i]) for i in range(3))
    pos = netzdaten[0]
    for e in eintrag["embleme"]:
        ort, ring = ort_und_ring(e, pos.min(0), pos.max(0), x, y, z, belegt, normale)
        if ring.any():
            rgb = rgb.copy()
            rgb[ort] = np.median(rgb[ring], 0)
    binaer = schreibe_textur(kopf, binaer, ansicht, rgb)
    binaer = glaette(kopf, binaer, material, netzdaten, eintrag["embleme"])
    kopf["asset"].setdefault("extras", {})["autohaus_bereinigt"] = True
    schreibe_glb(pfad, kopf, binaer)
    print(f"{name}: Zeichen entfernt")


def main():
    cfg = json.loads((WURZEL / "daten" / "meshy_autos.json").read_text(encoding="utf-8"))
    for name, eintrag in cfg["modelle"].items():
        if len(sys.argv) < 2 or name in sys.argv[1:]:
            baue(name, eintrag, cfg)
    for name, eintrag in cfg.get("nur_embleme", {}).items():
        if len(sys.argv) < 2 or name in sys.argv[1:]:
            nur_embleme(name, eintrag)


if __name__ == "__main__":
    main()
