# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De kamer boven in de vuurtoren, waar Dommel op de lamp past. Een ronde kamer met ramen rondom; de grote lamp staat op een
## witte zuil waar een rode wenteltrap omheen draait. Links de deur naar beneden, rechts de hangmat onder het raam.
##
## kern/plekbouw.gd kent alleen rechte muren. De ronde muur, de ramen, het dak en de rand vooraan tekent _schil() hieronder.
## De kamer is een cirkel om voxel (60, 60). Een plek op de muur is een hoek: 0 = recht achterin, min = links, plus = rechts.
const Zee := preload("res://texturen/zee.gd")
const MX := 60.0
const R := 56.0
const STIJLEN := [-30.0, -15.5, -1.0, 13.5, 28.0, 42.5, 57.0]     ## de stijlen tussen de ramen, in graden
const DEUR := [-49.5, -33.0]
const DEURHOOG := 66                                             ## px
const BANK := 28                                                 ## px van de vloer tot de vensterbank
const BOVEN := 126                                               ## px van de vloer tot de balk boven de ramen
const TOREN := Vector2(41, 32)                                    ## het midden van de zuil met de wenteltrap
const LAMP_Y := 41                                               ## zo hoog (voxels) staat de lamp

func gegevens() -> Dictionary:
	return {
		"naam": "De vuurtoren", "gebied": "water", "binnen": true, "geluid": "zee", "avond": true,
		"vloer": [[12, 58], [24, 52], [38, 53], [58, 44], [60, 28], [78, 22], [94, 34], [104, 52], [106, 70], [98, 88], [84, 100], [72, 100], [64, 92], [52, 80], [40, 70], [28, 68], [16, 66]],
		"staan": {"speler": [68, 83, 0], "maatje": [92, 78, 3], "gast": [76, 45, 3], "gast2": [46, 56, 0]},
		"uitgangen": [{"id": "deur", "naar": "strand", "vlak": [6, 148, 46, 74], "loop": [16, 62], "richting": "deur"}],
		"grapjes": [
			# De eerste twee keer lijkt het gewoon een lamp. Elke derde tik (`derde`, met `derde_zin`) zie je wie er in woont.
			{"id": "lamp", "ding": "lamp", "geluid": "lamp",
				"doet": [{"beeld": "lamp_aan", "ms": 500}, {"beeld": "lamp#0", "ms": 160}, {"beeld": "stip#0", "ms": 220}, {"beeld": "stip#1", "ms": 220}, {"beeld": "stip#2", "ms": 220}, {"beeld": "stip#1", "ms": 220}, {"geluid": "tik"}, {"beeld": "lamp#0", "ms": 200}],
				"derde_zin": "Is het al nacht?",
				"derde": [{"beeld": "stip#1", "ms": 300}, {"beeld": "worm#0", "ms": 600}, {"geluid": "gaap"}, {"beeld": "worm#2", "ms": 800}, {"beeld": "worm#1", "ms": 900}, {"geluid": "lamp"}, {"beeld": "worm#3", "ms": 1000}, {"deeltjes": "ster"}, {"beeld": "worm#0", "ms": 400}, {"beeld": "lamp#0", "ms": 100}]},
			{"id": "hangmat", "ding": "hangmat", "geluid": "touw",
				"doet": [{"beeld": "hangmat#1", "ms": 260}, {"beeld": "hangmat#2", "ms": 260}, {"geluid": "zwiep"}, {"beeld": "hangmat#3", "ms": 170}, {"beeld": "hangmat#4", "ms": 420}, {"beeld": "hangmat#5", "ms": 160}, {"geluid": "plof"}, {"deeltjes": "stof"}, {"beeld": "hangmat#6", "ms": 1300}, {"geluid": "zwiep"}, {"beeld": "hangmat#3", "ms": 150}, {"beeld": "hangmat#2", "ms": 200}, {"beeld": "hangmat#1", "ms": 200}, {"beeld": "hangmat#0", "ms": 100}]},
			{"id": "meeuw", "ding": "meeuw", "vlak": [176, 68, 34, 66], "geluid": "meeuw",
				"doet": [{"beeld": "vlucht#0", "ms": 200}, {"beeld": "vlucht#1", "ms": 200}, {"beeld": "vlucht#2", "ms": 160}, {"geluid": "bonk"}, {"beeld": "plat#0", "ms": 700}, {"beeld": "plat#1", "ms": 300}, {"geluid": "piep"}, {"schuif": [0, 14], "ms": 1100}, {"beeld": "plat#0", "ms": 400}, {"weg": true}]},
			{"id": "boot", "ding": "boot", "vlak": [94, 88, 38, 44], "geluid": "scheepshoorn",
				"doet": [{"beeld": "walvis#0", "ms": 450}, {"geluid": "bubbel"}, {"beeld": "walvis#1", "ms": 350}, {"beeld": "walvis#2", "ms": 600}, {"geluid": "stoom"}, {"beeld": "walvis#3", "ms": 220}, {"beeld": "walvis#4", "ms": 220}, {"beeld": "walvis#3", "ms": 220}, {"beeld": "walvis#4", "ms": 220}, {"beeld": "walvis#2", "ms": 400}, {"geluid": "plons"}, {"beeld": "walvis#1", "ms": 250}, {"beeld": "walvis#0", "ms": 300}]},
			{"id": "kijker", "ding": "kijker", "geluid": "schuiffluit_op",
				"doet": [{"beeld": "kijker#1", "ms": 260}, {"beeld": "kijker#2", "ms": 260}, {"beeld": "kijker#3", "ms": 700}, {"geluid": "schuiffluit_neer"}, {"beeld": "kijker#4", "ms": 350}, {"beeld": "kijker#5", "ms": 900}, {"schud": 1}, {"geluid": "kurk"}, {"beeld": "kijker#1", "ms": 120}, {"beeld": "kijker#0", "ms": 100}]},
			{"id": "laarzen", "ding": "laarzen", "geluid": "stap_hout",
				"doet": [{"beeld": "laarzen#1", "ms": 170}, {"beeld": "laarzen#0", "ms": 90}, {"beeld": "laarzen#2", "ms": 170}, {"beeld": "laarzen#0", "ms": 90}, {"beeld": "laarzen#1", "ms": 130}, {"beeld": "laarzen#2", "ms": 130}, {"beeld": "laarzen#3", "ms": 60}, {"hop": 16}, {"geluid": "plop"}, {"beeld": "laarzen#4", "ms": 900}, {"deeltjes": "druppel"}, {"beeld": "laarzen#0", "ms": 100}]},
			{"id": "visbord", "ding": "visbord", "geluid": "tinkel",
				"doet": [{"beeld": "visbord#1", "ms": 500}, {"beeld": "visbord#0", "ms": 200}, {"beeld": "visbord#1", "ms": 300}, {"geluid": "zwiep"}, {"beeld": "visbord#2", "ms": 160}, {"beeld": "visbord#3", "ms": 260}, {"beeld": "visbord#4", "ms": 160}, {"geluid": "bonk"}, {"beeld": "visbord#1", "ms": 700}, {"beeld": "visbord#0", "ms": 100}]},
			{"id": "nest", "ding": "nest", "geluid": "tjilp", "zin": "Sst! Wij slapen al.",
				"doet": [{"beeld": "nest#1", "ms": 350}, {"beeld": "nest#2", "ms": 350}, {"beeld": "nest#3", "ms": 700}, {"beeld": "nest#4", "ms": 900}, {"beeld": "nest#3", "ms": 250}, {"beeld": "nest#1", "ms": 250}, {"beeld": "nest#0", "ms": 100}]}],
		"verstop": [
			{"id": "onder_hangmat", "x": 59, "z": 21, "y": 0, "achter": ""},
			{"id": "achter_kist", "x": 36, "z": 90, "y": 0, "achter": "kist"},
			{"id": "op_de_trap", "x": 47, "z": 40, "y": 6, "achter": ""},
			{"id": "achter_ton", "x": 88, "z": 42, "y": 0, "achter": "ton"},
			{"id": "bij_de_deur", "x": 23, "z": 57, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 142))
	# --- buiten
	lucht("dag", 164, {"zon": Vector2i(227, 98), "maan": Vector2i(227, 98)})
	wolk(110, 92, 34, 3)
	wolk(70, 84, 26, 8)
	wolk(200, 108, 22, 5)
	verte("zee/eiland", 216, 114, {"zaad": 3, "schuif": 112})
	_buiten = _kl.duplicate()                       # de vloer gaat er straks overheen; achter het glas komt dit terug
	_buitenlaag = _laag.duplicate()
	# --- de kamer
	grond("eigen/vloer", 142)
	na_grond(_schil)
	Zee.beweeg(self, 216, 114, {"zaad": 3, "schuif": 96, "soort": "eiland"})
	# --- de lamp op haar zuil
	zet("zuil", TOREN.x, TOREN.y, {"los": true, "blok": [27, 18, 56, 47]})
	zet("lens", TOREN.x, TOREN.y, {"los": true, "y": LAMP_Y, "d": 1, "blok": false, "schaduw": false, "p": {"aan": avond}})
	ding("lamp", "schijnsel", TOREN.x, TOREN.y, 5, {"als": "lamp", "y": LAMP_Y, "d": 2, "ms": 260, "blok": false, "schaduw": false})
	beeldje("lamp_aan", "schijnsel", {"beeld": 6})
	for k in 3: beeldje("stip#%d" % k, "schijnsel", {"beeld": 7 + k})
	for k in 4: beeldje("worm#%d" % k, "schijnsel", {"beeld": 10 + k})
	# --- links: de deur, en wat erbij hoort
	zet("deurblad", 6, 47, {"los": true})
	ding("torenbord", "torenbord", 13, 49, 1, {"y": 10, "d": 6, "blok": false, "schaduw": false})
	ding("kijker", "kijker", 30, 47, 6, {"lus": false})
	ding("laarzen", "laarzen", 25, 81, 5, {"lus": false})
	ding("kist", "zeekist", 54, 100, 1, {"p": {"draai": 1}})
	# --- rechts: hier woont Dommel
	ding("hangmat", "hangmat", 61, 13, 7, {"lus": false, "blok": false})
	ding("ton", "ton", 99, 43)
	ding("visbord", "visbord", 100, 60, 5, {"lus": false})
	ding("vaas", "vaas", 99, 43, 1, {"y": 16, "d": 6, "blok": false, "schaduw": false})
	beeldje("vaas_pot", "vaas", {})
	beeldje("vaas_fles", "vaas", {"fles": true})
	# --- door het raam en aan de muur
	_plat("boot", "bootje", 111, 116, 1, {"deint": 1, "ms": 420})
	for k in 5: beeldje("walvis#%d" % k, "walvis", {"beeld": k})
	_plat("meeuw", "meeuw", 193, 88, 4, {"ms": 240})
	for k in 3: beeldje("vlucht#%d" % k, "meeuw", {"beeld": 4 + k})
	for k in 2: beeldje("plat#%d" % k, "meeuw", {"beeld": 7 + k})
	_plat("nest", "nest", 30, 118, 5, {"lus": false})
	beeldje("nest_leeg", "nest", {"leeg": true})                      # aflevering 2: ze zijn naar het zuiden; er ligt een briefje
	vooraan("visjes", 236, 0)
	# --- 's avonds brandt de lamp
	lichtje(TOREN.x, TOREN.y, LAMP_Y + 12, 200)
	lichtje(TOREN.x + 14, TOREN.y + 14, 0, 80)

## Een los ding plat tegen de muur of achter het raam, op een plek in pixels.
func _plat(ding_id: String, naam: String, px: int, py: int, n: int, op: Dictionary) -> void:
	var q := voxel(px, py)
	op.merge({"ver": true, "schaduw": false})
	ding(ding_id, naam, q.x, q.y, n, op)

# ------------------------------------------------------------------ de ronde kamer

const STRAAL := R * 1.41421356
var _buiten := PackedInt32Array()
var _buitenlaag := PackedByteArray()
var _mx := 135.0
var _my := 262.0

## Kolom px -> de hoek op de muur in graden.
static func _hoek(px: float) -> float:
	return rad_to_deg(asin(clampf((px + 0.5 - 135.0) / 2.0 / STRAAL, -1.0, 1.0)))

## De rij waar een cirkel met straal r op hoogte 0 de kolom px raakt; kant -1 = de achterkant, 1 = de voorkant.
func _rij(px: float, r: float, kant: int) -> int:
	var u := (px + 0.5 - _mx) / 2.0
	return roundi(_my + kant * sqrt(maxf(0.0, 2.0 * r * r - u * u)))

func _verf(px: int, py: int, k: Color, keer := Vector3.ONE, laag := MUUR) -> void:
	if py < 0 or py >= h: return
	var i := py * b + px
	_kl[i] = Art._donker(Art.rgb(k), keer) if keer != Vector3.ONE else Art.rgb(k)
	_laag[i] = laag

func _schil() -> void:
	for px in b:
		var hk := _hoek(px)
		# het licht: links op de muur valt zon, rechts is het lila schaduw; per vak een tint
		var vakje := 0
		for s: float in STIJLEN: if hk > s: vakje += 1
		var licht := Vector3(0.985, 0.985, 0.985).lerp(Vector3(0.83, 0.82, 0.90), vakje / 7.0)
		var voet := _rij(px, R, -1)
		var glas := _rij(px, R + 3.0, -1) - BANK                  # onderkant van het glas: dat zit dieper dan de muur
		var dst := 99.0                                           # afstand tot de dichtstbijzijnde stijl, min = links ervan
		for s: float in STIJLEN: if absf(px - _kolom(s)) < absf(dst): dst = px - _kolom(s)
		var boog := deg_to_rad(hk) * R                            # langs de muur, in voxels
		var raam := hk > STIJLEN[0]
		for py in range(0, voet):
			var hoog := voet - 1 - py
			if hoog >= BOVEN: _dak(px, py, hoog - BOVEN, licht)
			elif not raam and _in_deur(hk, hoog): _deurgat(px, py, hoog)
			elif raam and hoog >= BANK - 1 and absf(dst) >= 2.5:
				if py >= glas: _verf(px, py, Palet.WITHOUT[0], Vector3(1, 1, 1).lerp(licht, 0.4))      # de vensterbank
				elif hoog > BOVEN - 4: _verf(px, py, Palet.HOUT[4], licht)
				else:
					var i := py * b + px
					_laag[i] = _buitenlaag[i]
					_kl[i] = Art._licht(_buiten[i], 0.24 if posmod(px + py / 2 + vakje * 9, 52) in [4, 5, 6, 7, 11, 12] else 0.03)
			else: _muurvlak(px, py, hoog, boog, dst, raam, licht)
		if not avond: _zon_op_de_vloer(px, voet)
		_rand(px)

## De zon schijnt van rechts door de ramen: lichte vakken op de vloer, met de schaduw van de stijlen ertussen.
func _zon_op_de_vloer(px: int, voet: int) -> void:
	for py in range(voet, h):
		var q := voxel(px, py)
		var i := py * b + px
		if _cel[i] < 0 or _sch[_cel[i]] == 1: continue
		var a := Vector2(q.x - MX, q.y - MX)
		var d := Vector2(0.27, -0.70)                              # zoveel opzij per voxel omhoog, naar de zon toe
		var p := a.dot(d) / d.length_squared()
		var t := -p + sqrt(maxf(0.0, p * p - (a.length_squared() - R * R) / d.length_squared()))
		if t < BANK / 2.0 + 1.0 or t > BOVEN / 2.0 - 2.0: continue
		var w := a + d * t
		var kol := _mx + (w.x - w.y) * 2.0
		if w.x + w.y > 0.0 or kol < _kolom(STIJLEN[2]): continue
		var vrij := true
		for s: float in STIJLEN: if absf(kol - _kolom(s)) < 4.0: vrij = false
		if vrij: _kl[i] = _meng(_kl[i], 0xFFFBE0, 0.30)

## Zoveelste kolom van een hoek.
func _kolom(hk: float) -> float:
	return _mx + 2.0 * STRAAL * sin(deg_to_rad(hk))

func _muurvlak(px: int, py: int, hoog: int, boog: float, dst: float, raam: bool, licht: Vector3) -> void:
	var k: Color
	if hoog < 5: k = Palet.HOUT[4] if hoog < 4 else Palet.HOUT[2]
	elif raam and hoog >= BANK - 4: k = Palet.WITHOUT[0] if hoog >= BANK - 2 and absf(dst) >= 2.5 else (Palet.WITHOUT[2] if absf(dst) >= 2.5 else Palet.WITHOUT[0 if dst > 0 else 2])
	else:
		k = Palet.WITHOUT[0].lerp(Palet.WITHOUT[1], 0.5 * float(Ruis.heel(floori(boog / 4.0), 3) % 3))
		if fposmod(boog, 4.0) < 0.5: k = Palet.WITHOUT[3].lerp(Palet.WITHOUT[2], 0.4)
		if hoog in [10, 11, 12]: k = Palet.ROOD[1]
		if raam and hoog in [BANK - 6, BANK - 5]: k = Palet.WITHOUT[3]
	_verf(px, py, k, licht)

func _in_deur(hk: float, hoog: int, groei := 0.0) -> bool:
	var l := _kolom(DEUR[0]) - groei
	var r := _kolom(DEUR[1]) + groei
	var x := _kolom(hk)
	if x < l or x > r or hoog >= DEURHOOG + groei: return false
	var s := (r - l) / 2.0
	var y0 := DEURHOOG + groei - s * 1.1
	return hoog < y0 or Vector2((x - l - s) / s, (hoog - y0) / (s * 1.1)).length() < 1.0

## Achter de deur: een schemerig trapgat, met lichte treden die langs de ronde muur draaien en een touw als leuning.
func _deurgat(px: int, py: int, hoog: int) -> void:
	var x := px - _kolom(DEUR[0])
	if not _in_deur(_hoek(px + 4), hoog) or not _in_deur(_hoek(px + 0.5), hoog + 2):
		_verf(px, py, Palet.STEEN[1], Vector3(0.86, 0.84, 0.90))
		return
	var k: Color = Palet.STEEN[4].lerp(Palet.GROT[2], 0.45)
	if hoog % 8 == 0 or posmod(px + (hoog / 8 % 2) * 5, 10) == 0: k = k.lerp(Palet.GROT[3], 0.4)
	var trede := floori((x + 1.0) / 7.0)
	var top := 6 + trede * 6
	if hoog < top - 9: k = Palet.GROT[4]
	elif hoog < top - 4: k = Palet.GROT[3].lerp(Palet.GROT[2], 0.35)
	elif hoog < top: k = Palet.STEEN[0].lerp(Palet.GROT[0], 0.40 - 0.09 * trede) if hoog >= top - 2 else Palet.STEEN[1].lerp(Palet.GROT[1], 0.40 - 0.09 * trede)
	elif absf(hoog - (24 + x * 0.86)) < 1.0: k = Palet.HOUT[1]
	_verf(px, py, k)

## De planken van het dak lopen naar een punt boven het beeld; op elke stijl een balk.
func _dak(px: int, py: int, hoog: int, licht: Vector3) -> void:
	if hoog < 9:
		_verf(px, py, Palet.HOUT[1] if hoog > 6 else (Palet.HOUT[4] if hoog < 1 else Palet.HOUT[2]), licht)
		return
	var top := -250.0
	var q := float(px)
	for _k in 5: q = _mx + (px - _mx) * (_rij(clampf(q, 0.0, 269.0), R, -1) - BOVEN - top) / (py - top)
	var u := absf(q - _mx)                                    # voorbij de rand van het beeld lopen de planken gewoon door
	var hoek := (_hoek(q) if u < 135.0 else signf(q - _mx) * (58.7 + (u - 135.0) * 0.42))
	var af := 99.0
	for s: float in [-74.0, -59.0, -44.5] + STIJLEN + [72.0]:
		var kol := _kolom(s) if absf(s) < 58.7 else _mx + signf(s) * (135.0 + (absf(s) - 58.7) / 0.42)
		af = minf(af, absf(kol - q) * (py - top) / (90.0 - top))
	var diep := 1.0 - 0.045 * int(clampf((60 - py) / 15.0, 0.0, 4.0))
	var k: Color = Palet.DAKPAN[1].lerp(Palet.DAKPAN[2], 0.75 if posmod(floori(hoek / 2.9), 2) else 0.35)
	if fposmod(hoek, 2.9) < 0.26: k = Palet.DAKPAN[2].lerp(Palet.DAKPAN[3], 0.5)
	if af < 2.6: k = Palet.WITHOUT[1]
	elif af < 4.0: k = Palet.DAKPAN[3]
	if hoog < 11: k = k.lerp(Palet.DAKPAN[4], 0.5)
	_verf(px, py, k, licht.lerp(Vector3.ONE, 0.3) * diep)

## Vooraan is de muur weggesneden: je ziet de ronde rand, en daaronder de buitenkant van de toren.
func _rand(px: int) -> void:
	var binnen := _rij(px, R, 1) - 6
	var buiten := _rij(px, R + 6.0, 1) - 6
	for py in range(binnen, h):
		if py < buiten: _verf(px, py, Palet.WITHOUT[0] if py > binnen + 1 else Palet.WITHOUT[2])
		else:
			var d := py - buiten
			var hk := _hoek(px)
			var licht := Vector3(0.80, 0.78, 0.88).lerp(Vector3(0.96, 0.95, 0.96), clampf((hk + 58.0) / 116.0, 0.0, 1.0))
			var k: Color = Palet.ROOD[1]
			if d < 4: k = Palet.WITHOUT[2]
			elif (d - 4) % 9 == 8 or posmod(floori(deg_to_rad(hk) * R * 2.0) + (d - 4) / 9 * 7, 14) == 0: k = Palet.ROOD[1].lerp(Palet.ROOD[2], 0.45)
			_verf(px, py, k, licht)

# ------------------------------------------------------------------ 's avonds

## Buiten blijft het schemer: het lamplicht kleurt de kamer, niet de zee. Over de zee zwaaien wel de twee bundels van de lamp.
func _maak_avond() -> void:
	var licht := lichtjes
	lichtjes = []
	var glas := PackedInt32Array()
	for i in _kl.size():
		if _laag[i] != LUCHT and _laag[i] != VERTE: continue
		if _laag[i] == VERTE: _kl[i] = _avondkleur(_kl[i], i % b, i / b)
		_laag[i] = LUCHT
		glas.append(i)
	lichtjes = licht
	super()
	var m := pixel(TOREN.x, TOREN.y, LAMP_Y + 13)
	for i in glas:
		var d := Vector2(i % b - m.x, i / b - m.y)
		var hk := rad_to_deg(absf(atan2(d.y - absf(d.x) * 0.06, absf(d.x))))
		if hk > 13.0: continue
		var t := (0.62 if hk < 6.0 else (0.46 if hk < 9.5 else 0.28)) - 0.10 * int(d.length() / 45.0)
		if t > 0.0: _kl[i] = _meng(_kl[i], Art.rgb(Palet.LICHT), t)

## De lens krijgt voor de avond een eigen, brandende plaat.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	for d in dingen:
		if avond_ != null and d.has("avond") and str(d.plaat).begins_with("lens"):
			platen[d.avond] = avond_.uitsnede(_plaat("lens", {"aan": true}), pixel(d.x, d.z, d.y))
