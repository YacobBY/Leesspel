# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De gang: een slaapkamer onder de berg. Je bed staat op een mijnkar tegen een stootblok met een kussen ervoor. Je kijkt er dwars op. Schuin erachter een hoge,
## scheve spleet waar de nacht in staat. Links komen de rails uit een oude, donkere tunnel, met daarnaast een kersvers rond gat. Rechts een deurtje met een kier.
## Het is hier altijd schemer met lichtjes: die zitten in de plaat zelf, dus er is geen avondplaat en dieren houden hun volle kleur.
## Van dag en nacht verandert alleen wat je door de spleet ziet (uitzicht) en het licht op de vloer (baan).
const Wand := preload("res://plekken/kristalgang/wand.gd")
const Mijn := preload("res://plekken/kristalgang/modellen.gd")
const Licht := preload("res://texturen/licht.gd")

const KAR := [47, 74]                 ## het midden van de kar, op de rails
const BLOK := 74                      ## daar staat het stootblok (x)
const NUL := Vector2i(135, 96)        ## de pixel van voxel (0, 0, 0)

## Pixel naar [x, z] in voxels, zoals plek.json ze wil.
func _xz(px: float, py: float) -> Array:
	return [roundi((py - NUL.y + (px - NUL.x) / 2.0) / 2.0), roundi((py - NUL.y - (px - NUL.x) / 2.0) / 2.0)]
