# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Het dier van een spel, zoals het nu gekleed is, op een rond kleedje. Ook van een spel dat niet loopt: de kleren komen uit de regel van Spellen.

const VLOER := {"hond": Color("bde09a"), "poes": Color("ffe9a0"), "konijn": Color("fbcbd5"), "vos": Color("b5d8f2")}
const PX := PixelVak.PX

var _r := {}
var _plaat: Platen.Plaat

func _init(r: Dictionary) -> void:
	_r = r
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = Vector2(76, 76)

func _ready() -> void:
	Kleren.nu.veranderd.connect(_kies)          # de kleren van dit dier kunnen later binnenkomen
	_kies("speler")

func _exit_tree() -> void:
	Kleren.nu.veranderd.disconnect(_kies)

func _kies(_drager: String) -> void:
	var dier := str(_r.get("dier", ""))
	_plaat = null
	if dier != "":
		var d := {}
		var aan: Dictionary = _r["draagt"] if _r.has("draagt") else Kleren.BEGIN["speler"]
		for s in aan: if s in Kleren.SOORTEN and Kleren.past("speler", aan[s]) and Kleren.stuk(aan[s])["soort"] == s: d[s] = aan[s]
		if d != Kleren.BEGIN["speler"] and Kleren.is_er(dier): _plaat = Kleren._stapel("bloot/" + dier, dier, "rust", 0, Kleren._volgorde(d, false))
		if _plaat == null: _plaat = Platen.dier(dier, "rust", 0, "speler")
	queue_redraw()

func _draw() -> void:
	var voet := Vector2(size.x * 0.5, size.y - 12.0)
	var kleur: Color = VLOER.get(str(_r.get("dier", "")), Stijl.LUCHT)
	for y in range(-6, 7):
		var b := roundf(25.0 * sqrt(1.0 - pow(y / 6.6, 2.0)))
		draw_rect(Rect2(voet + Vector2(-b, y) * PX, Vector2(2.0 * b, 1.0) * PX), kleur.lerp(Stijl.RAND, 0.12) if y > 4 else kleur)
	if _plaat != null: draw_texture_rect(_plaat.tex, Rect2(voet + _plaat.schuif * PX, _plaat.maat() * PX), false)
	else: draw_string(Stijl.KNOP, voet + Vector2(-20.0, 2.0), "?", HORIZONTAL_ALIGNMENT_CENTER, 40.0, 34, Color(Stijl.RAND, 0.6))
