# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een gebied op de grond, in voxels (x, z). `af(x, z)` is de afstand tot de rand: onder nul = binnen.
## Maak ze met de helpers in plekbouw.gd: ovaal(), veelhoek(), strook(), vak(), samen(), zonder(), overal().
const Ruis := preload("res://kern/ruis.gd")

var kader := Rect2(-400, -400, 1200, 1200)
var _ruw := 0.0
var _maat := 9.0
var _zaad := 0

## Een grillige rand: `hoeveel` voxels heen en weer, bochten van ongeveer `maat` voxels. Geeft zichzelf terug.
func ruw(hoeveel: float, maat := 9.0, zaad := 5) -> RefCounted:
	_ruw = hoeveel
	_maat = maat
	_zaad = zaad
	kader = kader.grow(hoeveel)
	return self

func af(x: float, z: float) -> float:
	var a := _af(x, z)
	return a if _ruw == 0.0 else a + (Ruis.wolk(x + 500.0, z + 500.0, _maat, _zaad) - 0.5) * 2.0 * _ruw

func _af(_x: float, _z: float) -> float:
	return -999.0

class Ovaal extends "res://kern/gebied.gd":
	var c: Vector2
	var r: Vector2
	func _init(x: float, z: float, rx: float, rz: float) -> void:
		c = Vector2(x, z)
		r = Vector2(rx, rz)
		kader = Rect2(c - r, r * 2.0)
	func _af(x: float, z: float) -> float:
		var dx := (x - c.x) / r.x
		var dz := (z - c.y) / r.y
		return (sqrt(dx * dx + dz * dz) - 1.0) * minf(r.x, r.y)

class Vak extends "res://kern/gebied.gd":
	func _init(x0: float, z0: float, x1: float, z1: float) -> void:
		kader = Rect2(x0, z0, x1 - x0, z1 - z0)
		_k = kader
	var _k: Rect2
	func _af(x: float, z: float) -> float:
		return maxf(maxf(_k.position.x - x, x - _k.end.x), maxf(_k.position.y - z, z - _k.end.y))

class Veelhoek extends "res://kern/gebied.gd":
	var p: PackedVector2Array
	func _init(punten: Array) -> void:
		for q in punten: p.append(Vector2(q[0], q[1]))
		kader = Rect2(p[0], Vector2.ZERO)
		for q in p: kader = kader.expand(q)
	func _af(x: float, z: float) -> float:
		var q := Vector2(x, z)
		var d := 1e9
		var n := p.size()
		for i in n:
			d = minf(d, q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q, p[i], p[(i + 1) % n])))
		return -sqrt(d) if Geometry2D.is_point_in_polygon(q, p) else sqrt(d)

class Strook extends "res://kern/gebied.gd":
	var p: PackedVector2Array
	var half: float
	func _init(punten: Array, breed: float) -> void:
		for q in punten: p.append(Vector2(q[0], q[1]))
		half = breed / 2.0
		kader = Rect2(p[0], Vector2.ZERO)
		for q in p: kader = kader.expand(q)
		kader = kader.grow(half)
	func _af(x: float, z: float) -> float:
		var q := Vector2(x, z)
		var d := 1e9
		for i in p.size() - 1:
			d = minf(d, q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q, p[i], p[i + 1])))
		return sqrt(d) - half

class Samen extends "res://kern/gebied.gd":
	var a
	var b
	var min_: bool
	func _init(a_, b_, zonder: bool) -> void:
		a = a_
		b = b_
		min_ = zonder
		kader = a.kader if zonder else (a.kader as Rect2).merge(b.kader)
	func _af(x: float, z: float) -> float:
		return maxf(a.af(x, z), -b.af(x, z)) if min_ else minf(a.af(x, z), b.af(x, z))
