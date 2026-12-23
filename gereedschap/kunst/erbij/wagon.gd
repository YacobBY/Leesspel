# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op de wagon pas later staat. Al het beeld zit in de atlas van de plek zelf (plekken/wagon); hier staat alleen waar het komt.
const Art := preload("res://kern/art.gd")
const W := [61, 58]
## Alles wat bij de wagon zelf hoort. In het slot komt hij het zijspoor op rollen: dan ligt over de plek een lapje zonder wagon (`spoor_kaal`), en rijdt
## `wagon_rolt_<kleur van de deur>` erover: dezelfde wagon, met alles erin, als een plaat. Het trapje staat al klaar.
const VAST := ["wagonhuis", "wagondak", "haken"]
const LOS := ["raam", "gordijn", "plank", "hoorntje", "bed", "spiegel", "klompje", "lamp", "deur", "naambord", "pijp", "pluim", "wiel"]
const LAPJES := [["spoor_kaal", ["model/wagonhuis", "model/wagondak", "model/haken"] + LOS, "afl2", "wagon_komt"]]

const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")

static func tabel() -> Dictionary: return {"uithang": uithang}

## Een houten bordje aan twee kettinkjes onder de dakrand, bij het trapje: een slak, een sok of een laars, zoals het kind de wagon noemde. beeld 1, 2: het wiegt.
static func uithang(p := {}) -> Art.Plaat:
	var h: Array = Palet.HOUT
	var kl := {"r": h[5], "h": h[1], "l": h[0], "d": h[3], "k": Palet.STEEN[4], "o": Color("#6B5876"), "w": Palet.WITHOUT[0], "b": Palet.HERFST[3], "B": Palet.HERFST[4], "c": Palet.HERFST[1], "g": Palet.GEEL[1], "G": Palet.GEEL[3],
		"m": Palet.MINT[1], "M": Palet.MINT[3], "p": Palet.ROZE[2], "a": Palet.BLAUW[2], "A": Palet.BLAUW[4], "R": Palet.ROOD[2], "D": Palet.ROOD[3]}
	var in_: Array = {
		"slak": ["..bbbb....o.o", ".bccccb...o.o", "bccbbccb..mmm", "bcbccbcb..mom", "bcbccbcb.mmmm", "bccbccbmmmmmM", ".bBccBmmmmmM.", "MMMMMMMMMMM.."],
		"sok": ["....RRRRR....", "....wwwww....", "....RRRRR....", "....aaaaa....", "....wwwww....", "...aaaaaa....", "wwaaaaaaA....", "wwwaaaAA....."],
		"laars": ["...gggggg....", "...GggggG....", "....ggggG....", "....ggggG....", "....ggggG....", "..ggggggG....", ".ggggggGG....", ".oooooooo...."]}[p.get("teken", "slak")]
	var rij: Array = ["...k.........k...", "...k.........k...", "...k.........k...", "rrrrrrrrrrrrrrrrr", "rlllllllllllllllr"]
	for s: String in in_:
		var r := "rh"
		for i in 13: r += s[i] if i < s.length() and s[i] != "." else "h"
		rij.append(r + "hr")
	rij.append_array(["rdddddddddddddddr", "rrrrrrrrrrrrrrrrr"])
	var pl := Teken.vel(rij, kl, -8, 0)
	var scheef: int = [0, 1, -1][p.get("beeld", 0)]
	if scheef == 0: return pl
	var img := Image.create_empty(pl.img.get_width() + 2, pl.img.get_height(), false, Image.FORMAT_RGBA8)      # het wiegt: onderaan een pixel opzij
	for y in pl.img.get_height(): for x in pl.img.get_width():
		var c := pl.img.get_pixel(x, y)
		if c.a > 0.0: img.set_pixel(x + 1 + (scheef if y > 7 else 0), y, c)
	return Art.Plaat.new(img, pl.dx - 1, pl.dy)

static func _heel(e, deur: String) -> Art.Plaat:
	var img := Image.create_empty(e.p.b, e.p.h, false, Image.FORMAT_RGBA8)
	var lijst: Array = []
	for s: Array in e.p._spullen: if s[0] in VAST: lijst.append([-1e4 + s[1] + s[2] + s[3].get("d", 0.0), e.p._plaat(s[0], s[3].get("p", {})), e.p.pixel(s[1], s[2], s[3].get("y", 0.0))])
	for d: Dictionary in e.p.dingen:
		var naam: String = {"deur": deur, "naambord": "naambord_leeg"}.get(d.id, d.beeld[0])
		if d.id in LOS: lijst.append([d.x + d.z + d.d, e.p.platen.get(naam, e.p.platen.get(naam + "#0")), e.p.pixel(d.x, d.z, d.y)])
	lijst.sort_custom(func(a, b): return a[0] < b[0])
	for l: Array in lijst:
		var q: Image = l[1].img.duplicate()
		q.convert(Image.FORMAT_RGBA8)
		img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), l[2] + Vector2i(l[1].dx, l[1].dy))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

