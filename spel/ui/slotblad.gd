# SPDX-License-Identifier: GPL-3.0-or-later
class_name Slotblad
extends Control
## De allerlaatste bladzij van het plakboek: de acht regels van de borden, wat het kind niet kan, en een komma. Want dan komt er nog iets.
## De zinnen staan in dal.json ("laatste"). Voor het plakboek (boekje/jaar.gd) en het slot van het laatste verhaal (schermen/uit).
##   var b := Slotblad.maak(312.0)

const PX := PixelVak.PX
const RAND := 16.0

var zinnen: Array[Dictionary] = []
var _maat := 18

static func maak(breed: float) -> Slotblad:
	var b := Slotblad.new()
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.zinnen = Dal.laatste()
	while b._maat > 13 and b.zinnen.any(func(z: Dictionary) -> bool: return Stijl.LEES.get_string_size(z["tekst"], HORIZONTAL_ALIGNMENT_LEFT, -1, b._maat).x > breed - 2.0 * RAND): b._maat -= 1
	b.size = Vector2(breed, 54.0 + b._hoog() * (b.zinnen.size() + 1.0) + 58.0)
	return b

func _hoog() -> float: return _maat * 1.62

func _draw() -> void:
	var ci := get_canvas_item()
	PixelVak._vorm(ci, Rect2(3, 5, size.x - 2.0, size.y - 4.0), Color(Stijl.RAND, 0.2), 1)
	PixelVak._vorm(ci, Rect2(0, 0, size.x - 2.0, size.y - 3.0), Stijl.RAND, 1)
	PixelVak._vorm(ci, Rect2(PX, PX, size.x - 2.0 - 2.0 * PX, size.y - 3.0 - 2.0 * PX), Color("fff8e8"), 0)
	draw_string(Stijl.KNOP, Vector2(0.0, 32.0), str(Dal.lijst()["laatste"]["kop"]), HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Stijl.INKT)
	var y := 54.0
	for i in zinnen.size():
		if i == zinnen.size() - 1:                       # de borden zijn op: dit zei het kind zelf
			y += _hoog() * 0.35
			for x in range(int(RAND), int(size.x - RAND), 12): draw_rect(Rect2(x, y, 6.0, PX), Color(Stijl.RAND, 0.5))
			y += _hoog() * 0.65
		draw_string(Stijl.LEES_VET if i % 2 == 1 or i == zinnen.size() - 1 else Stijl.LEES, Vector2(RAND, y + Stijl.LEES.get_ascent(_maat)), zinnen[i]["tekst"], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat, Stijl.INKT)
		y += _hoog()
	draw_string_outline(Stijl.LEES_VET, Vector2(0.0, y + 30.0), ",", HORIZONTAL_ALIGNMENT_CENTER, size.x, 72, 6, Stijl.RAND)      # de komma, van goud
	draw_string(Stijl.LEES_VET, Vector2(0.0, y + 30.0), ",", HORIZONTAL_ALIGNMENT_CENTER, size.x, 72, Color("f6cb52"))
