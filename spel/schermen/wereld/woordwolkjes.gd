# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Wat het kind bij Soes op de wolken van papier schreef ("De wolken van Soes", stof papier) blijft boven de plek hangen, tot het gaat regenen: in plaats van de
## lege wolkjes die daar al dreven (de dingen in HIER). Een tik laat er een opspringen.
##   Woordwolkjes.leg(wereld)

const VEL := "wolken"
const HIER: Array[String] = ["wolkjes", "wolkje2", "wolkje3"]

var _t := randf() * 5.0
var _s: Array[Sprite2D] = []
var _bij: Array[Vector2] = []
var _woord: Array[String] = []
var _wip: Array[float] = []

static func leg(w: Scherm) -> void:
	var toneel: Node2D = w.call("toneel")
	var oud := toneel.get_node_or_null("woordwolkjes")
	if oud != null: oud.free()
	var waar := HIER.map(func(id: String) -> Dictionary: return w.call("ding", id)).filter(func(d: Dictionary) -> bool: return not d.is_empty() and not d.get("weg", false))
	var woorden := str(Staat.verhaal.get("wolken", "")).split("+", false) if Verhaal.nu != null else PackedStringArray()      # "vis+sok": een lijst overleeft het bewaren niet (Staat._plat)
	if waar.is_empty() or woorden.is_empty() or w.get("avond") == true or Staat.heeft("rijm_goed"): return
	var n := (load("res://schermen/wereld/woordwolkjes.gd") as GDScript).new() as Node2D
	n.name = "woordwolkjes"
	n.z_index = 1
	toneel.add_child(n)
	for i in mini(waar.size(), woorden.size()):
		n._hang(woorden[i], (w.call("vlak_van", waar[i]["g"]["id"]) as Rect2).get_center())
		waar[i]["s"].hide()

func _init() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _hang(woord: String, waar: Vector2) -> void:
	var q := Platen.plaat(VEL, "papier/klein/" + woord)
	if q == null: return
	var s := Sprite2D.new()
	s.centered = false
	s.texture = q.tex
	s.offset = q.schuif
	s.position = waar
	add_child(s)
	_s.append(s)
	_bij.append(waar)
	_woord.append(woord)
	_wip.append(0.0)

func _process(delta: float) -> void:
	if Hoofd.rust: return
	_t += delta
	for i in _s.size():
		_wip[i] = maxf(0.0, _wip[i] - delta * 2.0)
		_s[i].position = (_bij[i] + Vector2(sin(_t * 0.35 + i * 1.7) * 5.0, sin(_t * 0.6 + i * 2.3) * 2.0 - sin(_wip[i] * PI) * 12.0)).round()

## Tikt het kind er een aan (kunstpixels)? Dan springt hij op.
func tik(px: Vector2) -> bool:
	for i in _s.size():
		if not Rect2(_s[i].position - Vector2(28, 22), Vector2(56, 44)).has_point(px): continue
		_wip[i] = 1.0
		Geluid.speel("papier")
		return true
	return false
