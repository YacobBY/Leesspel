# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Jouw wagon in aflevering 3. Nu: de kuil van Kluit, de sneeuw in de brievenbus, het pakje op de mat. Blijft: het tweede bord, de steen "binnen" en de scherf op
## de plank, en wat jouw regel doet: een bed dat naar buiten steekt, of een pot thee.
const N := preload("res://erbij3/_modellen.gd")
const W := preload("res://plekken/wagon/modellen.gd")
const Fig3 := preload("res://kern/figuren3.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const S: Array = Palet.SNEEUW
const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const LEVEND := ["thee", "kuil", "steen_b", "scherf", "bed_uit", "pakje"]
const O1 := "sleep_klaar"

static func tabel() -> Dictionary: return {"kuil": kuil, "bus": bus, "steen_b": steen_b, "scherf": scherf, "bed_uit": bed_uit, "thee": thee, "hoop_oud": N.M.hoopje, "pakje": Fig3.pakje, "bord2": bord2, "bed_vol": bed_vol}

static func bouw(e) -> void:
	e.ding("kuil", [["kuil", "kuil", {}], ["kuil_sneeuw", "kuil", {"sneeuw": true}]], 130, 75, {"schaduw": false})
	e.los("brievenbus", [["brievenbus_sneeuw#0", "bus", {"beeld": 0}], ["brievenbus_sneeuw#1", "bus", {"beeld": 1}], ["brievenbus_sneeuw#2", "bus", {"beeld": 2}]])
	e.los("bed", [["bed_vol#0", "bed_vol", {"beeld": 0}], ["bed_vol#1", "bed_vol", {"beeld": 1}]])
	e.eigen("hoopje", ["hoopje#0"], 118, 67, {"als": null})
	e.dingen[-1].erase("als")
	e.ding("bord_b", [["bord_b#0", "bord2", {"glans": 0}], ["bord_b#1", "bord2", {"glans": 1}], ["bord_b#2", "bord2", {"glans": 2}]], 130, 99, {"atlas": "dal3", "lus": 3, "ms": 520, "als": "bord_gekozen"})
	e.ding("steen_b", [["plank_steen_binnen", "steen_b", {}]], 34, 60, {"atlas": "dal3", "y": 27, "d": 3, "schaduw": false, "als": O1})
	e.ding("scherf", [["plank_scherf", "scherf", {}]], 35, 65, {"atlas": "dal3", "y": 27, "d": 3, "schaduw": false, "als": O1})
	e.ding("stoeppak", [["stoeppak", "pakje", {"soort": 3}]], 93, 81, {"als": ["en", O1, ["niet", "pak_gelezen"]]})
	e.ding("bed_uit", [["bed_uit", "bed_uit", {}], ["bed_half", "bed_uit", {"half": true}]], 42, 56, {"atlas": "dal3", "y": 8, "d": 14, "schaduw": false, "als": ["en", "bord_gekozen", ["dal", "bord3", "bed"]]})
	e.ding("theepot", [["theepot#0", "thee", {"beeld": 0}], ["theepot#1", "thee", {"beeld": 1}], ["theepot#2", "thee", {"beeld": 2}]], 117, 131, {"atlas": "dal3", "lus": 3, "ms": 340, "als": ["en", "bord_gekozen", ["dal", "bord3", "thee"]]})

static func gegevens() -> Dictionary:
	return {"niet_samen": ["bed_uit", "theepot", "stoeppak"], "blijft": [], "grapjes": [
		{"id": "kuil", "ding": "kuil", "geluid": "plop", "zin": "Hier ligt vast iets. Of iemand.", "doet": [{"schud": 1}, {"deeltjes": "stof"}, {"wacht": 300}, {"deeltjes": "stof"}]},
		{"id": "theepot", "ding": "theepot", "geluid": "stoom", "zin": "Fluit! Ik ben klaar. Alweer.", "doet": [{"hop": 3}, {"geluid": "stoom"}, {"schud": 2}]}]}

const NA := {"bord_a": "bord_a#0", "raam": "raam_sneeuw", "kuil": "kuil_sneeuw"}
const PLANK := ["blikje_plank", "steen_b", "scherf"]
const STANDEN := [
	{"naam": "het begin, sneeuw in de bus", "kleur": "goud", "met": ["blikje_plank"], "beeld": {"bord_a": "bord_a#0", "brievenbus": "brievenbus_sneeuw#1", "bed": "bed_vol#1"}, "dieren": [["muis@komma", "maatje"], ["hond@postbode", "gast"], ["wasbeer", "gast2"]]},
	{"naam": "Kluit graaft", "kleur": "rood", "met": ["blikje_plank"], "beeld": {"bord_a": "bord_a#0", "deur": "deur_rood"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"], ["konijn@schatzoeker", "gast2"]]},
	{"naam": "de ochtend erna, thee", "jaar": "winter", "met": PLANK + ["bord_b", "theepot", "stoeppak"], "beeld": NA, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast2"]]},
	{"naam": "het bed steekt uit", "jaar": "winter", "met": PLANK + ["bord_b", "bed_uit"], "beeld": NA, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["konijn@schatzoeker", "gast2"]]},
	{"naam": "winteravond", "jaar": "winter", "avond": true, "met": PLANK + ["bord_b", "theepot"], "beeld": NA, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "lente", "jaar": "lente", "weg": ["kuil"], "met": PLANK + ["bord_b", "bed_uit"], "beeld": {"bord_a": "bord_a#0"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["beer", "gast2"]]},
	{"naam": "zomer", "jaar": "", "weg": ["kuil"], "met": PLANK + ["bord_b", "theepot"], "beeld": {"bord_a": "bord_a#0"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["schaap", "gast"]]}]

## Een vierkante kuil met kaarsrechte randen en een vlaggetje: Kluit graaft netjes. sneeuw: hetzelfde gat in een dik pak, met een visgraat op de rand.
static func kuil(p := {}) -> Array:
	var v: Array = []
	var wit: bool = p.get("sneeuw", false)
	const R := 6
	for x in range(-R - 2, R + 3):
		for z in range(-R - 2, R + 3):
			var m := maxi(absi(x), absi(z))
			if m < R:                                                                       # de bodem, met een trapje
				var diep := x + z < -4
				Vorm.bx(v, x, 0, z, 1, 1, 1, Palet.AARDE[5] if not diep else Palet.AARDE[4])
				continue
			if m == R + 2 and Ruis.punt(x, z, 4) < 0.35: continue
			var h := 2 if m == R else 3 - (m - R)
			var k: Color = (S[0] if m > R else S[2]) if wit else (Palet.AARDE[1] if m > R else Palet.AARDE[3])
			Vorm.bx(v, x, 0, z, 1, maxi(1, h + int(m == R + 1)), 1, k)
			if m == R and (x == -R or z == -R): Vorm.verf(v, x, x, 0, 1, z, z, Palet.AARDE[4])
	for q in ([[8, 8], [-9, 3], [4, 9]] if not wit else []): Vorm.ell(v, q[0], 1, q[1], 1.6, 1.4, 1.6, Palet.AARDE[2], {"ymin": 0})
	Vorm.bx(v, -8, 0, -7, 1, 15, 1, HOUT[4])                                              # het vlaggetje met een kruisje
	Vorm.bx(v, -7, 10, -7, 6, 5, 1, Palet.ROOD[2])
	for q in [[-6, 11], [-5, 12], [-4, 13], [-4, 11], [-6, 13]]: Vorm.verf(v, q[0], q[0], q[1], q[1], -7, -7, WIT[0])
	if wit:                                                                                  # de schat: een graat, donker genoeg om op de sneeuw te zien
		var g: Array = Palet.ROTS
		Vorm.bx(v, -4, 5, 8, 9, 1, 1, g[2])
		for x in [-3, -1, 1, 3]:
			Vorm.bx(v, x, 6, 8, 1, 2, 1, g[2])
			Vorm.bx(v, x, 3, 8, 1, 2, 1, g[3])
		Vorm.bx(v, 5, 3, 8, 4, 5, 1, g[1])
		Vorm.bx(v, 7, 6, 9, 1, 1, 1, N.OOG)
		for y in [3, 4, 6, 7]: Vorm.bx(v, -6 + int(y in [4, 6]), y, 8, 1, 1, 1, g[2])
	return v

## Flap schudt je brievenbus leeg: 0 het klepje open met sneeuw erin, 1 er valt een hoopje uit, 2 het hoopje ligt eronder.
static func bus(p := {}) -> Array:
	var k: int = p.beeld
	var v: Array = W.brievenbusje({"beeld": 2})
	if k < 2: Vorm.bx(v, 5, 14, -3, 3, 3, 7, S[0])
	if k == 1:
		for q in [[8, 10, 0], [7, 7, -2], [9, 5, 2], [8, 12, 1]]: Vorm.ell(v, q[0], q[1], q[2], 1.7, 1.6, 1.7, S[0])
	if k > 0: N.bult(v, 8, 0, 0, 5.0 + k, 5.0 + k, 3 + k, 4)
	return v

## De steen met het woord "binnen", op de plank: zo groot als die van aflevering 2.
static func steen_b(_p := {}) -> Array:
	var v: Array = W.tabel()["steen_buiten"].call({}).duplicate(true)
	for q in v: if q["k"] in Palet.STEEN and Ruis.punt(q["z"], q["x"] * 5 + q["y"], 8) > 0.86: q["k"] = S[0]        # rijp
	return v

## Een scherf van een bord met een blauw randje.
static func scherf(_p := {}) -> Array:
	var v: Array = []
	for z in range(-2, 3):
		for y in range(0, 5):
			if y > [2, 4, 3, 2, 0][z + 2]: continue
			v.append({"x": 0, "y": y, "z": z, "k": Palet.BLAUW[3] if y == [2, 4, 3, 2, 0][z + 2] else WIT[0]})
	return v

## Het tweede bord op het tweede paaltje: zelfde vorm als het eerste, andere streepjes.
static func bord2(p := {}) -> Array:
	var v: Array = W.bordje({"bord": true, "glans": p.get("glans", 0)})
	Vorm.verf(v, -4, 5, 9, 15, 2, 2, HOUT[1])
	var g: int = p.get("glans", 0)
	for q in [[14, -4, 1], [14, 3, 5], [12, -4, -2], [12, 0, 4], [10, -4, 0], [10, 2, 3]]:
		for x in range(q[1], q[2] + 1): Vorm.verf(v, x, x, q[0], q[0], 2, 2, Palet.GEEL[0] if posmod(x * 2 + q[0] + g * 3, 9) == 0 else HOUT[5])
	return v

## Jouw regel "Hier past het hele dal in bed": het bed is een eind naar buiten geschoven, een extra stuk eraan, met twee lange poten op de stoep en vier kussens op
## een rij. half: halverwege. Voetpunt = dat van het bed in de wagon.
static func bed_uit(p := {}) -> Array:
	var v: Array = []
	var uit := 9 if p.get("half", false) else 19
	const Z0 := -4
	for x in [-10, 9]:
		Vorm.bx(v, x, 0, Z0, 1, 9 if x < 0 else 7, 9 + uit, HOUT[3])
		Vorm.bx(v, x, 9 if x < 0 else 7, Z0 + 1, 1, 1, 7 + uit, HOUT[2])
	Vorm.bx(v, -9, 2, Z0, 18, 2, 9 + uit, HOUT[4])
	Vorm.bx(v, -9, 4, Z0, 18, 2, 9 + uit, WIT[0])
	Vorm.bx(v, -9, 2, Z0 + 8 + uit, 18, 4, 1, HOUT[2])
	for x in [-10, 9]: Vorm.bx(v, x, -8, Z0 + 8 + uit, 1, 8, 1, HOUT[4])
	for x in range(-3, 9):
		for z in range(Z0 - 1, Z0 + 10 + uit):
			var kant := z == Z0 + 9 + uit
			var c: Color = [Palet.BLAUW[2], Palet.BLAUW[1], Palet.MINT[2], Palet.GEEL[1], Palet.ROZE[1], WIT[0]][Ruis.heel(floori((x + 3) / 3.0), floori((z + 6) / 3.0), 11) % 6]
			Vorm.bx(v, x, 6 - (4 if kant else 0), z, 1, 5 if kant else 1, 1, c)
	Vorm.bx(v, -3, 7, Z0, 2, 1, 9 + uit, WIT[0])
	var kl := [Palet.ROZE[0], Palet.MINT[1], Palet.GEEL[1], Palet.LILA[1]]
	for i in (2 if p.get("half", false) else 4): Vorm.ell(v, -6.5, 7, 0.5 + i * 6.6, 2.6, 1.7, 2.9, kl[i], {"e": 2.6})
	return v

## "Altijd staat hier thee gezet": een dampende pot met drie kopjes op een kistje. beeld 0 tot 2: de damp.
static func thee(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.bx(v, -8, 0, -5, 17, 5, 11, HOUT[3])
	for x in [-8, 8]: Vorm.verf(v, x, x, 0, 4, -5, 5, HOUT[4])
	Vorm.verf(v, -8, 8, 2, 2, -5, 5, HOUT[4])
	Vorm.bx(v, -8, 5, -5, 17, 1, 11, Palet.ROOD[1])
	for q in v: if q["y"] == 5 and (q["x"] + 20) % 4 < 2 and (q["z"] + 20) % 4 < 2: q["k"] = WIT[0]
	Vorm.ell(v, -2, 9.4, -1, 4.0, 3.8, 4.0, Palet.BLAUW[2], {"e": 2.4, "ymin": 6})
	Vorm.verf(v, -9, 9, 9, 9, -9, 9, WIT[0])
	Vorm.cil(v, -2, 13, -1, 2.0, 1, Palet.BLAUW[1])
	Vorm.bx(v, -2, 14, -1, 1, 1, 1, Palet.GEEL[2])
	Vorm.tak(v, Vector3(2, 8, -1), Vector3(5, 11, -1), 0.5, Palet.BLAUW[2])
	for q in [[-6, 10], [-7, 9], [-7, 8], [-6, 7]]: Vorm.bx(v, q[0], q[1], -1, 1, 1, 1, Palet.BLAUW[3])
	for q in [[5, 3, Palet.ROZE], [0, 4, Palet.GEEL], [6, -3, Palet.MINT]]:
		Vorm.cil(v, q[0], 6, q[1], 1.5, 2, q[2][2])
		Vorm.bx(v, q[0], 8, q[1], 1, 1, 1, Palet.AARDE[2])
	for i in 5: Vorm.bx(v, 5 + roundi(sin((i + k * 2) * 1.1)), 12 + i * 2, -1, 1, 1 + int(i % 2 == 0), 1, Color("#FFFFFF"))
	return v

## Het bed in de wagon met iemand helemaal onder de deken: een bult die ademt. beeld 0 en 1.
static func bed_vol(p := {}) -> Array:
	var v: Array = W.bed({})
	var hoog: float = 4.4 + p.get("beeld", 0) * 0.8
	for x in range(-3, 9):
		for z in range(-4, 5):
			var h := roundi(hoog * (1.0 - pow(absf(x - 2.0) / 7.0, 2.4)) * sqrt(maxf(0.0, 1.0 - pow(z / 5.6, 2))))
			var c: Color = [Palet.BLAUW[2], Palet.BLAUW[1], Palet.MINT[2], Palet.GEEL[1], Palet.ROZE[1], WIT[0]][Ruis.heel(floori((x + 3) / 3.0), floori((z + 6) / 3.0), 11) % 6]
			for y in h: Vorm.bx(v, x, 7 + y, z, 1, 1, 1, c)
	return v
