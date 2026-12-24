# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Wat een kikker zingt, in het vel onderin: elk woord licht op als het geklonken heeft. Meer regels mogen, met een regeleinde ertussen.

const KLEUR := {"l": Color("5e9e52"), "m": Color("d9803f"), "h": Color("4f86c6")}

var _woorden: Array[Dictionary] = []      ## {t, r, n: noot of "", hop: ms}
var _tekst := ""
var _maat := 28
var _nu := -1

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func zet(tekst: String, vak: Rect2) -> void:
	_tekst = tekst
	position = vak.position
	size = vak.size
	_nu = -1
	_woorden.clear()
	for m: int in [30, 28, 26, 24, 22]:                        # de grootste letter waarmee het past
		_maat = m
		if _leg(tekst) <= vak.size.y: break
	show()
	queue_redraw()

## Dezelfde woorden in een ander vak (het toestel is gedraaid); wat al klonk blijft gekleurd.
func leg(vak: Rect2) -> void:
	var noten := _woorden.map(func(w: Dictionary) -> String: return w["n"])
	var nu := _nu
	zet(_tekst, vak)
	for i in noten.size(): _woorden[i]["n"] = noten[i]
	_nu = nu

func _leg(tekst: String) -> float:
	_woorden.clear()
	var hoog := Stijl.LEES.get_height(_maat) + 8.0
	var spatie := _maat * 0.42
	var rijen: Array = [[]]
	var x := 0.0
	for regel in tekst.split("\n"):
		for w in regel.split(" ", false):
			var b := Stijl.LEES.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, _maat).x
			if x > 0.0 and x + b > size.x - 16.0:
				rijen.append([])
				x = 0.0
			rijen[-1].append([w, b])
			x += b + spatie
		if regel != tekst.split("\n")[-1]:
			rijen.append([])
			x = 0.0
	var totaal := hoog * rijen.size()
	var y := (size.y - totaal) * 0.5
	for rij: Array in rijen:
		var breed := -spatie
		for w: Array in rij: breed += w[1] + spatie
		x = (size.x - breed) * 0.5
		for w: Array in rij:
			_woorden.append({"t": w[0], "r": Rect2(x, y, w[1], hoog), "n": "", "hop": 0.0})
			x += w[1] + spatie
		y += hoog
	return totaal

func licht(i: int, noot: String) -> void:
	if i >= _woorden.size(): return
	_nu = i
	_woorden[i]["n"] = noot
	_woorden[i]["hop"] = 240.0
	queue_redraw()

## Opnieuw, voor de tweede keer.
func dof() -> void:
	_nu = -1
	for w in _woorden: w["n"] = ""
	queue_redraw()

func aantal() -> int: return _woorden.size()

## Waar woord i staat, in de coordinaten van wie dit vasthoudt.
func midden(i: int) -> Vector2: return position + (_woorden[i]["r"] as Rect2).get_center() if i < _woorden.size() else position + size * 0.5

func _process(delta: float) -> void:
	var beweegt := false
	for w in _woorden:
		if w["hop"] <= 0.0: continue
		w["hop"] = maxf(0.0, w["hop"] - delta * 1000.0)
		beweegt = true
	if beweegt: queue_redraw()

func _draw() -> void:
	var op := Stijl.LEES.get_ascent(_maat)
	for i in _woorden.size():
		var w := _woorden[i]
		var r: Rect2 = w["r"]
		var hop := -roundf(sin(w["hop"] / 240.0 * PI) * 5.0)
		if i == _nu: PixelVak._vorm(get_canvas_item(), Rect2(r.position + Vector2(-6, 2 + hop), r.size + Vector2(12, -2)), Stijl.GEEL, 3)
		draw_string(Stijl.LEES, r.position + Vector2(0, op + 4.0 + hop), w["t"], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat, Stijl.INKT)
		if w["n"] != "": draw_rect(Rect2(r.position + Vector2(0, op + 8.0 + hop), Vector2(r.size.x, 2.0 * PixelVak.PX)), KLEUR[w["n"]])
