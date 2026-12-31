# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://schermen/slapers/slaper.gd"
## Wat een slaper doet als hij een kaartje hoort. `voer(d, b)` speelt een regel van Regels.doe() af; daarna staat hij in bed, voorbij de hindernis, of weer
## waar hij stond met wat hij overhield. Eerst wordt gezocht naar een eigen grap (<hindernis>_<kaartje>), anders gaat het naar `doet`.
##   d   {"doet", "past", "naar", "houdt", "hinder", "kaart", ...}; in het stuk ook "eerst": "buig"
##   b   de baan: {"voor": voxel, "na": voxel, "ding": voxel, "px": kunstpixels, "breed": px, "id": ding}
## Klein als het kind zacht las, reusachtig als het hard las (`groot`); hij komt met allebei even ver.

signal zegt_iets()                 ## er klinkt iets uit een ding: de vorm laat het de klok nazeggen

var baan := {}                     ## de laatste hindernis

func voer(d: Dictionary, b: Dictionary) -> void:
	if not leeft(): return
	baan = b
	_bezig += 1
	tempo = 1.0
	n.offset_lucht = Vector2.ZERO
	if droom != null: droom.knap()
	await _hoort()
	var naam := "%s_%s" % [d.get("hinder", ""), d.get("kaart", "")]
	var eigen := naam if has_method(naam) else "stuk_" + str(d.get("doet", "")) if d.has("wie") and has_method("stuk_" + str(d.get("doet", ""))) else "doe_" + str(d.get("doet", ""))
	if has_method(eigen): await call(eigen, d, b)
	else: push_warning("slapers: %s weet ik niet" % eigen)
	if leeft() and d.has("houdt") and not heeft(d["houdt"]): krijg_op(str(d["houdt"]))
	if leeft() and not bed: sta()
	_bezig -= 1
	tempo = 1.0

## Hij hoort iets: een oor gaat omhoog, en dan pas gebeurt het. Zo zie je dat het van jou komt.
func _hoort() -> void:
	if Hoofd.rust: return
	toon(["kijk", "knipper"])
	await _til(Vector2.ZERO, Vector2(0, -3.0), 0.08)
	await _til(Vector2(0, -3.0), Vector2.ZERO, 0.09)
	await pauze(0.12 + nr * 0.1)

## Hij houdt er iets aan over. Wat hij al had laat hij vallen waar hij staat; een mus vliegt weg.
func krijg_op(stuk: String) -> void:
	for k: String in OVER:
		if k == stuk or not heeft(k): continue
		raak_kwijt(k)
		if not Hoofd.rust: _laat_liggen(k)
	krijg(stuk)
	if not Hoofd.rust and leeft():
		w.deeltjes().strooi("ster", voet() + spul.punt("kop") + Vector2(0, -8), 5, 8.0)
		spul.duw(60.0)

func _laat_liggen(stuk: String) -> void:
	if stuk == "mus":
		vlieg("slaap", ["dracht/mus#1", "dracht/mus#0"], voet() + spul.punt("kop"), voet() + Vector2(60, -190), 0.9, 10.0)
		return
	if stuk in ["sneeuwmuts", "wol"]:
		stuif(10, 14.0)
		return
	if not Platen.heeft("slaap", "grond/" + stuk): return
	var q := Platen.plaat("slaap", "grond/" + stuk)      # slap op zijn kant, met een schaduw
	var s := Sprite2D.new()
	s.texture = q.tex
	s.offset = q.schuif
	s.centered = false
	s.material = n.lijf().material
	s.z_as_relative = false
	s.z_index = 3
	w.toneel().add_child(s)
	var hier := voet()
	var t := s.create_tween()
	t.tween_method(func(d: float) -> void: s.position = (hier + Vector2(d * -14.0, -24.0 * (1.0 - d * d) + 2.0)).round(), 0.0, 1.0, 0.34)

# ------------------------------------------------------------------ gewoon: naar `doet`

func doe_spring(d: Dictionary, b: Dictionary) -> void:
	kijk(b["px"])
	if d["past"]: await sprong(b["na"], 46.0 if groot else 15.0, 0.62 if groot else 0.40)
	else:
		await sprong(n.voxel, 44.0 if groot else 14.0, 0.6 if groot else 0.4)

func doe_buk(d: Dictionary, b: Dictionary) -> void:
	kijk(b["px"])
	if d["past"]: await _onder_door(b)
	else: await _buiging(1)

func doe_buig(_d: Dictionary, b: Dictionary) -> void:
	kijk(b["px"])
	await _buiging(2)

## Een knikje, of plat op zijn buik en weer op.
func _buiging(keren: int) -> void:
	if Hoofd.rust or not leeft(): return
	vast(true)
	for i in keren:
		if groot:
			toon(["slaapt", "zit"])
			await _til(Vector2(0, -5), Vector2.ZERO, 0.10)
			neer(16.0)
			await pauze(0.34)
			toon(["sip"])
			await _til(Vector2.ZERO, Vector2(0, -2), 0.14)
		else:
			toon(["hap1", "sip"])
			await _til(Vector2.ZERO, Vector2(0, 3), 0.16)
			await pauze(0.16)
			await _til(Vector2(0, 3), Vector2.ZERO, 0.16)
		toon(["knipper"])
		await pauze(0.10)
	vast(false)