func _sta(px: float, py: float, kijkt := -1) -> Array: return _xz(px, py) + ([kijkt] if kijkt >= 0 else [])
func _leg(naam: String, px: float, py: float, achter := "") -> Dictionary:
	var q := _xz(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "De gang", "gebied": "diep", "binnen": true, "geluid": "grot", "avond": false, "eigen_zit": ["bed", "kussen"],
		"vloer": [[18, 222], [38, 211], [96, 192], [136, 172], [150, 164], [190, 163], [206, 172], [244, 194], [242, 262], [226, 290], [176, 344], [64, 344], [36, 316], [60, 296], [58, 272], [16, 252]].map(func(q): return _xz(q[0], q[1])),
		"staan": {"speler": _sta(84, 290, 0), "maatje": _sta(140, 298, 3), "gast": _sta(224, 244, 3), "gast2": _sta(160, 165, 3), "bij_opening": _sta(188, 208, 2),
			"bed": [KAR[0] - 3, KAR[1] + 1, 3, 15, 20], "kussen": [KAR[0] - 13, KAR[1] - 3, 0, 18, 14]},
		"uitgangen": [
			{"id": "buiten", "naar": "sporenveld", "vlak": [138, 72, 58, 88], "loop": _sta(166, 170), "richting": "achter"},
			{"id": "tunnel", "naar": "tunnel", "vlak": [0, 164, 46, 48], "loop": _sta(38, 226), "richting": "links"}],
		"grapjes": [
			{"id": "kar", "ding": "kar", "geluid": "piep", "zin": "Piep. Ik reed. Heel zacht. Het was nog avond.",
				"doet": [{"beeld": "kar#1", "ms": 500}, {"beeld": "kar#2", "ms": 300}, {"beeld": "kar#1", "ms": 160}, {"beeld": "kar#2", "ms": 300}, {"beeld": "kar#1", "ms": 1500}, {"beeld": "kar#0", "ms": 100}],
				"derde_zin": "Gaap. Ik rol nog een stukje. Zo.",
				"derde": [{"geluid": "gaap"}, {"beeld": "kar#3", "ms": 900}, {"beeld": "kar#1", "ms": 250}, {"geluid": "karretje"}, {"schuif": [4, 2], "ms": 700}, {"beeld": "kar#0", "ms": 1400}, {"schuif": [-4, -2], "ms": 900}]},
			{"id": "stootblok", "ding": "stootblok", "geluid": "plof", "zin": "Bots maar. Ik heb een kussen voor.",
				"doet": [{"beeld": "stootblok#1", "ms": 260}, {"beeld": "stootblok#2", "ms": 200}, {"beeld": "stootblok#0", "ms": 100}],
				"derde_zin": "Boing! Zacht, hè? Het kussen is van mij.",
				"derde": [{"beeld": "stootblok#1", "ms": 300}, {"geluid": "boing"}, {"beeld": "stootblok#2", "ms": 200}, {"beeld": "stootblok#1", "ms": 160}, {"beeld": "stootblok#2", "ms": 160}, {"beeld": "stootblok#1", "ms": 140}, {"beeld": "stootblok#2", "ms": 500}, {"beeld": "stootblok#0", "ms": 100}]},
			{"id": "kristal", "ding": "kristal", "geluid": "kristal", "zin": "Tink. Ik ben een lampje. Ik brand op niets.",
				"doet": [{"beeld": "kristal#fel", "ms": 500}, {"beeld": "kristal#0", "ms": 200}, {"beeld": "kristal#fel", "ms": 900}, {"beeld": "kristal#0", "ms": 100}],
				"derde_zin": "Tink, tink. Slaap maar. Wij blijven aan.",
				"derde": [{"beeld": "kristal#uit0", "ms": 700}, {"geluid": "kristal"}, {"beeld": "kristal#uit1", "ms": 380}, {"geluid": "kristal"}, {"beeld": "kristal#uit2", "ms": 380}, {"geluid": "kristal"}, {"beeld": "kristal#uit3", "ms": 380}, {"geluid": "kristal"}, {"beeld": "kristal#uit4", "ms": 380}, {"geluid": "tover"}, {"beeld": "kristal#fel", "ms": 1200}, {"beeld": "kristal#0", "ms": 100}]},
			{"id": "glimworm", "ding": "glimworm", "geluid": "giechel", "zin": "Ik geef licht met mijn bil. Niet lachen.",
				"doet": [{"beeld": "glimworm#4", "ms": 180}, {"beeld": "glimworm#5", "ms": 180}, {"beeld": "glimworm#4", "ms": 180}, {"beeld": "glimworm#5", "ms": 180}, {"beeld": "glimworm#4", "ms": 180}, {"beeld": "glimworm#5", "ms": 180}, {"beeld": "glimworm#0", "ms": 100}],
				"derde_zin": "Wij wijzen de weg. Daar is buiten.",
				"derde": [{"beeld": "glimworm#6", "ms": 260}, {"beeld": "glimworm#7", "ms": 260}, {"beeld": "glimworm#8", "ms": 500}, {"geluid": "ster"}, {"beeld": "glimworm#9", "ms": 500}, {"beeld": "glimworm#8", "ms": 400}, {"beeld": "glimworm#9", "ms": 500}, {"beeld": "glimworm#8", "ms": 400}, {"beeld": "glimworm#9", "ms": 1600}, {"beeld": "glimworm#7", "ms": 260}, {"beeld": "glimworm#6", "ms": 260}, {"beeld": "glimworm#0", "ms": 100}]},
			{"id": "wortel", "ding": "wortel", "geluid": "ritsel", "zin": "Kriebel. Ik ben een wortel. Boven mij staat een boom.",
				"doet": [{"beeld": "wortel#1", "ms": 200}, {"beeld": "wortel#2", "ms": 200}, {"beeld": "wortel#1", "ms": 200}, {"beeld": "wortel#2", "ms": 200}, {"beeld": "wortel#1", "ms": 500}, {"beeld": "wortel#0", "ms": 100}],
				"derde_zin": "Boven sneeuwt het. Dat voel ik aan mijn teen.",
				"derde": [{"beeld": "wortel#3", "ms": 420}, {"beeld": "wortel#4", "ms": 420}, {"beeld": "wortel#5", "ms": 420}, {"geluid": "ster"}, {"beeld": "wortel#6", "ms": 1500}, {"beeld": "wortel#1", "ms": 200}, {"beeld": "wortel#2", "ms": 200}, {"beeld": "wortel#0", "ms": 100}]},
			{"id": "druppel", "ding": "druppel", "geluid": "druppel", "zin": "Drup. Drup. Ik tel de nacht. Drup.",
				"doet": [{"beeld": "plasje#7", "ms": 140}, {"beeld": "plasje#8", "ms": 140}, {"beeld": "plasje#9", "ms": 140}, {"beeld": "plasje#10", "ms": 140}, {"geluid": "druppel"}, {"beeld": "plasje#7", "ms": 140}, {"beeld": "plasje#8", "ms": 140}, {"beeld": "plasje#9", "ms": 140}, {"beeld": "plasje#10", "ms": 140}, {"beeld": "plasje#0", "ms": 100}],
				"derde_zin": "Drup. Dat is drie. Wat duurt hij lang.",
				"derde": [{"beeld": "plasje#7", "ms": 200}, {"beeld": "plasje#8", "ms": 200}, {"beeld": "plasje#9", "ms": 200}, {"beeld": "plasje#10", "ms": 200}, {"beeld": "plasje#11", "ms": 900}, {"beeld": "plasje#0", "ms": 100}]},
			{"id": "boog", "ding": "boog", "vlak": [2, 120, 44, 44], "geluid": "hee", "zin": "Hallo, hallo, hallo!",
				"doet": [{"beeld": "boog#1", "ms": 420}, {"geluid": "hee"}, {"beeld": "boog#2", "ms": 420}, {"geluid": "hee"}, {"beeld": "boog#3", "ms": 700}, {"beeld": "boog#0", "ms": 100}],
				"derde_zin": "Niemand thuis, thuis, thuis.",
				"derde": [{"beeld": "boog#3", "ms": 420}, {"geluid": "hee"}, {"beeld": "boog#2", "ms": 420}, {"geluid": "hee"}, {"beeld": "boog#1", "ms": 700}, {"beeld": "boog#0", "ms": 100}]},
			# geen zin en geen geluid: er rolt alleen een kruimel uit
			{"id": "gat", "ding": "gat",
				"doet": [{"beeld": "gat#1", "ms": 260}, {"beeld": "gat#2", "ms": 170}, {"beeld": "gat#3", "ms": 170}, {"beeld": "gat#4", "ms": 170}, {"beeld": "gat#5", "ms": 700}, {"beeld": "gat#0", "ms": 100}]}],
		"verstop": [
			_leg("achter_kar", 46, 244), _leg("bij_stootblok", 150, 262, "stootblok"), _leg("bij_deur", 238, 204, "deur"),
			_leg("bij_kristal", 200, 292), _leg("bij_wortel", 222, 272, "wortel"), _leg("bij_opening", 194, 178)],
	}

