# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Een klok met twaalf cijfers, een korte dikke en een lange dunne wijzer; het midden is `position`. De plaat komt uit beeld/treinen, de wijzers tekent hij zelf
## in kunstpixels. `tijd` is in minuten: 330 = half zes.

const KLEIN := Color("be5555")
const GROOT := Color("44658f")

var r := 40:                              ## 52, 46, 40 of 36
	set(w):
		r = w
		queue_redraw()
		_cijfers.queue_redraw()
var tijd := 0.0
var gloed_klein := false                  ## hint 1
var gloed_groot := false                  ## hint 2: de grote wijzer, en de helft van de plaat waar hij in staat
var naar := 0:                            ## dit uur licht op: daar is de kleine wijzer naar op weg
	set(w):
		naar = w
		_wijzers.queue_redraw()
var later := 0                            ## een lichte kleine wijzer draait zoveel uur mee vooruit
var _cijfers := Node2D.new()
var _wijzers := Node2D.new()
var _t := 0.0

func _ready() -> void:
	_cijfers.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_cijfers.draw.connect(_teken_cijfers)
	_wijzers.draw.connect(_teken_wijzers)
	add_child(_wijzers)
	add_child(_cijfers)

func _draw() -> void:
	var q := Platen.plaat("treinen", "klok/%d" % r)
	if q != null: draw_texture(q.tex, q.schuif)

func _teken_cijfers() -> void:
	_cijfers.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * 0.25)          # vier keer zo groot getekend: even scherp als de andere letters
	for i in range(1, 13):
		var m := _plek(i) * 4.0
		_cijfers.draw_string(Stijl.KNOP, m + Vector2(-60, r * 0.36), str(i), HORIZONTAL_ALIGNMENT_CENTER, 120, roundi(r * 1.0), Stijl.INKT)

func _plek(uur: int) -> Vector2: return Vector2.from_angle(uur * TAU / 12.0 - PI / 2.0) * r * 0.735

## Draait vooruit naar `naar`; wacht tot hij er is.
func draai(naar: float, s := 0.9) -> void:
	if Hoofd.rust or not is_inside_tree():
		tijd = naar
		_wijzers.queue_redraw()
		return
	Geluid.speel("tiktak")
	var van := fposmod(tijd, 720.0)
	var t := create_tween()
	t.tween_method(_zet, van, van + fposmod(naar - van, 720.0), s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	tijd = naar

func _zet(w: float) -> void:
	tijd = w
	_wijzers.queue_redraw()

func _process(delta: float) -> void:
	if not (gloed_klein or gloed_groot or later > 0 or naar > 0): return
	_t += delta
	_wijzers.queue_redraw()

func hoek_groot() -> float: return fposmod(tijd, 60.0) / 60.0 * TAU - PI / 2.0
static func hoek_klein(m: float) -> float: return fposmod(m, 720.0) / 720.0 * TAU - PI / 2.0

func _teken_wijzers() -> void:
	var puls := 0.5 + 0.5 * sin(_t * 4.0)
	var groot := hoek_groot()
	if gloed_groot:
		var p := PackedVector2Array()
		for i in 25: p.append(Vector2.from_angle(groot + PI * (i / 24.0 - 0.5)) * (r - 5.0))
		_wijzers.draw_colored_polygon(p, Color(1.0, 0.82, 0.35, 0.2 + 0.2 * puls))
		_streep(groot, r * 0.62, 7.0, Color(1.0, 0.78, 0.25, 0.4 + 0.5 * puls))
	if naar > 0: _wijzers.draw_circle(_plek(naar).round(), r * 0.2, Color(1.0, 0.78, 0.25, 0.55 + 0.4 * puls))
	if gloed_klein: _streep(hoek_klein(tijd), r * 0.44, 11.0, Color(1.0, 0.78, 0.25, 0.4 + 0.5 * puls))
	if later > 0:
		var u := minf(fmod(_t, later + 1.6), later)
		_streep(hoek_klein(tijd + 60.0 * (floorf(u) + smoothstep(0.0, 0.7, u - floorf(u)))), r * 0.42, 5.0, Color(KLEIN, 0.45))
	_streep(hoek_klein(tijd), r * 0.42, 5.4, KLEIN)
	_streep(groot, r * 0.61, 2.6, GROOT)                       # hij stopt voor de cijfers: die zijn altijd heel te lezen
	_wijzers.draw_rect(Rect2(-3, -3, 6, 6), Color("4b3f52"))

## Een wijzer in hele pixels.
func _streep(hoek: float, lang: float, dik: float, k: Color) -> void:
	var b := Vector2.from_angle(hoek) * lang
	var doos := Rect2(Vector2.ZERO, Vector2.ZERO).expand(b).grow(dik)
	for y in range(floori(doos.position.y), ceili(doos.end.y)):
		var van := INF
		var tot := -INF
		for x in range(floori(doos.position.x), ceili(doos.end.x)):
			var q := Vector2(x + 0.5, y + 0.5)
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q, Vector2.ZERO, b)) <= dik * 0.5:
				van = minf(van, x)
				tot = maxf(tot, x + 1)
		if tot > van: _wijzers.draw_rect(Rect2(van, y, tot - van, 1), k)