## De heg met steeds minder blad: plukjes van een paar pixels zijn weg, van rechts naar links (daar komt de wind vandaan).
static func _kaler(heg: Art.Plaat, k: int) -> Art.Plaat:
	if k == 0: return heg
	var img: Image = heg.img.duplicate()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a == 0.0: continue
			var weg := [0.0, 0.42, 0.80][k] as float + (float(x) / img.get_width() - 0.5) * 0.5
			if Ruis.punt((x + (y >> 2) % 3) / 4, y / 3, 71) < weg: img.set_pixel(x, y, Color(0, 0, 0, 0))
	return Art.Plaat.new(img, heg.dx, heg.dy)

static func bouw(e) -> void:
	if e.jaar == "herfst" or e.jaar == "":
		var hoek: Vector2i = e.p.pixel(W[0], W[1], 0)
		for k in ["goud", "rood", "roze"]:
			var pl := _heel(e, "deur_" + k)
			e._leg("afl2", "wagon_rolt_" + k, Art.Plaat.new(pl.img, pl.dx - hoek.x, pl.dy - hoek.y), hoek, {})
		# De heg waar je in wakker werd was al die tijd deze wagon: hij rolt eroverheen het zijspoor op, en dan waait het blad eraf (heg_rolt#1, #2 zijn steeds kaler).
		var heg: Art.Plaat = load("res://plekken/heg/modellen.gd").heg_rolt()
		for k in 3: e._leg("afl2", "heg_rolt#%d" % k, _kaler(heg, k), hoek, {})
		e.dingen.append({"id": "heg_over", "atlas": "afl2", "plaat": "leeg", "x": W[0], "z": W[1], "y": 0, "d": 24, "ver": false, "beeld": ["leeg"], "ms": 200, "lus": false, "als": "wagon_komt"})
		e._leg("afl2", "leeg", Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0), hoek, {})
		e.dingen.append({"id": "wagon_rolt", "atlas": "afl2", "plaat": "leeg", "x": W[0], "z": W[1], "y": 0, "d": 20, "ver": false, "beeld": ["leeg"], "ms": 200, "lus": false, "als": "wagon_komt"})
	for w: String in ["slak", "sok", "laars"]:                       # welk van de drie er hangt zegt `{wagon.2#}`
		e.ding("uithang", [["uithang_%s#0" % w, "uithang", {"teken": w}], ["uithang_%s#1" % w, "uithang", {"teken": w, "beeld": 1}], ["uithang_%s#2" % w, "uithang", {"teken": w, "beeld": 2}]], 101, 60, {"atlas": "dal", "y": 27, "d": 40, "blok": false, "schaduw": false})
		if w != "slak": e.dingen.pop_back()
	e.eigen("steen", ["steen_buiten"], W[0] - 27, W[1] + 2, {"y": 27, "d": 3, "als": "slot_klaar"})
	e.eigen("blikje_plank", ["blikje_plank"], W[0] - 27, W[1] - 3, {"y": 27, "d": 3, "als": "slot_klaar"})
	e.eigen("klusser", ["klusser#0"], 120, 60, {"y": 33, "d": 2, "als": ["en", "slot_klaar", ["niet", ["grapje", "wagon/klusser"]]]})
	e.eigen("snor", ["snor"], 119, 77, {"y": 0, "als": ["en", ["grapje", "wagon/klusser"], ["niet", "snor_gepakt"]]})
	e.eigen("bladkring", ["bladkring#0", "bladkring#1", "bladkring#2", "bladkring#3"], 92, 96, {"d": 24, "ms": 230, "als": ["dal", "bord2", "blad"]})

static func gegevens() -> Dictionary:
	return {"niet_samen": ["snor", "bladkring", "wagon_rolt", "heg_over", "spoor_kaal"], "grapjes": [
		{"id": "klusser", "ding": "klusser", "geluid": "klop", "zin": "Ik ben de klusser. Ik klus. Niet storen.",
			"doet": [{"schud": 1}, {"beeld": "klusser#0", "ms": 1200}, {"geluid": "oei"}, {"beeld": "klusser#1", "ms": 700}, {"schuif": [-12, 84], "ms": 300}, {"geluid": "plof"}, {"beeld": "klusser#2", "ms": 600}, {"geluid": "schuiffluit_neer"}, {"schuif": [0, 6], "ms": 260}, {"deeltjes": "stof"}, {"weg": true}]}]}
