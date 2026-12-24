# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De buik van de brievenbus (het begin van aflevering 5): een rond, rood kamertje van blik, van binnen veel groter dan van buiten, behangen met post. Hoog in de wand de gleuf: een streep
## daglicht en een groot oog van Flap. De vloer is een reuzenenvelop. Alles staat hier op pixels van het beeld: g(px, py).
##
## Standen: de streep licht is `gleuflicht` (warm) of `gleuflicht_regen` (blauw, met `gleuflucht`: vanaf rijm_goed tot de ochtend erna). `flapgleuf` = Flap aan de gleuf, tot je de bus uit
## gaat; daarna `gleuf`. `bed` staat er tot dag_klaar, daarna `bedplek`. Losse beelden: brief_boem_open, brief_hik_open, flapgleuf#0..3.
const Mijn := preload("res://plekken/busbuik/modellen.gd")
const Tex := preload("res://plekken/busbuik/texturen.gd")
const Licht := preload("res://texturen/licht.gd")
const Post := preload("res://erbij5/_modellen.gd")

const O := Mijn.O
const M := 60.0
const R := Tex.R
const BED := [114, 229]
const KLEP := Vector2(224, 178)
const KLEP_R := Vector2(22, 28)
const HOEP := 78.0                                   ## tot zo hoog hangt het behang
const VOET := [162, 299]                             ## waar je dier staat als de stempel op hem landt (de staplek speler); `naar` in de stap schuift hem naar waar het echt staat
const GEEL := ["of", ["niet", "rijm_goed"], "dag_klaar"]
const REGEN := ["en", "rijm_goed", ["niet", "dag_klaar"]]

static func g(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundf(s + d) / 2.0, roundf(s - d) / 2.0]

static func sta(px: float, py: float, kant: int) -> Array: return g(px, py) + [kant]
static func plekje(naam: String, px: float, py: float, achter := "", y := 0) -> Dictionary:
	var q := g(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": y, "achter": achter}
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]} if q is Array else q)

