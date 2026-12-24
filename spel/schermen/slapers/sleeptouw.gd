# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Het eind van het touw dat achter een slaper aan door de sneeuw sleept. Het ligt op de grond en volgt de weg die hij liep.
const LANG := 46.0                 ## kunstpixels
const KLEUR := [Color("#E6C78F"), Color("#CBA36B")]

var van: Node2D                    ## het dier; null = het ligt los
var _p: Array[Vector2] = []

func _init(n: Node2D) -> void:
	van = n
	z_as_relative = false
	z_index = 3
	var kant := -1.0 if n.kijkt in [0, 1] else 1.0
	for i in 16: _p.append(n.position + Vector2(kant * (6.0 + i * 2.6), 2.0 + sin(i * 0.8) * 2.4))

## Het glijdt van zijn buik: het hele touw op een hoopje, bij `waar` of anders waar hij staat.
func los(waar := Vector2.INF) -> void:
	if van == null: return
	var hier := van.position if waar == Vector2.INF else waar
	visible = true
	van = null
	for i in _p.size(): _p[i] = hier + Vector2(-16.0 + cos(i * 1.1) * (9.0 - i * 0.2), 6.0 + sin(i * 1.1) * 3.4)
	queue_redraw()

func _process(_delta: float) -> void:
	if van == null or not is_instance_valid(van): return
	visible = van.visible
	var begin := van.position + Vector2(-5.0 if van.kijkt in [0, 1] else 5.0, -2.0)
	if begin.distance_to(_p[0]) < 0.3: return
	_p[0] = begin
	var stuk := LANG / (_p.size() - 1)
	for i in range(1, _p.size()):
		var d := _p[i] - _p[i - 1]
		if d.length() > stuk: _p[i] = _p[i - 1] + d.normalized() * stuk
	queue_redraw()

func _draw() -> void:
	var nr := 0
	for i in _p.size() - 1:
		for k in 4:
			var q := _p[i].lerp(_p[i + 1], k / 4.0).round()
			draw_rect(Rect2(q + Vector2(0, 1), Vector2(2, 2)), Color("#7F6148"))
			draw_rect(Rect2(q, Vector2(2, 2)), KLEUR[(nr / 2) % 2])
			nr += 1
