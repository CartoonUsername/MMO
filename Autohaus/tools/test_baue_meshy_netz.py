"""AP171: Abtasten des Originals und Suche des naechsten Punkts (ohne Godot)."""
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

try:
    import numpy as np
    from baue_meshy_autos import ebnen
    from baue_meshy_netz import HIER, abtasten
except ImportError:  # ohne numpy/Pillow wird das Werkzeug nicht benutzt
    np = None


@unittest.skipIf(np is None, "numpy oder Pillow fehlt")
class Abtasten(unittest.TestCase):
    def test_zwischen_zwei_texeln_wird_gemischt(self):
        bild = np.zeros((2, 2, 3), np.float32)
        bild[:, 1] = 1.0
        wert = abtasten(bild, np.array([[0.5, 0.25], [0.25, 0.25]], np.float32))
        self.assertAlmostEqual(float(wert[0, 0]), 0.5, places=5)
        self.assertAlmostEqual(float(wert[1, 0]), 0.0, places=5)

    def test_rand_bleibt_im_bild(self):
        bild = np.ones((4, 4, 3), np.float32)
        wert = abtasten(bild, np.array([[1.2, -0.3]], np.float32))
        self.assertTrue(np.allclose(wert, 1.0))


@unittest.skipIf(np is None or not shutil.which("node"), "numpy oder node fehlt")
class Naechster(unittest.TestCase):
    def test_rueckseite_wird_nicht_getroffen(self):
        with tempfile.TemporaryDirectory() as d:
            ordner = Path(d)
            # zwei Blaetter dicht hintereinander: das naehere zeigt weg, das fernere passt
            werte = {"hpos": [[0.001, 0, 0], [0.004, 0, 0], [0.5, 0.5, 0.5]],
                     "hnrm": [[-1, 0, 0], [1, 0, 0], [1, 0, 0]],
                     "qpos": [[0.0, 0, 0], [0.5, 0.5, 0.52]],
                     "qnrm": [[1, 0, 0], [1, 0, 0]]}
            for name, w in werte.items():
                np.array(w, np.float32).tofile(ordner / (name + ".bin"))
            subprocess.run(["node", str(HIER / "meshy_netz_nah.mjs"), str(ordner)], check=True)
            self.assertEqual(np.fromfile(ordner / "qnah.bin", np.uint32).tolist(), [1, 2])


@unittest.skipIf(np is None, "numpy oder Pillow fehlt")
class Ebnen(unittest.TestCase):
    def test_zeichen_wird_flach_grill_bleibt(self):
        y, z = (a.ravel() for a in np.meshgrid(np.linspace(-0.1, 0.1, 41), np.linspace(-0.1, 0.1, 41)))
        buckel = (np.maximum(np.abs(y), np.abs(z)) < 0.02) * 0.01
        pos = np.stack([0.5 + buckel, y, z], 1).astype(np.float32)
        pos = np.vstack([pos, [[-0.5, 0, 0]]]).astype(np.float32)  # Bug des Autos
        nrm = np.tile([1.0, 0.0, 0.0], (len(pos), 1)).astype(np.float32)
        zeichen = {"ende": "hinten", "z": 0.0, "y": 0.0, "rz": 0.022, "ry": 0.022, "fuellung": "lack"}
        ort, richtung, bewegt = ebnen(pos, nrm, [zeichen])
        self.assertGreater(bewegt, 0)
        self.assertAlmostEqual(float(ort[:-1, 0].max()), 0.5, places=4)
        self.assertTrue(np.allclose(richtung[:-1, 0], 1.0, atol=1e-3))
        self.assertEqual(ebnen(pos, nrm, [dict(zeichen, rz=0.2)])[2], 0)


if __name__ == "__main__":
    unittest.main()
