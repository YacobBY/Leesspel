# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De markt in aflevering 3: de huiskamer van Dons (leunstoel, kleden, lamp), het vuur van Bol, de sorteerkast van Flap; de sneeuwkudde die uit de deuren
## stuift, en daarna het dier van sneeuw dat je zelf bouwt: lijf, kop, hoed en wat er in zijn buik zit zijn vier losse dingen op een voetpunt.
const N := preload("res://erbij3/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Binnen := preload("res://voorwerpen/binnen.gd")
const WIT: Array = Palet.WITHOUT
const S: Array = Palet.SNEEUW
const HOUT: Array = Palet.HOUT

const WEG := ["feestbord", "ballonnen"]
const LEVEND := ["deursneeuw", "vuur", "vuurvorm", "kudde", "dier_lijf", "dier_kop", "dier_hoed", "dier_buik", "puf"]
const TOT := ["niet", "sneeuw_buiten"]
const DIER := [93, 67]

static func tabel() -> Dictionary:
	return {"zetel": zetel, "niets": N.M.niets, "kleed3": Binnen.kleed, "schemerlamp": schemerlamp, "vuur": vuur, "vuurvorm": vuurvorm, "sorteerkast": sorteerkast, "kudde": kudde, "dier_lijf": dier_lijf, "dier_kop": dier_kop,
		"dier_hoed": dier_hoed, "dier_buik": dier_buik, "puf": puf, "deursneeuw": deursneeuw}

static func bouw(e) -> void:
	e.ding("kleden", [["kleden", "kleed3", {"b": 24, "d": 20, "rij": Palet.ROOD}]], 65, 91, {"ver": true, "wanneer": TOT})
	e.ding("kleed_blauw", [["kleed_blauw", "kleed3", {"b": 18, "d": 16, "rij": Palet.BLAUW, "patroon": "ruit"}]], 78, 62, {"ver": true, "wanneer": TOT})
	e.ding("schemerlamp", [["schemerlamp", "schemerlamp", {}]], 45, 79, {"wanneer": TOT, "gloed": true})
	e.ding("leunstoel", [["leunstoel", "zetel", {"kant": 0}], ["leunstoel_puf", "zetel", {"kant": 0, "puf": true}]], 64, 91, {"d": -8, "wanneer": TOT})
	e.ding("leunstoel_voor", [["leunstoel_voor", "zetel", {"kant": 1}]], 64, 91, {"d": 8, "wanneer": TOT, "schaduw": false})
	e.ding("kampvuur", [["kampvuur#0", "vuur", {"beeld": 0}], ["kampvuur#1", "vuur", {"beeld": 1}], ["kampvuur#2", "vuur", {"beeld": 2}], ["kampvuur_plof", "vuur", {"beeld": 3}]], DIER[0], DIER[1],
		{"lus": 3, "ms": 190, "wanneer": TOT, "gloed": true, "schaduw": ["vuurvorm"]})
	e.ding("sorteerkast", [["sorteerkast", "sorteerkast", {}], ["sorteerkast#1", "sorteerkast", {"beeld": 1}], ["sorteerkast#2", "sorteerkast", {"beeld": 2}]], 52, 4, {"y": 1.5, "wanneer": TOT})
	e.ding("deursneeuw", [["deursneeuw#0", "deursneeuw", {"beeld": 0}], ["deursneeuw#1", "deursneeuw", {"beeld": 1}]], 7, 30, {"lus": 2, "ms": 300, "wanneer": TOT, "schaduw": false})
	var k: Array = []
	for i in 5: k.append(["sneeuwkudde#%d" % i, "kudde", {"beeld": i}])
	e.ding("sneeuwkudde", [["leeg", "niets", {}]] + k, 0, 0, {"d": 400, "schaduw": false, "als": "rijm_goed"})
	# het dier van sneeuw
	var na := "bord_gekozen"             # tijdens het bouwen zet het verhaal de platen een voor een neer (`leeg` tot dan)
	var l: Array = []
	for n: String in ["rond", "lang", "vleugels", "bal"]: l.append(["lijf_" + n, "dier_lijf", {"soort": n}])
	e.ding("sneeuwdier", l, DIER[0], DIER[1], {"atlas": "dal3", "sjabloon": "lijf_{dier.2#}", "wanneer": na})
	l = []
	for n: String in ["oren", "slurf", "snavel"]: l.append(["kop_" + n, "dier_kop", {"soort": n}])
	for n: String in ["oren", "slurf", "snavel"]: l.append(["kop_%s_knipoog" % n, "dier_kop", {"soort": n, "knipoog": true}])
	e.ding("sneeuwdier_kop", l, DIER[0], DIER[1], {"atlas": "dal3", "sjabloon": "kop_{dier.1#}", "d": 0.2, "wanneer": na, "schaduw": false})
	l = []
	for n: String in ["muts", "hoog", "pan"]: l.append(["hoed_" + n, "dier_hoed", {"soort": n}])
	e.ding("sneeuwdier_hoed", l, DIER[0], DIER[1], {"atlas": "dal3", "sjabloon": "hoed_{dier.3#}", "d": 0.4, "wanneer": na, "schaduw": false})
	l = []
	for n: String in ["zaadje", "bel", "koek"]: l.append(["buik_" + n, "dier_buik", {"soort": n}])
	e.ding("sneeuwdier_buik", l, DIER[0], DIER[1], {"atlas": "dal3", "sjabloon": "buik_{buik#}", "d": 0.3, "wanneer": na, "schaduw": false})
	# het hoopje puft nu sneeuw
	for i in 3: e.los("hoopje", [["hoopje_puf_wit#%d" % i, "puf", {"beeld": i}]])
	e.leeg()

static func gegevens() -> Dictionary:
	return {
		"staan": {"vuur": [109, 63, 3]}, "eigen_zit": ["gast"], "blok_ook": ["kampvuur", "sneeuwdier"],
		"uitgangen": [{"id": "vijver", "naar": "vijver", "vlak": [234, 246, 36, 56], "loop": [104, 46], "richting": "rechts"}],
		"niet_samen": ["sneeuwkudde", "sneeuwdier", "sneeuwdier_kop", "sneeuwdier_hoed", "sneeuwdier_buik"],
		"grapjes": [
			{"id": "leunstoel", "ding": "leunstoel", "geluid": "poef", "zin": "Zucht. Ik ben moe van het zitten.",
				"doet": [{"schud": 1}, {"beeld": "leunstoel_puf", "ms": 700}, {"deeltjes": "stof"}, {"beeld": "leunstoel", "ms": 100}]},
			{"id": "sorteerkast", "ding": "sorteerkast", "geluid": "papier", "zin": "Hatsjoe! Alles door elkaar.",
				"doet": [{"beeld": "sorteerkast#1", "ms": 300}, {"beeld": "sorteerkast#2", "ms": 300}, {"geluid": "nies"}, {"beeld": "sorteerkast#1", "ms": 260}, {"beeld": "sorteerkast", "ms": 100}],
				"derde": [{"beeld": "sorteerkast#2", "ms": 500}, {"geluid": "nies"}, {"schud": 2}, {"deeltjes": "stof"}, {"beeld": "sorteerkast#1", "ms": 300}, {"beeld": "sorteerkast", "ms": 100}],
				"derde_zin": "Ik weet het weer: alles is voor jou!"},
			{"id": "sneeuwdier", "ding": "sneeuwdier_kop", "geluid": "tinkel", "zin": "Ik sta heel stil. Dat kan ik goed.",
				"doet": [{"wacht": 500}, {"beeld": "kop_{dier.1#}_knipoog", "ms": 420}, {"beeld": "kop_{dier.1#}", "ms": 200}, {"deeltjes": "sneeuw"}]}],
	}

const OVER := ["deursneeuw", "leunstoel", "leunstoel_voor", "kleden", "kleed_blauw", "schemerlamp", "kampvuur", "sorteerkast"]
const NA := ["sneeuwdier", "sneeuwdier_kop", "sneeuwdier_hoed", "sneeuwdier_buik"]
const STANDEN := [
	{"naam": "dag, de huiskamer", "kleur": "goud", "beeld": {"vlag": "vlag_wappert"}, "weg": NA, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast", "zit"], ["kangoeroe@bakker", "vuur"]]},
	{"naam": "avond, de lamp brandt", "kleur": "goud", "avond": true, "weg": NA, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast", "zit"], ["kangoeroe@bakker", "vuur"]]},
	{"naam": "de sneeuw gaat naar buiten", "kleur": "rood", "weg": NA, "met": ["sneeuwkudde"], "beeld": {"sneeuwkudde": "sneeuwkudde#2"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast", "zit"], ["kangoeroe@bakker", "vuur"]]},
	{"naam": "winterochtend, het dier groeit", "jaar": "winter", "weg": OVER + ["sneeuwdier_hoed", "sneeuwdier_buik"], "beeld": {"sneeuwdier": "lijf_bal", "sneeuwdier_kop": "kop_slurf"},
		"dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"], ["schaap@dot", "vuur"]]},
	{"naam": "klaar, oren rond muts", "jaar": "winter", "weg": OVER, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"]]},
	{"naam": "winteravond, snavel vleugels pan", "jaar": "winter", "avond": true, "weg": OVER, "beeld": {"sneeuwdier": "lijf_vleugels", "sneeuwdier_kop": "kop_snavel", "sneeuwdier_hoed": "hoed_pan", "sneeuwdier_buik": "buik_bel"},
		"dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"]]}]

# ------------------------------------------------------------------ de huiskamer

## De leunstoel van Dons: lila, met oren aan de rug en een gehaakt kleedje. kant 0 = rug, zitting en de achterste leuning; 1 = de voorste leuning, de rand
## van de zitting en het voetenbankje. Daartussen zit zij, met haar gezicht naar +x. puf: het kussen veert op.
static func zetel(p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.LILA
	if p.get("kant", 0) == 1:
		Vorm.ell(v, 0, 4, 8, 7.0, 4.4, 2.2, r[2], {"e": 3.4, "ymin": 1})
		Vorm.ell(v, 1, 7.6, 8, 6.2, 1.4, 2.2, r[1], {"e": 2.6})
		Vorm.ell(v, 6.6, 3, 0, 1.8, 2.6, 6.6, r[3], {"e": 3.4, "ymin": 1})
		Vorm.verf(v, 7, 9, 3, 4, 6, 9, r[4])
		for q in [[14, -2], [18, -2], [14, 3], [18, 3]]: Vorm.bx(v, q[0], 0, q[1], 1, 2, 1, HOUT[4])
		Vorm.ell(v, 16.5, 3, 0.8, 3.4, 2.0, 4.0, r[2], {"e": 3.2, "ymin": 2})
		Vorm.verf(v, 12, 20, 4, 6, -5, 6, r[1])
		for z in [-2, 1, 4]: Vorm.verf(v, 12, 20, 4, 6, z, z, WIT[0])
		return v
	for q in [[-8, -8], [5, -8], [-8, 7]]: Vorm.bx(v, q[0], 0, q[1], 2, 2, 2, HOUT[4])
	Vorm.ell(v, 0, 3, 0, 7.6, 2.4, 7.6, r[3], {"e": 3.6, "ymin": 1})
	Vorm.ell(v, 1, 5 if not p.get("puf", false) else 7, 0, 6.4, 1.8, 6.0, r[1], {"e": 3.2})
	Vorm.ell(v, -7, 13, 0, 2.6, 11.6, 7.8, r[2], {"e": 3.2, "ymin": 2})                          # de rug
	for z in [-8, 8]: Vorm.ell(v, -4.6, 18, z, 3.4, 6.0, 1.6, r[2], {"e": 2.6})                    # de oren
	Vorm.ell(v, 0, 5, -8, 7.0, 4.0, 2.2, r[2], {"e": 3.2, "ymin": 2})                              # de achterste leuning
	for q in [[20, -3], [20, 0], [20, 3], [16, -2], [16, 2]]: Vorm.oog(v, q[0], q[1], 1, r[4])
	for z in range(-5, 6):                                                                         # het gehaakte kleedje, met een schulprand
		var lang := 7 - absi(z) / 3 + int(z % 3 == 0) * 2
		var top := -1
		for q in v: if q["z"] == z and q["x"] < -4: top = maxi(top, q["y"])
		for q in v:
			if q["z"] != z or q["x"] > -3: continue
			if q["y"] > top - lang and (q["y"] >= top or q["x"] >= -6): q["k"] = [WIT[0], Palet.ROZE[1], WIT[1]][posmod(q["y"] + z, 3)] if posmod(q["y"] * 2 + z, 5) else r[2]
	return v

## Een staande lamp met een gele kap met franje. Brandt in het avondbeeld.
static func schemerlamp(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 3.2, 1, HOUT[4])
	Vorm.cil(v, 0, 1, 0, 1.8, 1, HOUT[3])
	Vorm.bx(v, 0, 2, 0, 1, 16, 1, HOUT[3])
	for y in [6, 11]: Vorm.cil(v, 0, y, 0, 1.0, 1, Palet.GEEL[3])
	for y in 8: Vorm.cil(v, 0, 17 + y, 0, 5.4 - y * 0.36, 1, Palet.LICHT_D if y < 5 else Palet.LICHT)
	Vorm.cil(v, 0, 25, 0, 2.2, 1, Palet.GEEL[3])
	for i in 16:
		var h := TAU * i / 16.0
		if i % 2: Vorm.bx(v, roundi(cos(h) * 5.4), 16, roundi(sin(h) * 5.4), 1, 1, 1, Palet.GEEL[3])
	return v

## Bol bakt buiten: een kring keien met vuur, een rooster op vier pootjes met drie broden (een zwart), de schep ernaast en een krijtbordje ertegen.
## beeld 0 tot 2 flakkert; 3: het zwarte brood ploft en rookt.
static func vuurvorm(p := {}) -> Array:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for i in 9:
		var h := TAU * i / 9.0 + 0.2
		Vorm.ell(v, cos(h) * 6.6, 1, sin(h) * 6.6, 2.0, 1.9, 2.0, Palet.STEEN[2 + i % 2], {"ymin": 0})
	for q in [[-4, 1, 4, -1], [1, -4, -1, 4]]: Vorm.tak(v, Vector3(q[0], 1, q[1]), Vector3(q[2], 2, q[3]), 0.9, HOUT[4])
	for q in [[0, 0, 7, 2.6], [3, 1, 6, 1.8], [-2, 3, 6, 1.8], [2, -3, 5, 1.6], [0, 4, 4, 1.5]]:
		var top: int = q[2] + [0, 2, -1, 1][(k + q[0] + 4) % 4]
		for y in mini(top, 7):
			var s: float = q[3] * (1.0 - pow(float(y) / top, 1.6)) + 0.2
			Vorm.cil(v, q[0], 2 + y, q[1], s, 1, Palet.LICHT if y < top * 0.4 else (Palet.LICHT_D if y < top * 0.7 else Palet.VUUR))
	for q in [[-7, -7], [6, -7], [-7, 6], [6, 6]]: Vorm.bx(v, q[0], 0, q[1], 1, 9, 1, Palet.STEEN[5])
	for a in range(-7, 7):
		for z in [-7, 6]: Vorm.bx(v, a, 9, z, 1, 1, 1, Palet.STEEN[4])
		for x in [-7, -4, -1, 2, 5, 6]: Vorm.bx(v, x, 9, a, 1, 1, 1, Palet.STEEN[4])
	for q in [[-4, -3, 0], [-3, 4, 1], [4, 1, 0]]:
		var n := v.size()
		var zwart: bool = q[2] == 1
		var hop := 3 if zwart and k == 3 else 0
		Vorm.ell(v, q[0], 11.6 + hop, q[1], 2.8, 2.4, 4.0, Palet.HERFST[2] if not zwart else Palet.GROT[4], {"e": 2.4, "ymin": 10 + hop})
		for i in range(n, v.size()):
			var w: Dictionary = v[i]
			if posmod(w["z"] - q[1] + 9, 3) == 0 and w["y"] > 12 + hop: w["k"] = Palet.PLEISTER[0] if not zwart else Palet.GROT[2]
			elif w["y"] > 12 + hop: w["k"] = Palet.HERFST[1] if not zwart else Palet.GROT[3]
	Vorm.tak(v, Vector3(10, 1, -10), Vector3(4, 21, -9), 0.0, HOUT[3])                              # de broodschep leunt tegen het rooster
	for q in [[21, 4], [22, 4], [23, 4], [24, 3], [25, 3], [26, 3]]: Vorm.bx(v, q[1] - 1, q[0], -9, 1, 1, 1, HOUT[1])
	for y in range(21, 27): Vorm.bx(v, 2, y, -11, 1, 1, 5, HOUT[1] if y < 26 else HOUT[0])
	return v

static func vuur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var lijst: Array = [[Art.bak(vuurvorm(p)), 0, 0]]
	if k == 3: lijst.append([Teken.vel(["...aa.", ".aabba", "abbbba", ".abba.", "..aa..", "...a.."], {"a": Palet.STEEN[3], "b": Palet.STEEN[2]}, -3, 0), -14, -38])
	else: lijst.append([Teken.vel([["..a.", ".ab.", "..b."], [".a..", "..b.", ".ab."], ["a..a", ".bb.", "..a."]][k], {"a": Palet.STEEN[1], "b": Palet.STEEN[2]}, -2, 0), -13 + k, -36 - k * 2])
	# het krijtbordje, schuin tegen de keien
	lijst.append([Teken.vel(["ooooooooooo..", "ozzzzzzzzzoo.", "ozwwzwwwzzoe.", "ozzzzzzzzzoe.", "ozwwwzwwzzoe.", "ozzzzzzzzzoe.", "ozwzwwwwzzoe.", "ozzzzzzzzzoe.", "ooooooooooo..", ".e.......e..."],
		{"o": HOUT[2], "z": Color("#5F7F7C"), "w": WIT[0], "e": HOUT[4]}, 0, 0), -15, 4])
	return N.M.samen(lijst)

## De sorteerkast van Flap: zes vakjes post op een onderstel, en een stok ertegen. beeld 1 en 2: de brieven schuiven.
static func sorteerkast(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	for q in [[-7, -2], [6, -2], [-7, 3], [6, 3]]: Vorm.bx(v, q[0], 0, q[1], 1, 3, 1, HOUT[4])
	Vorm.bx(v, -8, 3, -3, 16, 15, 1, HOUT[4])
	for x in [-8, -3, 2, 7]: Vorm.bx(v, x, 3, -2, 1, 15, 6, HOUT[2])
	for y in [3, 10, 17]: Vorm.bx(v, -8, y, -2, 16, 1, 6, HOUT[2] if y < 17 else HOUT[1])
	for i in 6:
		var x := -7 + i % 3 * 5
		var y := 4 + i / 3 * 7
		var n := 2 + Ruis.heel(i, k, 4) % 4
		for j in n:
			var kl: Color = [WIT[0], Palet.ROZE[1], WIT[1], Palet.GEEL[1], Palet.BLAUW[1]][Ruis.heel(i, j, 6) % 5]
			Vorm.bx(v, x + (j + k) % 2, y + j, -1, 3, 1, 4 + (j + k) % 2, kl)
		if i in [1, 5]: Vorm.bx(v, x + 1, y + n - 1, 3 + (n - 1 + k) % 2, 1, 1, 1, Palet.ROOD[2])
	if k == 2: for q in [[-9, 8, 5], [3, 20, 2], [9, 12, 4]]: Vorm.bx(v, q[0], q[1], q[2], 3, 1, 2, WIT[0])
	Vorm.tak(v, Vector3(12, 0, 4), Vector3(8, 19, 2), 0.0, HOUT[5])
	Vorm.tak(v, Vector3(10, 11, 3), Vector3(13, 15, 3), 0.0, HOUT[5])
	return v

# ------------------------------------------------------------------ de kudde

## De sneeuw stuift uit de deuren van de bakkerij en de post, in de vorm van vijf schapen, over de put heen de lucht in. In pixels van het beeld: het
## voetpunt is voxel (0, 0), dat is pixel (150, 112).
static func kudde(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := N.leeg_beeld(270, 170)
	# de deuren staan open: een lichte, stuivende opening
	for d: Array in [[99, 107, -1], [188, 98, 1]]:
		for x in (19 if d[2] < 0 else 14):
			for y in 33:
				var py: int = d[1] + y + (-x / 2 if d[2] < 0 else x / 2)
				if y < 3 and absi(x - 9) > 6 + y: continue
				N.stip(img, d[0] + x, py, S[2] if Ruis.vlek(x + k * 7, y, 5.0, 3) > 0.5 else S[0])
	var pad := func(t: float, bak: bool) -> Vector2:
		var a := Vector2(108, 118) if bak else Vector2(198, 116)
		var c := Vector2(140, 92) if bak else Vector2(176, 84)
		var b := Vector2(262, -14) if bak else Vector2(34, -10)
		return a.lerp(c, t).lerp(c.lerp(b, t), t)
	var schapen := [[0.0, true], [0.24, false], [0.42, true], [0.62, false], [0.80, true]]
	# het spoor van stuifsneeuw
	for i in 260:
		var bak := i % 2 == 0
		var t := Ruis.punt(i, 1, 5) * (0.30 + k * 0.24)
		var q: Vector2 = pad.call(t, bak) + Vector2(Ruis.punt(i, 2, 5 + k) - 0.5, Ruis.punt(i, 3, 5 + k) - 0.5) * (14.0 + 26.0 * t)
		var r := 0.6 + Ruis.punt(i, 4, 5) * (3.2 if t < 0.3 else 2.0)
		N.bol(img, q.x, q.y, r, r * 0.8, [S[0], S[1], S[3]])
	for i in 5:
		var t: float = (k + 1) * 0.27 - schapen[i][0] * 0.62
		if t < 0.04 or t > 1.05: continue
		_schaap(img, pad.call(t, schapen[i][1]), schapen[i][1], 0.62 + minf(t, 0.7) * 0.75, i + k)
	return N.snij(Art.Plaat.new(img, -150, -112))

static func _schaap(img: Image, m: Vector2, rechts: bool, maat: float, stap: int) -> void:
	var los := N.leeg_beeld(60, 48)
	var r := 1.0 if rechts else -1.0
	var q := Vector2(30, 24)
	for i in 4:
		var x: float = q.x + r * [-8, -4, 5, 9][i] * maat
		var uit: float = r * ([-3, 2][(i + stap) % 2]) * maat
		for t in 7: for d in 2: N.stip(los, roundi(x + uit * t / 6.0) + d, roundi(q.y + 6 * maat + t * maat), S[3])
	N.bol(los, q.x - r * 13 * maat, q.y - 2 * maat, 3 * maat, 2.6 * maat, [S[0], S[1], S[2]])
	for w: Array in [[-7, 1, 6.5], [0, 2, 7.0], [7, 1, 6.0], [-4, -4, 6.0], [4, -4, 6.0]]: N.bol(los, q.x + r * w[0] * maat, q.y + w[1] * maat, w[2] * maat, w[2] * maat * 0.86, [S[0], S[1], S[3]])
	N.bol(los, q.x + r * 14 * maat, q.y - 6 * maat, 4.6 * maat, 4.4 * maat, [S[2], S[3], S[4]])       # de kop
	N.bol(los, q.x + r * 12 * maat, q.y - 10 * maat, 4.0 * maat, 2.4 * maat, [S[0], S[0], S[2]])      # het krulletje
	N.bol(los, q.x + r * 10 * maat, q.y - 6 * maat, 1.4 * maat, 2.8 * maat, [S[3], S[4], S[4]])       # het oor
	for d in 2: N.stip(los, roundi(q.x + r * 15 * maat), roundi(q.y - 7 * maat) + d, Palet.BLAUW[5])
	los = N.omlijn(los, S[5])
	img.blend_rect(los, Rect2i(0, 0, 60, 48), Vector2i(m.round()) - Vector2i(30, 24))

# ------------------------------------------------------------------ het dier van sneeuw

const HALS := 20            ## hier begint elke kop
const KRUIN := 34           ## hier begint elke hoed

## Het lijf: rond, lang (dun en hoog op zijn achterpoten), vleugels, of bal: de eerste bal die Dot rolt.
static func dier_lijf(p := {}) -> Array:
	var v: Array = []
	var s: String = p.get("soort", "rond")
	match s:
		"rond":
			Vorm.ell(v, 0, 9.6, 0, 9.4, 10.4, 9.4, S[0], {"e": 2.3, "ymin": 0})
			for z in [-6, 6]: Vorm.ell(v, 7, 1.4, z, 4.0, 2.4, 3.2, S[0], {"ymin": 0})
			for z in [-9, 9]: Vorm.ell(v, 4, 11, z, 3.4, 2.4, 2.4, S[0])
		"bal":
			Vorm.ell(v, 0, 9.0, 0, 10.0, 11.4, 10.0, S[0], {"e": 2.2, "ymin": 0})
			N.bult(v, 8, 0, 10, 5, 4, 3, 4)
		"lang":
			Vorm.ell(v, 0, 4.6, 0, 6.8, 5.4, 6.8, S[0], {"e": 2.4, "ymin": 0})
			Vorm.ell(v, 0, 12, 0, 4.8, 9.4, 4.8, S[0], {"e": 2.6})
			for z in [-5, 5]:
				Vorm.ell(v, 6, 1.2, z, 4.2, 2.0, 2.4, S[0], {"ymin": 0})
				Vorm.tak(v, Vector3(2, 15, z), Vector3(5, 8, z * 1.5), 1.2, S[0])
			Vorm.tak(v, Vector3(-6, 2, 0), Vector3(-10, 7, 5), 1.3, S[0])
		"vleugels":
			Vorm.ell(v, 0, 9.4, 0, 7.4, 10.4, 6.8, S[0], {"e": 2.3, "ymin": 0})
			for kant in [-1, 1]:
				for i in 5: Vorm.ell(v, -1 - i * 0.8, 15 + i * 1.6 - absf(i - 2) * 0.4, kant * (7 + i * 2.0), 3.4 - i * 0.3, 3.6 - i * 0.35, 1.8, S[0])
				for i in 4: Vorm.ell(v, -2 - i, 11 + i * 2.2, kant * (8 + i * 2.2), 1.6, 2.6, 1.3, S[1])
			for z in [-3, 3]: Vorm.ell(v, 6, 1, z, 3.4, 1.6, 2.2, Palet.HERFST[1], {"ymin": 0})
	Vorm.ell(v, 0, HALS - 0.5, 0, 4.6, 1.8, 4.6, S[0])
	for q in v:
		if q["k"] != S[0]: continue
		if q["y"] < 2: q["k"] = S[2]
		elif q["y"] < 5 or q["y"] in [HALS - 1, HALS]: q["k"] = S[1]
	if s != "bal":                                                                                  # een sjaaltje, zodat kop en lijf bij elkaar horen
		for x in range(-8, 9): for z in range(-8, 9):
			var d := Vector2(x, z).length()
			if d < 7.6 and d > 4.0: Vorm.bx(v, x, HALS - 2, z, 1, 2 if d < 7.0 else 1, 1, Palet.ROOD[2] if posmod(int(Vector2(x, z).angle() * 5.0 + 40.0), 4) < 3 else WIT[0])
		Vorm.bx(v, 7, HALS - 9, 4, 2, 8, 3, Palet.ROOD[2])
		Vorm.verf(v, 7, 8, HALS - 9, HALS - 8, 4, 6, WIT[0])
		Vorm.verf(v, 7, 8, HALS - 5, HALS - 5, 4, 6, WIT[0])
	return v

## De kop kijkt naar +x, een tikje omhoog. oren, slurf of snavel; knipoog.
static func dier_kop(p := {}) -> Art.Plaat:
	var v: Array = []
	var s: String = p.get("soort", "oren")
	Vorm.ell(v, 1, HALS + 7, 0, 7.0, 7.6, 7.0, S[0], {"e": 2.4})
	for q in v: if q["y"] < HALS + 2: q["k"] = S[1]
	var n := v.size()
	match s:
		"oren":
			for z in [-5, 5]:
				for i in 9: Vorm.ell(v, -3 - i * 0.9, HALS + 11 + i * 1.7, z * (1.0 + i * 0.06), 1.9 - absf(i - 4) * 0.12, 1.8, 2.2 - absf(i - 4) * 0.2, S[0])
				for i in range(2, 7): Vorm.ell(v, -1.6 - i * 0.9, HALS + 11 + i * 1.7, z * (1.0 + i * 0.06), 1.2, 1.4, 1.0, Palet.ROZE[1])
			Vorm.ell(v, 6.6, HALS + 4, 2, 2.6, 2.6, 3.4, S[0])
			Vorm.ell(v, 9.0, HALS + 5.4, 2, 1.0, 1.0, 1.4, Palet.ROZE[3])
		"slurf":
			for z in [-1, 1]: Vorm.ell(v, -1, HALS + 8, z * 9, 2.0, 6.4, 5.0, S[0], {"e": 2.4})
			for z in [-1, 1]: Vorm.ell(v, 0.6, HALS + 8, z * 9.4, 1.2, 4.4, 3.2, S[2])
			for i in 9:
				var t := i / 8.0
				Vorm.ell(v, 7 + sin(t * 2.4) * 5.6, HALS + 5 - t * 7.0 + maxf(0.0, t - 0.6) * 14.0, 2.0 + t * 1.5, 2.5 - t * 0.9, 2.1 - t * 0.5, 2.5 - t * 0.9, S[0 if i % 3 else 1])
		"snavel":
			for i in 5: Vorm.ell(v, 7 + i * 1.3, HALS + 5 - i * 0.25, 2, 1.4, 1.9 - i * 0.3, 3.0 - i * 0.5, Palet.HERFST[1])
			Vorm.verf(v, 6, 14, HALS + 4, HALS + 4, -4, 6, Palet.HERFST[3])
			for i in 3: Vorm.ell(v, -4 - i, HALS + 13 + i, 0, 1.6, 1.8, 1.2, S[0])
	if s != "snavel": for q in [-4, 6]: for zz in 2: Vorm.oog(v, HALS + 5, q + zz, 1, Palet.ROZE[1], 0)
	# ogen van kool, op de pixel; hij kijkt een beetje naar ons. Een knipoog is een boogje.
	var kl := {"k": N.OOG, "w": WIT[0], "s": S[4]}
	var oog := Teken.vel([".kk.", "kwkk", "kkkk", "kkkk", ".kk."], kl, 0, 0)
	var dicht := Teken.vel(["....", ".kk.", "k..k", "....", "...."], kl, 0, 0)
	return N.M.samen([[Art.bak(v), 0, 0], [oog, 14, -54], [dicht if p.get("knipoog", false) else oog, -1, -50]])

## Wat hij op heeft. Elke hoed past op elke kop: hij staat op de kruin.
static func dier_hoed(p := {}) -> Array:
	var v: Array = []
	match p.get("soort", "muts"):
		"muts":
			Vorm.cil(v, 0, KRUIN - 2, 0, 5.8, 3, WIT[0])
			for y in 7: Vorm.cil(v, 0, KRUIN + y, 0, 5.2 - y * y * 0.075, 1, [Palet.MINT[3], Palet.MINT[2]][y / 2 % 2])
			for q in v: if q["y"] < KRUIN and posmod(q["x"] - q["z"], 3) == 0: q["k"] = WIT[2]
			Vorm.ell(v, 0, KRUIN + 8.4, 0, 2.4, 2.2, 2.4, Palet.GEEL[1])
		"hoog":
			Vorm.cil(v, 0, KRUIN - 2, 0, 7.4, 1, Palet.GROT[3])
			Vorm.cil(v, 0, KRUIN - 1, 0, 4.6, 12, Palet.GROT[4], 5.2)
			for q in v:
				if q["y"] in [KRUIN, KRUIN + 1, KRUIN + 2]: q["k"] = Palet.ROOD[2]
				elif q["y"] == KRUIN + 10: q["k"] = Palet.GROT[3]
		"pan":
			for y in 6: Vorm.cil(v, 0, KRUIN - 2 + y, 0, 6.4, 1, Palet.BLAUW[3] if y else Palet.BLAUW[4])
			Vorm.cil(v, 0, KRUIN + 4, 0, 5.6, 1, Palet.BLAUW[2])
			Vorm.verf(v, -3, 3, KRUIN + 4, KRUIN + 4, -3, 3, Palet.BLAUW[1])
			Vorm.bx(v, 6, KRUIN + 1, -1, 8, 1, 2, HOUT[3])
			Vorm.bx(v, 13, KRUIN + 1, -1, 1, 1, 2, HOUT[1])
	return v

## Wat er in zijn buik zit, met een kransje eromheen: een zaadje, een belletje of een koek.
static func dier_buik(p := {}) -> Art.Plaat:
	var kl := {"s": S[4], "S": S[5], "a": HOUT[2], "A": HOUT[4], "l": Palet.GEEL[1], "g": Palet.GEEL[2], "G": Palet.GEEL[4], "k": Palet.HERFST[1], "K": Palet.HERFST[3], "c": HOUT[5], "m": Palet.GRAS[3]}
	var r: Array = {"zaadje": ["...sssss..", "..s.m.m.s.", ".s..mm...s", "s...aaa..s", "s..alaaA.s", "s..aaaAA.S", "s...aAA..S", ".s...A..S.", "..sssSSS.."],
		"bel": ["...ssss...", "..s.GG.s..", ".s..gg..s.", "s..glgG..s", "s..glgG..s", "s.gllggG.S", ".s.GGGGG.S", "..s..c..S.", "...ssSSS.."],
		"koek": ["...ssss...", "..skkkks..", ".skkckkKs.", "skckkkkkKs", "skkkkckkKs", "skkckkkkKS", ".skkkkcKS.", "..sKKKKS..", "...ssSS..."]}[p.get("soort", "zaadje")]
	return Teken.vel(r, kl, 5, -15)

## Het hoopje (uit de plek zelf) puft een wolkje sneeuw.
static func puf(p := {}) -> Art.Plaat:
	var oud = load("res://plekken/markt/modellen.gd").tabel()["hoopje"].call({"beeld": 0})
	return N.M.samen([[oud if oud is Art.Plaat else Art.bak(oud), 0, 0], [N.pufwolk(p.beeld), 1, 0]])

## Er komt sneeuw onder de deur van de bakkerij door; twee mussen nemen er een bad in.
static func deursneeuw(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	N.bult(v, 0, 0, -2, 4, 11, 3, 4)
	N.bult(v, 3, 0, 5, 4, 6, 2, 7)
	var lijst: Array = [[Art.bak(v, false), 0, 0]]
	var vel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("WORTEL") + "/spel/beeld/leven.json")).platen
	var img := Image.new()
	img.load_png_from_buffer(FileAccess.get_file_as_bytes(OS.get_environment("WORTEL") + "/spel/beeld/leven.png"))
	img.convert(Image.FORMAT_RGBA8)
	for q: Array in [["mus/bad%s/0" % ["A", "B"][k], -13, 8], ["mus/%s/3" % ["badB", "kijk"][k], 9, 3]]:
		var r: Dictionary = vel[q[0]]
		lijst.append([Art.Plaat.new(img.get_region(Rect2i(r.x, r.y, r.b, r.h)), r.dx, r.dy), q[1], q[2]])
	for i in 7: lijst.append([Teken.vel(["w"] if i % 2 else ["ww", "ws"], {"w": S[0], "s": S[3]}, 0, 0), -22 + Ruis.heel(i, k, 3) % 38, -12 + Ruis.heel(i, k, 5) % 18])
	return N.M.samen(lijst)
