# SPDX-License-Identifier: GPL-3.0-or-later
class_name TekenVlak
extends Control
## Hier schrijft het kind een letter of een getal, met een vinger, een muis of een pen. De letter is een gleuf in het hout; de vinger laat een spoor van
## sterren na, en waar hij geweest is loopt de gleuf vol licht.
##   var v := TekenVlak.new()
##   add_child(v); v.position = ..; v.size = ..
##   v.vraag("r", "over")                "over" = de letter staat er · "stip" = alleen waar je begint · "hoofd" = alleen het lege plekje
##   var u: Dictionary = await v.klaar   {"teken": "r"}
##   await v.spring(vak)                 de letter springt naar zijn plek op het bord (Rect2 op het scherm); daar hang je TekenVlak.plaat("r", hoog)
##   v.vraag_getal(2, 42, "Hoeveel?")    twee hokjes, elk getal mag, met de knoppen `klaar` en `opnieuw`: {"getal": 24, "goed": false}
## Het oordeel staat in kern/schrijver.gd. Lukt het niet, dan waait het spoor weg en komt er vanzelf meer hulp; er is geen fout.

signal klaar(uit: Dictionary)
signal streek_af(nr: int)              ## een pennenstreek is vol (overtrekken)
signal nog_niet(soort: String)         ## "stuk": er mist nog iets, dat gloeit nu · "anders": het spoor waait weg, je mag opnieuw
signal raak()                          ## hij is het: nu wordt hij goud, en straks komt `klaar`
signal omgedraaid()                    ## er stond een cijfer in spiegelschrift, en dat klapt nu om

const PX := PixelVak.PX
const DIK := 10.5                      ## halve dikte van de letter, in letterhonderdsten
const RUIM := 17.0                     ## zo ver mag een vinger ernaast bij het overtrekken ...
const RUIM_VLAK := 24.0                ## ... en nooit minder dan dit, in eenheden op het scherm
const GAATJE := 20.0                   ## zo'n stukje overslaan mag, in letterhonderdsten
const GROOTST := 2.5                   ## eenheden per letterhonderdste
const MARGE := 20.0
const KOP := 56.0                      ## boven de hokjes: de vraag, of de rij cijfers ...
const KNOP := 80.0                     ## ... en eronder de knoppen
const KIJK_NA := 0.4                   ## s na de laatste streek: is hij af?
const ZEG_NA := 1.8                    ## s zonder pen: nu mag er iets oplichten of wegwaaien
const KNOP_NA := 3.0                    ## s zonder pen: de knop Klaar wipt; hoe lang het kind nadenkt maakt niets uit
const GIDS_NA := 1.6                   ## s stil: het vuurvliegje doet voor waar je langs gaat
const TOON := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]      ## halve tonen: zo klimt het wijsje mee
const TREE := 44.0                     ## eenheden lijn per toon

const KLEUR := {
	"hout": {"vlak": Color("f3dfb8"), "rand": Color("a8713f"), "nerf": Color("e6cb9b"), "regel": Color("d9b985"), "lip": Color("fff3d6"), "schaduw": Color("a9824f"), "gleuf": Color("cfae79"),
		"inkt": Color("fffdf2"), "inktrand": Color("e08a1e"), "gloed": Color("fff6c9"), "wenk": Color("ffe28f"), "stip": Color("5a9a55"), "ster": [Color("ffffff"), Color("ffffff"), Color("ffe88a"), Color("ffc21f"), Color("f59a14"), Color("ff8fb0")]},
	"nacht": {"vlak": Color("2e3563"), "rand": Color("8a5f3c"), "nerf": Color("384078"), "regel": Color("4d5794"), "lip": Color("6a76b8"), "schaduw": Color("1c2146"), "gleuf": Color("454f8c"),
		"inkt": Color("fffdf2"), "inktrand": Color("f3b03c"), "gloed": Color("ffdf8a"), "wenk": Color("8c98dc"), "stip": Color("9fe08f"), "ster": [Color("ffffff"), Color("fff3c4"), Color("ffe08a"), Color("ffc94d"), Color("ffb3cb"), Color("a9e3ff")]},
}
const KRIJT := {"rand": Color("8d7fa0"), "licht": Color("ffffff"), "vol": Color("fffaf0"), "diep": Color("ddd3e2"), "glans": Color("ffffff")}      ## een getal dat niet het antwoord is wordt netjes, geen goud
const GOUD := {"rand": Color("b5651d"), "licht": Color("fff2b0"), "vol": Color("ffd04a"), "diep": Color("f0a024"), "glans": Color("ffffff")}

var stijl := "hout"
var kort := false                      ## minder feest: er komen nog meer letters
var vlak := true                       ## false: geen ondergrond, dan tekent de bouwer die zelf
var links := false                     ## het potlood leunt naar links
var teken := ""
var hoe := "over"
var hulp := 0                          ## hoe vaak het spoor wegwoei; elke keer staat er meer voor

var _nr := 0                           ## de hoeveelste vraag: wat nog beweegt van de vorige houdt dan op
var _fase := ""                        ## "" · "schrijft" · "kijkt" (er beweegt iets) · "af"
var _hokjes := 0                       ## > 0: een getal
var _kop := ""                         ## de vraag boven de hokjes
var _knoppen := {}                     ## "klaar" en "opnieuw", alleen bij een getal
var _leest := false                    ## Klaar is getikt
var _wil := -1
var _schaal := 1.0
var _maat_was := Vector2.ZERO          ## zo groot was het vlak toen de letter erop kwam
var _nul := Vector2.ZERO
var _punt := PackedVector2Array()      ## de letter, op het vlak: elk punt van elke streek
var _streek := PackedInt32Array()      ## bij welke streek
var _langs := PackedVector2Array()     ## welke kant het op gaat; nul voor een stip
var _raak := PackedByteArray()
var _af := {}                          ## streken die vol zijn
var _lijnen: Array[PackedVector2Array] = []
var _vanaf := 0                        ## deze lijnen kwamen nadat er een stuk gloeide: ze mogen ook samen de letter zijn
var _pen := false
var _vinger := -1
var _stil := 0.0
var _keek := false
var _zei := false
var _toon := 0
var _lang := 0.0
var _nog := []                         ## [punten, straal, beeld]: het goud van deze letter komt een beeld na de gleuf, anders hapert het op een oude tablet
var _goud: Image                       ## de letter zoals hij wordt; de gleuf laat er steeds meer van zien
var _schijf_vol: Image                 ## stempels
var _inktschijf: Image
var _inktrand: Image
var _lagen := {}
var _groep := Node2D.new()
var _sterren := Sterren.new()
var _wijzer := Node2D.new()
var _potlood := Sprite2D.new()
var _t := 0.0
var _los_oud := true
var _wenk := PackedVector2Array()      ## het stuk dat nu gloeit

