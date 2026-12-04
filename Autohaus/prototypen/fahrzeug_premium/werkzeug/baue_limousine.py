#!/usr/bin/env python3
"""AP121 Premium-Referenzfahrzeug "Limousine L1" (Vorschlag Claude).

Eigene, erfundene Form (keine echte Marke, kein echtes Modell). Erzeugt ein glTF-Binaerpaket mit getrennten
Teilen und Materialnamen, die die Godot-Szene durch PBR-Materialien ersetzt.

Weg: Formen als implizite Flaechen (Abstandsfelder) -> Marching Cubes -> Vereinfachung -> Materialzuordnung
je Dreieck -> GLB. So entstehen weiche Karosserieuebergaenge, ausgeschnittene Radlaeufe, echte Fugen, ein hohler
Innenraum und ausgeformte Felgen, ohne Blender.

Werkzeuge (nur zum Erzeugen, nicht im Spiel): numpy, scipy, scikit-image, trimesh, fast-simplification.
Aufruf:  python3 baue_limousine.py <ausgabeordner> [--grob]

Koordinaten wie im Spiel (FahrzeugModell): Meter, Y oben, Front nach -Z, Ursprung am Boden in Fahrzeugmitte.
"""
import json
import math
import os
import sys

import fast_simplification
import numpy as np
import trimesh
from scipy.interpolate import PchipInterpolator
from skimage.measure import marching_cubes

GROB = "--grob" in sys.argv
AUS = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith("--") else "."

# ------------------------------------------------------------------ Hauptmasse (Premium-Limousine, obere Klasse)
M = dict(
    laenge=5.00, breite=1.90, hoehe=1.47, radstand=3.00, spur=1.62,
    rad_r=0.340, felge_r=0.2415, rad_b=0.245,   # 245/45 R19
    achse_v=-1.48, achse_h=1.52,
)
RAD_Y = M["rad_r"]
_q = {"_quelle": "AP121 Vorschlag (Claude): Masse einer Oberklasse-Limousine, angelehnt an typische Werte der Klasse (Laenge 4,9-5,1 m, Radstand 2,9-3,1 m), keine Kopie eines echten Modells."}


def kurve(knoten):
    z, w = zip(*knoten)
    return PchipInterpolator(np.array(z), np.array(w), extrapolate=True)


# Seitenansicht: Unterkante, Oberkante Unterbau (Haube, Guertellinie, Kofferraum), Dachlinie
UNTEN = kurve([(-2.52, 0.30), (-2.35, 0.22), (-1.9, 0.165), (0, 0.155), (1.9, 0.17), (2.35, 0.27), (2.52, 0.34)])
OBEN = kurve([(-2.52, 0.62), (-2.47, 0.70), (-2.38, 0.755), (-2.0, 0.81), (-1.5, 0.88), (-1.05, 0.955),
              (0.0, 0.985), (1.0, 1.005), (1.55, 1.035), (2.15, 1.045), (2.40, 1.02), (2.52, 0.93)])
DACH = kurve([(-1.30, 0.90), (-1.06, 0.975), (-0.68, 1.25), (-0.25, 1.43), (0.20, 1.47), (0.70, 1.455),
              (1.10, 1.37), (1.45, 1.19), (1.72, 1.05), (1.95, 0.95)])
# Draufsicht: halbe Breite des Unterbaus, Radhaeuser leicht ausgestellt
BREITE = kurve([(-2.52, 0.70), (-2.45, 0.84), (-2.25, 0.915), (-1.9, 0.94), (-1.48, 0.952), (-0.9, 0.945),
                (0.4, 0.946), (1.1, 0.948), (1.52, 0.955), (2.0, 0.94), (2.35, 0.905), (2.52, 0.78)])
# Kabine: halbe Breite an der Guertellinie und am Dach (Tumblehome)
KAB_UNTEN = kurve([(-1.2, 0.76), (-0.6, 0.845), (0.5, 0.86), (1.3, 0.83), (1.9, 0.74)])
KAB_OBEN = kurve([(-1.2, 0.58), (-0.4, 0.68), (0.4, 0.70), (1.2, 0.66), (1.9, 0.55)])


def smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
    return b * (1 - h) + a * h - k * h * (1 - h)


def smax(a, b, k):
    return -smin(-a, -b, k)


