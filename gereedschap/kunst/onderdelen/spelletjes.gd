# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld van het blad Spelletjes (spel/schermen/spelletjes): spel/beeld/spelletjes.png + .json, in het pakket p-spelletjes.   bak.sh spelletjes
##   kop/das              Rem, voor zijn kaart: zijn eigen vel zit in een ander pakket
##   pakje                een cadeautje op de kaart van een spel dat het kind nog niet uitspeelde
##   speelkist#0..3       de kist bij de wagon; het vlaggetje wuift. De schaduw zit doorschijnend in de plaat, zoals in erbij/_bouw.gd
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const Dier := preload("res://kern/dier.gd")
const Penseel := preload("res://tas/penseel.gd")
const DAMP := Color(0.07, 0.07, 0.47, 0.22)

static func bak(uit: String) -> void:
	var platen := {"kop/das": Dier.laad("das").plaat("rust", 0)}
	platen["pakje"] = _pakje()
	for i in 4: platen["speelkist#%d" % i] = _met_schaduw(kist(i))
	var at := Teken.atlas(platen, 256)
	Teken.bewaar(at[0], uit + "/spelletjes.png")
	load("res://kern/bak.gd")._schrijf(uit + "/spelletjes.json", {"platen": at[1]})

static func _pakje() -> Art.Plaat:
	var t := Penseel.new(26, 26)
	t.bk(4, 11, 22, 23, Palet.ROZE, {"toon": 1})
	t.bk(3, 8, 23, 13, Palet.ROZE, {"toon": 0})
	t.bk(11, 8, 15, 23, Palet.GEEL, {"toon": 2, "lijn": false})
	for s: float in [-1.0, 1.0]: t.vh([[13, 8], [13 + s * 7, 2], [13 + s * 8, 7]], Palet.GEEL, {"toon": 1})
	t.ov(13, 7.5, 1.8, 1.8, Palet.GEEL, {"toon": 3})
	var img := t.klaar()
	return Art.Plaat.new(img, -img.get_width() / 2, -img.get_height() / 2)

## Een open kist vol spelletjes: een muts van Wolle, het potlood van Komma, een stok van Flap met een vlaggetje eraan.
static func kist(i: int) -> Array:
	var v: Array = []
	var m := Palet.LILA
	Vorm.bx(v, -6, 0, -3, 13, 7, 8, m[2])
	for x in [-6, 6]: Vorm.verf(v, x, x, 0, 6, 4, 4, Palet.GEEL[3])                              # koperen hoeken
	Vorm.verf(v, -6, 6, 0, 0, -3, 4, Palet.HOUT[4])
	Vorm.verf(v, -6, 6, 6, 6, -3, 4, Palet.HOUT[2])
	Vorm.verf(v, -5, 5, 6, 6, -2, 3, Palet.LILA[5])                                              # erin is het donker
	Vorm.bx(v, -1, 3, 5, 3, 3, 1, Palet.GEEL[2])                                                  # het slotje
	Vorm.bx(v, -6, 7, -4, 13, 7, 1, m[1])                                                         # het deksel, open naar achteren
	Vorm.verf(v, -6, 6, 13, 13, -4, -4, Palet.HOUT[2])
	for x in [-6, 6]: Vorm.verf(v, x, x, 7, 13, -4, -4, Palet.GEEL[3])
	Vorm.ell(v, -3, 8, 1, 2.6, 3.0, 2.4, Palet.BLAUW[3], {"e": 2.2, "ymin": 7})                 # de muts
	Vorm.ell(v, -3, 8, 1, 3.2, 1.0, 3.0, Palet.GEEL[4], {"e": 2.4})                              # met een rand van bont
	Vorm.bx(v, -4, 3, 4, 3, 5, 1, Palet.GEEL[4])                                                  # en een flap die over de rand hangt
	Vorm.bx(v, -3, 1, 4, 1, 2, 1, Palet.BLAUW[3])
	Vorm.bx(v, 1, 6, 2, 1, 6, 1, Palet.GEEL[2])                                                   # het potlood
	Vorm.bx(v, 1, 12, 2, 1, 1, 1, Palet.HOUT[0])
	Vorm.bx(v, 1, 13, 2, 1, 1, 1, Palet.STEEN[5])
	Vorm.bx(v, 4, 6, 0, 1, 14, 1, Palet.HOUT[3])                                                  # de stok met het vlaggetje
	for k in 6:
		var golf: int = [0, 1, 0, -1][(k / 2 + i) % 4] if k > 1 else 0
		Vorm.bx(v, 5 + k, 15 + (1 if k > 3 else 0), golf, 1, 4 - (2 if k > 3 else 0), 1, Palet.MINT[1] if k % 4 < 2 else Palet.MINT[2])
	return v

static func _met_schaduw(v: Array) -> Art.Plaat:
	var p := Art.bak(v)
	var r := Rect2i(p.dx, p.dy, p.img.get_width(), p.img.get_height())
	var cel := {}
	for q: Dictionary in v:
		if q["x"] > 6: continue                                # het vlaggetje is te dun voor een schaduw
		cel[Vector2i(roundi(q["x"] + Bouw.SCHADUW_X * (q["y"] + 1.0)), roundi(q["z"] + Bouw.SCHADUW_Z * (q["y"] + 1.0)))] = true
	for c: Vector2i in cel: r = r.merge(Rect2i((c.x - c.y) * 2 - 2, c.x + c.y, 4, 2))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for c: Vector2i in cel: img.fill_rect(Rect2i(Vector2i((c.x - c.y) * 2 - 2, c.x + c.y) - r.position, Vector2i(4, 2)), DAMP)
	img.blend_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(p.dx, p.dy) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)
