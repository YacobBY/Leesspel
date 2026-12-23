# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Komma als ruiter (klein: hij past op een slakkenhuis) en Flap die meerent. Het zijn de dieren van kern/gast, alleen een stukje gedraaid zodat ze van opzij
## naar rechts gaan, en met eigen houdingen erbij.
const Art := preload("res://kern/art.gd")
const Gasten := preload("res://kern/gasten.gd")
const RUITER := {"zit": "zit", "blij": "blijA", "juich0": "juichA", "juich1": "juichB", "houd0": "schrikB", "houd1": "schrikB", "praat0": "praatA", "praat1": "praatB", "wijs": "wijs"}
const FLAP := {"stap0": "loopA", "stap1": "loopM", "stap2": "loopB", "stap3": "loopM", "ren0": "loopM", "ren1": "loopM", "ren2": "loopM", "ren3": "loopM", "zit": "zit",
	"blij0": "blijA", "blij1": "blijB", "praat0": "praatA", "praat1": "praatB", "schrik": "schrikA", "hap0": "hap1", "hap1": "hap2", "juich": "juichA"}

static func platen() -> Dictionary:
	var uit := {}
	var k = load("res://race/komma.gd").new("komma")
	for h: String in RUITER:
		k.nu = h
		uit["komma/" + h] = k.plaat(RUITER[h], 0)
		k._kassen.clear()
	var f = load("res://race/flap.gd").new()
	f.pak = "postbode"
	f.trek = ["vlek", "sproet", "tong"]
	f.C = Gasten.palet("hond")
	f.geg = {"kleuren": f.C}
	for h: String in FLAP:
		f.nu = h
		f._kast = {}
		uit["flap/" + h] = f.plaat(FLAP[h], 0)
	Gasten._gast.clear()                               # anders lekt Godot bij het afsluiten
	return uit