def koerper_abstand(x, y, z):
    """Naeherungsweiser Abstand (Meter) zur Karosserie, negativ innen."""
    ax = np.abs(x)
    yb, yt = UNTEN(z), OBEN(z)
    yc, hh = (yb + yt) * 0.5, np.maximum((yt - yb) * 0.5, 0.05)
    w = BREITE(z)
    # Flankenform: Schulter mit Kante bei y 0.86, eingezogene Tuerflaeche unten
    s = 1.0 - 0.045 * ((y - 0.66) / 0.42) ** 2
    s += 0.010 * np.exp(-((y - 0.865) / 0.012) ** 2)
    s -= 0.009 * np.exp(-((y - 0.43) / 0.07) ** 2)
    ws = w * s
    u = ax / ws
    v = (y - yc) / hh
    # Superellipse, an den Enden runder (Draufsicht-Radien)
    n = 5.0
    F = (np.abs(u) ** n + np.abs(v) ** 6.0)
    d_unter = (F ** (1.0 / n) - 1.0) * np.minimum(ws, hh) * 0.9
    # Stirn und Heck: Laengsbegrenzung mit Rundung
    d_laenge = np.abs(z) - 2.50
    d_unter = smax(d_unter, d_laenge, 0.10)
    # Haube: leichte Powerdome-Lichtkanten
    haube = (z < -0.9) & (z > -2.4)
    d_unter = d_unter - np.where(haube, 0.006 * np.exp(-((ax - 0.42) / 0.05) ** 2), 0.0)
    # Kabine
    yr = DACH(z)
    yg = yt - 0.04
    hk = np.maximum(yr - yg, 0.001)
    t = np.clip((y - yg) / hk, 0.0, 1.0)
    wk = KAB_UNTEN(z) * (1 - t) + KAB_OBEN(z) * t
    uk = ax / np.maximum(wk, 0.05)
    vk = (y - (yg - 0.15)) / (hk + 0.15)
    Fk = np.abs(uk) ** 4.0 + np.clip(vk, 0, None) ** 3.0
    d_kab = (Fk ** 0.25 - 1.0) * 0.5
    d_kab = np.maximum(d_kab, yg - 0.2 - y)
    d_kab = np.where((z > -1.35) & (z < 2.0), d_kab, 1.0)
    d = smin(d_unter, d_kab, 0.035)
    # Radlaeufe ausschneiden, mit Lippe
    for za in (M["achse_v"], M["achse_h"]):
        r = np.sqrt((y - RAD_Y) ** 2 + (z - za) ** 2)
        lauf = np.maximum(0.60 - ax, r - 0.395)
        d = np.maximum(d, -lauf)
    return d


def fugen(d, x, y, z):
    """Spaltmasse: 12 mm breite, 14 mm tiefe Nuten an Haube, Tueren, Kofferraum und Stossfaengern."""
    ax = np.abs(x)
    schale = -(d + 0.014)
    nut = []
    yt = OBEN(z)
    # Haube quer und laengs
    nut.append(np.maximum.reduce([np.abs(z + 0.93) - 0.006, 0.80 - y, ax - 0.86]))
    nut.append(np.maximum.reduce([np.abs(ax - 0.80) - 0.006, 0.78 - y, z + 0.93, -2.40 - z, -(y - yt + 0.06)]))
    # Tueren vorn/hinten
    for zt in (-0.80, 0.40, 1.07):
        nut.append(np.maximum.reduce([np.abs(z - zt) - 0.006, 0.24 - y, y - (yt + 0.02), 0.6 - ax]))
    nut.append(np.maximum.reduce([np.abs(y - 0.245) - 0.006, -0.80 - z, z - 1.07, 0.6 - ax]))
    # Kofferraumdeckel
    nut.append(np.maximum.reduce([np.abs(z - 1.66) - 0.006, 0.95 - y, ax - 0.78]))
    nut.append(np.maximum.reduce([np.abs(ax - 0.78) - 0.006, 0.90 - y, 1.66 - z]))
    nut.append(np.maximum.reduce([np.abs(y - 0.80) - 0.006, 2.30 - z, ax - 0.78]))
    # Stossfaenger vorn und hinten (Trennung zum Kotfluegel)
    nut.append(np.maximum.reduce([np.abs(z + 1.98) - 0.006, 0.30 - y, y - 0.74, 0.7 - ax]))
    nut.append(np.maximum.reduce([np.abs(z - 2.02) - 0.006, 0.30 - y, y - 0.80, 0.7 - ax]))
    for n_ in nut:
        d = np.maximum(d, -np.maximum(n_, schale))
    return d


def kabine_innen(x, y, z):
    """Innenraum als Hohlraum (Abstand, negativ = Luft)."""
    ax = np.abs(x)
    yt = OBEN(z)
    yr = DACH(z)
    t = np.clip((y - yt) / np.maximum(yr - yt, 0.01), 0, 1)
    wk = np.where(y > yt, KAB_UNTEN(z) * (1 - t) + KAB_OBEN(z) * t, 0.80) - 0.07
    d = np.maximum.reduce([ax - np.minimum(wk, 0.76), 0.30 - y, -1.10 - z, z - 1.62, y - (yr - 0.10)])
    return d