func gegevens() -> Dictionary:
	var bd := g(BED[0], BED[1])
	return {
		"naam": "De brievenbus", "gebied": "dorp", "binnen": true, "geluid": "binnen",
		"vloer": [[50, 222], [92, 206], [150, 204], [196, 208], [236, 222], [258, 244], [262, 278], [226, 314], [178, 328], [96, 328], [46, 314], [16, 286], [16, 248]].map(func(q): return g(q[0], q[1])),
		"staan": {"speler": sta(162, 299, 0), "maatje": sta(112, 312, 0), "bed": [bd[0] + 2, bd[1] + 1, 0, 5, 6], "kussen": [bd[0] - 10, bd[1], 0, 8, 19]},
		"eigen_zit": ["bed", "kussen"],
		"uitgangen": [{"id": "klep", "naar": "markt_papier", "vlak": [198, 146, 54, 70], "loop": g(210, 236), "richting": "deur"}],
		"grapjes": [
			{"id": "gleuf", "ding": "gleuf", "vlak": [90, 60, 120, 42], "geluid": "papier", "zin": "Plof! Weer een brief. Ik zit al vol.",
				"doet": b_("gleuf", [[1, 260], [2, 320], {"geluid": "zoef"}, [3, 130], [4, 130], [5, 130], [6, 170], [7, 130], [8, 130], {"geluid": "plof"}, [9, 1500], [0, 100]]),
				"derde_zin": "Plof! Die viel op de muis. Post voor jou, muis!",
				"derde": [{"beeld": "kaart_valt", "ms": 60}, {"wacht": 2200, "dwarrel": 1}, {"geluid": "plof"}, {"wacht": 1600}, {"beeld": "gleuf#0", "ms": 100}]},
			{"id": "sok", "ding": "sok", "geluid": "ritsel", "zin": "Ik ben geen brief. Ik ben wel gepost.",
				"doet": b_("sok", [[4, 220], [5, 220], [4, 220], [5, 260], [1, 200], [0, 100]]),
				"derde_zin": "Aan wie? Aan een voet. Meer weet ik niet.",
				"derde": b_("sok", [[4, 200], [6, 1900], [5, 200], [0, 100]])},
			{"id": "pakje", "ding": "pakje", "geluid": "klop", "zin": "Mag ik er al uit? Nee? Regent het al?",
				"doet": [{"schud": 1}] + b_("pakje", [[3, 700], {"geluid": "piep"}, [4, 1300], [3, 300], [5, 500], [0, 100]]),
				"derde_zin": "Sst. Ik ben een verrassing. Ook voor mij.",
				"derde": b_("pakje", [[2, 500], [5, 400], {"schud": 1}, [3, 1200], [5, 300], {"geluid": "giechel"}, {"schud": 1}, [0, 100]])},
			{"id": "stempel", "ding": "stempel", "geluid": "boing", "zin": "Pats! Nu ben jij van vandaag.",
				"doet": [{"beeld": "stempel#2", "ms": 420}, {"geluid": "stempel"}, {"beeld": "stempel#3", "ms": 380, "naar": "speler", "vanaf": VOET}, {"beeld": "stempel#4", "ms": 1700, "naar": "speler", "vanaf": VOET},
					{"beeld": "stempel#2", "ms": 220, "naar": ""}, {"beeld": "stempel#0", "ms": 100}],
				"derde_zin": "Pats! Mis. Nu is de deken van vandaag.",
				"derde": b_("stempel", [[2, 300], [5, 300], {"geluid": "stempel"}, [6, 300], [7, 1700], [0, 100]])},
			{"id": "wand", "ding": "wand", "vlak": [200, 110, 68, 34], "geluid": "papier", "zin": "Lieve oma, het gaat goed. De rest is nat.",
				"doet": b_("wand", [[1, 180], [2, 1900], [1, 180], [0, 100]]),
				"derde_zin": "Slik. Zo. Nu hangt alles een plekje verder.",
				"derde": [{"geluid": "slurp"}] + b_("wand", [[3, 160], [4, 160], [5, 160], [6, 1700], [0, 100]])},
			{"id": "postzak", "ding": "postzak", "geluid": "zucht", "zin": "Jullie sliepen op mij. Ik zei niets.",
				"doet": b_("postzak", [[4, 700], [5, 700], [4, 500], [0, 100]]),
				"derde_zin": "Jouw muis snurkt. Dat mag je best weten.",
				"derde": b_("postzak", [[5, 500], {"geluid": "snurk"}, [6, 380], [7, 520], [8, 420], [6, 380], [7, 520], [4, 700], [0, 100]])}],
		"verstop": [
			plekje("achter_bed", 142, 212, "bed"),
			plekje("bij_postzak", 180, 234),
			plekje("onder_gleuf", 62, 224),
			plekje("bij_klep", 244, 238),
			plekje("bij_pakje", 34, 294),
			plekje("tussen_brieven", 188, 326)],
	}