## Een plaatje waar met een stempel in getekend wordt, in kunstpixels.
class Laag extends Sprite2D:
	var beeld: Image
	var vuil := false
	func _init(maat: Vector2i) -> void:
		beeld = Image.create_empty(maat.x, maat.y, false, Image.FORMAT_RGBA8)
		texture = ImageTexture.create_from_image(beeld)
		centered = false
		scale = Vector2(PX, PX)
	func leeg() -> void:
		beeld.fill(Color.TRANSPARENT)
		vuil = true
	func stempel(schijf: Image, p: Vector2, dx := 0, dy := 0) -> void:
		var d := schijf.get_width()
		beeld.blit_rect_mask(schijf, schijf, Rect2i(0, 0, d, d), Vector2i((p / PX).floor()) - Vector2i(d / 2 - dx, d / 2 - dy))
		vuil = true
	## Laat van een ander plaatje zien wat onder deze stempel ligt.
	func onthul(van: Image, schijf: Image, p: Vector2) -> void:
		var d := schijf.get_width()
		var h := Vector2i((p / PX).floor()) - Vector2i(d / 2, d / 2)
		h = h.clamp(Vector2i.ZERO, van.get_size() - Vector2i(d, d))
		beeld.blit_rect_mask(van.get_region(Rect2i(h, Vector2i(d, d))), schijf, Rect2i(0, 0, d, d), h)
		vuil = true
	func bij() -> void:
		if vuil: (texture as ImageTexture).update(beeld)
		vuil = false

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_potlood.texture = _maak_potlood()
	_potlood.centered = false
	_potlood.scale = Vector2(PX, PX)
	_potlood.visible = false
	_wijzer.draw.connect(_teken_wijzer)
	for n: Node in [_groep, _wijzer, _sterren, _potlood]: add_child(n)
	for q: Array in [["opnieuw", "Opnieuw", "Zacht", wis], ["klaar", "Klaar", "", func() -> void: _leest = true]]:
		var k := Button.new()
		k.name = q[0]
		k.text = q[1]
		k.theme_type_variation = q[2]
		k.hide()
		k.pressed.connect(func() -> void: Geluid.speel("tik"))
		k.pressed.connect(q[3])
		add_child(k)
		_knoppen[q[0]] = k
	resized.connect(func() -> void: if _fase == "schrijft": _op_maat())

func _enter_tree() -> void:
	_los_oud = Input.use_accumulated_input
	Input.use_accumulated_input = false                 # elke tussenstap van de vinger telt, ook als het toestel hapert

func _exit_tree() -> void:
	Input.use_accumulated_input = _los_oud

# ------------------------------------------------------------------ vragen

func vraag(teken_: String, hoe_ := "over") -> void:
	teken = teken_
	hoe = hoe_
	hulp = 0
	_hokjes = 0
	_begin()

## Een getal van een of twee cijfers, in hokjes, met de vraag erboven. Het kind zegt zelf dat het klaar is: welk cijfer het eerst schrijft en hoe lang het nadenkt
## maakt niets uit. `goed` = het antwoord als je dat weet: alleen dan is er feest. Elk getal mag; wat er dan gebeurt is aan het spel.
func vraag_getal(hokjes := 2, goed := -1, kop := "") -> void:
	teken = ""
	hoe = "hoofd"
	hulp = 0
	_hokjes = hokjes
	_wil = goed
	_kop = kop
	_begin()

## Weer leeg, dezelfde vraag.
func opnieuw() -> void: _begin()

## Het kind wil zelf een schoon vlak: dat telt nergens voor.
func wis() -> void: if _fase == "schrijft" and not _lijnen.is_empty(): _waai_weg(false)

func _begin() -> void:
	_nr += 1
	_fase = "schrijft"
	_groep.scale = Vector2.ONE
	_groep.position = Vector2.ZERO
	_groep.modulate = Color.WHITE
	_leg()
	_bij_knoppen()

## Er valt pas iets te zeggen als er iets staat.
func _bij_knoppen() -> void:
	for naam: String in _knoppen:
		var k: Button = _knoppen[naam]
		k.visible = _hokjes > 0 and _fase != "af"
		k.disabled = _fase != "schrijft" or _lijnen.is_empty() or _leest
		k.scale = Vector2.ONE

func _veeg() -> void:
	_lijnen.clear()
	_vanaf = 0
	_leest = false
	_pen = false
	_potlood.visible = false
	_stil = 0.0
	_keek = false
	_zei = false
	_toon = 0
	_lang = 0.0
	_wenk.clear()

# ------------------------------------------------------------------ waar de letter staat

## Het vak waar geschreven wordt, zonder de rand.
func _binnen() -> Rect2: return Rect2(Vector2.ZERO, size).grow(-MARGE)

func hokje(i: int, maat := size) -> Rect2:
	var h := minf(maat.y - KOP - KNOP, 230.0)
	var w := minf((maat.x - 2.0 * MARGE - 12.0 * (_hokjes - 1)) / _hokjes, h * 0.8)
	return Rect2(maat.x * 0.5 + (w + 12.0) * (i - _hokjes * 0.5) + 6.0, KOP + (maat.y - KOP - KNOP - h) * 0.5, w, h)

func _leg() -> void:
	_maat_was = size
	_veeg()
	_sterren.weg()
	_begin_punten()
	for l: Laag in _lagen.values(): l.free()
	_lagen.clear()
	var maat := Vector2i((size / PX).ceil()) + Vector2i.ONE
	for naam: String in ["letter", "gloed", "vul", "mist", "rand", "inkt"]:
		var l := Laag.new(maat)
		_lagen[naam] = l
		_groep.add_child(l)
	if teken != "": _zet_letter(Schrijver.streken(teken), _binnen())
	elif _wil >= 0:                                        # voor zet(): zo schrijft de automatische speler het antwoord
		var s := str(_wil)
		for i in s.length(): if _hokjes >= s.length(): _in_vak(s[i], hokje(_hokjes - s.length() + i).grow(-22.0))
	_lagen["letter"].modulate.a = 1.0 if hoe == "over" else 0.0
	_inktschijf = _schijf(maxi(2, roundi((DIK * _schaal * (0.16 if hoe == "over" else 0.3) if teken != "" else 5.5) / PX)), KLEUR[stijl]["inkt"])
	_inktrand = _schijf((_inktschijf.get_width() - 1) / 2 + 1, KLEUR[stijl]["inktrand"])
	for q: Array in [["opnieuw", 0.0, 0.42], ["klaar", 0.42, 1.0]]:
		var b := Rect2(MARGE, size.y - KNOP + 8.0, size.x - 2.0 * MARGE, 56.0)
		_knoppen[q[0]].position = b.position + Vector2(b.size.x * q[1] + (8.0 if q[1] > 0.0 else 0.0), 0.0)
		_knoppen[q[0]].size = Vector2(b.size.x * (q[2] - q[1]) - (8.0 if q[1] > 0.0 else 0.0), 56.0)
		_knoppen[q[0]].pivot_offset = _knoppen[q[0]].size * 0.5
	queue_redraw()
	_wijzer.queue_redraw()

## Het toestel is gedraaid terwijl het kind schreef: het vlak krijgt zijn nieuwe maat, en wat er al stond blijft staan.
func _op_maat() -> void:
	if size == _maat_was: return
	var was := _lijnen.duplicate()
	var vakken := range(maxi(1, _hokjes)).map(func(i: int) -> Rect2: return hokje(i, _maat_was) if _hokjes > 0 else Rect2(_nul, Vector2.ONE * _schaal))
	var gloeit := _vanaf
	_leg()
	if not was.is_empty(): _maak_nog()                       # de gleuf loopt hieronder meteen weer vol goud
	for l: PackedVector2Array in was:
		var i := 0
		for k in _hokjes: if absf(vakken[k].get_center().x - l[l.size() / 2].x) < absf(vakken[i].get_center().x - l[l.size() / 2].x): i = k
		var oud: Rect2 = vakken[i]
		var nieuw := hokje(i) if _hokjes > 0 else Rect2(_nul, Vector2.ONE * _schaal)
		var maat := minf(nieuw.size.x / oud.size.x, nieuw.size.y / oud.size.y)
		var van := oud.get_center() if _hokjes > 0 else oud.position
		var naar := nieuw.get_center() if _hokjes > 0 else nieuw.position
		_lijnen.append(PackedVector2Array(Array(l).map(func(p: Vector2) -> Vector2: return (naar + (p - van) * maat).clamp(Vector2.ZERO, size))))
		for k in range(1, l.size()): _raken(_lijnen[-1][k - 1], _lijnen[-1][k])
	_vanaf = gloeit
	if not was.is_empty(): _teken_inkt(_lijnen)
	_bij_knoppen()

