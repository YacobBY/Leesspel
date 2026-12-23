# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## In de grote tent, na de storm. De kermis is ingepakt: de beesten van de draaimolen slapen onder een deken, de ballonnen zitten tegen het doek,
## en in de ring staat niets. Daar staat Ebbe dus, want daar stoot hij niets om. Door een gat in het doek valt zon, en af en toe een blad.
## Deze plek speelt alleen in aflevering 2 en is meteen herfst.
##
## Voor het verhaal: `dasberg` en `dasslinger` (alleen als Wolle doorbreit), `kermisbord` (toestanden kermisbord, kermisbord_licht), `lampjes` (lampjes, lampjes_aan#0 en #1), `paal` (paal, paal_blad).

const CX := 135.0                ## het midden van de vloer in pixels, en hoe ver het doek daar vandaan staat
const CY := 262.0
const RX := 172.0
const RY := 86.0
const HOOG := 66                 ## zo hoog is de wand; daarboven begint het dak
const TOP := Vector2(135, -46)   ## daar komt het dak bij elkaar, boven het beeld
const RING := [135, 268, 25.0]   ## het midden van de ring in pixels, en de straal in voxels
const GAT := Vector2(66, 46)     ## de scheur in het dak
const DEUREN := [[24, 19, 50], [241, 21, 52]]      ## px, halve breedte, hoogte

const Mijn := preload("res://plekken/tent/modellen.gd")

func _v(px: float, py: float) -> Array:
	var q := voxel(px, py)
	return [roundi(q.x), roundi(q.y)]

static func _q(px: float, py: float) -> Array:         # hetzelfde voor gegevens(), dat voor bouw() komt
	var s := py - 96.0
	var d := (px - 135.0) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