func bouw() -> void:
	maat(270, 360, O)
	lucht("dag", 150)
	grond("eigen/envelop", 150)
	_elke(overal(), 0.0, func(i: int, _a: float, x: int, z: int) -> void:
		if x + z < 2.0 * M and Vector2(x - M, z - M).length() > R + 1.0: _mt[i] = -1)
	na_grond(_vloer)
	na_grond(_wand)
	na_grond(_klep)
	na_grond(_randbrieven)
	zet_px("glijbaan")
	# --- aan de wand
	los_px("flapgleuf", "flapoog", 4, {"als": "flapgleuf"})
	dingen[-1].merge({"beeld": _lang("flapgleuf", [0, 0, 0, 0, 1, 0, 0, 2, 2, 2, 0, 1]), "ms": 380, "lus": true}, true)
	_als("flapgleuf", ["niet", ["was", "markt_papier"]])                 # tot je naar buiten gaat; ook na herladen in zijn gesprek
	op_("tekening", "tekening", 78, 175, 1, {"als": "tekening"})
	op_("kaart_giraf", "kaart_giraf", 34, 184, 2, {"lus": false})
	op_("sok", "sok", 186, 118, 7)
	dingen[-1].merge({"beeld": ["sok#0", "sok#1", "sok#0", "sok#3"], "ms": 620}, true)
	op_("wand", "rij", 200, 128, 7, {"als": "wand", "lus": false})
	# --- op de vloer
	var v := g(28, 260)
	zet("stapel", v[0], v[1], {"los": false})
	ding("pakje", "pakje", v[0], v[1], 6, {"y": 5, "d": 2, "blok": false})
	dingen[-1].merge({"beeld": _lang("pakje", [0, 0, 0, 0, 0, 1, 0, 2, 2, 0, 1]), "ms": 420, "lus": true}, true)
	v = g(180, 218)
	ding("postzak", "postzak", v[0], v[1], 9, {"blok": [v[0] - 7, v[1] - 7, v[0] + 7, v[1] + 7]})
	dingen[-1].merge({"beeld": _lang("postzak", [0, 1, 2, 3]), "ms": 520, "lus": true}, true)
	blok.append([v[0] - 7, v[1] - 7, v[0] + 7, v[1] + 7])
	v = g(64, 281)
	ding("plasje", "plasje", v[0], v[1], 4, {"ver": true, "ms": 520})
	ding("brief_s", "natbrief", v[0], v[1], 1, {"als": "brief_s", "y": 0, "d": -4})
	v = g(BED[0], BED[1])
	ding("bed", "bed", v[0], v[1], 1, {"als": "bed", "d": 4})
	_als("bed", ["niet", "dag_klaar"])
	ding("bed_voor", "bed_voor", v[0], v[1], 1, {"als": "bed_voor", "d": 11})
	_als("bed_voor", ["niet", "dag_klaar"])
	_schaduw_en_blok("bedvorm", v[0], v[1], {"schaduw": false}, {})
	ding("bedschaduw", "bedschaduw", v[0], v[1], 1, {"ver": true, "als": "bedschaduw"})
	_als("bedschaduw", ["niet", "dag_klaar"])
	ding("bedplek", "bedplek", v[0], v[1], 1, {"ver": true, "als": "bedplek"})
	_als("bedplek", "dag_klaar")
	for q in [["brief_boem", 0, -17, -3], ["brief_hik", 1, 7, 5]]:
		ding(q[0], "brief_dek", v[0], v[1], 1, {"als": q[0], "d": 14, "p": {"kant": q[1], "dx": q[2], "dy": q[3]}})
		beeldje(q[0] + "_open", "brief_dek", {"kant": q[1], "dx": q[2], "dy": q[3], "open": true})
		_als(q[0], ["niet", "dag_klaar"])
	v = g(228, 307)
	ding("kaasbrief", "kaasbrief", v[0], v[1], 1, {"als": "kaasbrief", "blok": false})
	# --- wat door de lucht gaat
	los_px("stempel", "stempel", 8, {"d": 260, "ver": false})
	dingen[-1].merge({"beeld": ["stempel#0", "stempel#1"], "ms": 900, "lus": true}, true)
	los_px("gleuf", "valpost", 10, {"als": "gleuf", "lus": false, "d": 262, "ver": false})
	_als("gleuf", ["was", "markt_papier"])
	beeldje("kaart_valt", "kaartval")
	_licht()

func _als(wat: String, als) -> void: for d in dingen: if d.id == wat: d["als"] = als
func _lang(naam: String, rij: Array) -> Array: return rij.map(func(k): return "%s#%d" % [naam, k])

