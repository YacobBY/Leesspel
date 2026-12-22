# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/beer.gd"
## BROM ZONDER ZIJN VOS (aflevering 4, tot hij hem terug heeft): dezelfde beer in dezelfde houdingen, maar onder zijn arm zit het koperen tandwiel van
## de kijker. Hij knuffelt het net zo hard. Heeft hij Vos weer, dan is hij gewoon `beer`.
const KOPER := [Color("#FBD673"), Color("#EDB952"), Color("#C98A44")]

func _vosje(t: Transform3D, recht := 0.0) -> void:
	for n in ["vosneus", "vosoog", "vosoog_ver"]: _wijs(n, Vector3(0, -90, 0))
	_T = t * _stelsel(Vector3(0.6, 1.4, 0.8), 0.0, 0.40) * Transform3D(Basis(Vector3.BACK, -PI / 2.0 + recht * 0.55), Vector3.ZERO)
	_bus(Vector3.ZERO, 0.9, 3.9, 3.9, KOPER[0], "vos", 0.4)
	for i in 8:
		var a := TAU * i / 8.0
		_staf(Vector3(cos(a) * 3.4, 0, sin(a) * 3.4), Vector3(cos(a) * 4.9, 0, sin(a) * 4.9), 1.05, 0.85, KOPER[1], "vos")
	_bus(Vector3(0, 0.6, 0), 0.9, 1.9, 1.9, KOPER[1], "vosnaaf", 0.3)
	_kleur(Vector3(0, 1.4, 0), Vector3(1.0, 1.4, 1.0), Color("#7A4F3E"), "vosnaaf")
