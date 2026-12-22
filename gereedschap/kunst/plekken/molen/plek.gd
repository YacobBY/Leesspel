# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De molen op de heuvel. Links de grote molen, rechts de hooiwagen, links vooraan de oude slaapsteen; in de diepte het dorp.
## Drie grote dingen, de rest is klein en ligt aan de rand. Punten op de grond staan hier als pixels van het beeld: g(px, py).
##
## Voor het verhaal (tmp/plan/aflevering1.json) heten drie dingen precies zo:
##   wieken      "wieken_draait" (lus van 8) is de gewone stand; "wieken_stil" als er geen wind is
##   modder      "modder_knol", "modder_dommel", "modder_bol": wiens afdruk er staat; vanzelf staat er geen
##   slaapsteen  de steen met het rijm; het hoekje met het laatste woord is eraf
## Een grapje met "derde" doet bij elke derde tik die stappen in plaats van "doet" (en zegt dan "derde_zin").

const O := Vector2i(135, 110)

## De voxel bij een pixel op de grond, op halven.
static func g(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundf((s + d)) / 2.0, roundf((s - d)) / 2.0]

static func rij(punten: Array) -> Array:
	return punten.map(func(q): return g(q[0], q[1]))

static func sta(px: float, py: float, kant: int) -> Array:
	return g(px, py) + [kant]

