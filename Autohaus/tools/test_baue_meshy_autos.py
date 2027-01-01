"""Bildschritte der Fahrzeugbereinigung (AP166): Scheiben, uebermalte Stellen, Netzfalten."""
import io
import unittest

try:
    import numpy as np
    from PIL import Image
    from baue_meshy_autos import falten_glaetten, schreibe_textur, scheiben_schliessen, verlaufen
except ImportError:  # ohne numpy/Pillow wird das Werkzeug nicht benutzt
    np = None


@unittest.skipIf(np is None, "numpy oder Pillow fehlt")
class Bildschritte(unittest.TestCase):
    def test_textur_behaelt_ihr_format(self):
        for art, anfang in (("JPEG", b"\xff\xd8"), ("PNG", b"\x89P")):
            puffer = io.BytesIO()
            Image.new("RGB", (8, 8)).save(puffer, art)
            daten = puffer.getvalue()
            kopf = {"bufferViews": [{"byteLength": len(daten)}], "buffers": [{"byteLength": len(daten)}],
                    "images": [{"bufferView": 0, "mimeType": "x"}]}
            binaer = schreibe_textur(kopf, bytearray(daten), 0, np.ones((8, 8, 3), np.float32))
            self.assertEqual(bytes(binaer[:2]), anfang)
            self.assertEqual(kopf["images"][0]["mimeType"], "image/" + art.lower())
    def test_loch_in_der_scheibe_wird_geschlossen(self):
        belegt = np.ones((64, 64), bool)
        oben = np.zeros((64, 64), bool)
        oben[:32] = True
        glas = oben.copy()
        glas[14:17, 20:23] = False
        zu = scheiben_schliessen(glas, oben, belegt)
        self.assertTrue(zu[15, 21])
        self.assertFalse(zu[32:].any(), "nichts unterhalb der Guertellinie")

    def test_uebermalte_stelle_verlaeuft_in_den_rand(self):
        bild = np.full((20, 20, 3), 0.5, np.float32)
        ort = np.zeros((20, 20), bool)
        ort[8:12, 8:12] = True
        bild[ort] = 1.0
        neu = verlaufen(bild, ort, np.ones((20, 20), bool))
        np.testing.assert_allclose(neu, 0.5, atol=1e-3)

    def test_falten_unter_neuem_grill_werden_glatt(self):
        pos = np.array([[-1, 0, 0], [-1, 0, 0.01], [-1, 0.01, 0], [1, 0, 0]], np.float32)
        nrm = np.array([[-0.8, 0, 0.6], [-0.8, 0, -0.6], [-1, 0, 0], [1, 0, 0]], np.float32)
        kopf = {"accessors": [{"bufferView": 0}], "bufferViews": [{"byteOffset": 0}]}
        grill = {"ende": "vorn", "z": 0.0, "y": 0.0, "rz": 0.1, "ry": 0.1, "matt": True}
        roh = falten_glaetten(kopf, nrm.tobytes(), 0, pos, nrm, [grill])
        neu = np.frombuffer(roh, np.float32).reshape(4, 3)
        np.testing.assert_allclose(neu[:3], [[-1, 0, 0]] * 3, atol=1e-6)
        np.testing.assert_allclose(neu[3], [1, 0, 0])


if __name__ == "__main__":
    unittest.main()
