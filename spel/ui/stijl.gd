# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stijl
extends RefCounted
## De kleuren, letters en het thema van het hele spel. Hoofd zet `Stijl.thema()` op het venster; daarna is een gewone Label,
## Button of PanelContainer vanzelf goed. Varianten (theme_type_variation):
##   Label   "Kop" (groot, knopletter)   "Klein" (16, het kleinste dat mag)   "Dier" (22, tekst van een dier)
##   Button  "Zacht" (tweede keus, papier in plaats van paars)   "Rond" (klein vierkant knopje)
##   PanelContainer  "Kaart" (een zin om te lezen)   "KaartAan" (de zin die nu gelezen wordt)

const LEES := preload("res://letters/Leesletter-Regular.ttf")          ## leestekst: Andika, ingekort
const LEES_VET := preload("res://letters/Leesletter-Bold.ttf")         ## alleen voor namen
const KNOP := preload("res://letters/Nunito-Bold.ttf")

const INKT := Color("4b3f52")
const PAPIER := Color("fffaf0")
const ROOM := Color("fff7ec")
const PAARS := Color("cbb9e6")
const GEEL := Color("ffe9a8")
const ROZE := Color("f7c6d0")
const GROEN := Color("bfe0b4")
const LUCHT := Color("cfe8ee")
const RAND := Color("6b5876")
const GELEZEN := Color("1d5fae")       ## een gehoord woord; altijd samen met een streep eronder. Blauw: rood onderstreept is op school fout
const LET_OP := Color("b3245f")        ## alleen voor grote mensen: hier gaat iets weg

const MAAT_KIND := 24
const MAAT_KIND_GROOT := 28
const MAAT_DIER := 22

## Het leesniveau van het verhaal dat loopt (Aflevering.niveau); de regie zet het, en zet het na het verhaal terug. In groep 5 zijn de zinnen langer, en de letters op een
## telefoon een maat kleiner: [wat het kind leest, hetzelfde met grote letters, wat een dier zegt]. Zo passen drie kaartjes van drie regels en een ballon van vier op 360 x 640.
## Een tablet heeft plaats genoeg en houdt de letters van E4.
static var niveau := "E4":
	get: return dwing if dwing != "" else niveau
static var dwing := ""                 ## een proef zet dit met ?niveau=M5 in het adres
const MATEN := {"B5": [23, 26, 21], "M5": [22, 25, 20], "E5": [21, 24, 20]}
const KLEINST := 20                    ## kleiner wordt een zin die het kind hardop leest nooit, op 360 breed

static var _thema: Theme

static func _maat(nr: int, e4: int) -> int:
	return MATEN[niveau][nr] if MATEN.has(niveau) and (Hoofd.nu == null or Hoofd.nu.size.x < Scherm.TABLET) else e4

static func maat_kind() -> int:
	return _maat(1, MAAT_KIND_GROOT) if bool(Staat.instelling("grote_letters", false)) else _maat(0, MAAT_KIND)

## Van wat een dier zegt.
static func maat_dier() -> int:
	return _maat(2, MAAT_DIER)

static func thema() -> Theme:
	if _thema != null: return _thema
	var t := Theme.new()
	t.default_font = LEES
	t.default_font_size = MAAT_DIER
	t.set_color("font_color", "Label", INKT)
	t.set_constant("line_spacing", "Label", 0)
	_label(t, "Kop", KNOP, 28)
	_label(t, "Klein", LEES, 16)
	_label(t, "Dier", LEES, MAAT_DIER)
	_knop(t, "Button", PAARS, 22, Vector2(18, 12))
	_knop(t, "Zacht", PAPIER, 18, Vector2(14, 8))
	_knop(t, "Rond", PAPIER, 20, Vector2(10, 6))
	for naam: String in ["Zacht", "Rond"]: t.set_type_variation(naam, "Button")
	t.set_stylebox("panel", "PanelContainer", PixelVak.maak(PAPIER, RAND, Vector2(14, 10), 2))
	t.set_stylebox("panel", "Panel", PixelVak.maak(PAPIER, RAND, Vector2(14, 10), 2))
	for r: Array in [["Kaart", PAPIER], ["KaartAan", GEEL]]:
		t.set_type_variation(r[0], "PanelContainer")
		t.set_stylebox("panel", r[0], PixelVak.maak(r[1], RAND, Vector2(14, 7), 3))
	_thema = t
	return t

static func _label(t: Theme, naam: String, letter: Font, maat: int) -> void:
	t.set_type_variation(naam, "Label")
	t.set_font("font", naam, letter)
	t.set_font_size("font_size", naam, maat)

static func _knop(t: Theme, naam: String, kleur: Color, maat: int, marge: Vector2) -> void:
	t.set_font("font", naam, KNOP)
	t.set_font_size("font_size", naam, maat)
	for w: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(w, naam, INKT)
	t.set_color("font_disabled_color", naam, Color(INKT, 0.55))
	var gewoon := PixelVak.maak(kleur, RAND, marge)
	for w: String in ["normal", "hover", "focus"]: t.set_stylebox(w, naam, gewoon)
	var in_ := PixelVak.maak(kleur.lerp(RAND, 0.14), RAND, marge, 0)
	in_.content_margin_top += 4.0          # de tekst zakt mee als de knop ingedrukt is
	t.set_stylebox("pressed", naam, in_)
	var uit := PixelVak.maak(kleur.lerp(ROOM, 0.6), RAND.lerp(ROOM, 0.5), marge, 0)
	t.set_stylebox("disabled", naam, uit)
