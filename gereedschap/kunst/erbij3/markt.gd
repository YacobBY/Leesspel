# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het dier van sneeuw dat jullie de ochtend na aflevering 3 bouwen: het staat in latere afleveringen op de gewone markt. In aflevering 3 zelf is de markt
## een eigen plek (plekken/markt_kamer) en heeft hij alles van daar. De modellen hieronder (de leunstoel) gebruikt aflevering 4 ook.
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
const LEVEND := ["dier_lijf", "dier_kop", "dier_hoed", "dier_buik", "puf"]
const TOT := ["niet", "sneeuw_buiten"]
const DIER := [93, 67]

static func tabel() -> Dictionary: return {"dier_lijf": dier_lijf, "dier_kop": dier_kop, "dier_hoed": dier_hoed, "dier_buik": dier_buik, "puf": puf, "niets": N.M.niets}

static func bouw(e) -> void:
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
	return {"staan": {"vuur": [109, 63, 3]}, "blok_ook": ["sneeuwdier"], "niet_samen": ["sneeuwdier", "sneeuwdier_kop", "sneeuwdier_hoed", "sneeuwdier_buik"],
		"grapjes": [{"id": "sneeuwdier", "ding": "sneeuwdier_kop", "geluid": "tinkel", "zin": "Ik sta heel stil. Dat kan ik goed.",
			"doet": [{"wacht": 500}, {"beeld": "kop_{dier.1#}_knipoog", "ms": 420}, {"beeld": "kop_{dier.1#}", "ms": 200}, {"deeltjes": "sneeuw"}]}]}

const STANDEN := [
	{"naam": "winterochtend, het dier groeit", "jaar": "winter", "weg": ["sneeuwdier_hoed", "sneeuwdier_buik"], "beeld": {"sneeuwdier": "lijf_bal", "sneeuwdier_kop": "kop_slurf"},
		"dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"], ["schaap@dot", "vuur"]]},
	{"naam": "klaar, oren rond muts", "jaar": "winter", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"]]},
	{"naam": "winteravond, snavel vleugels pan", "jaar": "winter", "avond": true, "beeld": {"sneeuwdier": "lijf_vleugels", "sneeuwdier_kop": "kop_snavel", "sneeuwdier_hoed": "hoed_pan", "sneeuwdier_buik": "buik_bel"},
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

# ------------------------------------------------------------------ de kudde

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
			if d < 7.6 and d > 4.0: Vorm.bx(v, x, HALS - 2, z, 1, 2 if d < 7.0 else 1, 1, Palet.LILA[3] if posmod(int(Vector2(x, z).angle() * 5.0 + 40.0), 4) < 3 else Palet.LILA[1])
		Vorm.bx(v, 7, HALS - 9, 4, 2, 8, 3, Palet.LILA[3])
		Vorm.verf(v, 7, 8, HALS - 9, HALS - 8, 4, 6, Palet.LILA[1])
		Vorm.verf(v, 7, 8, HALS - 5, HALS - 5, 4, 6, Palet.LILA[1])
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
			Vorm.cil(v, 0, KRUIN - 2, 0, 5.8, 3, Palet.GEEL[3])
			for y in 7: Vorm.cil(v, 0, KRUIN + y, 0, 5.2 - y * y * 0.075, 1, [Palet.LILA[4], Palet.LILA[3]][y / 2 % 2])
			for q in v: if q["y"] < KRUIN and posmod(q["x"] - q["z"], 3) == 0: q["k"] = Palet.GEEL[4]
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

