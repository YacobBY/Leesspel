# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het verhaal komt van internet: Komma pakt intussen de tas in, de blokjes lopen vol, en er waaien letters voorbij om te vangen (kern/letterwind.gd). Duurt het lang, dan komt `terug` erbij; lukt het niet, dan staan er twee knoppen.
##   begin({"pakketten": ["p-dal", ...]})   klaar({"goed": bool})        "mis": wat Komma zegt als het niet lukt; met "vol": true alleen de zin dat het toestel vol is
## Ligt alles al op het toestel, dan is het klaar voor er iets te zien is. Knoppen: nogeens, terug.

const Dier := preload("res://schermen/wereld/dier.gd")
const BEZIG := "Ik pak de tas in."
const ER := "Het verhaal is er!"
const MIS := "Ik kan het verhaal nu niet halen."
const VOL := "Er past niets meer bij. Vraag een groot mens."
const SPULLEN := ["koek", "bril", "touw", "kompas", "sjaal", "appel", "kaars", "vergrootglas"]
const BLOKJES := 8
const STIL_S := 0.4                     ## zo lang mag het zonder beeld
const TERUG_NA := 4.0                   ## s: een lijn die niets doorgeeft kan minuten duren, en een iPhone heeft geen terugknop

var _toneel := Control.new()
var _fond := ColorRect.new()
var _gras := ColorRect.new()
var _kleed := Control.new()
var _voeten := Node2D.new()
var _tas := TextureRect.new()
var _ballon: Ballon
var _balk := _Balk.new()
var _knoppen := VBoxContainer.new()
var _ding := TextureRect.new()
var _komma: Node2D
var _namen: Array = []
var _s := 0.0
var _beelden := 0                       ## zo lang staat het toneel er al
var _haalt_s := 0.0
var _nr := -1
var _bezig := false
var _mis_zin := MIS
var _wind: Letterwind

func begin(g: Dictionary) -> void:
	_namen = g.get("pakketten", [])
	_mis_zin = str(g.get("mis", MIS))
	_toneel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_toneel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toneel.hide()
	add_child(_toneel)
	var fond := _fond
	fond.color = Stijl.LUCHT
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_toneel.add_child(fond)
	_gras.color = Stijl.GROEN
	_gras.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toneel.add_child(_gras)
	_kleed.draw.connect(func() -> void:                       # in het boek geen lucht en gras, maar een kleedje op het papier
		for y in range(-13, 14):
			var b := roundf(108.0 * sqrt(1.0 - pow(y / 13.6, 2.0))) * PixelVak.PX
			_kleed.draw_rect(Rect2(-b, y * PixelVak.PX, 2.0 * b, PixelVak.PX), Stijl.GROEN.lerp(Stijl.RAND, 0.12) if y > 11 else Stijl.GROEN))
	_kleed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toneel.add_child(_kleed)
	var n := _voeten
	n.scale = Vector2.ONE * PixelVak.PX * 2.0
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_toneel.add_child(n)
	_komma = Dier.maak({"oorsprong": [0, 0]}, "komma", "muis@komma", Vector2.ZERO, 0)
	n.add_child(_komma)
	_ding.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ding.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toneel.add_child(_ding)
	var tas := _tas
	var q := Platen.plaat("gemeen", "knop/tas")
	tas.texture = q.tex
	tas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tas.size = q.maat() * PixelVak.PX * 3.0
	tas.name = "tas"
	_toneel.add_child(tas)
	_ballon = Ballon.maak(BEZIG, 0.3, false)
	_ballon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toneel.add_child(_ballon)
	_toneel.add_child(_balk)
	_knoppen.custom_minimum_size.x = 300.0
	_knoppen.add_theme_constant_override("separation", 14)
	_toneel.add_child(_knoppen)
	_knop("nogeens", "Nog een keer", "", func() -> void:
		if Pakket.verouderd: Brug.stuur("herlaad")          # op de server staat een nieuwer spel: dat komt binnen bij het herladen
		else: _haal())
	_knop("verder", "Verder", "", func() -> void: _wind.stop())
	_knop("terug", "Terug", "Zacht", func() -> void: klaar.emit({"goed": false}))
	_leg()
	resized.connect(_leg)
	if g.get("vol", false): _mis(VOL)
	else: _haal()

func _leg() -> void:
	_fond.visible = not Hoofd.boek
	_gras.visible = not Hoofd.boek
	_kleed.visible = Hoofd.boek
	_gras.position = Vector2(0.0, roundf(size.y * 0.56))
	_gras.size = Vector2(size.x, size.y - _gras.position.y)
	var voet := _gras.position.y + 34.0
	_kleed.position = Vector2(roundf(size.x * 0.5), voet - 4.0)
	_voeten.position = Vector2(size.x * 0.5 - 74.0, voet)
	_tas.position = Vector2(size.x * 0.5 + 24.0, voet - _tas.size.y + 8.0)
	_balk.position = Vector2(roundf((size.x - _Balk.BREED) * 0.5), voet + 44.0)
	_knoppen.position = Vector2(roundf((size.x - 300.0) * 0.5), _balk.position.y + (_Balk.BLOK + 20.0 if _balk.visible else 0.0))

