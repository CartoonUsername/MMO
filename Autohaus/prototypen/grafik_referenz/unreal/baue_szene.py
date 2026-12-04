# AP124 Grafik-Referenz, Unreal Engine 5 (Vorschlag Claude).
#
# STATUS: UNGEPRUEFT. Dieses Skript wurde nie in Unreal ausgefuehrt, weil im Cloud-Container weder Unreal
# noch eine GPU verfuegbar ist und der Download ein Epic-Konto braucht (Konto anlegen nur durch den Inhaber).
# Es ist ein Startpunkt, kein Ergebnis. Beim ersten Lauf auf echter Hardware Fehler erwarten und notieren.
#
# Ablauf (siehe README.md):
#   1. In Godot:  godot --path ../godot -- --export-glb <pfad>/referenz_szene.glb
#      Das GLB enthaelt dieselbe Geometrie, dieselben CC0-Texturen, Pflanzen, Fahrzeuge und die vier Kameras.
#   2. Unreal 5.7+ starten, leeres Projekt "Games > Blank", ohne Starter Content, Plugin "HDRI Backdrop" an.
#   3. Tools > Execute Python Script > dieses Skript. Vorher die Pfade unten anpassen.
#
# Gleichheit mit Godot: gleiche Meshes und Texturen (aus dem GLB), gleiche HDRIs, gleiche Kameras (glTF-Kameras),
# gleiche Sonnenrichtung (aus ../szene.json). Unterschiede sind gewollt: Unreal nutzt Lumen statt SDFGI,
# virtuelle Schattenkarten statt Kaskaden und seine eigenen Klarlack- und Glasmodelle.

import json
import os

import unreal

HIER = os.path.dirname(os.path.abspath(__file__))
GLB = os.path.join(HIER, "..", "export", "referenz_szene.glb")
HDRI_ORDNER = os.path.join(HIER, "..", "godot", "assets", "hdri")
SZENE = json.load(open(os.path.join(HIER, "..", "szene.json"), encoding="utf-8"))
ZIEL = "/Game/Referenz"
BILDER = os.path.join(HIER, "..", "bilder_roh", "unreal")

ell = unreal.EditorLevelLibrary
assets = unreal.EditorAssetLibrary


def importiere_szene():
    """glTF als Szene importieren (Interchange), damit Lage, Materialien und Kameras erhalten bleiben."""
    mgr = unreal.InterchangeManager.get_interchange_manager_scripted()
    quelle = unreal.InterchangeManager.create_source_data(os.path.abspath(GLB))
    par = unreal.ImportAssetParameters()
    par.is_automated = True
    ok = mgr.import_scene(ZIEL, quelle, par)
    unreal.log("REFERENZ-IMPORT glb=%s ok=%s" % (GLB, ok))


def importiere_hdri(name):
    task = unreal.AssetImportTask()
    task.filename = os.path.abspath(os.path.join(HDRI_ORDNER, name + ".hdr"))
    task.destination_path = ZIEL + "/HDRI"
    task.automated = True
    task.save = True
    unreal.AssetToolsHelpers.get_asset_tools().import_asset_tasks([task])
    return assets.load_asset(ZIEL + "/HDRI/" + name)


def finde(klasse, name=None):
    for a in ell.get_all_level_actors():
        if isinstance(a, klasse) and (name is None or a.get_actor_label() == name):
            return a
    return None


