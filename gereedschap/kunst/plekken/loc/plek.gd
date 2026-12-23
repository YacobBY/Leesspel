# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De stuurhut van de vroege trein, met het dak eraf. Achter een platte wand met de grote koperen ketel (de blikvanger) en de smalle voorruit,
## links een schuine wand vol krijtstreepjes met een rond raam, rechts een schuine wand met de watten, het hoorntje en het zijraam.
## De vloer is een plaat met een rood met gouden rand; vooraan de opstap. Buiten is het herfst (deze plek speelt alleen in aflevering 2).
##
## Voor het verhaal (tmp/plan/seizoen/verbouwing2.md): `ruit` heeft drie toestanden: "ruit_boom" (zo staat hij er), "ruit_licht", "ruit_vrij".
## `hoorntje` = praten door de lijn, zonder grapje. `gast` = Rem, op zijn twee versleten plekken naast de rem.

const HOEK := 31                 ## de platte wand loopt waar x + z = HOEK
const OX := 141
const OY := 165
const L := OX - HOEK * 2         ## de linker hoek van de platte wand in pixels ...
const R := OX + HOEK * 2         ## ... en de rechter
const VOET := OY + HOEK          ## de voet van de platte wand
const TOP := 44                  ## zo hoog eindigen de wanden in de hoeken; de platte wand bolt naar het midden nog 16 op
const LAMBRI := 32               ## zoveel pixels hoog is het rode deel onderaan
const ROND := Vector3(37, 98, 20)      ## het ronde raam: px, hoogte langs de wand, straal
const ZIJ := Rect2(238, 88, 25, 40)    ## het zijraam rechts: px, hoogte, breed, hoog
const RUIT := Rect2i(103, 50, 76, 32)  ## de voorruit
const HOUT_ := Palet.HOUT

static func _v(px: float, py: float) -> Array:
	var s := py - OY
	var d := (px - OX) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