## Iets dat al op pixels van het hele beeld getekend is: voetpunt = voxel (0, 0).
func zet_px(naam: String) -> void: zet(naam, 0, 0, {"ver": true})
func los_px(id_: String, naam: String, n: int, op := {}) -> void: ding(id_, naam, 0, 0, n, {"ver": true, "schaduw": false, "blok": false}.merged(op, true))

## Iets plat aan de wand, met zijn voetpunt op een pixel.
func op_(id_: String, naam: String, px: int, py: int, n: int, op := {}) -> void:
	var v := voxel(px, py)
	ding(id_, naam, v.x, v.y, n, {"ver": true}.merged(op, true))

# ------------------------------------------------------------------ de vloer en de rand brieven

func _vloer() -> void:
	for y in h:
		for x in b:
			var i := y * b + x
			if _laag[i] != GROND: continue
			var q := Vector2((y + 0.5 - o.y + (x + 0.5 - o.x) / 2.0) / 2.0, (y + 0.5 - o.y - (x + 0.5 - o.x) / 2.0) / 2.0)
			var k := Tex.vloer(q, x, y)
			var d := (q - Vector2(M, M)).length()
			var c := Art.rgb(k)
			if _cel[i] >= 0 and _sch[_cel[i]] == 1: c = Art._donker(c, SCHADUW)
			# onder de wand is het schemerig, midden in de kamer licht
			var voet := roundi(o.y + 2.0 * M - sqrt(maxf(0.0, 2.0 * R * R - pow((x - o.x + 0.5) / 2.0, 2.0))))
			if y - voet < 5: c = Art._donker(c, Vector3(0.80, 0.70, 0.76))
			elif y - voet < 11 and (x + y) % 2: c = Art._donker(c, Vector3(0.88, 0.80, 0.84))
			if d > R: c = Art.rgb(Tex.BLIK[5])
			_kl[i] = c

## Vooraan ligt de post in hopen: buiten de rand van de envelop, van achter naar voren gelegd, onderaan donkerder.
func _randbrieven() -> void:
	var img := Image.create_empty(b, h + 20, false, Image.FORMAT_RGBA8)
	var lijst: Array = []
	for i in 105:
		var x := Ruis.punt(i, 1, 21) * 290.0 - 10.0
		var boog := o.y + 2.0 * M + sqrt(maxf(0.0, 2.0 * R * R - pow((x - o.x) / 2.0, 2.0)))
		var y := boog + 7.0 + Ruis.punt(i, 2, 21) * 60.0
		if y > h + 12: continue
		lijst.append([y, x, i])
	lijst.sort_custom(func(a, c): return a[0] < c[0])
	for l in lijst:
		var n: int = l[2]
		Post.brief(img, l[1], l[0], Ruis.punt(n, 3, 21) * TAU, ["wit", "room", "room", "blauw", "wit", "rood", "geel"][n % 7], 10.5 + n % 3, false, 2)
	for y in h:
		for x in b:
			var k := img.get_pixel(x, y)
			if k.a < 0.5 or _laag[y * b + x] != GROND: continue
			var boog := o.y + 2.0 * M + sqrt(maxf(0.0, 2.0 * R * R - pow((x - o.x) / 2.0, 2.0)))
			var t := clampf((y - boog) / 50.0, 0.0, 1.0)
			t = ceilf(t * 3.0 + (0.4 if (x + y) % 2 else 0.0)) / 3.0
			if k.get_luminance() < 0.6: k = k.lerp(Palet.WITHOUT[3], 0.45)          # de lijntjes zacht: hier hoeft niemand te kijken
			_kl[y * b + x] = Art._donker(Art.rgb(k), Vector3(0.96, 0.88, 0.86).lerp(Vector3(0.74, 0.58, 0.64), minf(1.0, t)))

# ------------------------------------------------------------------ de ronde wand

