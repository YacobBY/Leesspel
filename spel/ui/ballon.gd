# SPDX-License-Identifier: GPL-3.0-or-later
class_name Ballon
extends PanelContainer
## Een spreekballon met een punt. `punt` = waar de punt zit, als deel van de breedte; `boven` = de punt wijst omhoog. `links` = de punt
## zit aan de linkerkant, en `punt` telt dan van boven naar beneden.

var punt := 0.2:
	set(w):
		punt = w
		queue_redraw()
var boven := true:
	set(w):
		boven = w
		queue_redraw()
var links := false:
	set(w):
		links = w
		queue_redraw()
## Wie in zijn slaap praat heeft een rand van belletjes om zijn ballon.
var slaapt := false:
	set(w):
		slaapt = w
		queue_redraw()
## Een stem van heel diep onder de grond: een klein grijs ballonnetje.
const GRIJS := [Color("77727f"), Color("dcdadf")]
var grijs := false:
	set(w):
		if grijs == w: return
		grijs = w
		if w: add_theme_stylebox_override("panel", PixelVak.maak(GRIJS[1], GRIJS[0], Vector2(12, 5), 0, 4))
		else: remove_theme_stylebox_override("panel")
		queue_redraw()
var _tekst: Label
var woorden: LeesZin                ## in plaats van _tekst: een ballon waarvan elk woord aan te tikken is

## `los`: elk woord is een eigen label, en een tik erop spelt het. De ballon is dan zo breed als `custom_minimum_size.x`.
static func maak(tekst: String, punt_ := 0.2, boven_ := true, los := false) -> Ballon:
	var b := Ballon.new()
	b.punt = punt_
	b.boven = boven_
	if los:
		b.woorden = LeesZin.new()
		b.woorden.tikbaar = true
		b.add_child(b.woorden)
		b.zeg(tekst)
		return b
	b._tekst = Label.new()
	b._tekst.theme_type_variation = "Dier"
	b._tekst.add_theme_font_size_override("font_size", Stijl.maat_dier())
	b._tekst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b._tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(b._tekst)
	b.zeg(tekst)
	return b

func zeg(tekst: String) -> void:
	if woorden != null: woorden.zet(tekst, Stijl.maat_dier())
	else: _tekst.text = tekst

func tekst() -> String:
	return woorden.zin if woorden != null else _tekst.text

## Belletjes op de rand, groot en klein door elkaar; niet waar de punt zit.
func _teken_belletjes(p: float) -> void:
	var om := 2.0 * (size.x + size.y)
	var n := int(om / 34.0)
	for i in n:
		var s := om * (i + 0.5) / n
		var m := Vector2(s, 0.0) if s < size.x else Vector2(size.x, s - size.x) if s < size.x + size.y else Vector2(2.0 * size.x + size.y - s, size.y) if s < 2.0 * size.x + size.y else Vector2(0.0, om - s)
		if absf(m.x - size.x * punt) < 20.0 and (m.y <= 0.0) == boven: continue
		var r: float = [4.0, 6.0, 5.0, 3.0][i % 4] * p
		m = (m / p).round() * p
		PixelVak._vorm(get_canvas_item(), Rect2(m - Vector2(r, r), Vector2(r, r) * 2.0), Color("7fb7dd"), int(r / p) - 1)
		PixelVak._vorm(get_canvas_item(), Rect2(m - Vector2(r, r), Vector2(r, r) * 2.0).grow(-p), Color("dff1f6"), int(r / p) - 2)
		draw_rect(Rect2(m - Vector2(r * 0.5, r * 0.5), Vector2(p, p) * (2.0 if r > 4.0 * p else 1.0)), Color.WHITE)

func _draw() -> void:
	var p := PixelVak.PX
	var k: Array = GRIJS if grijs else [Stijl.RAND, Stijl.PAPIER]
	if slaapt: _teken_belletjes(p)
	if links:
		var y := roundf(size.y * punt / p) * p
		for i in 8:
			var half := (8 - i) * p
			draw_rect(Rect2((1 - i) * p, y - half, p, 2.0 * half), k[0])
			if half > 2.0 * p: draw_rect(Rect2((1 - i) * p, y - half + 2.0 * p, p, 2.0 * half - 4.0 * p), k[1])
		return
	var x := roundf(size.x * punt / p) * p
	for i in 8:                                       # rij voor rij, van de ballon naar de punt; de eerste twee dekken de rand af
		var half := (8 - i) * p
		var y := (1 - i) * p if boven else size.y + (i - 2) * p
		draw_rect(Rect2(x - half, y, 2.0 * half, p), k[0])
		if half > 2.0 * p: draw_rect(Rect2(x - half + 2.0 * p, y, 2.0 * half - 4.0 * p, p), k[1])
