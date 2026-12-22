# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in een latere aflevering bij een bestaande plek komt (MOTOR.md 7.1): losse dingen met een eigen atlas. De plek zelf blijft zoals ze is.
## Per plek een bestand erbij/<plek>.gd met:
##   const WEG := ["feestbord"]                    dingen van de plek die er dan niet zijn; waar hun schaduw lag komt vanzelf een lapje grond
##   const LEVEND := [], REGELS := {...}           zoals in modellen.gd en jaargetijden.gd van een plek, voor de modellen hier
##   static func tabel() -> Dictionary             eigen modellen (naast die van de plek zelf)
##   static func bouw(e) -> void                   e.ding(...), e.beeld(...)
##   static func gegevens() -> Dictionary          staan, uitgangen, grapjes, verstop, blok, licht: gaat zo naar erbij.json
##   const STANDEN := [...]                        wat er op het kijkvel komt (zie vel.gd)
## Schaduw: die van iets vast zit in de achtergrond, dat kan hier niet. Daarom zit ze doorschijnend in de plaat zelf, onder het ding;
## `vlak` in de uitkomst is het tikvlak zonder die schaduw.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Bouw := preload("res://kern/plekbouw.gd")
const DAMP := Color(0.07, 0.07, 0.47, 0.22)          ## zo doorschijnend dat het samen uitkomt op plekbouw.SCHADUW

var p                              ## de gebouwde plek (zonder WEG), overdag
var av                             ## dezelfde plek 's avonds, of null
var jaar := ""
var dingen: Array = []
var platen := {"dal": {}, "afl2": {}}
var _nu := {}                      ## het laatste ding, voor beeld()

## Een ding erbij. `beelden` = [[naam, model, instellingen], ...]; de eerste staat er gewoon, de rest zijn toestanden of beeldjes van een grapje.
## `o`: atlas ("afl2"; "dal" = blijft), y, d, ver, blok (true, false of [x0, z0, x1, z1]), schaduw (true, false of [model, instellingen] van voxels),
## lus (zoveel eerste beelden lopen rond), ms, van, als (staat er niet altijd; op het kijkvel alleen met "met"), wanneer (hetzelfde, maar op het vel staat hij er gewoon), gloed (true: ook een avondplaat), nacht (true: staat er alleen 's avonds, alle platen zijn al avondkleurig).
func ding(id: String, beelden: Array, x: float, z: float, o := {}) -> void:
	if not o.has("y") and not o.get("ver", false) and p.hoogte(x, z) > 0: o = o.merged({"y": p.hoogte(x, z) / 2.0})
	var atlas: String = o.get("atlas", "afl2")
	var n: int = o.get("lus", 0)
	var d := {"id": id, "atlas": atlas, "plaat": beelden[0][0], "x": x, "z": z, "y": o.get("y", 0), "d": o.get("d", 0), "ver": o.get("ver", false),
		"beeld": beelden.slice(0, maxi(1, n)).map(func(b): return b[0]), "ms": o.get("ms", 200), "lus": n > 1}
	for k: String in ["van", "als", "wanneer"]: if o.has(k): d[k] = o[k]
	_nu = {"d": d, "o": o}
	for b: Array in beelden: beeld(b[0], b[1], b[2] if b.size() > 2 else {}, b[3] if b.size() > 3 else {})
	if o.get("gloed", false): d["avond"] = beelden[0][0] + "@avond"
	if o.get("nacht", false): d["avond"] = beelden[0][0]
	dingen.append(d)

## Een ding waarvan het beeld al in de atlas van de plek zelf zit (de wagon): alleen waar het staat.
func eigen(id: String, beelden: Array, x: float, z: float, o := {}) -> void:
	dingen.append({"id": id, "atlas": "", "plaat": beelden[0], "x": x, "z": z, "y": o.get("y", 0), "d": o.get("d", 0), "ver": o.get("ver", false), "beeld": beelden,
		"ms": o.get("ms", 200), "lus": beelden.size() > 1, "als": o.get("als", true)})

## Nog een beeld op het voetpunt van het laatste ding.
func beeld(naam: String, model: String, inst := {}, o := {}) -> void:
	var d: Dictionary = _nu.d
	o = _nu.o.merged(o, true)
	if d.atlas == "afl2" and jaar != "herfst" and jaar != "": return
	var pl: Art.Plaat = p._plaat(model, inst)
	var hoek: Vector2i = p.pixel(d.x, d.z, d.y)
	var sch = o.get("schaduw", true)
	if d.ver and not sch is Array: sch = false
	var v = null
	if sch is Array: v = p._model(sch[0], sch[1] if sch.size() > 1 else {})
	elif sch: v = p._model(model, inst)
	var kaal := Rect2i(hoek.x + pl.dx, hoek.y + pl.dy, pl.img.get_width(), pl.img.get_height())
	if not d.has("vlak"):
		var q := pl.img.get_used_rect()
		if sch is Array and v is Array:                         # een paal met draden: alleen de paal zelf
			var kern := Art.bak(v)
			q = Rect2i(kern.dx - pl.dx, kern.dy - pl.dy, kern.img.get_width(), kern.img.get_height())
		var r := Rect2i(kaal.position + q.position, q.size).intersection(Rect2i(0, 0, p.b, p.h))
		d["vlak"] = [r.position.x, r.position.y, r.size.x, r.size.y]
	if not d.has("grond"):
		if o.get("blok") is Array: d["grond"] = o.blok
		elif v is Array: d["grond"] = _voet(v, d)
	var lijst := {}
	if v is Array: lijst = _schaduw(v, d.x, d.z, float(d.y))
	if o.get("nacht", false): pl = av.uitsnede(pl, hoek)
	_leg(d.atlas, naam, pl, hoek, lijst)
	if o.get("gloed", false) and av != null: _leg(d.atlas, naam + "@avond", av.uitsnede(pl, hoek), hoek, lijst)

