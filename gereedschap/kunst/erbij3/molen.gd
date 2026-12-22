# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De molen in aflevering 3: het bord van Dot waar "muts" stond en nu "mus" staat, met het ronde hoopje eronder, en de zes mussen die komen zodra je het leest.
const N := preload("res://erbij3/_modellen.gd")
const Fig3 := preload("res://kern/figuren3.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const LEVEND := ["mussen"]
const REGELS := {"winter": {"dun": {"mutsbord": 0.8}}}

static func tabel() -> Dictionary: return {"mutsbord": mutsbord, "bordvorm": bordvorm, "mussen": mussen, "niets": N.M.niets}

static func bouw(e) -> void:
	e.ding("mutsbord", [["mutsbord_hoed", "mutsbord", {"hoed": true}], ["mutsbord", "mutsbord", {}], ["mutsbord#1", "mutsbord", {"glans": 1}], ["mutsbord#2", "mutsbord", {"glans": 2}]], 99, 57, {"atlas": "dal3", "later": "mutsbord", "schaduw": ["bordvorm"], "blok": [96, 48, 104, 68]})
	for q: Array in [["mussen_bord", 99, 57, 1.0], ["mussen_wiek", 58.5, 70, 9.0], ["mussen_steen", 75, 125.5, 1.0]]:
		e.ding(q[0], [["leeg", "niets", {}], [q[0] + "#0", "mussen", {"waar": q[0], "beeld": 0}], [q[0] + "#1", "mussen", {"waar": q[0], "beeld": 1}], [q[0] + "#2", "mussen", {"waar": q[0], "beeld": 2}]], q[1], q[2], {"d": q[3], "schaduw": false})

static func gegevens() -> Dictionary:
	return {"staan_blijft": {"gast": [95, 82.5, 3]}, "blok_ook": ["mutsbord"], "niet_samen": ["mussen_bord", "mussen_wiek", "mussen_steen"]}

const ZIT := {"mussen_bord": "mussen_bord#1", "mussen_wiek": "mussen_wiek#1", "mussen_steen": "mussen_steen#2"}
const LAND := {"mussen_bord": "mussen_bord#0", "mussen_wiek": "mussen_wiek#0", "mussen_steen": "mussen_steen#0", "mutsbord": "mutsbord#1"}
const STANDEN := [
	{"naam": "een bord met een foutje", "kleur": "goud", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["poes@molenaar", "gast"]]},
	{"naam": "zes mussen landen", "kleur": "rood", "beeld": LAND, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["poes@molenaar", "gast", "schrikA"]]},
	{"naam": "en blijven zitten", "kleur": "roze", "beeld": ZIT, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["poes@molenaar", "gast"]]},
	{"naam": "winteravond", "jaar": "winter", "avond": true, "beeld": {"mutsbord": "mutsbord"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["poes@molenaar", "gast"]]}]

## Het bord op een paal, met een puntdakje van twee latjes. In de paal een krasje (een poot en een hart).
static func bordvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 2, 25, 2, HOUT[4])
	for y in [3, 9]: Vorm.verf(v, 0, 1, y, y, 0, 1, HOUT[5])
	Vorm.bx(v, 1, 10, -8, 1, 13, 18, HOUT[3])
	Vorm.bx(v, 2, 10, -8, 1, 13, 18, HOUT[1])
	for y in [14, 18]: Vorm.verf(v, 2, 2, y, y, -8, 9, HOUT[2])
	Vorm.verf(v, 2, 2, 10, 10, -8, 9, HOUT[3])
	Vorm.verf(v, 2, 2, 22, 22, -8, 9, HOUT[0])
	for q in [[21, -7], [21, 8], [11, -7], [11, 8]]: Vorm.verf(v, 2, 2, q[0], q[0], q[1], q[1], HOUT[5])
	for z in range(-10, 12):
		var h := 28 - roundi(absf(z - 0.5) * 0.5)
		Vorm.bx(v, -1, h, z, 5, 1, 1, Palet.BLAUW[3] if absi(z) % 3 else Palet.BLAUW[4])
		if h > 23 and absi(z) < 9: Vorm.bx(v, 1, 23, z, 1, h - 23, 1, HOUT[2])
	return v

## Het hele bord: twee regels streepjes, een kale plek waar een letter zat, het hoopje, en met `hoed` de hoge hoed die erop staat.
static func mutsbord(p := {}) -> Art.Plaat:
	var g: int = p.get("glans", 0)
	var lijst: Array = [[Art.bak(bordvorm()), 0, 0]]
	lijst.append([N.woorden("x", 5, -33, [[-15, 0, 9], [-4, 0, 5], [3, 0, 10]], HOUT[5], 3, g), 0, 0])
	lijst.append([N.woorden("x", 5, -25, [[-15, 0, 5], [-8, 0, 7], [6, 0, 6]], HOUT[5], 3, g), 0, 0])
	lijst.append([Teken.vel(["..aa", "aaaa", "aaaa", "aa.."], {"a": HOUT[0]}, 6, -28), 0, 0])                # hier zat de t
	lijst.append([N.krasje(HOUT[1]), 0, -3])
	var hoop: Array = _hoop()
	if p.get("hoed", false):
		Vorm.cil(hoop, 0, 6, 0, 6.6, 1, Palet.GROT[4])
		Vorm.cil(hoop, 0, 7, 0, 4.0, 10, Palet.GROT[4], 4.6)
		Vorm.verf(hoop, -9, 9, 8, 9, -9, 9, Palet.ROOD[2])
		Vorm.verf(hoop, -9, 9, 16, 16, -9, 9, Palet.GROT[3])
	lijst.push_front([Art.bak(hoop), -27, 6])
	return N.M.samen(lijst)

static func _hoop() -> Array:
	var v: Array = []
	for x in range(-6, 7):
		for z in range(-6, 7):
			var d := Vector2(x, z).length() / 5.4
			if d > 1.0 + (Ruis.punt(x, z, 4) - 0.5) * 0.22: continue
			var g := Vector2(x - 0.6, z - 0.6).length()
			var h := maxi(1, roundi((1.0 - d * d) * 6.6 + (Ruis.punt(x, z, 6) - 0.5) * 1.3))
			if g < 2.6: h = maxi(1, h - 2)
			for y in range(maxi(0, h - 3), h): v.append({"x": x, "y": y, "z": z, "k": Color("#59413F") if g < 2.6 else (Palet.AARDE[0] if g < 3.6 and y == h - 1 else Palet.AARDE[1 + Ruis.heel(x >> 1, (z >> 1) * 5 + y, 3) % 3])})
	for q in [[-7, 2], [5, 5], [3, -7], [-3, 6]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, Palet.AARDE[2])
	return v

## Mussen op hun plek, in px vanaf het voetpunt van wat eronder staat. beeld 0: ze landen, 1: ze zitten, 2: een kijkt en een pikt.
static func mussen(p := {}) -> Art.Plaat:
	var k: int = p.beeld
	var lijst: Array = []
	for q: Array in {"mussen_bord": [[-15, -47, 0], [3, -57, 3], [21, -50, 0]], "mussen_wiek": [[62, -60, 3]], "mussen_steen": [[-8, -63, 0], [9, -57, 3]]}[p.waar]:
		var i: int = lijst.size()
		var h: int = [i % 2, 2, [3, 4, 2][i % 3]][k]
		lijst.append([Fig3.mus3({"beeld": h, "r": q[2]}), q[0] + ([(-6 if q[2] == 0 else 6), 0, 0][k]), q[1] - [9 + i * 4, 0, 0][k]])
	return N.snij(N.M.samen(lijst))