def flaeche(sdf, lo, hi, voxel, name):
    """Abstandsfeld scheibenweise auswerten und mit Marching Cubes in ein Netz verwandeln."""
    xs = np.arange(lo[0], hi[0] + voxel, voxel, dtype=np.float32)
    ys = np.arange(lo[1], hi[1] + voxel, voxel, dtype=np.float32)
    zs = np.arange(lo[2], hi[2] + voxel, voxel, dtype=np.float32)
    feld = np.empty((len(xs), len(ys), len(zs)), dtype=np.float32)
    X, Y = np.meshgrid(xs, ys, indexing="ij")
    for k, zz in enumerate(zs):
        feld[:, :, k] = sdf(X, Y, np.full_like(X, zz))
    verts, faces, _n, _v = marching_cubes(feld, level=0.0, spacing=(voxel, voxel, voxel))
    verts += np.array(lo, dtype=np.float32)
    m = trimesh.Trimesh(verts, faces, process=True)
    if m.volume < 0:
        m.invert()
    print(f"  {name}: Raster {feld.shape}, {len(m.faces)} Dreiecke roh", flush=True)
    return m


def vereinfache(m, ziel):
    if len(m.faces) <= ziel:
        return m
    v, f = fast_simplification.simplify(m.vertices.astype(np.float32), m.faces.astype(np.int32), 1.0 - ziel / len(m.faces))
    return trimesh.Trimesh(v, f, process=True)


def teile(m, labels):
    """Netz nach Materialnamen je Dreieck aufteilen."""
    out = {}
    for name in sorted(set(labels)):
        idx = np.where(labels == name)[0]
        if len(idx):
            out[name] = m.submesh([idx], append=True)
    return out


# ------------------------------------------------------------------ Karosserie
def karosserie():
    vox = 0.02 if GROB else 0.009
    def sdf(x, y, z):
        d = koerper_abstand(x, y, z)
        d = fugen(d, x, y, z)
        d = np.maximum(d, -kabine_innen(x, y, z))
        # Kuehlergrill und unterer Lufteinlass als Vertiefung, Kennzeichenmulde hinten
        ax = np.abs(x)
        grill = np.maximum.reduce([ax - 0.40, np.abs(y - 0.52) - 0.11, -(d + 0.03)])
        einlass = np.maximum.reduce([ax - 0.62, np.abs(y - 0.29) - 0.05, -(d + 0.03)])
        mulde = np.maximum.reduce([ax - 0.28, np.abs(y - 0.66) - 0.075, z - 2.6, 2.35 - z, -(d + 0.015)])
        for r_ in (grill, einlass):
            d = np.maximum(d, -np.where(z < -2.2, r_, 1.0))
        d = np.maximum(d, -mulde)
        return d
    m = flaeche(sdf, (-1.0, 0.10, -2.56), (1.0, 1.52, 2.56), vox, "Karosserie")
    m = vereinfache(m, 60000 if GROB else 220000)
    # Wellen aus Raster und Vereinfachung glaetten (Taubin schrumpft kaum)
    trimesh.smoothing.filter_taubin(m, lamb=0.5, nu=-0.53, iterations=12)
    lab = karosserie_klassen(m)
    # Materialgrenzen zweimal fein unterteilen, damit Scheiben- und Leuchtenkanten nicht zackig sind
    for _ in range(1 if GROB else 2):
        a = m.face_adjacency
        grenze = np.unique(a[lab[a[:, 0]] != lab[a[:, 1]]].ravel())
        nachbarn = np.unique(a[np.isin(a, grenze).any(1)].ravel())
        v, f = trimesh.remesh.subdivide(m.vertices, m.faces, face_index=nachbarn)
        m = trimesh.Trimesh(v, f, process=True)
        lab = karosserie_klassen(m)
    return m, lab