func gegevens() -> Dictionary:
	var vloer_: Array = []
	for q in [[66, 236], [98, 224], [186, 224], [214, 240], [262, 264], [262, 292], [204, 330], [170, 337], [92, 337], [10, 288], [10, 262]]: vloer_.append(_v(q[0], q[1]))
	return {
		"naam": "In de trein", "gebied": "dorp", "binnen": true, "geluid": "trein", "avond": true,
		"vloer": vloer_,
		"staan": {"speler": _v(158, 322) + [0], "maatje": _v(104, 320) + [0], "gast": _v(124, 246) + [0], "gast2": _v(196, 270) + [3]},
		"uitgangen": [{"id": "perron", "naar": "station", "vlak": [108, 324, 68, 36], "loop": _v(140, 332), "richting": "voor"}],
		"grapjes": [
			# al drie jaar oefent hij heel zacht. En er woont iemand in die dat wel fijn vindt
			{"id": "fluit", "ding": "fluit", "geluid": "touw", "zin": "Tuut! Pardon. Ik fluit al drie jaar zacht.",
				"doet": [{"beeld": "fluit#1", "ms": 260}, {"geluid": "treinfluit"}, {"beeld": "fluit#2", "ms": 260}, {"beeld": "fluit#3", "ms": 420}, {"beeld": "fluit#1", "ms": 160}, {"beeld": "fluit#0", "ms": 100}],
				"derde_zin": "Ik hoor niets. Heerlijk hier.",
				"derde": [{"beeld": "fluit#1", "ms": 200}, {"geluid": "plop"}, {"beeld": "fluit#4", "ms": 260}, {"beeld": "fluit#5", "ms": 900}, {"beeld": "fluit#6", "ms": 260}, {"beeld": "fluit#5", "ms": 500}, {"beeld": "fluit#6", "ms": 260}, {"beeld": "fluit#5", "ms": 700}, {"geluid": "giechel"}, {"beeld": "fluit#4", "ms": 200}, {"beeld": "fluit#0", "ms": 100}]},
			{"id": "ketel", "ding": "ketel", "geluid": "stoom", "zin": "Pff. Ik kook al drie jaar. Voor de thee.",
				"doet": [{"beeld": "ketel#2", "ms": 220}, {"schud": 1}, {"beeld": "ketel#3", "ms": 260}, {"beeld": "ketel#4", "ms": 420}, {"beeld": "ketel#3", "ms": 200}, {"beeld": "ketel#2", "ms": 240}, {"beeld": "ketel#0", "ms": 100}],
				"derde_zin": "Deur dicht! Het tocht.",
				"derde": [{"geluid": "piep"}, {"beeld": "ketel#5", "ms": 260}, {"beeld": "ketel#6", "ms": 700}, {"geluid": "hee"}, {"beeld": "ketel#7", "ms": 340}, {"beeld": "ketel#6", "ms": 240}, {"beeld": "ketel#7", "ms": 700}, {"beeld": "ketel#5", "ms": 160}, {"geluid": "deur_dicht"}, {"beeld": "ketel#2", "ms": 160}, {"schud": 1}, {"beeld": "ketel#0", "ms": 100}]},
			{"id": "streepjes", "ding": "streepjes", "geluid": "tik", "zin": "Elke dag één streep. De wand is bijna vol.",
				"doet": [{"beeld": "streepjes#1", "ms": 320}, {"beeld": "streepjes#2", "ms": 180}, {"geluid": "tik"}, {"beeld": "streepjes#1", "ms": 180}, {"beeld": "streepjes#2", "ms": 180}, {"geluid": "tik"}, {"beeld": "streepjes#1", "ms": 700}, {"beeld": "streepjes#0", "ms": 100}],
				"derde_zin": "Ik help mee. Dit is die van vandaag.",
				"derde": [{"geluid": "touw"}, {"beeld": "streepjes#3", "ms": 260}, {"beeld": "streepjes#4", "ms": 400}, {"geluid": "schuif"}, {"beeld": "streepjes#5", "ms": 260}, {"beeld": "streepjes#6", "ms": 900}, {"deeltjes": "ster"}, {"beeld": "streepjes#4", "ms": 260}, {"beeld": "streepjes#3", "ms": 220}, {"beeld": "streepjes#0", "ms": 100}]},
			{"id": "hendel", "ding": "hendel", "geluid": "krak", "zin": "Niet trekken! Ik slaap al drie jaar.",
				"doet": [{"beeld": "hendel#1", "ms": 130}, {"beeld": "hendel#2", "ms": 130}, {"beeld": "hendel#1", "ms": 130}, {"beeld": "hendel#3", "ms": 1000}, {"beeld": "hendel#2", "ms": 130}, {"geluid": "gaap"}, {"beeld": "hendel#0", "ms": 100}],
				"derde_zin": "Goed, één pufje dan. Pf!",
				"derde": [{"beeld": "hendel#3", "ms": 500}, {"geluid": "zucht"}, {"beeld": "hendel#4", "ms": 260}, {"geluid": "poef"}, {"beeld": "hendel#5", "ms": 360}, {"beeld": "hendel#6", "ms": 520}, {"beeld": "hendel#3", "ms": 500}, {"beeld": "hendel#0", "ms": 100}]},
			{"id": "meter", "ding": "meter", "geluid": "tik", "zin": "Mijn wijzer staat op vier. Net als de klok.",
				"doet": [{"beeld": "meter#1", "ms": 150}, {"beeld": "meter#2", "ms": 150}, {"beeld": "meter#1", "ms": 150}, {"beeld": "meter#2", "ms": 150}, {"beeld": "meter#3", "ms": 900}, {"beeld": "meter#0", "ms": 100}],
				"derde_zin": "Tik niet zo. Daar word ik heet van.",
				"derde": [{"geluid": "tiktak"}, {"beeld": "meter#3", "ms": 260}, {"beeld": "meter#4", "ms": 400}, {"schud": 1}, {"beeld": "meter#5", "ms": 500}, {"geluid": "stoom"}, {"beeld": "meter#6", "ms": 600}, {"beeld": "meter#5", "ms": 400}, {"beeld": "meter#4", "ms": 400}, {"beeld": "meter#0", "ms": 100}]},
			{"id": "watten", "ding": "watten", "geluid": "zoef", "zin": "Wij zijn watten. Wij houden van stil.",
				"doet": [{"beeld": "watten#1", "ms": 170}, {"beeld": "watten#2", "ms": 170}, {"beeld": "watten#1", "ms": 170}, {"beeld": "watten#3", "ms": 1200}, {"beeld": "watten#2", "ms": 150}, {"beeld": "watten#0", "ms": 100}],
				"derde_zin": "Twee zijn er weg. Die zitten in Rem.",
				"derde": [{"beeld": "watten#1", "ms": 170}, {"beeld": "watten#2", "ms": 170}, {"geluid": "plop"}, {"beeld": "watten#4", "ms": 700}, {"beeld": "watten#5", "ms": 500}, {"beeld": "watten#4", "ms": 900}, {"beeld": "watten#0", "ms": 100}]},
			{"id": "stoeltje", "ding": "stoeltje", "geluid": "klop", "zin": "Ga zitten! O nee. Jij staat ook liever?",
				"doet": [{"beeld": "stoeltje#1", "ms": 110}, {"geluid": "bonk"}, {"beeld": "stoeltje#2", "ms": 900}, {"hop": 3}, {"beeld": "stoeltje#3", "ms": 700}, {"beeld": "stoeltje#2", "ms": 500}, {"beeld": "stoeltje#1", "ms": 160}, {"beeld": "stoeltje#0", "ms": 100}],
				"derde_zin": "Rem zat nog nooit. Ik ben als nieuw.",
				"derde": [{"beeld": "stoeltje#2", "ms": 500}, {"beeld": "stoeltje#1", "ms": 70}, {"geluid": "klop"}, {"beeld": "stoeltje#4", "ms": 900}, {"hop": 4}, {"deeltjes": "ster"}, {"beeld": "stoeltje#5", "ms": 700}, {"beeld": "stoeltje#0", "ms": 100}]}],
		"verstop": [
			_plekje("onder_het_stoeltje", 52, 290, "stoeltje"),
			_plekje("bij_de_watten", 208, 214, ""),
			_plekje("op_de_plank", 197, VOET, "").merged({"y": 46.5}, true),
			_plekje("achter_de_hendel", 246, 232, "hendel"),
			_plekje("bij_de_deur", 194, 310, "")],
	}

