# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Terwijl een slaper doet wat er stond, ligt het gelezen kaartje nog in het vel: zo ziet het kind dat het van zijn woorden komt.

const RAND := Vector2(16, 12)
var _rijen: Array[String] = []
var _open := 0.0
var _aan := false
var _maat := 28
var _tekst := ""

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 1

## `opnieuw`: de bladzij is anders, dus de zin breekt misschien ook anders af.
func leg(r: Rect2, opnieuw := false) -> void:
	position = r.position
	size = r.size
	if opnieuw and _aan: _verdeel()
	queue_redraw()

func toon(tekst: String) -> void:
	_tekst = tekst
	_verdeel()
	_aan = true
	_open = 1.0 if Hoofd.rust else 0.0
	queue_redraw()

func _verdeel() -> void:
	var tekst := _tekst
	var ruim := size.x - 2.0 * RAND.x - 8.0
	_maat = Stijl.maat_kind() + (6 if size.y > 130.0 else 0)
	while _maat > Stijl.maat_kind() and _breek(tekst, _maat, ruim).size() > _breek(tekst, Stijl.maat_kind(), ruim).size(): _maat -= 1      # zo groot als past
	_rijen = _breek(tekst, _maat, ruim)

func weg() -> void:
	_aan = false
	queue_redraw()

func _process(delta: float) -> void:
	if not _aan or _open >= 1.0: return
	_open = minf(1.0, _open + delta * 5.5)
	queue_redraw()

func _draw() -> void:
	if not _aan or _rijen.is_empty(): return
	var hoog := _maat * 1.36
	var breed := 0.0
	for r in _rijen: breed = maxf(breed, _lang(r))
	var veer := 1.0 + sin(_open * PI) * 0.05                    # hij springt even naar voren
	var doos := Vector2(breed, _rijen.size() * hoog) + 2.0 * RAND
	var midden := Vector2(size.x * 0.5, minf(size.y * 0.5, 30.0 + doos.y * 0.5 + maxf(0.0, size.y - 220.0) * 0.4))
	draw_set_transform(midden * (1.0 - veer), 0.0, Vector2(veer, veer))
	var vlak := Rect2(midden - doos * 0.5, doos)
	PixelVak._vorm(get_canvas_item(), vlak.grow(2.0 * PixelVak.PX), Stijl.RAND, 5)
	PixelVak._vorm(get_canvas_item(), vlak, Stijl.GEEL, 4)
	for i in _rijen.size():
		var lang := _lang(_rijen[i])
		var p := Vector2(midden.x - lang * 0.5, vlak.position.y + RAND.y + (i + 0.78) * hoog)
		draw_string(Stijl.LEES, p, _rijen[i], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat, Stijl.GELEZEN)
		draw_rect(Rect2(p.x, p.y + 5.0, lang, 2.0 * PixelVak.PX), Color(Stijl.GELEZEN, 0.4))
	draw_set_transform(Vector2.ZERO)

func _lang(r: String) -> float: return Stijl.LEES.get_string_size(r, HORIZONTAL_ALIGNMENT_LEFT, -1, _maat).x

static func _breek(tekst: String, maat: int, breed: float) -> Array[String]:
	var uit: Array[String] = [""]
	for w in tekst.split(" "):
		var met := w if uit[-1] == "" else uit[-1] + " " + w
		if uit[-1] != "" and Stijl.LEES.get_string_size(met, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x > breed: uit.append(w)
		else: uit[-1] = met
	return uit