## Kruipend onder iets door: laag, en met zijn billen het laatst.
func _onder_door(b: Dictionary) -> void:
	if Hoofd.rust:
		n.zet_neer(b["na"])
		return
	kijk(px(b["na"]))
	vast(true)
	toon(["sluip", "sip"])
	await _til(Vector2.ZERO, Vector2(0, 8 if groot else 5), 0.16)
	var van: Vector2 = n.voxel
	var s := 1.1 if groot else 0.85
	var t := _tween()
	t.tween_method(func(q: float) -> void:
		n.zet_neer(van.lerp(b["na"], q))
		n.lijf().position = Vector2(0, (8.0 if groot else 5.0) - roundf(absf(sin(q * PI * 4.0)) * 2.0)), 0.0, 1.0, s)
	if groot: t.parallel().tween_callback(stuif.bind(5, 14.0)).set_delay(s * 0.4)
	await t.finished
	Geluid.speel("sloef", -4.0)
	await _til(Vector2(0, 5), Vector2(0, -3), 0.12)
	await _til(Vector2(0, -3), Vector2.ZERO, 0.08)
	vast(false)

## Eromheen. Past het, dan tot de andere kant; anders helemaal rond, en daar staat hij weer.
func doe_om(d: Dictionary, b: Dictionary) -> void:
	await rondje(b, bool(d["past"]))

func rondje(b: Dictionary, half: bool) -> void:
	await langs(boog(b, half), TRAAG * (1.25 if groot else 1.0))
	if leeft() and not half:
		if Hoofd.rust or n.voxel.distance_to(b["voor"]) > 1.0: n.zet_neer(b["voor"])
		kijk(b["px"])

## De weg om een ding heen, over vrije grond. Klein: krap erlangs. Groot: wijd uit.
func boog(b: Dictionary, half: bool) -> PackedVector2Array:
	var m: Vector2 = b["ding"]
	var van: Vector2 = b["voor"] - m
	var naar: Vector2 = b["na"] - m
	var straal := maxf(van.length(), float(b["breed"]) * 0.25 + 9.0) * (1.35 if groot else 1.0)
	var beste := PackedVector2Array()
	var beste_straf := INF
	for kant: float in [1.0, -1.0]:
		var hoek := fposmod((naar.angle() - van.angle()) * kant, TAU) if half else TAU
		if half and hoek < 0.6: hoek = TAU
		var weg := PackedVector2Array()
		var straf := hoek * 2.0
		var stappen := maxi(4, int(hoek / 0.5))
		for i in range(1, stappen):
			var r := Vector2.from_angle(van.angle() + kant * hoek * i / stappen)
			var p := m + r * straal
			for deel: float in [1.0, 0.86, 1.2, 0.74, 1.4, 0.62]:      # past het hier niet, dan wat dichterbij of verder
				p = m + r * straal * deel
				if _te_zien(p): break
			if not _te_zien(p):
				straf += 6.0
				continue
			straf += w.bedekt(px(p)) * 4.0                    # liever niet achter iets langs
			for wie: String in ["speler", "maatje"]:          # en niet dwars door wie er staat te kijken
				var q: Node2D = w.dier(wie)
				if q != null and ((px(p) - q.voet()) * Vector2(1.0, 1.4)).length() < 34.0: straf += 3.0
			weg.append(p)
		weg.append(b["na"] if half else b["voor"])
		if straf < beste_straf:
			beste_straf = straf
			beste = weg
	return beste

func _te_zien(v: Vector2) -> bool:
	var p := px(v)
	return w.vrij(v) and w.zicht().grow_individual(-16, 0, -16, -8).has_point(p)

func doe_zit(_d: Dictionary, _b: Dictionary) -> void:
	if Hoofd.rust: return
	vast(true)
	toon(["zit"])
	await _til(Vector2(0, -10.0 if groot else -3.0), Vector2.ZERO, 0.18, Tween.TRANS_QUAD, Tween.EASE_IN)
	neer(40.0 if groot else 10.0)
	await schud(2.0, 3, 0.5)
	await pauze(0.4)
	vast(false)

func doe_val(_d: Dictionary, _b: Dictionary) -> void:
	if Hoofd.rust: return
	vast(true)
	if groot:
		toon(["juich"])
		await _til(Vector2.ZERO, Vector2(0, -26), 0.22)
		await _til(Vector2(0, -26), Vector2.ZERO, 0.17, Tween.TRANS_QUAD, Tween.EASE_IN)
	toon(["slaapt"])
	neer(44.0 if groot else 12.0)
	await pauze(0.8)
	vast(false)

## Nee.
func doe_schud(_d: Dictionary, _b: Dictionary) -> void:
	if Hoofd.rust: return
	vast(true)
	toon(["knipper"])
	Geluid.speel("sloef", -6.0)
	await schud(5.0 if groot else 2.0, 3, 0.75 if groot else 0.5)
	if groot: stuif(5, 14.0)
	vast(false)

func doe_wijs(_d: Dictionary, b: Dictionary) -> void:
	if Hoofd.rust: return
	kijk(b["px"])
	vast(true)
	toon(["wijs"])
	await _til(Vector2.ZERO, Vector2(0, -4.0 if groot else -2.0), 0.14)
	await _til(Vector2(0, -4.0 if groot else -2.0), Vector2.ZERO, 0.12)
	await pauze(0.7)
	vast(false)

func doe_loop(d: Dictionary, b: Dictionary) -> void:
	if d["past"]:
		if groot: await sprong(n.voxel, 20.0, 0.34)
		if b["na"] != b["voor"]: await loop(b["na"], TRAAG * (1.3 if groot else 1.0))
		return
	var naar := str(d.get("naar", ""))
	if naar == "" or plek(naar) == Vector2.INF:
		await doe_wijs(d, b)
		return
	await loop(naar, TRAAG * (1.4 if groot else 1.1))
	await _daar(d, b)
	await loop(b["voor"], TRAAG * 1.2)
	kijk(b["px"])

