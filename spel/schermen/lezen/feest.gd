# SPDX-License-Identifier: GPL-3.0-or-later
class_name Feest
extends Control
## Een klein feestje: sterretjes die van een zin af springen en meteen weer weg zijn.

const VORM := [["..#..", "..#..", "#####", "..#..", "..#.."], [".#.", "###", ".#."], ["#"]]
const KLEUR: Array[Color] = [Color("ffd76a"), Color("f29ab2"), Color("ffffff"), Color("b9a3e0")]
const DUUR := 0.85

var _tijd := 0.0
var _sterren: Array[Dictionary] = []

static func bij(ouder: Control, vlak: Rect2) -> void:
	var f := Feest.new()
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 16:
		var boven := i % 2 == 0
		var x := vlak.position.x + vlak.size.x * (i + randf()) / 16.0
		f._sterren.append({"p": Vector2(x, vlak.position.y if boven else vlak.end.y), "v": Vector2(randf_range(-40, 40), randf_range(-150, -60) if boven else randf_range(-60, 30)),
			"k": KLEUR[i % KLEUR.size()], "w": randf_range(0.0, 0.2)})
	ouder.add_child(f)

func _process(delta: float) -> void:
	_tijd += delta
	if _tijd > DUUR + 0.2: queue_free()
	queue_redraw()

func _draw() -> void:
	var p := 2.0 * PixelVak.PX
	for s in _sterren:
		var t: float = (_tijd - s["w"]) / DUUR
		if t < 0.0 or t >= 1.0: continue
		var v: Array = VORM[int(t * VORM.size())]
		var m: Vector2 = s["p"] + s["v"] * t + Vector2(0, 130.0 * t * t)
		m = (m / p).round() * p
		var half := v.size() * 0.5 * p
		for rand_ in [true, false]:
			for y in v.size():
				for x in str(v[y]).length():
					if v[y][x] != "#": continue
					var r := Rect2(m + Vector2(x, y) * p - Vector2(half, half), Vector2(p, p))
					draw_rect(r.grow(p * 0.5) if rand_ else r, Stijl.RAND if rand_ else s["k"])
