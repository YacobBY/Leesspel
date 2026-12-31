# SPDX-License-Identifier: GPL-3.0-or-later
extends Sprite2D
## Iemand of iets op het toneel van de letterborden: een dier in een houding (`plaat` = "hond@postbode"), of een ding uit de atlas `letterbord` (`beelden`).
## De plek is waar de voeten staan, dus vergroten en indeuken gaat vanaf de grond.

var plaat := ""
var kijkt := 0                         ## 0 = naar rechtsonder, 3 = naar linksonder
var houding := "rust"
var praat := false
var beelden: Array = []
var ms := 300.0                        ## 0 = het eerste beeldje blijft staan
var _even := ""
var _even_s := 0.0
var _t := randf() * 3.0
var _nu := ""

static func dier(naam: String, waar: Vector2, kant := 0) -> Sprite2D:
	var d := new()
	d.plaat = naam
	d.kijkt = kant
	d.position = waar
	return d

static func ding(namen: Array, waar: Vector2, ms_ := 300.0) -> Sprite2D:
	var d := new()
	d.beelden = namen
	d.position = waar
	d.ms = ms_
	return d

func _init() -> void: centered = false
func _ready() -> void: _process(0.0)

## Even een andere houding.
func doe(h: String, s := 0.9) -> void:
	_even = h
	_even_s = s

func _process(delta: float) -> void:
	_t += delta
	_even_s -= delta
	var naam := ""
	var aan: Platen.Plaat                    # Komma heeft hier ook aan wat het kind hem aantrok
	if not beelden.is_empty(): naam = beelden[0 if ms <= 0.0 else int(_t * 1000.0 / ms) % beelden.size()]
	else:
		var h := _even if _even_s > 0.0 else "praat" if praat and houding != "slaapt" else houding
		if h == "loop": h = ["loopA", "loopM", "loopB", "loopM"][int(_t * 10.0) % 4]
		elif h == "rust": h = "knipper" if fmod(_t, 3.1) < 0.13 else "rust"
		elif h == "praat": h = ["praat", "rust", "praatA", "rust"][int(_t * 7.0) % 4]
		elif Platen.heeft("dieren", "%s/%sA/%d" % [plaat, h, kijkt]): h += "AB"[int(_t * 3.4) % 2]
		naam = "%s/%s/%d" % [plaat, h, kijkt]
		if not Platen.heeft("dieren", naam): naam = "%s/rust/%d" % [plaat, kijkt]
		if naam != _nu and Kleren.drager_van(plaat) != "": aan = Kleren.plaat(Kleren.drager_van(plaat), plaat.get_slice("@", 0), h, kijkt)
	if naam == _nu: return
	_nu = naam
	var q := aan if aan != null else Platen.plaat("dieren" if beelden.is_empty() else "letterbord", naam)
	if q == null: return
	texture = q.tex
	offset = q.schuif

## Het vak dat het nu inneemt, in de maat van het toneel.
func vak() -> Rect2: return Rect2(position + offset * scale, (texture.get_size() if texture != null else Vector2.ZERO) * scale)