## Wat hij doet waar hij heen liep.
func _daar(d: Dictionary, _b: Dictionary) -> void:
	if not leeft(): return
	match str(d.get("kaart", "")):
		"eend": await _pakt_eend()
		"raam": await _te_koop()
		"sla": await _hapt_niet()
		_:
			vast(true)
			toon(["knipper"])
			await pauze(0.9)
			vast(false)

## Hij buigt naar de eend. Zij kijkt hem aan, en springt onder zijn arm.
func _pakt_eend() -> void:
	var e := ding("eend")
	var van: Vector2 = e["px"] if not e.is_empty() else voet() + Vector2(-40, -40)
	if Hoofd.rust or heeft("eend"):
		if heeft("eend"): Geluid.speel("kwak", -4.0)
		await _buiging(1)
		w.zet_beeld("eend", "")
		krijg_op("eend")
		return
	kijk(van)
	await _buiging(1)
	if not leeft(): return
	beweeg("eend", {"hop": 5})
	Geluid.speel("kwak")
	await pauze(0.45)
	w.zet_beeld("eend", "")
	w.deeltjes().strooi("druppel", van, 6, 10.0)
	await vlieg("leven", ["eend/loopA/0", "eend/kwaak/0", "eend/loopB/0"], van, func() -> Vector2: return voet() + spul.punt("lijf") + Vector2(0, 8), 0.6, 34.0 if groot else 20.0)
	Geluid.speel("kwak")
	krijg_op("eend")
	await zak(4.0, 0.1)

## Stijf rechtop voor het raam, als in een winkel.
func _te_koop() -> void:
	if Hoofd.rust: return
	vast(true)
	n.draai(0)
	toon(["knipper"])
	await _til(Vector2.ZERO, Vector2(0, -3), 0.12)
	Geluid.speel("winkelbel", -8.0)
	await pauze(1.1 if groot else 0.8)
	await _til(Vector2(0, -3), Vector2.ZERO, 0.2)
	vast(false)

## Haar mond gaat open, en dan schrikt ze van zichzelf.
func _hapt_niet() -> void:
	if Hoofd.rust: return
	vast(true)
	toon(["praat"])
	Geluid.speel("snuif", -4.0)
	await _til(Vector2.ZERO, Vector2(0, 3), 0.3)
	await pauze(0.25)
	toon(["schrik"])
	Geluid.speel("oei", -4.0)
	await _til(Vector2.ZERO, Vector2(0, -22.0 if groot else -10.0), 0.12)
	await _til(Vector2(0, -22.0 if groot else -10.0), Vector2.ZERO, 0.14, Tween.TRANS_QUAD, Tween.EASE_IN)
	neer(18.0)
	vast(false)

# ------------------------------------------------------------------ de bank: over

func bank_over(d: Dictionary, b: Dictionary) -> void:
	for i in 3: beweeg("mus_%d" % (i + 1), {"hop": 12 + i * 5, "ms": 420 + i * 60})
	if groot: Geluid.speel("tjilp", -6.0)
	await doe_spring(d, b)
	if groot: beweeg("bank", {"schud": 1})

func bank_buk(d: Dictionary, b: Dictionary) -> void:
	kijk(b["px"])
	await _buiging(1)
	await _mus_erop()

func bank_om(d: Dictionary, b: Dictionary) -> void:
	await rondje(b, false)
	await _mus_erop()

## Een van de mussen op de bank hupt over. Zijn muts ligt lekkerder.
func _mus_erop() -> void:
	if not leeft(): return
	if heeft("mus"):                                         # die zit er al: hij kijkt even op en gaat weer zitten
		Geluid.speel("tjilp", -4.0)
		if spul != null: spul.duw(40.0)
		return
	var van := neem("mus")
	if van == Vector2.INF: van = voet() + Vector2(40, -60)
	Geluid.speel("vleugels", -8.0)
	await vlieg("slaap", ["dracht/mus#1", "dracht/mus#0"], van + Vector2(0, 6), func() -> Vector2: return voet() + n.lijf().position + spul.punt("kop") + Vector2(-1, -8), 0.55, 26.0)
	Geluid.speel("tjilp", -2.0)
	krijg_op("mus")
	await zak(2.0, 0.08)

# ------------------------------------------------------------------ de waslijn: bukken

func _was(ver: float) -> void:
	for id: String in ["kleed_1", "broek_1", "kleed_2", "broek_2", "kleed_3"]: beweeg(id, {"schud": ver, "ms": 520 + randi() % 200})

func waslijn_buk(d: Dictionary, b: Dictionary) -> void:
	Geluid.speel("vlag", -12.0)
	_was(1)
	await doe_buk(d, b)