func _begin_punten() -> void:
	_nog = []
	_punt.clear()
	_streek.clear()
	_langs.clear()
	_raak.clear()
	_af.clear()

## Zet de streken van een letter of cijfer op het vlak, na wat er al staat.
func _punten(streken: Array[PackedVector2Array], maat: float, nul: Vector2) -> void:
	var nr := _streek[-1] + 1 if not _streek.is_empty() else 0
	for s in streken:
		for i in s.size():
			_punt.append(nul + s[i] * maat)
			_streek.append(nr)
			_langs.append((s[mini(i + 1, s.size() - 1)] - s[maxi(i - 1, 0)]).normalized())
			_raak.append(0)
		nr += 1

## Een cijfer midden in een vak, zo hoog als dat vak. Geeft de maat.
func _in_vak(cijfer: String, vak: Rect2) -> float:
	var s := Schrijver.streken(cijfer)
	var k := Schrijver.kader(s)
	var maat := clampf(vak.size.y / k.size.y, 0.4, GROOTST)
	_punten(s, maat, vak.get_center() - k.get_center() * maat)
	return maat

## Legt de letter zo groot mogelijk in het vak, en maakt de gleuf en het goud.
func _zet_letter(streken: Array[PackedVector2Array], vak: Rect2) -> void:
	var k := Schrijver.kader(streken).grow(DIK + 3.0)
	_schaal = minf(GROOTST, minf(vak.size.x / k.size.x, vak.size.y / k.size.y))
	_nul = vak.get_center() - k.get_center() * _schaal
	_punten(streken, _schaal, _nul)
	var r := maxi(4, roundi(DIK * _schaal / PX))
	_schijf_vol = _schijf(r, Color.WHITE)
	var c: Dictionary = KLEUR[stijl]
	var fijn := _fijn()
	var gleuf: Laag = _lagen["letter"]
	for s: Array in [[r, "lip", 1], [r, "schaduw", 0], [r - 1, "gleuf", 1]]:
		var schijf := _schijf(s[0], c[s[1]])
		for p in _dun(fijn, r): gleuf.stempel(schijf, p, 0, s[2])
	gleuf.bij()
	_nog = [fijn, r, Engine.get_process_frames()]
	if Hoofd.rust: _maak_nog()

func _maak_nog() -> void:
	if _nog.is_empty(): return
	var n := _nog
	_nog = []
	_maak_goud_af(n[0], n[1])

## Het goud, en het licht dat er straks omheen schijnt.
func _maak_goud_af(fijn: PackedVector2Array, r: int, verf := GOUD) -> void:
	var g: Laag = _lagen["gloed"]
	_goud = _maak_goud(fijn, g.beeld.get_size(), r, verf)
	for k in 3:
		var schijf := _schijf(r + 9 - k * 3, Color(KLEUR[stijl]["gloed"], 0.18 + k * 0.2))
		for p in _dun(fijn, r + 9): g.stempel(schijf, p)
	g.modulate.a = 0.0

## Met een stempel van straal r hoeft niet elk punt van _fijn(): zo zie je er nog niets van, en op een oude tablet scheelt het een haper. Het begin en het eind
## van een streek blijven altijd: de stip op de i is er maar een.
static func _dun(fijn: PackedVector2Array, r: int) -> PackedVector2Array:
	var uit := PackedVector2Array()
	for i in fijn.size():
		var rand := i == 0 or i == fijn.size() - 1 or fijn[i].distance_to(fijn[i - 1]) > PX * 3.0 or fijn[i].distance_to(fijn[i + 1]) > PX * 3.0
		if rand or i % maxi(1, r / 6) == 0: uit.append(fijn[i])
	return uit

## De punten van de letter zo dicht op elkaar dat stempels een gladde lijn geven.
func _fijn() -> PackedVector2Array:
	var uit := PackedVector2Array()
	for i in _punt.size():
		var a := _punt[i]
		var b := _punt[i + 1] if i + 1 < _punt.size() and _streek[i + 1] == _streek[i] else a
		var n := maxi(1, ceili(a.distance_to(b) / (PX * 1.5)))
		for k in n: uit.append(a.lerp(b, float(k) / n))
	return uit

## De letter in goud: donkere rand, licht van linksboven, en hier en daar een sprankje.
static func _maak_goud(fijn: PackedVector2Array, maat: Vector2i, r: int, verf := GOUD) -> Image:
	var l := Laag.new(maat)
	for s: Array in [[r, "rand", 0, 0], [r - 1, "diep", 0, 0], [r - 2, "vol", 0, -1], [maxi(1, r / 2 - 1), "licht", -r / 6, -r / 4]] if r > 5 else [[r + 1, "rand", 0, 0], [r, "diep", 0, 0], [r - 1, "vol", 0, -1]]:
		var schijf := _schijf(maxi(1, s[0]), verf[s[1]])
		for p in _dun(fijn, r): l.stempel(schijf, p, s[2], s[3])
	var lot := RandomNumberGenerator.new()
	lot.seed = 7
	for p in fijn:
		if lot.randf() > (0.3 if r > 5 else 0.06): continue
		var q := Vector2i((p / PX).floor()) + Vector2i(lot.randi_range(-r / 2, r / 2), lot.randi_range(-r / 2, r / 2))
		var ruit := [q, q + Vector2i.LEFT, q + Vector2i.RIGHT, q + Vector2i.UP, q + Vector2i.DOWN] if lot.randf() < 0.12 and r > 8 else [q]
		for x: Vector2i in ruit: if Rect2i(Vector2i.ZERO, maat).has_point(x) and l.beeld.get_pixelv(x).a > 0.0: l.beeld.set_pixelv(x, verf["glans"])
	var uit := l.beeld
	l.free()
	return uit

static var _platen := {}
## De gouden letter als plaatje, om op een bord te hangen. `hoog` = hoe hoog een kleine letter zonder stok is, in eenheden; op het scherm PX keer zo groot tekenen.
static func plaat(teken_: String, hoog := 40.0) -> ImageTexture:
	var sleutel := "%s%d" % [teken_, hoog]
	if not _platen.has(sleutel):
		var s := hoog / 102.0
		var streken := Schrijver.streken(teken_)
		var k := Schrijver.kader(streken).grow(DIK + 6.0)
		var fijn := PackedVector2Array()
		for l in streken: for p in (Schrijver.verdeel(l, maxi(2, roundi(Schrijver.lengte(l) * s / PX))) if l.size() > 1 else l): fijn.append((p - k.position) * s)
		_platen[sleutel] = ImageTexture.create_from_image(_maak_goud(fijn, Vector2i((k.size * s / PX).ceil()) + Vector2i.ONE, maxi(2, roundi(DIK * s / PX) - int(teken_ in "ij" and hoog < 40.0))))      # klein raakt de stip anders de stok
	return _platen[sleutel]

static var _schijven := {}
static func _schijf(r: int, kleur: Color) -> Image:
	var sleutel := [r, kleur]
	if not _schijven.has(sleutel):
		var d := r * 2 + 1
		var img := Image.create_empty(d, d, false, Image.FORMAT_RGBA8)
		for y in d:
			var half := int(sqrt(maxf(0.0, (r + 0.35) * (r + 0.35) - (y - r) * (y - r))))
			img.fill_rect(Rect2i(r - half, y, half * 2 + 1, 1), kleur)
		_schijven[sleutel] = img
	return _schijven[sleutel]