static func _plekje(id_: String, px: float, py: float, achter_: String) -> Dictionary:
	var q := _v(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter_}

func bouw() -> void:
	maat(270, 360, Vector2i(OX, OY))
	tint = Vector3(0.60, 0.51, 0.62)
	# --- buiten
	lucht("dag", 214, {"wolken": 0})
	wolk(212, 24, 30, 4)
	wolk(34, 14, 20, 7)
	grond("eigen/vloer", 192, {"zij": "eigen/rand"})
	var hut := veelhoek([[-90, -90], [100, -90], [100, 73], [76, 97], [-90, 97]])
	verhoog(zonder(overal(), hut), -22, 0.0, {"top": "eigen/buiten"})
	na_grond(_teken_buiten)
	na_grond(_teken_wanden)
	na_grond(_teken_vloer)
	# --- achter
	zet("ketelvat", 16, 16, {"ver": true})
	_hang("ruit", ["ruit_boom"], RUIT.position.x, RUIT.position.y, {"model": "ruit", "p": {"stand": "boom"}})
	for s in ["licht", "vrij"]: beeldje("ruit_" + s, "ruit", {"stand": s})
	_hang("blaadje_ruit", _rij("blaadje_ruit", 10), RUIT.position.x, RUIT.position.y, {"model": "blaadjes", "ms": 260, "p": {"b": RUIT.size.x, "h": RUIT.size.y, "zaad": 3}})
	_hang("blaadje_raam", _rij("blaadje_raam", 10), 20, 100, {"model": "blaadjes", "ms": 300, "p": {"b": 34, "h": 34, "zaad": 8, "n": 1}})
	_hang("blaadje_lucht", _rij("blaadje_lucht", 12), 0, 0, {"model": "blaadjes", "ms": 280, "p": {"b": 70, "h": 58, "zaad": 5, "n": 2}})
	_hang("fluit", ["fluit#0"], 90, 60, {"model": "fluit"})
	for i in range(1, 7): beeldje("fluit#%d" % i, "fluit", {"beeld": i})
	_hang("ketel", ["ketel#0", "ketel#1"], 141, 158, {"model": "ketel", "ms": 420})
	for i in range(2, 8): beeldje("ketel#%d" % i, "ketel", {"beeld": i})
	_hang("meter", ["meter#0"], 141, 119, {"model": "meter"})
	for i in range(1, 7): beeldje("meter#%d" % i, "meter", {"beeld": i})
	var plank := voxel(190, 103)
	zet("plankje", plank.x, plank.y, {"ver": true})
	_hang("theepot", _rij("theepot", 5), 190, 103, {"model": "theepot", "ms": 320})
	# --- links en rechts
	_hang("streepjes", ["streepjes#0"], 40, 176, {"model": "streepjes"})
	for i in range(1, 7): beeldje("streepjes#%d" % i, "streepjes", {"beeld": i})
	_hang("watten", ["watten#0"], 219, 100, {"model": "watten"})
	for i in range(1, 6): beeldje("watten#%d" % i, "watten", {"beeld": i})
	_hang("hoorntje", ["hoorntje"], 246, 162, {"model": "hoorntje"})
	# --- op de vloer
	var q := _v(228, 236)
	ding("hendel", "hendel", q[0], q[1], 7, {"lus": false, "blok": [q[0] - 4, q[1] - 4, q[0] + 5, q[1] + 5]})
	q = _v(158, 251)
	zet("rem", q[0], q[1], {"blok": [q[0] - 3, q[1] - 3, q[0] + 4, q[1] + 4]})
	q = _v(42, 280)
	ding("stoeltje", "stoeltje", q[0], q[1], 6, {"lus": false})
	q = _v(197, 337)
	zet("deurtje", q[0], q[1], {"blok": false})
	q = _v(66, 228)
	zet("kolenkit", q[0], q[1])
	# --- 's avonds: alleen de gloed van het deurtje en een lampje
	var lamp := voxel(196, 50)
	zet("lampje", lamp.x, lamp.y, {"ver": true})
	# (de gloed zit laag: anders wordt het buiten achter de voorruit ook licht)
	lichtjes.append([Vector2i(141, 200), 180, Palet.VUUR])
	lichtjes.append([Vector2i(200, 80), 72, Palet.LICHT_D])