## Een poot over de lijn: hij zit vast, spartelt, en valt terug met het kleed om.
func waslijn_over(_d: Dictionary, b: Dictionary) -> void:
	if Hoofd.rust:
		neem("kleed")
		krijg_op("kleed")
		return
	kijk(b["px"])
	vast(true)
	toon(["sip"])
	await _til(Vector2.ZERO, Vector2(0, 4), 0.14)
	var hoog := 44.0 if groot else 24.0
	var hier: Vector2 = n.voxel
	var half: Vector2 = hier.lerp(b["ding"], 0.62)
	toon(["juich"])
	Geluid.speel("hupplof")
	var t := _tween()
	t.tween_method(func(q: float) -> void:
		n.zet_neer(hier.lerp(half, q))
		n.lijf().position = Vector2(0, -roundf(hoog * sin(q * PI * 0.62) / sin(PI * 0.62))), 0.0, 1.0, 0.36)
	await t.finished
	Geluid.speel("touw")
	_was(3)
	toon(["schrik"])
	await _til(Vector2(0, -hoog), Vector2(0, -hoog + 7), 0.12)         # de lijn zakt door
	await schud(4.0, 4, 0.7)
	Geluid.speel("vlag", -4.0)
	neem("kleed")
	krijg_op("kleed")
	t = _tween()
	t.tween_method(func(q: float) -> void:
		n.zet_neer(half.lerp(hier, q))
		n.lijf().position = Vector2(0, -roundf((hoog - 7.0) * (1.0 - q * q))), 0.0, 1.0, 0.3)
	await t.finished
	toon(["zit"])
	neer(hoog)
	await pauze(0.35)
	vast(false)

## Om de paal, dwars door een broek.
func waslijn_om(_d: Dictionary, b: Dictionary) -> void:
	var paal: Vector2 = px(b["ding"]) + Vector2(-float(b["breed"]) * 0.5 + 6.0, 0)
	var weg := boog(b.merged({"ding": voxel(paal), "breed": 8.0}, true), false)      # krap: de hele lijn rond is een heel eind lopen
	await langs(weg.slice(0, maxi(1, weg.size() / 2)), TRAAG * (1.25 if groot else 1.0))
	if not leeft(): return
	Geluid.speel("vlag")
	_was(2)
	var van := neem("broek")
	if van != Vector2.INF: await vlieg("slaap", ["dracht/broek"], van, func() -> Vector2: return voet() + spul.punt("kop"), 0.24, 8.0)
	krijg_op("broek")
	if not Hoofd.rust:
		vast(true)
		toon(["schrik"])
		await zak(3.0, 0.1)
		await schud(2.0, 2, 0.3)
		vast(false)
	await langs(weg.slice(maxi(1, weg.size() / 2)), TRAAG)
	n.zet_neer(b["voor"])
	kijk(b["px"])

# ------------------------------------------------------------------ de plas: omheen

## Erop, en weg is hij: draaiend over het ijs, met zijn kop in de sneeuw.
func plas_over(d: Dictionary, b: Dictionary) -> void:
	var met_muts: bool = d.has("houdt")
	if Hoofd.rust: return
	kijk(b["px"])
	var hier: Vector2 = b["voor"]
	await sprong(b["ding"], 20.0 if groot else 9.0, 0.34, ["juich"], false)
	if not leeft(): return
	vast(true)
	toon(["schrik"])
	Geluid.speel("zoef", -3.0)
	var over: Vector2 = b["na"]
	var uit: Vector2 = (b["ding"] as Vector2).lerp(over, 0.9)
	tol(2.5 if groot else 1.5, 0.75 if groot else 0.6)
	await glij(uit, 0.75 if groot else 0.6, Tween.TRANS_QUAD, Tween.EASE_OUT)
	if not leeft(): return
	await _kop_in_de_sneeuw(met_muts)
	vast(false)
	await loop(hier, TRAAG * 1.35)
	kijk(b["px"])

## Hij buigt voor de maan in het ijs, en nog eens, dieper.
func plas_buk(d: Dictionary, b: Dictionary) -> void:
	if Hoofd.rust: return
	kijk(b["px"])
	await _buiging(1)
	if not leeft(): return
	w.deeltjes().glans(b["px"])
	Geluid.speel("tinkel", -8.0)
	await pauze(0.2)
	vast(true)
	toon(["hap2", "sip"])
	await _til(Vector2.ZERO, Vector2(0, 5), 0.2)
	if d.has("houdt"): await _kop_in_de_sneeuw(true)
	else: await pauze(0.7)
	vast(false)

func _kop_in_de_sneeuw(met_muts: bool) -> void:
	toon(["slaapt", "zit"])
	Geluid.speel("sneeuwbal")
	neer(46.0 if groot else 18.0)
	var hoop := Sprite2D.new()                               # hij zit er tot zijn oren in
	hoop.centered = false
	hoop.z_as_relative = false
	hoop.z_index = n.z_index + 2
	hoop.material = n.lijf().material
	var q := Platen.plaat("slaap", "sneeuwhoop")
	if q != null:
		hoop.texture = q.tex
		hoop.offset = q.schuif
	hoop.position = voet() + Vector2(6 if n.kijkt in [0, 1] else -6, 4)
	w.toneel().add_child(hoop)
	await pauze(0.5)
	await schud(2.0, 3, 0.4)
	hoop.queue_free()
	if not leeft(): return
	if met_muts: krijg_op("sneeuwmuts")
	stuif(8, 16.0)
	Geluid.speel("poef", -4.0)
	toon(["knipper"])
	await _til(Vector2(0, 3), Vector2(0, -5), 0.12)
	await _til(Vector2(0, -5), Vector2.ZERO, 0.1)

# ------------------------------------------------------------------ Bol is een brood

## Hij doet een ovendeur open die er niet is, en stapt eruit.
func hoop_klaar(_d: Dictionary, b: Dictionary) -> void:
	if not Hoofd.rust:
		vast(true)
		toon(["wijs"])
		Geluid.speel("knars", -6.0)
		await _til(Vector2.ZERO, Vector2(-2, 0), 0.3)
		Geluid.speel("ovenbel")
		_damp(6)
		await pauze(0.35)
		vast(false)
	hoop_leeg()
	await sprong(b["na"], 34.0 if groot else 12.0, 0.55 if groot else 0.4)

