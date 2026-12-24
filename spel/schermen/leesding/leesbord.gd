# SPDX-License-Identifier: GPL-3.0-or-later
class_name LeesBord
extends PanelContainer
## Waar het kind van voorleest: een bord, briefje, steen, koek, vlag ... De plaat komt uit beeld/leesding.png (of dal_leesding, in p-dal), elk soort in drie hoogten
## (gereedschap/kunst/onderdelen/leesding.gd); we nemen de kleinste waar de tekst op past. De letters staan op het stille vlak.

const PX := PixelVak.PX
const SOORTEN: Array[String] = ["bord", "brief", "steen", "koek", "vlag", "lied", "korf", "hoorn", "rijm4", "pot", "brief_nat", "steenrij", "donker", "rug", "zak", "maan", "kijker"]
const TITEL_HOOG := 24.0
const TUSSEN := 2.0

static var _vlakken := {}                ## uit leesding.json en dal_leesding.json: plaat -> [x, y, b, h], in kunstpixels
static var _midden := []                 ## van de drie stenen van een steenrij: hun midden, vanaf de linkerkant van de plaat

var soort := "bord"
var kras := false                        ## boven de tekst: waar de eerste regel stond, een krasje: een poot en een hart
var _teksten: Array = []
var _kaarten: Array[Node] = []
var blad := 0                            ## van een lange brief: het hoeveelste blad dit is (vanaf 0) ...
var bladen := 1                          ## ... en van hoeveel: een rij blaadjes onderaan
var px := PX                             ## eenheden per kunstpixel; op een tablet is het bord groter (groei)
var _maat := 0                           ## van de letters, als ze kleiner moesten (krimp)
var _extra := 0.0                        ## hoogte van wat er boven de regels staat (het snoer met lampjes)
var _nr := 3
var _rek := 0.0                          ## zoveel is de plaat uitgerekt, omdat de tekst hoger is dan de hoogste plaat
var _titel := Label.new()

static func maak(soort_: String, titel: String, regels: Control, teksten: Array, extra := 0.0, kras_ := false) -> LeesBord:
	var b := LeesBord.new()
	b.soort = soort_ if soort_ in SOORTEN else "bord"
	b.kras = kras_
	b._extra = extra + (KRAS_HOOG if kras_ else 0.0)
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
	if soort_ == "donker": b._titel.add_theme_color_override("font_color", Color("f3ecff"))
	b._titel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b._titel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b._titel.clip_text = true
	b._titel.custom_minimum_size.y = TITEL_HOOG
	k.add_child(b._titel)
	if kras_:
		var r := Control.new()
		r.custom_minimum_size.y = KRAS_HOOG
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.draw.connect(teken_kras.bind(r))
		k.add_child(r)
	k.add_child(regels)
	b._kaarten = regels.find_children("*", "LeesKaart", true, false)
	if b.soort == "steenrij": b._op_stenen(regels)
	b._kies()
	return b

const NAAM_HOOG := 50.0

## Onder de regels heeft iemand zelf zijn naam gezet: elke letter een beetje scheef, met potlood, en zijn teken erachter. Het kind hoeft hem niet te lezen.
func zet_naam(naam: String) -> void:
	var c := Control.new()
	c.custom_minimum_size.y = NAAM_HOOG
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var x := c.size.x * 0.34
		for i in naam.length():
			var maat: int = 34 + [4, -2, 3, 0, -3][i % 5]
			c.draw_set_transform(Vector2(x, 36.0 + [0.0, 3.0, -2.0, 4.0, 1.0][i % 5]), [-0.12, 0.10, -0.05, 0.16, -0.14][i % 5])
			c.draw_string(Stijl.LEES, Vector2.ZERO, naam[i], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Color("5c5570"))
			c.draw_string(Stijl.LEES, Vector2(1.2, 0.6), naam[i], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Color(Color("5c5570"), 0.55))
			x += Stijl.LEES.get_string_size(naam[i], HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x + 3.0
		c.draw_set_transform(Vector2.ZERO)
		teken_poot_hart(c, Vector2(roundf((x + 30.0) / PX), 18.0) * PX, Color("8b8498")))
	_extra += NAAM_HOOG
	get_child(0).add_child(c)
	_kies()

