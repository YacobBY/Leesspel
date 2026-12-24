# SPDX-License-Identifier: GPL-3.0-or-later
extends Ballon
## De ballon van wie op de paal zit (of van wie er luistert): de zin zoals dat dier hem doorzegt. Wat het ervan maakte ligt op een geel vlak en wiebelt; wat
## het liet vallen, tuimelt eraf. Het kind leest hem zelf.
##   var w := Zegwolk.maak_wolk("Rijd een stok een stukje terug.", [false, true, true, ...], "terug", breed)

class Woorden extends LeesZin:
	var anders: Array[bool] = []
	var _wt := 0.0
	func _beweegt() -> bool: return anders.has(true) and not Hoofd.rust
	func _process(delta: float) -> void:
		super(delta)
		_wt += delta
		for i in mini(get_child_count(), anders.size()):
			if not anders[i]: continue
			var w: Control = get_child(i)
			w.pivot_offset = w.size * 0.5
			w.rotation = sin(_wt * 7.0 + i) * 0.045
		queue_redraw()
	func _draw() -> void:
		var i := 0
		while i < mini(get_child_count(), anders.size()):       # woorden naast elkaar delen een vlak
			if not anders[i]:
				i += 1
				continue
			var r := Rect2(get_child(i).position, get_child(i).size)
			while i + 1 < anders.size() and anders[i + 1] and absf(get_child(i + 1).position.y - r.position.y) < 2.0:
				i += 1
				r = r.merge(Rect2(get_child(i).position, get_child(i).size))
			PixelVak._vorm(get_canvas_item(), r.grow_individual(5, 0, 5, 0), Stijl.GEEL, 3)
			i += 1
		super()                                               # het woord dat gespeld wordt licht ook op het gele vlak op

const RAND := 28.0                      ## links en rechts samen, binnen de ballon
var zin := Woorden.new()
var valt := ""                          ## wat dit dier vergat
var _breed := 0.0

static func maak_wolk(tekst_: String, anders: Array[bool], weg: String, breed: float) -> Ballon:
	var b := (load("res://schermen/praatlijn/zegwolk.gd") as GDScript).new() as Ballon
	b.boven = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(b.zin)
	b.zin.zet(tekst_, Stijl.maat_dier())
	b.zin.anders = anders
	b.zin.tikbaar = true
	b.valt = weg
	b.pas(breed)
	return b

## Zo breed als de zin is, en hoogstens `breed`.
func pas(breed: float) -> void:
	if breed == _breed: return
	_breed = breed
	var lang := 0.0
	for w in zin.zin.split(" "): lang += ceilf(Stijl.LEES.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, Stijl.maat_dier()).x) + LeesZin.tussen(Stijl.maat_dier())
	var ruim := minf(breed, lang + RAND + 2.0)
	custom_minimum_size.x = ruim
	size = Vector2(ruim, LeesZin.hoogte(zin.zin, Stijl.maat_dier(), ruim - RAND) + 21.4)

func tekst() -> String:
	return zin.zin

## Springt open vanuit zijn punt.
func open() -> void:
	if Hoofd.rust: return
	pivot_offset = Vector2(size.x * punt, size.y + 10.0) if not links else Vector2(-10.0, size.y * punt)
	scale = Vector2(0.2, 0.2)
	var t := create_tween()
	t.tween_property(self, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if valt != "": t.tween_callback(_laat_vallen)

## Krimpt terug tot een bobbel.
func dicht() -> void:
	if Hoofd.rust:
		queue_free()
		return
	pivot_offset = Vector2(size.x * punt, size.y + 10.0) if not links else Vector2(-10.0, size.y * punt)
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(0.05, 0.05), 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(queue_free)
	await t.finished

## Het stuk dat dit dier vergat hangt er nog even aan, en valt dan om.
func _laat_vallen() -> void:
	if not is_inside_tree() or zin.get_child_count() == 0: return
	var laatste: Control = zin.get_child(-1)
	var op_ := get_parent() as Control
	var l := PanelContainer.new()                         # een snipper van dezelfde ballon
	l.add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(9, 1), 2, 3))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tekst_ := Label.new()
	tekst_.text = valt
	tekst_.theme_type_variation = "Dier"
	l.add_child(tekst_)
	op_.add_child(l)
	op_.move_child(l, get_index() + 1)
	l.reset_size()
	var p := laatste.global_position - op_.global_position
	var op := p + Vector2(laatste.size.x + 5.0, -2.0)
	var rand := op_.size.x + (Hoofd.rechts.size.x if Hoofd.boek else 0.0) - 8.0
	if op.x + l.size.x > rand: op = Vector2(minf(p.x, rand - l.size.x), position.y + size.y - 8.0)
	l.position = op
	l.pivot_offset = Vector2(0, l.size.y * 0.5)
	Geluid.speel("blad")
	var t := l.create_tween()
	t.tween_interval(0.7)
	t.tween_property(l, "rotation", 0.5, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(l, "position:y", op.y + 260.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(l, "rotation", 1.7, 0.9)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.9).set_ease(Tween.EASE_IN)
	t.tween_callback(l.queue_free)
