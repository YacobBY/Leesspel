# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Het perron van Rem, in kunstpixels: 270 breed, en alles vast aan de onderrand (y 330). Bovenaan is lucht. Wat er gebeurt vertelt treinen.gd; hier staat hoe
## het eruitziet: de trein die rijdt, de klokken naast elkaar, wie er uitstapt, en het orkest op het bankje.

const Klok := preload("res://schermen/treinen/klok.gd")
const RAIL := 304.0
const HIER := 106.0                       ## zo ver rolt de loc naar rechts: dan staat de deur van de wagon in beeld
const DEUR := Vector2(54, 318)
const HOORN := Vector2(74, 327)
const PLEK := [Vector2(112, 315), Vector2(163, 314), Vector2(197, 316)]
const ORKEST := ["egel", "eend", "kikker"]
const NOOT := [["trommel", -8.0], ["toeter", -11.0], ["kwaak", -8.0]]
const TINUS := Vector2(243, 326)
const TINUS_MS := {"praat": 170, "schud": 180, "veer": 240}

signal stap()                             ## een beeld verder, voor wie meebeweegt
signal bord_schuift()

var stof := ""                            ## "tijd" = het perron zoals het in aflevering 6 is: paars dak, een wit bord en rijp koren (invoer `perron`)
var klok := Klok.new()
var roep_klok := Klok.new()               ## die voorop de trein: de tijd die het kind riep
var trein := Node2D.new()
var spelers: Array[Sprite2D] = []
var rem := "kijkt"                        ## zijn houding als hij niets zegt
var rem_praat := false
var tinus := "rust"
var tinus_weg := false                    ## hij kijkt de andere kant op
var komma := false                        ## zijn kop om de rand
var komma_praat := false
var bord := Rect2()                       ## in kunstpixels
var opzij := 0.0:                         ## 1 = het bord hangt onder de klok van de trein, en aan de andere hangt "nu"
	set(w):
		opzij = w
		_zet_bord()
var bordje := "":                         ## "twee uur later", naast de klok
	set(w):
		bordje = w
		wip_bordje()
var midden := 178.0                       ## y van de klok
var beurt := 0                            ## wie van het orkest er nu speelt, als ze zachtjes spelen

var _wagon: Sprite2D
var _wielen: Array[Array] = []
var _rem: Sprite2D
var _tinus: Sprite2D
var _komma: Sprite2D
var _touw := Node2D.new()
var _bord := Node2D.new()
var _voor := Node2D.new()
var _boven := Node2D.new()
var _deur: Sprite2D
var _hoorn: Sprite2D
var _los: Array[Dictionary] = []          ## stoom, noten en sterren
var _licht := PackedFloat32Array()
var _t := 0.0
var _puf := 0.0
var _was := 0.0
var _voorop := false
var _bordje_wip := 0.0
var _dans := {}                           ## nummer in het orkest -> tot wanneer hij speelt
var _ijzer := Color("4b5f62")             ## de kettingen waar het bord aan hangt
var _vak := PixelVak.maak(Color("5e8f83"), Color("4b5f62"), Vector2.ZERO, 3)

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var achter := Sprite2D.new()
	achter.centered = false
	achter.texture = load("res://beeld/treinen_%s.png" % (stof if stof != "" and ResourceLoader.exists("res://beeld/treinen_%s.png" % stof) else "perron"))
	if stof == "tijd":
		_vak = PixelVak.maak(Color("fbf6ec"), Color("66588c"), Vector2.ZERO, 3)
		_ijzer = Color("66588c")
	_wagon = beeldje("wagon/muziek", Vector2(-104, 0))
	_deur = beeldje("deur", Vector2(-52, -15))
	_rem = beeldje("rem/kijkt", Vector2(23, -23))
	trein.position = Vector2(0, RAIL)
	for n: Node2D in [_wagon, _deur, beeldje("loc", Vector2.ZERO), _rem]: trein.add_child(n)
	for w: Array in [["wiel", 14, 9.0], ["wiel", 35, 9.0], ["wieltje", 62, 6.0], ["wieltje", 82, 6.0], ["wieltje", -84, 6.0], ["wieltje", -20, 6.0]]:
		var s := beeldje(w[0] + "/0", Vector2(w[1], -w[2]))
		_wielen.append([s, w[0], w[2]])
		trein.add_child(s)
	_tinus = Sprite2D.new()
	_komma = Sprite2D.new()
	for s: Sprite2D in [_tinus, _komma]: s.centered = false
	_tinus.position = TINUS
	_komma.position = Vector2(-30, 329)
	_hoorn = beeldje("hoorn", HOORN)
	for q: Array in [[_touw, _teken_draad], [_bord, _teken_bord], [_boven, _teken_los]]: (q[0] as Node2D).draw.connect(q[1])
	_wagon.hide()
	_deur.hide()
	roep_klok.hide()
	for n: Node2D in [achter, _bord, trein, klok, roep_klok, beeldje("bankje", Vector2(153, 326)), _touw, _hoorn, _voor, _tinus, _komma, _boven]: add_child(n)

