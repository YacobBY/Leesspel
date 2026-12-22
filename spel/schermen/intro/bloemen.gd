# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Drie paardenbloemen op de heuvel. Tik erop en de pluisjes gaan omhoog. Waait het, dan drijven ze weg; is de wind er niet, dan vallen
## ze recht naar beneden: zo voelt het kind zelf dat er iets mis is. Na een poos staat er weer een nieuwe.
##   b.wind = 0.6     b.blaas(0)     b.vlakken() -> {"bloem1": Rect2, ...} in kunstpixels

const Dier := preload("res://schermen/wereld/dier.gd")
const PLATEN := "res://schermen/intro/beeld/film"
const PLEK := [Vector2(84, 528), Vector2(172, 551), Vector2(258, 545)]
const HART := Vector2(0, -22)
const WEER := 7.0                      ## s

var wind := 0.0

var _bloem: Array[Dictionary] = []     ## {"s": Sprite2D, "k": hoe kaal, "t": s sinds de laatste tik}
var _pluis: Array[Dictionary] = []
var _t := 0.0
var _vel := Node2D.new()

func _init() -> void:
	for p: Vector2 in PLEK:
		var s := Sprite2D.new()
		s.centered = false
		s.position = p
		s.z_index = Dier.laag(p.y)
		add_child(s)
		_bloem.append({"s": s, "k": -1, "t": 0.0, "wip": 0.0})
		_zet(_bloem[-1], 0)
	_vel.z_index = Dier.VOOR - 2
	_vel.draw.connect(_teken)
	add_child(_vel)

func _zet(b: Dictionary, k: int) -> void:
	b["k"] = k
	var q := Platen._plaat(PLATEN, "bloem#%d" % k)
	if q == null: return
	b["s"].texture = q.tex
	b["s"].offset = q.schuif

func vlakken() -> Dictionary:
	var uit := {}
	for i in PLEK.size(): uit["bloem%d" % (i + 1)] = Rect2(PLEK[i] + Vector2(-16, -35), Vector2(33, 38))
	return uit

func blaas(i: int) -> void:
	var b := _bloem[i]
	b["wip"] = 0.4
	b["t"] = 0.0
	Geluid.speel("ritsel", -6.0)
	if b["k"] >= 2: return
	_zet(b, b["k"] + 1)
	for n in 7:
		var a := lerpf(-2.7, -0.45, n / 6.0) + randf_range(-0.15, 0.15)
		_pluis.append({"p": PLEK[i] + HART + Vector2(cos(a), sin(a)) * 5.0, "v": Vector2(cos(a) * 20.0, sin(a) * randf_range(34.0, 60.0)), "t": -n * 0.03, "f": n % 2, "grond": PLEK[i].y + randf_range(-4.0, 6.0), "lig": 0.0})

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	_t += delta
	for i in _bloem.size():
		var b := _bloem[i]
		b["t"] += delta
		b["wip"] = maxf(0.0, b["wip"] - delta)
		if b["k"] > 0 and b["t"] > WEER:
			_zet(b, 0)
			b["wip"] = 0.4
		var buig := snappedf(wind * (0.26 + 0.12 * sin(_t * 3.1 + i * 2.0)) + sin(b["wip"] * 24.0) * b["wip"] * 0.5, 0.05)
		if absf(b["s"].skew - buig) > 0.01: b["s"].skew = buig
	if _pluis.is_empty(): return
	for p in _pluis:
		p["t"] += delta
		if p["t"] < 0.0: continue
		if p["lig"] > 0.0 or p["p"].y >= p["grond"]:
			p["lig"] += delta
			continue
		var v: Vector2 = p["v"]
		var wil := Vector2(70.0 * wind, 17.0 - 26.0 * wind + 4.0 * sin(p["t"] * 5.0 + p["f"]))      # zonder wind: recht omlaag
		p["v"] = v.lerp(wil, minf(1.0, delta * (2.6 if wind < 0.1 else 1.6)))
		p["p"] += p["v"] * delta
	_pluis = _pluis.filter(func(p: Dictionary) -> bool: return p["lig"] < 2.2 and p["p"].x < 290.0 and p["t"] < 9.0)
	_vel.queue_redraw()

func _teken() -> void:
	for p in _pluis:
		if p["t"] < 0.0: continue
		var q := Platen._plaat(PLATEN, "pluisje#%d" % p["f"])
		if q != null: _vel.draw_texture(q.tex, (p["p"] as Vector2).round() + q.schuif, Color(1, 1, 1, clampf(2.4 - p["lig"] * 1.1, 0.0, 1.0)))
