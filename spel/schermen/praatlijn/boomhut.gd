# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://schermen/praatlijn/toneel.gd"
## Tjilp luistert, op zijn tak boven de boomhut. Hij oefent met een bal; bij het vrije spelen (`doet`) krijgt hij waar de zin over gaat.

const PLEK := KERN + Vector2(212, 107)
const HOORN := KERN + Vector2(160, 105)
const HAND := Vector2(-19, -14)                  ## zo houdt hij iets vast, naast zich
const MAAN := KERN + Vector2(78, 36)
const HOED := Vector2(-1, -45)

var tjilp: Pop
var _maan: Sprite2D
var _bal: Sprite2D
var _hoorn: Sprite2D
var _ding: Sprite2D
var _nu := ""
var _bij_maan := 0
var _weg := false                                ## de bal is er even niet

func bouw_luisteraar() -> void:
	_maan = beeldje("maan", MAAN)
	_maan.modulate = Color(1, 1, 1, 0.82)
	add_child(_maan)
	_hoorn = beeldje("hoorn", HOORN)
	_hoorn.scale.x = -1.0
	_hoorn.region_enabled = false
	add_child(_hoorn)
	tjilp = _pop("vogel", PLEK, 3)
	_ding = beeldje("stok", Vector2.ZERO)
	_ding.hide()
	add_child(_ding)
	_bal = beeldje("bal", PLEK + HAND)
	add_child(_bal)

func voor_paal(n: Node2D, i: int) -> void:
	n.add_child(beeldje("kruin/%d" % (i % 3), Vector2(4, 16)))

func luisteraar() -> Pop: return tjilp
func hoor() -> Vector2: return HOORN + Vector2(-5, -35)
func mond() -> Vector2: return PLEK + Vector2(-4, -40)

## Bij het vrije spelen heeft hij de bal niet nodig.
func zonder_bal() -> void:
	_bal.hide()

func aan() -> void:
	super()
	tjilp.doe("kijk")
	tjilp.hup(6.0)
	await wacht(0.5)

func toon(naam: String, merk: Array, zin: Dictionary) -> void:
	_nu = naam
	if naam in ["stok", "beneden"]: kijk(Vector2(190, 100), 1.6)
	elif naam == "maan" or "maan" in merk: kijk(Vector2(140, 74), 1.3)
	else: kijk(Vector2(190, 88), 1.5)
	match naam:
		"wacht":
			tjilp.doe("draagt")
			for i in 2:
				tjilp.kijkt = 0 if i == 0 else 3
				tjilp.hup(3.0)
				await wacht(0.45)
			tjilp.doe("rust")
		"stok": await _gooi_stok()
		"houdt": await _houdt()
		"omhoog": await _omhoog()
		"maan": await _naar_de_maan(_bal)
		"beneden": await _gooi(_bal)
		"doet": await _doet(merk, str(zin.get("id", "")).get_slice("_", 2))

func herstel() -> void:
	tjilp.kijkt = 3
	tjilp.doe("rust")
	_ding.hide()
	_ding.scale = Vector2.ONE
	_ding.rotation = 0.0
	if _nu in ["maan", "beneden"] or _weg:             # hij heeft er nog een, onder zijn hoed
		_weg = false
		_bal.show()
		_bal.scale = Vector2.ONE
		_bal.position = PLEK + HOED
		Geluid.speel("kurk")
		tjilp.plet(0.12)
		await _boog(_bal, PLEK + HAND, 16.0, 0.3)
	_bal.rotation = 0.0
	_bal.position = PLEK + HAND
	_nu = ""

func leef() -> void:
	super()
	if tjilp.houding == "rust" and randf() < 0.4: tjilp.even(["kijk", "wuif"].pick_random(), 1.0)

# ------------------------------------------------------------------ met de bal

func _gooi_stok() -> void:
	Geluid.speel("plop")
	_ding.show()
	wissel(_ding, "stok")
	_ding.position = PLEK + HAND + Vector2(-4, -8)
	tjilp.doe("wijs")
	tjilp.plet(0.1)
	await wacht(0.45)
	tjilp.doe("juich")
	Geluid.speel("zwiep")
	await _stuitert(_ding, 3.0)

func _gooi(s: Sprite2D) -> void:
	tjilp.doe("juich")
	Geluid.speel("zwiep")
	await _stuitert(s, 2.0)
	s.hide()

