#!/usr/bin/env python3
"""Tests fuer tools/pruefe_kernreinheit.py."""
from __future__ import annotations

import os
import shutil
import sys
import tempfile
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import pruefe_kernreinheit as P  # noqa: E402


class Kernreinheit(unittest.TestCase):

    def setUp(self):
        self.ordner = tempfile.mkdtemp()

    def tearDown(self):
        shutil.rmtree(self.ordner)

    def datei(self, inhalt: str) -> str:
        pfad = os.path.join(self.ordner, "probe.gd")
        with open(pfad, "w", encoding="utf-8") as f:
            f.write(inhalt)
        return pfad

    def test_sauberer_kern(self):
        self.datei('extends RefCounted\nconst X = preload("res://kern/zufall/strom.gd")\n'
                   'func f(a: int) -> int:\n\treturn a + 1  # kein Node, kein randi() hier\n'
                   'var s := "OS.get_name() steht nur im Text"\n')
        self.assertEqual(P.pruefe_ordner(self.ordner), [])

    def test_jeder_verbotene_aufruf_wird_gefunden(self):
        for zeile in ("extends Node", "var x = get_tree()", "if Input.is_action_pressed(\"a\"):",
                      "var n = OS.get_name()", "var f = FileAccess.open(\"x\", 1)",
                      "var t = Time.get_ticks_msec()", "var r = randi()", "var r = randf()",
                      "var g = RandomNumberGenerator.new()", "var d = Daten.k(\"x\")",
                      "var s = load(\"res://x.gd\")", "var p = preload(\"res://ui/x.gd\")"):
            with self.subTest(zeile=zeile):
                self.datei(zeile + "\n")
                self.assertTrue(P.pruefe_ordner(self.ordner), zeile)

    def test_echter_kern_ist_sauber(self):
        if not os.path.isdir(P.KERN):
            self.skipTest("godot/kern/ gibt es noch nicht")
        self.assertEqual(P.pruefe_ordner(), [])


if __name__ == "__main__":
    unittest.main()
