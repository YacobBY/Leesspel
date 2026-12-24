# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De rij kaartjes onder het dal, een per verhaal, met de grote knop eronder. Het gekozen verhaal is een tabblad dat aan die knop vastzit. Alles is
## getekend in kunstpixels (PixelVak.PX); eroverheen liggen doorzichtige knoppen, zodat Hoofd.stand() ze vindt en een vinger ze raakt.
##   s.zet([{"id", "nummer", "soort", "uit"}, ...], 1)      de kaartjes, en welk er gekozen is (van links af, vanaf 0); uit = goud, ook als het pakket nog moet komen
##   s.knop = {"naam": "verder", "tekst": "Verder spelen", "opnieuw": true, "dicht": false}      wat er op de grote knop staat; dicht = papier in plaats van lila
##   s.leg(onder, breed)                              onderkant van de knop en breedte van de rij, in kunstpixels; daarna `tab_top()` in eenheden
##   s.kies(2)      s.wip(0)                         een ander tabblad; een kaartje wipt even
##   s.kom_op()     s.los()                           alle kaartjes zakken achter de knop; na los() komen ze een voor een omhoog
## `soort` van een kaartje: "" nieuw, "bezig" (je dier kijkt over de rand), "uit" (een strik), "wolk" (moet nog opgehaald worden), "geen" (en er is geen internet).
## Ligt het spel als een boek open, dan staan de verhalen onder elkaar op de rechterbladzij: inhoud.gd.
## Knoppen: afl_<id>, foto (het gekozen kaartje), de grote knop (knop.naam), opnieuw.

signal tikt(naam: String, nr: int)       ## "kaart" met het nummer van links af, "foto", "knop" of "opnieuw"

const PX := PixelVak.PX
const GOUD := Color("f6cf72")
const SCHADUW := Color(0.227, 0.188, 0.314, 0.16)
const RIJ_S := 0.2                       ## zo lang schuift alles naar zijn nieuwe plek
const OP_S := 0.26                       ## zo lang komt een kaartje omhoog, en
const OM_S := 0.1                        ## zoveel later dan het vorige
const WIP := 4.0
const NEUS := {"hond": 18, "poes": 24, "konijn": 26, "vos": 25}      ## zoveel rijen van zijn kop, tot net onder zijn neus, kijken er over de rand
const HOEK := 4                          ## zoveel kunstpixels zijn de hoeken van de knop rond: komt een tabblad zo dicht bij de zijkant, dan ligt het er precies op

var kaarten: Array = []
var gekozen := 0
var dier := ""                           ## "hond": wie er over de rand kijkt
var knop := {}:
	set(w):
		knop = w
		_na_knop()
var stil := false:                       ## er ligt een vakje overheen: niets is te tikken
	set(w):
		stil = w
		for k in _knoppen: k.disabled = w
		for k: Button in [_groot, _weer]: k.disabled = w

var _klein := 48                         ## de foto op een kaartje en op het tabblad, in kunstpixels
var _foto := 72
var _x: Array = []                       ## het midden van elk kaartje, waar het heen gaat
var _van: Array = []                     ## en waar het vandaan komt
var _links := 6                          ## van de knop
var _breed := 258
var _top := 400
var _hoog := 54
var _rij_s := INF                        ## s sinds de keuze
var _op_s := INF                         ## s sinds het opkomen begon
var _beurt: Array = []                   ## het hoeveelste kaartje dat opkomt
var _wacht := false                      ## tot los()
var _wip := {}                           ## nummer van het kaartje -> s sinds het wipt
var _maat := 24                          ## van de letters op de knop

var _rij := _Laag.new()                  ## alles boven de knop: wat eronder uitsteekt valt weg
var _voor := _Laag.new()                 ## de knop zelf
## Platen vergeet zijn vellen bij een ander jaargetijde, en wat al getekend is houdt ze niet vast: zonder dit wordt een knop die niet opnieuw tekent leeg.
var _vellen: Array = ["kies_groot", "gemeen"].map(func(n: String) -> Texture2D: return Platen._textuur("res://beeld/%s.png" % n))
var _knoppen: Array[Button] = []
var _groot := Button.new()
var _weer := Button.new()

class _Laag extends Control:
	var teken: Callable
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _draw() -> void: teken.call(self)

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rij.clip_contents = true
	_rij.teken = _teken_rij
	_voor.teken = _teken_knop
	add_child(_rij)
	add_child(_voor)
	_maak(_groot, "knop", -1)
	_maak(_weer, "opnieuw", -1)
	_weer.name = "opnieuw"

