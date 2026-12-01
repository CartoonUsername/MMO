"""Tests für das Spielanalyse-Werkzeug (ohne Bildschirm: mit einem Fake-Grabber)."""
import json
import tempfile
import threading
import unittest
from pathlib import Path

from PIL import Image

import spielanalyse as sa


class FakeGrab:
    def __init__(self, colors):
        self.colors, self.i = colors, 0

    def grab(self):
        c = self.colors[min(self.i, len(self.colors) - 1)]
        self.i += 1
        im = Image.new("RGB", (1920, 1080), c)
        return im


class Clock:
    def __init__(self):
        self.t = 1000.0

    def __call__(self):
        return self.t


def rec(tmp, colors, **kw):
    clock = Clock()
    r = sa.Recorder(Path(tmp) / "s", FakeGrab(colors), clock=clock, **kw)
    return r, clock


class RecorderTests(unittest.TestCase):
    def test_bild_wird_verkleinert_und_protokolliert(self):
        with tempfile.TemporaryDirectory() as tmp:
            r, clock = rec(tmp, [(200, 10, 10)], max_width=640)
            clock.t += 75
            p = r.snap()
            self.assertEqual(Image.open(p).size, (640, 360))
            row = json.loads((r.dir / "frames.jsonl").read_text().splitlines()[0])
            self.assertEqual((row["n"], row["t"], row["tag"]), (1, 75.0, None))
            self.assertIn("01-15", p.name)

    def test_fast_gleiche_bilder_werden_uebersprungen_markierte_nie(self):
        with tempfile.TemporaryDirectory() as tmp:
            r, _ = rec(tmp, [(10, 10, 10), (10, 10, 11), (200, 200, 200), (200, 200, 200)])
            self.assertIsNotNone(r.snap())
            self.assertIsNone(r.snap())                              # fast gleich
            self.assertIsNotNone(r.snap())                           # deutlich anders
            self.assertIsNotNone(r.mark("nervt"))                    # markiert: immer gespeichert
            self.assertEqual([x["tag"] for x in sa.read_frames(r.dir)], [None, None, "nervt"])

    def test_obergrenze_gilt_nur_fuer_automatische_bilder(self):
        with tempfile.TemporaryDirectory() as tmp:
            r, _ = rec(tmp, [(i * 20, 0, 0) for i in range(10)], max_frames=2)
            r.snap(); r.snap()
            self.assertIsNone(r.snap())
            self.assertIsNotNone(r.mark("gut"))

    def test_schleife_nimmt_regelmaessig_auf_und_pausiert(self):
        with tempfile.TemporaryDirectory() as tmp:
            r, clock = rec(tmp, [(i * 25, 0, 0) for i in range(10)], interval=10)
            stop = threading.Event()
            calls = []

            def fake_sleep(s):
                calls.append(s)
                clock.t += s
                if len(calls) == 2:
                    r.paused = True
                if len(calls) == 4:
                    stop.set()
            r.run(stop, sleep=fake_sleep)
            ts = [x["t"] for x in sa.read_frames(r.dir)]
            self.assertEqual(ts, [0.0, 10.0])                        # nach der Pause keine weiteren Bilder
            self.assertEqual(calls, [10, 10, 10, 10])