const KRAS_HOOG := 26.0

static func teken_poot_hart(c: Control, m: Vector2, k: Color) -> void:
	for r: Rect2 in [Rect2(-14, 0, 7, 5), Rect2(-15, -4, 2, 3), Rect2(-12, -6, 2, 3), Rect2(-9, -4, 2, 3),
			Rect2(4, -4, 4, 4), Rect2(9, -4, 4, 4), Rect2(4, -1, 9, 3), Rect2(5, 2, 7, 1), Rect2(6, 3, 5, 1), Rect2(7, 4, 3, 1), Rect2(8, 5, 1, 1)]: c.draw_rect(Rect2(m + r.position * PX, r.size * PX), k)

## De regel is eraf gekrast; wie dat deed liet zijn teken achter.
static func teken_kras(c: Control) -> void:
	var k := Stijl.RAND.lerp(Color.WHITE, 0.35)
	var m := Vector2(roundf(c.size.x * 0.5 / PX), 9.0) * PX
	teken_poot_hart(c, m, k)
	for x in range(12, int(c.size.x / PX) - 12, 9):
		if absf(x * PX - m.x) > 30.0: c.draw_rect(Rect2(x * PX, m.y + (x % 4) * PX, 6.0 * PX, PX), Color(k, 0.5))

static func _vlak(naam: String) -> Array:
	for vel: String in ["leesding", "dal_leesding"]:
		if _vlakken.has(naam): break
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://beeld/%s.json" % vel))
		_vlakken.merge(d["vlak"])
		_midden = d.get("steen_midden", _midden)
	return _vlakken[naam]

## Zo breed is het lichte vlak waar de regels op staan.
static func tekstbreed(soort_: String, px_ := PX) -> float:
	return _vlak((soort_ if soort_ in SOORTEN else "bord") + "#1")[2] * px_

## De mat met drie stenen op elke regel: elk woord hoort op zijn steen, dus elke regel is een rij van de plaat hoog.
func _op_stenen(regels: Control) -> void:
	_titel.text = ""
	var v := _vlak("steenrij#%d" % mini(3, regels.get_child_count()))
	for k: LeesKaart in regels.get_children():
		k.custom_minimum_size.y = roundf(v[3] * px / regels.get_child_count()) - TUSSEN
		k.zin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		k.zin.zet_op_stenen(_midden.map(func(x: float) -> float: return (x - v[0]) * px - LeesKaart.marge(true).x))
		k.vlak = false

func _tekst_hoog() -> float:
	if soort == "steenrij": return _vlak("steenrij#%d" % mini(3, _teksten.size()))[3] * px
	var h := TUSSEN * (_teksten.size() - 1) + _extra
	for t: String in _teksten: h += LeesKaart.hoogte(t, tekstbreed(soort, px), true, _maat)
	return h

## Op een tablet: de plaat zoveel keer zo groot en de letters mee, als er dan onder het bord nog plaats is voor wie er praat.
func groei(keer: float, ruimte: float) -> void:
	if keer > 1.0:
		_zet_px(PX * keer, roundi(Stijl.maat_kind() * minf(keer, 1.17)))
		if hoogte() <= ruimte: return
	if px > PX: _zet_px(PX, 0)

## Weer de gewone maat, voor er opnieuw gemeten wordt.
func herstel() -> void: if px > PX or _maat > 0: _zet_px(PX, 0)

func _zet_px(px_: float, maat: int) -> void:
	px = px_
	_maat = maat
	for k: LeesKaart in _kaarten: k.zin.zet_maat(maat if maat > 0 else Stijl.maat_kind())
	if maat > 0: _titel.add_theme_font_size_override("font_size", 20)
	else: _titel.remove_theme_font_size_override("font_size")
	if soort == "steenrij": _op_stenen(_kaarten[0].get_parent())
	_kies()