## De kuil waar hij uit kwam; er komt geen damp meer af.
func hoop_leeg() -> void:
	wissel("hoop", "hoop_leeg")
	wissel("hoop_voor", "hoop_voor_leeg")

func hoop_warm(_d: Dictionary, _b: Dictionary) -> void:
	if Hoofd.rust: return
	vast(true)
	toon(["zit"])
	await _til(Vector2.ZERO, Vector2(0, 5 if groot else 3), 0.3)
	Geluid.speel("zucht", -4.0)
	for i in 3:
		await schud(2.0, 1, 0.26)
		_damp(3 if groot else 2)
	if groot: stuif(8, 20.0)
	await pauze(0.3)
	await _til(Vector2(0, 4), Vector2.ZERO, 0.2)
	vast(false)

func _damp(aantal: int) -> void:
	for i in aantal: w.deeltjes().strooi("stof", voet() + Vector2(randf_range(-12, 12), -30.0 - i * 4.0), 2, 8.0)

func brug_eend(d: Dictionary, b: Dictionary) -> void:
	await doe_loop(d, b)

func brug_boter(_d: Dictionary, _b: Dictionary) -> void:
	if Hoofd.rust: return
	vast(true)
	for i in (3 if groot else 1):
		toon(["hap2", "sip"])
		await _til(Vector2.ZERO, Vector2(0, 3), 0.14)
		stuif(4, 8.0)
		Geluid.speel("sneeuwbal", -4.0)
		toon(["buidel", "wuif"])
		spul.zet("boter", true)
		Geluid.speel("veeg", -4.0)
		await schud(2.0, 2, 0.34)
	await pauze(0.3)
	vast(false)

func mand_mand(d: Dictionary, b: Dictionary) -> void: await _in_bed(d, b)

func mand_raam(d: Dictionary, b: Dictionary) -> void: await doe_loop(d, b)

func mand_koek(_d: Dictionary, _b: Dictionary) -> void:
	if Hoofd.rust: return
	vast(true)
	for i in (2 if groot else 1):
		toon(["praat"])
		await _til(Vector2.ZERO, Vector2(0, -3.0 if groot else -1.0), 0.12)
		await pauze(0.16)
		toon(["knipper"])
		await _til(Vector2(0, -2), Vector2.ZERO, 0.12)
	vast(false)

# ------------------------------------------------------------------ Knol is schaap tien

func rij_tel(_d: Dictionary, b: Dictionary) -> void: await _telt(9, b)
func tent_elf(_d: Dictionary, b: Dictionary) -> void: await _telt(3, b)

## Ze wijst schapen aan die er niet zijn.
func _telt(aantal: int, _b: Dictionary) -> void:
	if Hoofd.rust: return
	vast(true)
	for i in aantal:
		toon(["wijs"] if i % 2 == 0 else ["knipper"])
		var p := voet() + Vector2((26.0 + i * 5.0) * (1.0 if n.kijkt in [0, 1] else -1.0), -44.0 - sin(i / float(aantal) * PI) * 16.0)
		w.deeltjes().glans(p)
		Geluid.speel("tik", -6.0)
		await _til(Vector2.ZERO, Vector2(0, -3.0 if groot else -1.0), 0.06)
		await _til(Vector2(0, -2), Vector2.ZERO, 0.08)
	vast(false)

func hek_spring(d: Dictionary, b: Dictionary) -> void:
	await doe_spring(d, b)
	if not Hoofd.rust and leeft():
		w.deeltjes().strooi("ster", voet() + Vector2(0, -40), 10, 14.0)
		Geluid.speel("tinkel", -6.0)

## Eronderdoor, en aan dezelfde kant er weer onderuit.
func hek_onder(_d: Dictionary, b: Dictionary) -> void:
	if Hoofd.rust: return
	var hier: Vector2 = n.voxel
	await _onder_door({"na": hier.lerp(b["ding"], 0.75)})
	if not leeft(): return
	beweeg(str(b["id"]), {"schud": 1})
	Geluid.speel("bonk", -8.0)
	await _onder_door({"na": hier})
	kijk(b["px"])

func hek_wol(_d: Dictionary, _b: Dictionary) -> void:
	if Hoofd.rust: return
	var hier: Vector2 = n.voxel
	vast(true)
	toon(["slaapt"])
	neer(20.0)
	var opzij: Vector2 = voxel(px(hier) + Vector2(-26.0 if groot else -14.0, 0))
	tol(1.5, 0.5)
	Geluid.speel("sneeuwbal")
	await glij(opzij, 0.5)
	if not leeft(): return
	stuif(9, 18.0)
	krijg_op("wol")
	tol(-1.5, 0.45)
	await glij(hier, 0.45)
	stuif(9, 18.0)
	toon(["juich"])
	await _til(Vector2.ZERO, Vector2(0, -8), 0.14)
	await _til(Vector2(0, -8), Vector2.ZERO, 0.12)
	vast(false)

func tent_lig(d: Dictionary, b: Dictionary) -> void: await _in_bed(d, b)

# ------------------------------------------------------------------ het kleintje

func lees_uit(_d: Dictionary, _b: Dictionary) -> void:
	rust = "knipper"
	if Hoofd.rust: return
	vast(true)
	toon(["leestB"])
	Geluid.speel("papier")
	await _til(Vector2.ZERO, Vector2(0, -2), 0.12)
	await _til(Vector2(0, -2), Vector2.ZERO, 0.12)
	toon(["knipper"])
	await pauze(0.35)
	for i in 2:
		toon(["pootB"])
		await pauze(0.14)
		toon(["pootA"])
		await pauze(0.2)
	vast(false)
	rust = "pootA"