func gegevens() -> Dictionary:
	var vloer_: Array = []
	for q in [[16, 226], [40, 216], [58, 238], [84, 243], [135, 230], [190, 240], [222, 222], [248, 222], [236, 262], [214, 300], [176, 344], [96, 344], [60, 312], [44, 268]]: vloer_.append(_q(q[0], q[1]))
	return {
		"naam": "In de grote tent", "gebied": "feest", "binnen": true, "geluid": "kermis", "avond": true,
		"vloer": vloer_,
		"staan": {"speler": _q(158, 312) + [0], "maatje": _q(104, 316) + [0], "gast": _q(110, 252) + [0], "gast2": _q(182, 266) + [3]},
		"uitgangen": [
			{"id": "markt", "naar": "markt_tafel", "vlak": [220, 150, 44, 62], "loop": _q(240, 226), "richting": "rechts"},
			{"id": "station", "naar": "station", "vlak": [2, 158, 42, 58], "loop": _q(28, 226), "richting": "links"},
			{"id": "heg", "naar": "heg", "vlak": [98, 326, 74, 34], "loop": _q(136, 338), "richting": "voor"}],
		"grapjes": [
			{"id": "beesten", "ding": "beesten", "geluid": "snurk", "zin": "Sst! Wij slapen tot de lente.",
				"doet": [{"beeld": "beesten#1", "ms": 500}, {"beeld": "beesten#0", "ms": 400}, {"beeld": "beesten#2", "ms": 900}, {"beeld": "beesten#3", "ms": 700}, {"beeld": "beesten#2", "ms": 400}, {"beeld": "beesten#0", "ms": 100}],
				"derde_zin": "Nog een rondje dan. In mijn droom.",
				"derde": [{"beeld": "beesten#3", "ms": 300}, {"geluid": "draaiorgel"}] + _rondje() + [{"beeld": "beesten#1", "ms": 700}, {"geluid": "gaap"}, {"beeld": "beesten#0", "ms": 100}]},
			{"id": "ballonnen", "ding": "ballonnen", "geluid": "piep", "zin": "Wij willen omhoog. De tent zit in de weg.",
				"doet": [{"beeld": "ballonnen#4", "ms": 900}, {"hop": 3}, {"geluid": "bonk"}, {"beeld": "ballonnen#1", "ms": 200}, {"beeld": "ballonnen#0", "ms": 100}],
				"derde_zin": "Plop! Nu zijn wij met vier.",
				"derde": [{"beeld": "ballonnen#4", "ms": 700}, {"geluid": "plop"}, {"beeld": "ballonnen#5", "ms": 220}, {"beeld": "ballonnen#6", "ms": 1500}, {"geluid": "schuiffluit_op"}, {"beeld": "ballonnen#0", "ms": 100}]},
			{"id": "spiegel", "ding": "spiegel", "geluid": "tinkel", "zin": "Kijk! Zo lang ben jij echt.",
				"doet": [{"beeld": "spiegel#1", "ms": 700}, {"beeld": "spiegel#2", "ms": 220}, {"beeld": "spiegel#1", "ms": 220}, {"beeld": "spiegel#2", "ms": 220}, {"beeld": "spiegel#1", "ms": 700}, {"geluid": "boing"}, {"beeld": "spiegel#3", "ms": 900}, {"beeld": "spiegel#4", "ms": 180}, {"beeld": "spiegel#3", "ms": 700}, {"beeld": "spiegel#0", "ms": 100}],
				"derde_zin": "Nu kijk ik naar jou. Bl!",
				"derde": [{"beeld": "spiegel#0", "ms": 300}, {"geluid": "plop"}, {"beeld": "spiegel#5", "ms": 1700}, {"schud": 1}, {"geluid": "giechel"}, {"beeld": "spiegel#5", "ms": 500}, {"beeld": "spiegel#0", "ms": 100}]},
			{"id": "kanon", "ding": "kanon", "geluid": "schuif", "zin": "Boem! Pardon. Dat was maar blad.",
				"doet": [{"beeld": "kanon#1", "ms": 500}, {"geluid": "plof"}, {"beeld": "kanon#2", "ms": 140}, {"deeltjes": "blad"}, {"beeld": "kanon#3", "ms": 420}, {"beeld": "kanon#4", "ms": 900}, {"beeld": "kanon#0", "ms": 100}],
				"derde_zin": "Niet doen! Ik slaap in de loop.",
				"derde": [{"beeld": "kanon#1", "ms": 400}, {"geluid": "piep"}, {"beeld": "kanon#5", "ms": 1500}, {"geluid": "gaap"}, {"beeld": "kanon#6", "ms": 1100}, {"beeld": "kanon#0", "ms": 100}]},
			{"id": "kist", "ding": "kist", "geluid": "klop", "zin": "Hier zit de hele kermis in. Heel klein.",
				"doet": [{"schud": 1}, {"beeld": "kist#1", "ms": 260}, {"beeld": "kist#2", "ms": 900}, {"beeld": "kist#1", "ms": 160}, {"beeld": "kist#2", "ms": 500}, {"geluid": "bonk"}, {"beeld": "kist#0", "ms": 100}],
				"derde_zin": "Vol! Ik pas er zelf net bij.",
				"derde": [{"beeld": "kist#1", "ms": 200}, {"geluid": "piep"}, {"beeld": "kist#3", "ms": 900}, {"beeld": "kist#4", "ms": 300}, {"beeld": "kist#3", "ms": 300}, {"beeld": "kist#4", "ms": 700}, {"geluid": "bonk"}, {"beeld": "kist#0", "ms": 100}]}],
		"verstop": [
			_plekje("bij_de_mast", 158, 226, ""),
			_plekje("bij_het_bed", 60, 246, "beesten"),
			_plekje("bij_de_spiegel", 218, 288, "spiegel"),
			_plekje("onder_het_kanon", 66, 306, "kanon"),
			_plekje("in_de_ring", 176, 262, ""),
			_plekje("bij_de_kist", 196, 326, "")],
	}

static func _plekje(id_: String, px: float, py: float, achter_: String) -> Dictionary:
	var q := _q(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter_}

static func _rondje() -> Array:
	var uit: Array = []
	for i in 8: uit.append({"beeld": "beesten#%d" % (4 + i % 2), "ms": 170})
	return uit

