# -*- coding: utf-8 -*-
"""Kanon-Bibliothek fuer das Spiel "Autohaus" (Arbeitstitel).

Laedt daten/kanon.json und die Ergaenzungen aus daten/kanon_vorschlaege/*.json, stellt die IDs bereit und
prueft Trigger-Bedingungen sowie den Kanon selbst.

Status: Vorschlag (Claude), Platzhalter. Nur Standardbibliothek (Python 3.13).

Benutzung:
    from kanon_lib import lade_kanon, pruefe_trigger, pruefe_kanon
    k = lade_kanon()
    fehler = pruefe_trigger({"form": "ereignis", "ereignis": "fahrzeug_verkauft", "anzahl": 10}, k)
"""

from __future__ import annotations

import json
import os
import re

__all__ = [
    "KanonFehler", "lade_kanon", "ereignis_ids", "statistik_ids", "person_ids", "ort_ids",
    "ereignis", "statistik", "pruefe_trigger", "lokalisiert_ok", "pruefe_kanon",
    "KANON_DATEI", "VORSCHLAGS_ORDNER", "ZUSAMMENFUEHRBARE_SCHLUESSEL", "TRIGGER_FORMEN", "MINDESTMENGEN",
]

KANON_DATEI = os.path.join("daten", "kanon.json")
VORSCHLAGS_ORDNER = os.path.join("daten", "kanon_vorschlaege")

# Schluessel, die Vorschlagsdateien ergaenzen duerfen: Listen von Objekten mit eigener ID.
ZUSAMMENFUEHRBARE_SCHLUESSEL = (
    "ereignisse", "statistiken", "personen", "orte", "kundentypen", "verkaeufertypen", "mitarbeiterrollen",
    "marken", "segmente", "antriebe", "bauteile", "pruefstufen", "karosserieformen", "ausstattungsgruppen",
    "altersklassen", "einkaufsquellen", "verkaufskanaele", "preislabels", "reparatur_qualitaetsstufen",
    "haendlerraenge", "zertifikate", "reputationsachsen", "erholungszustaende", "meisterschaftsbereiche",
    "albumachsen", "haertegrade", "ereignisbereiche", "datentypen", "statistik_einheiten", "statistik_arten",
    "schnittstellen", "zustandsstufen",
)

# Triggerschema: Form -> (Pflichtschluessel, erlaubte Zusatzschluessel)
TRIGGER_FORMEN = {
    "ereignis": (("ereignis",), ("anzahl", "filter")),
    "statistik": (("statistik",), ("min", "max")),
    "und": (("bedingungen",), ()),
    "oder": (("bedingungen",), ()),
    "folge": (("bedingungen",), ()),
    "zeitfenster": (("bedingung",), ("tage", "markttage")),
    "nicht": (("bedingung",), ()),
}

# Mindest- und Hoechstmengen aus der Kanon-Aufgabe (None = keine Grenze).
MINDESTMENGEN = {
    "ereignisse": (140, None),
    "statistiken": (90, None),
    "personen": (14, 18),
    "marken": (8, 10),     # AP115 (V30): zwei Marken fuer die Spitze, nur mit Schalter fahrzeugvielfalt
    "segmente": (9, 15),   # AP115 (V30): bis zum Hypercar, nur mit Schalter fahrzeugvielfalt
    "antriebe": (3, None),
    "bauteile": (9, 9),
    "zustandsstufen": (5, 5),
    "kundentypen": (12, None),
    "verkaeufertypen": (8, None),
    "mitarbeiterrollen": (6, None),
    "orte": (5, None),
    "schnittstellen": (5, None),
}

ID_MUSTER = re.compile(r"^[a-z][a-z0-9_]{0,47}$")
STATISTIK_ARTEN_STANDARD = ("zaehler", "summe", "maximum", "serie", "verhaeltnis")


class KanonFehler(Exception):
    """Der Kanon oder eine Vorschlagsdatei ist unbrauchbar (fehlende Datei, doppelte ID, falscher Aufbau)."""


# --------------------------------------------------------------------------- laden

