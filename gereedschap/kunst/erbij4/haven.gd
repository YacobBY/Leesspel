# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De haven in aflevering 4. Op de kade staat het bord van Roest; er stond "boot", er staat nu "bot", met een kale plek. Eronder een rond hoopje, met een groene hoed met een kijkertje erop.
const M := preload("res://erbij/_modellen.gd")
const N := preload("res://erbij4/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const LEVEND := N.LEVEND + ["hoed4"]
static func tabel() -> Dictionary: return N.tabel().merged({"botbord": botbord, "botbordvorm": vorm})

static func bouw(e) -> void:
	var b: Array = []
	for q: Array in [["botbord", {}], ["botbord_hoed", {"hoed": true}], ["botbord#1", {"glans": 1}], ["botbord#2", {"glans": 2}]]: b.append([q[0], "botbord", q[1]])
	e.ding("botbord", b, 52, 59, {"atlas": "dal4", "schaduw": ["botbordvorm"]})

static func gegevens() -> Dictionary:
	return {"staan": {"gast2": [61, 87, 0]}, "blok_ook": ["botbord"], "samen": [["speler", "maatje", "gast", "gast2"]],
		"grapjes": [{"id": "botbord", "ding": "botbord", "geluid": "tinkel", "doet": [{"schud": 1}, {"beeld": "botbord#1", "ms": 260}, {"beeld": "botbord#2", "ms": 260}, {"beeld": "botbord", "ms": 100}]}]}

const STANDEN := [
	{"naam": "Roest vaart in zijn slaap", "beeld": {"botbord": "botbord_hoed"}, "lamp": ["speler", "gast", "gast2"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"], ["poes@dommel", "gast2"]]},
	{"naam": "Flap wil het bot", "lamp": ["speler", "gast"], "beeld": {"botbord": "botbord"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast"]]},
	{"naam": "na het slot", "licht": "dag", "beeld": {"botbord": "botbord"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"]]},
	{"naam": "lente", "licht": "dag", "jaar": "lente", "beeld": {"botbord": "botbord"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"]]}]

static func vorm(_p := {}) -> Array:
	var v: Array = []
	for x in [-8, 7]:
		Vorm.bx(v, x, 0, 0, 2, 24, 2, Palet.HOUT[4])
		Vorm.bx(v, x, 24, 0, 2, 1, 2, Palet.HOUT[2])
	Vorm.bx(v, -10, 11, 2, 21, 11, 1, Palet.HOUT[1])
	Vorm.verf(v, -10, 10, 11, 11, 2, 2, Palet.HOUT[3])
	Vorm.verf(v, -10, 10, 21, 21, 2, 2, Palet.HOUT[0])
	Vorm.verf(v, -10, 10, 16, 16, 2, 2, Palet.HOUT[2])
	for q in [[-9, 20], [9, 20], [-9, 12], [9, 12]]: Vorm.verf(v, q[0], q[0], q[1], q[1], 2, 2, Palet.HOUT[5])
	Vorm.bx(v, 11, 14, 2, 2, 5, 1, Palet.HOUT[1])                                # het bord is een pijl: naar de boot, of naar de vis
	Vorm.bx(v, 13, 15, 2, 1, 3, 1, Palet.HOUT[1])
	return v

## Het bord met twee regels streepjes; halverwege de eerste regel een kale plek waar een letter zat. hoed: hij ligt op het hoopje; glans 1, 2. In de linker poot een krasje: een poot en een hart.
static func botbord(p := {}) -> Art.Plaat:
	var img := Image.create_empty(70, 80, false, Image.FORMAT_RGBA8)
	var glans: int = p.get("glans", 0)
	# vlak naar +z: rechts in beeld loopt het een halve pixel per pixel omlaag. (x voxel, hoogte y) -> pixel vanaf het voetpunt
	var zet := func(px: int, rij: int, dy: int, c: Color) -> void: img.set_pixel(35 + px, 60 + roundi((px + 6) / 2.0) + 3 - rij * 2 + dy, c)
	for r: Array in [[20, [[-24, 8], [-13, 14]]], [15, [[-24, 14], [-7, 8], [4, 10]]]]:
		for w: Array in r[1]:
			for i in int(w[1]):
				var licht := posmod(i * 5 + int(r[0]) * 3 + glans * 4, 13)
				for dy in 3: zet.call(w[0] + i, r[0], dy, Palet.GEEL[0] if licht == 0 and dy < 2 else (Palet.GEEL[3] if licht in [1, 12] else Palet.HOUT[5]))
	for i in 6: for dy in 4: zet.call(3 + i, 20, dy, Palet.HOUT[0])               # de kale plek
	var hoop: Array = []
	for x in range(-6, 7):
		for z in range(-5, 6):
			var d := Vector2(x / 6.0, z / 5.0).length()
			if d > 1.0: continue
			var h := maxi(1, roundi((1.0 - d * d) * 4.8 + Ruis.punt(x, z, 3) - 0.4))
			for y in range(maxi(0, h - 2), h): hoop.append({"x": x, "y": y, "z": z, "k": Palet.AARDE[1 + Ruis.heel(x >> 1, (z >> 1) + y * 3, 5) % 3]})
	var lijst: Array = [[Art.bak(vorm()), 0, 0], [Art.Plaat.new(img, -35, -60), 0, 0], [Teken.vel(["a.a.a", ".aaa.", ".aaa.", ".....", ".a.a.", ".aaa.", "..a.."], {"a": Palet.HOUT[1]}, 0, 0), -18, -8], [Art.bak(hoop), 2, 12]]
	if p.get("hoed", false):
		var bezig: Array = Jaar.bezig                                              # de hoed ligt er net: daar ligt geen sneeuw op, op het bord wel
		if not bezig.is_empty(): Jaar.bezig = ["hoed4", {}]
		lijst.append([Art.bak(hoed()), 2, 7])
		Jaar.bezig = bezig
	return M.samen(lijst)

## Een groene hoed met een koperen kijkertje op de rand.
static func hoed() -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 6.2, 1, Palet.NAALD[3])
	Vorm.ell(v, 0, 1, 0, 4.0, 5.6, 4.0, Palet.NAALD[2], {"e": 2.3, "ymin": 1})
	Vorm.cil(v, 0, 1, 0, 4.1, 1, Palet.GEEL[3])
	Vorm.tak(v, Vector3(3, 2, 4), Vector3(9, 4, 4), 0.9, M.KOPER[2])
	Vorm.bx(v, 9, 3, 3, 1, 3, 3, M.KOPER[1])
	Vorm.bx(v, 10, 4, 4, 1, 1, 1, Palet.WATER[1])
	return v