static func plekje(naam: String, px: float, py: float, achter := "", y := 0) -> Dictionary:
	var q := g(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": y, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "De molen", "gebied": "heuvels", "geluid": "molen", "avond": true,
		"vloer": rij([[2, 252], [46, 250], [84, 256], [128, 238], [150, 240], [168, 214], [172, 184], [180, 178], [196, 178], [198, 214], [204, 244], [268, 258], [268, 292], [232, 306], [232, 342], [22, 342], [2, 300]]),
		"staan": {"speler": sta(106, 314, 0), "maatje": sta(160, 336, 3), "gast": sta(200, 294, 3)},
		"uitgangen": [
			{"id": "molenbinnen", "naar": "molenbinnen", "vlak": [94, 190, 36, 56], "loop": g(124, 250), "richting": "deur"},
			{"id": "markt", "naar": "markt", "vlak": [172, 144, 44, 46], "loop": g(192, 188), "richting": "achter"},
			{"id": "moestuin", "naar": "moestuin", "vlak": [234, 246, 36, 50], "loop": g(254, 276), "richting": "rechts"},
			{"id": "ruine", "naar": "ruine", "vlak": [0, 224, 34, 40], "loop": g(20, 264), "richting": "links"}],
		"grapjes": [
			{"id": "hooiwagen", "ding": "hooiwagen", "geluid": "ritsel", "zin": "Ik eet mijn bed op.",
				"doet": [{"schud": 2}, {"beeld": "hooiwagen#1", "ms": 600}, {"schud": 1}, {"beeld": "hooiwagen#2", "ms": 260}, {"beeld": "hooiwagen#3", "ms": 260}, {"beeld": "hooiwagen#2", "ms": 260}, {"beeld": "hooiwagen#3", "ms": 260}, {"beeld": "hooiwagen#2", "ms": 260}, {"beeld": "hooiwagen#1", "ms": 300}, {"beeld": "hooiwagen#0", "ms": 100}],
				"derde_zin": "Zit mijn haar goed?",
				"derde": [{"schud": 3}, {"beeld": "hooiwagen#1", "ms": 250}, {"geluid": "ia"}, {"deeltjes": "stof"}, {"beeld": "hooiwagen#4", "ms": 1200}, {"beeld": "hooiwagen#5", "ms": 500}, {"beeld": "hooiwagen#4", "ms": 700}, {"beeld": "hooiwagen#1", "ms": 250}, {"beeld": "hooiwagen#0", "ms": 100}]},
			{"id": "molentje", "ding": "molentje", "geluid": "piep",
				"doet": [{"beeld": "molenslak#1", "ms": 400}, {"beeld": "molenslak#2", "ms": 130}, {"beeld": "molenslak#1", "ms": 130}, {"beeld": "molenslak#2", "ms": 130}, {"beeld": "molenslak#1", "ms": 130}, {"schuif": [6, 3], "ms": 900}, {"beeld": "molenslak#2", "ms": 300}, {"schuif": [-6, -3], "ms": 900}, {"beeld": "molenslak#0", "ms": 100}],
				"derde_zin": "Ik ga even vliegen!",
				"derde": [{"beeld": "molenslak#1", "ms": 300}, {"geluid": "zoem"}, {"beeld": "molenslak#3", "ms": 110}, {"beeld": "molenslak#4", "ms": 100}, {"beeld": "molenslak#5", "ms": 90}, {"beeld": "molenslak#6", "ms": 80}, {"beeld": "molenslak#3", "ms": 70}, {"schuif": [4, -20], "ms": 350}, {"beeld": "molenslak#5", "ms": 60}, {"schuif": [10, -26], "ms": 350}, {"beeld": "molenslak#4", "ms": 60}, {"schuif": [6, -16], "ms": 300}, {"beeld": "molenslak#6", "ms": 60}, {"schuif": [-8, 2], "ms": 350}, {"beeld": "molenslak#3", "ms": 60}, {"schuif": [-12, 60], "ms": 900}, {"deeltjes": "stof"}, {"beeld": "molenslak#1", "ms": 500}, {"beeld": "molenslak#0", "ms": 100}]},
			{"id": "muisdeur", "ding": "muisdeur", "geluid": "klop", "zin": "Er zit meel in mijn neus.",
				"doet": [{"beeld": "muisdeur#1", "ms": 500}, {"beeld": "muisdeur#2", "ms": 700}, {"beeld": "muisdeur#3", "ms": 600}, {"geluid": "nies"}, {"beeld": "muisdeur#4", "ms": 450}, {"deeltjes": "stof"}, {"beeld": "muisdeur#5", "ms": 1100}, {"beeld": "muisdeur#1", "ms": 250}, {"beeld": "muisdeur#0", "ms": 100}]},
			{"id": "windhaan", "ding": "windhaan", "vlak": [62, 28, 36, 36], "geluid": "piep",
				"doet": [{"beeld": "windhaan#1", "ms": 90}, {"beeld": "windhaan#2", "ms": 90}, {"beeld": "windhaan#3", "ms": 90}, {"beeld": "windhaan#0", "ms": 90}, {"beeld": "windhaan#1", "ms": 80}, {"beeld": "windhaan#2", "ms": 80}, {"beeld": "windhaan#3", "ms": 80}, {"beeld": "windhaan#0", "ms": 250}, {"deeltjes": "ster"}, {"beeld": "windhaan#4", "ms": 700}, {"geluid": "kukeleku"}, {"beeld": "windhaan#5", "ms": 900}, {"beeld": "windhaan#4", "ms": 350}, {"beeld": "windhaan#0", "ms": 100}]},
			{"id": "molshoop", "ding": "molshoop", "geluid": "graaf", "zin": "Zijn we er al?",
				"doet": [{"beeld": "molshoop#1", "ms": 180}, {"beeld": "molshoop#0", "ms": 180}, {"beeld": "molshoop#1", "ms": 180}, {"deeltjes": "kruimel"}, {"beeld": "molshoop#2", "ms": 450}, {"beeld": "molshoop#3", "ms": 700}, {"beeld": "molshoop#4", "ms": 700}, {"beeld": "molshoop#3", "ms": 500}, {"beeld": "molshoop#2", "ms": 200}, {"beeld": "molshoop#1", "ms": 160}, {"beeld": "molshoop#0", "ms": 100}],
				"derde_zin": "Bonk! Wie zet daar nou een steen?",
				"derde": [{"beeld": "molshoop#1", "ms": 220}, {"geluid": "bonk"}, {"schud": 2}, {"deeltjes": "ster"}, {"beeld": "molshoop#2", "ms": 500}, {"beeld": "molshoop#4", "ms": 700}, {"beeld": "molshoop#3", "ms": 1500}, {"beeld": "molshoop#2", "ms": 200}, {"beeld": "molshoop#1", "ms": 160}, {"beeld": "molshoop#0", "ms": 100}]},
			{"id": "was", "ding": "was", "geluid": "ritsel", "zin": "Ik ben een sok. Echt waar.",
				"doet": [{"schud": 1}, {"beeld": "was#1", "ms": 700}, {"beeld": "was#2", "ms": 160}, {"beeld": "was#3", "ms": 160}, {"beeld": "was#2", "ms": 160}, {"beeld": "was#3", "ms": 160}, {"beeld": "was#2", "ms": 160}, {"beeld": "was#1", "ms": 800}, {"beeld": "was#0", "ms": 100}]},
			{"id": "wolkje", "ding": "wolkje", "geluid": "plop",
				"doet": [{"beeld": "schaapwolk#1", "ms": 500}, {"hop": 4}, {"beeld": "schaapwolk#2", "ms": 400}, {"geluid": "bee"}, {"beeld": "schaapwolk#4", "ms": 700}, {"beeld": "schaapwolk#3", "ms": 120}, {"schuif": [-10, 0], "ms": 260}, {"beeld": "schaapwolk#2", "ms": 120}, {"schuif": [-10, 0], "ms": 260}, {"beeld": "schaapwolk#3", "ms": 120}, {"schuif": [10, 0], "ms": 300}, {"schuif": [10, 0], "ms": 300}, {"beeld": "schaapwolk#0", "ms": 100}]}],
		"verstop": [
			plekje("bij_wagen", 206, 248),
			plekje("achter_steen", 64, 300, "slaapsteen"),
			plekje("bij_zakken", 146, 246),
			plekje("achter_molshoop", 224, 310, "molshoop"),
			plekje("tussen_het_koren", 62, 338),
			plekje("onder_de_was", 17, 226)],
	}

