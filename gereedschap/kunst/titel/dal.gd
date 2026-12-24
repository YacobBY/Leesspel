# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Klaverdal zoals je het ziet als je aankomt: de molen, het dorp om de markt, de vijver met de brug, het bos, en achter alles de zee
## met de vuurtoren. Alles in het klein. De heuvel waar jij op staat is een eigen laag (heuvel.gd).
## Punten zijn pixels op het beeld: g(px, py). De einder ligt op rij EINDER.
## Met `avond` waar wordt het nacht.png, voor de film in het begin: maan, sterren, en licht achter de ramen.

## Met `nazomer` waar is het de titel van aflevering 6 (nazomer.gd): alle velden rijp koren, geen bloesem meer, en schoven in het veld.

const EINDER := 330
const O := Vector2i(135, EINDER)
var nazomer := false

static func g(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundf(s + d) / 2.0, roundf(s - d) / 2.0]

## Hetzelfde, met de rij geteld vanaf de einder.
static func p(px: float, onder: float) -> Array: return [px, EINDER + onder]
static func gp(px: float, onder: float) -> Array: return g(px, EINDER + onder)

static func rij(punten: Array) -> Array:
	return punten.map(func(q): return g(q[0], q[1]))

func neer(naam: String, px: float, onder: float, hoe := {}, op := {}) -> void:
	var q := gp(px, onder)
	zet(naam, q[0], q[1], op.merged({"p": hoe, "los": false}))