# ------------------------------------------------------------------ de vinger

## Een vinger geeft ook een namaakmuis, en een muis een namaakvinger: die tellen niet. Ligt er al een hand op het glas, dan wint de vinger die beweegt.
func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch and e.pressed: _neer(e.position, e.index)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed: _neer(e.position, 0)
	else: return
	accept_event()

func _input(e: InputEvent) -> void:
	if not _pen or e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenDrag and e.index == _vinger or e is InputEventMouseMotion and _vinger == 0: _sleep(make_input_local(e).position)
	elif e is InputEventScreenTouch and not e.pressed and e.index == _vinger: _op()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed: _op()

func _neer(p: Vector2, vinger: int) -> void:
	if _fase != "schrijft": return
	_maak_nog()
	if _pen:
		if Schrijver.lengte(_lijnen[-1]) > 14.0: return
		_lijnen.pop_back()
	_pen = true
	_vinger = vinger
	_keek = false
	_zei = false
	_lijnen.append(PackedVector2Array([p]))
	_leest = false
	_bij_knoppen()
	_lagen["mist"].modulate.a = 0.0
	_wenk.clear()
	Geluid.speel("tik", -14.0)
	_inkt(p, p)
	_raken(p, p)
	_zet_potlood(p)

func _sleep(p: Vector2) -> void:
	p = p.clamp(Vector2.ZERO, size)
	var l := _lijnen[-1]
	var a := l[-1]
	if a.distance_to(p) < 2.0: return
	var b := l[-2].lerp(a, 0.5) if l.size() > 1 else a
	_lijnen[-1].append(p)
	var m := a.lerp(p, 0.5)                              # van midden naar midden, met een bocht: ook met weinig tussenstappen loopt de lijn rond
	var n := clampi(ceili(b.distance_to(m) / 6.0), 1, 12)
	var vorig := b
	for i in range(1, n + 1):
		var t := float(i) / n
		var q := b.lerp(a, t).lerp(a.lerp(m, t), t)
		_inkt(vorig, q)
		vorig = q
	_raken(a, p)
	_zet_potlood(p)

func _op() -> void:
	_pen = false
	_stil = 0.0
	_potlood.visible = false
	var l := _lijnen[-1]
	if l.size() > 1: _inkt(l[-2].lerp(l[-1], 0.5), l[-1])
	if _hokjes == 0 and _vol(): _gelukt()

func _zet_potlood(p: Vector2) -> void:
	_potlood.visible = true
	_potlood.flip_h = links
	_potlood.position = ((p / PX).round() - Vector2(_potlood.texture.get_width() - 1 if links else 0, _potlood.texture.get_height() - 1)) * PX

func _inkt(a: Vector2, b: Vector2) -> void:
	var d := a.distance_to(b)
	_stempel_inkt(a, b)
	_sterren.spoor(a, b, KLEUR[stijl]["ster"])
	_lang += d
	if _lang > TREE * (_toon + 1) and hoe != "over":
		_toon += 1
		Geluid.toon("tinkel", TOON[mini(_toon, TOON.size() - 1)], -15.0)

func _stempel_inkt(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / PX))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		_lagen["rand"].stempel(_inktrand, p)
		_lagen["inkt"].stempel(_inktschijf, p)

## Tekent het spoor opnieuw: alleen deze lijnen.
func _teken_inkt(lijnen: Array) -> void:
	for naam: String in ["inkt", "rand"]: _lagen[naam].leeg()
	for l: PackedVector2Array in lijnen: for i in l.size(): _stempel_inkt(l[maxi(i - 1, 0)], l[i])

## Welke punten van de letter kwam de vinger langs? Daar loopt de gleuf vol.
func _raken(a: Vector2, b: Vector2) -> void:
	if _punt.is_empty(): return
	var ruim := maxf(RUIM * _schaal, RUIM_VLAK)
	var nieuw := false
	var l := _lijnen[-1]
	var k := l.size() - 1
	while k > 0 and l[k].distance_to(b) < 12.0: k -= 1
	var heen := (b - l[k]).normalized()                                  # nul bij een tik: dan telt alles wat eronder ligt
	for i in _punt.size():
		if _raak[i] == 1 or absf(heen.dot(_langs[i])) < 0.45 and heen != Vector2.ZERO and _langs[i] != Vector2.ZERO: continue      # dwars eroverheen telt niet
		if Geometry2D.get_closest_point_to_segment(_punt[i], a, b).distance_to(_punt[i]) > ruim: continue
		_raak[i] = 1
		nieuw = true
		if hoe == "over": _vul_punt(i)
	if not nieuw: return
	if hoe == "over" and _toon < roundi(_raak.count(1) * (TOON.size() - 1.0) / _punt.size()):
		_toon += 1
		Geluid.toon("tinkel", TOON[mini(_toon, TOON.size() - 1)], -13.0)
	for nr in _streek[-1] + 1:
		if _af.has(nr) or _open(nr) != Vector2i(-1, -1): continue
		_af[nr] = true
		if hoe == "over": for i in _punt.size(): if _streek[i] == nr and _raak[i] == 0:
			_raak[i] = 1
			_vul_punt(i)
		if hoe == "over": streek_af.emit(nr)

func _vul_punt(i: int) -> void:
	var b := _punt[i + 1] if i + 1 < _punt.size() and _streek[i + 1] == _streek[i] else _punt[i]
	for k in 4: _lagen["vul"].onthul(_goud, _schijf_vol, _punt[i].lerp(b, k * 0.25))

## Het eerste stuk van een streek waar nog niemand was: [van, tot] in _punt; (-1, -1) = vol genoeg. Een klein gaatje telt niet.
func _open(nr: int) -> Vector2i:
	var van := _streek.find(nr)
	var n := _streek.count(nr)
	var begin := -1
	for i in range(van, van + n + 1):
		if i < van + n and _raak[i] == 0:
			if begin < 0: begin = i
		elif begin >= 0:
			if (i - begin) * Schrijver.FIJN > GAATJE or n == 1: return Vector2i(begin, i - 1)
			begin = -1
	return Vector2i(-1, -1)

func _vol() -> bool:
	if hoe != "over" or _punt.is_empty() or _af.size() < _streek[-1] + 1: return false
	return not _geklad()

## Heel veel lijn, en maar weinig langs de letter: dan was het kliederen, ook als alles onderweg geraakt is.
func _geklad() -> bool:
	var ver := 0.0
	var alles := 0.0
	for l in _lijnen:
		for i in range(1, l.size()):
			var d := l[i - 1].distance_to(l[i])
			var m := (l[i - 1] + l[i]) * 0.5
			var best := INF
			var wie := 0
			for k in _punt.size():
				var x := _punt[k].distance_squared_to(m)
				if x < best:
					best = x
					wie = k
			var langs := absf(_langs[wie].dot((l[i] - l[i - 1]).normalized())) if _langs[wie] != Vector2.ZERO else 1.0
			alles += d
			if sqrt(best) > RUIM * _schaal or langs < 0.5: ver += d
	var letter := 0.0
	for l in Schrijver.streken(teken): letter += Schrijver.lengte(l) * _schaal
	return ver > minf(alles * 0.26, letter * 0.34) or alles > letter * Schrijver.VEEL

# ------------------------------------------------------------------ kijken wat er staat