func _wand() -> void:
	for px in b:
		var u := (px - o.x + 0.5) / 2.0
		var s := sqrt(2.0 * R * R - u * u)
		var voet := roundi(o.y + 2.0 * M - s)
		var t := asin(u / (sqrt(2.0) * R))
		var A := t * R * 2.83 + 400.0
		for py in range(0, voet):
			var i := py * b + px
			_laag[i] = MUUR
			_kl[i] = _muur(px, py, A, voet - 1 - py, t)

func _blik(t: float, px: int, py: int) -> Color: return Tex.BLIK[clampi(int(t + (0.35 if (px + py) % 2 else 0.0)), 0, 6)]

func _muur(px: int, py: int, A: float, yp: int, t: float) -> int:
	# hoe licht het hier is: bij de gleuf en in de streep licht het meest, opzij en onderin het minst
	var q := Vector2(px, py)
	var bij := 1.0 - clampf((q - Mijn.GLEUF).length() / 150.0, 0.0, 1.0)
	var zij := pow(absf(t) / 1.1, 2.0)
	var toon := 2.9 - bij * 1.9 + zij * 1.5 + (0.45 if t < -0.3 else 0.0)
	# --- de gleuf: een dikke, opgekrulde rand, en erachter de dag
	if Mijn.in_gleuf(px + 0.5, py + 0.5):
		return Art.rgb(Palet.GEEL[0] if py > 85 else (Palet.LUCHT["dag"][6] if py > 76 else Palet.LUCHT["dag"][5]))
	if Mijn.in_gleuf(px + 0.5, py + 0.5, 6.0):
		if Mijn.in_gleuf(px + 0.5, py + 0.5, 1.2): return Art.rgb(Tex.BLIK[5])
		var hoog := py < Mijn.GLEUF.y
		return Art.rgb(Tex.BLIK[(3 if hoog else 0) if Mijn.in_gleuf(px + 0.5, py + 0.5, 3.6) else (1 if hoog else 2)])
	if Mijn.in_gleuf(px + 0.5, py + 0.5, 7.4): return Art.rgb(Tex.BLIK[5])
	# --- een hoepel van blik boven het behang, en een plint
	for ring: Array in [[HOEP, 8.0], [0.0, 7.0]]:
		var e := yp - float(ring[0])
		if e >= 0.0 and e < ring[1]:
			var nagel := Vector2(fposmod(A, 17.0) - 8.5, e - ring[1] * 0.5)
			if nagel.length() < 2.3: return Art.rgb(_blik(toon - 1.6 if nagel.x + nagel.y > 0.0 else toon + 0.6, 0, 0))
			if e < 1.0: return Art.rgb(_blik(toon + 2.0, 0, 0))
			return Art.rgb(_blik(toon - 0.9 if e > ring[1] - 2.0 else toon - 0.1, px, py))
	# --- het blik zelf: staande platen met een naad en een rij nagels
	var naad := fposmod(A - 28.0, 58.0)
	var blik := toon + (Ruis.wolk(A * 0.6, yp * 1.1, 30.0, 3) - 0.5) * 0.9
	if naad < 1.4: blik += 1.6
	elif naad < 2.6: blik -= 0.9
	elif yp > HOEP + 8.0:
		var n := Vector2(naad - 8.0, fposmod(yp, 15.0) - 7.5)
		if n.length() < 2.1: blik += -1.3 if n.x + n.y > -0.3 else 0.9
		elif absf(naad - 34.0) < 9.0: blik -= 0.35                  # een glans over het midden van de plaat
	if yp > HOEP and yp < HOEP + 14.0 and yp >= HOEP + 8.0: blik += 0.5
	# de koepel begint
	var kap := 172.0 + 6.0 * cos(t * 2.0)
	if yp > kap - 26.0: blik += clampf((yp - kap + 26.0) / 15.0, 0.0, 2.2)
	if yp >= HOEP:
		var los := Tex.behang(A, yp, 17) if yp > HOEP + 12.0 and px > 66 else Color(0, 0, 0, 0)       # hierboven plakt er nog maar hier en daar een
		if los.a < 0.5: return Art.rgb(_blik(blik, px, py))
		return Art._donker(Art.rgb(los), Vector3(0.90, 0.74, 0.72).lerp(Vector3(0.72, 0.52, 0.55), clampf(zij + (yp - 100.0) / 90.0, 0.0, 1.0)))
	# --- het behang
	var k := Tex.behang(A, yp)
	if k.a < 0.5: return Art.rgb(_blik(blik + 1.5, px, py))
	var onder := Tex.behang(A + 1.6, yp + 2.0)                      # een randje schaduw waar een brief over een ander ligt
	var donker := clampf(0.50 - bij * 0.62 + zij * 0.55, 0.0, 1.0)
	donker = ceilf(donker * 5.0 + (0.4 if (px + py) % 2 else 0.0) - 0.2) / 5.0
	return Art._donker(Art.rgb(k), Vector3(1.0, 0.95, 0.90).lerp(Vector3(0.74, 0.55, 0.57), clampf(donker, 0.0, 1.0)))