class ReportTests(unittest.TestCase):
    def make(self, tmp, n=30, marks=((5, "nervt"), (12, "gut"))):
        r, clock = rec(tmp, [((i * 37) % 255, (i * 11) % 255, 0) for i in range(n + 5)], diff_threshold=0.0)
        for i in range(n):
            clock.t += 10
            if any(m[0] == i for m in marks):
                r.mark(dict(marks)[i])
            else:
                r.snap()
        return r.dir

    def test_bericht_hat_uebersichten_markierte_und_notizen(self):
        with tempfile.TemporaryDirectory() as tmp:
            d = self.make(tmp)
            (d / "notizen.txt").write_text("00:42 Verkaufen dauert zu lange\n1:02:03 Idee: Auktion\nkein Zeitstempel\n", encoding="utf-8")
            out = sa.build_report(d, max_sheets=2, per_sheet=9)
            names = sorted(p.name for p in out.iterdir())
            self.assertEqual(len([n for n in names if n.startswith("uebersicht_")]), 2)
            self.assertEqual(len([n for n in names if n.startswith("markiert_")]), 2)
            self.assertIn("bericht.md", names)
            text = (out / "bericht.md").read_text(encoding="utf-8")
            self.assertIn("NERVT", text)
            self.assertIn("GUT", text)
            self.assertIn("00:42  Verkaufen dauert zu lange", text)
            self.assertIn("1:02:03  Idee: Auktion", text)
            self.assertNotIn("kein Zeitstempel", text)
            with Image.open(out / "uebersicht_01_00-10.jpg") as im:
                self.assertEqual(im.width, 3 * 640 + 4 * 4)                # 3 Spalten

    def test_zu_viele_markierte_werden_gleichmaessig_gekuerzt(self):
        with tempfile.TemporaryDirectory() as tmp:
            d = self.make(tmp, n=30, marks=tuple((i, "idee") for i in range(30)))
            out = sa.build_report(d, max_marked=5)
            self.assertEqual(len([p for p in out.iterdir() if p.name.startswith("markiert_")]), 5)
            self.assertIn("markiert: 30", (out / "bericht.md").read_text(encoding="utf-8"))

    def test_leere_sitzung_und_erneuter_bericht(self):
        with tempfile.TemporaryDirectory() as tmp:
            r, _ = rec(tmp, [(1, 1, 1)])
            with self.assertRaises(SystemExit):
                sa.build_report(r.dir)
            r.snap()
            a = sa.build_report(r.dir)
            b = sa.build_report(r.dir)                               # überschreibt sauber
            self.assertEqual(a, b)

    def test_even_sample(self):
        self.assertEqual(sa.even_sample(list(range(10)), 3), [0, 4, 9])
        self.assertEqual(sa.even_sample([1, 2], 5), [1, 2])
        self.assertEqual(sa.even_sample([1, 2, 3], 1), [2])
        self.assertEqual(sa.even_sample([1, 2, 3], 0), [])
        s = sa.even_sample(list(range(100)), 9)
        self.assertEqual((s[0], s[-1], len(set(s))), (0, 99, 9))

    def test_cli_clean(self):
        with tempfile.TemporaryDirectory() as tmp:
            d = self.make(tmp, n=3, marks=())
            self.assertEqual(sa.main(["report", str(d)]), 0)
            self.assertEqual(sa.main(["clean", str(d)]), 0)
            self.assertFalse(d.exists())

    def test_hms(self):
        self.assertEqual((sa._hms(5), sa._hms(75), sa._hms(3725)), ("00:05", "01:15", "1:02:05"))


