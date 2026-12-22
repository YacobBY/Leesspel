# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Het wijsje zoals het er nu bij ligt: vijf belletjes, laag, midden of hoog, recht onder hun lelie. Wie zonder geluid speelt ziet zo wat hij maakt.

const Y := {"l": 1.0, "m": 0.5, "h": 0.0}

var stand := "lmlml"
var _y: Array[float] = [1.0, 0.5, 1.0, 0.5, 1.0]
var _hop: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
var _px := 4.0 / 3.0
var _x: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func leg(vak: Rect2, xen: Array, px: float) -> void:
	position = vak.position
	size = vak.size
	_px = px
	for i in 5: _x[i] = float(xen[i]) - position.x
	queue_redraw()

func zet(s: String) -> void:
	stand = s
	if Hoofd.rust: for i in 5: _y[i] = Y[s[i]]

func hop(i: int) -> void: _hop[i] = 260.0

func _process(delta: float) -> void:
	for i in 5:
		_y[i] = lerpf(_y[i], Y[stand[i]], 1.0 - exp(-14.0 * delta))
		_hop[i] = maxf(0.0, _hop[i] - delta * 1000.0)
	queue_redraw()

func _draw() -> void:
	var hoog := size.y - 11.0 * _px
	for i in 3: for x in range(int(_x[0] - 14.0), int(_x[4] + 14.0), 8): draw_rect(Rect2(x, 5.0 * _px + hoog * i * 0.5, 3.0, _px), Color(Stijl.RAND, 0.16))      # drie stippellijntjes
	for i in 5:
		var q := Platen.plaat("koor", "bel/%s#0" % stand[i])
		if q == null: continue
		var p := Vector2(_x[i], 5.0 * _px + hoog * _y[i] - roundf(sin(_hop[i] / 260.0 * PI) * 6.0))
		draw_texture_rect(q.tex, Rect2(p + q.schuif * _px, q.maat() * _px), false)
