# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://schermen/titel/strook.gd"
## De inhoudsopgave: ligt het spel als een boek open, dan staan de verhalen hier onder elkaar op de rechterbladzij, elk met zijn nummer, zijn foto en zijn
## naam. Het gekozen verhaal is een groot lila kaartje met de grote knop erin; de andere schuiven op. Een tweede tik op dezelfde plek raakt altijd dat grote
## kaartje: het groeit naar onder als het verhaal hoger stond, en naar boven als het lager stond.
## Verder doet het alles van strook.gd, met dezelfde knoppen en dezelfde tekens. `_x` en `_van` zijn hier de bovenkanten van de kaartjes.
##   i.leg_neer(41, 430)          het blok tussen deze rijen, in kunstpixels; het vel zelf ligt al op de rechterbladzij (position en size)

const LINKS := 13                        ## naast de vouw
const RECHTS := 10
const NR := 21                           ## zo breed is het tabje met het nummer
const KNOP := 41
## [foto op het grote kaartje, foto op een ander, ertussen]: de eerste die past
const MATEN := [[72, 48, 6], [72, 40, 6], [72, 40, 4], [56, 40, 4], [56, 32, 4], [48, 32, 4], [48, 32, 3], [48, 32, 2], [40, 32, 1]]
const FILM := "res://schermen/intro/beeld/film"
const DOEK := 38                         ## kunstpixels: zo breed is de knop van je dier linksboven, en zo breed de hoek rechtsboven voor "volledig scherm"

var hoekje := false                      ## linksboven staat de knop van je dier

var _b := 256
var _was := -1                           ## het verhaal dat hiervoor gekozen was: dat krimpt
var _blok := Vector2i(41, 430)
var _letter := 20                        ## van de namen

func _init() -> void:
	super()
	_rij.clip_contents = true
	_voor.clip_contents = true

func leg_neer(boven: int, onder: int) -> void:
	_blok = Vector2i(boven, onder)
	_b = floori(size.x / PX) - LINKS - RECHTS
	var n := kaarten.size()
	for m: Array in MATEN:
		_foto = m[0]
		_klein = m[1]
		_tussen = m[2]
		if _alles() <= onder - boven: break
	_links = LINKS + 5
	_breed = _b - 10
	_hoog = KNOP
	_rij.size = size
	_voor.size = size
	_letter = 21
	while _letter > 17 and range(n).any(func(i: int) -> bool: return _lang(_titel(i), _letter) > _naam_breed()): _letter -= 1
	_x = _midden(_tussen)
	_van = _x
	_na_knop()
	_teken()

func _alles() -> int: return _groot_hoog() + (kaarten.size() - 1) * (_klein_hoog() + _tussen)
func _groot_hoog() -> int: return _foto + 16 + KNOP
func _klein_hoog() -> int: return _klein + 5
func _titel(i: int) -> String: return str(kaarten[i].get("titel", ""))
func _naam_breed() -> float: return (_b - NR - _klein - 12 - (33 if _smal() else 38)) * PX
## Op de smalste bladzij staat er een klein wolkje.
func _smal() -> bool: return _b < 270
static func _lang(t: String, maat: int) -> float: return Stijl.KNOP.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x

## De bovenkant van elk kaartje. Is er plaats over, dan staat het blok een eindje lager.
func _midden(tussen: int) -> Array:
	var y := _blok.x + mini(18, maxi(0, floori((_blok.y - _blok.x - _alles()) * 0.4)))
	var uit := []
	for i in kaarten.size():
		uit.append(float(y))
		y += (_groot_hoog() if i == gekozen else _klein_hoog()) + tussen
	return uit

func kies(nr: int) -> void:
	_was = gekozen
	super(nr)

func kom_op() -> void:
	super()
	_beurt = range(kaarten.size())

## Zo hoog is kaartje i nu.
func _h(i: int) -> float:
	var doel := float(_groot_hoog() if i == gekozen else _klein_hoog())
	if _rij_s == INF or i not in [gekozen, _was]: return doel
	return lerpf(_klein_hoog() if i == gekozen else _groot_hoog(), doel, 1.0 - pow(1.0 - _rij_s / RIJ_S, 3.0))

func _y(i: int) -> float:
	var y := _nu(i)
	if _wip.has(i): y -= absf(sin(_wip[i] / 0.3 * PI)) * WIP * 1.5 * (1.0 if _wip[i] < 0.3 else 0.5)
	return roundf(y)

## Een voor een schuiven ze van rechts de bladzij op.
func _opzij(i: int) -> float:
	if _op_s == INF: return 0.0
	var t := clampf((_op_s - _beurt[i] * OM_S * 0.7) / OP_S, 0.0, 1.0)
	return roundf(pow(1.0 - t, 3.0) * (_b + RECHTS + 8.0) - sin(t * PI) * WIP * float(t > 0.5))

