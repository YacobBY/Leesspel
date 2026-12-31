# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Een plankje met een woord. Tikken is genoeg; slepen mag ook. Het ligt op zijn plaats op de werkbank (`thuis`) of hangt op het bord (`haak`).
signal getikt()
signal gesleept(naar: Vector2)            ## losgelaten, met het midden van het plankje in de coordinaten van het spel


var woord := "":
	set(w):
		woord = w
		queue_redraw()
var letter := 22
var thuis := Vector2.ZERO
var haak := Vector2.ZERO
var hangt := false
var wijst := false:                       ## Komma wijst ernaar: het gloeit
	set(w):
		wijst = w
		queue_redraw()
var _druk := Vector2.INF
var _sleept := false
var _t := 0.0
var _tw: Tween
var _vak := PixelVak.maak(Color("eccf9f"), Color("7a5b45"), Vector2.ZERO, 3)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_druk = e.position
			_sleept = false
		elif _druk.is_finite():
			_druk = Vector2.INF
			if _sleept: gesleept.emit(position + size * 0.5)
			else: getikt.emit()
			_sleept = false
	elif e is InputEventMouseMotion and _druk.is_finite():
		if not _sleept and e.position.distance_to(_druk) > 10.0:
			_sleept = true
			if _tw != null: _tw.kill()
			move_to_front()
			Geluid.speel("tik")
		if _sleept: position += e.position - _druk

## Naar zijn plaats: het bord of de bank.
func ga(s := 0.16) -> void:
	var naar := haak if hangt else thuis
	if _tw != null: _tw.kill()
	if Hoofd.rust or not is_inside_tree() or s <= 0.0:
		position = naar
		return
	_tw = create_tween()
	_tw.tween_property(self, "position", naar, s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _process(delta: float) -> void:
	if not wijst: return
	_t += delta
	queue_redraw()

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	if wijst: draw_rect(r.grow(4.0 + 2.0 * sin(_t * 5.0)), Color(1.0, 0.82, 0.35, 0.75))
	draw_style_box(_vak, r)
	for x: float in [10.0, size.x - 10.0 - PixelVak.PX * 2]: draw_rect(Rect2(x, 8, PixelVak.PX * 2, PixelVak.PX * 2), Color("a9764a"))
	var f := Stijl.LEES
	var letter := self.letter
	while letter > 16 and f.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, letter).x > size.x - 20.0: letter -= 1      # "twaalf" op het smalste plankje
	var hoog := f.get_ascent(letter) + f.get_descent(letter)
	draw_string(f, Vector2(0, (size.y - 4.0 - hoog) * 0.5 + f.get_ascent(letter)), woord, HORIZONTAL_ALIGNMENT_CENTER, size.x, letter, Stijl.INKT)