static func _rij(naam: String, n: int) -> Array:
	var uit: Array = []
	for i in n: uit.append("%s#%d" % [naam, i])
	return uit

## Iets plats aan een wand: het nulpunt van de plaat ligt op pixel (px, py). Meer dan een naam = het beweegt vanzelf.
func _hang(id_: String, namen: Array, px: int, py: int, op: Dictionary) -> void:
	for i in namen.size(): beeldje(namen[i], op.model, op.get("p", {}).merged({"beeld": i}))
	var q := voxel(px, py)
	dingen.append({"id": id_, "plaat": namen[0], "x": q.x, "z": q.y, "y": 0, "d": 0, "ver": true, "beeld": namen, "ms": op.get("ms", 150), "lus": namen.size() > 1})

# ------------------------------------------------------------------ buiten, boven en onder de hut

func _z(px: int, py: int, k: Color, laag := MUUR) -> void:
	if px < 0 or py < 0 or px >= b or py >= h: return
	punt(px, py, k)
	_laag[py * b + px] = laag

## Herfstbomen achter de hut: bollen blad, licht rechtsboven.
func _teken_buiten() -> void:
	for t: Array in [[-6, 64, 34, 0], [30, 78, 26, 1], [66, 66, 22, 3], [216, 62, 24, 2], [250, 74, 30, 0], [276, 50, 26, 1]]:
		_kruin(t[0], t[1], t[2], t[3])
	# de paal van de praatlijn: de draad komt uit het zijraam en gaat hier verder, het dal in
	for y in range(20, 96):
		for x in 3: _z(246 + x, y, HOUT_[4 - x] if y % 11 else HOUT_[5], VERTE)
	for x in range(239, 256):
		for y in 2: _z(x, 26 + y, HOUT_[3 + y], VERTE)
	for x in [240, 253]:
		for y in 3:
			for i in 2: _z(x + i, 23 + y, Palet.WITHOUT[0 if i else 1], VERTE)
	for x in range(195, b):
		_z(x, 23 - roundi((241.0 - x) * 0.32 - 9.0 * sin(clampf((241.0 - x) / 46.0, 0, 1) * PI)) if x < 241 else 23 + (x - 241) / 5, Palet.ROOD[3], VERTE)