func _knop(id: String, tekst: String, soort: String, doe: Callable) -> void:
	var k := Button.new()
	k.name = id
	k.text = tekst
	k.theme_type_variation = soort
	k.custom_minimum_size.y = 60.0
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		doe.call())
	_knoppen.add_child(k)

func _haal() -> void:
	_bezig = true
	_haalt_s = 0.0
	_knoppen.hide()
	_balk.show()
	_ballon.zeg(BEZIG)
	if is_instance_valid(_wind): _wind.queue_free()
	_wind = Letterwind.new()
	_wind.ver = func() -> float: return _balk.deel
	_wind.onder = func() -> float: return _ballon.position.y - 6.0
	add_child(_wind)
	var goed := await Pakket.zorg(_namen, _balk.zet)
	if not is_inside_tree() or not _bezig: return
	if goed:
		if _wind.bezig():                                    # het woord waar het kind aan bezig is mag af, of het tikt op Verder
			_ballon.zeg(ER)
			_toon_knoppen(false, true)
		await _wind.rond()
	else: _wind.stop()
	if not is_inside_tree() or not _bezig: return
	_bezig = false
	if goed: klaar.emit({"goed": true})
	else: _mis(_mis_zin)

func _mis(zin: String) -> void:
	_toneel.show()
	_ballon.zeg(zin)
	_balk.hide()
	_ding.hide()
	_toon_knoppen(not _namen.is_empty())

func _toon_knoppen(nogeens: bool, verder := false) -> void:
	_knoppen.get_node("nogeens").visible = nogeens
	_knoppen.get_node("verder").visible = verder
	_knoppen.get_node("terug").visible = not verder
	_knoppen.position.y = _balk.position.y + (_Balk.BLOK + 20.0 if _balk.visible else 0.0)
	_knoppen.show()

func _process(delta: float) -> void:
	_s += delta
	if _s > STIL_S and not _toneel.visible: _toneel.show()
	if _toneel.visible: _beelden += 1
	_ballon.modulate.a = 1.0 if _beelden > 2 else 0.0                                              # het eerste beeld is hij nog zo hoog als alle woorden onder elkaar
	_ballon.size = Vector2(minf(300.0, size.x - 40.0), 0.0)                                       # de hoogte volgt pas een beeld later uit de breedte
	_ballon.position = Vector2(roundf((size.x - _ballon.size.x) * 0.5), size.y * 0.56 - 128.0 - _ballon.size.y).round()
	if not _bezig: return
	_haalt_s += delta
	if _haalt_s > TERUG_NA and not _knoppen.visible and _balk.vol < BLOKJES: _toon_knoppen(false)
	if Hoofd.rust: return
	# Om de zoveel tellen een ding met een boog in de tas.
	var nr := int(_s / 1.3)
	var t := fmod(_s, 1.3) / 0.7
	if nr != _nr:
		_nr = nr
		var q := Platen.plaat("gemeen", "tas/" + SPULLEN[nr % SPULLEN.size()]) if Platen.heeft("gemeen", "tas/" + SPULLEN[nr % SPULLEN.size()]) else null
		_ding.texture = q.tex if q != null else null
		if q != null: _ding.size = q.maat() * PixelVak.PX
	_ding.visible = t < 1.0
	var van := Vector2(size.x * 0.5 - 50.0, size.y * 0.56 - 12.0)
	var naar: Vector2 = (_toneel.get_node("tas") as Control).get_rect().get_center()
	_ding.position = ((van.lerp(naar, t) - Vector2(0.0, 90.0 * 4.0 * t * (1.0 - t)) - _ding.size * 0.5) / PixelVak.PX).round() * PixelVak.PX

## Terug tijdens het halen: het gaat gewoon door op de achtergrond, dan is het er de volgende keer.
func terug() -> bool:
	_bezig = false
	if is_instance_valid(_wind): _wind.stop()
	klaar.emit({"goed": false})
	return true

func stand() -> Dictionary:
	return {"tekst": _ballon.tekst() if _toneel.visible else "", "haalt": _bezig, "blokjes": _balk.vol}

## Acht blokjes die vol lopen, van links naar rechts.
class _Balk extends Control:
	const BLOK := 24.0
	const BREED := BLOKJES * (BLOK + 8.0) - 8.0
	var vol := 0
	var deel := 0.0
	func _init() -> void:
		size = Vector2(BREED, BLOK)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func zet(nu: float) -> void:
		if nu <= deel: return
		deel = minf(nu, 1.0)
		vol = maxi(vol, clampi(floori(deel * BLOKJES + 0.001), 0, BLOKJES))
		queue_redraw()
	func _draw() -> void:
		for i in BLOKJES: PixelVak.maak(Stijl.GEEL if i < vol else Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 2, 2)._draw(get_canvas_item(), Rect2(i * (BLOK + 8.0), 0.0, BLOK, BLOK))
		var rest := deel * BLOKJES - vol                            # van het blokje dat nu volloopt is een stukje al geel
		var r := Rect2(vol * (BLOK + 8.0), 0.0, BLOK, BLOK - 2.0 * PixelVak.PX).grow(-2.0 * PixelVak.PX)
		if vol < BLOKJES and rest > 0.04: draw_rect(Rect2(r.position, Vector2(r.size.x * minf(rest, 1.0), r.size.y)), Stijl.GEEL)
