"""Steam-Upload-Liste der Erfolge (ap_inhaltsabschluss): aktuell, eindeutig, gueltige API-Namen."""
import csv
import os
import re
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import steam_erfolge as SE  # noqa: E402


class SteamErfolge(unittest.TestCase):
    def test_liste_aktuell(self):
        self.assertEqual(SE.main(["--pruefe"]), 0, "python3 tools/steam_erfolge.py ausfuehren")

    def test_api_namen_gueltig_und_eindeutig(self):
        zeilen = list(csv.DictReader(open(SE.ZIEL, encoding="utf-8")))
        namen = [z["api_name"] for z in zeilen]
        self.assertEqual(len(namen), len(set(namen)))
        for n in namen:
            self.assertRegex(n, re.compile(r"^ACH_[A-Z0-9_]+$"))
        self.assertTrue(all(z["name_de"] and z["name_en"] for z in zeilen))


if __name__ == "__main__":
    unittest.main()