static func beeldje(naam: String, waar: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.position = waar
	wissel(s, naam)
	return s

static func wissel(s: Sprite2D, naam: String) -> void:
	if s.get_meta("naam", "") == naam: return
	s.set_meta("naam", naam)
	var q := Platen.plaat("treinen", naam)
	if q == null: return
	s.texture = q.tex
	s.offset = q.schuif

## `p` = eenheden per kunstpixel, `hoog` = tot hier loopt het toneel, `maat` = van het bord, in eenheden.
func leg(p: float, hoog: float, maat: Vector2) -> void:
	scale = Vector2(p, p)
	position = Vector2(0, hoog - 330.0 * p)
	bord = Rect2(135.0 - maat.x / p * 0.5, 239.0 - maat.y / p, maat.x / p, maat.y / p)
	var ruim := (bord.position.y + 3.0 - (330.0 - hoog / p)) * 0.5      # zo groot als er plaats is boven het bord
	klok.r = [52, 46, 40, 36].filter(func(r: int) -> bool: return r <= ruim or r == 36)[0]
	roep_klok.r = klok.r
	midden = bord.position.y + 5.0 - klok.r
	klok.position.y = midden
	if not roep_klok.visible: klok.position.x = 135.0
	_zet_bord()

func wip_bordje() -> void:
	_bordje_wip = 1.0
	_bord.queue_redraw()

func _zet_bord() -> void:
	bord.position.x = lerpf(135.0 - bord.size.x * 0.5, minf(141.0 + klok.r - bord.size.x * 0.5, 267.0 - bord.size.x), opzij)
	_bord.queue_redraw()
	bord_schuift.emit()

func in_eenheden(q: Vector2) -> Vector2: return position + q * scale.x

# ------------------------------------------------------------------ de trein

func rij_in(wagon: String, tijd: float) -> void:
	wissel(_wagon, "wagon/" + wagon)
	_wagon.show()
	_deur.hide()
	roep_klok.tijd = tijd
	roep_klok.scale = Vector2.ONE * 0.32
	roep_klok.show()
	roep_klok._zet(tijd)
	_voorop = true
	Geluid.speel("treinfluit")
	await wacht(0.35)
	Geluid.speel("tsjoek")
	await schuif(trein, "position:x", HIER, 1.5, Tween.TRANS_QUAD, Tween.EASE_OUT)
	stoom(4)
	Geluid.speel("stoom", -6.0)

func rij_uit() -> void:
	if trein.position.x == 0.0: return
	Geluid.speel("tsjoek")
	schuif(roep_klok, "scale", Vector2.ZERO, 0.25)
	schuif(klok, "position:x", 135.0, 0.5)
	schuif(self, "opzij", 0.0, 0.4)
	await schuif(trein, "position:x", 0.0, 1.1, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
	_wagon.hide()
	_deur.hide()
	roep_klok.hide()
	for n in _voor.get_children(): if not n in spelers: n.queue_free()

## De klok van de trein springt naast die van het perron: zo groot, en even hoog. Wat er geroepen is komt eronder te hangen.
func naast_elkaar() -> void:
	_voorop = false
	Geluid.speel("zwiep")
	schuif(klok, "position:x", 139.0 - klok.r - 2.0, 0.35)
	schuif(roep_klok, "scale", Vector2.ONE, 0.4, Tween.TRANS_BACK)
	schuif(self, "opzij", 1.0, 0.4)
	await schuif(roep_klok, "position", Vector2(139.0 + klok.r + 2.0, midden), 0.4)

## Wip ze allebei: gelijk, of juist niet.
func wip(k: Node2D, hoog := 6.0) -> void:
	if Hoofd.rust: return
	var t := k.create_tween()
	t.tween_property(k, "position:y", midden - hoog, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(k, "position:y", midden, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func deur_open(ja := true) -> void:
	_deur.visible = ja
	Geluid.speel("deur" if ja else "deur_dicht", -4.0)

# ------------------------------------------------------------------ wie er uitstapt

## Een muzikant springt van de trein op zijn plek.
func stap_uit(nr: int) -> void:
	var s := _zet_speler(nr)
	Geluid.speel("hupplof")
	await sprong(s, DEUR, PLEK[nr % 3], 40.0, 0.6)
	Geluid.speel("plof", -10.0)

func _zet_speler(nr: int) -> Sprite2D:
	var s := beeldje(ORKEST[nr % 3] + "/0", PLEK[nr % 3])
	spelers.append(s)
	_voor.add_child(s)
	return s

func zet_orkest(n: int) -> void:
	for i in mini(n, 3): _zet_speler(i)

## Nummer `i` speelt, `s` tellen lang.
func speel(i: int, s := 0.7, zacht := 0.0, geluid := true) -> void:
	if i >= spelers.size(): return
	_dans[i] = _t + s
	if geluid: Geluid.speel(NOOT[i % 3][0], NOOT[i % 3][1] + zacht)
	noot(spelers[i].position + Vector2(-4, -34), i)

## Bij ons is het nog nacht: iemand sluipt naar buiten, kijkt op de klok en sluipt terug.
func sluip() -> void:
	Geluid.speel("snurk")
	for x: float in [18.0, 86.0]:
		var k := beeldje("kussen", trein.position + Vector2(-104 + x, -40))
		_voor.add_child(k)
		sprong(k, k.position, Vector2(x + 2.0 + 0.3 * x, 326), 14.0, 0.7)
	deur_open()
	var s := beeldje("slaper/0", DEUR + Vector2(0, 3))
	_voor.add_child(s)
	await _loop(s, "slaper", 98.0, 0.8)
	wissel(s, "slaper/2")
	Geluid.speel("oei", -8.0)
	wip(klok)
	await wacht(0.6)
	s.scale.x = -1.0
	await _loop(s, "slaper", DEUR.x, 0.6)
	s.queue_free()
	deur_open(false)

func krab() -> void:
	Geluid.speel("golf")
	deur_open()
	var s := beeldje("strandgast/0", DEUR + Vector2(0, 3))
	_voor.add_child(s)
	for x: float in [100.0, 72.0, 104.0]: await _loop(s, "strandgast", x, 0.35)
	wip(klok)
	await wacht(0.4)
	await _loop(s, "strandgast", DEUR.x, 0.45)
	s.queue_free()
	deur_open(false)

## Een pompoen rolt over het perron naar Tinus, en weer terug de wagon in.
func pompoen() -> void:
	Geluid.speel("rommel")
	var van := trein.position + Vector2(-48, -56)
	var s := beeldje("pompoen", van)
	_voor.add_child(s)
	await sprong(s, van, Vector2(74, 319), 12.0, 0.4)
	await _rol(s, 214.0, 0.8)
	Geluid.speel("bonk", -8.0)
	tinus = "veer"
	await _rol(s, 74.0, 0.8)
	tinus = "rust"
	await sprong(s, s.position, van, 40.0, 0.4)
	s.queue_free()

func _rol(s: Sprite2D, x: float, dur: float) -> void:
	if not Hoofd.rust: create_tween().tween_property(s, "rotation", s.rotation + (x - s.position.x) / 9.0, dur)
	await schuif(s, "position:x", x, dur)

func _loop(s: Sprite2D, naam: String, x: float, dur: float) -> void:
	if Hoofd.rust: return
	var van := s.position.x
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		s.position.x = roundf(lerpf(van, x, q))
		wissel(s, "%s/%d" % [naam, int(q * dur * 9.0) % 2]), 0.0, 1.0, dur)
	await t.finished

## Vier uur is van Tinus: die kijkt meteen op zijn horloge.
func schud() -> void:
	rem = "nee"
	tinus = "schud"
	Geluid.speel("knars")
	stoom(2)
	await wacht(1.0)
	tinus = "rust"

# ------------------------------------------------------------------ de hoorn

## Een woord gaat door de draad naar Rem.
func lichtje() -> void:
	if Hoofd.rust: return
	_licht.append(0.0)
	var t := _hoorn.create_tween()
	t.tween_property(_hoorn, "scale", Vector2(1.08, 0.94), 0.06)
	t.tween_property(_hoorn, "scale", Vector2.ONE, 0.2)

func _draad(q: float) -> Vector2:
	var a := HOORN + Vector2(-3, -3)
	var b := trein.position + Vector2(5, -16)
	return a.lerp(b, q) + Vector2(0, 26.0 * 4.0 * q * (1.0 - q) * (1.0 - q))

func _teken_draad() -> void:
	var vorig := _draad(0.0).round()
	for i in range(1, 41):
		var q := _draad(i / 40.0)
		q = Vector2(roundf(q.x), roundf(minf(q.y, 327.0)))
		for d: Array in [[1, Color("7d5560")], [0, Color("f8c893")]]: _touw.draw_line(vorig + Vector2(0, d[0]), q + Vector2(0, d[0]), d[1], 1.0)
		vorig = q
	var pl := Platen.plaat("treinen", "lichtje")
	for l in _licht:
		var w := _draad(l)
		_touw.draw_texture(pl.tex, (Vector2(w.x, minf(w.y, 327.0)) + pl.schuif).round())

func _teken_bord() -> void:
	for x: float in [bord.position.x + 12.0, bord.end.x - 14.0]:
		for y in range(104, int(bord.position.y), 4): _bord.draw_rect(Rect2(x, y, 2, 3), _ijzer)
	for y in range(104, int(midden) - klok.r + 2, 4): _bord.draw_rect(Rect2(134, y, 2, 3), _ijzer)
	_bord.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / PixelVak.PX)
	_bord.draw_style_box(_vak, Rect2(bord.position * PixelVak.PX, bord.size * PixelVak.PX))
	_bord.draw_set_transform(Vector2.ZERO)
	if opzij > 0.5: _papiertje("nu", Vector2(minf(137.0 - klok.r, bord.position.x - 19.0), midden + klok.r + 15.0), 0.0)
	if bordje != "" and opzij == 0.0: _papiertje(bordje, Vector2(minf(139.0 + klok.r + 34.0, 236.0), midden + 4.0), _bordje_wip)

## Een papiertje aan een draadje, met zijn midden op p; het laatste woord komt eronder.
func _papiertje(tekst: String, p: Vector2, wip_ := 0.0) -> void:
	var maat := 22.0 / scale.x
	var i := tekst.rfind(" ")
	var regels: Array = [tekst] if i < 0 else [tekst.left(i), tekst.substr(i + 1)]
	var breed: float = regels.reduce(func(b: float, q: String) -> float: return maxf(b, Stijl.LEES.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x), 0.0) / scale.x + 12.0
	var hoog := regels.size() * maat * 1.3 + 7.0
	p.y += roundf(sin(wip_ * 14.0) * 4.0 * wip_)
	var r := Rect2((p - Vector2(breed, hoog) * 0.5).round(), Vector2(breed, hoog).round())
	if regels.size() > 1: for y in range(104, int(r.position.y), 4): _bord.draw_rect(Rect2(roundf(p.x), y, 1, 3), _ijzer)
	_bord.draw_rect(r.grow(1.0), Stijl.RAND)
	_bord.draw_rect(r, Stijl.PAPIER)
	_bord.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / scale.x)
	for k in regels.size(): _bord.draw_string(Stijl.LEES, Vector2(r.position.x, r.position.y + 2.5 + maat * (1.02 + 1.3 * k)) * scale.x, regels[k], HORIZONTAL_ALIGNMENT_CENTER, r.size.x * scale.x, 22, Stijl.INKT)
	_bord.draw_set_transform(Vector2.ZERO)

# ------------------------------------------------------------------ kleine dingen

func stoom(n := 1) -> void:
	for i in n: _erbij("stoom/%d" % (i % 3), trein.position + Vector2(91, -70), Vector2(randf_range(-14, 4), randf_range(-26, -14)), 0.9)
func noot(waar: Vector2, i: int, hoog := 1.0) -> void: _erbij("noot/%d" % (i % 3), waar, Vector2(randf_range(-9, 9) * hoog, -24.0 * hoog), 1.3 * hoog)
func _erbij(plaat: String, waar: Vector2, v: Vector2, s: float) -> void:
	if not Hoofd.rust: _los.append({"plaat": plaat, "p": waar, "v": v, "op": 0.0, "s": s})

func _teken_los() -> void:
	for d in _los:
		var q := Platen.plaat("treinen", d["plaat"])
		_boven.draw_texture(q.tex, (d["p"] + Vector2(sin(d["op"] * 5.0) * 3.0, 0) + q.schuif).round(), Color(1, 1, 1, clampf((d["s"] - d["op"]) / 0.35, 0.0, 1.0)))

func wacht(s: float) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	await get_tree().create_timer(s).timeout

## Een eigenschap ergens heen; wacht tot het zover is.
func schuif(n: Node, wat: NodePath, naar: Variant, s: float, soort := Tween.TRANS_SINE, rem_ := Tween.EASE_OUT) -> void:
	if Hoofd.rust or not is_inside_tree():
		n.set_indexed(wat, naar)
		return
	var t := n.create_tween()
	t.tween_property(n, wat, naar, s).set_trans(soort).set_ease(rem_)
	await t.finished

func sprong(n: Node2D, van: Vector2, naar: Vector2, hoog: float, s: float) -> void:
	n.position = van if not Hoofd.rust else naar
	if Hoofd.rust: return
	var t := n.create_tween()
	t.tween_method(func(q: float) -> void: n.position = (van.lerp(naar, q) - Vector2(0, sin(q * PI) * hoog)).round(), 0.0, 1.0, s)
	await t.finished

## Op de maat: de loc veert, het orkest wipt om en om, en Tinus tikt mee zonder om te kijken.
func dans(om: bool) -> void:
	if Hoofd.rust: return
	for q: Array in [[trein, RAIL, 2.0], [_tinus, TINUS.y, 3.0 if om else 0.0]] + range(spelers.size()).map(func(i: int) -> Array: return [spelers[i], PLEK[i % 3].y, 6.0 if (i % 2 == 0) == om else 0.0]):
		var t: Tween = q[0].create_tween()
		t.tween_property(q[0], "position:y", q[1] - q[2], 0.1).set_ease(Tween.EASE_OUT)
		t.tween_property(q[0], "position:y", q[1], 0.12).set_ease(Tween.EASE_IN)

func _dier(s: Sprite2D, soort: String, houding: String, kijkt: int, pak := "") -> void:
	var q := Platen.dier(soort, houding, kijkt, pak) if pak != "komma" else Kleren.of_gewoon("komma", soort, houding, kijkt)
	if q == null: return
	s.texture = q.tex
	s.offset = q.schuif

func _process(delta: float) -> void:
	_t += delta
	if _bordje_wip > 0.0:
		_bordje_wip = maxf(0.0, _bordje_wip - delta)
		_bord.queue_redraw()
	var om := int(_t * 6.0) % 2
	wissel(_rem, "rem/" + (("praat" if om == 0 else "kijkt") if rem_praat else rem))
	for w: Array in _wielen: wissel(w[0], "%s/%d" % [w[1], posmod(int(trein.position.x / w[2] / PI * 9.0), 3)])
	for w in range(4, 6): _wielen[w][0].visible = _wagon.visible
	if absf(trein.position.x - _was) > 0.3:
		_puf -= delta
		if _puf < 0.0:
			_puf = 0.16
			stoom()
			if _wagon.visible and _wagon.get_meta("naam") == "wagon/muziek": noot(trein.position + Vector2(-80 + 56 * om, -46), randi())
	_was = trein.position.x
	if _voorop: roep_klok.position = trein.position + Vector2(104, -38)
	var h := tinus + ("AB"[int(_t * 1000.0 / TINUS_MS[tinus]) % 2] if TINUS_MS.has(tinus) else "")
	_dier(_tinus, "wasbeer", "knipper" if h == "rust" and fmod(_t, 3.7) < 0.13 else h, 0 if tinus_weg else 3)
	_komma.position.x = move_toward(_komma.position.x, 6.0 if komma else -30.0, delta * 160.0 if not Hoofd.rust else 99.0)
	_komma.visible = _komma.position.x > -29.0
	if _komma.visible: _dier(_komma, "muis", "praatA" if komma_praat and om == 0 else "rust", 0, "komma")
	for i in spelers.size():
		var speelt: bool = _dans.get(i, 0.0) > _t
		wissel(spelers[i], "%s/%d" % [ORKEST[i % 3], 1 + om if speelt else 0])
		spelers[i].offset.y = Platen.plaat("treinen", spelers[i].get_meta("naam")).schuif.y - (1.0 if speelt and om == 0 else 0.0)
	for i in _licht.size(): _licht[i] += delta / 0.45
	while not _licht.is_empty() and _licht[0] >= 1.0: _licht.remove_at(0)
	for d in _los:
		d["op"] += delta
		d["p"] += d["v"] * delta
	_los = _los.filter(func(d: Dictionary) -> bool: return d["op"] < d["s"])
	_touw.queue_redraw()
	_boven.queue_redraw()
	stap.emit()