def _basis(basis: str | None = None) -> str:
    """Projektordner Autohaus/ bestimmen: Angabe, Umgebungsvariable oder Ordner ueber dieser Datei."""
    if basis:
        return os.path.abspath(basis)
    aus_umgebung = os.environ.get("AUTOHAUS_BASIS")
    if aus_umgebung:
        return os.path.abspath(aus_umgebung)
    return os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def _lies_json(pfad: str) -> dict:
    try:
        with open(pfad, "r", encoding="utf-8") as f:
            daten = json.load(f)
    except FileNotFoundError as e:
        raise KanonFehler(f"Datei fehlt: {pfad}") from e
    except json.JSONDecodeError as e:
        raise KanonFehler(f"Kein gueltiges JSON: {pfad} ({e})") from e
    if not isinstance(daten, dict):
        raise KanonFehler(f"Oberste Ebene muss ein Objekt sein: {pfad}")
    return daten


def lade_kanon(basis: str | None = None) -> dict:
    """Kanon laden und alle Vorschlagsdateien hineinmischen.

    Vorschlagsdateien duerfen nur Listen mit IDs ergaenzen (siehe ZUSAMMENFUEHRBARE_SCHLUESSEL).
    Doppelte IDs sind ein Fehler und werfen KanonFehler.
    Jeder ergaenzte Eintrag bekommt das Feld "_herkunft" mit dem Dateinamen.
    """
    wurzel = _basis(basis)
    kanon = _lies_json(os.path.join(wurzel, KANON_DATEI))
    kanon["_basis"] = wurzel
    kanon["_vorschlagsdateien"] = []

    ordner = os.path.join(wurzel, VORSCHLAGS_ORDNER)
    if not os.path.isdir(ordner):
        return kanon

    for name in sorted(os.listdir(ordner)):
        if not name.endswith(".json"):
            continue
        pfad = os.path.join(ordner, name)
        zusatz = _lies_json(pfad)
        kanon["_vorschlagsdateien"].append(name)
        for schluessel, wert in zusatz.items():
            if schluessel.startswith("_") or schluessel in ("version", "regelversion", "stand", "kapitel"):
                continue
            if schluessel not in ZUSAMMENFUEHRBARE_SCHLUESSEL:
                raise KanonFehler(
                    f"{name}: Schluessel '{schluessel}' darf nicht ergaenzt werden. Erlaubt sind nur: "
                    + ", ".join(ZUSAMMENFUEHRBARE_SCHLUESSEL)
                )
            if not isinstance(wert, list):
                raise KanonFehler(f"{name}: '{schluessel}' muss eine Liste sein, ist aber {type(wert).__name__}.")
            ziel = kanon.setdefault(schluessel, [])
            if not isinstance(ziel, list):
                raise KanonFehler(f"kanon.json: '{schluessel}' ist keine Liste und kann nicht ergaenzt werden.")
            vorhanden = {e.get("id") for e in ziel if isinstance(e, dict)}
            for eintrag in wert:
                if not isinstance(eintrag, dict) or "id" not in eintrag:
                    raise KanonFehler(f"{name}: Eintrag in '{schluessel}' ohne Feld 'id'.")
                eid = eintrag["id"]
                if eid in vorhanden:
                    raise KanonFehler(
                        f"{name}: doppelte ID '{eid}' in '{schluessel}'. IDs sind einmalig und werden nie "
                        f"wiederverwendet (siehe id_konventionen.stabilitaet)."
                    )
                vorhanden.add(eid)
                eintrag = dict(eintrag)
                eintrag["_herkunft"] = name
                ziel.append(eintrag)
    return kanon


# ------------------------------------------------------------------------ zugriffe

def _liste(kanon: dict, schluessel: str) -> list:
    wert = kanon.get(schluessel, [])
    return wert if isinstance(wert, list) else []


def _ids(kanon: dict, schluessel: str) -> list[str]:
    return sorted(e["id"] for e in _liste(kanon, schluessel) if isinstance(e, dict) and "id" in e)


def ereignis_ids(kanon: dict) -> list[str]:
    """Alle Ereignis-IDs, sortiert."""
    return _ids(kanon, "ereignisse")


