# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/konijn_rond.gd"
## Het konijn, om aan te kleden. Zijn lijf komt uit kern/gast/konijn_rond.gd; hier staat alleen waar kleren zitten. Zie kleren/naald.gd.
const Naald := preload("res://kleren/naald.gd")
const Stukken := preload("res://kleren/stukken.gd")

var aan := ""                      ## het stuk dat hij nu draagt, "" = bloot; zie Naald.kies()
var stofkl: Array = []             ## de verf daarvan
var stof := {}                     ## groepen die stof zijn
var streep := {}                   ## kleuren die als verf op zijn vacht liggen
var stempels := {}                 ## losse pixels van het stuk
var verfd := []
var maten := {}                    ## waar iets op zijn kop zit in deze houding

func _init() -> void:
	super()
	C = Gasten.palet("konijn", "konijn_bruin")
	geg = {"kleuren": C}

func _kop(t: Transform3D) -> void:
	super(t)
	maten = {"kop": t, "hoed": t * _stelsel(Vector3(-0.5, 5.0, 0), -0.16) * Transform3D(Basis.from_scale(Vector3.ONE * 0.94), Vector3.ZERO), "hc": Vector3(-0.2, 0.7, 0),
		"hr": Vector3(4.9, 5.1, 5.4), "neus": Vector3(6.2, -0.2, 0), "oog": Vector3(4.4, 1.6, 3.3), "oog_ver": Vector3(4.6, 1.6, -2.9), "wang": Vector3(3.6, -1.2, 5.0), "oor": _oorpunt(), "snor": 0.74}
	Naald.trek_aan(self, "kop", maten)

func _kleren(L: Transform3D, lang: float, op: bool) -> void:
	var lig: bool = p.get("stand", "") == "lig"
	var nek := _nek() * Transform3D(Basis.from_scale(Vector3.ONE * 0.90), Vector3.ZERO)
	var Y := L.basis.y
	var r := Transform3D(Basis(Y, Vector3(-Y.y, Y.x, 0), Vector3(0, 0, 1)), L * Vector3(-4.6 if op else -4.7, lang * 0.5, 0))
	Naald.trek_aan(self, "lijf", {"nek": nek, "hang": (nek.basis.inverse() * Vector3(0.12, -1, 0)).normalized(), "rug": r, "R": 4.5, "l": lang * 0.5 + (0.6 if op else 0.2),
		"s": lang * 0.5 + (2.8 if op else 2.4), "lig": lig, "op": op})

func _nek() -> Transform3D:
	var borst: Vector3 = h_["borst"]
	var nek := (h_["kop"] as Vector3) + Vector3(-1.4, -3.4, 0) - borst
	return Transform3D(Basis(Vector3(0, 0, 1), -atan2(nek.x, nek.y)), borst + nek * 0.62)

func halsdoek(k: Array) -> void:
	kl = {"halsdoek": {"kl": k[0], "stip": k[1]}}
	_halsdoek()
	kl = {}

func reistas(k: Array) -> void:
	var heup: Vector3 = h_["heup"]
	var borst: Vector3 = h_["borst"]
	var Y := (borst - heup).normalized()
	_T = Transform3D(Basis(Vector3(Y.y, -Y.x, 0), Y, Vector3(0, 0, 1)), heup)
	_kleur(Vector3(0, heup.distance_to(borst) * (0.50 if h_["op"] else 0.42) + (0.6 if h_["op"] else 1.4), 0), Vector3(20, 0.75, 20), k[1], "lijf")
	var m: Vector3 = _T * Vector3(0.4, 0.6, 0)
	m.z = 6.6
	_T = Transform3D(Basis.IDENTITY, m)
	for y: float in [-2.2, -0.6, 1.0]: _staf(Vector3(-1.7, y, 0), Vector3(1.7, y, 0), 1.6, 1.6, k[0], "tas", 0.6)
	_kleur(Vector3(0, 2.6, 0), Vector3(6, 2.3, 4), k[1], "tas")
	_wijs("gesp", Vector3(0, 0.1, 1.7))

# ------------------------------------------------------------ hetzelfde bij elk dier

func _kijk(zicht: int) -> Dictionary: return Naald.kijk(self, super(zicht))

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	stempels = {}
	return super(z, zicht, spiegel)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if aan != "": Stukken.pixels(self, aan, stofkl, img, z, o, spiegel, maten)

## Het dichte oor: [puntje, richting], in de wereld.
func _oorpunt() -> Array:
	for i in range(_vorm.size() - 1, -1, -1):
		var q: Dictionary = _vorm[i]
		if q["g"] != "oor1": continue
		if q.has("a"): return [q["b"], q["b"] - q["a"]] if (q["b"] - q["a"] as Vector3).length() > 4.0 else _blad_oor()
		return _blad_oor()
	return [Vector3.ZERO, Vector3.UP]

func _blad_oor() -> Array:
	for q: Dictionary in _vorm:
		if q["g"] == "oor1" and q.has("inv"):
			var t: Transform3D = (q["inv"] as Transform3D).affine_inverse()
			return [t.origin + t.basis.x.normalized() * q["r"].x, t.basis.x]
	return [Vector3.ZERO, Vector3.UP]