func _process(delta: float) -> void:
	_t += delta
	if not _nog.is_empty() and Engine.get_process_frames() > _nog[2]: _maak_nog()
	for l: Laag in _lagen.values(): l.bij()
	_sterren.stap(delta)
	if _fase != "schrijft": return
	if not _lijnen.is_empty() and randf() < delta * 14.0:                    # het spoor blijft hier en daar twinkelen
		var l: PackedVector2Array = _lijnen[randi() % _lijnen.size()]
		_sterren.een(l[randi() % l.size()] + Vector2(randf_range(-4, 4), randf_range(-4, 4)), Vector2.ZERO, KLEUR[stijl]["ster"], randi_range(2, 3))
	_wijzer.queue_redraw()
	if _pen: return
	_stil += delta
	if _lijnen.is_empty():
		if Hoofd.rust: return
		if hoe == "hoofd": _wacht_op_je()
		else: _gids()
		return
	if _hokjes > 0:
		if (_leest or _stil > KIJK_NA) and Schrijver.kauw(_lijnen): return     # elk beeld een stukje: samen duurt het op een oude tablet te lang
		if _leest: _lees_getal()
		elif _stil > KNOP_NA and not Hoofd.rust: _knoppen["klaar"].scale = Vector2.ONE * (1.0 + 0.03 * sin(_t * 6.0))
		return
	if not _keek and _stil > KIJK_NA:
		_keek = true
		if hoe != "over" and _is_hem(): _gelukt()
	elif not _zei and _stil > ZEG_NA:
		_zei = true
		_zeg()
	elif _zei:
		_lagen["mist"].modulate.a = 0.55 + 0.35 * sin(_t * 4.0) if not Hoofd.rust else 0.9
		if hoe == "over" and not Hoofd.rust: _gids()

## Het kind is even stil en het is nog niet af.
func _zeg() -> void:
	var plek := Transform2D(Vector2(_schaal, 0), Vector2(0, _schaal), _nul)
	var u := Schrijver.oordeel(teken, _lijnen, plek)
	if u["goed"] or _is_hem():
		_gelukt()
		return
	if hoe == "over" and not _geklad(): return                  # de stip staat al bij het stuk dat nog moet
	if u["soort"] != "stuk" and not _nieuw().is_empty():         # hij begon ernaast opnieuw, en is nog niet klaar
		var v := Schrijver.oordeel(teken, _nieuw(), plek)
		if v["soort"] == "stuk":
			_laat_oud()
			u = v
	var hier := Rect2(Vector2.ZERO, size).grow(DIK * _schaal)
	var stuk: bool = u["soort"] == "stuk" and hier.encloses(Schrijver.kader(u["mist"]))      # past het stuk dat mist er niet meer bij, dan liever opnieuw
	nog_niet.emit("stuk" if stuk else "anders")
	if stuk:
		_vanaf = _lijnen.size()
		_toon_mist(u["mist"])
	else: _waai_weg()

## Staat de letter er: alles samen, of wat het kind er na het gloeien naast schreef? Dan laat het oude spoor los.
func _is_hem() -> bool:
	if Schrijver.oordeel(teken, _lijnen)["goed"]: return true
	if _nieuw().is_empty() or not Schrijver.oordeel(teken, _nieuw())["goed"]: return false
	_laat_oud()
	return true

func _nieuw() -> Array[PackedVector2Array]: return _lijnen.slice(_vanaf if _vanaf > 0 else _lijnen.size())

func _laat_oud() -> void:
	var nieuw := _nieuw()
	_lijnen = _lijnen.slice(0, _vanaf)
	_sterren.waai(_langs_inkt(50), KLEUR[stijl]["ster"])
	_lijnen = nieuw
	_vanaf = 0
	_teken_inkt(_lijnen)

## Wat er nog mist gloeit zacht, op de plek waar het in deze tekening hoort.
func _toon_mist(mist: Array) -> void:
	var l: Laag = _lagen["mist"]
	l.leeg()
	var rand := _schijf(maxi(4, roundi(DIK * _schaal * 0.8 / PX)), KLEUR[stijl]["wenk"])
	for m: PackedVector2Array in mist:
		for i in m.size(): for k in 4: l.stempel(rand, m[i].lerp(m[mini(i + 1, m.size() - 1)], k * 0.25))
	_wenk = mist[0]
	Geluid.speel("hint", -8.0)

## Het spoor laat los en waait weg, als pluisjes. Daarna staat er iets meer voor.
func _waai_weg(helpt := true) -> void:
	_fase = "kijkt"
	_sterren.waai(_langs_inkt(70), KLEUR[stijl]["ster"])
	Geluid.speel("blaadjes", -6.0)
	for naam: String in ["inkt", "rand", "vul"]: _lagen[naam].leeg()
	if helpt: hulp += 1
	_bij_knoppen()
	if not Hoofd.rust and not await _wacht(0.7): return
	_veeg()
	_raak.fill(0)
	_af.clear()
	if _hokjes == 0: _help_mee()
	_fase = "schrijft"
	_bij_knoppen()
	queue_redraw()

## Na een keer wegwaaien zie je de letter even, en waar je begint; na twee keer blijft hij staan.
func _help_mee() -> void:
	if hoe == "over": return
	hoe = "over" if hulp >= 2 else "stip"
	var l: Laag = _lagen["letter"]
	if Hoofd.rust: l.modulate.a = 1.0 if hoe == "over" else 0.0
	else:
		var tw := l.create_tween()
		tw.tween_property(l, "modulate:a", 1.0, 0.3)
		if hoe == "stip":
			tw.tween_interval(1.4)
			tw.tween_property(l, "modulate:a", 0.0, 0.8)
	queue_redraw()
	_wijzer.queue_redraw()

## false = er kwam intussen een nieuwe vraag, of het vlak is weg.
func _wacht(s := 0.0) -> bool:
	var nr := _nr
	if s > 0.0: await get_tree().create_timer(s).timeout
	else: await get_tree().process_frame
	return is_inside_tree() and nr == _nr

func _langs_inkt(n: int) -> PackedVector2Array:
	var uit := PackedVector2Array()
	var totaal := 0.0
	for l in _lijnen: totaal += Schrijver.lengte(l)
	for l in _lijnen:
		var k := roundi(n * Schrijver.lengte(l) / maxf(totaal, 1.0))
		if k < 2: uit.append(l[0])
		else: uit.append_array(Schrijver.verdeel(l, k))
	return uit

# ------------------------------------------------------------------ gelukt

func _gelukt(uit := {}) -> void:
	_fase = "kijkt"
	_pen = false
	_potlood.visible = false
	_lagen["mist"].modulate.a = 0.0
	_wijzer.queue_redraw()
	if uit.is_empty(): uit = {"teken": teken}
	_bij_knoppen()
	raak.emit()
	if not Hoofd.rust:
		if not await _tover(bool(uit.get("goed", true))): return
	else:
		_lagen["vul"].beeld.copy_from(_goud)
		_lagen["gloed"].modulate.a = 0.45
		_lagen["vul"].vuil = true
	_fase = "af"
	_bij_knoppen()
	klaar.emit(uit)

