# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De markt na aflevering 6: de mat van Dons is heel, de S staat weer op het stoeltje, en wat er uit je sneeuwdier kwam.
const M := preload("res://erbij6/_modellen.gd")
const Markt := preload("res://plekken/markt/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT

const LEVEND := ["mussennest"]
const REGELS := {"alle": {"kaal": ["mat6"]}}

static func tabel() -> Dictionary:
	return M.tabel().merged({"mat6": mat, "zonnebloem6": zonnebloem, "belboom": belboom, "mussennest": mussennest})

static func bouw(e) -> void:                                      # het verhaal speelt op plekken/markt_wit; dit is wat daarna op de gewone markt blijft staan
	var q: Vector2 = e.p.voxel(84, 283)
	e.ding("mat", [["mat_heel", "mat6", {}], ["mat_heel#1", "mat6", {"glans": 1}], ["mat_heel#2", "mat6", {"glans": 2}]], q.x, q.y, {"atlas": "dal6", "d": -12, "schaduw": false})
	e.ding("uit_buik", [["buik_zaadje", "zonnebloem6", {}], ["buik_zaadje#1", "zonnebloem6", {"beeld": 1}], ["buik_zaadje#2", "zonnebloem6", {"beeld": 2}], ["buik_bel", "belboom", {}], ["buik_bel#1", "belboom", {"beeld": 1}], ["buik_bel#2", "belboom", {"beeld": 2}],
		["buik_koek", "mussennest", {}], ["buik_koek#1", "mussennest", {"beeld": 1}], ["buik_koek#2", "mussennest", {"beeld": 2}], ["buik_koek#3", "mussennest", {"beeld": 3}]], 104, 62, {"atlas": "dal6", "schaduw": ["zuil", {"r": 1.4, "h": 26, "bol": 6.0}], "blok": [101, 59, 108, 66]})
	e.ding("stoeltje", [["stoeltje_s", "stoeltje_s", {}]], 77, 62, {"atlas": "dal6", "d": -12, "blok": [73, 58, 81, 66], "schaduw": ["stoeltje", {}]})

static func gegevens() -> Dictionary:
	return {"blok_ook": ["uit_buik", "stoeltje"], "toestanden": {"uit_buik": [{"als": ["dal", "buik", "bel"], "beeld": "buik_bel"}, {"als": ["dal", "buik", "koek"], "beeld": "buik_koek"}, {"beeld": "buik_zaadje"}]}}

const STANDEN := [
	{"naam": "wat blijft", "beeld": {"uit_buik": "buik_koek"}, "weg": ["kopje"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"]]}]

# ------------------------------------------------------------------ modellen

## De mat van Dons: gevlochten, met franje. leeg: kaal met een krasje in de rand; soep: drie woordstenen erop; anders glinsterende streepjes (glans 0 tot 2).
static func mat(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "")
	var v: Array = []
	for x in range(-6, 7):
		for z in range(-11, 12):
			var c: Color = Palet.ZAND[3 if (x + (z / 2)) % 2 else 2]
			if absi(x) == 6 or absi(z) >= 10: c = Palet.MINT[3]
			elif absi(x) == 5 or absi(z) == 9: c = Palet.ZAND[1]
			if absi(z) == 11: c = Palet.ZAND[1] if x % 2 else Palet.ZAND[4]
			v.append({"x": x, "y": 0, "z": z, "k": c})
	if stand == "":
		var g: int = p.get("glans", 0)
		for r: Array in [[-2, [[-7, -4], [-2, 3], [5, 7]]], [2, [[-6, -1], [1, 6]]]]:
			for w: Array in r[1]:
				for z in range(w[0], w[1] + 1):
					for dx in 2: Vorm.verf(v, r[0] + dx, r[0] + dx, 0, 0, z, z, Palet.GEEL[0] if posmod(z * 2 + g * 3 + r[0], 9) == 0 else Palet.HOUT[5])
	if stand == "leeg":
		for q in [[3, -8], [3, -6], [4, -7], [5, -7], [3, -3], [3, -1], [4, -3], [4, -2], [4, -1], [5, -2]]: Vorm.verf(v, q[0], q[0], 0, 0, q[1], q[1], Palet.HOUT[4])
	if stand == "soep":
		M.steen(v, 0, 7, "rond", 0, 1)
		M.steen(v, 0, -1, "zacht", 0, 1)
		M.steen(v, 0, -8, "hoekig", 1, 1)
	return M.op_schaduw(Art.bak(v), [Vector2(-10, 5), Vector2(8, -3)], Vector2(16, 9))

## De zonnebloem die uit het zaadje kwam: zo hoog als de put. 1 en 2: hij buigt.
static func zonnebloem(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(70, 118)
	var top := Vector2([38, 27, 17][k], [24, 27, 36][k])
	t.slinger([[36, 114], [37, 84], [36 - k * 1.5, 56], [top.x + 1, top.y + 6]], 4.4, Palet.LOOF, {"toon": 4})
	for q in [[37, 96, 14, -1], [36, 82, 15, 1], [36 - k, 66, 12, -1], [36 - k * 2, 54, 10, 1]]:
		var s: float = q[3]
		t.vh([[q[0], q[1]], [q[0] + s * q[2] * 0.5, q[1] - 7], [q[0] + s * q[2], q[1] - 2], [q[0] + s * q[2] * 0.7, q[1] + 4]], Palet.LOOF, {"toon": 2 if s > 0 else 3})
		t.st([[q[0] + s * 2, q[1] - 1], [q[0] + s * q[2] * 0.75, q[1] - 2]], 1, [Palet.LOOF[4]], {"lijn": false, "glad": true})
	for i in 14:
		var h := TAU * i / 14.0
		t.ov(top.x + cos(h) * 13.0, top.y + sin(h) * 13.0, 6.4, 3.6, Palet.GEEL, {"toon": 2 + i % 2, "hoek": rad_to_deg(h)})
	for i in 14:
		var h := TAU * (i + 0.5) / 14.0
		t.ov(top.x + cos(h) * 10.5, top.y + sin(h) * 10.5, 5.4, 3.0, Palet.GEEL, {"toon": 1, "hoek": rad_to_deg(h)})
	t.ov(top.x, top.y, 9.5, 9.5, Palet.AARDE, {"toon": 4, "bol": true})
	t.verf(Rect2i(int(top.x) - 9, int(top.y) - 9, 19, 19), func(x: int, y: int, c: Color): return Palet.AARDE[2] if (x + y) % 3 == 0 and (x - y) % 3 == 0 and Vector2(x - top.x, y - top.y).length() < 7.5 else c)
	t.ov(37, 114, 9, 2.8, Palet.AARDE, {"toon": 3})
	t.zet(26, 109, ["g..g", "gGgG", ".GG."])
	t.zet(43, 110, ["g..g", "gGgG", ".GG."])
	return Art.Plaat.new(t.klaar(), -37, -114)

## Het belletje: de tak werd een boompje, en het belletje hangt er nog. 1 en 2: het luidt.
static func belboom(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.tak(v, Vector3(0, 0, 0), Vector3(1, 13, 0), 1.0, Palet.HOUT[4])
	Vorm.tak(v, Vector3(1, 10, 0), Vector3(8, 16, -6), 0.4, Palet.HOUT[4])
	Vorm.tak(v, Vector3(0, 12, 0), Vector3(-4, 17, 4), 0.4, Palet.HOUT[4])
	Vorm.loof(v, 0, 21, 1, 6.6, 5.6, 6.6, Palet.LOOF, {"zaad": 4, "licht": 0.05})
	Vorm.loof(v, 6, 19.5, -6, 4.2, 3.6, 4.2, Palet.LOOF, {"zaad": 7, "licht": 0.1})
	for q in [[-3, 0, 2], [3, 0, 3], [2, 0, -3]]: Vorm.ell(v, q[0], 0.6, q[2], 2.0, 1.4, 2.0, Palet.GRAS[3])
	var t := Penseel.new(28, 30)
	var dx: float = [0, -4, 4][k]
	t.st([[14, 0], [14 + dx * 0.5, 10]], 1.2, [Palet.ROOD[2]], {"lijn": false, "glad": true})
	t.vh([[14 + dx * 0.5 - 2, 9], [14 + dx * 0.5 + 2, 9], [14 + dx + 6.5, 21], [14 + dx - 6.5, 21]], Palet.GEEL, {"toon": 2})
	t.ov(14 + dx, 21, 7.4, 2.0, Palet.GEEL, {"toon": 3})
	t.ov(14 + dx * 1.7, 23.6, 2.0, 2.0, Palet.GEEL, {"toon": 4})
	return M.samen([[Art.bak(v), 0, 0], [Art.Plaat.new(t.klaar(), -14, 0), 25, -25]])

## Het nest in het gras: drie dikke mussen op de rand. 1 een zingt, 2 en 3 ze vliegen op.
static func mussennest(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for x in range(-11, 12):
		for z in range(-11, 12):
			var d := Vector2(x, z).length()
			if d > 10.4: continue
			var h: int = 5 if d > 6.4 else 2
			if d > 9.2: h = 3
			for y in h: v.append({"x": x, "y": y, "z": z, "k": [Palet.HOUT[4], Palet.HOUT[3], Palet.ZAND[4], Palet.HOUT[5]][Ruis.heel((x + z) >> 1, y + (x - z), 5) % 4] if d > 6.4 else Palet.ZAND[3]})
	for i in 14:
		var h := TAU * i / 14.0
		Vorm.bx(v, cos(h) * 11.0, 0, sin(h) * 11.0, 1, 2 + i % 3, 1, Palet.GRAS[3 + i % 3])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	var mus := func(vlucht: bool, zingt: bool, links: bool) -> Art.Plaat:
		var t := Penseel.new(26, 24)
		var b := [Color("#D9A877"), Color("#C08D62"), Color("#A27150"), Color("#835A45")]
		if vlucht: t.ov(9, 6, 4.0, 7, b, {"toon": 2, "hoek": -30.0})
		t.vh([[1, 12], [7, 13], [7, 17], [2, 15]], b, {"toon": 3})
		t.ov(13, 14, 8.0, 7.2, b, {"toon": 1, "bol": true})
		t.ov(15.5, 17, 5.0, 4.0, WIT, {"toon": 1, "lijn": false})
		t.ov(17, 9, 5.2, 4.8, b, {"toon": 2, "bol": true})
		t.ov(19, 11.2, 2.6, 2.0, WIT, {"toon": 0, "lijn": false})
		t.vh([[21.4, 8], [25.4, 9.6 if not zingt else 7.4], [21.4, 11]], Palet.GEEL, {"toon": 3})
		t.stip([[18, 8], [18, 9], [19, 8], [19, 9]], M.OOG)
		t.stip([[19, 8]], WIT[0])
		t.ov(10, 14, 4.6, 3.4, b, {"toon": 3, "hoek": 20.0} if not vlucht else {"toon": 2, "hoek": 60.0})
		var img := t.klaar()
		if links: img.flip_x()
		return Art.Plaat.new(img, -13, -22)
	var waar: Array = [[-19, 2, true], [2, 8, false], [19, -2, false]] if k < 2 else ([[-26, -16, true], [0, -22, false], [24, -20, false]] if k == 2 else [[-40, -44, true], [4, -56, false], [38, -48, false]])
	for i in 3: lijst.append([mus.call(k >= 2, k == 1 and i == 1, waar[i][2]), waar[i][0], waar[i][1]])
	return M.samen(lijst)

