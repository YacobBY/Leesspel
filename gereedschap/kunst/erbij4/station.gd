# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het perron in aflevering 4: de kleine sporen lopen langs de perronrand, en naast de deur hangt een kaart van iemand die op reis is: een trein in de sneeuw.
const N := preload("res://erbij4/_modellen.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const LEVEND := N.LEVEND + ["reiskaart"]
static func tabel() -> Dictionary: return N.tabel().merged({"reiskaart": reiskaart})

static func bouw(e) -> void:
	e.sporen("molspoor", [["mol", [[2, 286], [40, 300], [84, 316], [106, 296], [112, 262], [122, 236], [150, 216], [186, 200], [222, 204], [250, 224], [268, 246]]]], {"wanneer": ["niet", "zon_op"], "vlak": [130, 196, 60, 40], "sterk": 1.15})
	var q: Vector2 = e.p.voxel(62, 131)
	e.ding("reiskaart", [["reiskaart", "reiskaart", {}], ["reiskaart#1", "reiskaart", {"beeld": 1}]], q.x, q.y, {"ver": true, "schaduw": false, "vlak": [48, 116, 28, 30]})

static func gegevens() -> Dictionary:
	return {"samen": [["speler", "maatje", "gast", "gast2"]], "grapjes": [{"id": "reiskaart", "ding": "reiskaart", "geluid": "papier", "doet": [{"beeld": "reiskaart#1", "ms": 300}, {"beeld": "reiskaart", "ms": 200}, {"beeld": "reiskaart#1", "ms": 300}, {"beeld": "reiskaart", "ms": 100}]}]}

const STANDEN := [
	{"naam": "Tinus en Ebbe slapen", "lamp": ["speler", "gast", "gast2"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast"], ["olifant", "gast2"]]},
	{"naam": "Tinus slaapt op je stoep", "lamp": ["speler", "gast2"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["olifant", "gast2"]]},
	{"naam": "de ochtend", "licht": "dag", "weg": ["molspoor"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast"], ["olifant", "gast2"]]}]

## Een prentkaart met een punaise: sneeuw, een rood treintje met een pluim. 1: hij wappert op.
static func reiskaart(p := {}) -> Art.Plaat:
	var rij: Array = ["...r.........", "wwwrRwww.....", "wbbbbbbbwwww.", "wbbbbsbbbbbbw", "wbbbssbbbbbbw", "wbkbbbrrbbbbw", "wrrrgrrrgrrbw", "wnnnnnnnnnnnw", ".wwwnnnnnnnnw", ".....wwwwwwww"]
	if p.get("beeld", 0) == 1: rij = ["...r.........", "wwwrRwww.....", "wbbbbbbbwwww.", "wbbbbsbbbbbbw", "wbbbssbbbbbbw", "wbkbbbrrbbbbw", "wrrrgrrrgrrw.", "wnnnnnnnnWW..", ".wwwwwwWW....", "............."]
	var pl := Teken.vel(rij, {"w": Palet.WITHOUT[0], "W": Palet.WITHOUT[2], "b": Palet.BLAUW[2], "n": Palet.SNEEUW[1], "r": Palet.ROOD[2], "R": Palet.ROOD[4], "k": Palet.GROT[4], "g": Palet.GEEL[2], "s": Palet.SNEEUW[2]})
	var img := Image.create_empty(15, 12, false, Image.FORMAT_RGBA8)               # een randje eromheen, want de muur is ook licht
	for y in 10: for x in 13: if pl.img.get_pixel(x, y).a > 0.5: for q in [[0, 1], [2, 1], [1, 0], [1, 2]]: if y > 0: img.set_pixel(x + q[0], y + q[1], Palet.HOUT[4])
	img.blend_rect(pl.img, Rect2i(0, 0, 13, 10), Vector2i(1, 1))
	return Art.Plaat.new(img, -7, -6)
