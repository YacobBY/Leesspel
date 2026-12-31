# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## De lucht boven het strand, met Soes en Komma op het duin; of (stof papier) de lucht boven de wolk van brieven, met Soes en Komma erop. Alles in kunstpixels: 270 breed, de knoop zelf is `maat` keer vergroot. Hier staat wat er te zien
## is en hoe het beweegt; wanneer, dat zegt wolken.gd. `diep` = zoveel kunstpixels zijn er te zien; het duin ligt op de onderrand daarvan.

const BREED := 270.0
const DUIN := 34.0                     ## zoveel steekt het duin boven de onderrand uit
const STAAT := 9.0                     ## en zoveel onder de rug staan Soes en Komma
const WOORD := Color("3d3670")
const GOUD := [Color("fff6cc"), Color("ffd767"), Color("ffffff")]
## Bij elk ding zijn eigen geluid, als het zijn kunstje doet.
const KLINKT := {"vis": "bubbel", "sok": "boing", "pan": "pot", "jas": "windvlaag", "hoed": "plop", "slak": "zucht", "kaas": "ster", "muis": "piep", "beer": "gaap", "gans": "gak",
	"fiets": "tring", "zwaan": "tinkel"}

var stof := "wolk"
var maat := 4.0 / 3.0
var diep := 360.0
var heel := 360.0                      ## het hele scherm
var ballon := 0.0                      ## hoogte van de ballon van Soes, in kunstpixels
var boven := 0.0                       ## zover van boven staat er een ballon van Komma
var maan := Sprite2D.new()
var soes := Sprite2D.new()
var komma := Sprite2D.new()
var wolken: Array[Wolk] = []           ## waar het kind uit kiest
var dingen: Array[Ding] = []           ## wat er al hangt
var groot: Groot = null
var poes: Sprite2D = null

var _t := 0.0
var op_wolk := false                   ## stof papier: zij zitten boven op de wolk van brieven, niet op een duin (beeld/wolkrand)
var _slot := false                     ## de dingen hangen om de maan
var _boven := ColorRect.new()
var _achter := Sprite2D.new()
var _sterren := Vonken.new()           ## die aan de lucht, achter het duin
var _vonken := Vonken.new()            ## en wat er rondvliegt, overal voor
var _boven_nu := 0.0
var _haast := 1.0
var _loopt: Array[Tween] = []
var _dal := Node2D.new()
var _hang := Node2D.new()
var _duin := Node2D.new()
var _zand := Node2D.new()
var _houding := {}                     ## Soes en Komma -> [houding, tot wanneer]
var _spreekt := ""
var _wip := 0.0

## Platen uit beeld/wolken.
class Vel:
	static func zet(s: Sprite2D, q: Platen.Plaat) -> void:
		if q == null: return
		s.texture = q.tex
		s.offset = q.schuif
	static func sprite(naam: String) -> Sprite2D:
		var s := Sprite2D.new()
		s.centered = false
		zet(s, Platen.plaat("wolken", naam))
		return s

## Een wolk met een woord erop, om te kiezen. `uit` = zoveel hangt hij nog buiten beeld.
class Wolk extends Node2D:
	var woord := ""
	var uit := 0.0
	var hoger := 0.0
	var tekst: LeesZin
	func _init(stof_: String, nr: int, woord_: String) -> void:
		woord = woord_
		add_child(Vel.sprite("%s/leeg#%d" % [stof_, nr]))
		tekst = LeesZin.maak(woord_, 32)
		tekst.theme = Stijl.thema()                          # onder een Node2D erft hij dat niet
		tekst.get_child(0).add_theme_color_override("font_color", WOORD)
		add_child(tekst)
	func leg(maat_: float) -> void:
		var m := roundi(24.0 * maat_)
		tekst.zet_maat(m)
		tekst.scale = Vector2.ONE / maat_
		tekst.size = Vector2(ceilf(Stijl.LEES.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x), ceilf(Stijl.LEES.get_height(m)))
		tekst.position = Vector2(0, 7) - tekst.size * 0.5 / maat_

