# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/vos_glad.gd"
## De vos, om aan te kleden. Zijn lijf komt uit kern/gast/vos_glad.gd; hier staat alleen waar kleren zitten. Zie kleren/naald.gd.
const Naald := preload("res://kleren/naald.gd")
const Stukken := preload("res://kleren/stukken.gd")

var aan := ""                      ## het stuk dat hij nu draagt, "" = bloot; zie Naald.kies()
var stofkl: Array = []             ## de verf daarvan
var stof := {}                     ## groepen die stof zijn
var streep := {}                   ## kleuren die als verf op zijn vacht liggen
var stempels := {}                 ## losse pixels van het stuk
var verfd := []
var maten := {}                    ## waar iets op zijn kop zit in deze houding
var _hier := []                    ## waar zijn hals zit, uit _kleed()

func _init() -> void:
	id = "vos"
	C = Gasten.palet("vos", "vos_pool")
	geg = {"kleuren": C}

func _hoofd(t: Transform3D) -> void:
	maten = {"kop": t, "hoed": t * _stelsel(Vector3(-1.1, 5.8, 0), -0.18) * Transform3D(Basis.from_scale(Vector3.ONE * 1.02), Vector3.ZERO), "hc": Vector3(0, 1.6, 0),
		"hr": Vector3(5.0, 4.9, 5.9), "neus": Vector3(9.4, -0.1, 0), "oog": Vector3(4.6, 1.7, 3.1), "oog_ver": Vector3(4.6, 1.7, -3.1), "wang": Vector3(4.6, -1.4, 5.4), "oor": _oorpunt(), "snor": 0.62, "snor_op": Vector3(1.0, -0.7, 0)}
	Naald.trek_aan(self, "kop", maten)

func _kleed(t: Transform3D, nek: Vector3, helling: float) -> void:
	_hier = [t, nek, helling]
	var n := t * Transform3D(Basis(Vector3.BACK, -helling), nek - Vector3(1.6 if p["stand"] == "op" else 0.0, 0, 0)) * Transform3D(Basis.from_scale(Vector3.ONE * 0.98), Vector3.ZERO)
	var stand: String = p["stand"]
	var w: Array = {"zit": [Vector3(4.4, 4.0, 0), 4.0, 5.4], "op": [Vector3(4.0, 3.9, 0), 4.0, 5.6], "lig": [Vector3(-0.8, 4.2, 0), 5.0, 6.0]}.get(stand, [Vector3(-0.4, 4.0, 0), 5.2, 6.0])
	Naald.trek_aan(self, "lijf", {"nek": n, "hang": (n.basis.inverse() * Vector3(0.12, -1, 0)).normalized(), "rug": _lijf * _stelsel(w[0]), "R": 4.0, "l": w[1], "s": w[2],
		"lig": stand == "lig", "op": stand in ["zit", "op"]})

func halsdoek(k: Array) -> void:
	_doek(_hier[0], _hier[1], _hier[2], k[0], true)
	for q in [[-1.6, 0.2, 4.6], [1.4, -0.4, 5.6], [3.6, -2.2, 4.8]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(0.9, 0.9, 0.9), k[1], "doek")

func reistas(k: Array) -> void:
	_T = _hier[0]
	var nek: Vector3 = _hier[1]
	_kleur(Vector3(nek.x - 4.6, 0, 0), Vector3(0.6, 14, 14), k[1], "lijf")
	_T = Transform3D(Basis.IDENTITY, (_hier[0] as Transform3D) * Vector3(nek.x - 4.8, -2.4, 4.6))
	_bol(Vector3(0, -0.4, 0.4), Vector3(3.6, 3.0, 1.9), k[0], "tas")
	_kleur(Vector3(0, 2.0, 0.6), Vector3(5.0, 2.4, 4.0), k[1], "tas")
	_wijs("gesp", Vector3(0.2, -0.6, 2.3))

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
