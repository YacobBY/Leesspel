# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://erbij/_bouw.gd"
## Wat er in aflevering 4 bij een plek komt. Werkt als erbij/_bouw.gd (lees dat eerst), met deze verschillen:
##   atlas "afl4" (gewoon; alleen winter) of "dal4" (blijft, vier jaargetijden)
##   o.avond = {...}         instellingen die 's avonds anders zijn (een lamp die brandt): geeft een eigen avondplaat <beeld>@avond
##   o.lichtje = [dx, dy, straal]   met o.avond: een lampje dat op die avondplaat schijnt (pixels vanaf het voetpunt)
##   e.bij("kijker", [[naam, model, inst], ...])     een nieuw beeld van een ding dat al op de plek staat
##   e.her("troon", {"d": -60})                      hetzelfde ding, op een andere diepte of plaats (komt in de plaats van het oude)
##   e.sporen("sporen", [[soort, [[px, py], ...]], ...], o)   afdrukken in de sneeuw, gemengd met de grond die er ligt
## Een model mag een Plaat teruggeven; dan zorgt o.schaduw = [model, inst] voor de slagschaduw.
const Sporen := preload("res://erbij4/_sporen.gd")

var beeld_af: Image                ## de achtergrond van nu, voor wat zich met de grond mengt
var nieuw := {}                    ## ding van de plek -> [namen van nieuwe beelden]
var _nacht = null                  ## sterrenwacht: [hoeveel licht er altijd op valt, hoeveel van de lampen, hoe wit]

func _init() -> void: platen = {"dal4": {}, "afl4": {}}

func ding(id: String, beelden: Array, x: float, z: float, o := {}) -> void:
	super(id, beelden, x, z, {"atlas": "afl4"}.merged(o, true))
	if o.has("vlak"): dingen[-1]["vlak"] = o.vlak

func beeld(naam: String, model: String, inst := {}, o := {}) -> void:
	var d: Dictionary = _nu.d
	if d.atlas == "afl4" and jaar != "winter": return
	var alles: Dictionary = _nu.o.merged(o, true)
	_nacht = alles.get("nachtlicht", [0.2, 1.0, 0.0]) if p.id == "sterrenwacht" else null
	super(naam, model, inst, o)
	if alles.has("avond") and av != null:
		var hoek: Vector2i = p.pixel(d.x, d.z, d.y)
		var a: Dictionary = alles.avond
		var l = alles.get("lichtje")                     # [dx, dy, straal]: een lampje dat alleen dit ding beschijnt
		if l != null: av.lichtjes.append([hoek + Vector2i(l[0], l[1]), l[2], Palet.LICHT_D])
		_leg(d.atlas, naam + "@avond", av.uitsnede(p._plaat(a.get("model", model), inst.merged(a, true)), hoek), hoek, _sch(d, alles, model, inst))
		if l != null: av.lichtjes.pop_back()
		if d.beeld[0] == naam: d["avond"] = naam + "@avond"

func _sch(d: Dictionary, o: Dictionary, model: String, inst: Dictionary) -> Dictionary:
	var s = o.get("schaduw", true)
	if d.ver and not s is Array: return {}
	var v = p._model(s[0], s[1] if s.size() > 1 else {}) if s is Array else (p._model(model, inst) if s else null)
	return _schaduw(v, d.x, d.z, float(d.y)) if v is Array else {}

## In de sterrenwacht is het gewone beeld al nacht: daar kleurt de plek zelf.
func _leg(atlas: String, naam: String, pl: Art.Plaat, hoek: Vector2i, sch: Dictionary) -> void:
	if _nacht != null:
		p._helder = _nacht[0]
		p._schijn = _nacht[1]
		p._wit = _nacht[2]
		p._helderkleur = p.GEWOON
		pl = p.uitsnede(pl, hoek)
		p._helder = 0.0
		p._schijn = 1.0
		p._wit = 0.0
	super(atlas, naam, pl, hoek, sch)