func _kruin(cx: int, cy: int, r: int, soort: int) -> void:
	var rij: Array = [Jaar.ORANJE.slice(0, 4), Jaar.GOUD.slice(0, 4), Jaar.ROOD.slice(1, 5), Jaar.GOUD.slice(1, 5)][soort]      # uit Jaar: dan kleurt het mee met de kleur die het kind kiest
	for y in range(-r, r + 40):
		for x in range(-r, r + 1):
			var hap := (Ruis.vlek((cx + x) * 1.0 + 90, (cy + y) * 1.0 + 90, 7.0, soort + 4) - 0.5) * 9.0
			var d := Vector2(x, mini(y, 0)).length() + hap
			if d > r: continue
			var l := (x * 0.5 - y) / float(r) + (Ruis.vlek((cx + x) * 1.0, (cy + y) * 1.0, 4.0, soort + 11) - 0.5) * 1.5
			var c: Color = rij[0] if l > 0.95 else (rij[1] if l > 0.45 else (rij[2] if l > -0.25 else rij[3]))
			c = c.lerp(Color("#E4EEF2"), 0.10)
			_z(cx + x, cy + y, Color(c.r * 0.66, c.g * 0.72, c.b) if avond else c, VERTE)

# ------------------------------------------------------------------ de drie wanden

func _voet(px: int) -> int:
	return VOET + ((L - px) / 2 if px < L else ((px - R) / 2 if px >= R else 0))

func _dak(px: int) -> int:
	if px < L: return TOP + (L - px) / 2
	if px >= R: return TOP + (px - R) / 2
	return TOP - roundi(16.0 * (1.0 - pow((px - OX) / float(R - OX), 2.0)))

func _teken_wanden() -> void:
	for px in b:
		var kant := 0 if px < L else (2 if px >= R else 1)
		var voet := _voet(px)
		var dak := _dak(px)
		for py in range(dak - 6, voet):
			if py < 0: continue
			_z(px, py, _wandkleur(px, py, kant, voet - 1 - py, py - dak))
	# de stijlen in de hoeken: rood met een gouden bies
	for x0 in [L, R]:
		for py in range(TOP - 1, VOET + 2):
			for dx in range(-3, 4):
				var k: Color = [Palet.ROOD[4], Palet.ROOD[3], Palet.ROOD[2], Palet.GEEL[2], Palet.ROOD[2], Palet.ROOD[1], Palet.ROOD[4]][dx + 3]
				_z(x0 + dx, py, k)

