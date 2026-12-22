# SPDX-License-Identifier: GPL-3.0-or-later
class_name LeesZin
extends HFlowContainer
## Een zin waarvan de woorden mee kleuren. Elk woord is een eigen Label, gelijk aan `zin.split(" ")` en dus aan `raak` van het oor.
## Een gekleurd woord blijft gekleurd. Er is geen kleur voor "fout", en die komt er ook niet.
##   z.kleur([true, false, ...])   z.gloei = 2 (dat woord gloeit zacht; -1 = geen)   z.woord_op(punt) -> int   z.golf()

const STREEP_S := 0.14          ## zo lang groeit de streep onder een gehoord woord

class Woord extends Label:
	var gelezen := false
	var streep := 0.0:
		set(w):
			streep = w
			queue_redraw()
	func _draw() -> void:
		if not gelezen: return
		var y := get_theme_font("font").get_ascent(get_theme_font_size("font_size")) + 3.0
		draw_rect(Rect2(0, y, size.x * streep, 2.0 * PixelVak.PX), Stijl.GELEZEN)

var zin := ""
var gloei := -1:
	set(w):
		if w == gloei: return
		gloei = w
		_tijd = 0.0
		set_process(w >= 0)
		queue_redraw()
var _tijd := 0.0

static func maak(tekst: String, maat := 0) -> LeesZin:
	var z := LeesZin.new()
	z.zet(tekst, maat if maat > 0 else Stijl.maat_kind())
	return z

func _ready() -> void:
	set_process(gloei >= 0)

func zet(tekst: String, maat: int) -> void:
	zin = tekst
	gloei = -1
	for k in get_children():
		remove_child(k)
		k.queue_free()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("h_separation", tussen(maat))
	add_theme_constant_override("v_separation", 0)
	for w in tekst.split(" "):
		var l := Woord.new()
		l.text = w
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_font_size_override("font_size", maat)
		add_child(l)

static func tussen(maat: int) -> int:
	return roundi(maat * 0.29)

## Hoe hoog wordt een zin bij deze breedte? Zonder te wachten op de opmaak.
static func hoogte(tekst: String, maat: int, breed: float) -> float:
	var x := 0.0
	var regels := 1
	for w in tekst.split(" "):
		var b := ceilf(Stijl.LEES.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x)
		if x > 0.0 and x + b > breed:
			regels += 1
			x = 0.0
		x += b + tussen(maat)
	return regels * ceilf(Stijl.LEES.get_height(maat))

func raak() -> Array[bool]:
	var uit: Array[bool] = []
	for w: Woord in get_children(): uit.append(w.gelezen)
	return uit

## Kleurt bij wat gehoord is; nooit terug. Geeft hoeveel woorden er nieuw bij kwamen.
func kleur(nieuw: Array) -> int:
	var erbij := 0
	for i in mini(get_child_count(), nieuw.size()):
		var w: Woord = get_child(i)
		if bool(nieuw[i]) and not w.gelezen:
			w.gelezen = true
			w.add_theme_color_override("font_color", Stijl.GELEZEN)
			if is_inside_tree() and not Hoofd.rust: w.create_tween().tween_property(w, "streep", 1.0, STREEP_S)
			else: w.streep = 1.0
			erbij += 1
			if gloei == i: gloei = -1
	return erbij

func kleur_alles() -> void:
	var a := []
	a.resize(get_child_count())
	a.fill(true)
	kleur(a)

## Kleurt de rest een voor een, van links naar rechts.
func veeg(per := 0.05) -> void:
	if not Hoofd.rust:
		for i in get_child_count():
			if get_child(i).gelezen: continue
			var een := []
			een.resize(i + 1)
			een.fill(false)
			een[i] = true
			kleur(een)
			await get_tree().create_timer(per).timeout
	kleur_alles()

## De woorden springen een voor een even op: de zin is af.
func golf() -> void:
	if Hoofd.rust or not is_inside_tree(): return
	for i in get_child_count():
		var w: Woord = get_child(i)
		var y := w.position.y
		var t := w.create_tween()
		t.tween_interval(i * 0.045)
		t.tween_property(w, "position:y", y - 5.0 * PixelVak.PX, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(w, "position:y", y, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

## Het woord onder dit punt (eigen coordinaten), met wat ruimte eromheen; -1 als daar niets staat.
func woord_op(punt: Vector2) -> int:
	for i in get_child_count():
		var w: Woord = get_child(i)
		if Rect2(w.position, w.size).grow_individual(4, 1, 4, 1).has_point(punt): return i
	return -1

func woord_vlak(i: int) -> Rect2:
	var w: Woord = get_child(i)
	return Rect2(w.global_position, w.size)

func _process(delta: float) -> void:
	_tijd += delta
	queue_redraw()

## De gloed ligt achter de letters, in vier rustige treden. Het contrast van de letters blijft ruim genoeg.
func _draw() -> void:
	if gloei < 0 or gloei >= get_child_count(): return
	var w: Woord = get_child(gloei)
	var sterk := roundf((0.5 - 0.5 * cos(_tijd * TAU / 1.6)) * 3.0) / 3.0
	PixelVak._vorm(get_canvas_item(), Rect2(w.position, w.size).grow_individual(5, 0, 5, 0), Color(Stijl.ROZE, 0.35 + 0.65 * sterk), 3)