def karosserie_klassen(m):
    """Materialname je Dreieck aus Lage und Normale (Vorschlag Claude)."""
    c, n = m.triangles_center, m.face_normals
    x, y, z = c[:, 0], c[:, 1], c[:, 2]
    ax = np.abs(x)
    yt = OBEN(z)
    yr = DACH(z)
    lab = np.array(["Lack"] * len(c), dtype=object)
    innen = np.abs(kabine_innen(x, y, z)) < 0.015
    # Innenverkleidung: Flaechen des Hohlraums (zeigen nach innen)
    lab[innen & (ax < 0.76) & (y > 0.29)] = "Innen_Verkleidung"
    # Scheiben: Kabine oberhalb der Guertellinie
    kab = (y > yt + 0.015) & (z > -1.2) & (z < 1.85) & ~innen
    seite = kab & (np.abs(n[:, 0]) > 0.55)
    dlo = seite & (y < yr - 0.06) & (z > -0.80 + (1.25 - y) * 0.9) & (z < 1.45 - (y - 1.0) * 1.1)
    b_saeule = dlo & (np.abs(z - 0.38) < 0.055)
    rahmen = seite & ~dlo & (y < yr - 0.02)
    front = kab & (n[:, 2] < -0.35) & (ax < KAB_OBEN(z) + 0.05)
    heck = kab & (n[:, 2] > 0.35) & (ax < KAB_OBEN(z) + 0.05)
    lab[rahmen] = "Zierleiste_Chrom"
    lab[dlo] = "Glas_Scheibe"
    lab[b_saeule] = "Schwarz_Glanz"
    lab[front & (y < yr - 0.05)] = "Glas_Scheibe"
    lab[heck & (y < yr - 0.05)] = "Glas_Scheibe"
    # Leuchten (Streuscheiben); Innenleben entsteht unten aus diesen Flaechen
    scheinw = (z < -2.18) & (y > 0.60) & (y < 0.735) & (ax > 0.44) & (ax < 0.93) & (n[:, 2] < 0.2) & ~innen
    rueckl = (z > 2.30) & (y > 0.80) & (y < 0.93) & (ax > 0.22) & (ax < 0.92) & (n[:, 2] > -0.2) & ~innen
    lab[scheinw] = "Glas_Scheinwerfer"
    lab[rueckl] = "Glas_Rueckleuchte"
    # Grill, Einlass, Kennzeichenmulde, Diffusor, Schweller, Radhaus
    lab[(z < -2.2) & (ax < 0.40) & (np.abs(y - 0.52) < 0.115) & ~scheinw] = "Grill_Rahmen"
    lab[(z < -2.2) & (ax < 0.62) & (np.abs(y - 0.29) < 0.055)] = "Kunststoff_Schwarz"
    lab[(z > 2.3) & (y < 0.33)] = "Kunststoff_Schwarz"
    lab[(y < 0.235) & (ax > 0.80) & (z > -1.0) & (z < 1.1)] = "Kunststoff_Schwarz"
    for za in (M["achse_v"], M["achse_h"]):
        r = np.sqrt((y - RAD_Y) ** 2 + (z - za) ** 2)
        lab[(r < 0.40) & (ax < 0.94) & ~innen] = "Radhaus"
    return lab


# ------------------------------------------------------------------ Leuchten-Innenleben aus den Streuscheiben
def leuchten_innen(teile_):
    out = {}
    def versatz(mesh, tiefe):
        m = mesh.copy()
        m.vertices = m.vertices - m.vertex_normals * tiefe
        return m
    if "Glas_Scheinwerfer" in teile_:
        lin = teile_["Glas_Scheinwerfer"]
        out["Reflektor"] = versatz(lin, 0.045)
        # Tagfahrlicht als Lichtband an der Oberkante, zwei Projektoren
        bander, proj = [], []
        for s in (-1, 1):
            pts = np.array([[s * (0.47 + 0.42 * t), 0.715 - 0.035 * t * t, -2.42 + 0.27 * t ** 2.2] for t in np.linspace(0, 1, 24)])
            for a, b in zip(pts[:-1], pts[1:]):
                seg = trimesh.creation.cylinder(radius=0.0055, segment=[a, b], sections=10)
                bander.append(seg)
            for k, xx in enumerate((0.58, 0.72)):
                p = trimesh.creation.cylinder(radius=0.032, height=0.03, sections=32)
                p.apply_transform(trimesh.transformations.rotation_matrix(math.pi / 2, [1, 0, 0]))
                p.apply_translation([s * xx, 0.655, -2.395 + 0.06 * k])
                proj.append(p)
        out["Licht_Tagfahr"] = trimesh.util.concatenate(bander)
        out["Licht_Projektor"] = trimesh.util.concatenate(proj)
    if "Glas_Rueckleuchte" in teile_:
        lin = teile_["Glas_Rueckleuchte"]
        innen = versatz(lin, 0.02)
        c = innen.triangles_center
        ax = np.abs(c[:, 0])
        lab = np.where(ax > 0.80, "Licht_Blinker", np.where(ax < 0.36, "Licht_Rueckfahr",
                       np.where(c[:, 1] < 0.85, "Licht_Brems", "Licht_Rueck")))
        for name, sub in teile(innen, lab).items():
            out[name] = sub
        # durchgehendes Leuchtband ueber dem Kennzeichen
        band = trimesh.creation.box(extents=[0.46, 0.012, 0.01])
        band.apply_translation([0, 0.872, 2.505])
        out["Licht_Rueck"] = trimesh.util.concatenate([out.get("Licht_Rueck", band), band]) if "Licht_Rueck" in out else band
    return out


