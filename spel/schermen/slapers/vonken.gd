# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Elk gelezen woord springt als een lichtje van het kaartje naar het wolkje van een slaper. Ook van hier: de poot van het maatje die een kaartje aanwijst, en
## de belletjes rond de ballon van iemand die in zijn slaap praat.

const DUUR := 0.42
var px := 4.0 / 3.0                 ## eenheden per kunstpixel, net zo groot als in de wereld
var _v: Array[Dictionary] = []
var _wijst := Rect2()
var _t := 0.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 3

func stuur(van: Vector2, naar: Callable, aan: Callable) -> void:
	if Hoofd.rust:
		aan.call()
		return
	_v.append({"van": van, "naar": naar, "aan": aan, "t": 0.0, "bocht": randf_range(-26.0, 26.0)})

func wijs(r: Rect2) -> void:
	if r == _wijst and not r.has_area(): return
	_wijst = r
	queue_redraw()

var _ballon := Rect2()
func bellen(r: Rect2) -> void:
	if r == _ballon and not r.has_area(): return
	_ballon = r
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	var had := not _v.is_empty()
	for v in _v:
		v["t"] += delta / DUUR
		if v["t"] >= 1.0:
			v["aan"].call()
			Geluid.speel("bubbel", -16.0)
	_v = _v.filter(func(v: Dictionary) -> bool: return v["t"] < 1.0)
	if had or _wijst.has_area(): queue_redraw()

func _plek(v: Dictionary, t: float) -> Vector2:
	var van: Vector2 = v["van"]
	var naar: Vector2 = v["naar"].call()
	var q := t * t * (3.0 - 2.0 * t)
	return van.lerp(naar, q) + Vector2(sin(q * PI) * v["bocht"], -sin(q * PI) * 30.0)

func _draw() -> void:
	for v in _v:
		for i in 5:
			var t: float = v["t"] - i * 0.07
			if t < 0.0: continue
			var p := (_plek(v, t) / px).round() * px
			var m: float = [4.0, 3.0, 3.0, 2.0, 1.0][i] * px
			draw_rect(Rect2(p - Vector2(m, m) * 0.5, Vector2(m, m)), [Color("fffdf6"), Color("ffe9a0"), Color("fbd673"), Color("edb952"), Color("d0964a")][i])
	if _ballon.has_area():
		for i in 9:                                          # langs de onderrand en de zijkanten omhoog, elk op zijn eigen tijd
			var q := fposmod(_t * (0.22 + (i % 3) * 0.05) + i * 0.37, 1.0)
			var links := i % 2 == 0
			var p := Vector2(_ballon.position.x + 3.0 if links else _ballon.end.x - 3.0, _ballon.end.y - 4.0 - q * (_ballon.size.y - 6.0)) + Vector2(sin(q * 9.0 + i) * 3.0, 0.0)
			var b := Platen.plaat("slaap", "belletje#%d" % clampi(1 + i % 3, 1, 3))
			if b != null: draw_texture_rect(b.tex, Rect2(((p + b.schuif * px) / px).round() * px, b.maat() * px), false, Color(1, 1, 1, clampf(sin(q * PI) * 2.0, 0.0, 1.0)))
	if not _wijst.has_area(): return
	var op := roundf(sin(_t * 6.0) * 2.0) * px
	PixelVak._vorm(get_canvas_item(), Rect2(_wijst.position + Vector2(5, 4), _wijst.size - Vector2(10, 8)), Color(Stijl.GEEL, 0.0), 3)
	for r: Rect2 in [Rect2(_wijst.position, Vector2(_wijst.size.x, 2 * px)), Rect2(_wijst.position + Vector2(0, _wijst.size.y - 2 * px), Vector2(_wijst.size.x, 2 * px))]: draw_rect(r, Color(Stijl.GELEZEN, 0.5 + 0.3 * sin(_t * 6.0)))
	var q := Platen.plaat("slaap", "wijspoot")
	if q != null:
		var m := q.maat() * px * 1.5                            # hij komt van rechts het beeld in, met zijn vinger op het kaartje
		draw_texture_rect(q.tex, Rect2(Vector2(_wijst.end.x - 0.62 * m.x + op, _wijst.get_center().y - m.y * 0.4), Vector2(-m.x, m.y)), false)