func _maak(k: Button, naam: String, nr: int) -> void:
	for w: String in ["normal", "hover", "pressed", "focus", "disabled"]: k.add_theme_stylebox_override(w, StyleBoxEmpty.new())
	k.focus_mode = Control.FOCUS_NONE
	k.pressed.connect(func() -> void: tikt.emit("foto" if naam == "kaart" and nr == gekozen else naam, nr))
	for s: Signal in [k.button_down, k.button_up]: s.connect(_teken)
	add_child(k)

func zet(kaarten_: Array, nr: int) -> void:
	kaarten = kaarten_
	gekozen = nr
	while _knoppen.size() < kaarten.size():
		_knoppen.append(Button.new())
		_maak(_knoppen[-1], "kaart", _knoppen.size() - 1)
	_noem()
	_teken()

## Een ander teken bij een kaartje: het pakket is binnen, of het internet is weg.
func zet_soort(nr: int, soort: String) -> void:
	kaarten[nr]["soort"] = soort
	_teken()

func _noem() -> void:
	for i in _knoppen.size(): _knoppen[i].name = "_%d" % i
	for i in _knoppen.size(): _knoppen[i].name = "foto" if i == gekozen else "afl_" + str(kaarten[i]["id"])

func _teken() -> void:
	_rij.queue_redraw()
	_voor.queue_redraw()

# ------------------------------------------------------------------ maten

## Hoe groot de foto's zijn: [op een kaartje, op het tabblad], in kunstpixels. Een telefoon met vijf of zes verhalen krijgt kleinere, een lage telefoon ook, en
## een tablet als het anders niet past.
static func fotomaat(ruim: bool, hoog: float, aantal: int, breed: int) -> Array:
	if ruim: return [48, 72] if (aantal - 1) * 56 + 82 <= breed else [40, 56]
	return [32, 48] if aantal > 4 else [40, 56] if hoog < 700.0 else [48, 72]

func leg(onder: int, breed: int, hoog: int, foto: Array, tussen: int) -> void:
	_klein = foto[0]
	_foto = foto[1]
	_breed = breed
	_hoog = hoog
	_links = roundi((size.x / PX - breed) * 0.5)
	_top = onder - hoog
	_x = _midden(tussen)
	_van = _x
	_tussen = tussen
	_rij.size = Vector2(size.x, (_top + 2) * PX)
	_voor.size = size
	_leg_knoppen()
	_na_knop()

var _tussen := 8

func _midden(tussen: int) -> Array:
	var n := kaarten.size()
	var vol := (n - 1) * (_klein + 4) + _foto + 10
	var t := mini(tussen, floori(float(_breed - vol) / (n - 1))) if n > 1 else 0
	var over := _breed - vol - t * (n - 1)
	if over > 2 * HOEK or n < 2: over = 0                   # anders komt wat er over is tussen de kaartjes, dan zijn de buitenste gelijk met de knop
	var x := _links + (floori((_breed - vol - t * (n - 1)) * 0.5) if over == 0 else 0)
	var uit := []
	for i in n:
		var b := _foto + 10 if i == gekozen else _klein + 4
		uit.append(x + b * 0.5)
		x += b + t
		if over > 0: x += over * (i + 1) / (n - 1) - over * i / (n - 1)
	return uit

func tab_hoog() -> int: return _foto + 17
## De bovenkant van het tabblad, in eenheden.
func tab_top() -> float: return (_top - tab_hoog()) * PX

## Waar je dier over de rand van kaartje i kijkt, in eenheden; niets als dat verhaal niet bezig is.
func kop_vlak(i: int) -> Rect2:
	if kaarten[i]["soort"] != "bezig" or not NEUS.has(dier): return Rect2()
	var b := Platen.plaat("kies_groot", "kop/" + dier).maat().x
	var y := _top - tab_hoog() if i == gekozen else _top - 25 - _klein
	return Rect2(Vector2(_x[i] - b * 0.5, y + 1 - NEUS[dier]) * PX, Vector2(b, NEUS[dier]) * PX)