func lees_mijn(d: Dictionary, b: Dictionary) -> void:
	await doe_schud(d, b)
	if not Hoofd.rust: await zak(2.0, 0.14)

func das_buk(d: Dictionary, b: Dictionary) -> void:
	await doe_buig(d, b)

func das_om(_d: Dictionary, b: Dictionary) -> void:                         # hij loopt erlangs tot de rand van het licht, en weer terug
	if Hoofd.rust: return
	var langs_: Vector2 = voxel(px(b["voor"]) + Vector2(58.0 if groot else 36.0, 4.0))
	if not w.vrij(langs_): langs_ = voxel(px(b["voor"]) + Vector2(-58.0 if groot else -36.0, 4.0))
	await loop(langs_, 0.9)
	await pauze(0.25)
	await loop(b["voor"], 0.9)
	kijk(b["px"])

func steen_geef(_d: Dictionary, b: Dictionary) -> void:
	var van := voet() + (spul.punt("bek") if spul != null else Vector2.ZERO)
	if not Hoofd.rust:
		vast(true)
		toon(["geeftA"])
		await pauze(0.35)
		toon(["geeftB"])
		await zak(-2.0, 0.12)
	raak_kwijt("steen")
	var naar: Variant = b.get("speler", voet() + Vector2(30, -20))
	await vlieg("slaap", ["dracht/steen"], van, naar, 0.45, 22.0)
	Geluid.speel("steen", -2.0)
	if Hoofd.rust or not leeft(): return
	await pauze(0.25)
	toon(["wijs", "pootA"])                                  # een tikje tegen zijn helm: dag
	Geluid.speel("tik")
	await zak(2.0, 0.08)
	await pauze(0.3)
	vast(false)

func steen_helm(d: Dictionary, b: Dictionary) -> void:
	await doe_schud(d, b)
	if Hoofd.rust or not leeft(): return
	vast(true)
	toon(["wijs", "pootA"])
	Geluid.speel("klop" if groot else "tik")
	await zak(3.0 if groot else 1.0, 0.08)
	await pauze(0.4)
	vast(false)

# ------------------------------------------------------------------ naar bed

## `bedding`: een staplek (hij gaat liggen), {"uitgang": id} (hij loopt het beeld uit), {"zakt": staplek} (hij zakt in de grond) of {"bult": ding} (hij springt op de
## staplek die net zo heet, en ligt dan onder de deken: het ding krijgt beeld <ding>_bult en hijzelf gaat weg).
func naar_bed(bedding: Variant, terug := Vector2.INF) -> void:
	if not leeft(): return
	_bezig += 1
	if bedding is Dictionary and bedding.has("uitgang"): await _weg_uit(str(bedding["uitgang"]))
	elif bedding is Dictionary and bedding.has("bult"): await _in_de_bult(str(bedding["bult"]))
	elif bedding is Dictionary: await _zakt(str(bedding.get("zakt", "")), str(bedding.get("gat", "")))
	else: await _ga_liggen(str(bedding), terug)
	bed = true
	_bezig -= 1

func _in_bed(_d: Dictionary, _b: Dictionary) -> void: await pauze(0.1)      # het bed zelf komt meteen hierna, in naar_bed

func _ga_liggen(naam: String, _terug: Vector2) -> void:
	var doel := plek(naam)
	if doel != Vector2.INF and n.voxel.distance_to(doel) > 3.0:
		var ver: float = px(n.voxel).distance_to(px(doel))
		if ver > 52.0: await loop(_dichtbij(doel, 26.0))
		if not leeft(): return
		await sprong(doel, 26.0, 0.42, ["juich"], false)
	if not leeft(): return
	n.draai(w.staplek_kijkt(naam, n.kijkt))
	Geluid.speel("gaap")
	if not Hoofd.rust:
		vast(true)
		toon(["praat", "knipper"])
		await _til(Vector2.ZERO, Vector2(0, -3), 0.3)
		await _til(Vector2(0, -3), Vector2.ZERO, 0.2)
		vast(false)
	Geluid.speel("plof", -6.0)
	w.til_op(n, naam)
	n.houding = _houding(["slaapt"]) if _houding(["slaapt"]) == "slaapt" else "slaapt"
	stuif(4, 12.0)
	await zak(2.0, 0.12)
	Geluid.speel("snurk", -10.0)

## Zolang hij er nog niet in ligt is zijn bed leeg, ook als hij er in het verhaal als plaatje tegenaan stond te slapen (<ding>_leunt); loopt het kind weg, dan staat hij daar weer.
func bed_leeg(naam: String, ja: bool) -> void:
	var d := ding(naam)
	if d.is_empty() or w.plaat_van(d, naam + "_leunt") == null: return
	w.zet_beeld(naam, str(d["g"]["beeld"][0]) if ja else naam + "_leunt")