func _wandkleur(px: int, py: int, kant: int, v: int, onder: int) -> Color:
	var w := Palet.WITHOUT
	# de rand van het dak dat eraf is
	if onder < 0:
		if onder == -6: return w[3]
		return w[0] if onder < -3 else (w[1] if onder < -1 else w[2])
	if onder < 2: return Palet.ROOD[4]
	if onder < 4: return Palet.GEEL[2] if onder == 2 else Palet.GEEL[4]
	var c: Color
	var schaduw := 0.90 if onder < 9 else 1.0
	if kant == 1:
		c = _achterwand(px, py, v)
	elif kant == 0:
		c = _linkerwand(px, py, v)
	else:
		c = _rechterwand(px, py, v)
	var tn: Vector3 = [Vector3(0.98, 0.97, 0.96), Vector3(0.92, 0.90, 0.92), Vector3(0.82, 0.80, 0.86)][kant]
	if c.a < 0.99: return Color(c, 1.0)               # een raam: al klaar
	return Color(c.r * tn.x * schaduw, c.g * tn.y * schaduw, c.b * tn.z * schaduw)

## Rood onderaan, met een gouden lat erboven.
func _lambri(langs: int, v: int) -> Color:
	if v < 3: return Palet.ROOD[4]
	if v >= LAMBRI - 3: return Palet.GEEL[1] if v == LAMBRI - 1 else (Palet.GEEL[2] if v == LAMBRI - 2 else Palet.GEEL[4])
	var u := posmod(langs, 22)
	if u == 0: return Palet.ROOD[4]
	if u in [3, 19] and v > 6 and v < LAMBRI - 6 or (v in [6, LAMBRI - 6] and u >= 3 and u <= 19): return Palet.GEEL[3]
	return Palet.ROOD[2] if u < 19 else Palet.ROOD[3]

func _hout(langs: int, v: int) -> Color:
	var t := Palet.HOUT
	var nr := floori(langs / 13.0)
	var u := posmod(langs, 13)
	if u == 0: return t[6]
	var c: Color = t[4].lerp(t[5], 0.15 + 0.4 * Ruis.punt(nr, 1, 7))
	if u == 1: return c.lerp(t[3], 0.4)
	if Ruis.punt(u + nr * 13, v >> 4, 5) < 0.12: return c.lerp(t[5], 0.5)
	return c

func _achterwand(px: int, py: int, v: int) -> Color:
	var r := Rect2i(RUIT.position - Vector2i(3, 3), RUIT.size + Vector2i(6, 6))
	if r.has_point(Vector2i(px, py)):
		var d := mini(mini(px - r.position.x, r.end.x - 1 - px), mini(py - r.position.y, r.end.y - 1 - py))
		var hoek := mini(px - r.position.x, r.end.x - 1 - px) + mini(py - r.position.y, r.end.y - 1 - py)
		if hoek > 4: return [Palet.GEEL[4], Palet.GEEL[1], Palet.GEEL[3]][mini(d, 2)] if d < 3 else Palet.LUCHT["dag"][3]
	if v < LAMBRI: return _lambri(px - L - 7, v)
	# koperen platen met klinknagels
	var k := Palet.BAKSTEEN
	var ux := posmod(px - L - 7, 22)
	var uy := posmod(v - LAMBRI, 30)
	if ux == 0 or uy == 0: return k[4].lerp(Palet.HOUT[6], 0.35)
	if (ux in [3, 4] or ux in [18, 19]) and uy in [3, 4] or (ux in [3, 4] or ux in [18, 19]) and uy in [26, 27]: return k[1] if (uy in [4, 27]) else k[4]
	var c: Color = k[3].lerp(k[4], 0.30 + 0.35 * Ruis.punt(floori((px - L - 7) / 22.0), floori((v - LAMBRI) / 30.0), 3))
	if ux == 1 or uy == 29: c = c.lerp(k[1], 0.35)
	return c