def statistik_ids(kanon: dict) -> list[str]:
    """Alle Statistik-IDs, sortiert."""
    return _ids(kanon, "statistiken")


def person_ids(kanon: dict) -> list[str]:
    """Alle Personen-IDs, sortiert."""
    return _ids(kanon, "personen")


def ort_ids(kanon: dict) -> list[str]:
    """Alle Orts-IDs, sortiert."""
    return _ids(kanon, "orte")


def ereignis(kanon: dict, eid: str) -> dict | None:
    """Einen Ereignisdatensatz holen (oder None)."""
    for e in _liste(kanon, "ereignisse"):
        if isinstance(e, dict) and e.get("id") == eid:
            return e
    return None


def statistik(kanon: dict, sid: str) -> dict | None:
    """Einen Statistikdatensatz holen (oder None)."""
    for s in _liste(kanon, "statistiken"):
        if isinstance(s, dict) and s.get("id") == sid:
            return s
    return None


# -------------------------------------------------------------------- trigger

def pruefe_trigger(trigger, kanon: dict, pfad: str = "trigger") -> list[str]:
    """Eine Trigger-Bedingung rekursiv gegen das Schema und den Kanon pruefen.

    Rueckgabe: Liste von Fehlertexten (leer = in Ordnung).
    """
    fehler: list[str] = []
    if not isinstance(trigger, dict):
        return [f"{pfad}: Bedingung muss ein Objekt sein, ist {type(trigger).__name__}."]

    form = trigger.get("form")
    if form is None:
        return [f"{pfad}: Feld 'form' fehlt. Erlaubt: " + ", ".join(sorted(TRIGGER_FORMEN)) + "."]
    if form not in TRIGGER_FORMEN:
        return [f"{pfad}: unbekannte Form '{form}'. Erlaubt: " + ", ".join(sorted(TRIGGER_FORMEN)) + "."]

    pflicht, zusatz = TRIGGER_FORMEN[form]
    erlaubt = {"form", *pflicht, *zusatz}
    for schluessel in trigger:
        if schluessel not in erlaubt:
            fehler.append(f"{pfad}: Feld '{schluessel}' ist bei Form '{form}' nicht erlaubt. "
                          f"Erlaubt: {', '.join(sorted(erlaubt))}.")
    for schluessel in pflicht:
        if schluessel not in trigger:
            fehler.append(f"{pfad}: Pflichtfeld '{schluessel}' fehlt bei Form '{form}'.")

    if form == "ereignis":
        eid = trigger.get("ereignis")
        datensatz = ereignis(kanon, eid) if isinstance(eid, str) else None
        if not isinstance(eid, str):
            fehler.append(f"{pfad}.ereignis: muss eine Ereignis-ID als Text sein.")
        elif datensatz is None:
            fehler.append(f"{pfad}.ereignis: '{eid}' steht nicht im Kanon.")
        if "anzahl" in trigger:
            anzahl = trigger["anzahl"]
            if isinstance(anzahl, bool) or not isinstance(anzahl, int) or anzahl < 1:
                fehler.append(f"{pfad}.anzahl: muss eine ganze Zahl ab 1 sein, ist {anzahl!r}.")
        if "filter" in trigger:
            filt = trigger["filter"]
            if not isinstance(filt, dict) or not filt:
                fehler.append(f"{pfad}.filter: muss ein nicht leeres Objekt Parameter zu Wert sein.")
            elif datensatz is not None:
                parameter = datensatz.get("parameter", {})
                for schluessel in filt:
                    if schluessel not in parameter:
                        fehler.append(
                            f"{pfad}.filter: '{schluessel}' ist kein Parameter von '{eid}'. "
                            f"Moeglich: {', '.join(sorted(parameter)) or 'keine'}."
                        )

    elif form == "statistik":
        sid = trigger.get("statistik")
        if not isinstance(sid, str):
            fehler.append(f"{pfad}.statistik: muss eine Statistik-ID als Text sein.")
        elif statistik(kanon, sid) is None:
            fehler.append(f"{pfad}.statistik: '{sid}' steht nicht im Kanon.")
        if "min" not in trigger and "max" not in trigger:
            fehler.append(f"{pfad}: Form 'statistik' braucht mindestens 'min' oder 'max'.")
        for grenze in ("min", "max"):
            if grenze in trigger:
                wert = trigger[grenze]
                if isinstance(wert, bool) or not isinstance(wert, (int, float)):
                    fehler.append(f"{pfad}.{grenze}: muss eine Zahl sein, ist {wert!r}.")
        if (isinstance(trigger.get("min"), (int, float)) and not isinstance(trigger.get("min"), bool)
                and isinstance(trigger.get("max"), (int, float)) and not isinstance(trigger.get("max"), bool)
                and trigger["min"] > trigger["max"]):
            fehler.append(f"{pfad}: 'min' ist groesser als 'max' – der Korridor ist leer.")

    elif form in ("und", "oder", "folge"):
        bedingungen = trigger.get("bedingungen")
        if not isinstance(bedingungen, list):
            fehler.append(f"{pfad}.bedingungen: muss eine Liste sein.")
        elif len(bedingungen) < 2:
            fehler.append(f"{pfad}.bedingungen: Form '{form}' braucht mindestens zwei Unterbedingungen.")
        else:
            for i, unter in enumerate(bedingungen):
                fehler.extend(pruefe_trigger(unter, kanon, f"{pfad}.bedingungen[{i}]"))

    elif form == "zeitfenster":
        hat_tage = "tage" in trigger
        hat_markttage = "markttage" in trigger
        if hat_tage == hat_markttage:
            fehler.append(f"{pfad}: genau eines von 'tage' und 'markttage' setzen (kein Echtzeitfenster).")
        for schluessel in ("tage", "markttage"):
            if schluessel in trigger:
                wert = trigger[schluessel]
                if isinstance(wert, bool) or not isinstance(wert, int) or wert < 1:
                    fehler.append(f"{pfad}.{schluessel}: muss eine ganze Zahl ab 1 sein, ist {wert!r}.")
        if "bedingung" in trigger:
            fehler.extend(pruefe_trigger(trigger["bedingung"], kanon, f"{pfad}.bedingung"))

    elif form == "nicht":
        if "bedingung" in trigger:
            fehler.extend(pruefe_trigger(trigger["bedingung"], kanon, f"{pfad}.bedingung"))

    return fehler