## Het eigen spoor valt uiteen in sterren, en die vliegen elk naar hun plek in de letter: zo wordt jouw letter de letter van het bord.
func _tover(feest: bool) -> bool:
	var van := _langs_inkt(90)
	var fijn := _fijn()
	var vul: Laag = _lagen["vul"]
	for i in 5: Geluid.get_tree().create_timer(i * 0.09).timeout.connect(Geluid.toon.bind("tinkel", TOON[i * 2], -10.0))
	for naam: String in ["inkt", "rand"]: _lagen[naam].create_tween().tween_property(_lagen[naam], "modulate:a", 0.0, 0.35)
	if hoe != "over": _lagen["letter"].create_tween().tween_property(_lagen["letter"], "modulate:a", 0.6, 0.3)
	var hoeveel := mini(110, fijn.size())
	var vaart := 1.9 if kort else 1.0
	for i in hoeveel:
		var doel := fijn[i * fijn.size() / hoeveel]
		_sterren.vlieg(van[i * van.size() / hoeveel], doel, (0.1 + 0.4 * i / hoeveel) / vaart, 0.42 / vaart, KLEUR[stijl]["ster"])
	var klok := 0.0
	var tot := 0
	while klok < 0.95:
		if not await _wacht(): return false
		klok += get_process_delta_time() * vaart
		var nu := clampi(int((klok - 0.45) / 0.45 * fijn.size()), 0, fijn.size())
		while tot < nu:
			vul.onthul(_goud, _schijf_vol, fijn[tot])
			tot += 1
	Geluid.speel("tover" if feest and not kort else "ster", -3.0)
	if feest: for i in range(0, fijn.size(), maxi(1, fijn.size() / 46)): _sterren.spat(fijn[i], _midden(), KLEUR[stijl]["ster"])
	var m := _midden()
	var licht: Tween = _lagen["gloed"].create_tween()
	licht.tween_property(_lagen["gloed"], "modulate:a", 1.0 if feest else 0.0, 0.12)
	licht.tween_property(_lagen["gloed"], "modulate:a", 0.45 if feest else 0.0, 0.6)
	var veer := create_tween()
	var was := 1.0
	for s: Array in [[1.14, 0.09], [0.96, 0.1], [1.03, 0.09], [1.0, 0.08]]:
		veer.tween_method(_rek.bind(m), was, s[0], s[1])
		was = s[0]
	return await _wacht(0.2 if kort else 0.75 if feest else 0.4)

func _rek(s: float, m: Vector2) -> void:
	_groep.scale = Vector2(s, s)
	_groep.position = m - m * s

func _midden() -> Vector2:
	var r := Rect2(_punt[0], Vector2.ZERO)
	for p in _punt: r = r.expand(p)
	return r.get_center()

## De letter springt met een boog naar een vak op het scherm (global), en laat sterren vallen. Daarna is het vlak leeg.
func spring(vak: Rect2) -> void:
	if _punt.is_empty(): return
	var k := Schrijver.kader(Schrijver.streken(teken)).grow(DIK)
	var klein := minf(vak.size.x / k.size.x, vak.size.y / k.size.y) / _schaal
	var m := _midden()
	var doel := vak.get_center() - global_position
	for naam: String in ["letter", "gloed"]: _lagen[naam].modulate.a = 0.0
	Geluid.speel("zwiep")
	if not Hoofd.rust:
		var klok := 0.0
		while klok < 1.0:
			klok = minf(1.0, klok + get_process_delta_time() / (0.4 if kort else 0.6))
			var s := lerpf(1.0, klein, klok * klok)
			var p := m.lerp(doel, klok * klok * (3.0 - 2.0 * klok)) - Vector2(0, sin(klok * PI) * 40.0)
			_groep.scale = Vector2(s, s)
			_groep.position = p - m * s
			for i in 2: _sterren.een(p + Vector2(randf_range(-20, 20), randf_range(-20, 20)) * s, Vector2(0, 14), KLEUR[stijl]["ster"])
			if not await _wacht(): return
		for i in 18: _sterren.spat(doel + Vector2.from_angle(i / 18.0 * TAU) * 6.0, doel, KLEUR[stijl]["ster"])
	Geluid.speel("plop")
	_groep.modulate.a = 0.0

# ------------------------------------------------------------------ getallen

func _lees_getal() -> void:
	var u := Schrijver.getal(_lijnen)
	if u["getal"] < 0:
		nog_niet.emit("anders")
		_waai_weg()
		return
	if true in u["om"]:
		_fase = "kijkt"
		_bij_knoppen()
		omgedraaid.emit()
		if not await _klap_om(u["groepen"], u["om"]): return
	# elk cijfer komt netjes te staan waar het kind het schreef
	_begin_punten()
	_schaal = 0.0
	for i in u["cijfers"].size(): _schaal += _in_vak(u["cijfers"][i], u["vakken"][i]) / u["cijfers"].size()
	var r := maxi(4, roundi(DIK * _schaal / PX))
	_schijf_vol = _schijf(r, Color.WHITE)
	var goed: bool = _wil < 0 or u["getal"] == _wil
	_maak_goud_af(_fijn(), r, GOUD if goed else KRIJT)
	_gelukt({"getal": u["getal"], "goed": goed})

## Een cijfer in spiegelschrift draait om als een blaadje papier.
func _klap_om(groepen: Array, om: Array) -> bool:
	var klok := 0.0
	Geluid.speel("papier")
	while klok < 1.0:
		klok = 1.0 if Hoofd.rust else minf(1.0, klok + get_process_delta_time() / 0.6)
		_lijnen.clear()
		for i in groepen.size():
			var m := Schrijver.kader(groepen[i]).get_center().x
			var draai := Transform2D(Vector2(cos(klok * PI), 0), Vector2(0, 1), Vector2(m - m * cos(klok * PI), 0)) if om[i] else Transform2D()
			for l: PackedVector2Array in groepen[i]: _lijnen.append(draai * l)
		_teken_inkt(_lijnen)
		if not Hoofd.rust and not await _wacht(): return false
	return true

# ------------------------------------------------------------------ voordoen, en voor de automatische speler

## Er staat nog niets: het potlood tikt op de plek waar het mag.
func _wacht_op_je() -> void:
	if _stil < GIDS_NA: return
	_zet_potlood((_midden() if _hokjes == 0 else hokje(0).get_center().lerp(hokje(_hokjes - 1).get_center(), 0.5)) + Vector2(sin(_stil * 1.7) * 9.0, -absf(sin(_stil * 4.0)) * 9.0))

## Het vuurvliegje: een ster die langs de streek vliegt die nu aan de beurt is.
func _gids() -> void:
	if _stil < GIDS_NA: return
	var o := beurt()
	if o.x < 0: return
	var lang := (o.y - o.x) * Schrijver.FIJN * _schaal
	var duur := maxf(0.7, lang / 260.0)
	var nu := fmod(_stil - GIDS_NA, duur + 1.6)
	if nu > duur: return
	var p := _punt[clampi(o.x + int(nu / duur * (o.y - o.x)), o.x, o.y)]
	_sterren.een(p + Vector2(randf_range(-3, 3), randf_range(-3, 3)), Vector2(0, 6), KLEUR[stijl]["ster"], 3)

## Het stuk dat nu aan de beurt is: [van, tot] in _punt.
func beurt() -> Vector2i:
	if _punt.is_empty(): return Vector2i(-1, -1)
	for nr in _streek[-1] + 1:
		var o := _open(nr)
		if o.x >= 0: return o
	return Vector2i(-1, -1)

## Het maatje schrijft hem voor: het potlood gaat langs elke streek, en daarna is het vlak weer leeg.
func doe_voor() -> void:
	if _fase != "schrijft" or teken == "" or Hoofd.rust: return
	_maak_nog()
	_fase = "kijkt"
	for naam: String in ["inkt", "rand", "vul"]: _lagen[naam].leeg()
	_lagen["letter"].modulate.a = 1.0
	for i in _punt.size():
		if i > 0 and _streek[i] != _streek[i - 1] and not await _wacht(0.25): return
		_zet_potlood(_punt[i])
		_vul_punt(i)
		_sterren.spoor(_punt[maxi(i - 1, 0)] if i > 0 and _streek[i] == _streek[i - 1] else _punt[i], _punt[i], KLEUR[stijl]["ster"])
		if i % 7 == 0: Geluid.toon("tinkel", TOON[mini(i / 7, TOON.size() - 1)], -15.0)
		if not await _wacht(0.025): return
	_potlood.visible = false
	if not await _wacht(0.7): return
	_lagen["vul"].leeg()
	_lagen["letter"].modulate.a = 1.0 if hoe == "over" else 0.0
	_veeg()
	_raak.fill(0)
	_af.clear()
	_fase = "schrijft"