# ------------------------------------------------------------------ Anbauteile
def anbauteile():
    out = {}
    # Aussenspiegel: Gehaeuse (Lack), Fuss (schwarz), Spiegelglas
    gehaeuse, fuss, glas, blinker = [], [], [], []
    for s in (-1, 1):
        def sdf(x, y, z, s=s):
            cx, cy, cz = s * 1.035, 1.035, -0.66
            px, py, pz = (x - cx) / 0.115, (y - cy) / 0.062, (z - cz) / 0.085
            d = (np.sqrt(px ** 2 + py ** 2 + np.clip(pz, 0, None) ** 2 * 1.0 + np.clip(-pz, 0, None) ** 2 * 0.6) - 1.0) * 0.06
            schnitt = (z - cz) - 0.035  # flache Rueckseite fuer das Glas
            return np.maximum(d, schnitt)
        g = flaeche(sdf, (s * 1.035 - 0.14, 0.95, -0.80), (s * 1.035 + 0.14, 1.12, -0.55), 0.004, "Spiegel")
        g = vereinfache(g, 6000)
        n = g.face_normals
        rueck = n[:, 2] > 0.8
        gehaeuse.append(g.submesh([np.where(~rueck)[0]], append=True))
        gl = g.submesh([np.where(rueck)[0]], append=True)
        gl.apply_translation([0, 0, 0.002])
        glas.append(gl)
        f_ = trimesh.creation.box(extents=[0.11, 0.05, 0.12])
        f_.apply_translation([s * 0.93, 1.0, -0.69])
        fuss.append(f_)
        bl = trimesh.creation.box(extents=[0.09, 0.008, 0.02])
        bl.apply_translation([s * 1.07, 1.01, -0.72])
        blinker.append(bl)
    out["Lack_Spiegel"] = trimesh.util.concatenate(gehaeuse)
    out["Spiegelglas"] = trimesh.util.concatenate(glas)
    out["Schwarz_Glanz_Spiegelfuss"] = trimesh.util.concatenate(fuss)
    out["Licht_Blinker_Spiegel"] = trimesh.util.concatenate(blinker)
    # Tuergriffe (buendig, Chrom), Kennzeichen, Endrohre, Grillgitter
    griffe = []
    for s in (-1, 1):
        for zz in (-0.28, 0.78):
            g = trimesh.creation.capsule(height=0.15, radius=0.012, count=[12, 12])
            g.apply_transform(trimesh.transformations.rotation_matrix(math.pi / 2, [1, 0, 0]))
            g.apply_scale([0.7, 1.0, 1.0])
            x0 = 0.945 * (1.0 - 0.045 * ((0.905 - 0.66) / 0.42) ** 2) + 0.006
            g.apply_translation([s * x0, 0.905, zz])
            griffe.append(g)
    out["Chrom_Griffe"] = trimesh.util.concatenate(griffe)
    schild = []
    for zz, yy in ((-2.505, 0.30), (2.43, 0.66)):
        k = trimesh.creation.box(extents=[0.52, 0.11, 0.008])
        k.apply_translation([0, yy, zz])
        schild.append(k)
    out["Kennzeichen"] = trimesh.util.concatenate(schild)
    rohre = []
    for s in (-1, 1):
        r = trimesh.creation.annulus(r_min=0.035, r_max=0.045, height=0.08, sections=32)
        r.apply_scale([1.9, 1.0, 1.0])
        r.apply_translation([s * 0.55, 0.255, 2.47])
        rohre.append(r)
    out["Chrom_Endrohre"] = trimesh.util.concatenate(rohre)
    # Grill: Rhombenraster aus feinen Streben
    streben = []
    for i in range(-9, 10):
        for j in range(-3, 4):
            st = trimesh.creation.box(extents=[0.05, 0.016, 0.012])
            st.apply_transform(trimesh.transformations.rotation_matrix(math.radians(45), [0, 0, 1]))
            st.apply_translation([i * 0.042 + (j % 2) * 0.021, 0.52 + j * 0.03, -2.462])
            streben.append(st)
    out["Grill_Gitter"] = trimesh.util.concatenate(streben)
    return out


