# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het perron in aflevering 5: een ansicht van de giraf op het pijlbord, post langs het pad, en in de ochtend erna een tulp die knakte van de regen.
const M := preload("res://erbij5/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const WEG := []
const LEVEND := ["kaart_giraf", "tulp_los"]
static func tabel() -> Dictionary: return M.tabel().merged({"kaart_giraf": kaart_giraf, "tulp_los": tulp_los})

static func bouw(e) -> void:
	e.ding("kaart_giraf", [["kaart_giraf", "kaart_giraf", {}], ["kaart_giraf#1", "kaart_giraf", {"beeld": 1}]], 98, 47, {"d": 6, "schaduw": false, "vlak": [234, 196, 36, 36]})
	var q: Vector2 = e.v(207, 338)
	e.ding("tulp_los", [["tulp_los", "tulp_los", {}], ["tulp_los#1", "tulp_los", {"beeld": 1}]], q.x, q.y, {"schaduw": false, "vlak": [189, 314, 36, 34], "als": ["en", "tulp_los", ["niet", "tulp_gevonden"]]})
	q = e.v(125, 335)
	e.ding("brievenhoop", M.hoop(), q.x, q.y, {"schaduw": false, "als": ["niet", "dag_klaar"]})
	e.los_op(q.x, q.y, 0, [["brievenpap", "brievenpap"]])
	M.plas(e, 172, 277)

static func gegevens() -> Dictionary:
	return {"niet_samen": ["plas"], "toestanden": M.hooptoestand(), "grapjes": [M.hoopgrap(), M.plasgrap(),
		{"id": "kaart_giraf", "ding": "kaart_giraf", "geluid": "papier", "zin": "Hoi! Hier boven is het mooi.", "doet": [{"beeld": "kaart_giraf#1", "ms": 900}, {"beeld": "kaart_giraf", "ms": 100}]}]}

const STANDEN := [
	{"naam": "de regen is te laat", "met": ["brievenhoop"], "beeld": {"hoorn": "hoorn_recht"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast"], ["olifant", "gast2"]]},
	{"naam": "avond, regen", "avond": true, "nat": true, "met": ["brievenhoop", "plas"], "beeld": {"hoorn": "hoorn_recht", "brievenhoop": "brievenpap"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast"]]},
	{"naam": "de ochtend erna", "met": ["plas", "tulp_los"], "beeld": {"hoorn": "hoorn_recht"}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast"], ["olifant", "gast2"]]}]

## Een ansicht met een giraf bij het eind van het spoor. 1: hij steekt zijn kop boven de kaart uit.
static func kaart_giraf(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(24, 38, false, Image.FORMAT_RGBA8)
	var o := Vector2i(1, 14)
	for a in 20:
		for h in 16:
			var rand := a in [0, 19] or h in [0, 15]
			var c: Color = Palet.WITHOUT[0]
			if not rand and a > 1 and a < 18 and h > 1 and h < 14:
				c = Palet.BLAUW[0] if h < 7 else (Palet.GRAS[1] if h < 11 else Palet.ZAND[2])
				if h == 12: c = Palet.HOUT[4] if a % 3 == 0 else Palet.STEEN[3]           # rails, tot halverwege
				if h == 12 and a > 12: c = Palet.ZAND[2]
				if a > 13 and h < 5 and Vector2(a - 16, h - 3).length() < 2.0: c = Palet.GEEL[1]
			M._zet(img, o.x + a, o.y + h + a / 4, M.LIJN if rand else c)
	var g := {"g": Palet.GEEL[2], "b": Palet.HERFST[4], "k": M.OOG, "o": Palet.HERFST[4], "r": Palet.ROZE[1]}
	var r: Array = [".o.o..", ".ggg..", "bgkgg.", ".gggrr", ".gb...", ".gg...", ".bg...", ".gg...", ".gb...", "ggggb.", "gbggg.", "ggbgg.", "g.g.g."] if k == 0 else [".o.o..", ".ggg..", "bgkgg.", ".gggrr", ".gb...", ".gg...", ".bg...", ".gg...", ".gb...", ".gg...", ".bg...", ".gg...", ".gg...", ".gb...", "ggggb.", "gbggg.", "ggbgg.", "g.g.g."]
	var t := Teken.vel(r, g, 0, 0)
	img.blend_rect(t.img, Rect2i(Vector2i.ZERO, t.img.get_size()), Vector2i(o.x + 5, o.y + 15 - r.size()))
	for s in [[17, 1], [18, 1], [17, 2], [18, 2]]: M._zet(img, o.x + s[0] - 1, o.y + s[1] + 4, Palet.ROOD[2])
	return Art.Plaat.new(img, 6, -44)

## Een gele tulp, geknakt, vol water. 1: er rolt een druppel uit.
static func tulp_los(p := {}) -> Art.Plaat:
	var img := Image.create_empty(34, 24, false, Image.FORMAT_RGBA8)
	for y in range(12, 24): for x in 34: if Vector2((x - 16) / 15.0, (y - 18) / 4.4).length() < 1.0: img.set_pixel(x, y, Color(0.07, 0.07, 0.47, 0.20))
	var kl := {"e": Palet.GEEL[5], "y": Palet.GEEL[2], "z": Palet.GEEL[1], "Y": Palet.GEEL[3], "w": Palet.WATER[1], "W": Palet.WATER[3], "o": Color.WHITE, "g": Palet.LOOF[3], "G": Palet.LOOF[5], "h": Palet.LOOF[1]}
	var r: Array = ["....e....e....e.............", "...eze..eze..eze............", "...ezzeezzzeezye............", "..eezwwowwwwwwyee...........", "..ezzyWWWWWWWyyYe...........", "..ezyyyyyyyyyyyYe...........", "..ezyyyyzyyyyyYYe.....GG....", "...ezyyyzyyyyYYe....GGhgG...", "...eeyyyzyyyYYeegggGhhgG....", ".....eeyyyyYeeGgggggggG.....", ".......eeeee...GGGGgggggg...", "...................GGGGgggg.", "......................GGGGG."]
	var t := Teken.vel(r, kl, 0, 0)
	img.blend_rect(t.img, Rect2i(Vector2i.ZERO, t.img.get_size()), Vector2i(3, 6))
	if p.get("beeld", 0) == 1: for q in [[4, 9, "o"], [3, 10, "w"], [4, 10, "w"], [3, 11, "W"], [4, 11, "W"], [3, 15, "w"], [3, 16, "W"]]: img.set_pixel(q[0], q[1], kl[q[2]])
	return Art.Plaat.new(img, -17, -18)
