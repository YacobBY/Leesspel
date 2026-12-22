# SPDX-License-Identifier: GPL-3.0-or-later
class_name SpreekBallon
extends Ballon
## Een ballon waarin de woorden een voor een verschijnen: op het tempo van de stem, of in een rustig leestempo als er geen stem is.
## De ballon heeft meteen zijn volle maat; er verspringt niets.
##   b.spreek("Hoi! Ik ben Komma.", "a1_begin_1")      b.uitgesproken.connect(...)      b.maak_af()

signal uitgesproken()

const PER_WOORD := 0.13
const PER_LETTER := 0.022
const PAUZE := {",": 0.18, ".": 0.32, "!": 0.32, "?": 0.32, "…": 0.4}

var _tijden: Array[Vector2] = []           ## per woord: (vanaf wanneer, hoeveel tekens dan te zien zijn)
var _tijd := 0.0
var _duur := 0.0
var _stem := false

static func nieuw() -> SpreekBallon:
	var b := SpreekBallon.new()
	b._tekst = Label.new()
	b._tekst.theme_type_variation = "Dier"
	b._tekst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b._tekst.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	b._tekst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(b._tekst)
	b.set_process(false)
	return b

static func hoogte(zin: String, breed: float) -> float:
	return ceilf(Stijl.LEES.get_multiline_string_size(zin, HORIZONTAL_ALIGNMENT_LEFT, breed - 28.0, Stijl.MAAT_DIER).y) + 21.4

func spreek(zin: String, stem := "") -> void:
	_stem = Geluid.stem(stem)
	zeg(zin)
	_tijden = tijden(zin, Geluid.stem_duur() if _stem else 0.0)
	_duur = _tijden[-1].x + 0.25 if not _tijden.is_empty() else 0.0
	_tijd = 0.0
	if Hoofd.rust:
		maak_af()
		return
	_tekst.visible_characters = 0
	set_process(true)

## Verdeelt de woorden over de tijd. Met een stem: naar verhouding over de duur van de opname.
static func tijden(zin: String, duur := 0.0) -> Array[Vector2]:
	var uit: Array[Vector2] = []
	var t := 0.0
	var n := 0
	for w in zin.split(" "):
		n += w.length()
		uit.append(Vector2(t, n))
		n += 1
		t += PER_WOORD + PER_LETTER * w.length() + float(PAUZE.get(w.right(1), 0.0))
	if duur > 0.0 and t > 0.0:
		for i in uit.size(): uit[i].x *= duur * 0.96 / t
	return uit

func bezig() -> bool:
	return is_processing()

## Alles meteen laten zien; de stem houdt op.
func maak_af() -> void:
	set_process(false)
	_tekst.visible_characters = -1
	if _stem: Geluid.zwijg()
	_stem = false
	uitgesproken.emit()

## Beweegt de mond nu? In een pauze bij een punt of komma even niet.
func praat() -> bool:
	return bezig() and _tijd < _duur

func _process(delta: float) -> void:
	_tijd += delta
	var n := 0
	for t in _tijden: if t.x <= _tijd: n = int(t.y)
	_tekst.visible_characters = n
	if _tijd >= _duur and not (_stem and Geluid.praat() and _tijd < _duur * 1.5 + 2.0): maak_af()
