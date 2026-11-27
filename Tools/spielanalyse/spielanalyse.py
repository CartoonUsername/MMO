"""Spielanalyse-Werkzeug (läuft auf deinem eigenen PC, speichert nur lokal).

Während du ein Spiel spielst, macht es regelmäßig verkleinerte Bildschirmfotos und merkt sich Zeitpunkte, die du mit einer Taste markierst
(F8 = nervt, F9 = gut, F10 = Idee, F7 = Pause, F6 = Ende). Danach baut `report` daraus wenige Übersichtsbilder und einen Bericht,
die du in den Chat hochladen kannst – statt hunderter Einzelbilder. Es wird nichts hochgeladen oder gesendet; Tastendrücke werden nur für diese
Marker-Tasten ausgewertet, nie gespeichert. Siehe README.md.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import re
import shutil
import sys
import threading
import time
from pathlib import Path
from typing import Any, Callable

from PIL import Image, ImageChops, ImageDraw, ImageStat

MARK_KEYS = {"f8": "nervt", "f9": "gut", "f10": "idee"}
TAG_LABEL = {"nervt": "NERVT", "gut": "GUT", "idee": "IDEE"}


def _hms(seconds: float) -> str:
    s = int(seconds)
    return f"{s // 3600:d}:{s % 3600 // 60:02d}:{s % 60:02d}" if s >= 3600 else f"{s // 60:02d}:{s % 60:02d}"


class SkipFrame(Exception):
    """Aktuell kein Bild aufnehmen (z. B. Spielfenster nicht im Vordergrund)."""


def title_matches(title: str, needle: str) -> bool:
    return bool(needle) and needle.casefold() in title.casefold()


def _win_foreground() -> tuple[str, tuple[int, int, int, int]] | None:
    """Titel und Rechteck (links, oben, rechts, unten) des Vordergrundfensters – nur Windows."""
    import ctypes
    from ctypes import wintypes
    u = ctypes.windll.user32
    h = u.GetForegroundWindow()
    if not h:
        return None
    buf = ctypes.create_unicode_buffer(512)
    u.GetWindowTextW(h, buf, 512)
    r = wintypes.RECT()
    if not u.GetWindowRect(h, ctypes.byref(r)) or u.IsIconic(h):
        return None
    return buf.value, (r.left, r.top, r.right, r.bottom)


def list_windows() -> list[str]:
    """Titel aller sichtbaren Fenster (Hilfe zum Finden des richtigen Namens) – nur Windows."""
    import ctypes
    from ctypes import wintypes
    u = ctypes.windll.user32
    titles: list[str] = []
    proc = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)

    def cb(h: Any, _: Any) -> bool:
        if u.IsWindowVisible(h):
            buf = ctypes.create_unicode_buffer(256)
            u.GetWindowTextW(h, buf, 256)
            if buf.value.strip():
                titles.append(buf.value)
        return True
    u.EnumWindows(proc(cb), 0)
    return sorted(set(titles))


class WindowGrabber:
    """Fotografiert nur das Fenster, dessen Titel `needle` enthält, und nur solange es im Vordergrund ist (alles andere bleibt unaufgenommen)."""

    def __init__(self, needle: str, monitor: int = 1, foreground: Callable[[], Any] | None = None,
                 shot: Callable[[dict[str, int]], Image.Image] | None = None, bounds: tuple[int, int, int, int] | None = None) -> None:
        self.needle = needle
        self._fg = foreground or _win_foreground
        if shot is None:
            import mss
            sct = (getattr(mss, "MSS", None) or mss.mss)()
            mon = sct.monitors[monitor]
            bounds = (mon["left"], mon["top"], mon["left"] + mon["width"], mon["top"] + mon["height"])

            def shot(region: dict[str, int]) -> Image.Image:
                raw = sct.grab(region)
                return Image.frombytes("RGB", raw.size, raw.bgra, "raw", "BGRX")
        self._shot, self._bounds = shot, bounds or (0, 0, 1 << 15, 1 << 15)
        try:                                                  # Bildschirmskalierung: Fensterkoordinaten in echten Pixeln
            import ctypes
            ctypes.windll.user32.SetProcessDPIAware()
        except Exception:
            pass

    def grab(self) -> Image.Image:
        fg = self._fg()
        if not fg or not title_matches(fg[0], self.needle):
            raise SkipFrame
        l, t, r, b = fg[1]
        L, T, R, B = self._bounds
        l, t, r, b = max(l, L), max(t, T), min(r, R), min(b, B)
        if r - l < 64 or b - t < 64:
            raise SkipFrame
        return self._shot({"left": l, "top": t, "width": r - l, "height": b - t})


class MssGrabber:
    """Fotografiert einen Monitor (1 = Hauptmonitor) mit der Bibliothek `mss`."""

    def __init__(self, monitor: int = 1) -> None:
        import mss
        self._sct = (getattr(mss, "MSS", None) or mss.mss)()          # neuere Versionen: mss.MSS (mss.mss ist veraltet)
        self._monitor = monitor

    def grab(self) -> Image.Image:
        shot = self._sct.grab(self._sct.monitors[self._monitor])
        return Image.frombytes("RGB", shot.size, shot.bgra, "raw", "BGRX")


def _signature(img: Image.Image) -> Image.Image:
    return img.convert("L").resize((32, 18))


def difference(a: Image.Image, b: Image.Image) -> float:
    """Mittlere Abweichung 0..1 zweier Bilder (grob, für „fast gleich“)."""
    return ImageStat.Stat(ImageChops.difference(_signature(a), _signature(b))).mean[0] / 255


class Recorder:
    def __init__(self, out_dir: str | Path, grabber: Any, interval: float = 10.0, max_width: int = 1280, quality: int = 72,
                 diff_threshold: float = 0.012, max_frames: int = 3000, clock: Callable[[], float] = time.time) -> None:
        self.dir = Path(out_dir)
        self.frames_dir = self.dir / "frames"
        self.frames_dir.mkdir(parents=True, exist_ok=True)
        self.grabber, self.interval, self.max_width, self.quality = grabber, interval, max_width, quality
        self.diff_threshold, self.max_frames, self.clock = diff_threshold, max_frames, clock
        self.t0 = clock()
        self.n = 0
        self.paused = False
        self._last: Image.Image | None = None
        self._lock = threading.Lock()
        self.log = self.dir / "frames.jsonl"
        (self.dir / "session.json").write_text(json.dumps({"start": dt.datetime.fromtimestamp(self.t0).isoformat(timespec="seconds"),
                                                           "interval": interval, "max_width": max_width}), encoding="utf-8")

    def snap(self, tag: str | None = None) -> Path | None:
        """Speichert ein Bild. Automatische Bilder, die dem vorigen fast gleichen (Menü, Ladebildschirm), werden übersprungen; markierte nie."""
        with self._lock:
            if self.n >= self.max_frames and tag is None:
                return None
            try:
                img = self.grabber.grab().convert("RGB")
            except SkipFrame:
                return None
            if tag is None and self._last is not None and difference(img, self._last) < self.diff_threshold:
                return None
            self._last = img
            if img.width > self.max_width:
                img = img.resize((self.max_width, round(img.height * self.max_width / img.width)), Image.LANCZOS)
            self.n += 1
            t = self.clock() - self.t0
            name = f"{self.n:04d}_{_hms(t).replace(':', '-')}" + (f"_{tag}" if tag else "") + ".jpg"
            path = self.frames_dir / name
            img.save(path, "JPEG", quality=self.quality)
            with open(self.log, "a", encoding="utf-8") as f:
                f.write(json.dumps({"n": self.n, "t": round(t, 1), "file": f"frames/{name}", "tag": tag}) + "\n")
            return path

    def mark(self, tag: str) -> Path | None:
        return self.snap(tag)

    def run(self, stop: threading.Event, sleep: Callable[[float], None] | None = None) -> None:
        wait = sleep or (lambda s: stop.wait(s))
        while not stop.is_set():
            if not self.paused:
                self.snap()
            wait(self.interval)


# ---------------------------------------------------------------- Bericht ----
def read_frames(session: Path) -> list[dict[str, Any]]:
    f = session / "frames.jsonl"
    if not f.exists():
        return []
    return [json.loads(line) for line in f.read_text(encoding="utf-8").splitlines() if line.strip()]


def read_notes(session: Path) -> list[tuple[int, str]]:
    """Zeilen der Form „12:30 Text“ oder „1:02:03 Text“ aus notizen.txt (Zeit seit Aufnahmebeginn)."""
    f = session / "notizen.txt"
    out: list[tuple[int, str]] = []
    if not f.exists():
        return out
    for line in f.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^\s*(?:(\d+):)?(\d{1,2}):(\d{2})\s+(.+)$", line)
        if m:
            h, mi, s, text = int(m.group(1) or 0), int(m.group(2)), int(m.group(3)), m.group(4).strip()
            out.append((h * 3600 + mi * 60 + s, text))
    return out


def even_sample(items: list[Any], k: int) -> list[Any]:
    if k <= 0:
        return []
    if len(items) <= k:
        return list(items)
    return [items[round(i * (len(items) - 1) / (k - 1))] for i in range(k)] if k > 1 else [items[len(items) // 2]]


def _sheet(session: Path, frames: list[dict[str, Any]], cols: int = 3, tile_w: int = 640) -> Image.Image:
    tiles = []
    for fr in frames:
        im = Image.open(session / fr["file"]).convert("RGB")
        im = im.resize((tile_w, round(im.height * tile_w / im.width)))
        d = ImageDraw.Draw(im)
        label = f"{_hms(fr['t'])}" + (f"  {TAG_LABEL.get(fr['tag'], fr['tag'])}" if fr.get("tag") else "")
        d.rectangle((0, 0, 8 * len(label) + 12, 20), fill=(0, 0, 0))
        d.text((6, 4), label, fill=(255, 255, 255))
        tiles.append(im)
    rows = (len(tiles) + cols - 1) // cols
    th = max(t.height for t in tiles)
    sheet = Image.new("RGB", (cols * tile_w + (cols + 1) * 4, rows * th + (rows + 1) * 4), (20, 20, 20))
    for i, t in enumerate(tiles):
        sheet.paste(t, (4 + (i % cols) * (tile_w + 4), 4 + (i // cols) * (th + 4)))
    return sheet


def build_report(session: str | Path, max_sheets: int = 8, per_sheet: int = 9, max_marked: int = 20) -> Path:
    s = Path(session)
    frames = read_frames(s)
    if not frames:
        raise SystemExit("Keine Bilder in dieser Sitzung.")
    out = s / "zum_hochladen"
    if out.exists():
        shutil.rmtree(out)
    out.mkdir()
    marked = [f for f in frames if f.get("tag")]
    auto = [f for f in frames if not f.get("tag")]
    # markierte Momente einzeln (die wichtigsten Bilder), bei sehr vielen als Sammelbild
    shown_marked = even_sample(marked, max_marked)
    for i, fr in enumerate(shown_marked, 1):
        shutil.copy(s / fr["file"], out / f"markiert_{i:02d}_{fr['tag']}_{_hms(fr['t']).replace(':', '-')}.jpg")
    sheets = []
    picked = even_sample(auto, max_sheets * per_sheet)
    for i in range(0, len(picked), per_sheet):
        chunk = picked[i:i + per_sheet]
        name = f"uebersicht_{i // per_sheet + 1:02d}_{_hms(chunk[0]['t']).replace(':', '-')}.jpg"
        _sheet(s, chunk).save(out / name, "JPEG", quality=80)
        sheets.append(name)
    meta = json.loads((s / "session.json").read_text(encoding="utf-8")) if (s / "session.json").exists() else {}
    notes = read_notes(s)
    dur = frames[-1]["t"]
    lines = [f"# Spielanalyse-Sitzung", "",
             f"- Start: {meta.get('start', '?')}, Dauer bis zum letzten Bild: {_hms(dur)}, Bilder gespeichert: {len(frames)} (davon markiert: {len(marked)})",
             f"- Übersichtsbilder: {len(sheets)} (je {per_sheet} Bilder, gleichmäßig über die Zeit), einzeln markiert: {len(shown_marked)}", "",
             "## Markierte Momente (F8 nervt, F9 gut, F10 Idee)", ""]
    lines += [f"- {_hms(f['t'])}  {TAG_LABEL.get(f['tag'], f['tag'])}  → {f['file'].split('/')[-1]}" for f in marked] or ["- (keine)"]
    lines += ["", "## Notizen (notizen.txt)", ""]
    lines += [f"- {_hms(t)}  {txt}" for t, txt in notes] or ["- (keine)"]
    lines += ["", "## So geht es weiter", "Lade alle Dateien aus diesem Ordner (`zum_hochladen`) in den Chat und schreibe dazu, welches Spiel das war."]
    (out / "bericht.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    return out


# ---------------------------------------------------------------- Video einlesen ----
class VideoGrabber:
    """Liefert das Bild des Videos an der gewünschten Zeit (benötigt `opencv-python-headless`)."""

    def __init__(self, path: str | Path) -> None:
        try:
            import cv2
        except ImportError as e:
            raise SystemExit("Für Videos fehlt ein Paket. Einmal ausführen:  python -m pip install opencv-python-headless") from e
        self._cv2 = cv2
        self._cap = cv2.VideoCapture(str(path))
        if not self._cap.isOpened():
            raise SystemExit(f"Video lässt sich nicht öffnen: {path}")
        fps = self._cap.get(cv2.CAP_PROP_FPS) or 0
        frames = self._cap.get(cv2.CAP_PROP_FRAME_COUNT) or 0
        self.duration = frames / fps if fps > 0 else 0.0
        self.t = 0.0

    def grab(self) -> Image.Image:
        self._cap.set(self._cv2.CAP_PROP_POS_MSEC, self.t * 1000)
        ok, frame = self._cap.read()
        if not ok:
            raise EOFError
        return Image.fromarray(self._cv2.cvtColor(frame, self._cv2.COLOR_BGR2RGB))


def import_video(path: str | Path, out_root: str | Path = "sessions", interval: float = 10.0, max_width: int = 1280,
                 grabber: Any = None, diff_threshold: float = 0.012) -> Path:
    """Zieht aus einem Video alle `interval` Sekunden ein Bild (Menüs/Standbilder werden übersprungen) und legt eine Sitzung an,
    aus der `report` wie gewohnt die Übersichtsbilder baut. Zeiten im Bericht sind Zeiten im Video."""
    g = grabber or VideoGrabber(path)
    session = Path(out_root) / ("video_" + re.sub(r"[^A-Za-z0-9_-]+", "_", Path(path).stem)[:40])
    if session.exists():
        shutil.rmtree(session)
    now = [0.0]
    rec = Recorder(session, g, interval=interval, max_width=max_width, diff_threshold=diff_threshold, max_frames=10_000, clock=lambda: now[0])
    t = 0.0
    while t <= g.duration:
        now[0] = g.t = t
        try:
            rec.snap()
        except EOFError:
            break
        t += interval
    (session / "session.json").write_text(json.dumps({"start": f"Video {Path(path).name}", "interval": interval, "max_width": max_width,
                                                      "video_seconds": round(g.duration, 1)}), encoding="utf-8")
    return session


# ---------------------------------------------------------------- Tastatur und Aufnahme ----
def _beep(freq: int) -> None:
    try:
        import winsound
        winsound.Beep(freq, 80)
    except Exception:
        pass


def record(out_root: str, interval: float, monitor: int, window: str | None = None) -> Path:
    from pynput import keyboard
    session = Path(out_root) / dt.datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
    grabber = WindowGrabber(window, monitor) if window else MssGrabber(monitor)
    rec = Recorder(session, grabber, interval=interval)
    stop = threading.Event()

    def on_press(key: Any) -> None:
        name = getattr(key, "name", None)
        if name in MARK_KEYS:
            rec.mark(MARK_KEYS[name])
            _beep(900)
        elif name == "f7":
            rec.paused = not rec.paused
            _beep(500 if rec.paused else 700)
        elif name == "f6":
            stop.set()
            _beep(400)
    listener = keyboard.Listener(on_press=on_press)
    listener.start()
    if window:
        print(f"Es wird nur ein Fenster aufgenommen, dessen Titel „{window}“ enthält, und nur solange es im Vordergrund ist.")
    print(f"Aufnahme läuft ({session}). Marker: F8 = nervt, F9 = gut, F10 = Idee, F7 = Pause, F6 = Ende. (Strg+C geht auch)")
    try:
        rec.run(stop)
    except KeyboardInterrupt:
        pass
    finally:
        listener.stop()
    print(f"Fertig: {rec.n} Bilder in {session}")
    return session


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(prog="spielanalyse")
    sub = ap.add_subparsers(dest="cmd", required=True)
    r = sub.add_parser("record", help="Aufnahme starten")
    r.add_argument("--out", default="sessions")
    r.add_argument("--interval", type=float, default=10.0, help="Sekunden zwischen automatischen Bildern")
    r.add_argument("--monitor", type=int, default=1, help="1 = Hauptmonitor")
    r.add_argument("--window", default=None, help="nur das Fenster aufnehmen, dessen Titel diesen Text enthält (nur im Vordergrund)")
    sub.add_parser("windows", help="Titel der geöffneten Fenster anzeigen (um --window zu finden)")
    v = sub.add_parser("video", help="Aus einer Videodatei Bilder ziehen und gleich den Bericht bauen")
    v.add_argument("datei")
    v.add_argument("--out", default="sessions")
    v.add_argument("--interval", type=float, default=10.0, help="Sekunden zwischen den Bildern")
    b = sub.add_parser("report", help="Übersichtsbilder und Bericht bauen")
    b.add_argument("session")
    c = sub.add_parser("clean", help="Sitzung löschen")
    c.add_argument("session")
    a = ap.parse_args(argv)
    if a.cmd == "record":
        s = record(a.out, a.interval, a.monitor, a.window)
        print("Bericht bauen:", f'python spielanalyse.py report "{s}"')
    elif a.cmd == "windows":
        for t in list_windows():
            print(t)
    elif a.cmd == "video":
        sess = import_video(a.datei, a.out, a.interval)
        print(f"{len(read_frames(sess))} Bilder aus dem Video gezogen.")
        print("Fertig. Dateien zum Hochladen:", build_report(sess))
    elif a.cmd == "report":
        print("Fertig. Dateien zum Hochladen:", build_report(a.session))
    elif a.cmd == "clean":
        shutil.rmtree(a.session)
        print("Gelöscht:", a.session)
    return 0


if __name__ == "__main__":
    sys.exit(main())
