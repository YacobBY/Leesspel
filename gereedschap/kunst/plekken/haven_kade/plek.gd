# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De haven na de storm (aflevering 2). De golf van vannacht zette de boot van Roest hoog en droog op de kade, scheef op twee tonnen. Je loopt
## eromheen. 's Avonds is de boot weg: dan liggen er alleen de twee tonnen en een natte plek (avond.png heeft geen schaduw van de boot).
## Van achter naar voren: wolkendek met een gat, zee, kaap, eilandje, kade met de kraan op een hoofd, boot, plassen, keien, paal vooraan.
const Water := preload("res://texturen/water.gd")
const Mod := preload("res://plekken/haven_kade/modellen.gd")

const BX := 55.0            ## het voetpunt van de boot en van alles wat erop zit
const BZ := 50.0
const PLAS_VIS := Vector2(109, 122)
const PLAS_EEND := Vector2(130, 85)

func gegevens() -> Dictionary:
	return {
		"naam": "De haven", "gebied": "water", "geluid": "zee", "avond": true, "vloer_op_water": true,
		"vloer": [[46, 116], [30, 98], [24, 78], [24, 20], [36, 17], [70, 17], [88, 34], [112, 58], [126, 74], [128, 108], [112, 132], [84, 134], [62, 128]],
		"staan": {"speler": [86, 109, 0], "maatje": [114, 105, 3], "gast": [84, 42, 3], "gast2": [104, 86, 3]},
		"uitgangen": [{"id": "markt", "naar": "markt_tafel", "vlak": [0, 222, 36, 54], "loop": [54, 114], "richting": "links"}],
		"grapjes": [
			# de boot wordt wakker, kijkt naar zijn buik, en daar gaan de schelpen open
			{"id": "boot", "ding": "bootgezicht", "vlak": [96, 108, 124, 100], "geluid": "kraak", "zin": "Krak! Ik lig droog. Mijn buik kriebelt.",
				"doet": [{"beeld": "bootgezicht#1", "ms": 260}, {"beeld": "bootgezicht#3", "ms": 700}, {"beeld": "bootgezicht#1", "ms": 130}, {"beeld": "bootgezicht#2", "ms": 900}, {"geluid": "kraak"},
					{"beeld": "bootgezicht#1", "ms": 130}, {"beeld": "bootgezicht#4", "ms": 700}, {"beeld": "bootgezicht#1", "ms": 200}, {"beeld": "bootgezicht#0", "ms": 60}],
				"derde_zin": "Wij willen water! Of anders thee.",
				"derde": [{"beeld": "bootgezicht#1", "ms": 260}, {"beeld": "bootgezicht#2", "ms": 500}, {"geluid": "plop"}, {"beeld": "bootgezicht#5", "ms": 300}, {"beeld": "bootgezicht#6", "ms": 260}, {"beeld": "bootgezicht#5", "ms": 260},
					{"beeld": "bootgezicht#6", "ms": 260}, {"beeld": "bootgezicht#5", "ms": 900}, {"deeltjes": "druppel"}, {"beeld": "bootgezicht#6", "ms": 300}, {"beeld": "bootgezicht#5", "ms": 500}, {"geluid": "plop"}, {"beeld": "bootgezicht#1", "ms": 200}, {"beeld": "bootgezicht#0", "ms": 60}]},
			{"id": "meeuw", "ding": "meeuw", "geluid": "krijs", "zin": "Hé, dit is mijn net! Ik ving mezelf.",
				"doet": [{"beeld": "netmeeuw#3", "ms": 700}, {"schud": 2}, {"beeld": "netmeeuw#0", "ms": 300}, {"beeld": "netmeeuw#1", "ms": 500}, {"beeld": "netmeeuw#0", "ms": 100}],
				"derde_zin": "Laat maar hangen. Het schommelt fijn.",
				"derde": [{"beeld": "netmeeuw#1", "ms": 160}, {"beeld": "netmeeuw#4", "ms": 420}, {"beeld": "netmeeuw#0", "ms": 160}, {"beeld": "netmeeuw#5", "ms": 420}, {"beeld": "netmeeuw#0", "ms": 160}, {"beeld": "netmeeuw#4", "ms": 420}, {"deeltjes": "noot"},
					{"beeld": "netmeeuw#0", "ms": 160}, {"beeld": "netmeeuw#5", "ms": 420}, {"beeld": "netmeeuw#2", "ms": 200}, {"beeld": "netmeeuw#0", "ms": 100}]},
			{"id": "boei", "ding": "boei", "geluid": "klop", "zin": "Ik hoor in het water. Niet op een dak!",
				"doet": [{"beeld": "dakboei#1", "ms": 400}, {"beeld": "dakboei#2", "ms": 300}, {"beeld": "dakboei#1", "ms": 200}, {"beeld": "dakboei#2", "ms": 300}, {"hop": 3}, {"beeld": "dakboei#1", "ms": 700}, {"beeld": "dakboei#0", "ms": 60}],
				"derde_zin": "Nou ja. Het uitzicht is mooi.",
				"derde": [{"beeld": "dakboei#1", "ms": 350}, {"beeld": "dakboei#3", "ms": 220}, {"beeld": "dakboei#4", "ms": 220}, {"beeld": "dakboei#5", "ms": 220}, {"beeld": "dakboei#1", "ms": 220}, {"beeld": "dakboei#3", "ms": 220}, {"beeld": "dakboei#4", "ms": 220}, {"beeld": "dakboei#5", "ms": 220},
					{"beeld": "dakboei#6", "ms": 1000}, {"beeld": "dakboei#0", "ms": 60}]},
			{"id": "vis", "ding": "vis", "geluid": "plop", "zin": "Ik wacht hier op de zee. Die komt zo.",
				"doet": [{"beeld": "plasvis#3", "ms": 700}, {"beeld": "plasvis#1", "ms": 200}, {"beeld": "plasvis#3", "ms": 500}, {"geluid": "plop"}, {"beeld": "plasvis#4", "ms": 600}, {"beeld": "plasvis#0", "ms": 100}],
				"derde_zin": "Deze plas is van mij. Niet in stappen!",
				"derde": [{"beeld": "plasvis#4", "ms": 300}, {"geluid": "plons"}, {"beeld": "plasvis#5", "ms": 420}, {"beeld": "plasvis#6", "ms": 350}, {"deeltjes": "druppel"}, {"beeld": "plasvis#3", "ms": 700}, {"beeld": "plasvis#6", "ms": 300}, {"beeld": "plasvis#3", "ms": 500}, {"beeld": "plasvis#0", "ms": 100}]},
			{"id": "anker", "ding": "anker", "geluid": "tring", "zin": "Ik hing nog nooit zo hoog. Kijk mij!",
				"doet": [{"beeld": "anker#3", "ms": 500}, {"schuif": [-2, 0], "ms": 160}, {"schuif": [4, 0], "ms": 200}, {"schuif": [-2, 0], "ms": 160}, {"beeld": "anker#4", "ms": 900}, {"beeld": "anker#3", "ms": 200}, {"terug": true}, {"beeld": "anker#0", "ms": 60}],
				"derde_zin": "Ho! Niet laten zakken. Hier is het mooi.",
				"derde": [{"beeld": "anker#3", "ms": 400}, {"geluid": "kraak"}, {"beeld": "anker#5", "ms": 500}, {"geluid": "kraak"}, {"beeld": "anker#6", "ms": 900}, {"schud": 1}, {"geluid": "kraak"}, {"beeld": "anker#5", "ms": 250}, {"beeld": "anker#4", "ms": 900}, {"beeld": "anker#0", "ms": 60}]},
			{"id": "eend", "ding": "eend", "geluid": "kwak", "zin": "Kwak! De wind blies mij bijna om.",
				"doet": [{"beeld": "eend#1", "ms": 400}, {"beeld": "eend#3", "ms": 200}, {"schud": 2}, {"beeld": "eend#0", "ms": 200}, {"beeld": "eend#1", "ms": 400}, {"beeld": "eend#0", "ms": 100}],
				"derde_zin": "Kwak! Dit is geen vijver. Dit is een plas.",
				"derde": [{"geluid": "plons"}, {"beeld": "eend#2", "ms": 900}, {"deeltjes": "druppel"}, {"beeld": "eend#3", "ms": 220}, {"geluid": "kwak"}, {"beeld": "eend#1", "ms": 700}, {"beeld": "eend#0", "ms": 100}]},
			{"id": "laars", "ding": "laars", "geluid": "plop", "zin": "Bezet! Ik woon hier. Ook als het stormt.",
				"doet": [{"schud": 1}, {"beeld": "laars#1", "ms": 550}, {"geluid": "plop"}, {"beeld": "laars#2", "ms": 1100}, {"beeld": "laars#1", "ms": 250}, {"beeld": "laars#0", "ms": 100}],
				"derde_zin": "Hier is de huur, schipper!",
				"derde": [{"beeld": "laars#1", "ms": 250}, {"beeld": "laars#2", "ms": 350}, {"geluid": "plop"}, {"beeld": "laars#3", "ms": 500}, {"deeltjes": "ster"}, {"hop": 5}, {"hop": 3}, {"wacht": 900},
					{"beeld": "laars#2", "ms": 250}, {"beeld": "laars#1", "ms": 200}, {"beeld": "laars#0", "ms": 100}]},
			{"id": "ton", "ding": "ton", "geluid": "klop", "zin": "Ik ben maar een ton, hoor! Een natte ton.",
				"doet": [{"schud": 1}, {"beeld": "tonkrab#1", "ms": 700}, {"beeld": "tonkrab#0", "ms": 200}, {"beeld": "tonkrab#1", "ms": 400}, {"geluid": "plop"}, {"beeld": "tonkrab#2", "ms": 400}, {"beeld": "tonkrab#3", "ms": 300}, {"beeld": "tonkrab#2", "ms": 300}, {"beeld": "tonkrab#3", "ms": 400}, {"beeld": "tonkrab#1", "ms": 250}, {"beeld": "tonkrab#0", "ms": 60}],
				"derde": [{"beeld": "tonkrab#1", "ms": 400}, {"beeld": "tonkrab#2", "ms": 400}, {"geluid": "trippel"},
					{"beeld": "tonkrab#4", "schuif": [-6, -3], "ms": 140}, {"beeld": "tonkrab#5", "schuif": [-6, -3], "ms": 140}, {"beeld": "tonkrab#4", "schuif": [-6, -3], "ms": 140}, {"beeld": "tonkrab#5", "schuif": [-6, -3], "ms": 140}, {"wacht": 400}, {"geluid": "trippel"},
					{"beeld": "tonkrab#4", "schuif": [6, 3], "ms": 140}, {"beeld": "tonkrab#5", "schuif": [6, 3], "ms": 140}, {"beeld": "tonkrab#4", "schuif": [6, 3], "ms": 140}, {"beeld": "tonkrab#5", "schuif": [6, 3], "ms": 140}, {"geluid": "klop"}, {"beeld": "tonkrab#1", "ms": 300}, {"beeld": "tonkrab#0", "ms": 60}, {"deeltjes": "stof"}]}],
		"verstop": [
			{"id": "onder_de_boot", "x": 71, "z": 56, "y": 0, "achter": ""},
			{"id": "bij_het_anker", "x": 26, "z": 50, "y": 0, "achter": ""},
			{"id": "in_het_net", "x": 103, "z": 60, "y": 0, "achter": ""},
			{"id": "bij_de_ton", "x": 122, "z": 95, "y": 0, "achter": ""},
			{"id": "bij_de_plas", "x": 121, "z": 90, "y": 0, "achter": ""},
			{"id": "achter_het_bord", "x": 70, "z": 122, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, Vector2i(135, 96))
	_ver()
	# --- water en kade
	grond("water/zee", 116)
	water(overal(), {"soort": "water/zee", "diep": 12, "oever": ""})
	_planken(samen(vak(20, 14, 400, 400), vak(-3, 47, 22, 76)))
	# de straat achter de kade: keien met aangespoeld zand
	vlak(veelhoek([[20, 124], [58, 130], [84, 142], [124, 150], [200, 210], [20, 400]]).ruw(2.0), "steen", {"rand": "zand/nat", "randbreed": 3.5, "rafel": 0.6})
	vlak(strook([[24, 108], [44, 120], [66, 131]], 8).ruw(3.0), "zand/nat", {"rafel": 0.7})
	# natte plekken en plassen
	for q in [[PLAS_VIS, 12.5, 12.5, 11], [PLAS_EEND, 12, 12, 5]]:
		var g: Vector2 = q[0]
		vlak(ovaal(g.x, g.y, q[1] + 3.5, q[2] + 3.5).ruw(3.5), "eigen/nat", {"rafel": 0.5})
		water(ovaal(g.x, g.y, q[1], q[2]).ruw(3.0), {"soort": "eigen/plas", "diep": 0, "oever": ""})
	vlak(ovaal(34, 34, 6, 12).ruw(3.0), "eigen/nat", {"rafel": 0.5})
	water(ovaal(33, 34, 3, 8).ruw(2.0), {"soort": "eigen/plas", "diep": 0, "oever": ""})
	if avond:                                           # hier lag de boot
		vlak(ovaal(BX, BZ, 14, 34).ruw(4.0), "eigen/nat", {"rafel": 0.5})
		water(ovaal(BX + 2, BZ + 3, 7, 13).ruw(3.0), {"soort": "eigen/plas", "diep": 0, "oever": ""})
	else:
		_schaduw_en_blok("bootschaduw", BX, BZ, {"y": Mod.LIFT, "blok": false}, {})
		na_grond(_zonlicht)
	if avond: na_grond(_maanpad)
	strooi(["schelpje", "schelp_wit", "wiertje", "wierstreep", "splinter", "steentje"], vak(20, 14, 150, 134), 46, {"op": ["eigen"], "zaad": 4})
	strooi(["schelpje", "schelp_wit", "zeester_k", "wiertje", "steentje"], vak(20, 110, 180, 230), 26, {"op": ["zand", "steen"], "groep": 2})
	Water.beweeg(self, {"soort": "zee", "dicht": 16, "ms": 420, "vak": Rect2i(0, 116, 270, 100)})
	_vast()
	_los()
	vooraan("voorpaal", 265, 388)

## Lucht, wolkendek met een gat, de straal zon, zee en kaap.
func _ver() -> void:
	lucht([Color("#A9CDE8"), Color("#BCD9EC"), Color("#D3E5EC"), Color("#ECE9DD"), Color("#FBE8C6")], 100, {"avond": "avond", "maan": Vector2i(206, 26)})
	# het wolkendek: van ver (licht, laag) naar dichtbij (donker, hoog), met een gat rond de zon
	for q in [[30, 92, 60, 1, 0], [104, 90, 46, 2, 0], [258, 88, 44, 3, 0], [66, 74, 84, 4, 1], [-6, 66, 66, 5, 1], [152, 68, 50, 6, 1], [266, 62, 46, 7, 1], [24, 44, 96, 8, 2], [116, 42, 88, 9, 2], [270, 32, 60, 10, 2], [64, 18, 110, 11, 3], [160, 14, 70, 12, 3]]:
		_bui(q[0], q[1], q[2], q[3], q[4])
	if not avond: _straal_zon()
	else: _straal_toren()
	verte("zee", 124, 26, {"zaad": 3})
	verte("eigen/kaap", 117, 60, {"nevel": 0.16, "zaad": 2})

## Een dikke wolk met een platte onderkant; dichterbij (nr hoger) is hij donkerder. De kant naar de zon licht op.
func _bui(x: int, y: int, breed: int, z: int, nr: int) -> void:
	var dag := [["#EDEBEE", "#F8F2E8", "#FFFBEF"], ["#C6CEDD", "#DDE2EA", "#F6EFE4"], ["#AAB6CC", "#C3CCDC", "#E3E5EB"], ["#97A5C0", "#AEBAD0", "#CCD3E1"]]
	var nacht := [["#D59AA8", "#E8B0AC", "#F6CDB4"], ["#A886B4", "#C29ABC", "#E0B2B8"], ["#8576AC", "#9C88B6", "#BE9FC0"], ["#6F68A2", "#857AAE", "#A48EBA"]]
	var k: Array = (nacht if avond else dag)[nr].map(func(q): return Color(q))
	var bol: Array = []
	var n := 4 + breed / 13
	for i in n:
		var t := (i + 0.5) / n
		var r := breed * (0.07 + 0.11 * sin(t * PI)) + breed * 0.06 * Ruis.punt(i, 1, z)
		bol.append(Vector3(x - breed / 2.0 + breed * t, y - r * 0.5 - breed * 0.05 * sin(t * PI), r))
	for py in range(y - breed / 2, y + 1):
		for px in range(x - breed * 3 / 4, x + breed * 3 / 4):
			var beste := -9.0
			var licht := 0.0
			for q: Vector3 in bol:
				var d := Vector2(px - q.x, py - q.y)
				var a := 1.0 - d.length() / q.z
				if a > 0.0 and (beste < 0.0 or a * q.z > beste):
					beste = a * q.z
					licht = (d.x * (0.55 if x < 206 else -0.55) - d.y) / q.z
			if beste < 0.0: continue
			var voet := (y - py) / (breed * 0.2)
			var t2 := licht * 0.7 + voet * 0.55 - 0.15
			punt(px, py, k[2 if t2 > 0.62 else (1 if t2 > 0.16 else 0)])

## Een baan licht uit het gat in de wolken, schuin naar de boot.
func _straal_zon() -> void:
	for y in range(20, 100):
		for x in b:
			var m := 208.0 - (y - 20) * 0.42
			var half := 9.0 + (y - 20) * 0.34
			var u := absf(x - m) / half
			if u < 1.0: punt(x, y, Color("#FFF6D6"), 0.42 if u < 0.55 else (0.26 if (x + y) % 2 or u < 0.8 else 0.12))

## 's Avonds zwaait het licht van de vuurtoren over zee.
func _straal_toren() -> void:
	for x in range(0, 244):
		var i := 244 - x
		var half := 1.2 + i * 0.075
		for y in range(-24, 25):
			if absf(y) > half: continue
			punt(x, 79 + y - i / 14, Palet.GEEL[1], snappedf((0.62 if absf(y) < half * 0.5 else 0.36) * maxf(0.0, 1.0 - i / 150.0), 0.06))

## Het pad van de maan op zee, en een veegje in de plas waar de boot lag.
func _maanpad() -> void:
	for y in range(119, 172):
		var half := 3 + (y - 119) / 5
		for x in range(206 - half - 3, 206 + half + 4):
			if _laag[y * b + x] == SPUL or (_laag[y * b + x] != WATER and _laag[y * b + x] != VERTE): continue
			if y % 3 == 0 and Ruis.punt((x + y * 3) / 5, y, 4) > 0.42: punt(x, y, Palet.LICHT if absi(x - 206) < half / 2 else Palet.LICHT_D, 1.0 if absi(x - 206) < half / 2 else 0.8)

## Waar de zon door het wolkendek valt is het hout warmer.
func _zonlicht() -> void:
	for y in range(130, 300):
		for x in b:
			var i := y * b + x
			if _laag[i] <= VERTE or _laag[i] == WATER: continue
			var d := Vector2((x - 150.0) / 92.0, (y - 214.0) / 50.0).length()
			if d < 1.0: punt(x, y, Color("#FFE7B0"), 0.26 if d < 0.72 else (0.17 if (x + y) % 2 else 0.09))

func _planken(g: Gebied) -> void:
	var dek := _stof("eigen/kade")
	var zij := _stof("eigen/palen")
	_elke(g, 10.0, func(i: int, a: float, x: int, _z: int) -> void:
		if a >= 0.0:
			_oev[i] = clampi(int(a * 4.0) + 1, 1, 40)
			return
		_mt[i] = dek
		_hg[i] = 0
		_oev[i] = 0
		_zy[i] = zij)

func _vast() -> void:
	zet("walvis", 51, -9, {"y": -6, "blok": false, "schaduw": false, "p": {"beeld": 0}})
	zet("kraan", 8, 61)
	zet("ligton", BX, BZ - 17, {"d": -30})
	zet("staton", BX, BZ + 17, {"d": -30})
	zet("nethoop", 92, 23, {"blok": [84, 15, 102, 32]})
	zet("meerpaal", 23, 22, {"p": {"hoog": 9}})
	zet("touwrol", 100, 30, {"blok": false})
	for q in [[36, 78, 6, 1], [80, 60, 4, 2], [64, 100, 6, 3], [104, 82, 3, 4], [122, 118, 5, 6], [36, 26, 4, 8], [92, 126, 5, 9]]:
		zet("wier", q[0], q[1], {"p": {"groot": q[2], "zaad": q[3]}, "blok": false, "los": false, "schaduw": false})

func _los() -> void:
	ding("boot", "kadeboot", BX, BZ, 1, {"als": "boot", "lus": false, "blok": false, "schaduw": false})
	dingen[-1].plaat = "boot"
	dingen[-1].beeld = ["boot"]
	platen["boot"] = platen["boot#0"]
	platen.erase("boot#0")
	beeldje("boot_touw", "kadeboot", {"touw": true})
	for q in [[50, 68, 60, 80], [45, 38, 70, 68], [47, 19, 66, 38]]: blok.append(q)
	ding("bootgezicht", "bootgezicht", BX, BZ, 7, {"lus": false, "d": 1, "blok": false, "schaduw": false})
	ding("wimpel", "wimpel", BX, BZ, 4, {"ms": 200, "d": 2, "blok": false, "schaduw": false})
	ding("boei", "dakboei", BX, BZ, 7, {"lus": false, "d": 2, "blok": false, "schaduw": false})
	ding("was", "was", BX, BZ, 4, {"ms": 240, "d": 3, "blok": false, "schaduw": false})
	ding("meeuw", "netmeeuw", BX, BZ, 7, {"lus": false, "d": 4, "blok": false, "schaduw": false})
	_lus(["netmeeuw#0", "netmeeuw#1", "netmeeuw#0", "netmeeuw#2"], 700)
	ding("anker", "anker", 18, 51, 7, {"lus": false, "y": 38, "d": 6, "blok": false})
	_lus(["anker#0", "anker#1", "anker#0", "anker#2"], 900)
	ding("paal", "paal", 27, 86, 1, {"als": "paal", "p": {"links": [-34, -10], "zak": 5.0}, "lus": false, "blok": false})
	dingen[-1]["vlak"] = [6, 139, 22, 72]                       # alleen de paal zelf: de draden vangen geen tik
	platen["paal"] = platen["paal#0"]
	platen.erase("paal#0")
	platen["paal_blad"] = _plaat("paal", {"links": [-34, -10], "zak": 5.0, "blad": true})
	dingen[-1].plaat = "paal_blad"
	dingen[-1].beeld = ["paal_blad"]
	blok.append([25, 84, 29, 88])
	ding("havenbord", "scheefbord", 97, 145, 1, {"als": "havenbord", "lus": false})
	ding("vis", "plasvis", PLAS_VIS.x, PLAS_VIS.y, 7, {"lus": false, "y": -1, "blok": false})
	_lus(["plasvis#0", "plasvis#1", "plasvis#0", "plasvis#2"], 420)
	ding("eend", "eend", PLAS_EEND.x, PLAS_EEND.y, 4, {"lus": false, "y": -1, "blok": false, "schaduw": false, "spiegel": true})
	ding("laars", "laars", 109, 56, 4, {"lus": false})
	ding("ton", "tonkrab", 139, 107, 6, {"lus": false})
	var w := voxel(70, 58)
	ding("vogel", "vogel", w.x, w.y, 12, {"ver": true, "ms": 260})
	lichtje(14, 61, 24, 62)
	lichtje(97, 155, 28, 40)
	lichtjes.append([Vector2i(248, 79), 30, Palet.LICHT_D])

func _lus(beeld: Array, ms: int) -> void:
	dingen[-1].beeld = beeld
	dingen[-1].ms = ms
	dingen[-1].lus = true
