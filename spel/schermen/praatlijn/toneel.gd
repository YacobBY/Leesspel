# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Het toneel van de praatlijn, in kunstpixels: de achtergrond, jij met je maatje en het blikje, de palen met wie erop zit, de draad, en de zin die erover
## reist. Wie er luistert en wat die doet staat in perron.gd en boomhut.gd, die hiervan erven:
##   func bouw_luisteraar() ; func toon(naam, merk, zin) (await) ; func herstel() (await) ; func mond() = waar zijn ballon aan hangt
## De plaatjes komen uit beeld/lijn (gereedschap/kunst/onderdelen/lijn.gd). Achtergrond 405 x 452; een telefoon ziet het midden van 270 en
## op zijn kleinst de onderste 330 daarvan: KERN is de linkerbovenhoek van dat stuk.

signal geland(paal: int)

## Hier hangt wat over de vouw van het boek vliegt: het ligt even groot over het toneel heen, maar buiten zijn raam. Rechtop vliegt alles op het toneel zelf.
var vlucht := Node2D.new()

const Pop := preload("res://schermen/praatlijn/pop.gd")
const Avondlicht := preload("res://schermen/wereld/avondlicht.gd")
const KERN := Vector2(67, 110)
const MAAT := Vector2(405, 452)
const VLOER := 440.0                    ## hier begint het vel, op het kleinste scherm
const PLANK := 71.0                     ## zo hoog zit een dier op een paal
const ZWAAR := {"olifant": 2.4, "bol": 1.5, "roest": 1.1, "flap": 1.0, "dons": 0.9, "knol": 0.8, "dommel": 0.7}
const ZIT := {"dommel": "slaapt", "olifant": "zit"}       ## wat ze op hun paal doen als er niets gebeurt; de rest zit

class Draad:
	## Een slappe draad die golft als je hem raakt.
	const N := 18
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var zak := 8.0
	var y := PackedFloat32Array()
	var v := PackedFloat32Array()
	func _init() -> void:
		y.resize(N + 1)
		v.resize(N + 1)
	func punt(t: float) -> Vector2:
		var q := clampf(t, 0.0, 1.0) * N
		var i := mini(int(q), N - 1)
		return a.lerp(b, t) + Vector2(0, zak * 4.0 * t * (1.0 - t) + lerpf(y[i], y[i + 1], q - i))
	func duw(t: float, kracht: float, breed := 2.2) -> void:
		for i in range(1, N): v[i] += kracht * exp(-pow((i - t * N) / breed, 2.0))
	func stap(dt: float) -> void:
		var n := maxi(1, ceili(dt / 0.008))
		var h := minf(dt, 0.05) / n
		for _k in n:
			for i in range(1, N): v[i] += h * (2400.0 * (y[i - 1] + y[i + 1] - 2.0 * y[i]) - 14.0 * y[i] - 3.2 * v[i])
			for i in range(1, N): y[i] += h * v[i]

var p := 4.0 / 3.0                      ## eenheden per kunstpixel
static var _verf: ShaderMaterial        ## blad en kruinen in de kleur die de herfst in het dal nu heeft; null = zoals gebakken

var op := 0.0                           ## zoveel eenheden schuift het hele toneel omhoog, als het vel onderin hoger is dan anders
var aantal := 1
var donker := false                     ## late middag: dan doet een lamp ertoe
var palen: Array[Node2D] = []
var bezet: Array = []                   ## Pop of null, per paal
var speler: Pop
var maatje: Pop
var blik: Sprite2D
var klaar_om := false:                  ## het blikje wil weg: het trilt en er wipt een pijl boven
	set(w):
		klaar_om = w
		_pijl_blik.visible = w
var kies := false                       ## er mag iemand op een lege paal: daar wipt een pijl

var _draden: Array[Draad] = []
var _lijnen := Node2D.new()
var _stof := Node2D.new()
var _deeltjes: Array[Dictionary] = []
var _bobbel: Sprite2D
var _pijlen: Array[Sprite2D] = []
var _pijl_blik: Sprite2D
var _blad := Node2D.new()
var _t := 0.0
var _schud := 0.0
var _thuis := Vector2.ZERO
var _vlak_maat := Vector2(360, 440)
var _fijn := 1.0
var _vloer := VLOER
var _dicht := 0.0                       ## 0 = het hele toneel, 1 = zo dichtbij als _mik zegt
var _mik: Array = [Vector2.ZERO, 1.0]
var _zoem: Tween
var _leef := 1.0
var _gloed := 0.0
var _wit := ColorRect.new()