## Vier regels rijm op een laag scherm: kleinere letters, tot er onder het bord nog plaats is voor wie er praat.
func krimp(ruimte: float) -> void:
	for m: int in ([20, 18, 16] if Stijl.niveau == "E4" else [Stijl.KLEINST]):
		if hoogte() <= ruimte: return
		_maat = m
		for k: LeesKaart in _kaarten: k.zin.zet_maat(m)
		_kies()

## Hoe hoog wordt een bord met deze regels, met letters van deze maat? INF = ze passen niet op de hoogste plaat. Voor het verdelen van een lange brief over bladen.
static func hoogte_van(soort_: String, titel: String, teksten: Array, maat: int) -> float:
	var h := TUSSEN * (teksten.size() - 1)
	for t: String in teksten: h += LeesKaart.hoogte(t, tekstbreed(soort_), true, maat)
	var hoogst: float = _vlak(soort_ + "#3")[3] * PX
	if h > hoogst: return INF
	if titel != "" and h + TITEL_HOOG <= hoogst: h += TITEL_HOOG
	var nr := 1
	while nr < 3 and _vlak("%s#%d" % [soort_, nr])[3] * PX < h: nr += 1
	return Platen.plaat("leesding", "%s#%d" % [soort_, nr]).maat().y * PX

## De kleinste plaat waar het op past. De titel vervalt als hij alleen maar een hogere plaat zou kosten dan er is.
func _kies() -> void:
	var tekst := _tekst_hoog()
	_titel.visible = _titel.text != "" and tekst + TITEL_HOOG <= _vlak(soort + "#3")[3] * px
	if _titel.visible: tekst += TITEL_HOOG
	_nr = 1
	while _nr < 3 and _vlak("%s#%d" % [soort, _nr])[3] * px < tekst: _nr += 1
	var v: Array = _vlak("%s#%d" % [soort, _nr])
	_rek = ceilf(maxf(0.0, tekst - v[3] * px) / px) * px
	var m := _plaat().maat()
	var leeg := StyleBoxEmpty.new()
	leeg.content_margin_left = v[0] * px
	leeg.content_margin_right = (m.x - v[0] - v[2]) * px
	leeg.content_margin_top = v[1] * px
	leeg.content_margin_bottom = (m.y - v[1] - v[3]) * px
	add_theme_stylebox_override("panel", leeg)
	custom_minimum_size = Vector2(m.x * px, hoogte())
	queue_redraw()

func _plaat() -> Platen.Plaat:
	return Platen.plaat("leesding", "%s#%d" % [soort, _nr])

func hoogte(_breed := 0.0) -> float:
	return _plaat().maat().y * px + _rek

func _draw() -> void:
	_teken_plaat()
	if bladen < 2: return
	for i in bladen:                          # het blad van nu is vol, de andere zijn leeg
		var p := Vector2(roundf((size.x * 0.5 + (i - (bladen - 1) * 0.5) * 11.0 * px) / px) - 3.0, roundf(size.y / px) - 13.0) * px
		draw_rect(Rect2(p, Vector2(6, 8) * px), Stijl.RAND)
		draw_rect(Rect2(p + Vector2(px, px), Vector2(4, 6) * px), Stijl.GELEZEN if i == blad else Stijl.PAPIER)

func _teken_plaat() -> void:
	var q := _plaat()
	var m := q.maat()
	var x := roundf((size.x - m.x * px) * 0.5)
	if _rek <= 0.0:
		draw_texture_rect(q.tex, Rect2(Vector2(x, 0), m * px), false)
		return
	var r := q.tex.region                     # in het midden uitgerekt
	var half := floorf(m.y * 0.5)
	for d: Array in [[0.0, half, 0.0, half * px], [half, 1.0, half * px, _rek + px], [half + 1.0, m.y - half - 1.0, (half + 1.0) * px + _rek, (m.y - half - 1.0) * px]]:
		draw_texture_rect_region(q.tex.atlas, Rect2(x, d[2], m.x * px, d[3]), Rect2(r.position + Vector2(0, d[0]), Vector2(m.x, d[1])))