# ------------------------------------------------------------------ Innenraum
def innenraum():
    out = {}
    def rbox(x, y, z, c, h, r):
        q = np.stack([np.abs(x - c[0]) - h[0], np.abs(y - c[1]) - h[1], np.abs(z - c[2]) - h[2]])
        return np.linalg.norm(np.maximum(q, 0), axis=0) + np.minimum(np.max(q, axis=0), 0) - r

    def sitze(x, y, z):
        d = np.full(x.shape, 1.0, dtype=np.float32)
        for sx in (-0.39, 0.39):
            kissen = rbox(x, y, z, (sx, 0.43, 0.10), (0.20, 0.045, 0.21), 0.04)
            # Lehne leicht nach hinten geneigt
            zz = z - (y - 0.55) * 0.25
            lehne = rbox(x, y, zz, (sx, 0.78, 0.35), (0.20, 0.28, 0.05), 0.05)
            kopf = rbox(x, y, zz, (sx, 1.16, 0.37), (0.12, 0.08, 0.04), 0.03)
            d = np.minimum(d, smin(kissen, lehne, 0.05))
            d = np.minimum(d, kopf)
        bank = rbox(x, y, z, (0, 0.43, 1.02), (0.66, 0.05, 0.22), 0.05)
        zz = z - (y - 0.55) * 0.3
        bl = rbox(x, y, zz, (0, 0.76, 1.30), (0.66, 0.26, 0.06), 0.06)
        return np.minimum(d, smin(bank, bl, 0.06))
    s = flaeche(sitze, (-0.75, 0.3, -0.25), (0.75, 1.30, 1.50), 0.012 if not GROB else 0.025, "Sitze")
    out["Innen_Leder"] = vereinfache(s, 30000)

    def armatur(x, y, z):
        brett = rbox(x, y, z, (0, 0.86, -0.86), (0.72, 0.09, 0.14), 0.05)
        konsole = rbox(x, y, z, (0, 0.50, -0.25), (0.11, 0.13, 0.48), 0.03)
        return smin(brett, konsole, 0.08)
    a = flaeche(armatur, (-0.78, 0.3, -1.05), (0.78, 1.0, 0.30), 0.012 if not GROB else 0.025, "Armaturenbrett")
    out["Innen_Dunkel"] = vereinfache(a, 20000)
    # Bildschirme: Mitte und Fahrerinstrument
    dis = []
    for c_, e_ in (((0.0, 0.99, -0.80), (0.34, 0.14, 0.012)), ((-0.39, 0.98, -0.83), (0.30, 0.10, 0.012))):
        b = trimesh.creation.box(extents=e_)
        b.apply_transform(trimesh.transformations.rotation_matrix(math.radians(-20), [1, 0, 0]))
        b.apply_translation(c_)
        dis.append(b)
    out["Innen_Display"] = trimesh.util.concatenate(dis)
    # Zierleiste Aluminium quer ueber das Brett
    leiste = trimesh.creation.box(extents=[1.40, 0.012, 0.01])
    leiste.apply_translation([0, 0.86, -0.715])
    out["Innen_Alu"] = leiste
    # Lenkrad (links, Front -Z): Kranz, Nabe, drei Speichen
    kranz = trimesh.creation.torus(major_radius=0.185, minor_radius=0.017, major_sections=64, minor_sections=16)
    nabe = trimesh.creation.cylinder(radius=0.055, height=0.05, sections=32)
    speichen = []
    for w in (0, 120, 240):
        sp = trimesh.creation.box(extents=[0.15, 0.03, 0.018])
        sp.apply_translation([0.09, 0, 0])
        sp.apply_transform(trimesh.transformations.rotation_matrix(math.radians(w - 90), [0, 0, 1]))
        speichen.append(sp)
    rad = trimesh.util.concatenate([kranz, nabe] + speichen)
    rad.apply_transform(trimesh.transformations.rotation_matrix(math.radians(-62), [1, 0, 0]))
    rad.apply_translation([-0.39, 0.86, -0.58])
    saeule = trimesh.creation.cylinder(radius=0.03, segment=[[-0.39, 0.86, -0.58], [-0.39, 0.92, -0.75]], sections=16)
    out["Innen_Lenkrad"] = trimesh.util.concatenate([rad, saeule])
    return out