# --------------------------------------------------------------- lokalisierung

def lokalisiert_ok(obj) -> bool:
    """Pruefen, ob ein Objekt in Deutsch und Englisch vollstaendig vorliegt.

    Akzeptiert zwei Schreibweisen:
      1. {"de": "...", "en": "..."} – beide nicht leer.
      2. Felderpaare mit Endung _de und _en, zum Beispiel {"name_de": "...", "name_en": "..."}.
         Zu jedem _de-Feld muss ein nicht leeres _en-Feld gehoeren und umgekehrt.
    Ein Objekt ohne jede Sprachangabe gilt als nicht lokalisiert (False).
    """
    if not isinstance(obj, dict):
        return False

    def gefuellt(wert) -> bool:
        return isinstance(wert, str) and wert.strip() != ""

    if "de" in obj or "en" in obj:
        if not (gefuellt(obj.get("de")) and gefuellt(obj.get("en"))):
            return False
    paare = {s[:-3] for s in obj if isinstance(s, str) and (s.endswith("_de") or s.endswith("_en"))}
    for basisname in paare:
        if not (gefuellt(obj.get(basisname + "_de")) and gefuellt(obj.get(basisname + "_en"))):
            return False
    if not paare and "de" not in obj and "en" not in obj:
        return False
    return True


# ------------------------------------------------------------------ kanonpruefung