## Waar je dier over de rand van kaartje i kijkt, in eenheden vanaf de hoek van de bladzij; niets als dat verhaal niet bezig is.
func kop_vlak(i: int) -> Rect2:
	if kaarten[i]["soort"] != "bezig" or not NEUS.has(dier): return Rect2()
	var b := Platen.plaat("kies_groot", "kop/" + dier).maat().x
	var p := _kop_plek(i, _x[i], _groot_hoog() if i == gekozen else _klein_hoog())
	return Rect2(Vector2(p.x - b * 0.5, p.y - NEUS[dier]) * PX, Vector2(b, NEUS[dier]) * PX)

## Midden onder zijn kop: op de rand van de grote knop, of op die van zijn eigen kaartje.
func _kop_plek(i: int, y: float, h: float) -> Vector2:
	return Vector2(LINKS + _b - 30, y + h - KNOP - 4) if i == gekozen else Vector2(LINKS + _b - 21, y + h - 2)

func _leg_knoppen() -> void:
	if _x.size() < kaarten.size(): return
	_top = roundi(_x[gekozen]) + _groot_hoog() - KNOP - 5
	for i in kaarten.size():
		if i == gekozen: _vlak(_knoppen[i], Rect2(LINKS, _x[i], _b, _top - _x[i]))
		else: _vlak(_knoppen[i], Rect2(LINKS, _x[i], _b, _klein_hoog()))
	var rechts := 45 if knop.get("opnieuw", false) else 0
	_vlak(_groot, Rect2(_links, _top, _breed - rechts, _hoog))
	_vlak(_weer, Rect2(_links + _breed - rechts, _top, rechts, _hoog))
	_weer.visible = rechts > 0

# ------------------------------------------------------------------ tekenen

func _teken_rij(d: Control) -> void:
	_slinger(d)
	for i in kaarten.size():
		var x := LINKS + _opzij(i)
		if i == gekozen: _groot_kaartje(d, x, _y(i), _h(i))
		else: _kaartje(d, i, x, _y(i), _h(i))

## Een rij vlaggetjes boven aan de bladzij, tussen de twee hoeken.
func _slinger(d: Control) -> void:
	var a := Vector2(LINKS + (DOEK + 8 if hoekje else 2), 6)
	var b := Vector2(size.x / PX - DOEK - 8, 6)
	var vorig := a
	for s in range(1, 41):
		var p := _hangt(a, b, s / 40.0)
		d.draw_rect(_r(vorig.x, minf(vorig.y, p.y), maxf(1.0, p.x - vorig.x), maxf(1.0, absf(p.y - vorig.y))), Stijl.RAND.lerp(Stijl.ROOM, 0.35))
		vorig = p
	var n := floori((b.x - a.x) / 19.0)
	for i in n:
		var q := Platen._plaat(FILM, "vlag%d#0" % (i % 5))
		if q != null: _plaat(d, q, _hangt(a, b, (i + 0.5) / n).x + q.schuif.x, _hangt(a, b, (i + 0.5) / n).y + q.schuif.y)

func _hangt(a: Vector2, b: Vector2, u: float) -> Vector2: return (a.lerp(b, u) + Vector2(0, 12.0 * 4.0 * u * (1.0 - u))).round()

func _regel(d: Control, t: String, x: float, midden: float, breed: float, maat: int) -> void:
	var regels: Array[String] = [t]
	if _lang(t, maat) > breed:                               # twee regels die zo gelijk mogelijk zijn
		var w := t.split(" ")
		var best := INF
		for i in range(1, w.size()):
			var twee: Array[String] = [" ".join(w.slice(0, i)), " ".join(w.slice(i))]
			var m := maxf(_lang(twee[0], maat), _lang(twee[1], maat))
			if m >= best: continue
			best = m
			regels = twee
	var stap := roundf(maat * 1.16)
	var y := midden * PX - stap * (regels.size() - 1) * 0.5 + maat * 0.35
	for r in regels:
		d.draw_string(Stijl.KNOP, Vector2(roundf(x * PX), roundf(y)), r, HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Stijl.INKT)
		y += stap

func _kaartje(d: Control, i: int, x: float, y: float, h: float) -> void:
	var in_ := int(_knoppen[i].is_pressed())
	y += in_
	if in_ == 0: _vorm(d, x + 1, y + 2, _b, h, SCHADUW, 2)
	_vak(d, x, y, _b, h, Stijl.PAPIER, 1 - in_, 2)
	d.draw_rect(_r(x + 2, y + 2, NR - 2, h - 4), GOUD if kaarten[i].get("uit", false) else Color("efe6f7"))
	d.draw_rect(_r(x + NR, y + 2, 1, h - 4), Stijl.RAND)
	var fy := y + 2 + roundf((h - _klein_hoog()) * 0.5)
	d.draw_rect(_r(x + NR + 1, y + 2, _klein, h - 4), Stijl.LUCHT)
	_plaat(d, _foto_van(i, _klein), x + NR + 1, fy)
	d.draw_rect(_r(x + NR + 1 + _klein, y + 2, 1, h - 4), Stijl.RAND)
	var midden := y + h * 0.5
	_tekst(d, str(kaarten[i]["nummer"]), x + 1 + NR * 0.5, midden + 5.5, 20)
	_regel(d, _titel(i), x + NR + _klein + 9, midden - 0.5, _naam_breed(), _letter)
	var p := _kop_plek(i, y, h) + Vector2(x - LINKS, 0)
	match str(kaarten[i]["soort"]):
		"bezig":
			kop(d, dier, p.x, p.y)
			d.draw_rect(_r(p.x - 18, p.y, 36, 2), Stijl.RAND)
			_poten(d, p)
		"uit": _plaat(d, _strik(i), roundf(p.x - 10.5), roundf(midden - _strik(i).maat().y * 0.5))
		"wolk", "geen": _wolkje(d, str(kaarten[i]["soort"]) + ("_klein" if _smal() else ""), p.x + (4.0 if _smal() else 0.0), midden)