func bouw() -> void:
	if Jaar.nu == "": Jaar.zet("herfst", "res://plekken/tent")
	maat(270, 360, Vector2i(135, 96))
	lucht("dag", 170, {"wolken": 0})
	grond("eigen/vloer", 168)
	var r := voxel(RING[0], RING[1])
	vlak(ovaal(r.x, r.y, RING[2], RING[2]), "eigen/zand")
	vlak(strook([_v(135, 330), _v(135, 372)], 17), "eigen/zand", {"rafel": 0.5})
	na_grond(_teken_doek)
	na_grond(_teken_licht)
	# --- achter
	var q := _v(135, 206)
	zet("mast", q[0], q[1], {"ver": true, "p": {"hoog": 222}})
	q = _v(135, 6)
	ding("lampjes", "lampjes", q[0], q[1], 1, {"ver": true, "d": 2, "blok": false, "schaduw": false})
	for k in 2: beeldje("lampjes_aan#%d" % k, "lampjes", {"aan": 1, "beeld": k})
	# Wolle breit een lap voor de scheur, en als zij niet kan ophouden loopt hij van de berg om de mast heen naar het gat
	q = _v(154, 216)
	ding("dasberg", "dasberg", q[0], q[1], 1, {"schaduw": false, "blok": [q[0] - 8, q[1] - 8, q[0] + 9, q[1] + 9]})
	ding("dasslinger", "dasslinger", 0, 0, 1, {"ver": true, "p": {"punten": [[150, 212], [140, 198], [122, 184], [128, 166], [150, 156], [146, 138], [124, 128], [126, 108], [140, 96], [118, 78], [92, 70], [72, 56], [62, 40]].map(func(w: Array) -> Array: return [w[0] - o.x, w[1] - o.y]), "franje": true}, "blok": false, "schaduw": false})
	q = _v(205, 72)
	ding("ballonnen", "ballonnen", q[0], q[1], 4, {"ver": true, "ms": 460, "blok": false, "schaduw": false})
	for k in range(4, 7): beeldje("ballonnen#%d" % k, "ballonnen", {"beeld": k})
	q = _v(GAT.x, GAT.y)
	ding("blaadje", "blaadje", q[0], q[1], 14, {"ms": 260, "d": 400, "blok": false, "schaduw": false})
	ding("lap", "lap", q[0], q[1], 1, {"ver": true, "d": 3, "p": {"as": (GAT - TOP).normalized()}, "blok": false, "schaduw": false})      # later: Wolle zette hem over de scheur
	# --- de ring: om en om rood en wit, half open naar voren, met een gat naar elke deur
	for i in 12:
		if i in [0, 1, 2, 4, 10]: continue
		var a := deg_to_rad(15.0 + i * 30.0)
		zet("rand", r.x + cos(a) * RING[2], r.y + sin(a) * RING[2], {"p": {"a": a, "r": RING[2], "rood": i % 2 == 0}, "los": true})
	# --- wat er is ingepakt
	q = _v(88, 208)
	ding("beesten", "beesten", q[0], q[1], 6, {"lus": false})
	q = _v(182, 214)
	ding("kermisbord", "kermisbord", q[0], q[1], 1, {"p": {"om": true}})
	beeldje("kermisbord_licht", "kermisbord", {"om": true, "licht": true})
	q = _v(214, 210)
	ding("paal", "paal", q[0], q[1], 1, {"als": "paal_blad", "p": {"rechts": [60, -22], "blad": true}})
	beeldje("paal", "paal", {"rechts": [60, -22]})
	_schaduw_en_blok("paalvorm", q[0], q[1], {}, {})
	q = _v(246, 284)
	ding("spiegel", "spiegel", q[0], q[1], 6, {"lus": false, "blok": [q[0] - 7, q[1] - 5, q[0] + 5, q[1] + 6]})
	q = _v(34, 300)
	ding("kanon", "kanon", q[0], q[1], 7, {"lus": false, "blok": [q[0] - 9, q[1] - 7, q[0] + 9, q[1] + 6]})
	q = _v(226, 324)
	ding("kist", "kist", q[0], q[1], 5, {"lus": false})
	# --- 's avonds: lampjes langs het doek
	lichtjes.append([Vector2i(135, 268), 110, Palet.LICHT_D])
	lichtjes.append([Vector2i(135, 200), 230, Palet.LICHT_D])

# ------------------------------------------------------------------ het doek