func bouw() -> void:
	maat(270, 360, NUL)
	Wand.schilder(self)
	grond("eigen/vloer", 150)
	# het uitgesleten pad: van het bed, om het stootblok heen, naar de spleet
	pad([[88, 288], [130, 292], [170, 262], [176, 214], [168, 158]].map(func(q): return _xz(q[0], q[1])), 15, "eigen/pad", {"rafel": 0.7})
	vlak(vak(-6, KAR[1] - 12, BLOK + 7, KAR[1] + 12).ruw(1.6, 6.0), "eigen/grind", {"rafel": 0.6})
	_elke(overal(), 0.0, func(i: int, _a: float, x: int, z: int) -> void:
		var p := pixel(x, z)
		if p.y < Wand.voet(p.x) + 1.0: _mt[i] = -1)
	var zwak: WeakRef = weakref(self)
	na_grond(func() -> void:
		Wand.naad(zwak.get_ref())
		Wand.rails(zwak.get_ref(), BLOK))
	# --- licht: warm waar Komma staat, en de kleuren van de kristallen; blauw uit de kier
	_schijn(150, 302, 74, Color("#FFDCA0"), 0.62)
	_schijn(214, 304, 58, Color("#F7B6D2"), 0.42)
	_schijn(214, 204, 48, Color("#9FE0FF"), 0.46)
	_schijn(30, 304, 42, Color("#8FC4F2"), 0.26)
	_schijn(240, 290, 44, Color("#9FEBD2"), 0.40)
	for q in [[118, 96, 34, "#FFD98A"]]: Licht.schijn(self, voxel(q[0], q[1]).x + 0.01, voxel(q[0], q[1]).y, q[2], {"sterk": 0.30, "y": 0.01, "kleur": Color(q[3])})
	# --- door de spleet, en het licht op de vloer
	op_("uitzicht", "uitzicht", 164, 160, 4, {"ms": 620})
	beeldje("uitzicht_dag", "uitzicht", {"dag": true})
	op_("baan", "baan", 164, 160, 4, {"ms": 620})
	beeldje("baan_dag", "baan", {"dag": true})
	# --- aan de wand
	op_("boog", "echo", 23, 188, 4, {"lus": false, "als": "boog"})
	op_("gat", "gat", 84, 168, 6, {"lus": false})
	op_("tunnelbord", "bordje", 57, 128, 1, {"als": "tunnelbord"})
	dingen[-1]["loop"] = _sta(96, 294)
	op_("glimworm", "glimworm", 108, 124, 10, {"lus": false, "ms": 520})
	dingen[-1].merge({"beeld": ["glimworm#0", "glimworm#1", "glimworm#2", "glimworm#3"], "lus": true}, true)
	op_("sporen", "poten", 164, 160, 1)
	op_("molspoor", "molspoor", 164, 160, 1)
	var v := voxel(212, 165)
	ding("deur", "deur", v.x, v.y, 1, {"blok": [v.x - 3, v.y - 2, v.x + 18, v.y + 3], "schaduw": false})
	# --- de kar met het bed
	ding("kar", "kar", KAR[0], KAR[1], 4, {"lus": false, "schaduw": false, "blok": [KAR[0] - 17, KAR[1] - 8, KAR[0] + 17, KAR[1] + 11]})
	ding("bed", "bed", KAR[0] - 1, KAR[1], 1, {"y": 8, "d": 4, "blok": false, "schaduw": false})
	dingen[-1]["loop"] = _sta(84, 288)                        # voor de kar, niet erachter: daar zie je alleen een halve rug
	ding("bezoek", "bezoek", KAR[0] + 5, KAR[1], 4, {"y": 14, "d": 26, "ms": 520, "blok": false, "schaduw": false, "als": "bezoek_schaap", "p": {"wie": "schaap"}})
	for w in ["dommel", "wasbeer", "kluit"]: for k in 4: beeldje("bezoek_%s#%d" % [w, k], "bezoek", {"wie": w, "beeld": k})
	ding("krasje", "krasje", KAR[0] - 1, KAR[1], 1, {"y": 8, "d": 5, "blok": false, "schaduw": false})
	ding("stootblok", "stootblok", BLOK, KAR[1], 3, {"lus": false, "blok": [BLOK - 8, KAR[1] - 10, BLOK + 9, KAR[1] + 11]})
	# --- Tuur die landt (eerst leeg; het verhaal toont de beeldjes en zet hem daarna zelf op gast2)
	v = voxel(160, 165)
	ding("tuur_landt", "leeg", roundi(v.x), roundi(v.y), 1, {"blok": false, "schaduw": false})
	for k in 9: beeldje("landt#%d" % k, "landt", {"beeld": k})
	# --- vooraan in de gang
	v = voxel(174, 326)
	ding("kristal", "kristal", v.x, v.y, 5, {"ms": 700, "d": -10, "schaduw": false})
	for q in RIJ: blok.append(_om(174 + q[0], 326 + q[1], 4))
	beeldje("kristal#fel", "kristal", {"alles": true})
	for k in 5: beeldje("kristal#uit%d" % k, "kristal", {"aan": k, "fel": true})
	v = voxel(246, 262)
	ding("wortel", "wortel", v.x, v.y, 7, {"lus": false, "d": 6, "schaduw": false})
	blok.append(_om(244, 262, 7))
	op_("druppel", "plasje", 32, 300, 12, {"ms": 170})
	v = voxel(32, 300)
	ding("druppel_val", "druppel", v.x, v.y, 12, {"ms": 170, "p": {"hoog": 250}, "d": 60, "blok": false, "schaduw": false})
	ding("vuurvlieg", "vuurvlieg", voxel(200, 292).x, voxel(200, 292).y, 6, {"y": 6, "ms": 200, "d": 30, "blok": false, "schaduw": false})
	vooraan("rots_voor", 0, 360, {"kant": 0})
	vooraan("rots_voor", 270, 360, {"kant": 1})
	vooraan("dakwortels", 4, 0, {"zaad": 1})
	vooraan("dakwortels", 88, 0, {"zaad": 2, "n": 2})

