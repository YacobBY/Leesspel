# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## DE PASPOP: een stuk zonder dier. Voor het plaatje in de kast (`kast`), en van voren op het portret van Komma (`portret`): daar staat een onzichtbare
## kop en hals in het beeld, zodat de achterkant van een hoed of een ketting er echt achter verdwijnt.
const Naald := preload("res://kleren/naald.gd")
const Stukken := preload("res://kleren/stukken.gd")
const Lijst := preload("res://kleren/lijst.gd")

var aan := ""
var stofkl: Array = []
var stof := {}
var streep := {}
var stempels := {}
var verfd := []
var maten := {}
var voren := false                 ## recht van voren in plaats van schuin
var schuif := Vector3.ZERO         ## waar het stuk zit ten opzichte van de kop
var achter := false

func _init() -> void:
	C = {"b": Color("#C4B7C4"), "d": Color("#A294A6"), "e": Color("#F6B9C4"), "l": Color("#FFF5EC")}
	geg = {"kleuren": C}
	p = {"oog": 0, "mond": 0, "lig": 0}

func houding(_n: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0, "mond": 0, "lig": 0, "staart": "l"}

## Kijkt de camera langs (1, 1, 1), dan staat dit stelsel er recht voor, een beetje van boven gezien.
static func recht(op := 0.30) -> Basis:
	var naar := Vector3(1, 1, 1).normalized()
	var opzij := Vector3(-1, 0, 1).normalized()                     # links op het beeld
	var hoog := naar.cross(opzij) * -1.0
	if hoog.y < 0.0: hoog = -hoog
	var x := (naar * cos(op) - hoog * sin(op)).normalized()
	var y := (hoog * cos(op) + naar * sin(op)).normalized()
	return Basis(x, y, x.cross(y))

func model() -> void:
	var b := recht() if voren else Basis.IDENTITY
	var T := Transform3D(b, Vector3(0, 40, 0))
	_T = T
	var soort: String = Lijst.STUKKEN[aan]["soort"]
	if voren:
		_bol(Vector3(0, 0, 0), Vector3(5.2, 5.0, 5.9), C["b"], "kop")
		if soort == "hals": _bol(Vector3(0, -10.0, 0), Vector3(4.6, 6.0, 4.9), C["b"], "lijf")
	elif soort == "hals": _staf(Vector3(0, 1.0, 0), Vector3(0, 14.0, 0), 4.0, 4.0, C["b"], "kop")     # een onzichtbare hals: dan is de band open
	else: _staf(Vector3(0, -80, 0), Vector3(0, -79, 0), 0.1, 0.1, C["b"], "kop")
	for q: String in ["oog_ver", "oog", "bek", "rug"]: _wijs(q, Vector3.ZERO)
	var kop := T
	maten = {"kop": kop, "hoed": T * Transform3D(Basis.IDENTITY, schuif), "hc": Vector3.ZERO, "hr": Vector3(5.2, 5.0, 5.9), "neus": Vector3(6.0, -1.0, 0), "oog": Vector3(4.6, 0.9, 3.1),
		"oog_ver": Vector3(4.6, 0.9, -3.1), "wang": Vector3(4, -1.4, 4), "oor": [T * Vector3(0, 10.2, 5.4), b * Vector3(0, 1.0, 0.25)], "snor": 0.8,
		"nek": T * Transform3D(Basis.IDENTITY, schuif), "hang": Vector3(0.1, -1, 0).normalized(), "rug": T * _stelsel(Vector3.ZERO, 0.0 if not voren else -PI / 2.0), "R": 4.0, "l": 4.6, "s": 5.2, "lig": false, "op": false, "kort": 0.35 if voren else 1.0}
	if aan == "vlieger":                         # recht van achteren, anders zie je alleen een streep
		var r := recht(0.1)
		maten["rug"] = T * Transform3D(Basis((r.y + r.z * 0.35).normalized(), r.x, r.x.cross(r.y + r.z * 0.35).normalized() * -1.0), Vector3.ZERO)
	_T = T
	Stukken.bouw(self, aan, stofkl, maten)
	for q in _vorm: q["straal"] *= maxf(1.0, groot)
	for i in range(1 + int(voren and soort == "hals"), _vorm.size()): stof[_vorm[i]["g"]] = true

