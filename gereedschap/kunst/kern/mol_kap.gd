# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mol@lamp.gd"
## De lampenkap van Stoer zonder Stoer: dezelfde vorm, maat en kleur als op zijn kop, maar leeg (boven een gat, van onderen zie je erin). Voor de plaat `kap_val` en `kap_los` van het hol.
##   Kap.plaat_los(0.0, 2.4)     hoek: zoveel ligt hij opzij, met de top naar rechts; op: zoveel hangt zijn laagste punt boven de vloer (in maten van het dier)
## Het voetpunt is het midden van zijn onderrand (rechtop), of het midden van de hele kap (op zijn kant).
const DONKER := Color("#8A6444")
const DIEP := Color("#6E4E3C")

var hoek := 0.0
var op_ := 0.0
var met_helm := false                 ## het eerste beeldje: zijn helm steekt er nog door

static func plaat_los(hoek_: float, hoogte := 0.0, helm := false) -> Art.Plaat:
	var d = load("res://kern/mol_kap.gd").new()
	d.id = "mol"
	d.geg = d.gegevens()
	d.C = d.geg["kleuren"]
	d.hoek = hoek_
	d.op_ = hoogte
	d.met_helm = helm
	d._bouw("rust")
	return d._teken(d._kijk(0), 0, helm)                            # met zijn helm: in spiegelbeeld, want in het hol kijkt hij dan naar rechts

func model() -> void:
	for n in ["oog", "oog_ver", "glans", "mond", "bek", "rug", "kop"]: _wijs(n, Vector3(0, 6, 0))
	var laag := minf(-10.0 * sin(hoek), 15.4 * cos(hoek) - 4.9 * sin(hoek)) if hoek > 0.0 else 0.0
	_T = Transform3D(Basis(Vector3.RIGHT, -hoek), Vector3(0.6, op_ - laag + 1.2 * sin(hoek), 7.0 * sin(hoek)))
	kap(1.09)                                                  # zo wijd als hij hem draagt
	_kleur(Vector3(0, 15.4, 0), Vector3(3.9, 0.9, 3.9), DONKER, "top")
	_kleur(Vector3(0, 0.0, 0), Vector3(8.7, 0.8, 8.7), DONKER, "rand")
	_kleur(Vector3(0.9, 0.0, 0.9), Vector3(6.4, 0.8, 6.4), DIEP, "rand")
	if met_helm:
		_T = _stelsel(Vector3(0.6, 17.6, 0), -0.10, 0.40, 0.03)
		_helm()

func _gezicht(_img: Image, _z: Dictionary, _o: Vector2i, _spiegel: bool) -> void: pass
