# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De molen slaapt: de akkers als een lappendeken om, een bontmuts met oorflappen op zijn kap, en zijn wieken hangen er als twee armen overheen.
## Twee standen, met het LICHT: 's nachts (avond.png) is hij ingestopt; overdag (achter.png) is hij wakker, liggen de akkers er weer onder een dun laagje
## sneeuw en droogt de muts aan een wiek. Het is altijd winter (jaargetijden.gd). Wat maar in een van de twee bestaat heeft een `als` (zon_op).
## Punten op de grond staan hier als pixels van het beeld: g(px, py).
##
## Het kleintje loopt langs de voorrand: hoop, bij_das, bij_plas, bij_steen. Wie kijkt staat daarachter: kijk en kijk_maatje.
const O := Vector2i(135, 110)
const M := Vector2(102, 214)                       ## het midden van de molen
const NACHT := ["niet", "zon_op"]
const Sporen := preload("res://erbij4/_sporen.gd")

static func g(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundf((s + d)) / 2.0, roundf((s - d)) / 2.0]

static func rij(punten: Array) -> Array: return punten.map(func(q): return g(q[0], q[1]))
static func sta(px: float, py: float, kant: int) -> Array: return g(px, py) + [kant]
static func plekje(naam: String, px: float, py: float, achter := "", y := 0) -> Dictionary:
	var q := g(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": y, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "De molen", "gebied": "heuvels", "geluid": "molen_snurkt", "avond": true,
		"vloer": rij([[52, 262], [128, 254], [160, 244], [206, 244], [240, 256], [268, 282], [268, 346], [150, 350], [60, 344], [50, 318]]),
		"staan": {"speler": sta(104, 288, 0), "maatje": sta(158, 300, 1), "gast": sta(192, 262, 1), "hoop": sta(228, 270, 1), "bij_das": sta(202, 318, 1), "bij_plas": sta(146, 322, 1), "bij_steen": sta(76, 310, 1),
			"kijk": sta(150, 276, 0), "kijk_maatje": sta(106, 268, 0)},
		"eigen_zit": ["hoop", "bij_das", "bij_plas", "bij_steen", "kijk", "kijk_maatje"],
		"uitgangen": [{"id": "veld", "naar": "sporenveld", "vlak": [226, 300, 44, 50], "loop": g(248, 326), "richting": "rechts"}],
		"grapjes": [
			{"id": "molen", "ding": "molen", "vlak": [76, 96, 46, 44], "geluid": "snurk", "zin": "Zzz. Ik maal niet. Ik droom van meel.",
				"doet": [{"beeld": "linkerarm#1", "ms": 600}, {"beeld": "linkerarm#0", "ms": 600}, {"schud": 1}, {"beeld": "linkerarm#1", "ms": 700}, {"beeld": "linkerarm#0", "ms": 100}],
				"derde_zin": "Mm. Wie kriebelt daar? Nog vijf nachtjes.",
				"derde": [{"beeld": "linkerarm#2", "ms": 400}, {"geluid": "ritsel"}, {"beeld": "linkerarm#3", "ms": 180}, {"beeld": "linkerarm#2", "ms": 180}, {"beeld": "linkerarm#3", "ms": 180}, {"beeld": "linkerarm#2", "ms": 180}, {"beeld": "linkerarm#3", "ms": 180}, {"beeld": "linkerarm#2", "ms": 700}, {"beeld": "linkerarm#0", "ms": 100}]},
			{"id": "muts", "ding": "muts", "vlak": [20, 10, 164, 90], "geluid": "boing", "zin": "Ik ben een slaapmuts voor een molen. Maat: tien paraplu's.",
				"doet": [{"beeld": "muts#1", "ms": 320}, {"beeld": "muts#0", "ms": 220}, {"hop": 2}, {"beeld": "muts#1", "ms": 220}, {"beeld": "muts#0", "ms": 100}],
				"derde_zin": "Plof. Nu ziet hij niets. Dat hoort zo.",
				"derde": [{"beeld": "muts#1", "ms": 300}, {"beeld": "muts#2", "ms": 120}, {"geluid": "plof"}, {"beeld": "muts#3", "ms": 160}, {"beeld": "muts#2", "ms": 160}, {"beeld": "muts#3", "ms": 1700}, {"beeld": "muts#1", "ms": 260}, {"beeld": "muts#0", "ms": 100}]},
			{"id": "deken", "ding": "deken", "vlak": [0, 186, 82, 66], "geluid": "ritsel", "zin": "Overdag ben ik een akker. Vannacht ben ik een deken.",
				"doet": [{"beeld": "deken#1", "ms": 300}, {"beeld": "deken#0", "ms": 160}, {"beeld": "deken#1", "ms": 500}, {"beeld": "deken#0", "ms": 100}],
				"derde_zin": "Sst! Onder mij is het warm. Het is hier vol.",
				"derde": [{"beeld": "deken#1", "ms": 260}, {"beeld": "deken#2", "ms": 700}, {"geluid": "plop"}, {"beeld": "deken#3", "ms": 900}, {"beeld": "deken#4", "ms": 160}, {"beeld": "deken#3", "ms": 900}, {"beeld": "deken#2", "ms": 260}, {"beeld": "deken#1", "ms": 200}, {"beeld": "deken#0", "ms": 100}]},
			{"id": "wieken", "ding": "wieken", "vlak": [160, 50, 48, 94], "geluid": "krak", "zin": "Wij hangen. Net twee armen. Zwaai eens terug.",
				"doet": [{"beeld": "rechterarm#1", "ms": 400}, {"beeld": "rechterarm#0", "ms": 300}, {"beeld": "rechterarm#1", "ms": 400}, {"beeld": "rechterarm#0", "ms": 100}],
				"derde_zin": "Dag! Morgen draaien wij weer. Als er een morgen is.",
				"derde": [{"beeld": "rechterarm#2", "ms": 300}, {"beeld": "rechterarm#3", "ms": 240}, {"beeld": "rechterarm#2", "ms": 240}, {"beeld": "rechterarm#3", "ms": 240}, {"beeld": "rechterarm#2", "ms": 240}, {"beeld": "rechterarm#3", "ms": 500}, {"beeld": "rechterarm#2", "ms": 240}, {"beeld": "rechterarm#0", "ms": 100}]},
			{"id": "deur", "ding": "deur", "vlak": [118, 184, 40, 56], "geluid": "snurk", "zin": "Zzz. Meel. Hatsjie. Zzz.",
				"doet": [{"beeld": "deur#1", "ms": 240}, {"geluid": "nies"}, {"beeld": "deur#2", "ms": 160}, {"deeltjes": "stof"}, {"beeld": "deur#3", "ms": 500}, {"beeld": "deur#4", "ms": 400}, {"beeld": "deur#0", "ms": 100}]},
			{"id": "hooiwagen", "ding": "hooiwagen", "geluid": "ritsel", "zin": "Ik eet mijn bed op. In mijn slaap.",
				"doet": [{"schud": 1}, {"beeld": "hooiwagen#1", "ms": 700}, {"beeld": "hooiwagen#2", "ms": 380}, {"beeld": "hooiwagen#3", "ms": 380}, {"beeld": "hooiwagen#2", "ms": 380}, {"beeld": "hooiwagen#3", "ms": 380}, {"beeld": "hooiwagen#2", "ms": 380}, {"beeld": "hooiwagen#1", "ms": 400}, {"beeld": "hooiwagen#0", "ms": 100}]},
			{"id": "molshoop", "ding": "molshoop", "geluid": "klop", "zin": "Niemand thuis.",
				"doet": [{"beeld": "molshoop#1", "ms": 400}, {"beeld": "molshoop#2", "ms": 1100}, {"beeld": "molshoop#1", "ms": 200}, {"beeld": "molshoop#0", "ms": 100}],
				"derde_zin": "Zijn thee staat hier al drie dagen.",
				"derde": [{"beeld": "molshoop#1", "ms": 300}, {"beeld": "molshoop#2", "ms": 300}, {"geluid": "glas"}, {"beeld": "molshoop#3", "ms": 1900}, {"beeld": "molshoop#2", "ms": 200}, {"beeld": "molshoop#0", "ms": 100}]},
			{"id": "wieken_dag", "ding": "wieken_dag", "vlak": [96, 14, 100, 130], "geluid": "zwiep", "zin": "Rond, rond, rond. Wij zijn weer wakker!",
				"doet": [{"hop": 2}, {"deeltjes": "sneeuw"}],
				"derde_zin": "De muts draait mee. Zo droogt hij snel.", "derde": [{"hop": 3}, {"deeltjes": "sneeuw"}, {"hop": 2}]}],
		"verstop": [
			plekje("achter_steen", 58, 270, "slaapsteen"),
			plekje("bij_wagen", 214, 246),
			plekje("achter_molshoop", 212, 262, "molshoop"),
			plekje("bij_zakken", 176, 246),
			plekje("bij_deur", 136, 252),
			plekje("onder_deken", 84, 258)],
	}