## De volgende haal voor zet() van een speelvorm: {"sleep": ["pen_van", "pen_naar"]}. Een letter is een paar halen; {} = even wachten.
func zet() -> Dictionary:
	if _fase != "schrijft": return {}
	return {"sleep": ["pen_van", "pen_naar"]} if beurt().x >= 0 else {"tik": "klaar"} if _hokjes > 0 and not _lijnen.is_empty() else {}

## De vlakken bij zet(), in de coordinaten van `van` (de speelvorm).
func vlakken(van: Control = null) -> Dictionary:
	var o := beurt()
	if _fase != "schrijft" or o.x < 0: return {}
	var schuif := global_position - van.global_position if van != null else Vector2.ZERO
	var tot := o.x
	while tot < o.y:                                      # zo ver als een rechte haal nog langs de letter gaat
		var goed := true
		for i in range(o.x + 1, tot + 1): goed = goed and Geometry2D.get_closest_point_to_segment(_punt[i], _punt[o.x], _punt[tot + 1]).distance_to(_punt[i]) < 5.0 * _schaal
		if not goed: break
		tot += 1
	return {"pen_van": Rect2(_punt[o.x] + schuif - Vector2(12, 12), Vector2(24, 24)), "pen_naar": Rect2(_punt[tot] + schuif - Vector2(12, 12), Vector2(24, 24))}

## Zoveel tellen kijkt het kind al naar een leeg vlak.
func stil() -> float: return _stil if _fase == "schrijft" and _lijnen.is_empty() else 0.0

func stand() -> Dictionary:
	var nul := global_position + _nul
	return {"teken": teken, "hoe": hoe, "hokjes": _hokjes, "fase": _fase, "lijnen": _lijnen.size(), "af": _af.size(), "hulp": hulp, "nul": [nul.x, nul.y], "schaal": _schaal}

# ------------------------------------------------------------------ tekenen

func _draw() -> void:
	var ci := get_canvas_item()
	var c: Dictionary = KLEUR[stijl]
	if vlak:
		PixelVak._vorm(ci, Rect2(Vector2.ZERO, size), Stijl.RAND, 5)
		PixelVak._vorm(ci, Rect2(Vector2.ZERO, size).grow(-PX * 2), c["rand"], 4)
		PixelVak._vorm(ci, Rect2(Vector2.ZERO, size).grow(-PX * 6), c["schaduw"], 3)
		var b := Rect2(Vector2.ZERO, size).grow(-PX * 7)
		PixelVak._vorm(ci, b, c["vlak"], 2)
		var lot := RandomNumberGenerator.new()
		lot.seed = 3
		for i in int(b.size.y / 9.0):                      # nerven, of sterren in de verte
			var p := b.position + Vector2(lot.randf() * b.size.x * (0.94 if stijl == "nacht" else 0.8), 6.0 + i * 9.0)
			if stijl == "nacht":
				for q: Vector2 in [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN] if i % 5 == 0 else [Vector2.ZERO]: draw_rect(Rect2(((p / PX).round() + q) * PX, Vector2(PX, PX)), c["lip"] if q == Vector2.ZERO else c["regel"])
			else: draw_rect(Rect2((p / PX).round() * PX, Vector2(roundf(lot.randf_range(12, b.size.x * 0.2) / PX) * PX, PX)), c["nerf"])
	if _hokjes > 0:
		if hulp >= 2: _teken_rij()
		else: draw_string(Stijl.LEES, Vector2(0, KOP - 16.0), _kop, HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, Color("f3ecff") if stijl == "nacht" else Stijl.INKT)
		for i in _hokjes:
			PixelVak._vorm(ci, hokje(i).grow(PX * 2), c["lip"], 3)
			PixelVak._vorm(ci, hokje(i).grow(PX), c["schaduw"], 3)
			PixelVak._vorm(ci, hokje(i), c["vlak"].lerp(c["gleuf"], 0.35), 2)
		return
	if teken == "": return
	for y: float in [0.0, -102.0]:                         # de regels waar je op schrijft
		var h := roundf((_nul.y + (y + (DIK if y == 0.0 else -DIK)) * _schaal) / PX) * PX
		if h < MARGE or h > size.y - MARGE * 0.5: continue
		for x in range(int(MARGE), int(size.x - MARGE), 12): draw_rect(Rect2(x, h, 6.0, PX), c["regel"])
	if hoe == "hoofd":                                     # het lege plekje
		var r := Rect2(_punt[0], Vector2.ZERO)
		for p in _punt: r = r.expand(p)
		r = r.grow(DIK * _schaal + 8.0)
		PixelVak._vorm(ci, r.grow(PX), c["schaduw"], 4)
		PixelVak._vorm(ci, r, c["vlak"].lerp(c["gleuf"], 0.35), 3)

## Twee keer niet te lezen: dan staan alle cijfers er als voorbeeld, met een stip waar je begint.
func _teken_rij() -> void:
	var stap := (size.x - 2.0 * MARGE) / 10.0
	for i in 10:
		var s := Schrijver.streken(str(i))
		var k := Schrijver.kader(s)
		var om := Transform2D(0.0, Vector2(0.2, 0.2), 0.0, Vector2(MARGE + (i + 0.5) * stap, KOP - 28.0) - k.get_center() * 0.2)
		for l in s: draw_polyline(om * l, KLEUR[stijl]["inkt"] if stijl == "nacht" else Stijl.INKT, 3.0)
		draw_circle(om * s[0][0], 3.2, KLEUR[stijl]["stip"])

## De stip waar je begint en het pijltje; bij "stip" ook waar de andere streken beginnen, met hun nummer.
func _teken_wijzer() -> void:
	if _fase != "schrijft" or _pen or _punt.is_empty() or hoe == "hoofd" and _wenk.is_empty(): return
	var weg := _wenk                                      # een stuk dat gloeit gaat voor; anders het stuk dat aan de beurt is
	if weg.is_empty():
		for nr in _streek[-1] + 1 if hoe == "stip" else 0:
			var i := _streek.find(nr)
			if _raak[i] == 0: _stip(_punt[i], 8.0, 0.75)
		var nu := beurt()
		if nu.x < 0 or hoe == "stip" and nu.x > 0 and _streek[nu.x - 1] == _streek[nu.x]: return
		weg = _punt.slice(nu.x, nu.y + 1)
	_stip(weg[0], 11.0 + (0.0 if Hoofd.rust else sin(_t * 5.0) * 1.6), 1.0)
	var stap := weg[0].distance_to(weg[1]) if weg.size() > 1 else 1.0
	for k in 3:
		var ver := 26.0 + k * 13.0 + (0.0 if Hoofd.rust else fmod(_t * 16.0, 13.0))
		var i := int(ver / maxf(stap, 0.5))
		if i > weg.size() * 0.8: break
		_pijl(weg[i], (weg[mini(i + 2, weg.size() - 1)] - weg[maxi(i - 1, 0)]).angle(), clampf(minf((ver - 22.0) / 10.0, (72.0 - ver) / 12.0), 0.0, 1.0))

