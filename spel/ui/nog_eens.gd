# SPDX-License-Identifier: GPL-3.0-or-later
class_name NogEens
extends Node
## Een knop die iets weggooit vraagt het eerst; pas een tweede tik is "ja". Twee tikken vlak achter elkaar zijn een dubbele tik en tellen niet (wie blijft
## hameren komt er dus niet), en wie zich bedenkt heeft na een tijdje weer de gewone knop. De tweede keer heet de knop anders.
##   func _op_weg() -> void:
##       if not NogEens.mag(_weg, "weg_ja", "Echt weg? Tik nog eens."): return

const TEL_MS := 700
const ZEKER_S := 6.0
const KLEUREN: Array[StringName] = [&"font_color", &"font_hover_color", &"font_focus_color"]

var _knop: Button
var _was: Array = []                 ## naam en tekst van de gewone knop
var _ms := 0
var _s := 0.0

static func mag(k: Button, naam: String, vraag: String, kleur := Color.TRANSPARENT) -> bool:
	var z := k.get_node_or_null(^"NogEens") as NogEens
	var eerst := z == null
	if eerst:
		z = NogEens.new()
		z.name = "NogEens"
		z._knop = k
		z._was = [k.name, k.text]
		k.add_child(z)
		k.name = naam
		k.text = vraag
		if kleur.a > 0.0: for c in KLEUREN: k.add_theme_color_override(c, kleur)
	elif Hoofd.rust and not Brug.aan() or Time.get_ticks_msec() - z._ms >= TEL_MS: return true      # een proef zonder scherm hoeft niet te wachten
	z._ms = Time.get_ticks_msec()
	z._s = ZEKER_S
	return false

func _process(delta: float) -> void:
	_s -= delta
	if _s > 0.0: return
	_knop.name = _was[0]
	_knop.text = _was[1]
	for c in KLEUREN: _knop.remove_theme_color_override(c)
	_knop.remove_child(self)
	queue_free()
