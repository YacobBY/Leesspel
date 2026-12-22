# SPDX-License-Identifier: GPL-3.0-or-later
class_name RoepBeeld
extends Node2D
## Op het feest roept het kind iets naar de wind, en dan gebeurt het ook: hoeden waaien weg, er rolt een kaas aan, of de vlieger stijgt.
## Hangt in het toneel van de wereld (kunstpixels) en ruimt zichzelf op.
##   var b := RoepBeeld.new() ; toneel.add_child(b) ; var ms := b.begin("hoeden", wereld)       "hoeden" | "kaas" | "vlieger"
## Een ander verhaal mag er in aflevering.json om vragen met het gevolg ["beeld", naam].

const DUUR := {"hoeden": 2600, "kaas": 2500, "vlieger": 2900}
const BREED := 270.0

var _soort := ""
var _t := 0.0
var _links := 0.0                   ## linkerkant van wat er in beeld is
var _dingen: Array[Dictionary] = []     ## {s: Sprite2D, van: Vector2, na: s wachten, n: nummer}
var _hand := Vector2.ZERO

## Geeft hoeveel ms het kind ernaar kan kijken.
func begin(soort: String, wereld: Node) -> int:
	_soort = soort
	z_index = 3500
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_links = float(wereld.get("_cam"))
	var dieren: Dictionary = wereld.get("_dieren")
	var held: Node2D = dieren.get("speler", dieren.get("maatje"))
	_hand = held.position + Vector2(-9, -26) if held != null else Vector2(_links + 135.0, 260.0)
	match soort:
		"hoeden":
			var platen := ["tas/hoed", "tas/sjaal", "tas/bril", "tas/hoed", "strik/2", "tas/hoed", "strik/4"]
			var i := 0
			for id: String in dieren:
				if id in ["speler", "maatje"] or i >= platen.size(): continue
				if dieren[id].position.x < _links or dieren[id].position.x > _links + BREED: continue
				_erbij(platen[i], dieren[id].position + Vector2(0, -46), i * 0.13, i)
				i += 1
		"kaas": _erbij("kaas", Vector2(_links - 26.0, clampf(_hand.y + 34.0, 250.0, 330.0)), 0.0, 0)
		"vlieger": _erbij("vlieger", _hand, 0.0, 0)
		_: push_warning("RoepBeeld: '%s' ken ik niet" % soort)
	if Hoofd.rust or _dingen.is_empty():
		queue_free()
		return 0
	Geluid.speel({"hoeden": "zwiep", "vlieger": "vlieger", "kaas": "stuiter"}.get(soort, "zwiep"))
	_process(0.0)
	return DUUR.get(soort, 0)

## Vijf noten die je ook ziet: belletjes (of wolkjes stoom, bij de trein) die laag, midden of hoog opstijgen, precies als de noot klinkt.
func wijsje(noten: String, klank: String, wereld: Node) -> void:
	set_process(false)
	z_index = 3500
	var dieren: Dictionary = wereld.get("_dieren")
	var bij: Node2D = dieren.get("speler", dieren.get("maatje"))
	var x: float = clampf(bij.position.x if bij != null else 135.0, float(wereld.get("_cam")) + 60.0, float(wereld.get("_cam")) + BREED - 60.0)
	if not Hoofd.rust:
		for i in noten.length():
			var b := _Bel.new()
			b.wolk = klank == "trein"
			b.position = Vector2(x - 44.0 + i * 22.0, 190.0)
			add_child(b)
			var t := b.create_tween()
			b.hide()
			t.tween_interval(i * Geluid.WIJSJE_MS / 1000.0)
			t.tween_callback(b.show)
			t.tween_property(b, "position:y", 190.0 - {"l": 34.0, "m": 66.0, "h": 98.0}.get(noten[i], 50.0), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			t.tween_property(b, "modulate:a", 0.0, 0.5)
		await get_tree().create_timer(noten.length() * Geluid.WIJSJE_MS / 1000.0 + 1.4).timeout
	queue_free()

class _Bel extends Node2D:
	var wolk := false
	func _draw() -> void:
		for r: Rect2 in [Rect2(-3, -5, 6, 10), Rect2(-5, -3, 10, 6), Rect2(-4, -4, 8, 8)]: draw_rect(r, Stijl.PAPIER if wolk else Color("7fb7dd"))
		for r: Rect2 in [Rect2(-3, -4, 6, 8), Rect2(-4, -3, 8, 6)]: draw_rect(r, Color.WHITE if wolk else Color("cfe8ee"))
		if not wolk: draw_rect(Rect2(-2, -3, 2, 2), Color.WHITE)

func _erbij(naam: String, van: Vector2, na: float, n: int) -> void:
	var q := Paneel.plaat(naam)
	if q == null: return
	var s := Sprite2D.new()
	s.texture = q.tex
	add_child(s)
	_dingen.append({"s": s, "van": van, "na": na, "n": n})

func _process(delta: float) -> void:
	_t += delta
	for d in _dingen:
		var t := maxf(0.0, _t - float(d["na"]))
		var s: Sprite2D = d["s"]
		var p: Vector2 = d["van"]
		match _soort:
			"hoeden":                       # eerst wipt hij van een hoofd, dan neemt de wind hem mee
				p += Vector2(150.0 * t * t, -34.0 * minf(t * 3.0, 1.0) - 26.0 * t + sin(t * 7.0 + d["n"]) * 7.0 * minf(t, 1.0))
				s.rotation = PI * 0.5 * (int(t * 4.5) % 4)
			"kaas":                         # in sprongen, en dan ligt hij voor je neus
				var deel := clampf(t / 1.7, 0.0, 1.0)
				p.x = lerpf(p.x, _hand.x + 22.0, 1.0 - (1.0 - deel) * (1.0 - deel))
				p.y -= absf(sin(deel * PI * 4.0)) * 20.0 * (1.0 - deel)
				s.rotation = PI * 0.5 * (int(deel * 8.0) % 4)
			"vlieger":
				var op := 1.0 - pow(1.0 - clampf(t / 1.9, 0.0, 1.0), 2.0)
				p = _hand + Vector2(sin(t * 3.2) * 26.0 * op, -op * (_hand.y - 34.0))
		s.position = p.round()
	if _soort == "vlieger": queue_redraw()
	var eind: float = DUUR.get(_soort, 0) / 1000.0 + (30.0 if _soort == "kaas" else 0.4)       # de kaas blijft nog even liggen
	if _t > eind: queue_free()

## Het touwtje van de vlieger, in trapjes zoals de rest.
func _draw() -> void:
	if _soort != "vlieger" or _dingen.is_empty(): return
	var naar: Vector2 = _dingen[0]["s"].position + Vector2(0, 14)
	var n := int(maxf(1.0, _hand.distance_to(naar) / 2.0))
	for i in n:
		var deel := float(i) / n
		draw_rect(Rect2((_hand.lerp(naar, deel) + Vector2(0, sin(deel * PI) * 10.0)).round(), Vector2.ONE), Stijl.PAPIER)
