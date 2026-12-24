# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De hut van Dot, van binnen (aflevering 3): hier worden de sneeuwvlokken gehaakt. Een houten punt: links de gevel met de rode deur en het ronde
## raam, rechts het schuine dak met de wintermuur, boven de nokbalk met de hangmat. De machine is de blikvanger. Alles draagt wol, nergens sneeuw.
## Alles hieronder is in pixels van het beeld, omgerekend met _vx().
const M := preload("res://plekken/vlokken/modellen.gd")
const O := Vector2i(148, 140)
const HOOG := 112.0                 ## de nok, in voxels
const HALF := 50.0                  ## de halve gevel
const MACHINE := [206, 214]
const STOEL := [36, 304]
const KRUK := [234, 312]
const KLEED := [120, 270]
const HARTEN := ["ster", "rond", "hart"]
const RANDEN := ["punt", "boog", "bol"]

static func _vx(px: float, py: float) -> Array:
	return [roundi((py - O.y + (px - O.x) / 2.0) / 2.0), roundi((py - O.y - (px - O.x) / 2.0) / 2.0)]

static func _verstop(naam: String, px: float, py: float, achter := "") -> Dictionary:
	var q := _vx(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": achter}

static func _b(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "De hut van Dot", "gebied": "hoog", "binnen": true, "geluid": "binnen", "avond": true,
		"vloer": [[52, 206], [70, 196], [100, 184], [130, 186], [166, 206], [172, 232], [214, 244], [250, 236], [262, 262], [262, 346], [60, 346], [12, 326], [12, 238]].map(func(q): return _vx(q[0], q[1])),
		"staan": {"speler": _vx(118, 276) + [0], "maatje": _vx(166, 300) + [3], "deur": _vx(58, 216) + [0], "gast": _vx(88, 334) + [0], "gast2": _vx(138, 204) + [3]},
		"uitgangen": [{"id": "deur", "naar": "sneeuwtop", "vlak": [24, 124, 46, 80], "loop": _vx(66, 212), "richting": "deur"}],
		"grapjes": [
			{"id": "trechter", "ding": "trechter", "geluid": "plop", "zin": "Wij zijn wol. Straks zijn wij sneeuw.",
				"doet": _b("trechter", [[3, 240], [4, 240], [3, 240], [4, 240], [3, 900], [0, 100]]),
				"derde_zin": "Ik eerst! Ik wil een ster worden.",
				"derde": _b("trechter", [[3, 300], [4, 200]]) + [{"geluid": "boing"}] + _b("trechter", [[5, 240], [6, 300]]) + [{"geluid": "plof"}, {"deeltjes": "ster"}] + _b("trechter", [[7, 1600], [0, 100]])},
			{"id": "pijp", "ding": "pijp", "geluid": "poef", "zin": "Poef! Daar gaat er weer één.",
				"doet": _b("pijp", [[2, 260], [3, 200], [4, 200], [5, 200]]) + [{"geluid": "poef"}] + _b("pijp", [[6, 700], [0, 100]]),
				"derde_zin": "Poef! Die bleef hangen. Kuch. Nu is hij weg.",
				"derde": _b("pijp", [[2, 260], [3, 400], [4, 900], [3, 260], [4, 500], [5, 700]]) + [{"schud": 3}, {"geluid": "nies"}, {"deeltjes": "sneeuw"}] + _b("pijp", [[6, 1100], [0, 100]])},
			{"id": "wintermuur", "ding": "wintermuur", "vlak": [86, 24, 124, 82], "geluid": "kristal", "zin": "Van elke winter hangt er hier één.",
				"doet": _b("wintermuur", [[1, 240], [2, 240], [1, 240], [2, 240], [0, 700]]),
				"derde_zin": "Ik ben de oudste. Ik hoef nooit meer te vallen.",
				"derde": [{"geluid": "gaap"}] + _b("wintermuur", [[3, 1500], [4, 1700], [0, 100]])},
			{"id": "stoel", "ding": "stoel", "geluid": "knars", "zin": "Ik heb een trui aan. Met vier mouwen.",
				"doet": _b("stoel", [[1, 300], [0, 200], [2, 300], [0, 500]]),
				"derde_zin": "Dot zit nooit op mij. Dus wieg ik zelf.",
				"derde": _b("stoel", [[1, 380], [0, 180], [2, 380], [0, 180], [1, 380], [0, 180], [2, 380], [0, 180], [1, 380], [0, 180], [2, 380], [0, 400]])},
			{"id": "kaars", "ding": "kaars", "geluid": "knap", "zin": "Ik ben een kaars. Maar zeg maar kachel.",
				"doet": _b("kaars", [[1, 160], [2, 160], [3, 1300], [0, 100]]),
				"derde_zin": "Kijk, ik stook! Het wordt hier heet.",
				"derde": _b("kaars", [[3, 500], [4, 300], [5, 300]]) + [{"deeltjes": "hart"}] + _b("kaars", [[4, 300], [5, 300], [4, 900], [0, 100]])},
			{"id": "mutsen", "ding": "mutsen", "geluid": "ritsel", "zin": "Zeven mutsen. Voor elke dag één. Allemaal paars.",
				"doet": _b("mutsen", [[1, 220], [2, 220], [1, 220], [2, 220], [0, 500]]),
				"derde_zin": "Ik ben te klein gebreid. Ik ben voor een ei.",
				"derde": [{"geluid": "plop"}] + _b("mutsen", [[3, 260], [4, 260], [3, 260], [4, 1700], [0, 100]])},
			{"id": "hangmat", "ding": "hangmat", "vlak": [146, 36, 100, 42], "geluid": "knars", "zin": "Ik ben een bed. Ik ben nog niet af.",
				"doet": _b("hangmat", [[1, 320], [2, 320], [1, 320], [2, 320], [0, 500]]),
				"derde_zin": "Zij breit door. Straks pas ik om de berg.",
				"derde": _b("hangmat", [[1, 200]]) + [{"geluid": "schuiffluit_neer"}] + _b("hangmat", [[3, 200], [4, 200]]) + [{"geluid": "plof"}] + _b("hangmat", [[5, 1900], [4, 200], [3, 200], [0, 100]])},
			{"id": "kleed", "ding": "kleed", "vlak": [58, 244, 124, 54], "geluid": "ritsel", "zin": "Ik ben de grootste vlok. Ik pas niet door de pijp.",
				"doet": _b("kleed", [[1, 200], [2, 200], [1, 200], [2, 200], [0, 600]]),
				"derde_zin": "Loop maar over mij. Ik smelt toch niet.",
				"derde": _b("kleed", [[1, 200], [2, 200], [3, 2200], [0, 100]])},
			{"id": "rode_draad", "ding": "rode_draad", "vlak": [40, 206, 56, 34], "geluid": "giechel", "zin": "Kriebel! Er trekt iemand aan mij.",
				"doet": _b("rode_draad", [[1, 160], [2, 160], [1, 160], [2, 160], [0, 500]]),
				"derde_zin": "Mee! Mee!",
				"derde": _b("rode_draad", [[1, 130], [2, 130], [3, 130], [1, 130], [2, 130], [3, 130], [0, 700]])}],
		"verstop": [_verstop("achter_stoel", 16, 262, ""), _verstop("onder_hangmat", 158, 190), _verstop("bij_mutsen", 96, 182), _verstop("bij_wolbak", 116, 190), _verstop("onder_raam", 22, 224), _verstop("bij_kaars", 200, 334)],
	}

func bouw() -> void:
	maat(270, 360, O)
	tint = Vector3(0.62, 0.55, 0.76)                 # het hout blijft ook in het donker warm
	lucht("winter", 140, {"avond": "avond"})
	grond("eigen/vloer", -1, {"kamer": true})
	na_grond(_schil)
	na_grond(_licht_op_de_vloer)
	# --- plat tegen de muur en op de vloer
	_plat("raam", "raam", M.RM[0], M.RM[1], 6, {"ms": 210})
	for h_ in HARTEN: for r_ in RANDEN: beeldje("raam_vlok_%s_%s" % [h_, r_], "raam", {"hart": h_, "rand": r_, "beeld": 2})
	verschoven("raam_vlok", "raam_vlok_ster_punt", Vector2i.ZERO)
	_plat("kleed", "kleed_vlok", KLEED[0], KLEED[1], 4, {"als": "kleed", "lus": false, "p": {"licht": true}})
	_plat("rode_draad", "draad", 0, 0, 4, {"als": "rode_draad", "lus": false})
	_plat("wintermuur", "wintermuur", 0, 0, 5, {"lus": false})
	_plat("muurvlok", "vlokje", M.NEGEN, 105, 1, {"als": "leeg", "p": {"leeg": true}})
	_plat("muurrand", "vlokje", M.NEGEN, 105, 1, {"als": "leeg", "p": {"leeg": true}})
	_plat("hangmat", "hangmat", 140, 18, 6, {"lus": false})
	_plat("mutsen", "mutsen", 93, 110, 5, {"lus": false})
	# --- de machine
	_neer("wolbak", 128, 170)
	_neer("machine_vorm", MACHINE[0], MACHINE[1], {"los": false}, true)
	_ding("haker", "machine", MACHINE[0], MACHINE[1], 3, {"als": "haker", "ms": 260})
	platen["haker"] = platen["haker#0"]
	for k in 3: beeldje("haker_haakt#%d" % k, "machine", {"haakt": true, "beeld": k})
	_ding("werkvlok", "vlokje", MACHINE[0], MACHINE[1], 1, {"als": "leeg", "d": 1, "y": 5, "p": {"leeg": true}})
	_ding("werkrand", "vlokje", MACHINE[0], MACHINE[1], 1, {"als": "leeg", "d": 2, "y": 5, "p": {"leeg": true}})
	_ding("trechter", "trechter", MACHINE[0], MACHINE[1], 3, {"d": 3, "ms": 260})
	for k in range(3, 8): beeldje("trechter#%d" % k, "trechter", {"beeld": k})
	_ding("pijp", "pijp", 246, 214, 3, {"ms": 260, "d": -8})
	for k in range(3, 8): beeldje("pijp#%d" % k, "pijp", {"beeld": k})
	var m := _vx(MACHINE[0], MACHINE[1])
	blok.append([m[0] - 13, m[1] - 13, m[0] + 13, m[1] + 13])
	m = _vx(246, 214)
	blok.append([m[0] - 6, m[1] - 6, m[0] + 6, m[1] + 6])
	m = _vx(128, 168)
	blok.append([m[0] - 7, m[1] - 7, m[0] + 7, m[1] + 7])
	_vlokken()
	# --- vooraan
	_neer("stoel_vorm", STOEL[0], STOEL[1], {"los": false}, true)
	_ding("stoel", "stoel", STOEL[0], STOEL[1], 3, {"lus": false})
	m = _vx(STOEL[0], STOEL[1])
	blok.append([m[0] - 9, m[1] - 8, m[0] + 9, m[1] + 8])
	_neer("krukje_sok", KRUK[0], KRUK[1])
	m = _vx(KRUK[0], KRUK[1])
	blok.append([m[0] - 8, m[1] - 8, m[0] + 8, m[1] + 8])
	_ding("kaars", "kaars", KRUK[0], KRUK[1], 3, {"y": 12, "d": 3, "ms": 240})
	for k in range(3, 6): beeldje("kaars#%d" % k, "kaars", {"beeld": k})
	_neer("theepot", 222, 346, {"d": 4})
	zet("bollen", _vx(26, 346)[0], _vx(26, 346)[1], {"blok": false})
	for l in _lampen(): lichtje(voxel(l[0], l[1]).x, voxel(l[0], l[1]).y, 0, l[2], l[3] if l.size() > 3 else Palet.LICHT_D)
	if not avond: _avondplaten()

## [x, y, straal]: waar 's avonds licht is.
func _lampen() -> Array: return [[234, 284, 128], [206, 204, 66], [48, 160, 28, Palet.VUUR], [120, 272, 96], [196, 116, 56]]

## Alle vlokken, los en compleet. hart_* en rand_* zijn dezelfde plaatjes als vlok_* onder de naam die het verhaal gebruikt.
func _vlokken() -> void:
	for q in HARTEN + RANDEN:
		var laag := "hart" if q in HARTEN else "rand"
		beeldje("vlok_" + q, "vlokje", {laag: q})
		beeldje("vlokje_" + q, "vlokje", {laag: q, "klein": true})
		verschoven("%s_%s" % [laag, q], "vlok_" + q, Vector2i.ZERO)
	for h_ in HARTEN:
		for r_ in RANDEN:
			beeldje("vlok_%s_%s" % [h_, r_], "vlokje", {"hart": h_, "rand": r_})
			beeldje("vlokje_%s_%s" % [h_, r_], "vlokje", {"hart": h_, "rand": r_, "klein": true})
			beeldje("vlokje_%s_%s_sneeuw" % [h_, r_], "vlokje", {"hart": h_, "rand": r_, "klein": true, "sneeuw": true})
			beeldje("muur_%s_%s" % [h_, r_], "muurvlok", {"hart": h_, "rand": r_})
	beeldje("vlok_gewoon", "vlokje", {"hart": "ster", "rand": "punt", "rood": false})
	beeldje("vlokje_gewoon", "vlokje", {"hart": "ster", "rand": "punt", "rood": false, "klein": true})
	platen["leeg"] = platen["leeg#0"]

## Wat 's avonds anders is dan alleen donkerder: het kleed zonder zon, de grotere vlam, de sneeuw die licht vangt. Het spel kiest <naam>@avond vanzelf.
func _avondplaten() -> void:
	var kleur = load("res://kern/plekbouw.gd").new()
	kleur.o = o
	kleur.tint = tint
	for l in lichtjes: kleur.lichtjes.append(l)
	var maak := func(ding_id: String, naam: String, als: String, p: Dictionary, px: float, py: float) -> void:
		platen[als + "@avond"] = kleur.uitsnede(_plaat(naam, p), Vector2i(int(px), int(py)))
		if als.ends_with("#0"):
			for d in dingen: if d.id == ding_id: d["avond"] = als + "@avond"
	for k in 5:                                                       # de oude vlokken vangen een zacht randje licht
		var dag := _plaat("wintermuur", {"beeld": k})
		var q := pixel(voxel(0, 0).x, voxel(0, 0).y)
		var nacht: Art.Plaat = kleur.uitsnede(dag, q)
		for y in dag.img.get_height():
			for x in dag.img.get_width():
				var c := dag.img.get_pixel(x, y)
				if c.a > 0.9: nacht.img.set_pixel(x, y, nacht.img.get_pixel(x, y).lerp(c * Color(1.0, 0.92, 0.78), 0.5))
				elif c.a > 0.0: nacht.img.set_pixel(x, y, c)
		platen["wintermuur#%d@avond" % k] = nacht
	for d in dingen: if d.id == "wintermuur": d["avond"] = "wintermuur#0@avond"
	for k in 4: maak.call("kleed", "kleed_vlok", "kleed#%d" % k, {"beeld": k}, KLEED[0], KLEED[1])
	var q := pixel(_vx(KRUK[0], KRUK[1])[0], _vx(KRUK[0], KRUK[1])[1], 12)
	for k in 6: maak.call("kaars", "kaars", "kaars#%d" % k, {"beeld": k, "avond": true}, q.x, q.y)

func _ding(id_: String, naam: String, px: float, py: float, n: int, op := {}) -> void:
	var q := _vx(px, py)
	ding(id_, naam, q[0], q[1], n, op.merged({"blok": false}))

## Plat tegen de muur of op de vloer, precies op de pixel.
func _plat(id_: String, naam: String, px: float, py: float, n: int, op := {}) -> void:
	var q := voxel(px, py)
	ding(id_, naam, q.x, q.y, n, op.merged({"ver": true, "schaduw": false, "blok": false}))

## Iets vasts. `onzichtbaar`: alleen de schaduw telt.
func _neer(naam: String, px: float, py: float, op := {}, onzichtbaar := false) -> void:
	var q := _vx(px, py)
	if onzichtbaar: _schaduw_en_blok(naam, q[0], q[1], {"blok": false}, {})
	else: zet(naam, q[0], q[1], op.merged({"blok": false}))

# ------------------------------------------------------------------ de punt: gevel, dak en nok

func _verf(x: int, y: int, k: Color, t := 1.0, laag := MUUR) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	punt(x, y, k, t)
	_laag[y * b + x] = laag

const DAK := [Color("#D9A673"), Color("#CB9563"), Color("#BC8457"), Color("#A9734D"), Color("#8E5E43"), Color("#74493A")]
const GEVEL := [Color("#F2D2A2"), Color("#E8C08B"), Color("#DBAF79"), Color("#C69665"), Color("#A97A52")]

func _schil() -> void:
	for y in h:
		for x in b:
			var kant := (O.x - x) / 2.0 if x < O.x else (x - O.x) / 2.0
			if y > O.y + kant: continue
			var z := (O.x - x - 0.5) / 2.0
			var hg := (O.y + z - y) / 2.0
			var rand := HALF * hg / HOOG
			if x < O.x and z >= rand and z <= 100.0 - rand: _gevel(x, y, z, hg, minf(z - rand, 100.0 - rand - z))
			elif x < O.x and z > 100.0 - rand: _overkant(x, y, 1.6 * (z - 100.0 + rand), y * 0.8)
			else:
				var t := (O.y + (x - O.x) / 2.0 - y) / 124.0
				var langs := (x - O.x) / 2.0 + HALF * t
				if t <= 1.0: _dak(x, y, t, langs)
				else: _overkant(x, y, (t - 1.0) * 124.0, x + y * 0.5)

## De linker muur: staande planken in een punt, met een balk langs de schuine kanten.
func _gevel(x: int, y: int, z: float, hg: float, af: float) -> void:
	if af < 3.0:
		_verf(x, y, DAK[1] if af > 2.2 else (DAK[3] if af > 0.7 else DAK[5]))
		return
	if hg < 3.0:
		_verf(x, y, DAK[4] if hg < 2.4 else DAK[2])
		return
	# het raam
	var rx := x + 0.5 - M.RM[0]
	var ry := y + 0.5 - M.RM[1]
	if M.in_glas(rx, ry, M.RR + 3.0):
		if M.in_glas(rx, ry): _buiten(x, y, rx, ry)
		elif M.in_glas(rx, ry, M.RR + 2.2): _verf(x, y, Palet.WITHOUT[0 if ry + rx * 0.5 > 0 else 2])
		else: _verf(x, y, GEVEL[4])
		return
	if _deur(x, y, z - HALF, hg): return
	var plank := floori(z / 5.5)
	var c: Color = GEVEL[1 if Ruis.punt(plank, 3, 5) < 0.6 else 2]
	if fposmod(z, 5.5) < 0.5: c = GEVEL[4]
	elif fposmod(z, 5.5) < 1.0: c = GEVEL[0]
	elif Ruis.vlek(z * 3.0, hg * 0.4, 3.0, 4) > 0.76: c = GEVEL[3]
	if Ruis.heel(plank, floori(hg / 9.0), 8) % 7 == 0 and Vector2(fposmod(z, 5.5) - 2.8, fposmod(hg, 9.0) - 4.0).length() < 1.1: c = GEVEL[4]
	if af < 5.0: c = c * Color(0.88, 0.85, 0.90)
	_verf(x, y, _hoogte(c, y) * Color(0.97, 0.95, 0.98))

## Naar boven toe wordt het donkerder.
func _hoogte(c: Color, y: int) -> Color:
	return c * (Color(0.86, 0.82, 0.88) if y < 14 else (Color(0.93, 0.90, 0.93) if y < 40 else Color.WHITE))

## Buiten: de lucht, de slapende bergen, de den en de waslijn. 's Avonds groen en roze poollicht.
func _buiten(x: int, y: int, rx: float, ry: float) -> void:
	if M.in_kruis(rx, ry):
		_verf(x, y, Palet.WITHOUT[0 if rx > -0.8 else 1])
		return
	var k: Color
	var recht := ry + rx * 0.35
	if avond:
		var golf := recht + 5.0 * sin(rx * 0.17) + 2.0 * sin(rx * 0.43 + 1.0)
		k = Color("#4B5596") if recht < -10 else Color("#5B64A6")
		if golf > -17 and golf < 2:
			var f := (golf + 17.0) / 19.0
			var streep := Ruis.vlek(rx * 1.6, 2.0, 3.0, 4)
			if streep > 0.22: k = (Color("#E59AC4") if f < 0.30 else (Color("#A6A5D8") if f < 0.42 else (Color("#7FE0B4") if f < 0.8 else Color("#6CB8B4")))).lerp(k, 0.12 if streep > 0.5 else 0.45)
		elif Ruis.heel(x, y, 3) % 41 == 0: k = Color("#FFF6D8")
	else: k = Color("#A9CFEC") if recht < -14 else (Color("#C0DCF0") if recht < -4 else Color("#DCEBF5"))
	var berg := 6.0 - 10.0 * maxf(0.0, 1.0 - absf(rx + 10.0) / 14.0) - 3.0 * sin(rx * 0.3)
	if recht > berg: k = (Color("#CFC6E6") if recht > berg + 5 else Color("#F2EFFA")) if not avond else (Color("#6A6BA8") if recht > berg + 5 else Color("#9A9ACB"))
	if recht > 9.0 + 1.5 * sin(rx * 0.25): k = Color("#FFFFFF") if not avond else Color("#A9B6E2")
	# de den, rechts
	var dy := recht + 15.0
	if dy > 0 and dy < 30:
		var br := 2.0 + fposmod(dy, 8.0) * 0.9 + dy * 0.16
		if absf(rx - 13.0) < br:
			k = Palet.NAALD[4] if not avond else Color("#3F5C7E")
			if fposmod(dy, 8.0) > 5.6 - absf(rx - 13.0) * 0.2: k = Color("#F4F8FC") if not avond else Color("#93A6D6")
	# de waslijn met een paarse sok
	if absf(recht - 1.0 - rx * rx * 0.004) < 0.6 and rx < 8: k = Color("#8A6E66") if not avond else Color("#4C4A72")
	if rx > -14 and rx < -10 and recht > 1.5 and recht < 8 or rx > -14 and rx < -7.5 and recht >= 6 and recht < 9: k = M.LILA[0] if recht < 6.0 and int(recht) % 3 == 0 else M.PAARS[1]
	if avond and k in [M.PAARS[1], M.LILA[0]]: k = Palet.LILA[5]
	if not avond and posmod(int(rx - recht * 0.8), 34) in [2, 3, 4, 8]: k = k.lerp(Color.WHITE, 0.4)
	_verf(x, y, k, 1.0, LUCHT)

## De rode deur, van binnen. z = opzij van het midden, hg = hoog.
func _deur(x: int, y: int, z: float, hg: float) -> bool:
	var boog := Vector2(z, maxf(0.0, hg - 22.0)).length()
	if boog > 10.6 or hg > 33: return false
	if boog > 8.6:
		_verf(x, y, Palet.WITHOUT[0] if boog < 9.9 and z < 0 else (Palet.WITHOUT[2] if boog < 9.9 else GEVEL[4]))
		return true
	if boog > 8.0:
		_verf(x, y, M.ROOD[4])
		return true
	var c: Color = M.ROOD[1]
	if fposmod(z + 20.0, 4.0) < 0.5: c = M.ROOD[3]
	elif fposmod(z + 20.0, 4.0) > 3.4: c = M.ROOD[0]
	if hg > 6.0 and hg < 9.0 or hg > 26.6 and hg < 28.6: c = M.ROOD[2] if not hg > 8.4 and not hg > 28.0 else M.ROOD[0]
	# het hartje is een gat: daar komt het licht door
	var u := z / 3.6
	var v := (hg - 20.6) / 3.4
	var f := pow(u * u + v * v - 1.0, 3.0) - u * u * v * v * v
	var u2 := z / 4.7
	var v2 := (hg - 20.6) / 4.5
	if pow(u2 * u2 + v2 * v2 - 1.0, 3.0) - u2 * u2 * v2 * v2 * v2 < 0.0: c = M.ROOD[4]
	if f < 0.0: c = Color("#FFF3C6") if not avond else Palet.LICHT_D
	# de klink met een mutsje
	var kl := Vector2(z + 5.4, hg - 15.0)
	if kl.length() < 1.8: c = Palet.GEEL[3]
	if kl.y > 1.2 and Vector2(kl.x, (kl.y - 1.2) * 0.8).length() < 2.2: c = M.PAARS[2]
	if kl.y > 0.2 and kl.y < 1.7 and absf(kl.x) < 2.9 or kl.y > -2.4 and kl.y < 1.0 and absf(kl.x) > 1.9 and absf(kl.x) < 2.9: c = Palet.GEEL[4]
	if hg < 1.6: c = M.ROOD[4]
	_verf(x, y, c * Color(0.97, 0.95, 0.98) if c != Palet.LICHT_D else c)
	return true

## Het schuine dak rechts: liggende planken, met spanten van de vloer naar de nok.
func _dak(x: int, y: int, t: float, langs: float) -> void:
	var px := t * 124.0
	if px < 5.0:
		_verf(x, y, DAK[5] if px < 4.0 else DAK[1])
		return
	if px > 116.0:                                                     # de nokbalk
		var q := px - 116.0
		var c: Color = GEVEL[0] if q > 6.4 else (GEVEL[1] if q > 3.6 else (GEVEL[3] if q > 1.0 else DAK[5]))
		if Ruis.heel(floori(langs / 3.0), int(q), 3) % 9 == 0 and q > 1.0: c = GEVEL[2]
		_verf(x, y, c)
		return
	for s: float in [30.0, 78.0]:
		var d := langs - s
		if absf(d) < 2.6:
			var c: Color = GEVEL[1] if d > 1.4 else (GEVEL[2] if d > -1.4 else GEVEL[3])
			if absf(d) > 2.1: c = DAK[5]
			_verf(x, y, _hoogte(c, y) * Color(0.95, 0.93, 0.96))
			return
	var plank := floori(px / 11.0)
	var in_ := fposmod(px, 11.0)
	var c: Color = DAK[1 + int(Ruis.punt(plank, 2, 6) > 0.5)]
	if in_ < 1.0: c = DAK[5]
	elif in_ < 2.0: c = DAK[3]
	elif in_ > 10.0: c = DAK[0]
	elif Ruis.vlek(langs * 0.7 + plank * 9.0, px * 1.3, 4.0, 5) > 0.70: c = DAK[3]
	var kop := fposmod(langs + Ruis.heel(plank, 4, 6) % 40, 52.0)
	if kop < 0.6 and in_ >= 1.0: c = DAK[4]
	if px > 104.0: c = c * Color(0.86, 0.82, 0.88)
	_verf(x, y, _hoogte(c, y))

## Voorbij de nok: de andere kant van het dak, in de schaduw.
func _overkant(x: int, y: int, d: float, langs: float) -> void:
	var in_ := fposmod(d, 12.0)
	var c: Color = DAK[4]
	if d < 5.0: c = DAK[5]
	elif in_ < 1.4: c = Color("#5F3B32")
	elif in_ > 10.6: c = DAK[3]
	elif Ruis.vlek(langs * 0.5, d * 1.4, 4.0, 7) > 0.72: c = DAK[5]
	if d > 30.0: c = c * Color(0.88, 0.85, 0.90)
	_verf(x, y, c)

## Overdag valt er een koele baan uit het raam op de planken.
func _licht_op_de_vloer() -> void:
	if avond: return
	for y in range(150, 300):
		for x in range(60, 230):
			if _laag[y * b + x] != GROND: continue
			var q := voxel(x, y)
			var d := Vector2(q.x - 25.0, q.y - 51.0)
			if d.length() > 12.0 or _sch[_i(roundi(q.x), roundi(q.y))] == 1 or absf(d.x) < 1.1 or absf(d.y) < 1.1: continue
			punt(x, y, Color("#FFF6DC"), 0.48)