# ------------------------------------------------------------------ de klep

## Een rond deurtje van rood blik op een kier: erachter een streep markt. Scharnieren rechts.
func _klep() -> void:
	for y in range(142, 216):
		for x in range(190, 262):
			var q := Vector2(x + 0.5, y + 0.5) - KLEP
			q.y += q.x * -0.12
			var e := Vector2(q.x / KLEP_R.x, q.y / KLEP_R.y).length()
			var r := Vector2(q.x / (KLEP_R.x + 5.0), q.y / (KLEP_R.y + 5.0)).length()
			if r > 1.05: continue
			var k: Color
			if e < 1.0: k = _markt(x, y, q)
			elif r < 1.0:
				k = Tex.BLIK[1 if q.y < 0.0 and q.x < 6.0 else (2 if q.x > -8.0 else 3)]
				var hk := fposmod(q.angle() * 12.0 / TAU, 1.0)
				if absf(hk - 0.5) < 0.12 and r > 0.87 and r < 0.96: k = Tex.BLIK[0]
				if e < 1.05: k = Tex.BLIK[5]
			else: k = Tex.BLIK[6].lerp(Tex.BLIK[4], 0.3)
			_kl[y * b + x] = Art.rgb(k)
	# de deur zelf, open naar ons toe
	var m := KLEP + Vector2(13, 3)
	for y in range(140, 218):
		for x in range(216, 262):
			var q := Vector2(x + 0.5, y + 0.5) - m
			var a := Vector2(q.x / 13.0, q.y / 30.0).length()
			var c := Vector2((q.x - 4.0) / 13.0, q.y / 30.0).length()
			if a > 1.0 and c > 1.0: continue
			var k: Color = Tex.BLIK[4]
			if a <= 1.0:
				k = Tex.BLIK[2]
				if a > 0.95: k = Tex.BLIK[5]
				elif a > 0.84: k = Palet.GEEL[2] if q.x < 0.0 else Palet.GEEL[3]                    # de gele rand, net als aan de kant van de markt
				elif a > 0.76: k = Tex.BLIK[3]
				elif absf(q.x + q.y * 0.12 + 3.0) < 1.6: k = Tex.BLIK[1]
				var gr := Vector2((q.x + 5.0) / 3.2, (q.y - 2.0) / 4.6).length()          # een ring om aan te trekken
				if gr < 1.0 and gr > 0.5: k = Palet.GEEL[1] if q.y < 2.0 else Palet.GEEL[3]
			elif c > 0.93: k = Tex.BLIK[6]
			_kl[y * b + x] = Art.rgb(k)