func bouw() -> void:
	maat(270, 360, O)
	# --- ver weg
	lucht("dag", 118, {"zon": Vector2i(206, 32), "maan": Vector2i(206, 32)})
	verte("bergen/groen", 112, 30, {"nevel": 0.5, "zaad": 7, "schuif": 60})
	verte("heuvels/ver", 116, 30, {"nevel": 0.22, "zaad": 5, "schuif": 20})
	verte("eigen/ruine", 108, 20, {"nevel": 0.22})
	verte("heuvels/velden", 124, 24, {"zaad": 9, "nevel": 0.12, "schuif": 150})
	verte("eigen/dal", 178, 58, {"nevel": 0.10, "zaad": 3})
	verte("eigen/dorp", 135, 30, {"nevel": 0.04})
	# --- de heuvel
	grond("gras", 166, {"golf": 3.0})
	var hoog := g(66, 170)
	verhoog(ovaal(hoog[0], hoog[1], 38, 40), 24, 30.0)
	var rug := g(268, 172)
	verhoog(ovaal(rug[0], rug[1], 26, 30), 12, 22.0)
	vlak(veelhoek(rij([[208, 186], [290, 170], [290, 262], [206, 244], [196, 218]])).ruw(2.0), "hooi/stoppel", {"rand": "gras/wei", "randbreed": 3.0, "rafel": 0.5})
	vlak(veelhoek(rij([[214, 344], [286, 304], [290, 390], [214, 390]])).ruw(1.0), "eigen/lavendel", {"rand": "gras/bos", "randbreed": 1.5, "rafel": 0.3})
	vlak(veelhoek(rij([[-20, 168], [30, 142], [60, 152], [40, 186], [-20, 224]])).ruw(1.5), "eigen/klaproos", {"rand": "gras/bos", "randbreed": 1.5, "rafel": 0.3})
	pad(rij([[114, 246], [140, 262], [176, 270], [220, 272], [290, 280]]), 11)
	pad(rij([[150, 264], [176, 244], [188, 220], [186, 198], [198, 172], [206, 160]]), 9)
	pad(rij([[132, 258], [104, 270], [60, 266], [20, 262], [-20, 250]]), 9)
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 130, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein", "boterbloem"], overal(), 22, {"op": ["gras"], "groep": 4})
	strooi(["klaproos", "korenbloem"], veelhoek(rij([[-10, 180], [60, 160], [60, 200], [-10, 250]])), 10, {"op": ["gras"], "groep": 3})
	strooi(["kiezel", "kiezels"], overal(), 16, {"op": ["aarde"]})
	# --- de grote dingen
	var m := g(80, 222)
	zet("molen", m[0], m[1], {"los": true})
	ding("wieken", "wieken", m[0] + 16, m[1], 8, {"als": "wieken_draait", "y": 72, "d": 8, "ms": 150, "schaduw": false, "blok": false})
	beeldje("wieken_stil", "wieken", {"stand": 81.0})
	var w := g(234, 222)
	ding("hooiwagen", "hooiwagen", w[0], w[1], 6, {"p": {"draai": 3}, "lus": false})
	var s := g(34, 310)
	ding("slaapsteen", "slaapsteen", s[0], s[1], 1)
	var q := g(84, 266)
	ding("modder", "modder", q[0], q[1], 1, {"als": "modder_leeg", "ver": true})
	for wie in ["knol", "dommel", "bol"]: beeldje("modder_" + wie, "modder", {"wie": wie})
	# --- wie hier woont
	q = g(136, 232)
	ding("meelzakken", "meelzakken", q[0], q[1])                       # graan, geen meel: Komma zegt het bij een tik
	ding("muisdeur", "muisdeur", m[0], m[1] + 16, 6, {"p": {"draai": 3}, "lus": false, "blok": false})
	ding("was", "waslijntje", m[0], m[1] + 20, 4, {"als": "was", "y": 24, "lus": false, "blok": false, "schaduw": false})
	ding("windhaan", "windhaan", m[0], m[1], 6, {"y": 83, "d": 0.5, "lus": false})
	q = g(156, 212)
	ding("molentje", "molenslak", q[0], q[1], 7, {"lus": false})
	q = g(238, 326)
	ding("molshoop", "molshoop", q[0], q[1], 5, {"lus": false})
	# --- planten aan de randen
	for l in [[262, 312, 2], [268, 334, 5]]:
		q = g(l[0], l[1])
		zet("lavendel", q[0], q[1], {"p": {"zaad": l[2]}, "blok": false})
	# --- in de lucht
	q = g(232, 86)
	ding("wolkje", "schaapwolk", q[0], q[1], 5, {"ver": true, "lus": false})
	_drijf("wolk_groot", 30, false, 2, 164, 420, 96)
	_drijf("wolk_klein", 58, true, 2, 151, 700, 122)
	q = g(258, 306)
	ding("vlinder", "vlinder", q[0], q[1], 4, {"y": 10, "ms": 150, "d": 20})
	q = g(20, 200)
	ding("vlinder_blauw", "vlinder", q[0], q[1], 4, {"p": {"soort": 1}, "als": "vlinder_blauw", "y": 8, "ms": 190, "d": 20})
	# --- helemaal vooraan
	vooraan("halmen_voor", -4, 359, {"zaad": 3})
	vooraan("gras_voor", 214, 366, {"zaad": 6, "breed": 24, "bloem": Palet.LILA[2]})
	# --- 's avonds
	lichtje(m[0] + 18, m[1], 14, 46)
	lichtje(m[0] + 24, m[1] + 2, 0, 44)

## Een wolk die van links naar rechts door de lucht trekt; `begin` = het beeldje waarmee hij start.
func _drijf(naam: String, py: int, klein: bool, stap: int, n: int, ms: int, begin: int) -> void:
	var q := g(135, py)
	ding(naam, "drijfwolk", q[0], q[1], n, {"als": naam, "p": {"klein": klein, "stap": stap}, "ver": true, "ms": ms})
	var d: Dictionary = dingen.back()
	d["beeld"] = d["beeld"].slice(begin) + d["beeld"].slice(0, begin)
	d["plaat"] = d["beeld"][0]