def _pruefe_ids(kanon: dict, fehler: list[str]) -> None:
    for schluessel in ZUSAMMENFUEHRBARE_SCHLUESSEL:
        gesehen: dict[str, int] = {}
        for i, eintrag in enumerate(_liste(kanon, schluessel)):
            if not isinstance(eintrag, dict):
                fehler.append(f"{schluessel}[{i}]: Eintrag ist kein Objekt.")
                continue
            # Schnittstellen werden ueber 'name' gefuehrt (Funktionsname mit Klammern waere keine ID),
            # alles andere ueber 'id'.
            feld = "name" if schluessel == "schnittstellen" else "id"
            eid = eintrag.get(feld)
            if not isinstance(eid, str):
                fehler.append(f"{schluessel}[{i}]: Feld '{feld}' fehlt oder ist kein Text.")
                continue
            if not ID_MUSTER.match(eid):
                fehler.append(
                    f"{schluessel}: ID '{eid}' verstoesst gegen die Konvention "
                    f"(nur a-z, 0-9, Unterstrich, Beginn mit Buchstabe, max. 48 Zeichen, keine Umlaute)."
                )
            if eid in gesehen:
                fehler.append(f"{schluessel}: doppelte ID '{eid}' (Positionen {gesehen[eid]} und {i}).")
            else:
                gesehen[eid] = i


def _pruefe_mengen(kanon: dict, fehler: list[str]) -> None:
    for schluessel, (unten, oben) in MINDESTMENGEN.items():
        anzahl = len(_liste(kanon, schluessel))
        if unten is not None and anzahl < unten:
            fehler.append(f"{schluessel}: {anzahl} Eintraege, verlangt sind mindestens {unten}.")
        if oben is not None and anzahl > oben:
            fehler.append(f"{schluessel}: {anzahl} Eintraege, erlaubt sind hoechstens {oben}.")


def _pruefe_ereignisse(kanon: dict, fehler: list[str]) -> None:
    bereiche = {b.get("id") for b in _liste(kanon, "ereignisbereiche") if isinstance(b, dict)}
    typen = {t.get("id") for t in _liste(kanon, "datentypen") if isinstance(t, dict)}
    for e in _liste(kanon, "ereignisse"):
        if not isinstance(e, dict):
            continue
        eid = e.get("id", "?")
        if not isinstance(e.get("beschreibung"), str) or not e.get("beschreibung", "").strip():
            fehler.append(f"ereignis '{eid}': Beschreibung fehlt.")
        if bereiche and e.get("bereich") not in bereiche:
            fehler.append(f"ereignis '{eid}': Bereich '{e.get('bereich')}' ist kein bekannter Ereignisbereich.")
        parameter = e.get("parameter")
        if not isinstance(parameter, dict):
            fehler.append(f"ereignis '{eid}': 'parameter' muss ein Objekt Name zu Typ sein.")
            continue
        for name, typ in parameter.items():
            if not ID_MUSTER.match(name):
                fehler.append(f"ereignis '{eid}': Parametername '{name}' verstoesst gegen die ID-Konvention.")
            if typen and typ not in typen:
                fehler.append(f"ereignis '{eid}': Parameter '{name}' hat unbekannten Typ '{typ}'.")


def _pruefe_statistiken(kanon: dict, fehler: list[str]) -> None:
    bekannte_ereignisse = set(ereignis_ids(kanon))
    einheiten = {x.get("id") for x in _liste(kanon, "statistik_einheiten") if isinstance(x, dict)}
    arten = {x.get("id") for x in _liste(kanon, "statistik_arten") if isinstance(x, dict)} or set(
        STATISTIK_ARTEN_STANDARD)
    bereiche = {b.get("id") for b in _liste(kanon, "ereignisbereiche") if isinstance(b, dict)}
    for s in _liste(kanon, "statistiken"):
        if not isinstance(s, dict):
            continue
        sid = s.get("id", "?")
        if not isinstance(s.get("beschreibung"), str) or not s.get("beschreibung", "").strip():
            fehler.append(f"statistik '{sid}': Beschreibung fehlt.")
        if s.get("art") not in arten:
            fehler.append(f"statistik '{sid}': Art '{s.get('art')}' ist nicht erlaubt "
                          f"({', '.join(sorted(arten))}).")
        if einheiten and s.get("einheit") not in einheiten:
            fehler.append(f"statistik '{sid}': Einheit '{s.get('einheit')}' ist unbekannt.")
        if "bereich" in s and bereiche and s["bereich"] not in bereiche:
            fehler.append(f"statistik '{sid}': Bereich '{s['bereich']}' ist kein bekannter Ereignisbereich.")
        aus = s.get("aus_ereignissen")
        if not isinstance(aus, list) or not aus:
            fehler.append(f"statistik '{sid}': 'aus_ereignissen' muss eine nicht leere Liste sein – ohne "
                          f"Ereignisse ist die Statistik nicht pruefbar.")
            continue
        for eid in aus:
            if eid not in bekannte_ereignisse:
                fehler.append(f"statistik '{sid}': Ereignis '{eid}' steht nicht im Kanon.")
        for eid in aus:
            datensatz = ereignis(kanon, eid)
            if datensatz is None:
                continue
            parameter = datensatz.get("parameter", {})
            if isinstance(s.get("filter"), dict):
                for name in s["filter"]:
                    if name not in parameter:
                        fehler.append(f"statistik '{sid}': Filter '{name}' ist kein Parameter von '{eid}'.")
            if isinstance(s.get("bezug"), str) and s["bezug"] not in parameter:
                fehler.append(f"statistik '{sid}': Bezug '{s['bezug']}' ist kein Parameter von '{eid}'.")