class WindowTests(unittest.TestCase):
    def grabber(self, fg, regions):
        def shot(region):
            regions.append(region)
            return Image.new("RGB", (region["width"], region["height"]), (9, 9, 9))
        return sa.WindowGrabber("car for sale", foreground=lambda: fg[0], shot=shot, bounds=(0, 0, 1920, 1080))

    def test_titelvergleich(self):
        self.assertTrue(sa.title_matches("Car For Sale Simulator", "car for sale"))
        self.assertFalse(sa.title_matches("Discord", "car for sale"))
        self.assertFalse(sa.title_matches("Irgendwas", ""))

    def test_nur_das_spielfenster_im_vordergrund_wird_aufgenommen(self):
        regions, fg = [], [("Car For Sale Simulator", (100, 50, 1100, 650))]
        g = self.grabber(fg, regions)
        self.assertEqual(g.grab().size, (1000, 600))
        self.assertEqual(regions[-1], {"left": 100, "top": 50, "width": 1000, "height": 600})
        for other in (("Claude", (0, 0, 1920, 1080)), None, ("Car For Sale", (0, 0, 10, 10))):   # anderes Fenster, kein Fenster, minimiert/winzig
            fg[0] = other
            with self.assertRaises(sa.SkipFrame):
                g.grab()
        self.assertEqual(len(regions), 1)                                                     # nichts anderes wurde fotografiert

    def test_fenster_wird_auf_den_monitor_begrenzt(self):
        regions, fg = [], [("Car For Sale", (-8, -8, 1928, 1088))]
        self.grabber(fg, regions).grab()
        self.assertEqual(regions[0], {"left": 0, "top": 0, "width": 1920, "height": 1080})

    def test_recorder_ueberspringt_ohne_fenster_und_protokolliert_nichts(self):
        with tempfile.TemporaryDirectory() as tmp:
            regions, fg = [], [("Claude", (0, 0, 800, 600))]
            r = sa.Recorder(Path(tmp) / "s", self.grabber(fg, regions), diff_threshold=0)
            self.assertIsNone(r.snap())
            self.assertIsNone(r.mark("nervt"))                                                # auch Marker nur bei Spielfenster
            self.assertEqual(sa.read_frames(r.dir), [])
            fg[0] = ("Car For Sale Simulator", (0, 0, 800, 600))
            self.assertIsNotNone(r.snap())
            self.assertEqual(len(sa.read_frames(r.dir)), 1)


class SystemTests(unittest.TestCase):
    def rows(self, cpu):
        return [{"t": i * 2.0, "cpu": c, "ram": 50.0, "gpu": None, "vram": None} for i, c in enumerate(cpu)]

    def test_sampler_schreibt_zeitreihe(self):
        with tempfile.TemporaryDirectory() as tmp:
            clock = Clock()
            vals = iter([{"cpu": 0.0, "ram": 1.0}, {"cpu": 40.0, "ram": 50.0}, {"cpu": 95.0, "ram": 51.0}])
            sm = sa.SystemSampler(Path(tmp) / "system.jsonl", t0=clock(), clock=clock, provider=lambda: next(vals))   # 1. Aufruf: Vorwärmen
            clock.t += 2
            sm.sample()
            clock.t += 2
            sm.sample()
            rows = sa.read_system(Path(tmp))
            self.assertEqual([(r["t"], r["cpu"]) for r in rows], [(2.0, 40.0), (4.0, 95.0)])

    def test_sampler_schleife_stoppt_und_ueberlebt_fehler(self):
        with tempfile.TemporaryDirectory() as tmp:
            n = {"i": 0}

            def prov():
                n["i"] += 1
                if n["i"] == 3:
                    raise RuntimeError("Messfehler")
                return {"cpu": 10.0}
            sm = sa.SystemSampler(Path(tmp) / "system.jsonl", t0=0, provider=prov)
            stop = threading.Event()
            calls = []

            def fake_sleep(s):
                calls.append(s)
                if len(calls) == 4:
                    stop.set()
            sm.run(stop, sleep=fake_sleep)
            self.assertEqual(len(sa.read_system(Path(tmp))), 3)       # 4 Versuche, einer fehlgeschlagen

    def test_spitzen_nur_bei_mindestens_drei_messungen_in_folge(self):
        r = self.rows([10, 95, 96, 20, 99, 99, 99, 99, 10, 91, 92])
        self.assertEqual(sa.peaks(r, "cpu", 90), [(8.0, 14.0)])
        self.assertEqual(sa.peaks(self.rows([95, 95, 95]), "cpu", 90), [(0.0, 4.0)])         # Spitze bis zum Ende
        self.assertEqual(sa.peaks(r, "gpu", 90), [])                                          # fehlende Werte zählen nicht
        self.assertEqual(sa.peaks(self.rows([90, 90, 90]), "cpu", 90), [(0.0, 4.0)])         # Grenzwert zählt mit (>=)
        self.assertEqual(sa.peaks(self.rows([89.9, 89.9, 89.9]), "cpu", 90), [])

    def test_nearest(self):
        r = self.rows([1, 2, 3])
        self.assertEqual(sa.nearest(r, 3.1)["cpu"], 3)
        self.assertEqual(sa.nearest(r, 0.4)["cpu"], 1)
        self.assertEqual(sa.nearest(r, 2.9)["cpu"], 2)
        self.assertIsNone(sa.nearest([], 1))

    def test_bericht_mit_auslastung_und_bild(self):
        with tempfile.TemporaryDirectory() as tmp:
            r, clock = rec(tmp, [((i * 37) % 255, 0, 0) for i in range(20)], diff_threshold=0)
            for i in range(10):
                clock.t += 10
                r.mark("nervt") if i == 4 else r.snap()
            sm = sa.SystemSampler(r.dir / "system.jsonl", t0=r.t0, clock=clock, provider=lambda: {"cpu": 97.0, "ram": 60.0, "gpu": 99.0, "vram": 40.0})
            for _ in range(8):
                sm.clock = (lambda c=iter(range(0, 100, 2)): r.t0 + next(c))
                sm.sample()
            out = sa.build_report(r.dir)
            text = (out / "bericht.md").read_text(encoding="utf-8")
            self.assertIn("Systemauslastung", text)
            self.assertIn("Mittel 97 %", text)
            self.assertIn("CPU über 90 %", text)
            self.assertIn("NERVT: CPU 97.0 %", text)
            with Image.open(out / "auslastung.png") as im:
                self.assertEqual(im.size, (1400, 420))

    def test_bericht_ohne_messdaten(self):
        with tempfile.TemporaryDirectory() as tmp:
            r, _ = rec(tmp, [(1, 1, 1)])
            r.snap()
            out = sa.build_report(r.dir)
            self.assertNotIn("Systemauslastung", (out / "bericht.md").read_text(encoding="utf-8"))
            self.assertFalse((out / "auslastung.png").exists())

    def test_echte_messung_liefert_zahlen_wenn_psutil_da_ist(self):
        try:
            import psutil  # noqa: F401
        except ImportError:
            self.skipTest("psutil nicht installiert")
        m = sa.default_metrics()
        self.assertTrue(0 <= m["ram"] <= 100)
        self.assertIn("gpu", m)