func _stip(p: Vector2, r: float, a: float) -> void:
	var c: Dictionary = KLEUR[stijl]
	for s: Array in [[r + PX * 1.5, c["schaduw"]], [r, c["stip"]], [r * 0.45, (c["stip"] as Color).lerp(Color.WHITE, 0.6)]]:
		var k := int(s[0] / PX)
		for y in range(-k, k + 1):
			var b := floorf(sqrt(maxf(0.0, (k + 0.35) * (k + 0.35) - y * y)))
			_wijzer.draw_rect(Rect2(((p / PX).floor() + Vector2(-b, y)) * PX, Vector2(b * 2 + 1, 1) * PX), Color(s[1], a))

func _pijl(p: Vector2, hoek: float, a: float) -> void:
	var m := (p / PX).round()
	for y in range(-6, 7): for x in range(-6, 7):
		var q := Vector2(x, y).rotated(-hoek)
		if absf(q.y) < 5.5 and absf(q.x - 2.5 + absf(q.y)) < 1.5: _wijzer.draw_rect(Rect2((m + Vector2(x, y)) * PX, Vector2(PX, PX)), Color(KLEUR[stijl]["stip"], a))

## Het potlood van Komma: punt linksonder.
static var _potloodplaat: ImageTexture
static func _maak_potlood() -> ImageTexture:
	if _potloodplaat != null: return _potloodplaat
	var n := 34
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	for y in n: for x in n:
		var langs := (x + n - 1 - y) * 0.5
		var dwars := float(x - (n - 1 - y))
		var dik := minf(5.0, langs * 1.1 + 0.6)
		if absf(dwars) > dik or langs > 28.0: continue
		var k := Color("4b3f52") if langs < 2.6 else Color("f6dcb8") if langs < 6.5 else Color("f3c14e") if langs < 21.0 else Color("b9b4c4") if langs < 23.5 else Color("f29bb0")
		if dwars < -1.5: k = k.lerp(Color.WHITE, 0.45)
		elif dwars > 2.0: k = k.lerp(Color("8a4a2a"), 0.3)
		if absf(dwars) > dik - 1.0 and langs > 3.0 or langs > 27.0: k = Color("4b3f52")
		img.set_pixel(x, y, k)
	_potloodplaat = ImageTexture.create_from_image(img)
	return _potloodplaat

## Alle sterren van het vlak in een knoop: vaste rijen, een plaatje, dus een oude tablet tekent ze in een keer.
class Sterren extends Node2D:
	const N := 170
	const VORM := 9
	static var _vel: ImageTexture
	var p := PackedVector2Array()
	var v := PackedVector2Array()
	var doel := PackedVector2Array()
	var t := PackedFloat32Array()              ## verstreken; negatief = nog even wachten
	var duur := PackedFloat32Array()           ## 0 = vrij
	var kleur := PackedColorArray()
	var groot := PackedByteArray()
	var soort := PackedByteArray()             ## 0 = zweeft · 1 = vliegt naar doel · 2 = waait weg
	var _nr := 0
	var _levend := 0
	var _over := 0.0

	func _init() -> void:
		for rij: Variant in [p, v, doel, t, duur, kleur, groot, soort]: rij.resize(N)
		duur.fill(0.0)
		if _vel == null: _vel = _maak()

	static func _maak() -> ImageTexture:
		var img := Image.create_empty(VORM * 5, VORM, false, Image.FORMAT_RGBA8)
		for f in 5:
			for i in range(-f, f + 1):
				for q: Vector2i in [Vector2i(i, 0), Vector2i(0, i)]: img.set_pixelv(Vector2i(f * VORM + 4, 4) + q, Color(1, 1, 1, 1.0 if absi(i) < f or f < 2 else 0.6))
			if f >= 2: for q: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]: img.set_pixelv(Vector2i(f * VORM + 4, 4) + q, Color(1, 1, 1, 0.75))
		return ImageTexture.create_from_image(img)

	func weg() -> void:
		duur.fill(0.0)
		queue_redraw()

	func _nieuw(plek: Vector2, vaart: Vector2, s: float, kleuren: Array, maat: int, soort_ := 0) -> int:
		var i := _nr
		_nr = (_nr + 1) % N
		p[i] = plek
		v[i] = vaart
		t[i] = 0.0
		duur[i] = s
		kleur[i] = kleuren[randi() % kleuren.size()]
		groot[i] = maat
		soort[i] = soort_
		_levend = maxi(_levend, 1)
		return i

	func een(plek: Vector2, vaart: Vector2, kleuren: Array, maat := -1) -> void:
		if not Hoofd.rust: _nieuw(plek, vaart + Vector2(randf_range(-6, 6), randf_range(-6, 6)), randf_range(0.45, 0.9), kleuren, maat if maat >= 0 else randi_range(1, 3))

	## Sterren langs een stukje lijn: ongeveer een per vier eenheden, en af en toe een grote.
	func spoor(a: Vector2, b: Vector2, kleuren: Array) -> void:
		if Hoofd.rust: return
		_over += a.distance_to(b)
		while _over > 4.0:
			_over -= 4.0
			var q := a.lerp(b, randf())
			_nieuw(q + Vector2(randf_range(-9, 9), randf_range(-9, 9)), Vector2(randf_range(-14, 14), randf_range(-26, 4)), randf_range(0.4, 1.3), kleuren, [1, 2, 2, 3, 3, 4][randi() % 6])

	func vlieg(a: Vector2, b: Vector2, na: float, s: float, kleuren: Array) -> void:
		var i := _nieuw(a, (b - a).orthogonal() * randf_range(-0.35, 0.35) + Vector2(0, -30), s, kleuren, randi_range(2, 3), 1)
		doel[i] = b
		t[i] = -na

	func waai(plekken: PackedVector2Array, kleuren: Array) -> void:
		if Hoofd.rust: return
		for q in plekken: t[_nieuw(q, Vector2(randf_range(50, 130), randf_range(-70, -10)), randf_range(0.7, 1.3), kleuren, randi_range(1, 2), 2)] = -randf() * 0.25

	func spat(q: Vector2, midden: Vector2, kleuren: Array) -> void:
		if not Hoofd.rust: _nieuw(q, (q - midden).normalized().rotated(randf_range(-0.5, 0.5)) * randf_range(40, 150), randf_range(0.5, 1.0), kleuren, 3)

	func stap(dt: float) -> void:
		if _levend == 0: return
		_levend = 0
		for i in N:
			if duur[i] <= 0.0: continue
			_levend += 1
			t[i] += dt
			if t[i] >= duur[i]: duur[i] = 0.0
			elif t[i] > 0.0 and soort[i] != 1:
				p[i] += v[i] * dt
				if soort[i] == 0: v[i] = v[i] * (1.0 - 2.2 * dt) + Vector2(0, 26.0 * dt)
				else: v[i] += Vector2(60.0, sin(t[i] * 7.0 + i) * 90.0) * dt
		queue_redraw()

	func _draw() -> void:
		for i in N:
			if duur[i] <= 0.0 or t[i] < 0.0 and soort[i] == 0: continue
			var x := clampf(t[i] / duur[i], 0.0, 1.0)
			var q := p[i]
			var f := int(groot[i] * minf(1.0, minf(x * 6.0 + 0.4, (1.0 - x) * 2.6)) + 0.5)
			if soort[i] == 1:
				var y := x * x * (3.0 - 2.0 * x)
				q = p[i].lerp(doel[i], y) + v[i] * sin(x * PI)
				f = groot[i]
			q = (q / PX).round() * PX
			draw_texture_rect_region(_vel, Rect2(q - Vector2(4, 4) * PX, Vector2(VORM, VORM) * PX), Rect2(f * VORM, 0, VORM, VORM), kleur[i])
