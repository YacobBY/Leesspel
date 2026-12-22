# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Een plaatje in de lucht (ballon, regenboog, bui in de verte) dat achter daken, bomen en heuvels langs gaat. Die staan in de achtergrond gebakken;
## beeld/leven_grond.json zegt per kolom hoe ver de lucht van boven doorloopt, en daaronder tekent dit niets.
##   var h := Hemel.new(lucht, stap)      h.zet(plaat, Vector2(px, py), gespiegeld)      tekent alleen opnieuw als het een hele pixel opschuift

var _lucht: Array
var _stap := 2
var _q: Platen.Plaat
var _p := Vector2.INF
var _om := false

func _init(lucht: Array, stap: int) -> void:
	_lucht = lucht
	_stap = stap

func zet(q: Platen.Plaat, p: Vector2, om := false) -> void:
	p = p.round()
	if q == _q and p == _p and om == _om: return
	_q = q
	_p = p
	_om = om
	queue_redraw()

func vlak() -> Rect2:
	if _q == null: return Rect2()
	var m := _q.maat()
	return Rect2(_p + Vector2(-_q.schuif.x - m.x if _om else _q.schuif.x, _q.schuif.y), m)

func _hoog(x: float, y0: float, h: float) -> float:
	var k := int(x) / _stap
	return clampf(float(_lucht[k]) - y0, 0.0, h) if x >= 0.0 and k < _lucht.size() else 0.0

func _draw() -> void:
	if _q == null: return
	var r := vlak()
	var bron: Rect2 = _q.tex.region
	var x := 0
	while x < int(r.size.x):
		var h := _hoog(r.position.x + x, r.position.y, r.size.y)
		var n := 1
		while x + n < int(r.size.x) and _hoog(r.position.x + x + n, r.position.y, r.size.y) == h: n += 1
		if h > 0.0:
			var doel := Rect2(r.position + Vector2(x, 0.0), Vector2(n, h))
			var uit := Rect2(bron.position + Vector2(r.size.x - x - n if _om else x, 0.0), Vector2(n, h))
			if _om: doel.size.x = -n
			draw_texture_rect_region(_q.tex.atlas, doel, uit)
		x += n