## Zijn eigen bed: hij zoekt met zijn voet, springt over de rand en trekt alles over zich heen. Dan is er alleen nog een bult.
func _in_de_bult(naam: String) -> void:
	var doel := plek(naam)
	var hier := voet()
	if doel != Vector2.INF and n.voxel.distance_to(doel) > 3.0:
		if px(n.voxel).distance_to(px(doel)) > 62.0: await loop(_dichtbij(doel, 40.0))
		if not leeft(): return
		kijk(px(doel))
		if not Hoofd.rust:                                    # het bed schudt, en er komt een wolkje uit
			Geluid.speel("krak", -6.0)
			await w.toon(naam, [{"schud": 2, "ms": 340}])
			if not leeft(): return
			w.deeltjes().strooi("stof", px(doel) + Vector2(0, -16), 10, 18.0)
			await _dut()
			if not leeft(): return
		hier = voet()
		if w.plek.get("staan", {}).get(naam, []).size() > 3: await sprong(doel, 40.0, 0.6, ["juich"], false)      # hoog over de rand, en dan erin
		else: await _onder_door({"na": doel})                 # een tent: daar kruip je in
	if not leeft(): return
	Geluid.speel("poef", -2.0)
	if not Hoofd.rust: for i in 3: w.deeltjes().strooi("stof", voet() + Vector2(-20 + i * 20, -12 - (i % 2) * 10), 9, 15.0)
	if touw != null:                                          # het touw glijdt van zijn buik en blijft voor het bed liggen: dat is voor het kind
		raak_kwijt("touw")
		touw.los(hier)
		Geluid.speel("touw")
		w.deeltjes().glans(hier + Vector2(-12, 4), 0.3)
	bult(naam)
	beweeg(naam, {"hop": 3, "ms": 220})
	if droom != null: droom.weg()
	n.hide()
	await w.get_tree().create_timer(0.35 if not Hoofd.rust else 0.0).timeout
	Geluid.speel("snurk", -10.0)

## Het bed met hem erin. Staat het uit twee lagen, dan ligt de bult in de achterste.
func bult(naam: String) -> void:
	var id := naam if ding(naam + "_achter").is_empty() else naam + "_achter"
	if not ding(id).is_empty() and w.plaat_van(ding(id), naam + "_bult#0") != null: w.zet_beeld(id, naam + "_bult", true)      # hij ademt
	else: wissel(id, naam + "_bult")

## Hij gaapt en zakt een beetje in: nu is het zover.
func _dut() -> void:
	Geluid.speel("gaap")
	vast(true)
	toon(["praat", "knipper"])
	await _til(Vector2.ZERO, Vector2(0, -3), 0.3)
	await _til(Vector2(0, -3), Vector2.ZERO, 0.2)
	vast(false)

## Een punt zo ver voor het doel als een sprong lang is.
func _dichtbij(doel: Vector2, af: float) -> Vector2:
	var van := px(n.voxel)
	var naar := px(doel)
	return w.dichtbij(voxel(naar + (van - naar).normalized() * af))

## Hij loopt het beeld uit. Ligt die uitgang aan de kant waar hij net vandaan kwam, dan neemt hij de dichtstbijzijnde aan deze kant: niemand loopt terug.
func _weg_uit(id: String) -> void:
	var alle: Array = w.plek.get("uitgangen", [])
	var goed: Array = alle.filter(func(u: Dictionary) -> bool: return u["id"] == id)
	if not baan.is_empty() and baan["na"] != baan["voor"]:
		var kant: Vector2 = baan["voor"] - baan["ding"]
		var hier: Array = alle.filter(func(u: Dictionary) -> bool: return (Vector2(u["loop"][0], u["loop"][1]) - baan["ding"]).dot(kant) < 0.0)
		if not hier.is_empty() and not hier.any(func(u: Dictionary) -> bool: return u["id"] == id):
			hier.sort_custom(func(a: Dictionary, c: Dictionary) -> bool: return n.voxel.distance_to(Vector2(a["loop"][0], a["loop"][1])) < n.voxel.distance_to(Vector2(c["loop"][0], c["loop"][1])))
			goed = [hier[0]]
	for u: Dictionary in goed:
		await loop(Vector2(u["loop"][0], u["loop"][1]), TRAAG * 1.15)
		if not leeft(): return
		if not Hoofd.rust:
			var t := _tween()
			t.tween_property(n, "modulate:a", 0.0, 0.5).set_delay(0.2)
			await langs(PackedVector2Array([w.buiten(u["id"])]), TRAAG * 1.15)
		if leeft(): n.hide()
		return
	push_warning("slapers: %s heeft geen uitgang %s" % [w.plek.get("id", ""), id])

## Hij buigt voor een ding (de slaapsteen), zijn muts zakt op zijn rug, en zijn helm tikt ertegen: precies in de hap. Alles van dichtbij, en zo blijft hij even staan.
const HAP := Vector2(18, -28)      ## kunstpixels: het midden van de hap, vanaf het voetpunt van de slaapsteen
const HELM := Vector2(2, -17)      ## en de linkerkant van zijn helm vanaf zijn eigen voetpunt, als hij buigt
func tik_tegen(id: String) -> void:
	var d := ding(id)
	if d.is_empty() or not leeft(): return
	_bezig += 1
	var steen: Vector2 = d["px"]
	var voor := steen + HAP - HELM + Vector2(12, 13)                 # hij komt ervoor staan
	if droom != null: droom.weg()
	if not Hoofd.rust:
		w.van_dichtbij(2.0, steen.x + 44.0, steen.y - 20.0 if Hoofd.boek else -1.0)      # liggend is de bladzij laag: dan hoort hij in het midden, anders zie je alleen de wieken
		await pauze(0.5)
		await glij(voxel(voor), 0.5)
	else: n.zet_neer(voxel(voor))
	if not leeft(): return
	n.draai(0)
	vast(true)
	n.lijf().z_as_relative = false
	n.lijf().z_index = w.laag(steen) + 6                      # zijn helm ligt voor de steen langs
	toon(["knipper"])
	var erin := steen + HAP - HELM - voet()
	if not Hoofd.rust:
		await pauze(0.35)
		await _til(Vector2.ZERO, Vector2(0, 3), 0.12)
		await _til(Vector2(0, 3), erin * Vector2(0.5, 1.0) + Vector2(0, -4), 0.2)      # een hupje op het brokje dat eraf viel
		Geluid.speel("stap_sneeuw", -4.0)
	toon(["tikA"])
	if not Hoofd.rust:
		await pauze(0.45)
		await _til(n.lijf().position, erin + Vector2(5, 0), 0.4)
		toon(["tikB"])
		await _til(erin + Vector2(5, 0), erin, 0.12, Tween.TRANS_QUAD, Tween.EASE_IN)
	else: n.lijf().position = erin
	toon(["tikA"])
	Geluid.speel("helm_past")
	w.deeltjes().glans(steen + HAP)
	w.deeltjes().strooi("ster", steen + HAP, 7, 8.0)
	await pauze(1.3)
	_bezig -= 1