func _markt(x: int, y: int, q: Vector2) -> Color:
	if q.x < -KLEP_R.x * 0.72 + absf(q.y) * 0.1 and absf(q.y) < 24: return Tex.BLIK[5]
	if q.y > 9.0:                                                      # het plein, vol post
		var k := Tex.brief(Vector2(fposmod(x * 1.0 + floorf(y / 7.0) * 5.0, 13.0) - 6.5, 3.5 - fposmod(y, 7.0)), 6.5, 3.5, 1 + int(y / 7) * 3)
		return k.lerp(Color.WHITE, 0.15)
	if q.y > -4.0 and q.x < 5.0: return Palet.MINT[1 if posmod(x, 6) < 3 else 3] if q.y < 1.0 else (Palet.HOUT[2] if q.y < 3.0 else Palet.PLEISTER[1])
	if q.y > -13.0 + absf(q.x + 5.0) * 0.9 and q.y < 9.0 : return Palet.DAKPAN[1 if (x + y) % 3 else 2] if q.y < -4.0 else Palet.PLEISTER[0]
	return Palet.LUCHT["dag"][2 if q.y < -14.0 else 3]

# ------------------------------------------------------------------ het licht

func _licht() -> void:
	na_grond(_lichtvlek)
	for q: Array in [["gleuflicht", Licht.WARM, GEEL], ["gleuflicht_regen", Color("#BCD8F4"), REGEN]]:
		var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
		for y in range(80, 262):
			var t := (y - Mijn.GLEUF.y) / 182.0
			var m := lerpf(Mijn.GLEUF.x, 116.0, t)
			var br := lerpf(50.0, 60.0, t)
			for x in range(int(m - br), int(m + br) + 1):
				if x < 0 or x >= b: continue
				var u := (x + 0.5 - m) / br
				var baan := 0.6 + 0.4 * sin(u * 6.0 + 0.8)
				var s := (1.0 - pow(absf(u), 9.0)) * baan * (1.0 - smoothstep(0.46, 0.92, t))
				if y < 98 and Mijn.in_gleuf(x + 0.5, y + 0.5): continue
				s = ceilf(s * 4.0 + (0.45 if (x + y) % 2 else 0.0) - 0.22) / 4.0
				if s > 0.0: img.set_pixel(x, y, Color(q[1], minf(1.0, s) * (0.46 if q[0] == "gleuflicht" else 0.34)))
		var vak_ := img.get_used_rect()
		platen[q[0]] = Art.Plaat.new(img.get_region(vak_), vak_.position.x - o.x, vak_.position.y - o.y)
		dingen.append({"id": q[0], "plaat": q[0], "x": 0, "z": 0, "y": 0, "d": 30, "ver": false, "beeld": [q[0]], "ms": 0, "lus": false, "als": q[2]})
	var regen := Image.create_empty(b, 110, false, Image.FORMAT_RGBA8)    # in de regen is de gleuf blauw, met druppels
	for y in range(59, 105): for x in range(84, 216): if Mijn.in_gleuf(x + 0.5, y + 0.5): regen.set_pixel(x, y, Palet.BLAUW[1] if (x * 3 + y) % 11 > 1 or y % 9 > 5 else Color.WHITE)
	var vk := regen.get_used_rect()
	platen["gleuflucht"] = Art.Plaat.new(regen.get_region(vk), vk.position.x - o.x, vk.position.y - o.y)
	dingen.insert(0, {"id": "gleuflucht", "plaat": "gleuflucht", "x": 0, "z": 0, "y": 0, "d": 0, "ver": true, "beeld": ["gleuflucht"], "ms": 0, "lus": false, "als": REGEN})
	los_px("stofjes", "stofjes", 4, {"ms": 460, "d": 204, "ver": false})

## Een lichte vlek waar de streep de vloer raakt.
func _lichtvlek() -> void:
	for y in range(208, 324):
		for x in range(40, 236):
			if _laag[y * b + x] != GROND: continue
			var t := 1.0 - Vector2((x - 134) / 90.0, (y - 268) / 48.0).length()
			if t > 0.0: punt(x, y, Licht.WARM, 0.42 * ceilf(t * 3.0 + (0.3 if (x + y) % 2 else 0.0) - 0.15) / 3.0)