## Wat een wolk geworden is. Klein hangt het aan de lucht, groot doet het zijn kunstje.
class Ding extends Node2D:
	var woord := ""
	var wip := 0.0
	var s: Sprite2D
	var _stof := ""
	func _init(stof_: String, woord_: String, klein: bool) -> void:
		woord = woord_
		_stof = stof_
		s = Vel.sprite("%s/%s" % [stof_, "klein/" + woord_ if klein else woord_ + "#0"])
		add_child(s)
	func beeld(k: int) -> void: Vel.zet(s, Platen.plaat("wolken", "%s/%s#%d" % [_stof, woord, k]))
	func klein() -> void:
		scale = Vector2.ONE
		Vel.zet(s, Platen.plaat("wolken", "%s/klein/%s" % [_stof, woord]))

## De wolk waar het kind op schrijft. `af` letters staan er al.
class Groot extends Node2D:
	const LETTER := 64.0
	const LIJN := 15.0
	var woord := ""
	var af := 0
	var spiek := 0.0:                  ## zo goed zie je het woord dat er klein onder staat
		set(w):
			spiek = w
			_doek.queue_redraw()
	var golf := -1.0                   ## 0 tot 1: de letters springen een voor een op
	var maat := 1.0:
		set(w):
			maat = w
			queue_redraw()
	var s: Sprite2D
	var plukken := Node2D.new()
	var _stof := ""
	var _doek := Node2D.new()
	func _init(stof_: String, woord_: String) -> void:
		woord = woord_
		_stof = stof_
		s = Vel.sprite(stof_ + "/groot")
		_doek.draw.connect(_teken)
		for n: Node in [plukken, s, _doek]: add_child(n)
	func queue() -> void: _doek.queue_redraw()
	func leeg() -> void: _doek.hide()
	## Waar letter i komt, in kunstpixels vanaf het midden van de wolk.
	func vak(i: int) -> Rect2:
		var f := Stijl.LEES
		var m := minf(LETTER, 16600.0 / f.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x)
		var x := (f.get_string_size(woord.left(i), HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x - f.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x * 0.5) * m / 100.0
		var k := Schrijver.kader(Schrijver.streken(woord[i])).grow(TekenVlak.DIK)
		return Rect2(Vector2(x, LIJN) + k.position * m / 204.8, k.size * m / 204.8)
	## Er komen twee plukken bij: de wolk wordt dikker.
	func dikker(nr: int) -> void:
		for i in 2:
			var a := (nr * 2 + i) * 2.4 + 0.5
			var q := Vel.sprite("%s/pluk#%d" % [_stof, (nr + i) % 3])
			q.position = Vector2(cos(a) * 92.0, sin(a) * 40.0 + 4.0).round()
			plukken.add_child(q)
			if Hoofd.rust: continue
			q.scale = Vector2(0.2, 0.2)
			q.create_tween().tween_property(q, "scale", Vector2(1.25, 1.25), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	func _teken() -> void:
		for i in woord.length():
			var v := vak(i)
			if i < af:
				var m := (v.size.x - 1.0) / Schrijver.kader(Schrijver.streken(woord[i])).grow(TekenVlak.DIK).size.x
				var p := TekenVlak.plaat(woord[i], 102.0 * m * PixelVak.PX)
				var op := 0.0 if golf < 0.0 else -9.0 * maxf(0.0, sin(clampf(golf * (woord.length() + 2.0) - i, 0.0, 2.0) * PI * 0.5))
				_doek.draw_texture(p, (v.position - Vector2(6, 6) * m + Vector2(0, op)).round())
				continue
			v = Rect2(v.position.round(), v.size.round()).grow(2)
			var k := Color("ffd767") if i == af else Color("b3a7da") if _stof == "wolk" else Color("cdbdb8")
			_vakje(v, k)
			_vakje(v.grow(-2 if i == af else -1), Color("dcd5f0") if _stof == "wolk" else Color("e9ddcf"))
		if spiek <= 0.0: return
		var f := Stijl.LEES
		var maat_ := roundi(16.0 * maat)
		var x := -f.get_string_size(woord, HORIZONTAL_ALIGNMENT_LEFT, -1, maat_).x * 0.5
		_doek.draw_set_transform(Vector2(0, 41), 0.0, Vector2.ONE / maat)
		for i in woord.length():
			_doek.draw_string(f, Vector2(x, 0), woord[i], HORIZONTAL_ALIGNMENT_LEFT, -1, maat_, Color(WOORD, spiek * (1.0 if i == af else 0.55)))
			x += f.get_string_size(woord[i], HORIZONTAL_ALIGNMENT_LEFT, -1, maat_).x
		_doek.draw_set_transform(Vector2.ZERO)
	func _vakje(v: Rect2, k: Color) -> void:
		_doek.draw_rect(v.grow_individual(-2, 0, -2, 0), k)
		_doek.draw_rect(v.grow_individual(-1, -1, -1, -1), k)
		_doek.draw_rect(v.grow_individual(0, -2, 0, -2), k)

## Sterren die twinkelen, en alles wat er van sterren rondvliegt: een knoop, een paar rechthoekjes.
class Vonken extends Node2D:
	var vast := PackedVector2Array()
	var _los: Array = []               ## [plek, vaart, leven, kleur]
	var _t := 0.0
	var _tik := 0.0
	func spat(m: Vector2, n: int, kracht := 60.0) -> void:
		if Hoofd.rust: return
		for i in mini(n, 70 - _los.size()): _los.append([m, Vector2.from_angle(randf() * TAU) * kracht * randf_range(0.3, 1.0), randf_range(0.4, 1.0), GOUD[i % 3]])
	func val(m: Vector2) -> void:
		if not Hoofd.rust: _los.append([m, Vector2(-70, 55), 1.1, GOUD[0]])
	func _process(delta: float) -> void:
		_t += delta
		_tik -= delta
		for v: Array in _los:
			v[0] += v[1] * delta
			v[1] = v[1] * (1.0 - delta) + Vector2(0, 26.0 * delta)
			v[2] -= delta
		_los = _los.filter(func(v: Array) -> bool: return v[2] > 0.0)
		if _los.is_empty() and _tik > 0.0: return
		_tik = 0.25
		queue_redraw()
	func _draw() -> void:
		for i in vast.size():
			var s := 0.5 + 0.5 * sin(_t * (0.7 + i % 5 * 0.3) + i * 1.7)
			draw_rect(Rect2(vast[i], Vector2.ONE), Color(1, 1, 0.9, 0.35 + 0.6 * s))
			if i % 4 == 0 and s > 0.7: for o: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_rect(Rect2(vast[i] + o, Vector2.ONE), Color(1, 0.96, 0.8, 0.55))
		for v: Array in _los:
			var m: Vector2 = v[0].round()
			for o: Vector2 in [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT] if v[2] > 0.35 else [Vector2.ZERO]: draw_rect(Rect2(m + o, Vector2.ONE), v[3])

# ------------------------------------------------------------------ opbouw

func bouw(stof_: String, speler_maatje: String) -> void:
	stof = stof_
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var dag := stof == "papier"
	var vel := AtlasTexture.new()
	vel.atlas = Platen._textuur("res://beeld/wolken_lucht.png")
	vel.region = Rect2(271 if dag else 0, 0, 270, 480)
	_achter.texture = vel
	_achter.centered = false
	_boven.color = Color("7dbbe8") if dag else Color("232a58")
	_boven.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zand.draw.connect(_teken_zand)
	Vel.zet(maan, Platen.plaat("wolken", "maan"))
	maan.centered = false
	if dag: maan.modulate = Color(0.92, 0.95, 1.2, 0.6)
	else:
		var lot := RandomNumberGenerator.new()
		lot.seed = 11
		for i in 34: _sterren.vast.append(Vector2(lot.randi_range(4, 266), lot.randi_range(4, 330)))
	op_wolk = dag and Platen.heeft("wolkrand", "rand")
	soes.set_meta("vel", "poes@dommel")
	komma.set_meta("vel", speler_maatje)
	for n: Node in [_boven, _achter, _sterren, maan, _dal, _hang, _duin, _vonken]: add_child(n)
	_duin.add_child(_zand)
	if op_wolk:
		_zand.hide()
		var diep_ := ColorRect.new()                       # onder de laatste brieven is het gewoon wit
		diep_.color = Color("e2ebf9")
		diep_.position = Vector2(0, 280)
		diep_.size = Vector2(BREED, 700)
		diep_.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_duin.add_child(diep_)
		_duin.add_child(_uit("rand"))
	else: _duin.add_child(Vel.sprite("duin"))
	for s: Sprite2D in [soes, komma]:
		s.centered = false
		_duin.add_child(s)
	soes.position = Vector2(46, STAAT + 28.0)
	komma.position = Vector2(230, STAAT + 28.0)
	if op_wolk: for q: Array in [["pluim#0", soes.position], ["pluim#1", komma.position]]:      # je zakt er een stukje in: twee bollen liggen voor hun poten
		var p := _uit(q[0])
		p.position = q[1] + Vector2(2, 3)
		_duin.add_child(p)
	_zand.position = Vector2(0, 73)

## Een plaat uit beeld/wolkrand: de wolk van papier.
func _uit(naam: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	Vel.zet(s, Platen.plaat("wolkrand", naam))
	return s

## Als er geen vel ligt zie je het strand voor het duin: ribbels, schelpen, en de pootjes van Soes en Komma die er langs liepen.
func _teken_zand() -> void:
	_zand.draw_rect(Rect2(0, 0, BREED, 700), Color("e2c290"))
	for y in range(6, 420, 5):
		var x := -20.0 + y * 37 % 53
		while x < BREED:
			var lang := 14.0 + (y * 13 + int(x)) % 29
			_zand.draw_rect(Rect2(roundf(x), y + roundf(2.0 * sin(x * 0.05 + y)), lang, 1), Color("d4b07c") if y % 3 else Color("eed3a4"))
			x += lang + 26.0 + (y * 7 + int(x)) % 41
	for q: Array in [["helm", 24, 52], ["helm", 250, 118], ["helm", 12, 214], ["schelp", 208, 44], ["zeester", 92, 96], ["hoorn", 176, 172], ["schelp", 60, 158], ["zeester", 226, 236], ["hoorn", 104, 262]]:
		var p := Platen.plaat("wolken", "zand/" + q[0])
		_zand.draw_texture(p.tex, Vector2(q[1], q[2]) + p.schuif)
	var poot := Platen.plaat("wolken", "zand/poot")
	for i in 22:
		var t := i / 21.0
		var m := Vector2(lerpf(-6.0, 276.0, t), 128.0 - 52.0 * t + 22.0 * sin(t * 5.0)) + Vector2(0, 7.0 if i % 2 else 0.0)
		_zand.draw_texture(poot.tex, (m + poot.schuif).round())

func leg(maat_: float, heel_: float) -> void:
	maat = maat_
	scale = Vector2(maat, maat)
	heel = heel_
	_achter.position.y = heel - 30.0 - 480.0
	_boven.size = Vector2(BREED, maxf(0.0, _achter.position.y + 1.0))
	for w in wolken: w.leg(maat)
	if groot != null: groot.maat = maat
	_process(0.0)

## Het duin schuift: tot de onderrand van het scherm, of zo ver omhoog dat er plaats is om te schrijven.
func schuif(naar: float) -> void:
	if Hoofd.rust or absf(diep - naar) < 1.0:
		diep = naar
		_process(0.0)
		return
	await create_tween().tween_property(self, "diep", naar, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).finished

## Waar wolk i hangt om uit te kiezen, en waar een ding dan hangt: elke wolk heeft een eigen rij.
func rij(i: int) -> float:
	var van := maxf(78.0 / maat, _boven_nu) + 2.0
	var tot := heel - DUIN - 48.0 - ballon - 8.0
	return van + (tot - van) * (i * 2 + 1) / 6.0

func _plek(i: int, bij := diep) -> Vector2:
	if _slot: return [Vector2(42, bij * 0.42), Vector2(228, bij * 0.42), Vector2(135, bij * 0.63)][i % 3]
	return Vector2([216, 46, 224][i % 3], rij(i % 3) + (bij - heel) * 1.4)

## Waar de grote wolk en het grote ding hangen, als er zoveel van de lucht te zien is.
func midden(bij := diep) -> Vector2: return Vector2(135, (bij - DUIN) * 0.5 + clampf((bij - 187.0) * 0.2, 0.0, 14.0))

func _process(delta: float) -> void:
	_t += delta
	_boven_nu = lerpf(_boven_nu, boven, 1.0 if Hoofd.rust else 1.0 - exp(-delta * 6.0))
	for i in wolken.size():
		var w := wolken[i]
		w.position = Vector2([82, 184, 90][i] + w.uit + sin(_t * 0.5 + i * 2.0) * 5.0, rij(i) - w.hoger + sin(_t * 0.8 + i) * 2.0).round()
	if is_instance_valid(_wijst) and _wijst in wolken and _wijst.visible and not Hoofd.rust:
		_wijst_t += delta
		_wijst.position.y -= roundf(absf(sin(_wijst_t * 3.0)) * 7.0)
		_wijst.modulate = Color.WHITE.lerp(Color(1.0, 0.84, 0.4), 0.55 + 0.35 * sin(_wijst_t * 4.0))      # warm, zoals het goede kaartje bij de race gloeit
		if fmod(_wijst_t, 1.2) < delta: _vonken.spat(_wijst.position, 8, 70.0)
	for i in dingen.size():
		var d := dingen[i]
		if d.has_meta("los"): continue
		d.wip = maxf(0.0, d.wip - delta * 2.2)
		d.position = (_plek(i) + Vector2(sin(_t * 0.4 + i * 1.3) * 4.0, sin(_t * 0.7 + i * 2.1) * 2.0 - 14.0 * sin(d.wip * PI))).round()
	if groot != null and not groot.has_meta("los"): groot.position = (midden() + Vector2(0, sin(_t * 0.9) * 1.6)).round()
	if not maan.has_meta("los"): maan.position = Vector2(135, diep * 0.33).round() if _slot else Vector2(158, minf(62.0, diep * 0.22)).round()
	if poes != null: poes.position = maan.position + Vector2(2, 6)
	_duin.position.y = roundf(diep - DUIN - 28.0)
	_wip += delta
	for wie: String in ["dommel", "komma"]: _pose(wie)

# ------------------------------------------------------------------ Soes en Komma

func wie(w: String) -> Sprite2D: return komma if w == "komma" else soes
## Wie iets zegt; "" = niemand.
func zegt(w: String) -> void:
	if w != _spreekt and w != "": _wip = 0.0
	_spreekt = w
func doe(w: String, houding: String, ms := 900) -> void: _houding[w] = [houding, Time.get_ticks_msec() + ms]

var soes_ligt := false                 ## ze denkt, met haar ogen dicht
func _pose(w: String) -> void:
	var s := wie(w)
	var h := "zit"
	if w == "dommel" and soes_ligt: h = "slaaptA" if fmod(_t, 2.4) < 1.2 else "slaaptB"
	elif _houding.has(w) and _houding[w][1] > Time.get_ticks_msec(): h = _houding[w][0]
	elif w == "komma": h = "praatA" if _spreekt == w and fmod(_wip, 0.36) < 0.18 else "rust"
	if s.get_meta("nu", "") != h:
		s.set_meta("nu", h)
		var delen: PackedStringArray = str(s.get_meta("vel")).split("@")
		Vel.zet(s, Kleren.of_gewoon("komma", delen[0], h, 3) if w == "komma" else Platen.dier(delen[0], h, 0, delen[1] if delen.size() > 1 else ""))
	s.position.y = STAAT + 28.0 - (2.0 if _spreekt == w and not soes_ligt and fmod(_wip, 0.36) < 0.18 and _wip < 1.6 else 0.0)

# ------------------------------------------------------------------ kiezen

func drijf_in(woorden: Array) -> void:
	for i in woorden.size():
		var w := Wolk.new(stof, i, woorden[i])
		wolken.append(w)
		_dal.add_child(w)
		w.leg(maat)
		if Hoofd.rust: continue
		w.uit = [-190.0, 190.0, -200.0][i]
		w.create_tween().tween_property(w, "uit", 0.0, 1.0 + i * 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_process(0.0)
	if not Hoofd.rust: await get_tree().create_timer(1.2).timeout

## Wolk i is gekozen: de andere drijven weg, het duin komt omhoog, en hij komt groot in beeld.
func kies(i: int, naar: float) -> void:
	var w := wolken[i]
	_vonken.spat(w.position, 14)
	for k in wolken.size():
		if k == i or Hoofd.rust: continue
		wolken[k].create_tween().tween_property(wolken[k], "uit", 210.0 * signf(wolken[k].position.x - 135.0), 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if not Hoofd.rust: await get_tree().create_timer(0.3).timeout
	var van := w.position
	zet_groot(w.woord, 0)
	w.hide()
	schuif(naar)
	if not Hoofd.rust:
		groot.set_meta("los", true)
		groot.position = van
		groot.scale = Vector2(0.45, 0.45)
		var tw := groot.create_tween().set_parallel()
		tw.tween_property(groot, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(groot, "position", midden(naar), 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await tw.finished
		groot.remove_meta("los")
	for q in wolken: q.queue_free()
	wolken.clear()

## De derde hint: deze wolk drijft hoger, en blijft wippen, gloeien en twinkelen tot het kind kiest.
var _wijst: Node2D
var _wijst_t := 0.0
func wijs(i: int) -> void:
	var w := wolken[i]
	_wijst = w
	_wijst_t = 0.0
	_vonken.spat(w.position, 16, 90.0)
	if Hoofd.rust: w.hoger = 14.0
	else: w.create_tween().tween_property(w, "hoger", 14.0, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func zet_groot(woord: String, af: int) -> void:
	if groot != null: groot.queue_free()
	groot = Groot.new(stof, woord)
	groot.af = af
	groot.maat = maat
	_hang.add_child(groot)
	_process(0.0)

## Waar letter i op het scherm komt.
func letter_vak(i: int) -> Rect2:
	return groot.get_global_transform() * groot.vak(i)

func gloei_woord() -> void:
	_vonken.spat(groot.position, 18, 90.0)
	if Hoofd.rust: return
	var tw := groot.create_tween()
	tw.tween_method(func(g: float) -> void:
		groot.golf = g
		groot.queue(), 0.0, 1.0, 0.7)
	await tw.finished

# ------------------------------------------------------------------ toveren

## De wolk draait om zichzelf, steeds sneller, en is dan het ding.
func tover() -> Ding:
	var van := groot.position
	var m := midden(heel)
	schuif(heel)
	var d := Ding.new(stof, groot.woord, false)
	d.position = m
	d.set_meta("los", true)
	d.hide()
	_hang.add_child(d)
	groot.leeg()
	if not Hoofd.rust:
		groot.set_meta("los", true)
		var klok := 0.0
		while klok < 1.0:
			klok = minf(1.0, klok + get_process_delta_time() / 1.15)
			var a := klok * klok * TAU * 2.25
			var g := lerpf(1.0, 0.62, klok)
			groot.scale = Vector2(g * maxf(0.06, absf(cos(a))), g * (1.0 + 0.12 * sin(klok * PI)))
			groot.position = van.lerp(m, minf(1.0, klok * 1.6)) - Vector2(0, sin(klok * PI) * 8.0)
			if randf() < 0.5: _vonken.spat(groot.position + Vector2(randf_range(-70, 70), randf_range(-36, 36)), 1, 30.0)
			await get_tree().process_frame
	groot.queue_free()
	groot = null
	d.show()
	_vonken.spat(m, 40, 130.0)
	Geluid.speel("tover")
	if not Hoofd.rust:
		d.scale = Vector2(0.1, 1.1)
		await d.create_tween().tween_property(d, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).finished
	return d

## Het kunstje: twee keer heen en weer, met zijn geluid.
func kunstje(d: Ding, tel := 0.3) -> void:
	Geluid.speel(KLINKT[d.woord])
	if Hoofd.rust: return
	for k in [1, 2, 1, 2, 1, 0]:
		d.beeld(k)
		await _rust(tel)

## Het woord komt klein onder de letters te staan.
func spiek() -> void:
	if groot == null or groot.spiek > 0.0: return
	if Hoofd.rust: groot.spiek = 1.0
	else: groot.create_tween().tween_property(groot, "spiek", 1.0, 0.8).from(0.01)

## In het slot valt er niets te doen: na een tik gaat wat er nog komt vier keer zo snel.
func maak_haast() -> void:
	_haast = 4.0
	for t in _loopt: if t.is_valid(): t.set_speed_scale(_haast)

func _tween(n: Node) -> Tween:
	_loopt = _loopt.filter(func(t: Tween) -> bool: return t.is_valid())
	_loopt.append(n.create_tween())
	_loopt[-1].set_speed_scale(_haast)
	return _loopt[-1]

func _rust(s: float) -> void:
	var t := _tween(self)
	t.tween_interval(s)
	await t.finished

## Dit wilde Soes zien: van plezier maakt het ding een rondje door de lucht, met een staart van sterren.
func rondje(d: Ding) -> void:
	Geluid.speel("gelukt", -4.0)
	if Hoofd.rust: return
	var m := d.position
	var klok := 0.0
	while klok < 1.0:
		klok = minf(1.0, klok + get_process_delta_time() / 1.3)
		var a := (0.5 - 0.5 * cos(klok * PI)) * TAU
		d.position = (m + Vector2(sin(a) * 52.0, (cos(a) - 1.0) * 34.0)).round()
		_vonken.spat(d.position + Vector2(randf_range(-40, 40), randf_range(-24, 24)), 1, 24.0)
		await get_tree().process_frame

## Het duin komt omhoog om te praten; het ding zakt niet achter het duin maar schuift mee.
func praat(d: Ding, naar: float) -> void:
	if not Hoofd.rust: d.create_tween().tween_property(d, "position", midden(naar), 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	else: d.position = midden(naar)
	await schuif(naar)

## Klaar met kijken: hij wordt klein en drijft naar zijn plek aan de lucht.
func hang_op(d: Ding) -> void:
	dingen.append(d)
	schuif(heel)
	if not Hoofd.rust:
		var tw := d.create_tween().set_parallel()
		tw.tween_property(d, "scale", Vector2(0.5, 0.5), 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(d, "position", _plek(dingen.size() - 1, heel), 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		await tw.finished
	d.klein()
	d.remove_meta("los")

## Na herladen: wat er al hing hangt er weer.
func hing_al(woorden: Array) -> void:
	for w: String in woorden:
		var d := Ding.new(stof, w, true)
		dingen.append(d)
		_hang.add_child(d)

## Een tik op de lucht: een ding springt op en laat zich horen, en verder valt er een ster.
func tik(m: Vector2) -> void:
	for d in dingen:
		if not Rect2(d.position - Vector2(34, 26), Vector2(68, 52)).has_point(m): continue
		d.wip = 1.0
		_vonken.spat(d.position, 8)
		Geluid.speel(KLINKT[d.woord])
		return
	_vonken.val(m)
	Geluid.toon("tinkel", 12 - int(m.y / 40.0), -14.0)

# ------------------------------------------------------------------ het slot

## Een voor een langs de maan, in het zilver; daarna hangen ze om haar heen.
func optocht() -> void:
	if not Hoofd.rust:
		maan.set_meta("los", true)
		var m := Vector2(135, heel * 0.36).round()
		var groei := _tween(maan).set_parallel()
		groei.tween_property(maan, "position", m, 0.9).set_trans(Tween.TRANS_SINE)
		groei.tween_property(maan, "scale", Vector2(1.97, 1.97), 0.9).set_trans(Tween.TRANS_SINE)
		await groei.finished
		maan.scale = Vector2.ONE
		Vel.zet(maan, Platen.plaat("wolken", "maan_groot"))
		for d in dingen:
			d.set_meta("los", true)
			_tween(d).tween_property(d, "position", Vector2(-80, m.y + 20.0), 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		await _rust(0.7)
		for d in dingen:
			d.beeld(0)
			var heen := _tween(d).set_parallel()
			heen.tween_property(d, "position", m, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			heen.tween_property(d, "modulate", Color(0.86, 0.92, 1.12), 0.8)
			await heen.finished
			_vonken.spat(m, 26, 110.0)
			await kunstje(d, 0.16)
			var weg := _tween(d)
			weg.tween_property(d, "position", Vector2(350, m.y - 24.0), 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			await _rust(0.45)
		await _rust(0.5)
	for d in dingen:
		d.modulate = Color.WHITE
		d.klein()
	_slot = true

## Het duin komt omhoog en alles hangt om de maan.
func rond_de_maan(naar: float) -> void:
	schuif(naar)
	if Hoofd.rust: return
	for i in dingen.size(): dingen[i].create_tween().tween_property(dingen[i], "position", _plek(i, naar), 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	Vel.zet(maan, Platen.plaat("wolken", "maan"))
	maan.scale = Vector2(1.97, 1.97)
	var tw := _tween(maan).set_parallel()
	tw.tween_property(maan, "position", Vector2(135, naar * 0.33).round(), 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(maan, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE)
	await tw.finished
	_haast = 1.0
	maan.remove_meta("los")
	for d in dingen: d.remove_meta("los")

## Uit haar dutje stijgen plukjes op, en boven voor de maan zijn die samen een slapende poes.
func droom() -> void:
	soes_ligt = true
	var m := maan.position + Vector2(2, 6)
	var plukken: Array[Sprite2D] = []
	if not Hoofd.rust:
		for i in 3:
			var q := Vel.sprite("%s/pluk#%d" % [stof, i])
			q.position = soes.position + _duin.position + Vector2(14, -20)
			q.scale = Vector2(0.4, 0.4)
			_hang.add_child(q)
			Geluid.speel("snurk", -8.0)
			var tw := _tween(q).set_parallel()
			tw.tween_property(q, "position:x", m.x - 14.0 + i * 14.0, 1.3).set_trans(Tween.TRANS_SINE)
			tw.tween_property(q, "position:y", m.y, 1.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_property(q, "scale", Vector2.ONE, 1.3)
			plukken.append(q)
			await _rust(0.55)
		await _rust(1.0)
	for q in plukken: q.queue_free()
	poes = Vel.sprite(stof + "/poes#0")
	_hang.add_child(poes)
	_process(0.0)
	_vonken.spat(m, 20)
	Geluid.speel("poef", -6.0)
	if Hoofd.rust: return
	var adem := poes.create_tween().set_loops()
	for k in [1, 0]:
		adem.tween_interval(1.1)
		adem.tween_callback(func() -> void: Vel.zet(poes, Platen.plaat("wolken", "%s/poes#%d" % [stof, k])))