func bij(id: String, beelden: Array, o := {}) -> void:
	for d: Dictionary in p.dingen:
		if d.id != id: continue
		_nu = {"d": {"id": id, "atlas": o.get("atlas", "afl4"), "x": d.x, "z": d.z, "y": d.y, "d": d.d, "ver": d.ver, "beeld": [""]}, "o": {"schaduw": false}.merged(o, true)}
		for b: Array in beelden:
			beeld(b[0], b[1], b[2] if b.size() > 2 else {}, b[3] if b.size() > 3 else {})
			nieuw.get_or_add(id, []).append(b[0])
		return
	push_error("erbij4: %s heeft geen ding '%s'" % [p.id, id])

func her(id: String, o: Dictionary) -> void:
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://../../spel/plekken/%s/plek.json" % p.id))       # ook de vast_<nr>, die pas bij het bakken ontstaan
	for d: Dictionary in j.dingen:
		if d.id != id: continue
		dingen.append(d.merged(o, true).merged({"atlas": ""}, true))
		return
	push_error("erbij4: %s heeft geen ding '%s'" % [p.id, id])

## Een ding met kant en klare platen, plat achter alles: beelden = [[naam, Plaat met dx, dy vanaf pixel (0, 0) van het beeld], ...]; de kleuren zijn al goed.
func plat(id: String, beelden: Array, o := {}) -> void:
	var d := {"id": id, "atlas": "afl4", "plaat": beelden[0][0], "x": 0, "z": 0, "y": 0, "d": 0, "ver": true, "beeld": [beelden[0][0]], "ms": 200, "lus": false}
	if o.has("vlak"): d["vlak"] = o.vlak
	dingen.append(d)
	if jaar == "winter": for b: Array in beelden: platen["afl4"][b[0]] = Art.Plaat.new(b[1].img, b[1].dx - p.o.x, b[1].dy - p.o.y)

## Als ding(), met het voetpunt op pixel (0, 0) van het beeld: voor iets wat op vaste pixels hoort.
func plat_los(id: String, beelden: Array, o := {}) -> void:
	var q: Vector2 = p.voxel(0, 0)
	ding(id, beelden, q.x, q.y, {"schaduw": false}.merged(o, true).merged({"d": float(o.get("d", 0)) + 2.0 * p.h}, true))

## Iets waarvan het beeld in een vel van een andere aflevering zit: alleen waar het nu staat.
func vreemd(id: String, atlas: String, beelden: Array, x: float, z: float, o := {}) -> void:
	dingen.append({"id": id, "atlas": atlas, "plaat": beelden[0], "x": x, "z": z, "y": o.get("y", 0), "d": o.get("d", 0), "ver": o.get("ver", false), "beeld": beelden, "ms": o.get("ms", 200), "lus": beelden.size() > 1}.merged(o.get("bij", {})))

## Afdrukken langs lijnen van pixels. Ligt plat op de grond, onder alles; wat vast in de achtergrond staat blijft ervoor.
func sporen(id: String, lijnen: Array, o := {}) -> void:
	var d := {"id": id, "atlas": o.get("atlas", "afl4"), "plaat": o.get("plaat", id + "_" + p.id), "x": 0, "z": 0, "y": 0, "d": 0, "ver": true, "beeld": [o.get("plaat", id + "_" + p.id)], "ms": 0, "lus": false}
	for k: String in ["als", "wanneer", "vlak"]: if o.has(k): d[k] = o[k]
	dingen.append(d)
	if jaar != "winter": return
	var pl: Art.Plaat = Sporen.plaat(p, beeld_af, lijnen, o.get("sterk", 1.0), o.get("niet", []))
	platen[d.atlas][d.plaat] = pl
	if not d.has("vlak"): d["vlak"] = [p.o.x + pl.dx, p.o.y + pl.dy, pl.img.get_width(), pl.img.get_height()]