## De vlakken om te tikken: een kaartje met de ruimte tot halverwege het volgende, en iets hoger omdat zijn teken eroverheen steekt.
func _leg_knoppen() -> void:
	for i in kaarten.size():
		var tab := i == gekozen
		var b: float = _foto + 10 if tab else _klein + 4
		var erbij := 2.0 if kaarten.size() > 1 else 0.0
		var h: float = tab_hoog() if tab else _klein + 19 + 6
		_vlak(_knoppen[i], Rect2(_x[i] - b * 0.5 - erbij, _top - h - 4, b + 2.0 * erbij, h + 4))
	var rechts := 45 if knop.get("opnieuw", false) else 0
	_vlak(_groot, Rect2(_links, _top, _breed - rechts, _hoog))
	_vlak(_weer, Rect2(_links + _breed - rechts, _top, rechts, _hoog))
	_weer.visible = rechts > 0

func _vlak(k: Button, r: Rect2) -> void:
	k.position = r.position * PX
	k.size = r.size * PX

func _na_knop() -> void:
	if knop.is_empty(): return
	_groot.name = str(knop["naam"])
	if _x.is_empty(): return
	_leg_knoppen()
	_maat = 24
	while _maat > 15 and _tekst_breed() + _voor_tekst() * PX > (_breed - 16 - (42 if knop.get("opnieuw", false) else 0)) * PX: _maat -= 1
	_teken()

func _tekst_breed() -> float: return Stijl.KNOP.get_string_size(str(knop["tekst"]), HORIZONTAL_ALIGNMENT_LEFT, -1, _maat).x
## Zoveel kunstpixels neemt het driehoekje of het wolkje voor de tekst.
func _voor_tekst() -> int:
	var p := _teken_voor()
	return int(p.maat().x) + 8 if p != null else 0

func _teken_voor() -> Platen.Plaat:
	var naam := "geen" if knop.get("dicht", false) else "start"
	return Platen.plaat("kies_groot", naam) if Platen.heeft("kies_groot", naam) else null

# ------------------------------------------------------------------ bewegen

func kies(nr: int) -> void:
	_van = range(kaarten.size()).map(_nu)
	gekozen = nr
	_noem()
	_x = _midden(_tussen)
	_rij_s = INF if Hoofd.rust else 0.0
	_leg_knoppen()
	_teken()

## Een voor een van links naar rechts, het tabblad als laatste.
func kom_op() -> void:
	_beurt = range(kaarten.size()).map(func(i: int) -> int: return kaarten.size() - 1 if i == gekozen else i - int(i > gekozen))
	_op_s = INF if Hoofd.rust else -0.12                  # het wachtvel van de pagina en het doek van Hoofd gaan net open
	_wacht = true
	_teken()

func los() -> void:
	_wacht = false

func wip(nr: int) -> void:
	if not Hoofd.rust: _wip[nr] = 0.0

func _process(delta: float) -> void:
	if _rij_s == INF and _op_s == INF and _wip.is_empty(): return
	delta = minf(delta, 0.05)                            # na een hapering begint het niet halverwege
	_rij_s += delta
	if not _wacht: _op_s += delta
	if _rij_s > RIJ_S: _rij_s = INF
	if _op_s > OP_S + OM_S * kaarten.size(): _op_s = INF
	for nr: int in _wip.keys():
		_wip[nr] += delta
		if _wip[nr] > 0.6: _wip.erase(nr)
	_teken()

## Het midden van kaartje i op dit moment.
func _nu(i: int) -> float:
	if _rij_s == INF: return _x[i]
	return lerpf(_van[i], _x[i], 1.0 - pow(1.0 - _rij_s / RIJ_S, 3.0))

## Zoveel kunstpixels staat kaartje i lager dan zijn plek (onder nul: hoger).
func _zak(i: int) -> int:
	var y := 0.0
	if _wip.has(i): y -= absf(sin(_wip[i] / 0.3 * PI)) * WIP * 1.5 * (1.0 if _wip[i] < 0.3 else 0.5)
	if i == gekozen and _rij_s != INF:                   # het tabblad groeit uit de knop, en wipt
		var t := _rij_s / RIJ_S
		y += pow(1.0 - t, 2.0) * (_foto - _klein - 8) - sin(t * PI) * WIP
	if _op_s != INF:
		var t := clampf((_op_s - _beurt[i] * OM_S) / OP_S, 0.0, 1.0)
		y += pow(1.0 - t, 3.0) * (_foto + 40.0) - sin(t * PI) * WIP * float(t > 0.5)
	return roundi(y)

# ------------------------------------------------------------------ tekenen

func _r(x: float, y: float, b: float, h: float) -> Rect2: return Rect2(x * PX, y * PX, b * PX, h * PX)

