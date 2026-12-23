# SPDX-License-Identifier: GPL-3.0-or-later
class_name LeesZin
extends HFlowContainer
## Een zin waarvan de woorden mee kleuren. Elk woord is een eigen Label, gelijk aan `zin.split(" ")` en dus aan `raak` van het oor.
## Een gekleurd woord blijft gekleurd. Er is geen kleur voor "fout", en die komt er ook niet.
##   z.kleur([true, false, ...])   z.gloei = 2 (dat woord gloeit zacht; -1 = geen)   z.woord_op(punt) -> int   z.golf()

const WIJS := 3                 ## over zoveel woorden loopt de gloed van wijs()
const WIJS_S := 0.45            ## ... zo lang per woord
const STREEP_S := 0.14          ## zo lang groeit de streep onder een gehoord woord

class Woord extends Label:
	var gelezen := false
	var kleur_af := Stijl.GELEZEN
	var streep := 0.0:
		set(w):
			streep = w
			queue_redraw()
	func _draw() -> void:
		if not gelezen: return
		var y := get_theme_font("font").get_ascent(get_theme_font_size("font_size")) + 3.0
		draw_rect(Rect2(0, y, size.x * streep, 2.0 * PixelVak.PX), kleur_af)

var zin := ""
var gloei := -1:
	set(w):
		if w == gloei: return
		gloei = w
		_tijd = 0.0
		set_process(w >= 0)
		queue_redraw()
var steen := -1                 ## dit woord staat op een losse steen (-1 = geen)
var ijs := false                ## na het laatste woord staat er nog een, onder een bobbel ijs: het kind leest het niet
var _midden := []               ## elk woord op zijn eigen steen: waar de stenen zijn (alleen op de mat, LeesBord)
var _tijd := 0.0
var _wijst: Tween

static func maak(tekst: String, maat := 0) -> LeesZin:
	var z := LeesZin.new()
	z.zet(tekst, maat if maat > 0 else Stijl.maat_kind())
	return z

## Op een donker blad: lichte letters, en geel als ze gelezen zijn. Beide ruim leesbaar op Stijl.INKT.
func zet_donker() -> void:
	for w: Woord in get_children():
		if w.get_index() == steen: continue
		w.kleur_af = Color("ffd76a")
		w.add_theme_color_override("font_color", Color("f3ecff"))

func _ready() -> void:
	set_process(gloei >= 0)

func zet(tekst: String, maat: int) -> void:
	zin = tekst
	gloei = -1
	for k in get_children():
		remove_child(k)
		k.queue_free()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST        # de losse steen onder een woord; de letters zelf glad
	add_theme_constant_override("h_separation", tussen(maat))
	add_theme_constant_override("v_separation", 0)
	for w in tekst.split(" "):
		var l := Woord.new()
		l.text = w
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		l.add_theme_font_size_override("font_size", maat)
		add_child(l)

func zet_maat(maat: int) -> void:
	add_theme_constant_override("h_separation", tussen(maat))
	for w: Woord in get_children(): w.add_theme_font_size_override("font_size", maat)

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

func zet_op_stenen(midden: Array) -> void:
	_midden = midden
	alignment = FlowContainer.ALIGNMENT_BEGIN

func _notification(wat: int) -> void:
	if wat == NOTIFICATION_SORT_CHILDREN: for i in mini(_midden.size(), get_child_count()): get_child(i).position = Vector2(roundf(_midden[i] - get_child(i).size.x * 0.5), 0.0)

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
			w.add_theme_color_override("font_color", w.kleur_af)
			if is_inside_tree() and not Hoofd.rust: w.create_tween().tween_property(w, "streep", 1.0, STREEP_S)
			else: w.streep = 1.0
			erbij += 1
			if gloei == i: gloei = -1
	if erbij > 0:
		if _wijst != null: _wijst.kill()
		if not _midden.is_empty(): queue_redraw()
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

## Hier kun je beginnen: de gloed loopt over een paar woorden, vanaf `van`.
func wijs(van: int) -> void:
	if van >= get_child_count(): return
	if _wijst != null: _wijst.kill()
	_licht_op(van)
	if Hoofd.rust or not is_inside_tree(): return
	_wijst = create_tween()
	for i in range(van + 1, mini(van + WIJS, get_child_count())): _wijst.tween_callback(_licht_op.bind(i)).set_delay(WIJS_S)
	_wijst.tween_callback(set.bind("gloei", -1)).set_delay(WIJS_S)

## Deze gloed is kort, en begint dus meteen helder.
func _licht_op(i: int) -> void:
	gloei = i
	_tijd = 0.5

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
	for i in mini(_midden.size(), get_child_count()):
		if get_child(i).gelezen: _leg("steen_licht#%d" % i, Vector2(_midden[i], size.y * 0.5))
	if steen >= 0 and steen < get_child_count():
		var s: Woord = get_child(steen)
		var k := _breedte(s.size.x)
		_leg("woordsteen#%d" % k, s.position + Vector2((22.0 + 8.0 * k) * PixelVak.PX - 2.0, s.size.y * 0.5))
	if ijs and get_child_count() > 0:
		var s: Woord = get_child(-1)
		var naast := size.x - s.position.x - s.size.x - 6.0
		var onder := naast < 44.0 * PixelVak.PX                 # past het er niet meer naast, dan begint het woord op een nieuwe regel, zoals elk woord
		var k := _breedte(minf(naast, 90.0) - 14.0) if not onder else 0
		var m := s.position + Vector2(s.size.x + 6.0 + (22.0 + 8.0 * k) * PixelVak.PX, s.size.y * 0.5)
		if onder: m = Vector2(2.0 + 22.0 * PixelVak.PX, s.position.y + s.size.y * 1.5 + 4.0)
		var hoog := s.position.y + s.size.y * 2.0 + 6.0 if onder else 0.0
		if absf(custom_minimum_size.y - hoog) > 0.5: set_deferred("custom_minimum_size", Vector2(custom_minimum_size.x, hoog))
		var maat := s.get_theme_font_size("font_size")
		_leg("woordijs#%d" % k, m)
		var af := (s.size.y - Stijl.LEES_VET.get_height(maat)) * 0.5 + Stijl.LEES_VET.get_ascent(maat)      # de eerste letter schemert erdoor: daar heeft het maatje het over
		draw_string(Stijl.LEES_VET, Vector2(m.x - (22.0 + 8.0 * k) * PixelVak.PX + 12.0, m.y - s.size.y * 0.5 + af), "b", HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Color("3f6f9f", 0.78))
	if gloei < 0 or gloei >= get_child_count(): return
	var w: Woord = get_child(gloei)
	var sterk := roundf((0.5 - 0.5 * cos(_tijd * TAU / 1.6)) * 3.0) / 3.0
	PixelVak._vorm(get_canvas_item(), Rect2(w.position, w.size).grow_individual(5, 0, 5, 0), Color(Stijl.ROZE, 0.35 + 0.65 * sterk), 3)

## De smalste losse steen (0 tot 4, van 44 tot 108 breed) waar een woord van deze breedte op past; hij begint vlak voor het woord.
static func _breedte(b: float) -> int:
	return clampi(ceili(((b + 9.0) / PixelVak.PX - 44.0) / 16.0), 0, 4)

## Een plaatje uit beeld/leesding met zijn midden op `m`, achter de letters.
func _leg(naam: String, m: Vector2) -> void:
	var q := Platen.plaat("leesding", naam)
	if q != null: draw_texture_rect(q.tex, Rect2(((m + q.schuif * PixelVak.PX) / PixelVak.PX).round() * PixelVak.PX, q.maat() * PixelVak.PX), false)