# ------------------------------------------------------------------ opbouw

func bouw(g: Dictionary) -> void:
	donker = bool(g.get("donker", false))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vlucht.texture_filter = texture_filter
	vlucht.z_index = 1                                       # over de kaartjes en de koppen heen
	var kleur := str(g.get("kleur", ""))
	_verf = _in_kleur("res://beeld/lijn", kleur)
	aantal = int(g["palen"])
	var achter := Sprite2D.new()
	achter.centered = false
	achter.texture = load("res://beeld/lijn.%s.png" % g["achter"])
	achter.material = _in_kleur("res://beeld/lijn.%s" % g["achter"], kleur)
	add_child(achter)
	bouw_luisteraar()
	_lijnen.draw.connect(_teken_lijn)
	add_child(_lijnen)
	for i in range(aantal - 1, -1, -1): _paal(i)
	palen.reverse()
	_pijlen.reverse()
	bezet.resize(aantal)
	speler = _pop(str(g.get("speler", "hond@speler")), KERN + Vector2(32, 284))
	var stronk := beeldje("stronk", KERN + Vector2(74, 318))
	add_child(stronk)
	blik = beeldje("blik", KERN + Vector2(74, 299))
	add_child(blik)
	maatje = _pop(str(g.get("maatje", "muis@komma")), KERN + Vector2(28, 324))
	_pijl_blik = beeldje("pijl", blik.position + Vector2(0, -44))
	_pijl_blik.hide()
	add_child(_pijl_blik)
	add_child(_blad)
	_bobbel = beeldje("bobbel/0", Vector2.ZERO)
	_bobbel.hide()
	add_child(_bobbel)
	_stof.draw.connect(_teken_deeltjes)
	_stof.material = _verf
	add_child(_stof)
	_wit.color = Color(1, 0.99, 0.94, 0.0)
	_wit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wit.size = MAAT
	add_child(_wit)
	for i in aantal + 1: _draden.append(Draad.new())
	_span()

## `vel`.blad.png is wit waar blad zit (gereedschap/kunst/onderdelen/lijn.gd).
static func _in_kleur(vel: String, kleur: String) -> ShaderMaterial:
	var masker := Platen._textuur(vel + ".blad.png") if kleur != "" else null
	return Avondlicht.met_blad(Avondlicht.materiaal({}, false, 0.0, "dag"), masker, kleur) if masker != null else null

func bouw_luisteraar() -> void: pass
func mond() -> Vector2: return KERN + Vector2(230, 110)
func hoor() -> Vector2: return KERN + Vector2(206, 118)
func luisteraar() -> Pop: return null
## Komt er iets voor de voet van een paal? (kruinen in de boomhut)
func voor_paal(_paal_: Node2D, _i: int) -> void: pass
func toon(_naam: String, _merk: Array, _zin: Dictionary) -> void: pass
func herstel() -> void: pass

func voet(i: int) -> Vector2:
	return KERN + (Vector2(150, 280) if aantal == 1 else [Vector2(120, 300), Vector2(184, 263)][i])

func _paal(i: int) -> void:
	var n := Node2D.new()
	n.position = voet(i)
	n.add_child(beeldje("paal", Vector2.ZERO))
	add_child(n)
	palen.append(n)
	voor_paal(n, i)
	var pijl := beeldje("pijl", Vector2(0, -PLANK - 20))
	pijl.hide()
	n.add_child(pijl)
	_pijlen.append(pijl)

func _pop(plaat: String, waar: Vector2, kijkt := 0) -> Pop:
	var d := Pop.new()
	d.position = waar
	d.zet(plaat, "rust", kijkt)
	add_child(d)
	return d

