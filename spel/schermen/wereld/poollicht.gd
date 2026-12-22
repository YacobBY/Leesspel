# SPDX-License-Identifier: GPL-3.0-or-later
extends ColorRect
## Het poollicht boven een plek (`licht: "poollicht"`): het danst in de lucht, achter daken en bergen langs. Komt langzaam op en gaat langzaam weg.
##   Poollicht.leg(wereld)       na elke wissel van licht: legt neer wat er hoort, of laat het gaan. Waar geen lucht te zien is gebeurt er niets.

const SHADER := preload("res://schermen/wereld/poollicht.gdshader")
const OP := 2.5                    ## s om op te komen
const HZ := 12.0

var _t := randf() * 60.0
var _toont := 0.0
var _wil := 1.0

static func leg(w: Control) -> void:
	var er: Node = w._toneel.get_node_or_null("poollicht")
	if er != null:
		er._wil = 1.0 if w.licht == "poollicht" else 0.0
		return
	var g := Platen._json("res://beeld/leven_grond.json")
	var lucht: Array = g.get("plekken", {}).get(w.plek["id"], {}).get("lucht", [])
	if w.licht != "poollicht" or lucht.is_empty(): return
	var p := (load("res://schermen/wereld/poollicht.gd") as GDScript).new() as ColorRect
	p.name = "poollicht"
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size = Vector2(lucht.size() * int(g.get("stap", 2)), maxf(1.0, lucht.max()))
	var rij := Image.create_empty(lucht.size(), 1, false, Image.FORMAT_RGB8)
	for x in lucht.size(): rij.set_pixel(x, 0, Color(clampf(float(lucht[x]) / 255.0, 0.0, 1.0), 0.0, 0.0))
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("lucht", ImageTexture.create_from_image(rij))
	m.set_shader_parameter("maat", p.size)
	p.material = m
	if Hoofd.rust: p._toont = 1.0
	p._zet()
	w._toneel.add_child(p)
	w._toneel.move_child(p, 1)                           # net voor de achtergrond

func _zet() -> void:
	(material as ShaderMaterial).set_shader_parameter("tijd", floorf(_t * HZ) / HZ)
	(material as ShaderMaterial).set_shader_parameter("sterk", _toont)

func _process(delta: float) -> void:
	if Hoofd.rust: return
	_t += delta
	_toont = move_toward(_toont, _wil, delta / OP)
	if _toont <= 0.0 and _wil <= 0.0: queue_free()
	else: _zet()