def licht_aufbauen(zeit):
    z = SZENE["zeiten"][zeit]
    # Sonne: Hoehe und Richtung wie in Godot. Unreal: Pitch negativ = nach unten. Die Gierachse ist um die
    # Achsenumrechnung des glTF-Imports verschoben; beim ersten Lauf mit dem Schatten der Vordachstuetzen
    # gegen das Godot-Bild abgleichen und GIER_VERSATZ eintragen.
    GIER_VERSATZ = 0.0
    sonne = finde(unreal.DirectionalLight) or ell.spawn_actor_from_class(unreal.DirectionalLight, unreal.Vector(0, 0, 1000))
    sonne.set_actor_rotation(unreal.Rotator(0.0, -float(z["sonne_hoehe"]), float(z["sonne_richtung"]) + GIER_VERSATZ), False)
    lc = sonne.light_component
    f = z["sonne_farbe"]
    lc.set_light_color(unreal.LinearColor(f[0], f[1], f[2], 1.0))
    lc.set_intensity(10.0 * float(z["sonne_lux"]))  # lux; Startwert, auf Godot-Bild abgleichen
    lc.set_editor_property("atmosphere_sun_light", False)
    # Himmel: HDRI Backdrop (Plugin) mit demselben HDRI wie Godot
    hdri = importiere_hdri(z["hdri"])
    klasse = unreal.EditorAssetLibrary.load_blueprint_class("/HDRIBackdrop/Blueprints/HDRIBackdrop")
    hb = finde(klasse) if klasse else None
    if klasse and not hb:
        hb = ell.spawn_actor_from_class(klasse, unreal.Vector(0, 0, 0))
    if hb:
        hb.set_editor_property("Cubemap", hdri)
        hb.set_editor_property("Intensity", 1.0 * float(z["himmel"]))
        hb.set_editor_property("Size", 30000.0)
    else:
        unreal.log_warning("HDRI Backdrop fehlt: Plugin aktivieren")
    # Nachbearbeitung: Lumen GI und Reflexionen, feste Belichtung wie in Godot
    ppv = finde(unreal.PostProcessVolume) or ell.spawn_actor_from_class(unreal.PostProcessVolume, unreal.Vector(0, 0, 0))
    ppv.set_editor_property("unbound", True)
    s = ppv.settings
    s.set_editor_property("override_dynamic_global_illumination_method", True)
    s.set_editor_property("dynamic_global_illumination_method", unreal.DynamicGlobalIlluminationMethod.LUMEN)
    s.set_editor_property("override_reflection_method", True)
    s.set_editor_property("reflection_method", unreal.ReflectionMethod.LUMEN)
    s.set_editor_property("override_auto_exposure_method", True)
    s.set_editor_property("auto_exposure_method", unreal.AutoExposureMethod.AEM_MANUAL)
    s.set_editor_property("override_auto_exposure_bias", True)
    s.set_editor_property("auto_exposure_bias", 10.0 + (float(z["belichtung"]) - 1.0) * 2.0)
    ppv.set_editor_property("settings", s)
    # Innenlicht und Laternen am Abend: Punkt- und Spotlichter wie in Godot (Lagen in Godot-Metern)
    for a in ell.get_all_level_actors():
        if a.get_actor_label().startswith("REF_Licht_"):
            a.set_is_temporarily_hidden_in_editor(not z["innenlicht"])


def bilder(zeit):
    os.makedirs(BILDER, exist_ok=True)
    breite, hoehe = SZENE["aufloesung"]
    for name in SZENE["kameras"]:
        cam = finde(unreal.CameraActor, name) or finde(unreal.CineCameraActor, name)
        if cam is None:
            unreal.log_error("Kamera %s nicht im Import gefunden; glTF-Kameras pruefen" % name)
            continue
        unreal.EditorLevelLibrary.pilot_level_actor(cam)
        unreal.AutomationLibrary.take_high_res_screenshot(breite, hoehe, os.path.join(BILDER, "unreal-%s-%s.png" % (zeit, name)), cam)
        unreal.EditorLevelLibrary.eject_pilot_level_actor()


def main():
    importiere_szene()
    for zeit in SZENE["zeiten"]:
        licht_aufbauen(zeit)
        bilder(zeit)
    unreal.log("REFERENZ fertig. Leistung bitte mit 'stat unit' und 'stat gpu' im Spielmodus messen, nicht im Editor-Screenshot.")


main()
