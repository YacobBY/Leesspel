# SPDX-License-Identifier: GPL-3.0-or-later
class_name SpreekBallon
extends Ballon
## De ballon van een dier dat praat. Het dier praat dierentaal; de woorden staan er meteen allemaal, en het kind leest ze zelf. Leest het ze
## hardop, dan kleuren ze mee: daarom is de tekst een LeesZin (`zin()`), zie LeesRonde.zet_mee.
##   b.spreek("Hoi! Ik ben Komma.", "a1_begin_1", "komma", "blij")      b.uitgesproken.connect(...)      b.maak_af()

## Het geluid van het dier is uit. De tekst blijft staan; verder gaat alleen een tik.
signal uitgesproken()

const KORTST := 0.4                        ## s: ook zonder geluid is een dier even aan het woord

var _zin := LeesZin.new()
var maat := 0:                              ## van de letters; 0 = de gewone (Stijl.maat_dier)
	set(w):
		if w == maat: return
		maat = w
		_zin.zet_maat(_letter())
var _tijd := 0.0
var _klinkt := ""                          ## wat er van dit dier klinkt (Geluid.stem_id); een woord dat intussen gespeld wordt is niet van hem

static func nieuw() -> SpreekBallon:
	var b := SpreekBallon.new()
	b.add_child(b._zin)
	b._zin.zet("", Stijl.maat_dier())
	b.set_process(false)
	return b

static func hoogte(tekst_: String, breed: float, maat_ := 0) -> float:
	return LeesZin.hoogte(tekst_, maat_ if maat_ > 0 else Stijl.maat_dier(), breed - 28.0) + 21.4

func _letter() -> int:
	return maat if maat > 0 else Stijl.maat_dier()

func zin() -> LeesZin:
	return _zin

func tekst() -> String:
	return _zin.zin

## Alleen de tekst, zonder geluid. Wat al gekleurd was blijft dat zolang de tekst dezelfde is.
func zeg(tekst_: String) -> void:
	if tekst_ != _zin.zin: _zin.zet(tekst_, _letter())

## `stem` = het id van de zin; zonder id, of als hij in geen verhaal staat (een los spelletje), klinkt het geluid van `wie`.
func spreek(tekst_: String, stem := "", wie := "", gevoel := "neutraal") -> void:
	zeg(tekst_)
	var is_er: bool = stem != "" and Geluid.stem(stem) or wie != "" and Geluid.dier(wie, gevoel, tekst_.split(" ").size())
	_klinkt = Geluid.stem_id() if is_er else ""
	_tijd = 0.0
	if Hoofd.rust: maak_af()
	else: set_process(true)

## Is het dier nog aan het woord?
func bezig() -> bool:
	return is_processing()

## Het geluid houdt op.
func maak_af() -> void:
	set_process(false)
	if _klinkt != "" and Geluid.stem_id() == _klinkt: Geluid.zwijg()
	_klinkt = ""
	uitgesproken.emit()

## Beweegt de mond nu?
func praat() -> bool:
	return bezig() and _klinkt != "" and Geluid.stem_id() == _klinkt

## Het woord onder dit punt op het scherm, of -1.
func woord_op(punt_: Vector2) -> int:
	return _zin.woord_op(punt_ - _zin.global_position) if get_global_rect().has_point(punt_) else -1

func _process(delta: float) -> void:
	_tijd += delta
	if _tijd >= KORTST and not praat(): maak_af()