func _z(px: int, py: int, k: Color, laag := MUUR) -> void:
	if px < 0 or py < 0 or px >= b or py >= h: return
	punt(px, py, k)
	_laag[py * b + px] = laag

static func _voet(px: float) -> float: return CY - RY * sqrt(maxf(0.0, 1.0 - pow((px - CX) / RX, 2.0)))
static func _rand(px: float) -> float: return CY + RY * sqrt(maxf(0.0, 1.0 - pow((px - CX) / RX, 2.0)))

## Vier tinten per baan, met een stippelrand ertussen; l = hoe licht (0 .. 1).
func _baan(nr: int, l: float, px: int, py: int) -> Color:
	var rij: Array = [Color("#F6AC92"), Color("#EC8B78"), Color("#D86F66"), Color("#B4585A")] if posmod(nr, 2) else Mijn.DOEK
	var t := (1.0 - clampf(l, 0.0, 0.999)) * 4.0 - 0.5
	var i := floori(t)
	if t - i > 0.5 + (0.22 if (px + py) % 2 else -0.22): i += 1
	return rij[clampi(i, 0, 3)]

func _teken_doek() -> void:
	const N := 16                                       # banen over een halve tent
	# waar een straal vanuit de top het doek raakt
	var hoeken: Array = []
	for i in 361:
		var a := deg_to_rad((i - 180) * 0.5)
		var e := Vector2(CX + RX * sin(a), CY - HOOG - RY * cos(a)) - TOP
		hoeken.append(atan2(e.x, e.y))
	var kant: int = 180 + 100                            # verder dan dit blijven de banen even breed: anders worden ze bovenin zo smal als draden
	var per: float = (deg_to_rad(50.0) - deg_to_rad(40.0)) / (hoeken[kant] - hoeken[kant - 20]) * 0.8
	for px in b:
		var voet := roundi(_voet(px))
		var goot := voet - HOOG
		for py in range(0, voet):
			var zon := 1.0 - Vector2(px - 196, (py - 34) * 1.1).length() / 235.0
			if py < goot:
				var r := atan2(px - TOP.x, py - TOP.y)
				var lo := 0
				var hi := 360
				while hi - lo > 1:
					var m := (lo + hi) / 2
					if hoeken[m] < r: lo = m
					else: hi = m
				var a: float = deg_to_rad((lo - 180) * 0.5 + 0.5 * inverse_lerp(hoeken[lo], hoeken[hi], r))
				if absf(r) > hoeken[kant]: a = signf(r) * (deg_to_rad(50.0) + (absf(r) - hoeken[kant]) * per)
				var u := (a / PI + 0.5) * N
				var nr := floori(u)
				var in_ := u - nr
				var ver := (py - TOP.y) / maxf(1.0, goot - TOP.y)
				var k := _baan(nr, 0.34 + zon * 0.55 + 0.16 * sin(in_ * PI) - 0.10 * (1.0 - ver), px, py)
				var dik := 0.045 + 0.02 / maxf(ver, 0.2)
				if in_ < dik or in_ > 1.0 - dik * 0.4: k = k.lerp(Palet.HOUT[4], 0.42)
				_z(px, py, k)
			else:
				var a := asin(clampf((px - CX) / RX, -1.0, 1.0))
				var u := (a / PI + 0.5) * N
				var nr := floori(u)
				var in_ := u - nr
				var w := float(py - goot) / HOOG
				var k := _baan(nr, 0.22 + zon * 0.5 + 0.18 * sin(in_ * TAU) - 0.22 * w, px, py)
				if in_ < 0.05: k = k.lerp(Palet.HOUT[5], 0.35)
				if voet - py < 4: k = Palet.HOUT[4] if voet - py < 3 else Palet.HOUT[3]
				_z(px, py, k)
	# de schulprand langs de goot
	for px in b:
		var goot := roundi(_voet(px)) - HOOG
		var a := asin(clampf((px - CX) / RX, -1.0, 1.0))
		var u := (a / PI + 0.5) * N * 2.0
		var s := absf(u - floorf(u) - 0.5) * 2.0
		var lang := 9 - roundi(6.0 * s * s)
		for j in range(-2, lang + 1):
			var k: Color = Palet.GEEL[1] if j == -2 else (Palet.GEEL[2] if j < 1 else (Palet.LILA[2] if floori(u) % 2 else Palet.MINT[2]))
			if j == lang: k = Palet.GEEL[3]
			elif j > 0 and s > 0.8: k = k.darkened(0.14)
			_z(px, goot + j, k)
		for j in range(lang + 1, lang + 5): _donker(px, goot + j, 0.13)
	for d in DEUREN: _teken_deur(d[0], d[1], d[2])
	_teken_gat()
	_teken_lap()
	# voor: de zoom van het doek, en buiten de wei
	for px in b:
		var on := roundi(_rand(px))
		for py in range(on, h):
			if absi(px - 135) < 36 + (py - on) / 3:
				if absi(px - 135) >= 34 + (py - on) / 3: _z(px, py, Palet.HOUT[4], GROND)
				continue
			var y := py - on
			var a := asin(clampf((px - CX) / RX, -1.0, 1.0))
			var nr := floori((a / PI + 0.5) * N)
			if y < 2: _z(px, py, Palet.GEEL[1 if y == 0 else 3], GROND)
			elif y < 13: _z(px, py, _baan(nr, 0.62 - y * 0.03, px, py), GROND)
			elif y < 15: _z(px, py, Palet.HOUT[5], GROND)
			else: _z(px, py, _buiten(px, py), GROND)