func bouw() -> void:
	maat(270, EINDER + 190, O)
	lucht("dag", EINDER + 4, {"zon": Vector2i(150, EINDER - 62) if not avond else null, "avond": "nacht"})
	if avond: _nachtlucht()
	verte("wolken", EINDER - 3, 30, {"zaad": 5, "nevel": 0.25, "schuif": 60})
	verte("bergen/groen", EINDER + 2, 34, {"nevel": 0.5, "zaad": 7, "schuif": 130})
	verte("heuvels/ver", EINDER + 4, 26, {"nevel": 0.25, "zaad": 5, "schuif": 150})
	grond("gras", EINDER - 2, {"golf": 2.0})
	# --- de zee, rechts achter, met de vuurtoren op een landtong
	water(veelhoek(rij([p(104, -40), p(106, 4), p(138, 16), p(176, 22), p(206, 26), p(226, 36), p(292, 46), p(330, -40)])).ruw(1.6, 9.0), {"soort": "water/zee", "diep": 3, "oever": "zand", "oeverbreed": 3.0})
	var kaap := gp(248, 40)
	verhoog(ovaal(kaap[0], kaap[1], 13, 11).ruw(2.0), 7, 4.0, {"top": "gras/wei"})
	# --- de molenheuvel links
	var m := gp(52, 84)
	verhoog(ovaal(m[0], m[1], 34, 34), 26, 30.0)
	var bult := gp(262, 104)
	verhoog(ovaal(bult[0], bult[1], 24, 26), 16, 24.0)
	# --- velden
	if nazomer:                                         # ook om de voet van de molenheuvel en achter het dorp
		vlak(veelhoek(rij([p(-6, 14), p(26, 12), p(34, 38), p(22, 48), p(-6, 46)])).ruw(1.4), "eigen/rijp", {"rand": "gras/bos", "randbreed": 1.0})
		vlak(veelhoek(rij([p(76, 48), p(98, 46), p(100, 78), p(84, 82)])).ruw(1.4), "eigen/rijp", {"rand": "gras/bos", "randbreed": 1.0})
		vlak(veelhoek(rij([p(178, 146), p(206, 134), p(284, 120), p(284, 184), p(196, 186)])).ruw(1.6), "eigen/rijp", {"rand": "gras/bos", "randbreed": 1.0})
	var rijp := "eigen/rijp" if nazomer else ""
	vlak(veelhoek(rij([p(76, 18), p(104, 14), p(122, 32), p(86, 42)])).ruw(1.0), rijp if nazomer else "eigen/tulpen", {"rand": "gras/bos", "randbreed": 1.0})
	vlak(veelhoek(rij([p(30, 12), p(68, 14), p(76, 34), p(40, 36)])).ruw(1.0), rijp if nazomer else "eigen/koren", {"rand": "gras/bos", "randbreed": 1.0})
	vlak(veelhoek(rij([p(-6, 112), p(34, 122), p(44, 166), p(-6, 178)] if nazomer else [p(-6, 116), p(30, 126), p(38, 160), p(-6, 166)])).ruw(1.0), rijp if nazomer else "eigen/lavendel", {"rand": "gras/bos", "randbreed": 1.2})
	# --- de vijver, met een beekje naar zee
	water(strook(rij([p(150, 18), p(140, 40), p(116, 58), p(108, 82), p(108, 116)]), 4.6).ruw(1.0), {"soort": "water/beek", "diep": 3, "oever": "gras/bos", "oeverbreed": 1.0})
	water(ovaal(gp(108, 142)[0], gp(108, 142)[1], 18, 14).ruw(2.0), {"diep": 4, "oever": "zand", "oeverbreed": 1.6})
	# --- de wegen en de markt
	var markt := gp(186, 104)
	pad(rij([p(186, 104), p(150, 104), p(108, 102), p(80, 94)]), 4.5)
	pad(rij([p(186, 112), p(184, 136), p(164, 166), p(150, 200)]), 5.5)
	pad(rij([p(200, 92), p(222, 66), p(242, 46)]), 3.5)
	vlak(ovaal(markt[0], markt[1], 15, 15), "steen/plavei", {"rand": "aarde/pad", "randbreed": 1.5, "rafel": 0.2})
	strooi(["spriet", "pol"], overal(), 90, {"op": ["gras"]})
	strooi(["madelief_klein", "boterbloem", "klaproos"], overal(), 26, {"op": ["gras"], "groep": 3})
	# --- het bos rechts en achter
	for q in [[268, 92, 17, 1], [254, 104, 18, 3], [270, 110, 21, 4]]: neer("mini_den", q[0], q[1], {"h": q[2], "zaad": q[3]})
	for q in [[10, 74, 5.0, "loof", 1], [22, 54, 4.2, "bloesem", 2], [6, 100, 5.6, "geel", 8], [128, 50, 3.4, "loof", 9], [90, 56, 3.4, "loof", 11], [100, 50, 3.0, "bloesem", 12],
		[146, 66, 3.6, "geel", 10]]: neer("mini_boom", q[0], q[1], {"r": q[2], "kleur": _blad(q[3], q[4]), "zaad": q[4]})
	# de bomen vooraan staan los: ze wiegen in de wind, en staan stil als hij weg is
	for q in [[252, 132, 6.4, "loof", 3], [232, 140, 5.0, "bloesem", 4], [264, 150, 7.0, "geel", 5], [240, 156, 5.6, "loof", 6], [216, 146, 4.4, "loof", 7],
		[66, 150, 5.6, "appel", 14], [48, 160, 4.8, "loof", 15], [142, 140, 4.4, "bloesem", 16]]:
		var plek := gp(q[0], q[1])
		ding("boom%d" % q[4], "mini_boom", plek[0], plek[1], 1, {"als": "boom%d" % q[4], "p": {"r": q[2], "kleur": _blad(q[3], q[4]), "zaad": q[4]}})
	if nazomer: for q in [[8, 136, 1], [26, 144, 2], [14, 156, 3], [32, 162, 4], [188, 158, 5], [204, 168, 6]]: neer("mini_schoof", q[0], q[1], {"zaad": q[2], "maat": 0.62})
	# --- het dorp: een krans huisjes om de markt, met de kerk erachter
	for q in [
		[158, 78, {"b": 8, "d": 8, "h": 8, "muur": "blauw", "dak": "rood", "nok": "z"}],
		[222, 86, {"b": 9, "d": 8, "h": 9, "muur": "rood", "dak": "steen", "nok": "z"}],
		[144, 98, {"b": 9, "d": 8, "h": 8, "muur": "geel", "dak": "rood", "nok": "z", "schoorsteen": true}],
		[230, 112, {"b": 9, "d": 9, "h": 9, "muur": "mint", "dak": "rood"}],
		[156, 124, {"b": 10, "d": 9, "h": 9, "muur": "roze", "dak": "blauw", "luifel": true}]]: neer("mini_huis", q[0], q[1], q[2])
	neer("mini_kerk", 188, 78)
	neer("mini_put", 186, 102)
	neer("mini_kraam", 208, 112)
	# --- vuurtoren en brug
	ding("toren", "mini_toren", kaap[0], kaap[1], 2, {"y": 3, "lus": false})
	neer("mini_brug", 108, 104, {}, {"y": 0})
	# --- wat beweegt
	zet("mini_molen", m[0], m[1], {"los": false})
	ding("wieken", "mini_wieken", m[0] + 10, m[1], 8, {"als": "wieken", "y": 13 + 41, "d": 8, "ms": 130, "schaduw": false})
	var r := gp(144, 98)
	ding("rook", "mini_rook", r[0] - 1, r[1] - 1, 6, {"y": 17, "ms": 260, "schaduw": false})
	for k in 6: beeldje("rook_stil#%d" % k, "mini_rook", {"beeld": k, "waait": false})
	for s in [["schaap1", 24, 110, 0], ["schaap2", 52, 118, 3], ["schaap3", 80, 128, 0]]:
		var q := gp(s[1], s[2])
		ding(s[0], "mini_schaap", q[0], q[1], 4, {"als": s[0], "lus": false, "p": {"draai": s[3]}})
	for s in [["boot1", 196, 16], ["boot2", 128, 8]]:
		var q := gp(s[1], s[2])
		ding(s[0], "mini_boot", q[0], q[1], 1, {"als": "boot", "y": -1, "schaduw": false})
	beeldje("boot_slap", "mini_boot", {"bol": false})
	for s in [["eend1", 100, 140], ["eend2", 116, 147]]:
		var q := gp(s[1], s[2])
		ding(s[0], "mini_eend", q[0], q[1], 1, {"als": "eend", "y": -2, "schaduw": false})
	for k in 3: beeldje("wolk#%d" % k, "mini_wolk", {"breed": [58, 40, 28][k], "zaad": k + 3})
	na_grond(_glans)
	# --- licht in de nacht: achter de ramen, in de molen en bij de put
	for q in [[158, 78, 30], [226, 88, 24], [150, 100, 34], [234, 114, 28], [164, 124, 34], [192, 88, 30], [62, 84, 34], [208, 116, 26]]:
		var g_ := gp(q[0], q[1])
		lichtje(g_[0], g_[1], 4.0, q[2])