func _vorm(d: Control, x: float, y: float, b: float, h: float, kleur: Color, hoek: int) -> void:
	PixelVak._vorm(d.get_canvas_item(), _r(x, y, b, h), kleur, hoek)

func _vak(d: Control, x: float, y: float, b: float, h: float, kleur: Color, diep: int, hoek: int) -> void:
	PixelVak.maak(kleur, Stijl.RAND, Vector2.ZERO, diep, hoek)._draw(d.get_canvas_item(), _r(x, y, b, h))

func _plaat(d: Control, p: Platen.Plaat, x: float, y: float) -> void:
	if p != null: d.draw_texture_rect(p.tex, Rect2(Vector2(x, y) * PX, p.maat() * PX), false)

## Tekst met zijn midden op x en de voet van de letters op y.
func _tekst(d: Control, t: String, x: float, y: float, maat: int) -> void:
	var b := Stijl.KNOP.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
	d.draw_string(Stijl.KNOP, Vector2(roundf(x * PX - b * 0.5), roundf(y * PX)), t, HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Stijl.INKT)

## De kop van je dier recht van voren, met zijn onderkant op y: tot onder zijn neus, of helemaal.
static func kop(d: Control, soort: String, midden: float, y: float, heel := false) -> void:
	if not NEUS.has(soort) or not Platen.heeft("kies_groot", "kop/" + soort): return
	var p := Platen.plaat("kies_groot", "kop/" + soort)
	var m := p.maat() if heel else Vector2(p.maat().x, NEUS[soort])
	d.draw_texture_rect_region(p.tex.atlas, Rect2(Vector2(roundf(midden - m.x * 0.5), y - m.y) * PX, m * PX), Rect2(p.tex.region.position, m))

func _teken_rij(d: Control) -> void:
	for i in kaarten.size(): if i != gekozen: _kaart(d, i)
	if not kaarten.is_empty(): _tabblad(d)

func _foto_van(i: int, maat: int) -> Platen.Plaat:
	var naam := "%s/%d" % [kaarten[i]["id"], maat]
	return Platen.plaat("kies_groot", naam) if Platen.heeft("kies_groot", naam) else null

## Hoe het verhaal ervoor staat, midden op de bovenrand. Je dier zit erachter en komt dus eerst; zijn poten liggen op de rand.
func _teken_achter(d: Control, i: int, x: float, y: float) -> void:
	if kaarten[i]["soort"] == "bezig": kop(d, dier, x, y + 1.0)

func _teken_erop(d: Control, i: int, x: float, y: float) -> void:
	var soort := str(kaarten[i]["soort"])
	if soort == "bezig" and Platen.heeft("kies_groot", "poot/" + dier):
		for z: float in [-1.0, 1.0]: _plaat(d, Platen.plaat("kies_groot", "poot/" + dier), roundf(x + z * 12.0 - 5.5), y - 3)
	if soort == "uit":
		_plaat(d, Platen.plaat("gemeen", "strik/%d" % ((int(kaarten[i]["nummer"]) - 1) % 6)), roundf(x - 10.5), y - (7 if i == gekozen else 8))
	elif soort in ["wolk", "geen"]:
		var naam := soort + ("_klein" if _klein < 40 and i != gekozen else "")
		if not Platen.heeft("kies_groot", naam): return
		var p := Platen.plaat("kies_groot", naam)
		_plaat(d, p, roundf(x - p.maat().x * 0.5), y - roundf(p.maat().y * 0.69))

func _kaart(d: Control, i: int) -> void:
	var b := _klein + 4
	var h := _klein + 19
	var in_ := int(_knoppen[i].is_pressed())
	var x := roundf(_nu(i) - b * 0.5)
	var y := float(_top - 6 - h + _zak(i) + in_ * 2)
	_teken_achter(d, i, x + b * 0.5, y)
	if in_ == 0: _vorm(d, x + 1, y + 3, b, h + 1, SCHADUW, 2)
	var kleur := GOUD if kaarten[i].get("uit", false) else Stijl.PAPIER
	_vak(d, x, y, b, h, kleur, 2 - in_ * 2, 2)
	d.draw_rect(_r(x + 2, y + 2, _klein, _klein), Stijl.LUCHT)
	_plaat(d, _foto_van(i, _klein), x + 2, y + 2)
	d.draw_rect(_r(x + 2, y + 2 + _klein, _klein, 1), Stijl.RAND)
	_tekst(d, str(kaarten[i]["nummer"]), x + b * 0.5, y + _klein + 14.5, 18)
	_teken_erop(d, i, x + b * 0.5, y)