func _donker(px: int, py: int, t: float) -> void:
	if px < 0 or py < 0 or px >= b or py >= h: return
	punt(px, py, Palet.HOUT[5], t)

func _buiten(px: int, py: int) -> Color:
	var q := voxel(px, py)
	var g := [Color("#A9BC86"), Color("#97AE7B"), Color("#849E73")]
	if Ruis.punt(floori(q.x) >> 1, floori(q.y) >> 1, 9) > 0.88: return [Jaar.ORANJE[1], Jaar.GOUD[1], Jaar.ROOD[2]][Ruis.heel(floori(q.x) >> 1, floori(q.y) >> 1, 3) % 3]
	return g[clampi(int(Ruis.vlek(q.x, q.y, 7.0, 2) * 3.2), 0, 2)]

## Een opening in de wand, met het doek aan twee kanten opgebonden. Erachter is het herfst.
func _teken_deur(cx: int, half: int, hoog: int) -> void:
	for px in range(cx - half - 5, cx + half + 6):
		var voet := roundi(_voet(px))
		for j in hoog + 4:
			var py := voet - 1 - j
			var t := float(j) / hoog
			var wijd := half * (1.0 - 0.72 * pow(t, 2.6))
			var d := absf(px - cx + 0.5)
			if t > 1.0 or d > wijd + 5.0: continue
			if d > wijd:                                  # de omgeslagen rand van het doek
				var u := d - wijd
				_z(px, py, Palet.GEEL[2] if u < 1.2 else (Palet.LILA[3] if u < 3.0 else Palet.LILA[4]))
				continue
			var c: Color
			var eind := voet - 17
			if py < eind:
				c = Palet.LUCHT["dag"][4 if py > eind - 14 else 3]
				var kruin := eind - 8 - 9.0 * Ruis.vlek(px * 1.0, 3.0, 9.0, 5) * 1.6
				if py > kruin: c = [Jaar.ORANJE[1], Jaar.ORANJE[2], Jaar.GOUD[1], Jaar.GOUD[2]][clampi(int(Ruis.vlek(px * 1.0, py * 1.0, 4.0, 6) * 4.0), 0, 3)]
			else:
				var pad_ := absf(px - cx) < 5.0 + (py - eind) * 0.5
				c = Palet.ZAND[2] if pad_ else (Color("#A9BC86") if Ruis.punt(px >> 1, py >> 1, 4) < 0.8 else Jaar.ORANJE[1])
			if avond: c = Color(c.r * 0.66, c.g * 0.66, c.b * 0.92)
			_z(px, py, c)
	# de touwen waarmee het doek vastzit
	for s in [-1, 1]:
		var tx: int = cx + s * roundi(half * 0.82 + 3)
		var ty := roundi(_voet(tx)) - roundi(hoog * 0.42)
		for x in range(-3, 4): for y in range(-1, 2): _z(tx + x, ty + y, Palet.GEEL[2] if y < 1 else Palet.GEEL[4])
		for y in range(2, 7): _z(tx, ty + y, Palet.GEEL[3])