func bouw() -> void:
	if Jaar.nu == "": Jaar.zet("winter", "res://plekken/molen_deken")
	maat(270, 360, O)
	var n := avond
	_ver_weg(n)
	# --- de grond
	grond("eigen/sneeuw", 164, {"golf": 3.0})
	var rug := g(262, 176)
	verhoog(ovaal(rug[0], rug[1], 34, 30), 12, 26.0)
	var rug2 := g(20, 186)
	verhoog(ovaal(rug2[0], rug2[1], 30, 34), 14, 26.0)
	vlak(veelhoek(rij([[-30, 150], [300, 150], [300, 246], [244, 246], [196, 226], [150, 232], [100, 240], [40, 256], [-30, 262]])).ruw(1.5), "eigen/afdruk" if n else "eigen/akkers")
	pad(rij([[300, 330], [246, 326], [206, 318], [150, 322], [96, 334], [58, 322]]), 15, "eigen/pad", {"rafel": 0.35})
	pad(rij([[176, 316], [168, 288], [150, 262], [138, 240]]), 10, "eigen/pad", {"rafel": 0.35})
	# --- de molen
	var m := g(M.x, M.y)
	zet("molen", m[0], m[1], {"los": false, "p": {"nacht": n}})
	if n:
		zet("sleep", m[0], m[1], {"los": false, "d": -4, "blok": false})
		zet("mantel", m[0], m[1], {"los": false, "d": 6, "schaduw": false, "blok": false})
	else: zet("luchtdeken", m[0], m[1], {"los": false, "d": 6, "schaduw": false, "blok": false})
	if n: na_grond(_molspoor)
	# --- 's nachts
	ding("deken", "haas", g(29, 226)[0], g(29, 226)[1], 5, {"als": "deken", "lus": false, "schaduw": false, "blok": false})
	_als("deken", NACHT)
	for w in [["molen", "links", "linkerarm", 38], ["wieken", "rechts", "rechterarm", 36]]:      # de linkerarm hoort bij de molen: die krabt aan de muts
		ding(w[0], "arm", m[0] + 17, m[1], 4, {"als": w[2], "y": NAAF, "d": w[3], "ms": 1400, "p": {"kant": w[1]}, "lus": true, "schaduw": false, "blok": false})
		dingen[-1]["beeld"] = [w[2] + "#0", w[2] + "#1"]
		_als(w[0], NACHT)
	ding("muts", "muts", m[0], m[1], 4, {"d": 34, "lus": false, "schaduw": false, "blok": false})
	_als("muts", NACHT)
	ding("deur", "meelwolk", g(134, 214)[0], g(134, 214)[1], 6, {"als": "deur", "d": 6, "ms": 480, "schaduw": false, "blok": false})
	_als("deur", NACHT)
	# --- overdag
	ding("wieken_dag", "wieken", m[0] + 17, m[1], 8, {"y": NAAF, "d": 8, "ms": 150, "schaduw": false, "blok": false})
	_als("wieken_dag", "zon_op")
	_muts_dag(m)
	# --- links voor: de slaapsteen
	var q := g(34, 296)
	ding("slaapsteen", "slaapsteen", q[0], q[1], 1)
	q = g(70, 302)
	ding("hoopje", "hoopje", q[0], q[1], 4, {"lus": false, "ms": 140, "blok": false})
	_als("hoopje", "klein_weg")
	# --- midden: het ijs en de das
	q = g(112, 322)
	ding("modder", "ijs", q[0], q[1], 2, {"ver": true, "ms": 900, "p": {"b": 50, "h": 22, "mx": 0.36, "diep": true}, "schaduw": false, "blok": false})
	q = g(192, 308)
	ding("das", "das", q[0], q[1], 1, {"ver": true, "schaduw": false, "blok": false, "p": {"baan": [[-22, -30], [-10, -22], [6, -16], [2, -4], [-10, 6], [-6, 18], [10, 28], [24, 32]], "breed": 7.0}})
	# --- rechts: de hooiwagen, de zakken en de hoop
	q = g(224, 212)
	ding("hooiwagen", "hooiwagen", q[0], q[1], 4, {"lus": false})
	ding("wagendeken", "punt", q[0], q[1], 1, {"d": 1, "schaduw": false, "blok": false})
	_als("wagendeken", NACHT)
	q = g(170, 232)
	ding("zakken", "zakken", q[0], q[1], 1)
	q = g(236, 282)
	ding("molshoop", "molshoop", q[0], q[1], 3, {"lus": false, "d": -20, "blok": false})
	beeldje("molshoop#3", "molshoop", {"beeld": 2, "thee": true})
	ding("molspoor", "leeg", 0, 0, 1, {"ver": true, "schaduw": false, "blok": false})
	dingen[-1]["vlak"] = [206, 286, 60, 40]
	_als("molspoor", NACHT)
	na_grond(_sporen)
	q = g(176, 246)
	ding("vuurvlieg", "vlieg", q[0], q[1], 6, {"ms": 170, "d": 30, "schaduw": false, "blok": false})
	dingen[-1]["lampje"] = 26
	_als("vuurvlieg", ["en", ["lot", "vos", "molen_deken"], ["niet", "brom_in_bed"]])
	# --- de lantaarn vooraan, en het licht
	var w2 := g(258, 280)
	zet("lantaarn", w2[0], w2[1], {"los": true, "blok": false, "p": {"aan": n}})
	q = g(170, 352)
	zet("lantaarn", q[0], q[1], {"los": true, "blok": false, "p": {"aan": n}})
	vooraan("sneeuwrand", -6, 360, {"b": 66})
	_licht(m, q)