## Hij komt weer overeind, met zijn poten op de grond.
func overeind() -> void:
	if not leeft() or n.lijf().z_as_relative: return
	toon(["knipper"])
	await _til(n.lijf().position, Vector2.ZERO, 0.3)
	n.lijf().z_as_relative = true
	n.lijf().z_index = 0
	vast(false)

## Hij zakt in de grond, muts en al. Er blijft een rond hoopje over.
func _zakt(naam: String, gat := "") -> void:
	var doel := plek(naam)
	for d: Dictionary in Platen.plek(w.plek["id"]).get("dingen", []): if d["id"] == gat and gat != "": doel = voxel(px(Vector2(d["x"], d["z"])) - Vector2(0, 2))      # daar ligt na dit verhaal zijn hoopje
	await overeind()
	if doel != Vector2.INF and n.voxel.distance_to(doel) > 3.0: await loop(doel)
	if not leeft(): return
	if droom != null: droom.weg()
	var aarde := Sprite2D.new()
	aarde.centered = false
	aarde.z_as_relative = false
	aarde.z_index = n.z_index + 3
	aarde.material = n.lijf().material
	aarde.position = voet() + Vector2(0, 2)
	aarde.name = "aarde"
	w.toneel().add_child(aarde)
	var beeld := func(k: int) -> void:
		var q := Platen.plaat("slaap", "aarde#%d" % k)
		aarde.texture = q.tex
		aarde.offset = q.schuif
	beeld.call(0)
	if Hoofd.rust:
		beeld.call(3)
		n.hide()
		return
	vast(true)
	toon(["pootA", "knipper"])
	await pauze(0.5)                                         # nog even staat hij daar
	Geluid.speel("graaf_weg")
	await schud(1.0, 3, 0.45)
	# het lijf zakt achter een rand: per stap valt er onderaan een rij pixels af
	var q: Rect2 = n.lijf().texture.region if n.lijf().texture is AtlasTexture else Rect2()
	var heel: AtlasTexture = n.lijf().texture.duplicate()
	n.lijf().texture = heel
	n.zet_schaduw(false)
	var diep := q.size.y
	var t := _tween()
	t.tween_method(func(d: float) -> void:
		var k := roundf(d * diep)
		heel.region = Rect2(q.position, Vector2(q.size.x, maxf(1.0, q.size.y - k)))
		n.lijf().position = Vector2(roundf(sin(d * 30.0)), k)
		if randf() < 0.3: w.deeltjes().strooi("kruimel", voet(), 2, 12.0)
		beeld.call(1 if d < 0.4 else 2), 0.0, 1.0, 2.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await t.finished
	if leeft():
		n.hide()
		n.vast(false)
	beeld.call(3)
	Geluid.speel("plop")
	w.deeltjes().strooi("kruimel", aarde.position, 6, 14.0)


# ------------------------------------------------------------------ het stuk: nu met opzet

## Eerst een buiging, en dan pas verder ("eerst": "buig"): er staat ook "eerst".
func _eerst(d: Dictionary) -> void:
	if str(d.get("eerst", "")) != "buig" or not leeft(): return
	await _buiging(2)
	await pauze(0.25)

func stuk_zit(d: Dictionary, b: Dictionary) -> void:
	var doel := plek(str(d.get("naar", "")))
	if doel == Vector2.INF: return
	await _eerst(d)
	await loop(_dichtbij(doel, 40.0), 1.0)
	if not leeft(): return
	await sprong(doel, 40.0 if groot else 24.0, 0.5, ["juich"], true)
	if leeft(): n.draai(w.staplek_kijkt(str(d["naar"]), n.kijkt))
	sta("zit")
	rust = "zit"
	b["roep"] = true

## Tjilp mikt op de zitting, en verdwijnt in de kroon op de leuning.
func stuk_val(d: Dictionary, b: Dictionary) -> void:
	var doel := plek(str(d.get("naar", "")))
	if doel == Vector2.INF: return
	await _eerst(d)
	await loop(_dichtbij(doel, 44.0), 1.0)
	if not leeft(): return
	await sprong(doel, 74.0 if groot else 50.0, 0.7, ["fladder", "vlieg", "juich"], false)
	if leeft(): n.draai(w.staplek_kijkt(str(d["naar"]), n.kijkt))
	Geluid.speel("rinkel")
	if not Hoofd.rust and leeft():
		w.deeltjes().strooi("ster", voet() + Vector2(0, -14), 8, 10.0)
		vast(true)
		await schud(3.0, 4, 0.5)
		vast(false)
	sta("zit")
	rust = "zit"
	b["roep"] = true
