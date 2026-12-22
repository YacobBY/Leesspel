# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De molen in aflevering 6: kiezels naar de moestuin, en in de nacht krijgt de slaapsteen zijn laatste woord terug: het stuk past, en de blauwe windkrul loopt weer door.
const M := preload("res://erbij6/_modellen.gd")
const Molen := preload("res://plekken/molen/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

static func tabel() -> Dictionary: return M.tabel().merged({"steen_heel": steen_heel})

static func bouw(e) -> void:
	var q: Vector2 = e.p.voxel(222, 264)
	e.ding("kiezels", [["kiezels", "kiezels", {}]], q.x, q.y, {"d": -14, "schaduw": false, "wanneer": ["en", ["niet", "woorden_thuis"], ["lot", "spoor", ["bakkerij", "moestuin"]]]})
	M.vreemd_bord(e, "mutsbord", "dal3", "mutsbord")
	e.bij("slaapsteen", [["steen_heel", "steen_heel", {}], ["steen_poot#0", "steen_heel", {"poot": 1}], ["steen_poot#1", "steen_heel", {"poot": 2}]], {"atlas": "dal6"})

static func gegevens() -> Dictionary:
	return {"staan": {"steen": [68, 99, 3], "gast2": [80, 73, 0]}, "toestanden": {"mutsbord": [{"als": ["niet", "woorden_thuis"], "beeld": "mutsbord_kras"}], "slaapsteen": [{"als": "wind_slaapt", "beeld": "steen_heel"}]}}

const STANDEN := [
	{"naam": "dag", "beeld": {"mutsbord": "mutsbord_kras"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "de nacht bij de steen", "licht": "nacht", "weg": ["kiezels"], "beeld": {"slaapsteen": "steen_poot#1"}, "lamp": ["speler", "steen"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["mol", "steen", "legtB"], ["gans@dons", "gast"], ["konijn@knol", "gast2"]]},
	{"naam": "de wind slaapt", "licht": "nacht", "weg": ["kiezels"], "beeld": {"slaapsteen": "steen_heel"}, "lamp": ["speler", "steen"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["mol", "steen", "blijA"], ["gans@dons", "gast"], ["kangoeroe@bakker", "gast2"]]},
	{"naam": "daarna, overdag", "weg": ["kiezels"], "beeld": {"slaapsteen": "steen_heel"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]}]

## De slaapsteen met het stuk erin. Het stuk is iets lichter, met een naad; er staat weer een heel woord, en de blauwe krul loopt eronderdoor.
## poot 1: het stuk zit er nog niet helemaal in, een brede poot houdt het vast; 2: hij drukt het erin.
static func steen_heel(p := {}) -> Array:
	var v: Array = Molen.slaapsteen()
	var st: Array = Palet.STEEN
	var poot: int = p.get("poot", 0)
	var uit := 3 if poot == 1 else 0                             # zo ver steekt het stuk nog uit, naar rechts (-z)
	for y in 12:
		var half := 8.6 - 0.06 * y
		for z in range(-9, 0):
			var af := absf(z + 0.6 * sin(y * 0.45 + 1.0))
			if af > half: continue
			var diep := 3.4 if af < half - 1.2 else 2.4
			for x in range(-3, 4):
				if absf(x) > diep: continue
				var hap := -2.4 - absf(y - 7.5) * 0.9 - x * 0.35
				if z >= hap: continue
				var k: Color = st[0] if Ruis.punt(z >> 1, y / 3, 9) < 0.7 else st[1]
				if z >= hap - 1.0: k = st[3]
				v.append({"x": x, "y": y, "z": z - uit, "k": k})
	if uit == 0:                                                 # wat er op het stuk staat hoort nu bij de regel: het laatste woord, en de staart van de krul
		for q in [[9, -4], [9, -5], [9, -6], [9, -7]]: Molen._kras(v, q[0], q[1], st[5])
		for q in [[6, 3], [6, 2], [6, 1], [6, 0], [5, -1], [5, -2], [5, -3], [4, -4], [4, -5], [5, -6], [6, -6], [7, -5], [7, -4], [6, -3]]: Molen._kras(v, q[0], q[1], Palet.BLAUW[4])
	if poot > 0:
		var roze := Color("#F2A5AF")
		Vorm.tak(v, Vector3(-2, 8, -21), Vector3(3, 7, -13 - uit), 1.2, Color("#77708E"))
		Vorm.ell(v, 4, 6, -10 - uit, 2.4, 3.2, 2.6, roze, {"e": 2.4})
		for y in [4, 6, 8]: Vorm.bx(v, 4, y, -8 - uit, 2, 1, 2, Color("#FFE6EA"))
	return v