const NAAF := 72

func _als(id_: String, wat) -> void:
	for d in dingen: if d.id == id_: d["als"] = wat

## Licht: de kier van de deur, de lantaarn vooraan, en de maan op de deken (koel licht, zodat de kleuren blijven).
func _licht(m: Array, lamp: Array) -> void:
	tint = Vector3(0.92, 0.94, 0.90)                       # niet hoger: wit plus het beetje paars moet onder de 255 blijven
	lichtje(m[0] + 22, m[1] - 2, 6, 66)
	lichtje(lamp[0], lamp[1], 6, 62)
	var nap := g(246, 274)
	lichtje(nap[0], nap[1], 6, 46)
	var maan := Color("#DDE8FF")
	lichtje(m[0] + 8, m[1] + 6, 40, 96, maan)
	lichtje(m[0], m[1] + 6, 82, 70, maan)
	var q := g(34, 236)
	lichtje(q[0], q[1], 0, 72, maan)
	q = g(226, 196)
	lichtje(q[0], q[1], 0, 54, maan)

func _ver_weg(n: bool) -> void:
	if n:
		lucht("nacht", 126, {"avond": [Color("#5560A8"), Color("#606CB4"), Color("#7280C2"), Color("#8A98CF"), Color("#A7B2DC"), Color("#C4CAE8")]})
		_maan(Vector2i(240, 34))
	else: lucht("ochtend", 126, {"zon": Vector2i(236, 40), "wolken": 3, "zaad": 6})
	verte("bergen", 118, 30, {"nevel": 0.45, "zaad": 7, "schuif": 60, "nevelkleur": Color("#C4CAE8") if n else Color("#F6E4E0")})
	verte("heuvels/ver", 124, 26, {"nevel": 0.3, "zaad": 5, "schuif": 20, "nevelkleur": Color("#C4CAE8") if n else Color("#F6E4E0")})
	verte("eigen/dal_nacht" if n else "eigen/dal_dag", 178, 58, {"zaad": 3})
	verte("eigen/dorp_nacht" if n else "eigen/dorp_dag", 135, 30)