def _pruefe_verweise(kanon: dict, fehler: list[str]) -> None:
    personen = set(person_ids(kanon))
    orte = set(ort_ids(kanon))
    regionen = {r.get("id") for r in (kanon.get("welt", {}).get("regionen") or []) if isinstance(r, dict)}
    stadt = kanon.get("welt", {}).get("stadt", {})
    nachbar = stadt.get("nachbarstadt", {}).get("id") if isinstance(stadt, dict) else None
    if nachbar:
        regionen.add(nachbar)
    segmente = {s.get("id") for s in _liste(kanon, "segmente") if isinstance(s, dict)}
    bauteile = {b.get("id") for b in _liste(kanon, "bauteile") if isinstance(b, dict)}
    stufen = {p.get("id") for p in _liste(kanon, "pruefstufen") if isinstance(p, dict)}

    for o in _liste(kanon, "orte"):
        if not isinstance(o, dict):
            continue
        if regionen and o.get("region") not in regionen:
            fehler.append(f"ort '{o.get('id')}': Region '{o.get('region')}' ist unbekannt.")
        for p in o.get("personen", []) or []:
            if p not in personen:
                fehler.append(f"ort '{o.get('id')}': Person '{p}' ist unbekannt.")

    for m in _liste(kanon, "marken"):
        if not isinstance(m, dict):
            continue
        for seg in m.get("segmente", []) or []:
            if segmente and seg not in segmente:
                fehler.append(f"marke '{m.get('id')}': Segment '{seg}' ist unbekannt.")

    for b in _liste(kanon, "bauteile"):
        if isinstance(b, dict) and stufen and b.get("pruefbar_ab_stufe") not in stufen:
            fehler.append(f"bauteil '{b.get('id')}': Pruefstufe '{b.get('pruefbar_ab_stufe')}' ist unbekannt.")

    for p in _liste(kanon, "pruefstufen"):
        if not isinstance(p, dict):
            continue
        for teil in p.get("deckt_bauteile", []) or []:
            if bauteile and teil not in bauteile:
                fehler.append(f"pruefstufe '{p.get('id')}': Bauteil '{teil}' ist unbekannt.")

    for p in _liste(kanon, "personen"):
        if isinstance(p, dict) and p.get("bereich") not in ("geschaeft", "privat", "beides"):
            fehler.append(f"person '{p.get('id')}': bereich muss geschaeft, privat oder beides sein, "
                          f"ist '{p.get('bereich')}'.")

    rivale = kanon.get("welt", {}).get("rivale", {})
    if isinstance(rivale, dict) and rivale.get("figur") and rivale["figur"] not in personen:
        fehler.append(f"welt.rivale.figur: Person '{rivale['figur']}' ist unbekannt.")

    for r in _liste(kanon, "mitarbeiterrollen"):
        if not isinstance(r, dict):
            continue
        for eid in r.get("historie_quelle", []) or []:
            if eid not in set(ereignis_ids(kanon)):
                fehler.append(f"mitarbeiterrolle '{r.get('id')}': Ereignis '{eid}' steht nicht im Kanon.")