static func beeldje(naam: String, waar: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.position = waar
	wissel(s, naam)
	return s

static func wissel(s: Sprite2D, naam: String) -> void:
	if s.get_meta("naam", "") == naam: return
	s.set_meta("naam", naam)
	s.material = _verf if naam.get_slice("/", 0) in ["boom", "kruin", "blaadje"] else null
	var q := Platen.plaat("lijn", naam)
	if q == null: return
	s.texture = q.tex
	s.offset = q.schuif

## Zet het toneel zo neer dat het midden in beeld is en `vloer` op `onder` ligt; `s` = echte pixels per eenheid.
func leg(breed: float, onder: float, s: float, vloer := VLOER) -> void:
	_vloer = vloer
	p = maxf(1.0, roundf(minf(breed / 270.0, onder / 322.0) * s)) / s
	_vlak_maat = Vector2(breed, onder)
	_fijn = s
	_dicht = 0.0
	_cam()

## De camera: dichterbij kijken bij wie er iets doet (`waar` in kunstpixels vanaf KERN), en met kijk() weer het hele toneel.
func kijk(waar := Vector2.ZERO, keer := 1.0, s := 0.45) -> void:
	if Hoofd.rust: return
	if keer > 1.0:
		if _dicht < 0.05: _mik = [KERN + waar, keer]
		else:                                      # van het een naar het ander, zonder eerst terug te gaan
			var van := _mik
			var naar := [KERN + waar, keer]
			create_tween().tween_method(func(q: float) -> void: _mik = [(van[0] as Vector2).lerp(naar[0], q), lerpf(van[1], naar[1], q)], 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if _zoem != null: _zoem.kill()
	_zoem = create_tween()
	_zoem.tween_property(self, "_dicht", 1.0 if keer > 1.0 else 0.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _cam() -> void:
	var ver := (Vector2(_vlak_maat.x * 0.5 - MAAT.x * 0.5 * p, _vlak_maat.y - _vloer * p) * _fijn).round() / _fijn
	if _dicht <= 0.0:
		scale = Vector2.ONE * p
		_thuis = ver - Vector2(0.0, roundf(op * _fijn) / _fijn)
		return
	var q := maxf(roundf(p * _fijn * _mik[1]) / _fijn, p)
	var bij: Vector2 = _vlak_maat * 0.5 - _mik[0] * q
	bij.x = clampf(bij.x, _vlak_maat.x - MAAT.x * q, 0.0) if MAAT.x * q > _vlak_maat.x else (_vlak_maat.x - MAAT.x * q) * 0.5
	bij.y = clampf(bij.y, _vlak_maat.y - _vloer * q, 0.0)
	scale = Vector2.ONE * lerpf(p, q, _dicht)
	_thuis = ver.lerp((bij * _fijn).round() / _fijn, _dicht) - Vector2(0.0, roundf(op * _fijn) / _fijn)

# ------------------------------------------------------------------ de draad

## Waar de draad aan het plankje van paal `i` zit: links komt hij aan, rechts gaat hij verder.
func haak(i: int, rechts := false) -> Vector2:
	var n := palen[i]
	return n.position + Vector2(25 if rechts else -25, -65).rotated(n.rotation)

func _span() -> void:
	for i in _draden.size():
		var d := _draden[i]
		d.a = haak(i - 1, true) if i > 0 else blik.position + Vector2(17, -5).rotated(blik.rotation)
		d.b = haak(i) if i < aantal else hoor()
		d.zak = 4.0 + d.a.distance_to(d.b) * 0.10

func tokkel(kracht := 60.0) -> void:
	for d in _draden: d.duw(randf_range(0.3, 0.7), kracht * (1.0 if randf() < 0.5 else -1.0))

func _teken_lijn() -> void:
	var zij := PackedVector2Array()
	for d in _draden:
		var vorig := d.punt(0.0).round()
		for i in range(1, 49):
			var q := d.punt(i / 48.0).round()
			# in trapjes: eerst een stuk vlak, dan een stuk steil
			if q.x != vorig.x: zij.append_array([vorig + Vector2(0, 0.5), Vector2(q.x, vorig.y + 0.5)])
			if q.y != vorig.y: zij.append_array([Vector2(q.x + 0.5, vorig.y + (0.0 if q.y > vorig.y else 1.0)), Vector2(q.x + 0.5, q.y + (1.0 if q.y > vorig.y else 0.0))])
			vorig = q
	if zij.is_empty(): return
	for q: Vector2 in [Vector2(-1, 0), Vector2(0, -1), Vector2(2, 0), Vector2(1, -1), Vector2(-1, 1), Vector2(2, 1), Vector2(0, 2), Vector2(1, 2)]:
		_lijnen.draw_set_transform(q)
		_lijnen.draw_multiline(zij, Color("7d5560"), 1.0)
	for l: Array in [[Vector2(1, 1), Color("cf8655")], [Vector2(0, 1), Color("e9a86e")], [Vector2(1, 0), Color("e9a86e")], [Vector2.ZERO, Color("ffdcae")]]:
		_lijnen.draw_set_transform(l[0])
		_lijnen.draw_multiline(zij, l[1], 1.0)

# ------------------------------------------------------------------ dieren op palen

## Een dier op paal `i`, zonder omhaal.
func zet_neer(i: int, dier: String, plaat: String) -> Pop:
	var d := Pop.new()
	d.zet(plaat, ZIT.get(dier, "zit"))
	d.gewicht = ZWAAR.get(dier, 1.0)
	d.set_meta("dier", dier)
	d.position = voet(i) + Vector2(0, -PLANK)
	bezet[i] = d
	_pijlen[i].hide()
	add_child(d)
	move_child(d, palen[i].get_index() + 1)
	return d

## Een dier springt vanaf `van` (toneel) op paal `i`.
func klim(i: int, dier: String, plaat: String, van: Vector2) -> void:
	var d := zet_neer(i, dier, plaat)
	d.kijkt = 3 if van.x > voet(i).x else 0
	d.doe("juich")
	d.position = van
	Geluid.speel("zwiep")
	if Hoofd.boek: zweeft(d)
	await d.sprong(voet(i) + Vector2(0, -PLANK), 46.0, 0.42)
	if d.get_parent() == vlucht:
		d.reparent(self, false)
		move_child(d, palen[i].get_index() + 1)
	if bezet[i] != d: return
	d.kijkt = 0
	d.doe(ZIT.get(dier, "zit"))
	d.plet(0.18)
	Geluid.speel("plof" if d.gewicht > 1.3 else "hupplof")
	Geluid.dier(dier, "blij", 2)
	schok(i, d.gewicht)
	geland.emit(i)

## De paal veert, de draden golven, en onder iemand die zwaar is trilt alles even.
func schok(i: int, k: float) -> void:
	_draden[i].duw(0.92, 70.0 * k)
	_draden[i + 1].duw(0.08, 70.0 * k)
	if Hoofd.rust: return
	var n := palen[i]
	var t := n.create_tween()
	t.tween_property(n, "position:y", voet(i).y + 2.0 * k, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "position:y", voet(i).y, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	var r := n.create_tween()
	r.tween_property(n, "rotation", 0.02 * k, 0.07)
	r.tween_property(n, "rotation", 0.0, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if k > 2.0:
		beef(3.0)
		blaadjes(voet(i) + Vector2(0, -PLANK), 6)
	else: stoom(voet(i) + Vector2(0, -PLANK + 2), 2, 0)

## Van de paal af, terug naar `naar` (de bank).
func stap_af(i: int, naar: Vector2) -> void:
	var d: Pop = bezet[i]
	if d == null: return
	bezet[i] = null
	schok(i, -d.gewicht * 0.6)
	d.kijkt = 0
	d.doe("juich")
	Geluid.speel("zoef")
	if Hoofd.boek: zweeft(d)
	await d.sprong(naar, 30.0, 0.34)
	d.queue_free()

## Wat van de ene bladzij naar de andere gaat.
func zweeft(d: Node2D) -> void:
	var op_ := vlucht if Hoofd.boek else self
	if d.get_parent() == null: op_.add_child(d)
	else: d.reparent(op_, false)

func dier_op(i: int) -> String:
	return str(bezet[i].get_meta("dier")) if bezet[i] != null else ""

# ------------------------------------------------------------------ de zin gaat op reis

## Een woord dat gelezen of getikt is springt van `van` in het blikje.
func woord_erin(van: Vector2) -> void:
	if Hoofd.rust: return
	var s := beeldje("bobbel/0", van)
	s.scale = Vector2(0.6, 0.6)
	zweeft(s)
	var naar := blik.position + Vector2(0, -27)
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = van.lerp(naar, d) - Vector2(0, sin(d * PI) * 34.0), 0.0, 1.0, 0.34)
	t.tween_callback(func() -> void:
		s.queue_free()
		Geluid.speel("plop", -4.0)
		knijp_blik(0.12))

func knijp_blik(k := 0.16) -> void:
	if Hoofd.rust: return
	var t := blik.create_tween()
	t.tween_property(blik, "scale", Vector2(1.0 + k, 1.0 - k), 0.05)
	t.tween_property(blik, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

## De speler praat in het blikje en de bobbel springt op de draad.
func start() -> void:
	klaar_om = false
	speler.even("praat", 0.7)
	maatje.hup(5.0)
	knijp_blik(0.3)
	Geluid.speel("tring")
	Geluid.dier("speler", "blij", 3)
	await wacht(0.28)

## Over draad `i`, van links naar rechts.
func rijd(i: int) -> void:
	if Hoofd.rust: return
	var d := _draden[i]
	_bobbel.scale = Vector2.ONE
	_bobbel.show()
	Geluid.speel("lijn_bobbel")
	var s := clampf(d.a.distance_to(d.b) / 120.0, 0.5, 0.95)
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		d.duw(q, 14.0, 1.6)
		_bobbel.position = (d.punt(q) + Vector2(0, -9.0 - absf(sin(q * PI * 3.0)) * 5.0)).round()
	, 0.02, 0.98, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished

## De bobbel springt het dier in, dat hem doorslikt.
func erin(i: int) -> void:
	var d: Pop = bezet[i]
	d.doe("schrik" if dier_op(i) != "dommel" else "zit")
	if not Hoofd.rust:
		var van := _bobbel.position
		var naar := d.position + Vector2(-4, -26)
		var t := create_tween()
		t.tween_method(func(q: float) -> void:
			_bobbel.position = van.lerp(naar, q) - Vector2(0, sin(q * PI) * 18.0)
			_bobbel.scale = Vector2.ONE * (1.0 - q * 0.5), 0.0, 1.0, 0.24)
		await t.finished
	_bobbel.hide()
	Geluid.speel("plop")
	d.plet(0.22)
	schok(i, 0.5)
	await wacht(0.22)

## ... en zegt hem door.
func eruit(i: int) -> void:
	var d: Pop = bezet[i]
	if d == null: return
	d.doe(ZIT.get(dier_op(i), "zit"))
	d.even("wijs", 0.6)
	d.hup(5.0)
	_bobbel.position = haak(i, true)
	schok(i, 0.4)

## Onder een lege paal valt het laatste woord eraf, als een blad.
func laat_vallen(i: int, woord: String) -> void:
	_bobbel.position = haak(i, true)
	Geluid.speel("blad")
	schok(i, 0.5)
	var b := beeldje("woordblad/0", voet(i) + Vector2(0, -PLANK))
	var l := Label.new()
	l.text = woord
	l.add_theme_font_size_override("font_size", 28)
	l.add_theme_color_override("font_color", Stijl.INKT)
	l.add_theme_font_override("font", Stijl.LEES)
	l.scale = Vector2.ONE * 0.5                            # de letters blijven zo even fijn als overal
	l.position = -Stijl.LEES.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, 28) * 0.25
	b.add_child(l)
	_blad.add_child(b)
	maatje.even("kijk", 1.6)
	if Hoofd.rust: return
	b.scale = Vector2(0.3, 0.3)
	var van := voet(i) + Vector2(0, -PLANK)
	var naar := voet(i) + Vector2(26, 14)
	var t := b.create_tween()
	t.tween_property(b, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_method(func(q: float) -> void:
		b.position = van.lerp(naar, q) + Vector2(sin(q * TAU * 1.5) * 20.0 * (1.0 - q * 0.6), 0)
		b.rotation = cos(q * TAU * 1.5) * 0.28 * (1.0 - q)
		wissel(b, "woordblad/%d" % (2 if q > 0.97 else int(q * 8.0) % 2)), 0.0, 1.0, 1.5).set_ease(Tween.EASE_IN)
	await t.finished

func ruim_blad() -> void:
	for b in _blad.get_children():
		if Hoofd.rust:
			b.queue_free()
			continue
		var t := b.create_tween()
		t.tween_property(b, "position", b.position + Vector2(90, -60), 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.parallel().tween_property(b, "modulate:a", 0.0, 0.6)
		t.tween_callback(b.queue_free)

## De zin is er: de hoorn rammelt.
func aan() -> void:
	_bobbel.hide()
	Geluid.speel("lijn_aan")
	_draden[-1].duw(0.9, 60.0)

# ------------------------------------------------------------------ kleine effecten

func wacht(s: float) -> void:
	if Hoofd.rust or not is_inside_tree(): return
	await get_tree().create_timer(s).timeout

func beef(k: float) -> void:
	if not Hoofd.rust: _schud = maxf(_schud, k)

func blaadjes(waar: Vector2, n: int, breed := 26.0) -> void:
	if Hoofd.rust: return
	for i in n: _deeltjes.append({"plaat": "blaadje/%d" % (i % 3), "blad": i % 3, "p": waar + Vector2(randf_range(-breed, breed), randf_range(-14, 8)), "v": Vector2(randf_range(-26, 26), randf_range(-52, -8)),
		"g": 46.0, "wieg": randf_range(8, 22), "fase": randf() * TAU, "op": 0.0, "s": randf_range(1.4, 2.6)})

func stoom(waar: Vector2, n := 1, soort := 1) -> void:
	if Hoofd.rust: return
	for i in n: _deeltjes.append({"plaat": "stoom/%d" % soort, "p": waar + Vector2(randf_range(-8, 8), 0) * (1 if n > 1 else 0), "v": Vector2(randf_range(-10, 4), -26.0 if soort > 0 else -8.0),
		"g": 0.0, "wieg": 3.0, "fase": randf() * TAU, "op": 0.0, "s": 0.9 if soort > 0 else 0.45})

func sterren(waar: Vector2, n := 6) -> void:
	if Hoofd.rust: return
	for i in n: _deeltjes.append({"plaat": "ster", "p": waar, "v": Vector2.from_angle(TAU * i / n + 0.3) * randf_range(44, 78), "g": 30.0, "wieg": 0.0, "fase": 0.0, "op": 0.0, "s": 0.6})

func flits(naar: float, s: float) -> void:
	if Hoofd.rust:
		_wit.color.a = 0.0
		return
	create_tween().tween_property(_wit, "color:a", naar, s)

func _teken_deeltjes() -> void:
	for d in _deeltjes:
		var q: Vector2 = d["p"] + Vector2(sin(d["op"] * 4.0 + d["fase"]) * d["wieg"] * minf(1.0, d["op"]), 0)
		var af := clampf((d["s"] - d["op"]) / 0.3, 0.0, 1.0)
		var naam: String = d["plaat"] if not d.has("blad") else "blaadje/%d" % (d["blad"] + (3 if sin(d["op"] * 6.0 + d["fase"]) > 0.3 else 0))      # het kantelt
		var pl := Platen.plaat("lijn", naam)
		if pl != null: _stof.draw_texture(pl.tex, (q + pl.schuif).round(), Color(1, 1, 1, af))

## Er is altijd iets: een blad dat valt, iemand op een paal die zwaait of om zich heen kijkt.
func leef() -> void:
	_deeltjes.append({"plaat": "blaadje/0", "blad": randi() % 3, "p": KERN + Vector2(randf_range(-20, 290), randf_range(-60, 60)), "v": Vector2(randf_range(4, 16), 14), "g": 10.0,
		"wieg": randf_range(10, 24), "fase": randf() * TAU, "op": 0.0, "s": randf_range(4.0, 7.0)})
	var wie: Pop = bezet.pick_random()
	if wie != null and wie.houding == "zit" and randf() < 0.6: wie.even(["wuif", "kijk", "praat"].pick_random(), 0.9)

func _process(delta: float) -> void:
	_t += delta
	_leef -= delta
	if _leef < 0.0 and not Hoofd.rust:
		_leef = randf_range(1.4, 3.0)
		leef()
	for d in _draden: d.stap(delta)
	_span()
	_lijnen.queue_redraw()
	for i in aantal:
		var d: Pop = bezet[i]
		if d != null and d._tw != null and d._tw.is_running() and d.houding == "juich": continue
		if d != null: d.position = palen[i].position + Vector2(0, -PLANK).rotated(palen[i].rotation)
		_pijlen[i].visible = kies and d == null
		_pijlen[i].position.y = -PLANK - 20.0 - roundf(absf(sin(_t * 4.4)) * 6.0)
	if klaar_om:
		_pijl_blik.position.y = blik.position.y - 44.0 - roundf(absf(sin(_t * 4.4)) * 6.0)
		blik.rotation = sin(_t * 34.0) * 0.05 * maxf(0.0, sin(_t * 3.0))
	else: blik.rotation = 0.0
	if _bobbel.visible: wissel(_bobbel, "bobbel/%d" % (int(_t * 9.0) % 3))
	for d in _deeltjes:
		d["op"] += delta
		d["v"].y += d["g"] * delta
		if d.has("blad"): d["v"].y = minf(d["v"].y, 38.0)
		d["p"] += d["v"] * delta
	_deeltjes = _deeltjes.filter(func(d: Dictionary) -> bool: return d["op"] < d["s"])
	_stof.queue_redraw()
	_schud = maxf(0.0, _schud - delta * 14.0)
	_cam()
	position = _thuis + (Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _schud * p if _schud > 0.1 else Vector2.ZERO)
	vlucht.position = position
	vlucht.scale = scale