## Is er een vinger op de knop of op het tabblad: dat is een ding.
func _in() -> bool: return _groot.is_pressed() or gekozen < _knoppen.size() and _knoppen[gekozen].is_pressed()

func _knopkleur() -> Color:
	var k := Stijl.PAPIER if knop.get("dicht", false) else Stijl.PAARS
	return k.lerp(Stijl.RAND, 0.14) if _in() else k

func _tabblad(d: Control) -> void:
	var b := _foto + 10
	var x := roundf(_nu(gekozen) - b * 0.5)
	var y := float(_top - tab_hoog() + _zak(gekozen))
	var kleur := _knopkleur()
	_teken_achter(d, gekozen, x + b * 0.5, y)
	_vorm(d, x + 2, y + 3, b, _top - y + 12, SCHADUW, 4)
	_vorm(d, x, y, b, _top - y + 12, Stijl.RAND, 4)
	_vorm(d, x + 2, y + 2, b - 4, _top - y + 12, kleur, 3)
	d.draw_rect(_r(x + 6, y + 3, b - 12, 1), kleur.lerp(Color.WHITE, 0.55))
	d.draw_rect(_r(x + 3, y + 4, _foto + 4, _foto + 2), Stijl.GEEL)
	d.draw_rect(_r(x + 4, y + 3, _foto + 2, _foto + 4), Stijl.GEEL)
	d.draw_rect(_r(x + 4, y + 4, _foto + 2, _foto + 2), Color("8d78a0"))
	d.draw_rect(_r(x + 5, y + 5, _foto, _foto), Stijl.LUCHT)
	_plaat(d, _foto_van(gekozen, _foto), x + 5, y + 5)
	var nx := x + roundf((b - 22) * 0.5)
	var ny := y + _foto - 5
	_vak(d, nx, ny, 22, 21, GOUD if kaarten[gekozen].get("uit", false) else Stijl.PAPIER, 2, 3)
	_tekst(d, str(kaarten[gekozen]["nummer"]), nx + 11, ny + 15, 20)
	_teken_erop(d, gekozen, x + b * 0.5, y)

func _teken_knop(d: Control) -> void:
	if knop.is_empty() or kaarten.is_empty(): return
	var in_ := _in()
	var kleur := _knopkleur()
	_vorm(d, _links, _top + 4, _breed, _hoog, SCHADUW, 4)
	_vak(d, _links, _top, _breed, _hoog, kleur, 0 if in_ else 3, 4)
	var b := _foto + 10
	var x := roundf(_nu(gekozen) - b * 0.5)
	if _top - tab_hoog() + _zak(gekozen) < _top - 4: d.draw_rect(_r(x + 2, _top, b - 4, 5), kleur)      # het tabblad loopt zonder rand door in de knop
	for q: Array in [[x, float(_links)], [x + b - 2, float(_links + _breed - 2)]]: if q[0] == q[1]: d.draw_rect(_r(q[0], _top, 2, HOEK + 1), Stijl.RAND)      # en gelijk met de zijkant blijft die rand recht
	_op_de_knop(d)

## Wat er op de grote knop staat, en opnieuw ernaast.
func _op_de_knop(d: Control) -> void:
	var zak := 2.0 if _in() else 0.0
	var ruimte := _breed
	if knop.get("opnieuw", false):
		var r := Vector2(_links + _breed - 42, _top + roundf((_hoog - 3 - 36) * 0.5))
		var weer := _weer.is_pressed()
		_vak(d, r.x, r.y, 36, 36, Stijl.PAPIER if not weer else Stijl.PAPIER.lerp(Stijl.RAND, 0.14), 0 if weer else 2, 3)
		_plaat(d, Platen.plaat("gemeen", "knop/nogeens"), r.x + 6, r.y + 5 + int(weer))
		ruimte -= 42
	var voor := _voor_tekst()
	var breed := _tekst_breed() / PX
	var tx := _links + roundf((ruimte - breed - voor) * 0.5)
	var p := _teken_voor()
	if p != null: _plaat(d, p, tx, _top + roundf((_hoog - 3 - p.maat().y) * 0.5) + zak)
	d.draw_string(Stijl.KNOP, Vector2(roundf((tx + voor) * PX), roundf((_top + (_hoog - 3) * 0.5 + 6.5 * _maat / 24.0 + zak) * PX)), str(knop["tekst"]), HORIZONTAL_ALIGNMENT_LEFT, -1, _maat, Stijl.INKT)
