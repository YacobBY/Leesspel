# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://schermen/praatlijn/toneel.gd"
## Rem luistert, bij de trein op het perron. Hij doet precies wat hij hoort. Alles schuift over het spoor met `_rij`: voxels naar voren (de boom), min is
## naar achteren (de tunnel in). Wat over de tunnelmond valt is dezelfde achtergrond nog eens, met een gat waar de opening is.

const TREIN := Vector2(190, 227)                 ## voetpunt van de loc
const RAAM := Vector2(229, 184)
const PIJP := Vector2(166, 170)
const BOOM := Vector2(128, 258)
const SCHEMER := Color(0.84, 0.79, 0.90)         ## late middag, onder de boom
const PLEK := KERN + Vector2(247, 126)           ## hier staat Rem
const HOORN := KERN + Vector2(217, 131)

## Waar de camera kijkt bij elke grap: midden (vanaf KERN), hoeveel dichterbij.
const BLIK := {"terug_1": [Vector2(140, 96), 1.25], "lamp_1": [Vector2(92, 110), 1.3], "niets": [Vector2(226, 112), 1.6], "stok_terug": [Vector2(238, 106), 1.4], "stok_vooruit": [Vector2(108, 108), 1.25],
	"bots": [Vector2(100, 104), 1.25], "tunnel": [Vector2(214, 72), 1.35], "stoklamp": [Vector2(222, 104), 1.6], "stok_kaal": [Vector2(226, 112), 1.6], "eraf": [Vector2(100, 104), 1.4],
	"fel": [Vector2(110, 104), 1.2], "kuiken": [Vector2(196, 92), 1.35]}

var rem: Pop
var _trein := Node2D.new()
var _raam: Sprite2D
var _lampen: Array[Sprite2D] = []
var _licht := Node2D.new()
var _boom: Sprite2D
var _hoorn: Sprite2D
var _kuiken: Sprite2D
var _stok: Sprite2D
var _los: Array[Node] = []                       ## ligt er zolang deze grap duurt
var _ogen := Node2D.new()
var _glans: Array[Vector2] = []                  ## lampen die niet meer op de loc zitten
var _aan := 0                                    ## zoveel lampen branden er
var _nu := ""
var _rij := 0.0:
	set(w):
		_rij = w
		_trein.position = Vector2(-2, 1) * roundf(w * 2.0) * 0.5
		_trein.modulate = Color.WHITE.lerp(Color(0.30, 0.27, 0.44), clampf((-w - 34.0) / 40.0, 0.0, 1.0))
		_trein.visible = w > -104.0