def _pruefe_segmente(kanon: dict, fehler: list[str]) -> None:
    for s in _liste(kanon, "segmente"):
        if not isinstance(s, dict):
            continue
        sid = s.get("id", "?")
        if not lokalisiert_ok(s):
            fehler.append(f"segment '{sid}': name_de und name_en muessen beide gefuellt sein.")
        anker = s.get("neupreis_anker_eur")
        if isinstance(anker, bool) or not isinstance(anker, int) or anker <= 0:
            fehler.append(f"segment '{sid}': 'neupreis_anker_eur' fehlt oder ist keine positive ganze Zahl.")
        if not isinstance(s.get("anker_quelle"), str) or not s.get("anker_quelle", "").strip():
            fehler.append(f"segment '{sid}': 'anker_quelle' fehlt – jeder Preisanker braucht seine Quelle.")
        if not isinstance(s.get("typische_lebensdauer_jahre"), int):
            fehler.append(f"segment '{sid}': 'typische_lebensdauer_jahre' fehlt.")
        if not isinstance(s.get("wertverlust_klasse"), str):
            fehler.append(f"segment '{sid}': 'wertverlust_klasse' fehlt.")


def _pruefe_lokalisierung(kanon: dict, fehler: list[str]) -> None:
    for schluessel in ("kundentypen", "verkaeufertypen", "mitarbeiterrollen", "bauteile", "antriebe",
                       "zustandsstufen", "karosserieformen", "ausstattungsgruppen", "preislabels",
                       "einkaufsquellen", "verkaufskanaele", "haendlerraenge", "reputationsachsen",
                       "erholungszustaende", "meisterschaftsbereiche", "pruefstufen"):
        for eintrag in _liste(kanon, schluessel):
            if isinstance(eintrag, dict) and not lokalisiert_ok(eintrag):
                fehler.append(f"{schluessel} '{eintrag.get('id')}': name_de und name_en muessen beide "
                              f"gefuellt sein (Lokalisierungspflicht).")
    lok = kanon.get("lokalisierung")
    if not isinstance(lok, dict):
        fehler.append("lokalisierung: Abschnitt fehlt.")
        return
    if sorted(lok.get("sprachen", [])) != ["de", "en"]:
        fehler.append("lokalisierung.sprachen: muss genau de und en enthalten.")
    if not lok.get("schluesselmuster"):
        fehler.append("lokalisierung.schluesselmuster: fehlt.")
    if not isinstance(lok.get("pflichtfelder"), dict) or not lok["pflichtfelder"]:
        fehler.append("lokalisierung.pflichtfelder: fehlt oder ist leer.")


def _pruefe_schema_und_schnittstellen(kanon: dict, fehler: list[str]) -> None:
    schema = kanon.get("trigger_schema")
    if not isinstance(schema, dict):
        fehler.append("trigger_schema: Abschnitt fehlt.")
        return
    formen = schema.get("formen")
    if not isinstance(formen, list) or not formen:
        fehler.append("trigger_schema.formen: fehlt oder ist leer.")
        return
    genannte = {f.get("form") for f in formen if isinstance(f, dict)}
    if genannte != set(TRIGGER_FORMEN):
        fehlend = set(TRIGGER_FORMEN) - genannte
        zusatz = genannte - set(TRIGGER_FORMEN)
        if fehlend:
            fehler.append("trigger_schema: Formen fehlen: " + ", ".join(sorted(map(str, fehlend))))
        if zusatz:
            fehler.append("trigger_schema: unbekannte Formen beschrieben: " + ", ".join(sorted(map(str, zusatz))))
    for f in formen:
        if isinstance(f, dict) and isinstance(f.get("beispiel"), dict):
            fehler.extend(pruefe_trigger(f["beispiel"], kanon, f"trigger_schema.formen[{f.get('form')}].beispiel"))
    for i, b in enumerate(schema.get("weitere_beispiele", []) or []):
        if isinstance(b, dict) and isinstance(b.get("trigger"), dict):
            fehler.extend(pruefe_trigger(b["trigger"], kanon, f"trigger_schema.weitere_beispiele[{i}].trigger"))

    for i, sch in enumerate(_liste(kanon, "schnittstellen")):
        if not isinstance(sch, dict):
            fehler.append(f"schnittstellen[{i}]: kein Objekt.")
            continue
        for feld in ("name", "kapitel", "rueckgabe"):
            if not isinstance(sch.get(feld), str) or not sch.get(feld, "").strip():
                fehler.append(f"schnittstelle '{sch.get('name', i)}': Feld '{feld}' fehlt.")
        parameter = sch.get("parameter")
        if not isinstance(parameter, list) or not parameter:
            fehler.append(f"schnittstelle '{sch.get('name', i)}': 'parameter' muss eine nicht leere Liste sein.")
            continue
        for p in parameter:
            if not isinstance(p, dict) or "name" not in p or "typ" not in p:
                fehler.append(f"schnittstelle '{sch.get('name', i)}': Parameter braucht 'name' und 'typ'.")