# ------------------------------------------------------------------ Rad (Achse X, Aussenseite +X, Mitte im Ursprung)
def rad():
    R, RF, B = M["rad_r"], M["felge_r"], M["rad_b"]
    out = {}
    # Reifen: Profilkontur um die Achse gedreht; Laufflaeche mit Laengsrillen und Querlamellen
    n_t = 360 if not GROB else 120
    prof = []
    for t in np.linspace(-1, 1, 81):
        xa = t * B * 0.5
        if abs(t) < 0.82:
            r = R
            for g in (-0.48, -0.16, 0.16, 0.48):
                if abs(t - g) < 0.045:
                    r = R - 0.008
        else:
            k = (abs(t) - 0.82) / 0.18
            r = R - 0.012 * k ** 2 - (R - RF - 0.012) * max(0.0, (k - 0.35) / 0.65) ** 1.4
            xa = math.copysign(B * 0.5 * (0.82 + 0.18 * min(1, k * 1.2)) + 0.012 * math.sin(math.pi * min(k, 1.0)), t)
        prof.append((xa, r, t))
    verts, faces = [], []
    for i in range(n_t):
        phi = 2 * math.pi * i / n_t
        for xa, r, t in prof:
            rr = r
            if abs(t) < 0.80 and rr > R - 0.001:
                # Querlamellen: versetzt je Rippe
                rippe = int((t + 1) * 4)
                if (i + rippe * 3) % 9 == 0:
                    rr -= 0.006
            verts.append((xa, rr * math.cos(phi), rr * math.sin(phi)))
    P = len(prof)
    for i in range(n_t):
        j = (i + 1) % n_t
        for k in range(P - 1):
            a, b, c, d = i * P + k, j * P + k, j * P + k + 1, i * P + k + 1
            faces += [(a, b, c), (a, c, d)]
    reifen = trimesh.Trimesh(np.array(verts), np.array(faces), process=True)
    # Lauflaeche muss nach aussen zeigen
    c = reifen.triangles_center
    radial = c.copy(); radial[:, 0] = 0
    if np.mean(np.sum(reifen.face_normals * radial, axis=1)) < 0:
        reifen.invert()
    out["Gummi"] = reifen

    # Felge: Doppelspeichen, gewoelbt, Felgenbett, Radmuttern
    def felge(x, y, z):
        r = np.sqrt(y ** 2 + z ** 2)
        phi = np.arctan2(z, y)
        bett = np.maximum.reduce([np.abs(r - (RF - 0.006)) - 0.006, np.abs(x + 0.002) - 0.113])
        horn = np.maximum.reduce([np.abs(r - RF) - 0.008, np.abs(np.abs(x + 0.002) - 0.113) - 0.008])
        xf = 0.104 - 0.03 * (r / RF) ** 2  # Schuessel, fast buendig mit der Reifenflanke
        d = np.minimum(bett, horn)
        k = 5
        for off in (-0.085, 0.085):
            a = np.mod(phi + off + math.pi / k, 2 * math.pi / k) - math.pi / k
            quer = np.abs(r * np.sin(a)) - (0.011 + 0.006 * (1 - r / RF))
            sp = np.maximum.reduce([quer, np.abs(x - xf) - 0.011, r - (RF - 0.004), 0.07 - r, -np.cos(a)])
            d = np.minimum(d, sp)
        nabe = np.maximum(r - 0.085, np.abs(x - (xf + 0.004)) - 0.014)
        d = smin(d, nabe, 0.01)
        for i in range(5):
            w = 2 * math.pi * i / 5 + math.pi / 5
            m_ = np.sqrt((y - 0.058 * math.cos(w)) ** 2 + (z - 0.058 * math.sin(w)) ** 2)
            d = np.minimum(d, np.maximum(m_ - 0.0105, np.abs(x - (xf + 0.02)) - 0.008))
        return d
    vox = 0.0035 if not GROB else 0.008
    f = flaeche(felge, (-0.13, -RF - 0.02, -RF - 0.02), (0.14, RF + 0.02, RF + 0.02), vox, "Felge")
    f = vereinfache(f, 40000 if not GROB else 8000)
    c = f.triangles_center
    rr = np.sqrt(c[:, 1] ** 2 + c[:, 2] ** 2)
    lab = np.where((rr < 0.07) & (c[:, 0] > 0.09), "Chrom_Muttern", "Felge")
    out.update(teile(f, lab))

    # Bremsscheibe gelocht, Bremssattel (dreht nicht mit, eigener Teil)
    def scheibe(x, y, z):
        r = np.sqrt(y ** 2 + z ** 2)
        phi = np.arctan2(z, y)
        d = np.maximum.reduce([r - 0.185, 0.085 - r, np.abs(x + 0.045) - 0.016])
        topf = np.maximum.reduce([r - 0.09, np.abs(x + 0.025) - 0.02])
        d = np.minimum(d, topf)
        for ring, n_ in ((0.125, 18), (0.155, 18)):
            a = np.mod(phi + (math.pi / n_ if ring > 0.14 else 0), 2 * math.pi / n_) - math.pi / n_
            loch = np.sqrt((r - ring) ** 2 + (r * a) ** 2) - 0.0045
            d = np.maximum(d, -loch)
        return d
    s = flaeche(scheibe, (-0.07, -0.19, -0.19), (0.0, 0.19, 0.19), 0.003 if not GROB else 0.008, "Bremsscheibe")
    out["Bremsscheibe"] = vereinfache(s, 14000)

    def sattel(x, y, z):
        r = np.sqrt(y ** 2 + z ** 2)
        phi = np.arctan2(y, z)  # 0 = nach hinten (+Z), Sattel oben hinten
        a = phi - math.radians(35)
        d = np.maximum.reduce([np.abs(r - 0.168) - 0.034, np.abs(a) * r - 0.11, np.abs(x + 0.045) - 0.042])
        d = np.maximum(d, -np.maximum.reduce([np.abs(r - 0.15) - 0.05, np.abs(x + 0.045) - 0.019]))
        return d - 0.006
    st = flaeche(sattel, (-0.10, -0.05, -0.05), (0.01, 0.215, 0.215), 0.003 if not GROB else 0.008, "Bremssattel")
    out["Bremssattel"] = vereinfache(st, 6000)
    return out