func _strik(i: int) -> Platen.Plaat: return Platen.plaat("gemeen", "strik/%d" % ((int(kaarten[i]["nummer"]) - 1) % 6))

func _poten(d: Control, p: Vector2) -> void:
	if not Platen.heeft("kies_groot", "poot/" + dier): return
	for z: float in [-1.0, 1.0]: _plaat(d, Platen.plaat("kies_groot", "poot/" + dier), roundf(p.x + z * 12.0 - 5.5), p.y - 4)

func _wolkje(d: Control, naam: String, x: float, y: float) -> void:
	if not Platen.heeft("kies_groot", naam): return
	var p := Platen.plaat("kies_groot", naam)
	_plaat(d, p, roundf(x - p.maat().x * 0.5), roundf(y - p.maat().y * 0.5))

## Het gekozen verhaal: hetzelfde lila als de knop, maar lichter, dan blijft de knop een knop.
func _groot_kaartje(d: Control, x: float, y: float, h: float) -> void:
	var i := gekozen
	var vol := h >= _groot_hoog() - 1
	_vorm(d, x + 2, y + 3, _b, h, SCHADUW, 4)
	_vorm(d, x, y, _b, h, Stijl.RAND, 4)
	var kleur := Stijl.PAARS.lerp(Stijl.PAPIER, 0.55) if not knop.get("dicht", false) else Stijl.PAPIER.lerp(Stijl.RAND, 0.08)
	_vorm(d, x + 2, y + 2, _b - 4, h - 4, kleur, 3)
	d.draw_rect(_r(x + 6, y + 3, _b - 12, 1), Color(1, 1, 1, 0.6))
	var f := _foto if h >= _foto + 12 else _klein
	d.draw_rect(_r(x + 4, y + 5, f + 4, f + 2), Stijl.GEEL)
	d.draw_rect(_r(x + 5, y + 4, f + 2, f + 4), Stijl.GEEL)
	d.draw_rect(_r(x + 5, y + 5, f + 2, f + 2), Color("8d78a0"))
	d.draw_rect(_r(x + 6, y + 6, f, f), Stijl.LUCHT)
	_plaat(d, _foto_van(i, f), x + 6, y + 6)
	var nx := x + f + 14
	_vak(d, nx, y + 6, 22, 21, GOUD if kaarten[i].get("uit", false) else Stijl.PAPIER, 2, 3)
	_tekst(d, str(kaarten[i]["nummer"]), nx + 11, y + 21, 20)
	var bezig: bool = kaarten[i]["soort"] == "bezig"
	var breed := (_b - f - 20 - (46 if bezig else 0)) * PX
	var maat := 24
	while maat > 18 and _titel(i).split(" ").size() > 2 and _lang(_titel(i), maat) > breed * 1.75: maat -= 1
	if vol or _rij_s == INF: _regel(d, _titel(i), nx, y + 6 + 21 + (f - 21) * 0.5, breed, maat)
	if bezig and vol: kop(d, dier, _kop_plek(i, y, h).x + x - LINKS, _kop_plek(i, y, h).y)
	match str(kaarten[i]["soort"]):
		"uit": _plaat(d, _strik(i), nx + 27, y + 16 - roundf(_strik(i).maat().y * 0.5))
		"wolk", "geen": _wolkje(d, str(kaarten[i]["soort"]), nx + 42, y + 16)

func _teken_knop(d: Control) -> void:
	if knop.is_empty() or kaarten.is_empty() or _h(gekozen) < _groot_hoog() - 8: return
	d.draw_set_transform(Vector2(_opzij(gekozen) * PX, 0.0))
	_top = int(_y(gekozen) + _h(gekozen)) - KNOP - 5
	_vak(d, _links, _top, _breed, _hoog, _knopkleur(), 0 if _in() else 3, 4)
	_op_de_knop(d)
	if kaarten[gekozen]["soort"] == "bezig": _poten(d, _kop_plek(gekozen, _y(gekozen), _h(gekozen)) + Vector2(0, 1))
	d.draw_set_transform(Vector2.ZERO)