## In de nazomer is de bloesem allang een appel, en wordt hier en daar een boom al geel.
func _blad(soort: String, nr: int) -> String:
	return soort if not nazomer else "appel" if soort == "bloesem" else "goud" if nr in [5, 8, 15] else soort

## De maan en meer sterren dan een gewone nacht: tot vlak boven de bergen, want op een laag scherm is de bovenkant niet te zien.
const MAAN := Vector2i(166, 212)
func _nachtlucht() -> void:
	for i in 90:
		var x := Ruis.heel(i, 21, 6) % b
		var y := Ruis.heel(i, 22, 6) % (EINDER - 26)
		if Jaar.nu == "" and Vector2(x - MAAN.x, y - MAAN.y).length() < 34.0: continue
		punt(x, y, Color("#FFF6D8"), 0.85 if i % 4 == 0 else 0.4)
		if i % 9 == 0:
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: punt(x + d.x, y + d.y, Color("#FFF6D8"), 0.4)
	if Jaar.nu != "": return                          # op de titel hangt de maan waar de naam van het verhaal niet staat: die tekent het spel zelf (titel/dal.gd)
	for y in range(-40, 41):
		for x in range(-40, 41):
			var af := Vector2(x, y).length()
			var p_ := MAAN + Vector2i(x, y)
			if af < 13.4:
				var krater := false
				for k: Array in [[-5, -3, 2.6], [4, 3, 3.2], [-2, 6, 1.9], [5, -6, 1.6]]: krater = krater or Vector2(x - k[0], y - k[1]).length() < k[2]
				punt(p_.x, p_.y, Color("#EFE0C4") if krater or Vector2(x - 3, y + 3).length() > 13.6 else Color("#FFF9E4") if Vector2(x - 4, y + 4).length() < 9.0 else Color("#FFF3CF"))
			elif af < 39.0 and (af < 21.0 or (af < 30.0 and (x + y) % 2 == 0) or (y % 2 == 0 and posmod(x, 4) == (absi(y) / 2 % 2) * 2)): punt(p_.x, p_.y, Color("#8F9CC4"), 0.3 if af < 21.0 else 0.22)

## Een paar glinsteringen op de zee onder de zon.
func _glans() -> void:
	for i in 30:
		var x := 132 + Ruis.heel(i, 1, 4) % 40
		var y := EINDER + Ruis.heel(i, 2, 4) % 16
		if _laag[y * b + x] != WATER: continue
		for k in 2 + i % 3: punt(x + k, y, Palet.ZEE[0], 0.8)
	if not avond: return
	for i in 46:                                       # het pad van de maan over de zee
		var y := EINDER - 2 + i / 2
		var x := MAAN.x - 3 + int((Ruis.punt(i, 5, 4) - 0.5) * (6.0 + i * 0.5))
		for k in 3 + Ruis.heel(i, 6, 4) % 5: if y < h and _laag[y * b + x + k] == WATER: punt(x + k, y, Palet.LICHT, 0.9)