# ------------------------------------------------------------------ Ausgabe
def material_platzhalter(name):
    # Platzhalterfarben fuer Programme ohne die Godot-Zuordnung; Godot ersetzt alle nach Namen.
    farbe = {
        "Lack": (30, 40, 60), "Glas_Scheibe": (10, 12, 14), "Gummi": (20, 20, 20), "Felge": (180, 182, 186),
        "Bremssattel": (170, 20, 20), "Innen_Leder": (70, 45, 30), "Kennzeichen": (230, 230, 225),
    }.get(name.split("_LOD")[0], (120, 120, 120))
    return trimesh.visual.material.PBRMaterial(name=name, baseColorFactor=list(farbe) + [255], metallicFactor=0.0, roughnessFactor=0.6)


def szene_aus(teile_, wurzel):
    sc = trimesh.Scene()
    for knoten, (mesh, matrix) in teile_.items():
        mat_name = knoten.split("#")[-1]
        mesh = mesh.copy()
        mesh.visual = trimesh.visual.TextureVisuals(material=material_platzhalter(mat_name))
        sc.add_geometry(mesh, node_name=knoten.replace("/", "__"), geom_name=knoten.replace("/", "__"), transform=matrix)
    return sc


def main():
    os.makedirs(AUS, exist_ok=True)
    zaehl = {}
    print("Karosserie ...", flush=True)
    m, lab = karosserie()
    k_teile = teile(m, lab)
    k_teile.update(leuchten_innen(k_teile))
    k_teile.update(anbauteile())
    print("Innenraum ...", flush=True)
    k_teile.update(innenraum())
    print("Rad ...", flush=True)
    r_teile = rad()
    sattel = r_teile.pop("Bremssattel")

    I = np.eye(4)
    alles = {}
    for name, mesh in k_teile.items():
        alles[f"Karosserie#{name}"] = (mesh, I)
    # Raeder: rechts (+X) Aussenseite +X; links um Y gedreht
    for kurz, x, z in (("VL", -1, M["achse_v"]), ("VR", 1, M["achse_v"]), ("HL", -1, M["achse_h"]), ("HR", 1, M["achse_h"])):
        T = trimesh.transformations.translation_matrix([x * (M["spur"] / 2 - 0.0), RAD_Y, z])
        if x < 0:
            T = T @ trimesh.transformations.rotation_matrix(math.pi, [0, 1, 0])
        for name, mesh in r_teile.items():
            alles[f"Rad_{kurz}#{name}"] = (mesh, T)
        alles[f"Sattel_{kurz}#Bremssattel"] = (sattel, T)
    # LOD1/LOD2 der Karosserie-Hauptflaeche fuer Sichtweiten (Godot setzt visibility_range)
    for name in ("Lack",):
        base = k_teile[name]
        for stufe, ziel in ((1, 40000), (2, 9000)):
            alles[f"Karosserie#{name}_LOD{stufe}"] = (vereinfache(base, ziel), I)
    sc = szene_aus(alles, "Limousine_L1")
    pfad = os.path.join(AUS, "limousine_l1.glb")
    sc.export(pfad, include_normals=True)  # ohne NORMAL erzeugt der Godot-Import nach innen zeigende Normalen
    # Einzelrad fuer die Spiel-Schnittstelle (FahrzeugModell.rad: Achse X)
    rs = {f"Rad#{n}": (mm, I) for n, mm in r_teile.items()}
    rs["Sattel#Bremssattel"] = (sattel, I)
    szene_aus(rs, "Rad").export(os.path.join(AUS, "limousine_l1_rad.glb"), include_normals=True)
    for k, (mesh, _) in alles.items():
        zaehl[k] = int(len(mesh.faces))
    lod0 = sum(v for k, v in zaehl.items() if "_LOD" not in k)
    info = dict(_q, masse=M, dreiecke_lod0=lod0, dreiecke_je_teil=zaehl, datei=os.path.basename(pfad), groesse_mb=round(os.path.getsize(pfad) / 1e6, 2))
    json.dump(info, open(os.path.join(AUS, "limousine_l1.json"), "w"), indent=1, ensure_ascii=False)
    print(f"FERTIG {pfad} LOD0={lod0} Dreiecke, {info['groesse_mb']} MB", flush=True)


if __name__ == "__main__":
    main()
