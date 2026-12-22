# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/hond_rond.gd"
## De hond, om aan te kleden. Zijn lijf komt uit kern/gast/hond_rond.gd; hier staat alleen waar kleren zitten. Zie kleren/naald.gd.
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
	id = "hond"
	pak = "speler"
	C = Gasten.palet("hond", "hond_bruin")
	geg = {"kleuren": C}

func _hoed(t: Transform3D) -> void:
	maten = {"kop": t, "hoed": t * _stelsel(Vector3(-1.2, 5.5, 0), -0.20) * Transform3D(Basis.from_scale(Vector3.ONE * 1.02), Vector3.ZERO), "hc": Vector3(0, 0.2, 0),
		"hr": Vector3(5.9, 5.7, 6.9), "neus": Vector3(8.6, 0.1, 0), "oog": Vector3(5.1, 1.6, 3.5), "oog_ver": Vector3(5.1, 1.6, -3.5), "wang": Vector3(4.8, -1.4, 5.0), "oor": [t * Vector3(-0.4, 5.4, 6.4), t.basis * Vector3(0, 0.9, 0.5)], "snor": 0.86, "snor_op": Vector3(0.7, -1.6, 0)}      # de knijper zit boven op zijn flapoor
	Naald.trek_aan(self, "kop", maten)

func _kleed() -> void:
	var rug: Transform3D
	var l := 5.4
	var op := false
	var f := _flank
	if p["lig"]: rug = _stelsel(Vector3(-3.0, 8.4, 0)); l = 4.6
	elif p.get("steiger", 0) and p.get("poot", 0):
		var b := f * _stelsel(Vector3(-1.6, 9.0, 4.6), -0.9).affine_inverse()
		rug = b * _stelsel(Vector3(-3.6, 11.6, 0), -1.36); l = 4.6; op = true
	elif p["zit"] or p.get("poot", 0): rug = _stelsel(Vector3(-4.8, 10.0, 0), -1.0); l = 4.0; op = true
	else: rug = f * _stelsel(Vector3(-2.8, 0.7, 4.2)).affine_inverse() * _stelsel(Vector3(-0.8, 4.6, 0))
	var nek := _hals * Transform3D(Basis.from_scale(Vector3.ONE * 1.03), Vector3.ZERO)
	Naald.trek_aan(self, "lijf", {"nek": nek, "hang": _omlaag(nek), "rug": rug, "R": 4.4, "l": l, "s": 5.8, "lig": bool(p["lig"]), "op": op})

func _omlaag(t: Transform3D) -> Vector3: return (t.basis.inverse() * Vector3(0.12, -1, 0)).normalized()

func halsdoek(k: Array) -> void:
	_T = _hals * _stelsel(Vector3.ZERO, 0.0, 0.0 if achter else 0.5)
	_bol(Vector3(0, 0, 0), Vector3(5.0, 1.8, 5.1), k[0], "doek")
	var punt := Vector3(5.0, -6.0, 0)
	for z: float in [-3.0, 0.0, 3.0]: _staf(Vector3(3.6 - absf(z) * 0.3, -0.6, z), punt, 1.6, 0.9, k[0], "doek", 1.6)
	if achter:
		for z: float in [-1.0, 1.0]: _staf(Vector3(-4.4, 0, 0), Vector3(-6.6, -2.6, z * 2.0), 1.2, 1.0, k[0], "knoop")
	for q in [Vector3(4.6, 0.6, 0), Vector3(3.6, 0.4, 3.2), Vector3(3.6, 0.4, -3.2), Vector3(5.2, -1.8, 2.2), Vector3(5.6, -2.2, -0.9), Vector3(5.8, -4.6, 0.6), Vector3(0.6, 0.4, 5.0), Vector3(-2.6, 0.4, 4.2)]:
		_kleur(q, Vector3.ONE * 0.65, k[1], "doek")

func reistas(k: Array) -> void: _tas(k[0], k[1], false)

# ------------------------------------------------------------ hetzelfde bij elk dier

func _kijk(zicht: int) -> Dictionary: return Naald.kijk(self, super(zicht))

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	stempels = {}
	return super(z, zicht, spiegel)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if aan != "": Stukken.pixels(self, aan, stofkl, img, z, o, spiegel, maten)