const RIJ := [[0, 0], [16, -6], [32, -12], [48, -20], [64, -28]]
func _om(px: float, py: float, r: int) -> Array:
	var q := _xz(px, py)
	return [q[0] - r, q[1] - r, q[0] + r, q[1] + r]

## Een plas gekleurd licht op de vloer, in zes zachte ringen (Licht.schijn heeft er drie: dat geeft op deze grote stenen harde randen).
func _schijn(px: float, py: float, straal: int, k: Color, sterk: float) -> void:
	var zwak: WeakRef = weakref(self)
	na_grond(func() -> void:
		var hier = zwak.get_ref()
		for y in range(maxi(0, int(py) - straal), mini(hier.h, int(py) + straal)):
			for x in range(maxi(0, int(px) - straal), mini(hier.b, int(px) + straal)):
				if hier._laag[y * hier.b + x] != hier.GROND: continue
				var t := 1.0 - Vector2(x - px, (y - py) * 1.8).length() / straal
				if t > 0.0: hier.punt(x, y, k, sterk * clampf(floorf(t * 7.0 + (0.5 if (x + y) % 2 else 0.0)) / 6.0, 0.0, 1.0)))

## Iets plats aan de wand of op de vloer, op een pixel van het beeld.
func op_(ding_id: String, naam: String, px: int, py: int, n: int, opties := {}) -> void:
	var v := voxel(px, py)
	ding(ding_id, naam, v.x, v.y, n, {"ver": true}.merged(opties, true))