func _linkerwand(px: int, py: int, v: int) -> Color:
	var d := Vector2(px - ROND.x, v - ROND.y).length()
	if d < ROND.z: return Color(_uitzicht_perron(px, py), 0.5)
	if d < ROND.z + 4.0: return Palet.GEEL[4] if d > ROND.z + 3.0 or d < ROND.z + 0.8 else (Palet.GEEL[1] if v > ROND.y + 6 else Palet.GEEL[2])
	if v < LAMBRI: return _lambri(px + 9, v)
	var c := _hout(px, v)
	if d < ROND.z + 7.0 or px > L - 4: return c
	return c.lerp(Palet.WITHOUT[0], 0.86) if _krijt(px, v) else c

## Streepjes in bosjes van vijf, rij na rij. Onderaan is het laatste rijtje nog niet vol (daar hangt het krijtje: het ding `streepjes`).
func _krijt(px: int, v: int) -> bool:
	var rij := floori((v - LAMBRI - 4) / 12.0)
	var y := posmod(v - LAMBRI - 4, 12)
	if rij == 0 or rij == 1 and px > 12: return false
	if rij > 9: return false
	var q := px - 2 - (rij % 2) * 3
	var bos := floori(q / 15.0)
	var x := posmod(q, 15)
	y -= Ruis.heel(bos, rij, 6) % 3 - 1
	if y < 1 or y > 9: return false
	for i in 4:
		if x == 2 + i * 3 + (1 if y > 6 and Ruis.punt(bos * 4 + i, rij, 2) > 0.6 else 0): return y < 9 - Ruis.heel(bos * 4 + i, rij, 9) % 2
	return x <= 12 and roundi(2.0 + x * 0.5) == y

## Het perron: het gele stationshuis met de paarse nok en de klok, die op vier uur staat.
func _uitzicht_perron(px: int, py: int) -> Color:
	var x := px - 37
	var y := py - 118
	var sch := y - floori(x * 0.5)
	var c: Color = Palet.LUCHT["dag"][3 if y < -6 else 4]
	if x > 6 and y < 4 + (x % 5): c = Jaar.ORANJE[1 + (x * 3 + y * 5 & 7) / 4]
	if absi(x + 5) < 14 and y > -20 + absi(x + 5) and y < 16: c = Palet.PLEISTER[1]
	if absi(x + 5) < 17 and y > -22 + absi(x + 5) and y < -17 + absi(x + 5): c = Palet.LILA[3]
	var k := Vector2(x + 5, y + 4)
	if k.length() < 8.4: c = Palet.GEEL[3] if k.length() > 6.6 else Palet.WITHOUT[0]
	if k.length() < 5.5 and (absf(k.x) < 0.8 and k.y < 0.5 or absf(k.y - k.x * 0.58) < 0.8 and k.x > 0 and k.x < 4.4): c = Color("#5B4A55")
	if y >= 9: c = Palet.ZAND[1] if y > 10 else Palet.ZAND[4]
	if y > 11 and Ruis.punt(x >> 1, y >> 1, 4) > 0.8: c = Jaar.ORANJE[2]
	if posmod(sch + x * 2, 19) in [3, 4]: c = c.lerp(Color.WHITE, 0.45)
	return c if not avond else Color(c.r * 0.52, c.g * 0.52, c.b * 0.78) if k.length() > 6.6 else Palet.LICHT.lerp(c, 0.5)

func _rechterwand(px: int, py: int, v: int) -> Color:
	var r := ZIJ
	if px >= r.position.x - 3 and px < r.end.x + 3 and v >= r.position.y - 3 and v < r.end.y + 3:
		var d := minf(minf(px - r.position.x + 3, r.end.x + 2 - px), minf(v - r.position.y + 3, r.end.y + 2 - v))
		if d < 3: return Palet.GEEL[4] if d < 1 else (Palet.GEEL[2] if d < 2 else Palet.GEEL[3])
		return Color(_uitzicht_zij(px, py), 0.5)
	if v < LAMBRI: return _lambri(px - R + 18, v)
	return _hout(px - R, v)

