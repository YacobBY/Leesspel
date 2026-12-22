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
var _tekst: Label

static func maak(tekst: String, punt_ := 0.2, boven_ := true) -> Ballon:
	var b := Ballon.new()
	b.punt = punt_
	b.boven = boven_
	b._tekst = Label.new()
	b._tekst.theme_type_variation = "Dier"
	b._tekst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b._tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(b._tekst)
	b.zeg(tekst)
	return b

func zeg(tekst: String) -> void:
	_tekst.text = tekst

func tekst() -> String:
	return _tekst.text

func _draw() -> void:
	var p := PixelVak.PX
	if links:
		var y := roundf(size.y * punt / p) * p
		for i in 8:
			var half := (8 - i) * p
			draw_rect(Rect2((1 - i) * p, y - half, p, 2.0 * half), Stijl.RAND)
			if half > 2.0 * p: draw_rect(Rect2((1 - i) * p, y - half + 2.0 * p, p, 2.0 * half - 4.0 * p), Stijl.PAPIER)
		return
	var x := roundf(size.x * punt / p) * p
	for i in 8:                                       # rij voor rij, van de ballon naar de punt; de eerste twee dekken de rand af
		var half := (8 - i) * p
		var y := (1 - i) * p if boven else size.y + (i - 2) * p
		draw_rect(Rect2(x - half, y, 2.0 * half, p), Stijl.RAND)
		if half > 2.0 * p: draw_rect(Rect2(x - half + 2.0 * p, y, 2.0 * half - 4.0 * p, p), Stijl.PAPIER)