## Naar beneden, en de camera gaat mee: hij stuitert twee keer op de kruinen, en dan pas zakt hij erin.
func _stuitert(s: Sprite2D, draai: float) -> void:
	var op_ := KERN + Vector2(212, 204)                 # rechts van de paal, dan zie je hem gaan
	kijk(Vector2(190, 172), 1.6, 0.8)
	await _val(s, op_, draai)
	var hier := op_
	for h: Array in [[Vector2(18, 16), 44.0, 0.44], [Vector2(14, 12), 20.0, 0.3]]:
		Geluid.speel("boing")
		blaadjes(hier + Vector2(0, -6), 9, 14.0)
		if not Hoofd.rust: s.create_tween().tween_property(s, "rotation", s.rotation - PI, h[2])
		await _boog(s, hier + h[0], h[1], h[2])
		hier += h[0]
	Geluid.speel("blaadjes")
	blaadjes(hier + Vector2(0, -4), 14, 18.0)
	if not Hoofd.rust:
		var t := s.create_tween()
		t.tween_property(s, "position:y", hier.y + 12.0, 0.4).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(s, "modulate:a", 0.0, 0.4)
		await t.finished
	s.hide()
	s.modulate.a = 1.0
	await wacht(0.25)

## Heel netjes vast, met twee vleugels, en hij doet echt niets.
func _houdt() -> void:
	tjilp.doe("zit")
	tjilp.kijkt = 0
	if not Hoofd.rust: _bal.create_tween().tween_property(_bal, "position", PLEK + Vector2(2, -13), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else: _bal.position = PLEK + Vector2(2, -13)
	Geluid.speel("tiktak")
	var b := beeldje("blaadje/1", PLEK + Vector2(-6, -120))
	add_child(b)
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_method(func(q: float) -> void: b.position = (PLEK + Vector2(-2.0 + sin(q * 9.0) * 14.0 * (1.0 - q), -120.0 + 76.0 * q)).round(), 0.0, 1.0, 1.4)
		await t.finished
		await wacht(0.6)
	b.queue_free()

## Recht omhoog, en dan is het even stil. Au.
func _omhoog() -> void:
	tjilp.doe("juich")
	Geluid.speel("schuiffluit_op")
	var top := Vector2(PLEK.x - 1.0, -30.0)
	if not Hoofd.rust:
		var t := create_tween()
		t.tween_property(_bal, "position", top, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await t.finished
		tjilp.doe("kijk")
		await wacht(0.7)
		Geluid.speel("schuiffluit_neer")
		t = create_tween()
		t.tween_property(_bal, "position", PLEK + HOED, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await t.finished
	Geluid.speel("stuiter")
	tjilp.gewicht = 2.4
	tjilp.plet(0.26)
	tjilp.gewicht = 1.0
	tjilp.doe("schrik")
	sterren(PLEK + HOED, 7)
	beef(2.0)
	await _boog(_bal, PLEK + HAND, 26.0, 0.42)
	tjilp.doe("sip")
	await wacht(0.3)

func _naar_de_maan(s: Sprite2D) -> void:
	tjilp.doe("juich")
	tjilp.hup(8.0)
	Geluid.speel("schuiffluit_op")
	if not Hoofd.rust:
		var van := s.position
		var naar := MAAN + Vector2(10, 5)
		var t := create_tween()
		t.tween_method(func(q: float) -> void:
			s.position = van.lerp(naar, q) + Vector2(0, -sin(q * PI) * 46.0)
			s.scale = Vector2.ONE * lerpf(1.0, 0.3, q)
			s.rotation = q * 9.0, 0.0, 1.0, 1.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await t.finished
		var m := _maan.create_tween()
		m.tween_property(_maan, "scale", Vector2(1.14, 0.88), 0.07)
		m.tween_property(_maan, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	Geluid.speel("ster")
	sterren(MAAN, 9)
	if _bij_maan < 7:                                # daar blijft het liggen; wie veel stuurt maakt de maan vol
		var stip := beeldje(str(s.get_meta("naam")), MAAN + Vector2(10, 5).rotated(_bij_maan * 2.4) * (1.0 - _bij_maan * 0.08))
		stip.scale = Vector2.ONE * 0.3
		add_child(stip)
		move_child(stip, _maan.get_index() + 1 + _bij_maan)
		_bij_maan += 1
	s.hide()
	tjilp.doe("kijk")
	await wacht(0.5)

# ------------------------------------------------------------------ onzin: alles wat het kind maar stuurt

func _doet(merk: Array, wat: String) -> void:
	var naam := "ding/" + wat
	if "stok" in merk: naam = "stok"
	elif "lekker" in merk: naam = "koek"
	elif not Platen.heeft("lijn", naam): naam = "bal"
	wissel(_ding, naam)
	_ding.scale = Vector2.ONE
	_ding.rotation = 0.0
	_ding.position = PLEK + HAND + Vector2(-4, -6)
	_ding.show()
	Geluid.speel("plop")
	if not Hoofd.rust:
		_ding.scale = Vector2.ONE * 0.2
		_ding.create_tween().tween_property(_ding, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await wacht(0.4)
	if "liever" in merk:
		tjilp.doe("zit")
		tjilp.kijkt = 0
		Geluid.speel("tiktak")
		await wacht(1.1)
		return
	if "kort" in merk:                                 # hij weet niet hoe het afloopt: van links naar rechts kijken, en dan maar wat
		for i in 3:
			tjilp.kijkt = 0 if i % 2 == 0 else 3
			tjilp.doe("kijk")
			tjilp.plet(0.06)
			await wacht(0.32)
		tjilp.doe("juich")
		if not Hoofd.rust: _ding.create_tween().tween_property(_ding, "rotation", TAU, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await wacht(0.55)
		return
	if "maan" in merk:
		await _naar_de_maan(_ding)
		return
	if "kuiken" in merk:
		tjilp.doe("schrik")
		tjilp.schud(2.0, 4)
		Geluid.speel("piep")
		await wacht(0.6)
	var keer := 3 if "meer" in merk else 1
	for i in keer:
		await _klus(wat, naam, i == keer - 1)
	if "lekker" in merk:
		Geluid.speel("hap")
		tjilp.doe("blij")
		if not Hoofd.rust: _ding.create_tween().tween_property(_ding, "scale", Vector2.ONE * 0.1, 0.3)
		blaadjes(PLEK + HAND, 3, 6.0)
		await wacht(0.45)
		_ding.hide()

## Een rondje met het ding: gooien, wapperen, draaien, of gewoon een hupje.
func _klus(wat: String, naam: String, laatste := true) -> void:
	tjilp.doe("blij")
	tjilp.hup(7.0)
	var van := PLEK + HAND + Vector2(-4, -6)
	if Hoofd.rust: return
	if wat in ["bal", "veren", "touw"]:
		Geluid.speel("zwiep")
		if laatste:
			await _stuitert(_ding, 2.0)
			kijk(Vector2(190, 88), 1.5)
			_ding.show()
		else: await _val(_ding, KERN + Vector2(160, 342), 2.0)
		_ding.position = van
		_ding.rotation = 0.0
		return
	if wat == "stamp":
		for i in 2:
			Geluid.speel("bonk")
			beef(2.0)
			tjilp.plet(0.16)
			await wacht(0.24)
		return
	var t := _ding.create_tween()
	match wat:
		"molen":
			Geluid.speel("ratel")
			t.tween_property(_ding, "rotation", TAU * 3.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			await t.finished
			_ding.rotation = 0.0
		"mand":
			Geluid.speel("zwengel")
			_ding.position = van + Vector2(-10, 70)
			t.tween_property(_ding, "position", van, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			await t.finished
		"lied", "naam":
			Geluid.speel("noot" if wat == "lied" else "toeter")
			t.tween_property(_ding, "position", van + Vector2(-26, -34), 0.6).set_trans(Tween.TRANS_SINE)
			sterren(van + Vector2(-10, -14), 5)
			await t.finished
		_:
			Geluid.speel("zoef" if naam != "ding/vlag" else "vlag")
			for i in 3:
				t.tween_property(_ding, "rotation", 0.35, 0.12).set_trans(Tween.TRANS_SINE)
				t.tween_property(_ding, "rotation", -0.35, 0.16).set_trans(Tween.TRANS_SINE)
			t.tween_property(_ding, "rotation", 0.0, 0.1)
			await t.finished

# ------------------------------------------------------------------ hulpjes

func _boog(s: Sprite2D, naar: Vector2, hoog: float, duur: float) -> void:
	if Hoofd.rust:
		s.position = naar
		return
	var van := s.position
	var t := create_tween()
	t.tween_method(func(q: float) -> void: s.position = van.lerp(naar, q) - Vector2(0, sin(q * PI) * hoog), 0.0, 1.0, duur)
	await t.finished

## Met een boogje eruit en dan steeds sneller naar beneden, tussen de kruinen.
func _val(s: Sprite2D, naar: Vector2, draai: float) -> void:
	if Hoofd.rust: return
	var van := s.position
	var t := create_tween()
	t.tween_method(func(q: float) -> void:
		s.position = Vector2(lerpf(van.x, naar.x, q), van.y - 60.0 * q + (naar.y - van.y + 60.0) * q * q)
		s.rotation = q * draai * TAU, 0.0, 1.0, 0.85)
	await t.finished