## Goud blad, met de paal van de praatlijn ervoor.
func _uitzicht_zij(px: int, py: int) -> Color:
	var c: Color = Palet.LUCHT["dag"][3]
	var n := Ruis.vlek(px * 1.0, py * 1.0, 6.0, 5)
	if py > 104 + (px - 238) / 3 - int(n * 16.0): c = Jaar.ORANJE[1] if n > 0.55 else (Jaar.ORANJE[2] if n > 0.38 else Jaar.ORANJE[3])
	if px in [254, 255]: c = Palet.HOUT[4] if px == 254 else Palet.HOUT[3]
	if py in [100, 101] and px > 249 and px < 260: c = Palet.HOUT[4]
	if posmod(px + py, 23) in [3, 4]: c = c.lerp(Color.WHITE, 0.4)
	return c if not avond else Color(c.r * 0.45, c.g * 0.45, c.b * 0.72)

# ------------------------------------------------------------------ licht en slijtage op de vloer

func _teken_vloer() -> void:
	# de voet van de wanden is wat donkerder
	for px in b:
		for i in 7:
			var py := _voet(px) + i
			if _laag[py * b + px] == GROND: punt(px, py, Palet.HOUT[5], 0.30 - i * 0.04)
	# twee versleten plekken, precies zo groot als zijn poten
	for q in [[115, 243], [131, 248]]:
		for y in range(-5, 6):
			for x in range(-9, 10):
				var d := pow(x / 7.5, 2.0) + pow(y / 4.0, 2.0)
				if d < 1.0: punt(q[0] + x, q[1] + y, Palet.HOUT[0], 0.75)
				elif d < 1.45: punt(q[0] + x, q[1] + y, Palet.HOUT[4], 0.35)
	_teken_opstap()
	if avond: return
	# licht door het ronde raam, en de gloed van het deurtje
	for py in range(200, 337):
		for px in b:
			if _laag[py * b + px] != GROND: continue
			var a := Vector2((px - 78) / 40.0, (py - 286 - (px - 78) * 0.18) / 17.0).length()
			if a < 1.0 or a < 1.08 and (px + py) % 2: punt(px, py, Palet.LICHT.lerp(Color.WHITE, 0.4), 0.38)
			var g := Vector2((px - 141) / 62.0, (py - 212) / 26.0).length()
			if g < 1.0: punt(px, py, Palet.VUUR, 0.10 + 0.22 * ceilf((1.0 - g) * 4.0 + ((px + py) % 2) * 0.4) / 4.0)

## De opstap: een koperen dorpel, en twee treden naar het perron.
func _teken_opstap() -> void:
	var g := Palet.GEEL
	var t := Palet.HOUT
	for px in range(98, 197):
		for py in range(337, h):
			var y := py - 337
			var k: Color = g[1] if y < 1 else (g[2] if y < 3 else (Palet.ROOD[4] if y == 3 or y > 19 else (Palet.ROOD[2] if y < 14 else Palet.ROOD[3])))
			_z(px, py, k, GROND)
	for trede: Array in [[108, 176, 343, 349], [102, 182, 352, 359]]:
		for px in range(trede[0], trede[1]):
			for py in range(trede[2], h):
				var rand: bool = px == trede[0] or px == trede[1] - 1
				var k: Color = t[1] if (px * 3 + py) % 29 else t[2]
				if py >= trede[3]: k = g[2] if py < trede[3] + 1 else (Palet.ROOD[3] if py < trede[3] + 3 else Palet.ROOD[4])
				elif py == trede[2]: k = t[0]
				if rand: k = t[5]
				_z(px, py, k, GROND)
	# waar iedereen altijd stapt is de dorpel blank
	for px in range(122, 162): punt(px, 338, Palet.WITHOUT[0], 0.6)