func _leg(atlas: String, naam: String, pl: Art.Plaat, hoek: Vector2i, sch: Dictionary) -> void:
	var r := Rect2i(hoek.x + pl.dx, hoek.y + pl.dy, pl.img.get_width(), pl.img.get_height())
	for q: Vector2i in sch: r = r.expand(q).expand(q + Vector2i.ONE)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q: Vector2i in sch: img.set_pixelv(q - r.position, DAMP)
	var bron: Image = pl.img.duplicate()
	bron.convert(Image.FORMAT_RGBA8)
	img.blend_rect(bron, Rect2i(Vector2i.ZERO, bron.get_size()), Vector2i(hoek.x + pl.dx, hoek.y + pl.dy) - r.position)
	if platen[atlas].has(naam) and platen[atlas][naam].img.get_data() != img.get_data(): push_error("erbij: plaat '%s' bestaat al en ziet er anders uit" % naam)
	platen[atlas][naam] = Art.Plaat.new(img, r.position.x - hoek.x, r.position.y - hoek.y)

## Waar het op de vloer staat: [x0, z0, x1, z1] van de onderste voxels.
func _voet(v: Array, d: Dictionary) -> Array:
	var r := Rect2()
	var leeg := true
	for q in v:
		if q["y"] + d.y < 0.0 or q["y"] + d.y >= 5.0: continue
		if leeg: r = Rect2(d.x + q["x"], d.z + q["z"], 1, 1)
		else: r = r.expand(Vector2(d.x + q["x"], d.z + q["z"])).expand(Vector2(d.x + q["x"] + 1, d.z + q["z"] + 1))
		leeg = false
	return [] if leeg else [floori(r.position.x), floori(r.position.y), ceili(r.end.x), ceili(r.end.y)]

## De pixels op de grond waar de schaduw van deze voxels valt, zonder die waar al schaduw ligt of iets vasts voor staat.
func _schaduw(v: Array, x: float, z: float, y0: float) -> Dictionary:
	var cel := {}
	var lang: float = Jaar.schaduw()
	var zien := Rect2i(0, 0, p.b, p.h)
	var kader := Rect2i()
	for q in v:
		var y: float = q["y"] + y0
		if y < 0.0: continue
		var xi := roundi(x + q["x"] + Bouw.SCHADUW_X * lang * (y + 1.0))
		var zi := roundi(z + q["z"] + Bouw.SCHADUW_Z * lang * (y + 1.0))
		if not p._in(xi, zi): continue
		var i: int = p._i(xi, zi)
		if cel.has(i) or p._sch[i] == 1: continue
		cel[i] = true
		var m := Vector2i(p.o.x + (xi - zi) * 2, p.o.y + xi + zi - p._hg[i])
		kader = Rect2i(m, Vector2i.ONE) if kader.size == Vector2i.ZERO else kader.expand(m)
	var uit := {}
	kader = kader.grow(3).intersection(zien)
	for py in range(kader.position.y, kader.end.y):
		for px in range(kader.position.x, kader.end.x):
			var i: int = py * p.b + px
			if cel.has(p._cel[i]) and p._laag[i] in [Bouw.GROND, Bouw.WATER]: uit[Vector2i(px, py)] = true
	return uit

## Waar de schaduw van iets lag dat nu weg is: het verschil tussen twee achtergronden, als lapje grond. Ligt achter alles.
func lapje(id: String, oud: Image, nieuw: Image, avond_oud, avond_nieuw, atlas: String, als = null) -> void:
	if atlas == "afl2" and jaar != "herfst" and jaar != "": return
	var r := Rect2i()
	var punten: Array = []
	for y in p.h:
		for x in p.b:
			if oud.get_pixel(x, y) == nieuw.get_pixel(x, y): continue
			punten.append(Vector2i(x, y))
			r = Rect2i(x, y, 1, 1) if punten.size() == 1 else r.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
	if punten.is_empty(): return
	var d := {"id": id, "atlas": atlas, "plaat": id, "x": 0, "z": 0, "y": 0, "d": 0, "ver": true, "beeld": [id], "ms": 0, "lus": false}
	if als != null: d["als"] = als
	for k in 2:
		var bron = nieuw if k == 0 else avond_nieuw
		if bron == null: continue
		var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
		for q: Vector2i in punten: img.set_pixelv(q - r.position, bron.get_pixelv(q))
		platen[atlas][id + ["", "@avond"][k]] = Art.Plaat.new(img, r.position.x - p.o.x, r.position.y - p.o.y)
		if k == 1: d["avond"] = id + "@avond"
	dingen.push_front(d)
