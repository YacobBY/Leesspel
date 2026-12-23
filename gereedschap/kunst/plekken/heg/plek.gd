# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De reuzenheg: de ochtend na de storm, in een natte wei waar nooit iemand komt. Een heg zo groot als een huis en zo recht als een brood, en alles
## wat vannacht wegwoei hangt erin. In een holte staat je eigen bed. (Eronder zit de wagon: zelfde maat, zelfde stand, zie modellen.gd.)

const Mijn := preload("res://plekken/heg/modellen.gd")
const W := [61, 58]                  ## het midden, precies dat van plekken/wagon

func gegevens() -> Dictionary:
	return {
		"naam": "De reuzenheg", "gebied": "dorp", "geluid": "wind", "avond": true,
		"vloer": [[27, 91], [38, 80], [55, 81], [87, 79], [109, 79], [111, 65], [118, 54], [154, 90], [144, 112], [109, 147], [90, 154]],
		"staan": {"speler": [92, 96, 0], "maatje": [112, 92, 3], "gast": [65, 107, 0], "bed": [W[0] - 16, W[1] + 7, 0, 15, 24], "kussen": [W[0] - 29, W[1] + 6, 0, 17, 22], "hoed": [W[0] + 25, W[1] - 1, 3, 53]},
		"eigen_zit": ["bed", "kussen", "hoed"],
		"uitgangen": [{"id": "markt", "naar": "markt_tafel", "vlak": [224, 256, 46, 62], "loop": [127, 69], "richting": "rechts"},
			{"id": "tent", "naar": "tent", "vlak": [0, 206, 46, 54], "loop": [42, 98], "richting": "links"}],
		"grapjes": [
			{"id": "bed", "ding": "bed", "geluid": "boing", "zin": "Boing! Ik vloog. Uit het ronde raam!",
				"doet": [{"beeld": "bed#1", "ms": 120}, {"beeld": "bed#2", "ms": 180}, {"beeld": "bed#1", "ms": 140}, {"geluid": "boing"}, {"beeld": "bed#2", "ms": 180}, {"beeld": "bed#1", "ms": 120}, {"beeld": "bed#0", "ms": 100}],
				"derde_zin": "Dag! Ik ben mouw zes. Ik vloog mee.",
				"derde": [{"beeld": "bed#1", "ms": 160}, {"geluid": "zwiep"}, {"beeld": "bed#3", "ms": 340}, {"beeld": "bed#4", "ms": 260}, {"beeld": "bed#3", "ms": 260}, {"beeld": "bed#4", "ms": 260}, {"beeld": "bed#3", "ms": 900}, {"beeld": "bed#0", "ms": 100}]},
			{"id": "pijpje", "ding": "pijpje", "geluid": "tjilp", "zin": "Dit pijpje rookt nooit. Daarom wonen wij hier.",
				"doet": [{"beeld": "pijpje#1", "ms": 500}, {"beeld": "pijpje#2", "ms": 220}, {"beeld": "pijpje#1", "ms": 200}, {"beeld": "pijpje#2", "ms": 240}, {"beeld": "pijpje#1", "ms": 1200}, {"beeld": "pijpje#0", "ms": 100}],
				"derde_zin": "Piep! Wie tikt daar op ons dak?",
				"derde": [{"beeld": "pijpje#3", "ms": 500}, {"geluid": "piep"}, {"beeld": "pijpje#4", "ms": 260}, {"beeld": "pijpje#3", "ms": 180}, {"beeld": "pijpje#4", "ms": 260}, {"beeld": "pijpje#3", "ms": 1200}, {"beeld": "pijpje#0", "ms": 100}]},
			{"id": "gordijn", "ding": "gordijn", "geluid": "zwiep", "zin": "Sst! Ik ben geen blad. Ik ben een gordijn.",
				"doet": [{"beeld": "gordijn#2", "ms": 600}, {"geluid": "vleugels"}, {"beeld": "gordijn#3", "ms": 300}, {"beeld": "gordijn#4", "ms": 200}, {"beeld": "gordijn#3", "ms": 1300}, {"beeld": "gordijn#2", "ms": 200}, {"beeld": "gordijn#0", "ms": 100}],
				"derde_zin": "Een heg met een gordijn. Deftig, hè?",
				"derde": [{"beeld": "gordijn#2", "ms": 200}, {"beeld": "gordijn#3", "ms": 400}, {"beeld": "gordijn#5", "ms": 260}, {"beeld": "gordijn#6", "ms": 900}, {"beeld": "gordijn#5", "ms": 200}, {"beeld": "gordijn#3", "ms": 900}, {"beeld": "gordijn#0", "ms": 100}]},
			{"id": "hoeden", "ding": "hoeden", "geluid": "vleugels", "zin": "Staat deze heg mij goed?",
				"doet": [{"beeld": "hoeden#1", "ms": 700}, {"beeld": "hoeden#2", "ms": 700}, {"beeld": "hoeden#1", "ms": 900}, {"geluid": "plop"}, {"beeld": "hoeden#0", "ms": 100}],
				"derde_zin": "Zes hoeden, één kop. Ik ruil elk uur.",
				"derde": [{"beeld": "hoeden#1", "ms": 300}, {"geluid": "plop"}, {"beeld": "hoeden#3", "ms": 300}, {"geluid": "plop"}, {"beeld": "hoeden#4", "ms": 700}, {"schud": 1}, {"beeld": "hoeden#4", "ms": 1200}, {"beeld": "hoeden#0", "ms": 100}]},
			{"id": "was", "ding": "was", "geluid": "zwiep", "zin": "Ik hing bij Roest. Nu hang ik hier.",
				"doet": [{"beeld": "was#4", "ms": 500}, {"beeld": "was#5", "ms": 200}, {"beeld": "was#4", "ms": 200}, {"beeld": "was#5", "ms": 220}, {"beeld": "was#4", "ms": 1000}, {"beeld": "was#0", "ms": 100}],
				"derde_zin": "Mijn linker sok hangt nog bij Roest.",
				"derde": [{"beeld": "was#4", "ms": 400}, {"geluid": "zwiep"}, {"beeld": "was#6", "ms": 1700}, {"beeld": "was#4", "ms": 500}, {"beeld": "was#0", "ms": 100}]},
			{"id": "egel", "ding": "egel", "geluid": "blad", "zin": "Ik ben ook een heg.",
				"doet": [{"schud": 1}, {"beeld": "egel#1", "ms": 900}, {"beeld": "egel#2", "ms": 300}, {"beeld": "egel#1", "ms": 900}, {"deeltjes": "blad"}, {"beeld": "egel#0", "ms": 100}],
				"derde_zin": "Goed. Ik ben een egel. Niet verder zeggen.",
				"derde": [{"beeld": "egel#1", "ms": 400}, {"geluid": "plop"}, {"beeld": "egel#3", "ms": 500}, {"beeld": "egel#4", "ms": 200}, {"beeld": "egel#3", "ms": 200}, {"beeld": "egel#4", "ms": 200}, {"beeld": "egel#3", "ms": 1200}, {"deeltjes": "blad"}, {"beeld": "egel#0", "ms": 100}]}],
		"verstop": [
			{"id": "in_het_gras", "x": 107, "z": 73, "y": 0, "achter": ""},
			{"id": "bij_de_kuil", "x": 80, "z": 118, "y": 0, "achter": ""},
			{"id": "onder_de_was", "x": 82, "z": 80, "y": 0, "achter": ""},
			{"id": "achter_de_paal", "x": 110, "z": 52, "y": 0, "achter": "paal"},
			{"id": "bij_het_wiel", "x": 92, "z": 79, "y": 0, "achter": ""},
			{"id": "onder_het_trapje", "x": 58, "z": 84, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	# deze plek is er alleen in de herfst: de plaat zelf is meteen herfst (zoals plekken/markt_tafel)
	if Jaar.nu == "": Jaar.zet("herfst", "res://plekken/heg")
	maat(270, 360, Vector2i(135, 96))
	_lucht()
	verte("heuvels/ver", 109, 15, {"nevel": 0.45, "zaad": 7})
	verte("heuvels", 114, 9, {"kleur": Color("#A9B898"), "nevel": 0.15, "zaad": 2, "schuif": 40})
	# --- de grond: een natte wei
	grond("gras/wei", 108, {"golf": 1.0, "kleur": Color("#A3B488")})
	_grond()
	verhoog(strook([[voxel(-30, 128).x, voxel(-30, 128).y], [voxel(300, 128).x, voxel(300, 128).y]], 5), 11, 9, {"top": "gras/wei"})
	# --- ver weg: het reuzenrad boven de dijk, de tunnel met het hart
	var v := voxel(18, 92)
	ding("rad", "rad", v.x, v.y, 16, {"ver": true, "ms": 460})
	v = voxel(226, 122)
	zet("tunnelver", v.x, v.y, {"ver": true, "p": {"nacht": avond}})
	for q in [[52, 113, true], [70, 112, true], [6, 122, false]]:
		v = voxel(q[0], q[1])
		zet("knotwilg", v.x, v.y, {"ver": true, "p": {"klein": q[2]}})
	# --- de heg
	zet("heghuis", W[0], W[1], {"los": false, "blok": [W[0] + Mijn.X0, W[1] + Mijn.Z0, W[0] + Mijn.X1 + 1, W[1] + Mijn.Z1 + 1]})
	zet("trapje", W[0] - 7, W[1] + Mijn.Z1 + 1, {"los": false, "d": 4})
	in_("pijpje", 5, {"lus": false})
	in_("grote_hoed", 1, {"als": "hoed_achter", "d": -8})
	in_("grote_hoed_voor", 1, {"als": "hoed_voor", "d": 6})
	in_("hoeden", 5, {"lus": false})
	in_("bed", 5, {"lus": false, "d": 6})
	in_("mouw", 4, {"ms": 210, "d": 24})
	in_("briefje", 1, {"d": 24})
	in_("was", 4, {"ms": 260, "d": 1})
	for k in 3: beeldje("was#%d" % (4 + k), "was", {"beeld": 4 + k})
	in_("gordijn", 2, {"ms": 700, "d": 1})
	for k in 5: beeldje("gordijn#%d" % (2 + k), "gordijn", {"beeld": 2 + k})
	in_("bord_kasteel", 1, {"als": "bord_kasteel", "d": 2})
	in_("bord_moeras", 1, {"als": "bord_moeras", "d": 2})
	in_("vlaggetjes", 4, {"ms": 240, "d": 20})
	in_("wiel", 1, {"d": 2, "schaduw": true})
	for k in Mijn.LOS: if k[0] == "hoedje": zet("hoedje", W[0] + k[1], W[1] + k[2], {"y": k[3], "p": k[4], "los": false, "blok": false, "schaduw": false, "d": 30})
	# --- ervoor
	ding("kuil", "kuil", 85, 133, 1, {"p": {"lepel": true}, "d": -7})
	ding("hoopje", "hoopje", 110, 128, 5, {"lus": false, "blok": [104, 122, 116, 134]})
	ding("egel", "egel", 140, 100, 5, {"lus": false, "blok": [131, 92, 149, 108]})
	ding("paal", "scheve_paal", 100, 42, 1, {"als": "paal_blad", "p": {"blad": true}})
	beeldje("paal", "scheve_paal", {})
	_schaduw_en_blok("paalvorm", 100, 42, {}, {})
	v = voxel(20, 40)
	ding("waai", "waai", v.x, v.y, 8, {"ms": 170, "d": 400, "blok": false, "schaduw": false})
	vooraan("gras_voor", 6, 372, {"zaad": 3, "breed": 26})
	vooraan("gras_voor", 262, 370, {"zaad": 8, "breed": 26})
	lichtje(W[0] - 19, W[1] + 6, 18, 52)
	lichtje(W[0] - 20, W[1] + 15, 38, 34)
	lichtje(W[0] + 16, W[1] + 15, 38, 34)
	for d in dingen:
		if d.id == "vlaggetjes":
			platen["vlaggen@avond"] = uitsnede(_plaat("vlaggen", {"nacht": true}), pixel(d.x, d.z, d.y))
			d["avond"] = "vlaggen@avond"
	beeldje("heg_rolt", "heg_rolt")
	beeldje("heg_sleep", "heg_sleep")

## Iets in de heg of eraan; waar het zit staat in modellen.gd (LOS), zodat de heg die wegrijdt precies dezelfde is.
const NAAM := {"grote_hoed": ["hoedrand", {"kant": 0}], "grote_hoed_voor": ["hoedrand", {"kant": 1}], "bord_kasteel": ["wegwijs", {"soort": "kasteel"}], "bord_moeras": ["wegwijs", {"soort": "moeras", "kant": "x"}], "vlaggetjes": ["vlaggen", {}]}
func in_(id_: String, n: int, opties := {}) -> void:
	var m: Array = NAAM.get(id_, [id_, {}])
	for d in Mijn.LOS:
		if d[0] != m[0] or (d[4] if d.size() > 4 else {}) != m[1]: continue
		ding(id_, m[0], W[0] + d[1], W[1] + d[2], n, {"y": d[3], "blok": false, "schaduw": false, "p": m[1]}.merged(opties, true))
		return
	push_error("heg: %s staat niet in LOS" % id_)

func _lucht() -> void:
	lucht("dag", 112, {"zon": Vector2i(222, 40), "maan": Vector2i(222, 36), "wolken": 0})
	# de bui trekt weg naar links: grijze banken met een lichte rand, rechts is het al open
	if not avond:
		var grijs := [Color("#E4E6E8"), Color("#CDD4DB"), Color("#B9C3CE"), Color("#A9B5C3")]
		for y in 84:
			for x in b:
				var rand := 178.0 - y * 0.9 + (Ruis.wolk(x * 0.6, y * 2.4, 34.0, 12) - 0.5) * 150.0
				var t := (rand - x) / 60.0
				if t < 0.0: continue
				var k: int = 0 if t < 0.10 else clampi(1 + int(t * 1.2 + (Ruis.wolk(x * 0.5, y * 3.0, 22.0, 15) - 0.5) * 2.4), 1, 3)
				if y > 62 + (Ruis.wolk(x * 0.7, 5.0, 26.0, 18) - 0.5) * 34.0: continue
				punt(x, y, grijs[k])

func _grond() -> void:
	pad([[24, 102], [48, 96], [80, 92], [118, 76], [136, 62]], 9, "gras/kort", {"kleur": Color("#B9C496"), "rafel": 0.6})
	for q in [[122, 114, 9, 4.5], [54, 112, 7, 3.4], [104, 64, 5, 3.0], [70, 146, 9, 4]]:
		vlak(ovaal(q[0], q[1], q[2], q[3]).ruw(1.6), "water", {"rand": "aarde/modder", "randbreed": 1.0})
	strooi(["spriet", "spriet_hoog", "pol", "graspluim"], overal(), 200, {"op": ["gras"], "zaad": 24})
	strooi(["blad_oranje", "blad_goud", "blad_rood", "blad_geel"], overal(), 90, {"groep": 3, "zaad": 25})