## De scheur van de storm: een lange hap lucht langs een naad, met rafels.
func _teken_gat() -> void:
	var lucht_: Array = Palet.LUCHT["avond" if avond else "dag"]
	var as_ := (GAT - TOP).normalized()
	var dwars := Vector2(-as_.y, as_.x)
	for y in range(-34, 40):
		for x in range(-34, 35):
			var u := Vector2(x, y).dot(as_)
			var w := Vector2(x, y).dot(dwars)
			if absf(u) > 30.0: continue
			var br := 9.5 * sqrt(maxf(0.0, 1.0 - pow(u / 30.0, 2.0))) + (Ruis.vlek(u + 60.0, 4.0 if w < 0 else 40.0, 3.2, 8) - 0.5) * 6.0
			if br < 0.6: continue
			var px := int(GAT.x) + x
			var py := int(GAT.y) + y
			if absf(w) < br: _z(px, py, lucht_[clampi(1 + (y + 34) / 26, 0, 4)])
			elif absf(w) < br + 1.4: _z(px, py, Palet.HOUT[4].lerp(Palet.ROOD[3], 0.5))
			elif w < 0 and w > -br - 5.5 - 3.0 * sin(u * 0.5): _z(px, py, Mijn.DOEK[0] if w > -br - 2.6 else Mijn.DOEK[1])      # het omgeslagen doek
	# drie wolkjes blad rond de rand: hier komt het binnen
	for q in [[-7, 24, 0], [5, 27, 1], [-13, 12, 2]]:
		for d in [[0, 0], [1, 0], [2, 0], [1, 1], [0, 1]]: _z(int(GAT.x) + q[0] + d[0], int(GAT.y) + q[1] + d[1], [Jaar.ORANJE[2], Jaar.GOUD[2], Jaar.ROOD[2]][q[2]])

## Een lap op een oude scheur, met grote steken.
func _teken_lap() -> void:
	var o := Vector2i(140, 74)
	for y in 21:
		for x in 23:
			var px := o.x + x + y / 6
			var py := o.y + y + x / 5
			var rand := x in [0, 22] or y in [0, 20]
			var c: Color = Palet.BLAUW[2] if (x / 4 + y / 4) % 2 else Palet.BLAUW[1]
			if rand: c = Palet.BLAUW[4]
			_z(px, py, c)
	for i in 4:
		for q in [[3 + i * 5, -1], [3 + i * 5, 20], [-1, 3 + i * 5], [22, 3 + i * 5]]:
			for j in range(-1, 3): _z(o.x + q[0] + q[1] / 6 + (0 if q[0] in [-1, 22] else j / 2) + (j if q[0] in [-1, 22] else 0), o.y + q[1] + q[0] / 5 + (j if not q[0] in [-1, 22] else 0), Palet.WITHOUT[0])

# ------------------------------------------------------------------ licht op de vloer

func _teken_licht() -> void:
	for px in b:                                                    # langs het doek is het donkerder
		var voet := roundi(_voet(px))
		for i in 12: if voet + i < h and _laag[(voet + i) * b + px] == GROND: _donker(px, voet + i, 0.26 - i * 0.02)
	if avond: return
	# de baan zon uit de scheur, en de vlek op het zand
	var m := Vector2(150, 278)
	for py in range(int(GAT.y) + 14, 316):
		for px in b:
			var t := (py - GAT.y) / (m.y - GAT.y)
			var c := GAT.x + 2 + (m.x - GAT.x) * t
			var br := 11.0 + 23.0 * t
			var e := Vector2((px - m.x) / 36.0, (py - m.y) / 17.0).length()
			if e < 1.0 and _laag[py * b + px] == GROND: punt(px, py, Palet.LICHT.lerp(Color.WHITE, 0.4), 0.46)
			elif t < 1.0 and absf(px - c) < br:
				var rand := absf(px - c) > br - 3.0
				if not rand or (px + py) % 2: punt(px, py, Color("#FFF6D6"), 0.17)