class VideoTests(unittest.TestCase):
    def test_video_wird_in_bilder_und_bericht_verwandelt(self):
        try:
            import cv2
            import numpy as np
        except ImportError:
            self.skipTest("opencv/numpy nicht installiert")
        with tempfile.TemporaryDirectory() as tmp:
            video = Path(tmp) / "spiel.mp4"
            w = cv2.VideoWriter(str(video), cv2.VideoWriter_fourcc(*"mp4v"), 10, (320, 180))
            for i in range(100):                                       # 10 s Video; Szene wechselt alle 3 s deutlich
                frame = np.zeros((180, 320, 3), np.uint8)
                frame[:] = [(i // 30) * 80 % 255, 60, 200 - (i // 30) * 50]
                w.write(frame)
            w.release()
            sess = sa.import_video(video, Path(tmp) / "out", interval=1.0, max_width=160)
            frames = sa.read_frames(sess)
            self.assertGreaterEqual(len(frames), 3)                    # mehrere Szenen erkannt
            self.assertLess(len(frames), 10)                           # gleiche Sekunden übersprungen
            self.assertEqual(frames[0]["t"], 0.0)
            with Image.open(sess / frames[0]["file"]) as im:
                self.assertEqual(im.width, 160)
            out = sa.build_report(sess)
            self.assertIn("Video spiel.mp4", (out / "bericht.md").read_text(encoding="utf-8"))

    def test_fehlendes_video(self):
        try:
            import cv2  # noqa: F401
        except ImportError:
            self.skipTest("opencv nicht installiert")
        with self.assertRaises(SystemExit):
            sa.VideoGrabber("gibt_es_nicht.mp4")


if __name__ == "__main__":
    unittest.main()