func bouw_luisteraar() -> void:
	if donker: modulate = SCHEMER
	add_child(_trein)
	_trein.add_child(beeldje("wagon", TREIN + Vector2(70, -35)))
	_trein.add_child(beeldje("loc", TREIN))
	_raam = beeldje("raam/0", TREIN)
	_raam.hide()
	_trein.add_child(_raam)
	for i in 2:
		_lampen.append(beeldje("lamp%d/0" % (i + 1), TREIN))
		_trein.add_child(_lampen[i])
	_kuiken = beeldje("kuiken/0", TREIN + Vector2(24, -67))
	_trein.add_child(_kuiken)
	add_child(_ogen)
	_ogen.draw.connect(func() -> void:
		if int(_t * 10.0) % 23 < 2: return
		for x: int in [-5, 3]: _ogen.draw_rect(Rect2(316 + x, 155, 3, 4), Color("fffdf6")))
	_ogen.hide()
	var voor := Node2D.new()
	voor.draw.connect(func() -> void:
		var punten := PackedVector2Array()
		for i in 25:
			var h := PI - PI * i / 24.0
			punten.append(_vlak(12.5 * cos(h), 16.0 + 12.5 * sin(h)))
		punten.append_array([_vlak(12.5, -3), _vlak(45, -3), Vector2(405, 0), Vector2(punten[0].x, 0)])
		var uv := PackedVector2Array()
		for q in punten: uv.append(q / MAAT)
		voor.draw_colored_polygon(punten, Color.WHITE, uv, (get_child(0) as Sprite2D).texture))
	add_child(voor)
	_licht.draw.connect(_teken_licht)
	_licht.material = CanvasItemMaterial.new()
	(_licht.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_boom = beeldje("boom/0", BOOM)
	add_child(_boom)
	add_child(_licht)
	_hoorn = beeldje("hoorn", HOORN)
	_hoorn.scale.x = -1.0
	add_child(_hoorn)
	rem = _pop("rem", PLEK, 3)
	_stok = beeldje("stok", Vector2.ZERO)
	_stok.hide()
	add_child(_stok)

## Een punt op de muur van de tunnel: x langs de muur, y omhoog, in voxels.
static func _vlak(x: float, y: float) -> Vector2:
	return Vector2(316.0 + 2.0 * x, 160.0 + x - 2.0 * y)

func luisteraar() -> Pop: return rem
func hoor() -> Vector2: return HOORN + Vector2(-5, -35)
func mond() -> Vector2: return PLEK + Vector2(-6, -46)

func aan() -> void:
	super()
	rem.doe("luister")
	if Hoofd.rust: return
	var t := _hoorn.create_tween()
	for i in 4: t.tween_property(_hoorn, "rotation", 0.12 * (1 if i % 2 == 0 else -1), 0.05)
	t.tween_property(_hoorn, "rotation", 0.0, 0.08)
	await wacht(0.75)

# ------------------------------------------------------------------ wat hij doet

func toon(naam: String, merk: Array, _zin: Dictionary) -> void:
	_nu = naam
	var keer := 2 if "meer" in merk else 1
	if BLIK.has(naam): kijk(BLIK[naam][0], BLIK[naam][1])
	match naam:
		"terug_1": await _terug()
		"lamp_1":
			await _in_loc()
			await _lamp_aan(1)
			rem.position = PLEK
		"niets": await _niets()
		"stok_terug": await _rijdt(PLEK + Vector2(40, -20), true)
		"stok_vooruit": await _rijdt(BOOM + Vector2(12, 0), false)
		"bots": await _bots(keer)
		"tunnel": await _tunnel()
		"stoklamp": await _stoklamp(keer)
		"stok_kaal": await _stok_kaal()
		"eraf": await _eraf(keer)
		"fel":
			await _in_loc()
			await _lamp_aan(2)
			Geluid.speel("tover")
			modulate = Color.WHITE
			flits(0.9, 0.35)
			for d: Pop in bezet: if d != null: d.even("knipper", 1.6)
			await wacht(0.8)
			flits(0.42, 0.5)
		"kuiken": await _kuikentje()

func _terug() -> void:
	await _in_loc()
	Geluid.speel("stoom")
	stoom(PIJP, 3)
	_tril(_trein, 1.0, 5)
	await wacht(0.35)
	for i in 3:                                     # puf, puf, puf: elke keer een stukje, zwaar op gang en zacht tot stilstand
		Geluid.speel("tsjoek")
		stoom(PIJP + _trein.position, 2, 2)
		await _glij(-5.6 * (i + 1), 0.4, Tween.TRANS_QUAD, Tween.EASE_OUT)
		if i == 0: _boom_wipt(6.0)
	Geluid.speel("rem_los")                          # en stop: hij veert nog even na
	beef(2.5)
	await _glij(-18.0, 0.14, Tween.TRANS_QUAD, Tween.EASE_OUT)
	await _glij(-16.8, 0.3, Tween.TRANS_BACK, Tween.EASE_OUT)
	blaadjes(BOOM + Vector2(0, -30), 10)
	_boom_wipt(9.0)
	Geluid.speel("gelukt")
	sterren(BOOM + Vector2(0, -34), 8)
	await wacht(0.3)
	kijk()
	await _uit_loc()
	rem.doe("juich")
	await wacht(0.6)

func _lamp_aan(n: int) -> void:
	for i in n:
		await wacht(0.25)
		Geluid.speel("lamp")
		wissel(_lampen[i], "lamp%d/1" % (i + 1))
		_aan = i + 1
		if not Hoofd.rust:
			_licht.modulate.a = 0.0
			create_tween().tween_property(_licht, "modulate:a", 1.0, 0.3)
		sterren(TREIN + Vector2(-44 + i * 20, -32 + i * 10), 5)
	_licht.queue_redraw()
	if _nu == "lamp_1":
		Geluid.speel("gelukt")
		_boom_wipt(4.0)
		sterren(BOOM + Vector2(0, -34), 8)
		await wacht(0.6)
		kijk()
		await _uit_loc()
		rem.doe("juich")
		await wacht(0.5)

func _teken_licht() -> void:
	for g in _glans: for r: float in [26.0, 17.0, 9.0]: _licht.draw_circle(g, r, Color(0.20, 0.17, 0.08))
	for i in _aan:
		var van := TREIN + Vector2(-46 + i * 20, -30 + i * 10)
		for k in 3:                                     # drie banen licht in elkaar, over de boom heen
			var b := 1.0 - k * 0.28
			var baan := PackedVector2Array([van])
			for q in 9: baan.append(van + Vector2.from_angle(lerpf(2.18 - 0.62 * b, 2.18 + 0.62 * b, q / 8.0)) * (84.0 - k * 6.0))
			_licht.draw_colored_polygon(baan, Color(0.26, 0.21, 0.08))
		for r: float in [13.0, 8.0]: _licht.draw_circle(van, r, Color(0.30, 0.26, 0.14))

## Heel netjes niets. Er valt een blad op zijn pet, en ook dan niet.
func _niets() -> void:
	rem.doe("niets")
	rem.plet(0.10)
	Geluid.speel("tiktak")
	var b := beeldje("blaadje/0", PLEK + Vector2(-14, -130))
	_los.append(b)
	add_child(b)
	if Hoofd.rust:
		b.position = PLEK + Vector2(-7, -47)
		return
	var t := create_tween()
	t.tween_method(func(q: float) -> void: b.position = (PLEK + Vector2(-7.0 + sin(q * 9.0) * 14.0 * (1.0 - q), -130.0 + 83.0 * q)).round(), 0.0, 1.0, 1.5)
	await t.finished
	await wacht(0.7)

## Op de stok, als op een stokpaard. `om` = achteruit: hij kijkt nog naar voren, en gaat de andere kant op.
func _rijdt(naar: Vector2, om: bool) -> void:
	await _krijgt_stok()
	rem.doe("rijdt")
	var van := rem.position
	var n := 6 if om else 8
	for i in n:
		if Hoofd.rust: break
		Geluid.speel("hoeven")
		await _hup(van.lerp(naar, float(i + 1) / n), 9.0, 0.2)
	rem.position = naar
	if om: return
	Geluid.speel("blaadjes")                       # recht de kruin in
	beef(2.0)
	_boom_wipt(8.0)
	blaadjes(BOOM + Vector2(0, -34), 22)
	move_child(rem, _boom.get_index())
	rem.position = BOOM + Vector2(8, -16)
	_stok.hide()
	await wacht(0.5)

func _krijgt_stok() -> void:
	Geluid.speel("plop")
	_stok.show()
	_stok.rotation = -0.35
	rem.plet(0.14)
	rem.doe("kijkt")
	_houd_stok()
	await wacht(0.45)

func _houd_stok() -> void:
	match rem.houding:
		"kijkt": _stok.position = rem.position + rem.lijf.position + Vector2(-8, -12)
		"rijdt":
			_stok.position = rem.position + rem.lijf.position + Vector2(-6, -9)
			_stok.rotation = -0.42

func _hup(naar: Vector2, hoog: float, s: float) -> void:
	var van := rem.position
	var t := create_tween()
	t.tween_method(func(q: float) -> void: rem.position = (van.lerp(naar, q) - Vector2(0, sin(q * PI) * hoog)).round(), 0.0, 1.0, s)
	await t.finished

## Vooruit, tegen de boom. Hij neemt eerst een aanloopje.
func _bots(keer: int) -> void:
	await _in_loc()
	for i in keer:
		Geluid.speel("tsjoek")
		stoom(PIJP, 2, 2)
		await _glij(-9.0, 0.42, Tween.TRANS_QUAD, Tween.EASE_OUT)
		await wacht(0.12)
		await _glij(4.5, 0.26, Tween.TRANS_QUAD, Tween.EASE_IN)
		Geluid.speel("bonk")
		Geluid.speel("blaadjes")
		beef(7.0)
		blaadjes(BOOM + Vector2(4, -34), 34, 38.0)
		sterren(TREIN + Vector2(-60, -6), 7)
		_boom_wipt(14.0)
		tokkel(130.0)
		for d: Pop in bezet: if d != null: d.even("schrik", 0.7)
		for d: Pop in bezet: if d != null: d.hup(9.0)
		_kuiken_hup(16.0)
		await _glij(0.0, 0.6, Tween.TRANS_BACK, Tween.EASE_OUT)
	kijk(BLIK["niets"][0], 1.5)
	await _uit_loc()
	rem.doe("schrik")
	await wacht(0.5)

## Te ver: de hele trein de tunnel in. Dan is het even stil.
func _tunnel() -> void:
	await _in_loc()
	Geluid.speel("stoom")
	for i in 2:
		Geluid.speel("tsjoek")
		stoom(PIJP + _trein.position, 2, 2)
		await _glij(-7.0 * (i + 1), 0.36, Tween.TRANS_QUAD, Tween.EASE_OUT)
	Geluid.speel("tsjoek")
	await _glij(-110.0, 1.1, Tween.TRANS_QUAD, Tween.EASE_IN)
	stoom(_vlak(0, 14), 4, 2)
	await wacht(0.4)
	Geluid.speel("verre_hoorn")
	_ogen.show()
	await wacht(0.7)

func _stoklamp(keer: int) -> void:
	await _krijgt_stok()
	Geluid.speel("touw")
	rem.doe("schroef")
	_stok.position = PLEK + Vector2(-10, -14)
	await wacht(0.7)
	rem.doe("hoog")
	rem.hup(6.0)
	_stok.rotation = -PI * 0.5
	_stok.position = PLEK + Vector2(-19, -42)
	for i in keer:
		var l := beeldje("lamp_los_aan", _stok.position + Vector2(-3 + i * 11, -17 + i * 7))
		_los.append(l)
		add_child(l)
		_glans.append(l.position + Vector2(-2, -6))
		_licht.queue_redraw()
		Geluid.speel("lamp")
		sterren(l.position, 6)
		await wacht(0.3)
	await wacht(0.4)

func _stok_kaal() -> void:
	await _krijgt_stok()
	for i in 3:
		if not Hoofd.rust: _stok.create_tween().tween_property(_stok, "rotation", _stok.rotation + PI, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Geluid.speel("zoef")
		rem.plet(0.07)
		await wacht(0.55)

## Hij schroeft de lamp van de loc, en legt hem netjes neer.
func _eraf(keer: int) -> void:
	for i in keer:
		var bij := TREIN + Vector2(-26 + i * 20, 22 + i * 10)
		await rem.sprong(bij, 34.0, 0.45 if i == 0 else 0.3)
		rem.kijkt = 3
		rem.doe("schroef")
		for k in 3:
			Geluid.speel("knars")
			_tril(_lampen[i], 1.0, 2)
			await wacht(0.26)
		Geluid.speel("plop")
		_lampen[i].hide()
		var l := beeldje("lamp_los", TREIN + Vector2(-44 + i * 20, -22 + i * 10))
		_los.append(l)
		add_child(l)
		rem.doe("legt")
		var naar := bij + Vector2(-34, 12)
		if Hoofd.rust: l.position = naar
		else:
			var van := l.position
			var t := create_tween()
			t.tween_method(func(q: float) -> void: l.position = van.lerp(naar, q) - Vector2(0, sin(q * PI) * 16.0), 0.0, 1.0, 0.36)
			await t.finished
		Geluid.speel("tik")
	rem.doe("rust")
	await wacht(0.3)

## Rem zoekt een kuiken, links en rechts. Op het dak kijkt er een op.
func _kuikentje() -> void:
	rem.doe("kijk")
	for i in 3:
		rem.kijkt = 0 if i % 2 == 0 else 3
		rem.plet(0.06)
		await wacht(0.3)
	Geluid.speel("piep")
	for i in 2:
		_kuiken_hup(10.0)
		await wacht(0.32)

func _kuiken_hup(hoog: float) -> void:
	wissel(_kuiken, "kuiken/1")
	if Hoofd.rust: return
	var y := TREIN.y - 67.0
	var t := _kuiken.create_tween()
	t.tween_property(_kuiken, "position:y", y - hoog, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(_kuiken, "position:y", y, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func kuikenmond() -> Vector2: return TREIN + Vector2(24, -86) + _trein.position

# ------------------------------------------------------------------ en weer terug

func herstel() -> void:
	_kuiken_rust()
	match _nu:
		"terug_1", "lamp_1": return                 # dat blijft zo
		"tunnel":
			_ogen.hide()
			Geluid.speel("tsjoek")
			if not Hoofd.rust: _rij = -90.0
			await _glij(0.0, 1.5, Tween.TRANS_QUAD, Tween.EASE_OUT)
			await _uit_loc()
		"fel":
			flits(0.0, 0.4)
			if donker: modulate = SCHEMER
			Geluid.speel("lamp")
			await _uit_loc()
		"stok_terug":
			if not Hoofd.rust: for i in 4:
				Geluid.speel("hoeven")
				await _hup(rem.position.lerp(PLEK, (i + 1) / 4.0), 8.0, 0.16)
		"stok_vooruit":
			move_child(rem, _stok.get_index() - 1)
			blaadjes(BOOM + Vector2(0, -30), 8)
			rem.doe("juich")
			Geluid.speel("zwiep")
			await rem.sprong(PLEK, 60.0, 0.55)
		"eraf":
			for i in _los.size():
				if i < 2: _lampen[i].show()
			if rem.position != PLEK: await rem.sprong(PLEK, 34.0, 0.4)
	for l in _los: l.queue_free()
	_los.clear()
	_stok.hide()
	_aan = 0
	_glans.clear()
	for i in 2:
		_lampen[i].show()
		wissel(_lampen[i], "lamp%d/0" % (i + 1))
	_licht.queue_redraw()
	rem.position = PLEK
	rem.show()
	rem.kijkt = 3
	rem.doe("rust")
	_nu = ""

func _kuiken_rust() -> void:
	wissel(_kuiken, "kuiken/0")

# ------------------------------------------------------------------ hulpjes

func _in_loc() -> void:
	rem.doe("juich")
	Geluid.speel("zwiep")
	if not Hoofd.rust:
		create_tween().tween_property(rem, "scale", Vector2.ONE * 0.42, 0.4).set_ease(Tween.EASE_IN)
		await rem.sprong(RAAM + _trein.position + Vector2(0, 8), 30.0, 0.4)
	rem.hide()
	rem.scale = Vector2.ONE
	_raam.show()
	Geluid.speel("deur_dicht")
	_tril(_trein, 1.0, 1)

func _uit_loc() -> void:
	rem.position = RAAM + _trein.position + Vector2(0, 8)
	_raam.hide()
	rem.show()
	rem.kijkt = 3
	rem.doe("juich")
	if not Hoofd.rust:
		rem.scale = Vector2.ONE * 0.42
		create_tween().tween_property(rem, "scale", Vector2.ONE, 0.3)
	await rem.sprong(PLEK, 24.0, 0.36)
	rem.plet(0.16)

func _glij(naar: float, s: float, soort: int, kant: int) -> void:
	if Hoofd.rust:
		_rij = naar
		return
	var t := create_tween()
	t.tween_property(self, "_rij", naar, s).set_trans(soort).set_ease(kant)
	await t.finished

func _tril(n: Node2D, k: float, keer: int) -> void:
	if Hoofd.rust: return
	var y := n.position.y
	var t := n.create_tween()
	for i in keer:
		t.tween_property(n, "position:y", y - k, 0.05)
		t.tween_property(n, "position:y", y, 0.05)

func _boom_wipt(k: float) -> void:
	if Hoofd.rust: return
	wissel(_boom, "boom/1")
	var t := _boom.create_tween()
	t.tween_property(_boom, "position:y", BOOM.y - k, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(_boom, "rotation", -0.03 * k / 6.0, 0.10)
	t.tween_property(_boom, "position:y", BOOM.y, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(_boom, "rotation", 0.012 * k / 6.0, 0.12)
	t.tween_property(_boom, "rotation", 0.0, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void: wissel(_boom, "boom/0"))

func leef() -> void:
	super()
	if _trein.visible and randf() < 0.7: stoom(PIJP + _trein.position, 1, 1)
	if rem.houding == "rust" and randf() < 0.4: rem.even(["luister", "kijk"].pick_random(), 1.2)

func _process(delta: float) -> void:
	super(delta)
	if _stok.visible and rem.houding in ["kijkt", "rijdt"]: _houd_stok()
	if _raam.visible: wissel(_raam, "raam/%d" % (1 if fmod(_t, 3.1) < 0.14 else 0))
	if _ogen.visible: _ogen.queue_redraw()
