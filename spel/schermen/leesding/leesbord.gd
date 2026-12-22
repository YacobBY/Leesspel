# SPDX-License-Identifier: GPL-3.0-or-later
class_name LeesBord
extends PanelContainer
## Waar het kind van voorleest: een bord, briefje, steen, koek, vlag, lied of bijenkorf. De plaat komt uit beeld/leesding.png, elk soort in drie
## hoogten (gereedschap/kunst/onderdelen/leesding.gd); we nemen de kleinste waar de tekst op past. De letters staan op het lichte vlak.

const PX := PixelVak.PX
const SOORTEN: Array[String] = ["bord", "brief", "steen", "koek", "vlag", "lied", "korf"]
const TITEL_HOOG := 24.0
const TUSSEN := 2.0

static var _vlakken := {}                ## uit leesding.json: plaat -> [x, y, b, h], in kunstpixels

var soort := "bord"
var _teksten: Array = []
var _nr := 3
var _rek := 0.0                          ## zoveel is de plaat uitgerekt, omdat de tekst hoger is dan de hoogste plaat
var _titel := Label.new()

static func maak(soort_: String, titel: String, regels: Control, teksten: Array) -> LeesBord:
	var b := LeesBord.new()
	b.soort = soort_ if soort_ in SOORTEN else "bord"
	b._teksten = teksten
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var k := VBoxContainer.new()
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR        # de plaat scherp, de letters glad
	k.alignment = BoxContainer.ALIGNMENT_CENTER
	k.add_theme_constant_override("separation", 0)
	b.add_child(k)
	b._titel.theme_type_variation = "Klein"
	b._titel.text = titel
	b._titel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b._titel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b._titel.clip_text = true
	b._titel.custom_minimum_size.y = TITEL_HOOG
	k.add_child(b._titel)
	k.add_child(regels)
	b._kies()
	return b

static func _vlak(naam: String) -> Array:
	if _vlakken.is_empty(): _vlakken = JSON.parse_string(FileAccess.get_file_as_string("res://beeld/leesding.json"))["vlak"]
	return _vlakken[naam]

## Zo breed is het lichte vlak waar de regels op staan.
static func tekstbreed(soort_: String) -> float:
	return _vlak(soort_ + "#1")[2] * PX

func _tekst_hoog() -> float:
	var h := TUSSEN * (_teksten.size() - 1)
	for t: String in _teksten: h += LeesKaart.hoogte(t, tekstbreed(soort), true)
	return h

## De kleinste plaat waar het op past. De titel vervalt als hij alleen maar een hogere plaat zou kosten dan er is.
func _kies() -> void:
	var tekst := _tekst_hoog()
	_titel.visible = _titel.text != "" and tekst + TITEL_HOOG <= _vlak(soort + "#3")[3] * PX
	if _titel.visible: tekst += TITEL_HOOG
	_nr = 1
	while _nr < 3 and _vlak("%s#%d" % [soort, _nr])[3] * PX < tekst: _nr += 1
	var v: Array = _vlak("%s#%d" % [soort, _nr])
	_rek = ceilf(maxf(0.0, tekst - v[3] * PX) / PX) * PX
	var m := _plaat().maat()
	var leeg := StyleBoxEmpty.new()
	leeg.content_margin_left = v[0] * PX
	leeg.content_margin_right = (m.x - v[0] - v[2]) * PX
	leeg.content_margin_top = v[1] * PX
	leeg.content_margin_bottom = (m.y - v[1] - v[3]) * PX
	add_theme_stylebox_override("panel", leeg)
	custom_minimum_size = Vector2(m.x * PX, hoogte())
	queue_redraw()

func _plaat() -> Platen.Plaat:
	return Platen.plaat("leesding", "%s#%d" % [soort, _nr])

func hoogte(_breed := 0.0) -> float:
	return _plaat().maat().y * PX + _rek

func _draw() -> void:
	var q := _plaat()
	var m := q.maat()
	var x := roundf((size.x - m.x * PX) * 0.5)
	if _rek <= 0.0:
		draw_texture_rect(q.tex, Rect2(Vector2(x, 0), m * PX), false)
		return
	var r := q.tex.region                     # in het midden uitgerekt
	var half := floorf(m.y * 0.5)
	for d: Array in [[0.0, half, 0.0, half * PX], [half, 1.0, half * PX, _rek + PX], [half + 1.0, m.y - half - 1.0, (half + 1.0) * PX + _rek, (m.y - half - 1.0) * PX]]:
		draw_texture_rect_region(q.tex.atlas, Rect2(x, d[2], m.x * PX, d[3]), Rect2(r.position + Vector2(0, d[0]), Vector2(m.x, d[1])))