func _maan(p: Vector2i) -> void:
	for y in range(-26, 27): for x in range(-26, 27):
		var d := sqrt(x * x + y * y)
		if d < 13.5: punt(p.x + x, p.y + y, Color("#EFE0C4") if Vector2(x + 4, y - 3).length() < 3.2 or Vector2(x - 5, y + 4).length() < 2.4 or Vector2(x - 3, y - 7).length() < 1.8 else Color("#FFF3CF"))
		elif d < 24 and (d < 19 or (x + y) % 2 == 0): punt(p.x + x, p.y + y, Color("#B9C3EA"), 0.45)
	for q in [[14, 18], [30, 52], [52, 12], [70, 34], [22, 88], [156, 20], [262, 78], [214, 88], [44, 70], [196, 104]]: punt(q[0], q[1], Color("#FFF3CF"))

## De muts hangt altijd recht omlaag, ook als de wiek draait: 32 plekken in de rondte, een plaat.
func _muts_dag(m: Array) -> void:
	var plek_ := func(i: int) -> Vector2:                      # [z, y] van de punt van de wiek
		var h := deg_to_rad(8.0 + 11.25 * i)
		return Vector2(-cos(h), sin(h)) * 27.0
	var eerst: Vector2 = plek_.call(0)
	ding("muts_dag", "muts_nat", m[0] + 19, m[1] + eerst.x, 1, {"y": NAAF + eerst.y, "d": 10 - eerst.x, "schaduw": false, "blok": false})
	_als("muts_dag", "zon_op")
	var namen := ["muts_nat#0"]
	for i in range(1, 32):
		var a: Vector2 = plek_.call(i) - eerst
		verschoven("muts_draait#%d" % i, "muts_nat#0", Vector2i(roundi(-2.0 * a.x), roundi(a.x - 2.0 * a.y)))
		namen.append("muts_draait#%d" % i)
	dingen[-1].merge({"beeld": namen, "ms": 150, "lus": true}, true)

func _molspoor() -> void: _druk([["mol", [[268, 332], [252, 318], [240, 304], [234, 292]]]])

func _druk(lijnen: Array) -> void:
	var pl: Art.Plaat = Sporen.plaat(self, _naar_image(), lijnen, 1.1)
	for y in pl.img.get_height(): for x in pl.img.get_width():
		var c := pl.img.get_pixel(x, y)
		if c.a > 0.5: punt(o.x + pl.dx + x, o.y + pl.dy + y, c)

## De grote poten naar de zakken: alleen als Vos hier ligt.
func _sporen() -> void:
	if avond: return
	platen["sporen"] = Sporen.plaat(self, _naar_image(), [["beer", [[266, 340], [232, 330], [206, 300], [190, 274], [180, 254]]]], 0.8)
	dingen.append({"id": "sporen", "plaat": "sporen", "x": 0, "z": 0, "y": 0, "d": 0, "ver": true, "beeld": ["sporen"], "ms": 0, "lus": false, "vlak": [178, 254, 60, 60],
		"als": ["en", ["lot", "vos", "molen_deken"], ["niet", "brom_in_bed"], NACHT]})