def _pruefe_kopf(kanon: dict, fehler: list[str]) -> None:
    if kanon.get("version") != 1:
        fehler.append(f"version: erwartet 1, gefunden {kanon.get('version')!r}.")
    if not isinstance(kanon.get("regelversion"), str) or not kanon.get("regelversion", "").startswith(
            "autohaus_regeln_v"):
        fehler.append("regelversion: muss mit 'autohaus_regeln_v' beginnen.")
    hinweis = kanon.get("_hinweis", "")
    if not isinstance(hinweis, str) or "Platzhalter" not in hinweis or "Vorschlag" not in hinweis:
        fehler.append("_hinweis: muss den Status nennen (Vorschlag Claude) und dass die Zahlen Platzhalter sind.")
    welt = kanon.get("welt")
    if not isinstance(welt, dict):
        fehler.append("welt: Abschnitt fehlt.")
        return
    for feld in ("waehrung", "spieltag", "kalender", "startdatum", "stadt", "regionen", "eigenes_autohaus",
                 "rivale"):
        if feld not in welt:
            fehler.append(f"welt.{feld}: fehlt.")
    if welt.get("waehrung") != "EUR":
        fehler.append("welt.waehrung: muss EUR sein.")
    spieltag = welt.get("spieltag", {})
    if isinstance(spieltag, dict):
        if spieltag.get("echtzeit_minuten_standard") != 10:
            fehler.append("welt.spieltag.echtzeit_minuten_standard: Standard ist 10 Minuten.")
        if spieltag.get("jederzeit_pausierbar") is not True:
            fehler.append("welt.spieltag.jederzeit_pausierbar: muss true sein (Leitplanke: kein Zeitdruck).")
    regionen = welt.get("regionen", [])
    if not isinstance(regionen, list) or not (3 <= len(regionen) <= 4):
        fehler.append(f"welt.regionen: 3 bis 4 verlangt, gefunden {len(regionen) if isinstance(regionen, list) else 0}.")
    for abschnitt in ("id_konventionen", "erweiterung"):
        if not isinstance(kanon.get(abschnitt), dict) or not kanon.get(abschnitt):
            fehler.append(f"{abschnitt}: Abschnitt fehlt oder ist leer.")


def pruefe_kanon(kanon: dict) -> list[str]:
    """Den ganzen Kanon pruefen. Rueckgabe: Liste von Fehlertexten (leer = in Ordnung)."""
    fehler: list[str] = []
    _pruefe_kopf(kanon, fehler)
    _pruefe_ids(kanon, fehler)
    _pruefe_mengen(kanon, fehler)
    _pruefe_ereignisse(kanon, fehler)
    _pruefe_statistiken(kanon, fehler)
    _pruefe_verweise(kanon, fehler)
    _pruefe_segmente(kanon, fehler)
    _pruefe_lokalisierung(kanon, fehler)
    _pruefe_schema_und_schnittstellen(kanon, fehler)
    return fehler
