#!/usr/bin/env python3
"""Bindet den Godot-Testlaeufer in die Python-Testsammlung ein (M1, ap_testlaeufer).

Laeuft nur, wenn eine Godot-4.7-Programmdatei gefunden wird (Umgebungsvariable GODOT oder
/opt/godot/Godot_v4.7.2-stable_linux.x86_64); sonst wird der Test uebersprungen und sagt das.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
GODOT_PROJEKT = os.path.join(os.path.dirname(HIER), "godot")
KANDIDATEN = (os.environ.get("GODOT", ""), "/opt/godot/Godot_v4.7.2-stable_linux.x86_64",
              shutil.which("godot") or "")


def godot() -> str | None:
    for k in KANDIDATEN:
        if k and os.path.isfile(k) and os.access(k, os.X_OK):
            return k
    return None


class GodotKern(unittest.TestCase):

    def test_alle_godot_tests_bestehen(self):
        prog = godot()
        if prog is None:
            self.skipTest("keine Godot-4.7-Programmdatei gefunden (GODOT setzen)")
        if not os.path.isdir(os.path.join(GODOT_PROJEKT, ".godot")):
            subprocess.run([prog, "--headless", "--path", GODOT_PROJEKT, "--import"],
                           capture_output=True, timeout=300)
        lauf = subprocess.run([prog, "--headless", "--path", GODOT_PROJEKT,
                               "--script", "res://tests/laeufer.gd"],
                              capture_output=True, text=True, timeout=600)
        ausgabe = lauf.stdout + lauf.stderr
        zeile = next((z for z in ausgabe.splitlines() if z.startswith("TESTS:")), "keine TESTS-Zeile")
        fehler = [z for z in ausgabe.splitlines() if z.startswith("FEHLER ")]
        self.assertEqual(lauf.returncode, 0, zeile + "\n" + "\n".join(fehler[:30]))


if __name__ == "__main__":
    unittest.main()