func halsdoek(k: Array) -> void:
	_T = maten["nek"]
	_bol(Vector3.ZERO, Vector3(5.2, 1.8, 5.4), k[0], "doek")
	var punt := Vector3(5.6, -6.2, 0)
	for z: float in [-3.2, 0.0, 3.2]: _staf(Vector3(3.8 - absf(z) * 0.3, -0.6, z), punt, 1.7, 0.9, k[0], "doek", 1.6)
	for q in [Vector3(4.6, 0.6, 0), Vector3(3.6, 0.4, 3.2), Vector3(3.6, 0.4, -3.2), Vector3(5.2, -1.8, 2.2), Vector3(5.6, -2.2, -0.9), Vector3(5.8, -4.6, 0.6)]: _kleur(q, Vector3.ONE * 0.75, k[1], "doek")

func reistas(k: Array) -> void:
	_T = _T * Transform3D(recht(0.35), Vector3.ZERO)
	for y: float in [-2.6, -0.8, 1.0]: _staf(Vector3(1, y, -3.4), Vector3(1, y, 3.4), 2.4, 2.4, k[0], "tas", 0.8)
	for y: float in [1.4, 2.8]: _staf(Vector3(1.4, y, -3.5), Vector3(1.4, y, 3.5), 2.3, 2.3, k[1], "klep", 0.8)
	for i in 8: _staf(Vector3(0, 3.0 + sin(PI * i / 8.0) * 5.0, cos(PI * i / 8.0) * 4.6), Vector3(0, 3.0 + sin(PI * (i + 1) / 8.0) * 5.0, cos(PI * (i + 1) / 8.0) * 4.6), 0.6, 0.6, k[1], "riem")
	_bol(Vector3(3.8, 0.2, 0), Vector3(0.8, 1.0, 0.9), Color("#F4CB58"), "gesp")

func knapzak(k: Array) -> void:
	_bol(Vector3.ZERO, Vector3(3.0, 3.2, 5.4), k[0], "knapzak")
	for z: float in [-2.7, 2.7]: _kleur(Vector3(0, 0, z), Vector3(5, 5, 0.75), k[1], "knapzak")
	_staf(Vector3(0, 2.6, -2.7), Vector3(0, 5.4, 0), 0.6, 0.6, k[1], "riem")
	_staf(Vector3(0, 2.6, 2.7), Vector3(0, 5.4, 0), 0.6, 0.6, k[1], "riem")

func _kijk(zicht: int) -> Dictionary: return Naald.kijk(self, super(zicht))

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	stempels = {}
	return super(z, zicht, spiegel)

func _gezicht(_img: Image, _z: Dictionary, _o: Vector2i, _spiegel: bool) -> void: pass

## Alleen de stof, met een rand eromheen.
func los(rot := 0) -> Art.Plaat:
	var q := plaat("rust", rot)
	var z: Dictionary = _kas[1]["zicht"][1 if rot in [1, 2] else 0]
	var img: Image = q.img
	var uit := Image.create_empty(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var zx: int = x + q.dx - z["x0"] if rot < 2 else -1 - (x + q.dx) - int(z["x0"])
			var zy: int = y + q.dy - z["y0"]
			var hier := 0
			for o: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var u := zx + o.x
				var v := zy + o.y
				if u < 0 or v < 0 or u >= z["b"] or v >= z["h"]: continue
				var i: int = v * z["b"] + u
				if o == Vector2i.ZERO and z["gr"][i] >= 0: hier = 3 if z["eigen"][i] else 2
				elif z["eigen"][i] and hier < 2: hier = 1
			if hier == 3 or hier == 1 and img.get_pixel(x, y).a > 0.0: uit.set_pixel(x, y, img.get_pixel(x, y))
	var r := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(r), q.dx + r.position.x, q.dy + r.position.y)
