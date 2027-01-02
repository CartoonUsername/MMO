#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""AP154 (V72, V73): baut Strassen und Haeuser der Region nach dem Grundriss einer echten Kleinstadt im Emsland.

Quelle: Overture Maps (Strassen und Gebaeudegrundrisse, Anteile aus OpenStreetMap, Lizenz ODbL 1.0; Eintrag in
daten/assets.json). Massstab und Untergrenzen stehen in weltkarte.json (seit AP174 alles 1:1). Im Spiel stehen
keine echten Namen. Von Hand gesetzte Strassen, Orte, Grundstuecke und Gewaesser bleiben; was sich damit
ueberschneidet, faellt weg.

    python3 tools/baue_werlte.py --holen ORDNER    # Ausschnitt laden (braucht pyarrow)
    python3 tools/baue_werlte.py ORDNER            # weltkarte.json und werlte_haeuser.json schreiben (braucht pyarrow)

Alle Masse der Umrechnung stehen in weltkarte.json unter "stadtnetz".
"""
import json
import math
import os
import struct
import sys
from pathlib import Path

DATEN = Path(__file__).resolve().parent.parent / "daten"
PFAD = DATEN / "weltkarte.json"
HAEUSER = DATEN / "werlte_haeuser.json"
ZELLE = 100.0
BREITE = {"primary": 9, "secondary": 9, "tertiary": 8, "unclassified": 6, "residential": 6, "living_street": 6}
HAUPT = ("primary", "secondary", "tertiary")
HALLEN = ("industrial", "commercial", "retail", "warehouse", "farm_auxiliary", "barn", "agricultural")
QUELLE = ("Overture Maps (Anteile (c) OpenStreetMap-Mitwirkende), ODbL 1.0; umgerechnet von tools/baue_werlte.py. "
          "Diese Daten stehen selbst unter ODbL.")


def holen(ordner: Path, spec: dict) -> None:
    import pyarrow.compute as pc
    import pyarrow.dataset as ds
    import pyarrow.fs as fs
    import pyarrow.parquet as pq

    kw = dict(anonymous=True, region="us-west-2")
    if os.environ.get("HTTPS_PROXY"):
        kw["proxy_options"] = os.environ["HTTPS_PROXY"]
        kw["tls_ca_file_path"] = os.environ.get("SSL_CERT_FILE", "/root/.ccr/ca-bundle.crt")
    s3 = fs.S3FileSystem(**kw)
    w, s, o, n = spec["ausschnitt_geo"]
    filt = ((pc.field("bbox", "xmin") < o) & (pc.field("bbox", "xmax") > w)
            & (pc.field("bbox", "ymin") < n) & (pc.field("bbox", "ymax") > s))
    basis = "overturemaps-us-west-2/release/%s/" % spec["ausgabe"]
    ordner.mkdir(parents=True, exist_ok=True)
    for thema, art, spalten in [("transportation", "segment", ["class", "subtype", "geometry"]),
                                ("buildings", "building", ["subtype", "class", "height", "num_floors", "geometry"])]:
        daten = ds.dataset(basis + "theme=%s/type=%s/" % (thema, art), filesystem=s3, format="parquet")
        t = daten.to_table(columns=spalten, filter=filt)
        pq.write_table(t, ordner / (art + ".parquet"))
        print(art, t.num_rows)


def lies(pfad: Path) -> list:
    import pyarrow.parquet as pq
    return pq.read_table(pfad).to_pylist()


def wkb_punkte(b: bytes) -> list:
    """Stuetzpunkte einer Linie oder des Aussenrings eines Polygons (bei MultiPolygon des ersten)."""
    e = "<" if b[0] == 1 else ">"
    art = struct.unpack_from(e + "I", b, 1)[0]
    if art == 6:
        return wkb_punkte(b[9:])
    pos = 5
    if art == 3:
        pos += 4
    n = struct.unpack_from(e + "I", b, pos)[0]
    z = struct.unpack_from(e + "%dd" % (2 * n), b, pos + 4)
    return [(z[2 * i], z[2 * i + 1]) for i in range(n)]


def abstand(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    l2 = dx * dx + dz * dz
    t = 0.0 if l2 == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / l2))
    q = (a[0] + t * dx, a[1] + t * dz)
    return math.dist(p, q), q


def schnitt(a, b, c, d):
    r = (b[0] - a[0], b[1] - a[1])
    s = (d[0] - c[0], d[1] - c[1])
    n = r[0] * s[1] - r[1] * s[0]
    if abs(n) < 1e-9:
        return None
    t = ((c[0] - a[0]) * s[1] - (c[1] - a[1]) * s[0]) / n
    u = ((c[0] - a[0]) * r[1] - (c[1] - a[1]) * r[0]) / n
    if 0.0 <= t <= 1.0 and 0.0 <= u <= 1.0:
        return t, (a[0] + t * r[0], a[1] + t * r[1])
    return None


class Raster:
    """Dinge in Rasterzellen, damit die Umkreissuche schnell bleibt."""

    def __init__(self):
        self.z = {}

    def neu(self, x0, z0, x1, z1, ding):
        for i in range(int(x0 // ZELLE), int(x1 // ZELLE) + 1):
            for j in range(int(z0 // ZELLE), int(z1 // ZELLE) + 1):
                self.z.setdefault((i, j), []).append(ding)

    def strecke(self, a, b, halb):
        self.neu(min(a[0], b[0]), min(a[1], b[1]), max(a[0], b[0]), max(a[1], b[1]), (a, b, halb))

    def um(self, p, r):
        for i in range(int((p[0] - r) // ZELLE), int((p[0] + r) // ZELLE) + 1):
            for j in range(int((p[1] - r) // ZELLE), int((p[1] + r) // ZELLE) + 1):
                yield from self.z.get((i, j), ())


class Umrechnung:
    def __init__(self, spec):
        self.lon0, self.lat0 = spec["bezug_geo"]
        self.kx, self.ky = 111320.0 * math.cos(math.radians(self.lat0)), 111132.0
        self.ziel = spec["bezug_spiel"]
        kern, f = float(spec["kern_radius_m"]), float(spec["aussen_massstab"])
        self.anker = []
        for lon, lat, radius in spec["orte_geo"]:
            c = self.lokal((lon, lat))
            d = math.hypot(*c)
            k = 1.0 if d <= kern else (kern + (d - kern) * f) / d
            self.anker.append((c, float(radius), (c[0] * (k - 1.0), c[1] * (k - 1.0))))

    def lokal(self, g):
        return ((g[0] - self.lon0) * self.kx, -(g[1] - self.lat0) * self.ky)

    def spiel(self, p):
        """Verschiebung je Ort starr, dazwischen gleitend nach Abstand gewichtet."""
        sw = sx = sz = 0.0
        for c, radius, t in self.anker:
            w = 1.0 / max(math.dist(p, c) - radius, 1.0) ** 3
            sw, sx, sz = sw + w, sx + w * t[0], sz + w * t[1]
        return (self.ziel[0] + p[0] + sx / sw, self.ziel[1] + p[1] + sz / sw)


class Gelaende:
    """Was schon da ist: von Hand gesetzte Strassen, Orte, Grundstuecke, Gewaesser, Weltrand."""

    def __init__(self, karte):
        self.karte = karte
        self.hand = Raster()
        strassen = {s["id"]: s for s in karte["strassen"]}
        for s in karte["strassen"]:
            for i in range(len(s["linie"]) - 1):
                self.hand.strecke(tuple(s["linie"][i]), tuple(s["linie"][i + 1]), s["breite"] * 0.5)
        self.kreise = []
        for o in karte["orte"]:
            if "im" not in o:
                art = karte["gebaeudearten"][o["gebaeude"]]
                self._kreis(strassen[o["strasse"]], o["t"], o["seite"], art["tiefe"],
                            max(art["breite"], art["tiefe"]) * 0.75 + 10.0)
        for e in karte.get("grundstuecke", {}).get("orte", []):
            self._kreis(strassen[e["strasse"]], e["t"], e["seite"], e["tiefe"],
                        math.hypot(e["breite"], e["tiefe"]) * 0.5 + 6.0)
        spec = karte["stadtnetz"]
        self.rechtecke = [tuple(r) for r in spec["freihalten"]]
        (self.x0, self.z0), (self.x1, self.z1) = karte["massstab"]["welt_min"], karte["massstab"]["welt_max"]

    def _kreis(self, s, t, seite, tiefe, radius):
        linie = s["linie"]
        laengen = [math.dist(linie[i], linie[i + 1]) for i in range(len(linie) - 1)]
        rest = t * sum(laengen)
        for i, l in enumerate(laengen):
            if rest <= l or i == len(laengen) - 1:
                a, b = linie[i], linie[i + 1]
                rx, rz = (b[0] - a[0]) / l, (b[1] - a[1]) / l
                ab = s["breite"] * 0.5 + 3.0 + tiefe * 0.5
                self.kreise.append(((a[0] + rx * rest - rz * seite * ab, a[1] + rz * rest + rx * seite * ab), radius))
                return
            rest -= l

    def belegt(self, p, rand=0.0):
        if not (self.x0 + 40 <= p[0] <= self.x1 - 40 and self.z0 + 40 <= p[1] <= self.z1 - 40):
            return True
        for m, r in self.kreise:
            if abs(p[0] - m[0]) < r + rand and math.dist(p, m) < r + rand:
                return True
        return any(x0 - rand <= p[0] <= x1 + rand and z0 - rand <= p[1] <= z1 + rand
                   for x0, z0, x1, z1 in self.rechtecke)

    def nass(self, p, rand):
        for w in self.karte["wasser"]:
            if "polygon" in w:
                poly, drin = w["polygon"], False
                for i in range(len(poly)):
                    (xi, zi), (xj, zj) = poly[i], poly[i - 1]
                    if (zi > p[1]) != (zj > p[1]) and p[0] < (xj - xi) * (p[1] - zi) / (zj - zi) + xi:
                        drin = not drin
                if drin or any(abstand(p, poly[i - 1], poly[i])[0] < rand for i in range(len(poly))):
                    return True
            else:
                l = w["linie"]
                if any(abstand(p, l[i], l[i + 1])[0] < w["breite"] * 0.5 + rand for i in range(len(l) - 1)):
                    return True
        return False

    def neben_hand(self, p, richtung, halb):
        """Laeuft hier schon eine von Hand gesetzte Strasse in derselben Richtung?"""
        for a, b, h in self.hand.um(p, 40.0):
            if abstand(p, a, b)[0] < h + halb + 10.0:
                diff = abs((math.atan2(b[1] - a[1], b[0] - a[0]) - richtung + math.pi / 2) % math.pi - math.pi / 2)
                if diff < math.radians(35):
                    return True
        return False

    def hand_nah(self, p, r):
        best = None
        for a, b, _ in self.hand.um(p, r):
            d, q = abstand(p, a, b)
            if d <= r and (best is None or d < best[0]):
                best = (d, q)
        return best


def rund(p):
    return (round(p[0], 1), round(p[1], 1))


def strassenstuecke(segmente, um, gel):
    """Liste (Punkte, Klasse, Bruecke): in Spielmassen, ohne Konflikte mit dem Vorhandenen."""
    aus = []
    for seg in segmente:
        klasse = seg["class"]
        if seg["subtype"] != "road" or klasse not in BREITE:
            continue
        halb = BREITE[klasse] * 0.5
        lok = [um.lokal(g) for g in wkb_punkte(seg["geometry"])]
        punkte = [um.spiel(lok[0])]
        for i in range(len(lok) - 1):
            a, b = lok[i], lok[i + 1]
            n = max(1, int(math.dist(a, b) // 10.0) + 1)
            punkte += [um.spiel((a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n)) for k in range(1, n + 1)]
        status = []  # 0 gut, 1 weg, 2 Wasser
        for i, p in enumerate(punkte):
            a, b = punkte[max(0, i - 1)], punkte[min(len(punkte) - 1, i + 1)]
            if gel.belegt(p, halb) or gel.neben_hand(p, math.atan2(b[1] - a[1], b[0] - a[0]), halb):
                status.append(1)
            else:
                status.append(2 if gel.nass(p, halb + 3.0) else 0)
        lauf = []
        i = 0
        while i < len(punkte):
            if status[i] == 0:
                lauf.append(rund(punkte[i]))
                i += 1
                continue
            j = i
            while j < len(punkte) and status[j] != 0:
                j += 1
            bruecke = (klasse in HAUPT and lauf and j < len(punkte) and all(s == 2 for s in status[i:j])
                       and math.dist(lauf[-1], punkte[j]) < 180.0)
            if len(lauf) > 1:
                aus.append((lauf, klasse, False))
            if bruecke:
                aus.append(([lauf[-1], rund(punkte[j])], klasse, True))
            lauf = []
            i = j
        if len(lauf) > 1:
            aus.append((lauf, klasse, False))
    return aus


def anschluesse(stuecke, gel):
    """Kreuzungen mit vorhandenen Strassen als Stuetzpunkt; nahe freie Enden dorthin verlaengern."""
    fest = set()
    aus = []
    for punkte, klasse, bruecke in stuecke:
        neu = [punkte[0]]
        for i in range(len(punkte) - 1):
            a, b = punkte[i], punkte[i + 1]
            stellen = []
            for c, d, _ in gel.hand.um(((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), math.dist(a, b)):
                s = schnitt(a, b, c, d)
                if s:
                    stellen.append((s[0], rund(s[1])))
            for _, q in sorted(set(stellen)):
                fest.add(q)
                if q != neu[-1]:
                    neu.append(q)
            if b != neu[-1]:
                neu.append(b)
        if not bruecke:
            for ende in (0, -1):
                treffer = gel.hand_nah(neu[ende], 28.0)
                if treffer and treffer[0] > 0.8 and not gel.nass(treffer[1], 2.0):
                    q = rund(treffer[1])
                    fest.add(q)
                    neu.insert(0, q) if ende == 0 else neu.append(q)
                elif treffer:
                    fest.add(neu[ende])
        if len(neu) > 1:
            aus.append((neu, klasse, bruecke))
    return aus, fest


def vereinfache(punkte, fest, tol=2.5):
    """Douglas-Peucker zwischen den festen Punkten (Enden, Knoten)."""
    def teil(a, b):
        if b <= a + 1:
            return [punkte[a]]
        weit, k = max((abstand(punkte[i], punkte[a], punkte[b])[0], i) for i in range(a + 1, b))
        if weit <= tol and math.dist(punkte[a], punkte[b]) < 90.0:
            return [punkte[a]]
        return teil(a, k) + teil(k, b)

    marken = [0] + [i for i in range(1, len(punkte) - 1) if punkte[i] in fest] + [len(punkte) - 1]
    aus = []
    for a, b in zip(marken, marken[1:]):
        aus += teil(a, b)
    return aus + [punkte[-1]]


def verbunden(stuecke, gel):
    """Nur Stuecke, die ueber gemeinsame Punkte am von Hand gesetzten Netz haengen."""
    an = {}
    for nr, (punkte, _, _) in enumerate(stuecke):
        for p in punkte:
            an.setdefault(p, []).append(nr)
    offen = [nr for nr, (punkte, _, _) in enumerate(stuecke) if any(gel.hand_nah(p, 0.8) for p in punkte)]
    drin = set(offen)
    while offen:
        for p in stuecke[offen.pop()][0]:
            for m in an[p]:
                if m not in drin:
                    drin.add(m)
                    offen.append(m)
    return [stuecke[i] for i in sorted(drin)]


def rechteck(ring):
    """Kleinstes umschliessendes Rechteck: (Mitte, Richtung, Laenge entlang, Laenge quer)."""
    pts = sorted(set(ring))
    if len(pts) < 3:
        return None

    def kette(folge):
        h = []
        for p in folge:
            while len(h) > 1 and ((h[-1][0] - h[-2][0]) * (p[1] - h[-2][1]) - (h[-1][1] - h[-2][1]) * (p[0] - h[-2][0])) <= 0:
                h.pop()
            h.append(p)
        return h[:-1]

    huelle = kette(pts) + kette(pts[::-1])
    best = None
    for i in range(len(huelle)):
        a, b = huelle[i - 1], huelle[i]
        l = math.dist(a, b)
        if l < 0.1:
            continue
        ux, uz = (b[0] - a[0]) / l, (b[1] - a[1]) / l
        u = [p[0] * ux + p[1] * uz for p in huelle]
        v = [-p[0] * uz + p[1] * ux for p in huelle]
        flaeche = (max(u) - min(u)) * (max(v) - min(v))
        if best is None or flaeche < best[0]:
            mu, mv = (max(u) + min(u)) / 2, (max(v) + min(v)) / 2
            best = (flaeche, (mu * ux - mv * uz, mu * uz + mv * ux), (ux, uz), max(u) - min(u), max(v) - min(v))
    return best[1:] if best else None


def _ueberstand(m, n, front, tiefe, strassen):
    """Groesste Ueberschneidung des Grundrisses mit einer Fahrbahn als (Weg x, Weg z), None = frei.
    Probepunkte wie im Spiel (welt_bauer.gd _ragt_auf_strasse)."""
    quer = (-n[1], n[0])
    nx, nz = max(1, math.ceil(front / 6.0)), max(1, math.ceil(tiefe / 6.0))
    schlimm = None
    for i in range(nx + 1):
        for j in range(nz + 1):
            s, t = front * (i / nx - 0.5) * 0.95, tiefe * (j / nz - 0.5) * 0.95
            p = (m[0] + quer[0] * s + n[0] * t, m[1] + quer[1] * s + n[1] * t)
            for a, b, h in strassen.um(p, 12.0):
                tief = h + 0.5 - abstand(p, a, b)[0]
                l = math.dist(a, b)
                if tief > 0.0 and l > 0.01 and (schlimm is None or tief > schlimm[0]):
                    # quer zur Strasse, auf die Seite, auf der die Hausmitte liegt
                    wx, wz = -(b[1] - a[1]) / l, (b[0] - a[0]) / l
                    if (m[0] - a[0]) * wx + (m[1] - a[1]) * wz < 0.0:
                        wx, wz = -wx, -wz
                    schlimm = (tief, wx, wz)
    return None if schlimm is None else (schlimm[1] * schlimm[0], schlimm[2] * schlimm[0])


def ruecken(m, n, front, tiefe, strassen, hoechstens):
    """Mitte, an der das Haus neben der Fahrbahn steht (hoechstens so weit verschoben), sonst None."""
    p = m
    for _ in range(8):
        w = _ueberstand(p, n, front, tiefe, strassen)
        if w is None:
            return p
        p = (p[0] + w[0], p[1] + w[1])
        if math.dist(p, m) > hoechstens:
            return None
    return None


def haeuser(gebaeude, um, gel, strassen, spec):
    """[x, z, front, tiefe, zur_x, zur_z, hoehe (0 = im Spiel wuerfeln), Art 0 Haus / 1 Halle / 2 Nebengebaeude]"""
    aus = []
    for g in gebaeude:
        lok = [um.lokal(p) for p in wkb_punkte(g["geometry"])]
        r = rechteck(lok)
        if not r:
            continue
        mitte, u, lu, lv = r
        flaeche = lu * lv
        if flaeche < spec["min_grundflaeche_m2"] or min(lu, lv) < spec["min_seite_m"]:
            continue
        m = um.spiel(mitte)
        halb = min(lu, lv) * 0.5
        if gel.belegt(m, halb) or gel.nass(m, max(lu, lv) * 0.6):
            continue
        nah = None
        for a, b, _h in strassen.um(m, 70.0):
            d, q = abstand(m, a, b)
            if d <= 70.0 and (nah is None or d < nah[0]):
                nah = (d, q, (b[0] - a[0], b[1] - a[1]))
        v = (-u[1], u[0])
        # Front = die Seite, die eher parallel zur naechsten Strasse liegt; ohne Strasse die lange Seite
        if nah:
            rx, rz = nah[2]
            quer = abs(u[0] * rx + u[1] * rz) >= abs(v[0] * rx + v[1] * rz)
        else:
            quer = lu >= lv
        front, tiefe, n = (lu, lv, v) if quer else (lv, lu, u)
        if nah and n[0] * (nah[1][0] - m[0]) + n[1] * (nah[1][1] - m[1]) < 0:
            n = (-n[0], -n[1])
        hoehe = g["height"] or (g["num_floors"] * 3.0 + 1.5 if g["num_floors"] else 0.0)
        halle = 1 if (g["subtype"] in HALLEN or g["class"] in HALLEN or flaeche > spec["halle_ab_m2"]) else 0
        if flaeche < spec["neben_bis_m2"] or min(lu, lv) < 5.0:
            halle = 2
        m = ruecken(m, n, front, tiefe, strassen, spec["ruecken_max_m"])
        if m is None or gel.belegt(m, halb) or gel.nass(m, max(lu, lv) * 0.6):
            continue
        aus.append([round(m[0], 1), round(m[1], 1), round(front, 1), round(tiefe, 1), round(n[0], 2), round(n[1], 2),
                    round(hoehe, 1), halle])
    aus.sort()
    return aus


def ortschaft(punkte, dichte):
    """Bebaut? An mindestens der Haelfte der Proben stehen zwei Haeuser im Umkreis von 55 m."""
    proben = []
    for i in range(len(punkte) - 1):
        a, b = punkte[i], punkte[i + 1]
        n = max(1, int(math.dist(a, b) // 25.0) + 1)
        proben += [(a[0] + (b[0] - a[0]) * (k + 0.5) / n, a[1] + (b[1] - a[1]) * (k + 0.5) / n) for k in range(n)]
    voll = sum(1 for p in proben if sum(1 for q in dichte.um(p, 55.0) if math.dist(p, q) < 55.0) >= 2)
    return voll * 2 >= len(proben)


def ketten(stuecke):
    """Gleichartige Stuecke, die sich allein an einem Punkt treffen, werden ein Linienzug."""
    grad = {}
    for punkte, _ in stuecke:
        for p in (punkte[0], punkte[-1]):
            grad[p] = grad.get(p, 0) + 1
    enden = {}
    for nr, (punkte, art) in enumerate(stuecke):
        enden.setdefault((punkte[0], art), []).append(nr)
        enden.setdefault((punkte[-1], art), []).append(nr)
    fertig, aus = set(), []
    for nr, (punkte, art) in enumerate(stuecke):
        if nr in fertig:
            continue
        fertig.add(nr)
        zug = list(punkte)
        for _ in (0, 1):
            while grad.get(zug[-1]) == 2 and not art[1]:
                weiter = [m for m in enden[(zug[-1], art)] if m not in fertig]
                if not weiter:
                    break
                fertig.add(weiter[0])
                p = stuecke[weiter[0]][0]
                zug += (p if p[0] == zug[-1] else p[::-1])[1:]
            zug.reverse()
        aus.append((zug, art))
    return aus


def baue(karte, ordner: Path):
    spec = karte["stadtnetz"]
    karte["strassen"] = [s for s in karte["strassen"] if not s.get("netz")]
    um, gel = Umrechnung(spec), Gelaende(karte)
    stuecke, fest = anschluesse(strassenstuecke(lies(ordner / "segment.parquet"), um, gel), gel)
    zahl = {}
    for punkte, _, _ in stuecke:
        for p in set(punkte):
            zahl[p] = zahl.get(p, 0) + 1
    fest |= {p for p, n in zahl.items() if n > 1}
    stuecke = [(vereinfache(p, fest), k, b) for p, k, b in stuecke
               if b or sum(math.dist(p[i], p[i + 1]) for i in range(len(p) - 1)) >= 4.0]
    stuecke = verbunden(stuecke, gel)
    strassen = Raster()
    for s in karte["strassen"]:
        for i in range(len(s["linie"]) - 1):
            strassen.strecke(tuple(s["linie"][i]), tuple(s["linie"][i + 1]), s["breite"] * 0.5)
    for punkte, klasse, _ in stuecke:
        for i in range(len(punkte) - 1):
            strassen.strecke(punkte[i], punkte[i + 1], BREITE[klasse] * 0.5)
    hs = haeuser(lies(ordner / "building.parquet"), um, gel, strassen, spec)
    dichte = Raster()
    for h in hs:
        if h[7] != 2:  # Schuppen und Garagen machen aus einer Landstrasse keine Ortschaft
            dichte.neu(h[0], h[1], h[0], h[1], (h[0], h[1]))
    mit_art = [(p, (k, b, ortschaft(p, dichte))) for p, k, b in stuecke]
    neu = []
    for punkte, (klasse, bruecke, ort) in ketten(mit_art):
        e = {"id": "verbindung_netz_%04d" % (len(neu) + 1), "breite": BREITE[klasse], "netz": True}
        if bruecke:
            e["bruecke"] = True
        if not ort:
            e["land"] = True
            if klasse in HAUPT:
                e["belag"] = "landstrasse"
        e["linie"] = [[p[0], p[1]] for p in punkte]
        neu.append(e)
    return neu, hs


def schreibe(text, neu):
    """Ersetzt nur die erzeugten Zeilen im Strassenblock, der Rest der Datei bleibt wie er ist."""
    zeilen = [z for z in text.split("\n") if '"netz": true' not in z]
    start = next(i for i, z in enumerate(zeilen) if z.strip().startswith('"strassen": ['))
    einzug = zeilen[start][:len(zeilen[start]) - len(zeilen[start].lstrip())]
    ende = next(i for i in range(start + 1, len(zeilen)) if zeilen[i].startswith(einzug + "]"))
    zeilen[ende - 1] = zeilen[ende - 1].rstrip().rstrip(",") + ("," if neu else "")
    block = [einzug * 2 + json.dumps(e, ensure_ascii=False) for e in neu]
    zeilen[ende:ende] = [z + ("," if i < len(block) - 1 else "") for i, z in enumerate(block)]
    return "\n".join(zeilen)


def main():
    text = PFAD.read_text(encoding="utf-8")
    karte = json.loads(text)
    args = sys.argv[1:]
    if args[:1] == ["--holen"]:
        holen(Path(args[1]), karte["stadtnetz"])
        return
    if len(args) != 1:
        sys.exit(__doc__)
    neu, hs = baue(karte, Path(args[0]))
    aus = schreibe(text, neu)
    json.loads(aus)
    PFAD.write_text(aus, encoding="utf-8")
    zeilen = ",\n".join("  " + json.dumps(h, separators=(",", ":")) for h in hs)
    HAEUSER.write_text('{\n "_quelle": %s,\n "felder": "x, z, front, tiefe, zur_x, zur_z, hoehe, halle",\n "haeuser": [\n%s\n ]\n}\n'
                       % (json.dumps(QUELLE, ensure_ascii=False), zeilen), encoding="utf-8")
    km = sum(math.dist(s["linie"][i], s["linie"][i + 1]) for s in neu for i in range(len(s["linie"]) - 1)) / 1000
    print("GESCHRIEBEN: %d Strassen, %.1f km, %d Gebaeude (davon %d Hallen, %d Nebengebaeude)"
          % (len(neu), km, len(hs), sum(h[7] == 1 for h in hs), sum(h[7] == 2 for h in hs)))


if __name__ == "__main__":
    main()
