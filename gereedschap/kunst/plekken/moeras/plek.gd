# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het moeras: stil groen water met nevel, treurwilgen en dwaallichtjes. Wie goed kijkt ziet dat het hutje een theepot is
## (met een theemuts op), en het moeras dus een grote kop groene thee: vandaar de damp, het zakje en het kopje dat er drijft.
## Van achter naar voren: lucht, wilgen in de nevel, het water met de hut, het knuppelpad naar links voor, de drassige oever.
## Alles staat hier in pixels: v(px, py) rekent om naar voxels op de grond.
## Een grapje met "derde" doet bij elke derde tik die stappen in plaats van "doet" (en zegt dan "derde_zin").
const Water := preload("res://texturen/water.gd")
const O := Vector2(135, 96)
const HUT := Vector2(207, 198)
const PAD := [[139, 236], [118, 250], [88, 267], [62, 288], [46, 316], [38, 345], [34, 384]]

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [(s + d) / 2.0, (s - d) / 2.0]

static func w(rij: Array) -> Array:
	return rij.map(func(q): return v(q[0], q[1]))

static func _rond(rij: Array) -> Array:
	return rij.map(func(q): return [roundi(q[0]), roundi(q[1])])

static func _sta(px: float, py: float, richting: int) -> Array:
	var q := v(px, py)
	return [roundi(q[0]), roundi(q[1]), richting]

static func _hier(id_: String, px: float, py: float, achter_ := "") -> Dictionary:
	var q := v(px, py)
	return {"id": id_, "x": roundi(q[0]), "z": roundi(q[1]), "y": 0, "achter": achter_}

func gegevens() -> Dictionary:
	return {
		"naam": "Het moeras", "gebied": "bos", "geluid": "nacht", "avond": true, "vloer_op_water": true,
		"vloer": _rond(w([[138, 249], [160, 254], [196, 262], [206, 290], [210, 326], [196, 356], [20, 356], [20, 310], [44, 280], [70, 266], [112, 252]])),
		"staan": {"gast2": [72, 88, 0], "speler": _sta(124, 326, 0), "maatje": _sta(76, 292, 0), "gast": _sta(168, 288, 3)},
		"uitgangen": [{"id": "openplek", "naar": "openplek", "vlak": [6, 318, 74, 42], "loop": v(42, 342), "richting": "voor"}],
		"grapjes": [
			{"id": "hut", "ding": "hut", "vlak": [150, 58, 118, 166], "geluid": "klop", "zin": "Mmm! Het moeras smaakt goed.",
				"doet": [{"wacht": 250}, {"geluid": "deur"}, {"beeld": "hut#1", "ms": 350}, {"beeld": "hut#2", "ms": 600}, {"beeld": "hut#3", "ms": 600}, {"geluid": "slurp"}, {"beeld": "hut#4", "ms": 900}, {"beeld": "hut#5", "ms": 900}, {"beeld": "hut#2", "ms": 400}, {"geluid": "deur_dicht"}, {"beeld": "hut#1", "ms": 250}, {"beeld": "hut#0", "ms": 100}],
				"derde": [{"schud": 2}, {"geluid": "krak"}, {"beeld": "hut#6", "ms": 450}, {"geluid": "gieter"}, {"beeld": "hut#7", "ms": 160}, {"beeld": "hut#8", "ms": 160}, {"beeld": "hut#7", "ms": 160}, {"beeld": "hut#8", "ms": 160}, {"beeld": "hut#7", "ms": 160}, {"beeld": "hut#8", "ms": 160}, {"beeld": "hut#7", "ms": 160}, {"beeld": "hut#8", "ms": 160}, {"beeld": "hut#6", "ms": 350}, {"geluid": "bonk"}, {"beeld": "hut#0", "ms": 100}, {"schud": 2}],
				"derde_zin": "Wie wil er nog thee?"},
			{"id": "zakje", "ding": "zakje", "vlak": [70, 100, 40, 116], "geluid": "touw",
				"doet": [{"beeld": "zakje#1", "ms": 220}, {"beeld": "zakje#2", "ms": 500}, {"geluid": "druppel"}, {"beeld": "zakje#1", "ms": 120}, {"geluid": "plons"}, {"beeld": "zakje#3", "ms": 260}, {"deeltjes": "druppel"}, {"beeld": "zakje#1", "ms": 260}, {"geluid": "plonsje"}, {"beeld": "zakje#3", "ms": 240}, {"beeld": "zakje#0", "ms": 100}],
				"derde": [{"beeld": "zakje#1", "ms": 220}, {"beeld": "zakje#4", "ms": 1300}, {"geluid": "hee"}, {"beeld": "zakje#5", "ms": 1200}, {"beeld": "zakje#1", "ms": 100}, {"geluid": "plons"}, {"beeld": "zakje#3", "ms": 260}, {"deeltjes": "druppel"}, {"beeld": "zakje#0", "ms": 100}],
				"derde_zin": "Hé! Dat is mijn kussen."},
			{"id": "kopje", "ding": "kopje", "vlak": [104, 176, 50, 46], "geluid": "piep", "zin": "Ga je mee op reis?",
				"doet": [{"beeld": "kopje#1", "ms": 700}, {"geluid": "roeispaan"}, {"beeld": "kopje#2", "ms": 60}, {"schuif": [-4, -8], "ms": 420}, {"geluid": "roeispaan"}, {"beeld": "kopje#3", "ms": 60}, {"schuif": [-4, -8], "ms": 420}, {"geluid": "roeispaan"}, {"beeld": "kopje#2", "ms": 60}, {"schuif": [2, -6], "ms": 420}, {"beeld": "kopje#1", "ms": 500}, {"terug": true}, {"beeld": "kopje#1", "ms": 300}, {"beeld": "kopje#0", "ms": 100}]},
			{"id": "koor", "ding": "koor", "geluid": "kwaak",
				"doet": [{"beeld": "koor#1", "ms": 420}, {"beeld": "koor#0", "ms": 140}, {"geluid": "kwak"}, {"beeld": "koor#2", "ms": 420}, {"beeld": "koor#0", "ms": 140}, {"geluid": "piep"}, {"beeld": "koor#3", "ms": 420}, {"beeld": "koor#0", "ms": 200}, {"geluid": "kwaak"}, {"deeltjes": "noot"}, {"beeld": "koor#4", "ms": 800}, {"beeld": "koor#0", "ms": 100}],
				"derde": [{"beeld": "koor#1", "ms": 360}, {"geluid": "kwak"}, {"beeld": "koor#2", "ms": 360}, {"geluid": "schuiffluit_op"}, {"beeld": "koor#3", "ms": 300}, {"beeld": "koor#5", "ms": 300}, {"beeld": "koor#6", "ms": 500}, {"beeld": "koor#7", "ms": 500}, {"beeld": "koor#8", "ms": 900}, {"geluid": "toeter"}, {"beeld": "koor#9", "ms": 300}, {"beeld": "koor#7", "ms": 60}, {"geluid": "plop"}, {"beeld": "koor#10", "ms": 900}, {"geluid": "giechel"}, {"beeld": "koor#0", "ms": 100}]},
			{"id": "koord", "ding": "koord", "vlak": [122, 60, 34, 46], "geluid": "touw", "zin": "Sst! Wij zijn er niet.",
				"doet": [{"beeld": "koord#1", "ms": 200}, {"geluid": "klik"}, {"beeld": "koord#2", "ms": 600}, {"geluid": "plop"}, {"beeld": "koord#3", "ms": 700}, {"beeld": "koord#4", "ms": 700}, {"beeld": "koord#5", "ms": 160}, {"beeld": "koord#4", "ms": 300}, {"geluid": "klik"}, {"beeld": "koord#1", "ms": 200}, {"beeld": "koord#0", "ms": 100}]},
			{"id": "pad", "ding": "pad", "geluid": "klop",
				"doet": _riedel([1, 2, 3, 4, 5, 6, 7, 8, 5, 7, 8])},
			{"id": "reiger", "ding": "reiger", "geluid": "zwiep",
				"doet": [{"beeld": "reiger#2", "ms": 600}, {"geluid": "zwiep"}, {"beeld": "reiger#0", "ms": 500}, {"geluid": "zwiep"}, {"beeld": "reiger#3", "ms": 900}, {"beeld": "reiger#4", "ms": 700}, {"geluid": "plonsje"}, {"beeld": "reiger#0", "ms": 60}, {"schud": 2}, {"deeltjes": "druppel"}, {"beeld": "reiger#1", "ms": 500}, {"beeld": "reiger#0", "ms": 100}],
				"derde": [{"beeld": "reiger#2", "ms": 400}, {"geluid": "zwiep"}, {"beeld": "reiger#0", "ms": 400}, {"geluid": "schuiffluit_op"}, {"beeld": "reiger#3", "ms": 1100}, {"beeld": "reiger#4", "ms": 700}, {"geluid": "schuiffluit_neer"}, {"schuif": [0, 22], "ms": 240}, {"geluid": "plons"}, {"beeld": "reiger#5", "ms": 10}, {"schuif": [0, -22], "ms": 10}, {"deeltjes": "druppel"}, {"wacht": 280}, {"beeld": "reiger#6", "ms": 1500}, {"beeld": "reiger#0", "ms": 100}]},
			{"id": "licht", "ding": "licht", "geluid": "poef", "zin": "Oei! Wie blies mij uit?",
				"doet": [{"beeld": "licht#5", "ms": 350}, {"beeld": "licht#6", "ms": 1500}, {"geluid": "ritsel"}, {"beeld": "licht#7", "ms": 700}, {"geluid": "poef"}, {"beeld": "licht#8", "ms": 700}, {"deeltjes": "ster"}, {"beeld": "licht#0", "ms": 100}]}],
		"verstop": [
			_hier("bij_trap", 162, 258), _hier("bij_suiker", 188, 344), _hier("bij_riet", 27, 288, "riet"), _hier("bij_kikkers", 204, 292), _hier("langs_pad", 92, 338)],
	}

static func _riedel(stammen: Array) -> Array:
	var uit: Array = []
	for s in stammen: uit += [{"geluid": "noot"}, {"beeld": "pad#%d" % s, "ms": 130}]
	return uit + [{"beeld": "pad#0", "ms": 100}]

## Het spiegelbeeld van de wilg (die is in pixels getekend, dus de kern spiegelt hem niet zelf).
func _wilg_in_het_water() -> void:
	var img: Image = _plaat("wilg_dichtbij", {}).img
	for y in range(214, 262):
		for x in 80:
			if _laag[y * b + x] != WATER: continue
			var c := img.get_pixel(clampi(x + 2 + [0, 1, 1, 0, -1, -1][(y / 2) % 6], 0, img.get_width() - 1), clampi(img.get_height() - 2 - (y - 208), 0, img.get_height() - 1))
			if c.a > 0.5 and not (y % 5 == 0 and Ruis.punt(x / 5, y, 3) < 0.6): punt(x, y, c.darkened(0.18), 0.40)

## Een bank nevel op de overkant en over het verste water: daar lost alles op.
func _nevelbank() -> void:
	var k := Color("#F8F0E6") if not avond else Color("#A58DC4")
	for y in range(106, 172):
		for x in b:
			if _laag[y * b + x] == LUCHT: continue
			var t := 1.0 - absf(y - 127.0) / (21.0 if y < 127 else 44.0)
			t += (Ruis.vlek(x + y * 1.5, y * 3.0, 38.0, 5) - 0.5) * 0.65 + (0.06 if (x + y) % 2 else 0.0)
			if t > 0.12: punt(x, y, k, 0.85 if t > 0.80 else (0.62 if t > 0.56 else (0.40 if t > 0.34 else 0.20)))

## Hoe een los ding er 's avonds uitziet, beschenen door de lichtjes.
func _avondplaat(ding_id: String, naam: String) -> void:
	for d in dingen:
		if d.id != ding_id: continue
		platen[ding_id + "@avond"] = uitsnede(platen[d.beeld[0]], pixel(d.x, d.z, d.y))
		d["avond"] = ding_id + "@avond"

func _zet(naam: String, px: float, py: float, opties := {}) -> void:
	var q := v(px, py)
	zet(naam, q[0], q[1], opties)

func _ding(ding_id: String, naam: String, px: float, py: float, beeld := 1, opties := {}) -> void:
	var q := v(px, py)
	ding(ding_id, naam, q[0], q[1], beeld, opties)

func bouw() -> void:
	maat(270, 360, Vector2i(135, 96))
	# --- ver weg
	lucht([Color("#A9AFD8"), Color("#BABCDD"), Color("#CCC9E1"), Color("#DED5E1"), Color("#EDDFDD"), Color("#F7E8D5"), Color("#FDF1D2")], 126, {"zon": Vector2i(116, 50), "maan": Vector2i(116, 50)})
	var nk := Color("#EDE2DF") if not avond else Color("#B08FC0")
	verte("eigen/wilgen", 118, 58, {"nevel": 0.72, "zaad": 3, "nevelkleur": nk})
	na_grond(_nevelbank)
	verte("eigen/wilgen", 124, 80, {"nevel": 0.42, "zaad": 8, "schuif": 14, "nevelkleur": nk})
	# --- de grond en het water
	grond("eigen/plaggen", 118, {"golf": 2.0})
	var eiland := veelhoek(w([[-60, 262], [20, 256], [70, 250], [120, 243], [160, 248], [190, 256], [206, 276], [214, 306], [236, 332], [330, 350], [330, 500], [-60, 500]])).ruw(1.5, 14.0)
	var overkant := veelhoek(w([[-60, 90], [330, 90], [330, 128], [180, 126], [100, 130], [-60, 126]])).ruw(2.0, 10.0)
	water(zonder(overal(), samen(samen(eiland, ovaal(v(2, 214)[0], v(2, 214)[1], 11, 9).ruw(1.5)), overkant)), {"diep": 6, "soort": "eigen/thee", "oever": "mos", "oeverbreed": 2.0, "zij": "aarde/bospad"})
	pad(w(PAD), 18, "aarde/bospad", {"rafel": 0.6})
	strooi(["spriet", "spriet_hoog", "pol"], eiland, 34)
	strooi(["klokje", "madelief_klein"], eiland, 9, {"groep": 3})
	for q in [[66, 244, 34, 5], [236, 304, 16, 12], [184, 240, 14, 5]]:
		var g := v(q[0], q[1])
		strooi(["kroos", "kroos_groot"], ovaal(g[0], g[1], q[2] / 2.4, q[2] / 2.4), 7, {"op": ["eigen"]})
	Water.beweeg(self, {"soort": "moeras", "dicht": 22})
	na_grond(_wilg_in_het_water)
	for q in [[62, 238, 4.4, "roze"], [84, 230, 3.2, ""], [50, 247, 3.0, "wit"]]:
		_zet("lelie", q[0], q[1], {"y": -3, "p": {"maat": q[2], "bloem": q[3]}, "schaduw": false, "spiegel": false, "blok": false, "los": false})
	# --- links: de wilg, het zakje aan de tak, de reiger
	_zet("wilg_dichtbij", 8, 212, {"blok": false, "los": false})
	_zet("kromtak", 48, 210, {"y": 47, "d": -20, "schaduw": false, "blok": false, "spiegel": false, "los": false})
	_ding("zakje", "zakje", 88, 200, 6, {"lus": false, "blok": false, "schaduw": false, "spiegel": true})
	_ding("reiger", "reiger", 34, 224, 7, {"lus": false, "blok": false, "schaduw": false, "spiegel": true})
	# --- rechts: de hut en het kopje
	_ding("hut", "theehut", HUT.x, HUT.y, 9, {"als": "hut", "lus": false, "spiegel": true})
	_ding("kopje", "kopje", 127, 204, 4, {"lus": false, "y": -5, "deint": 1, "ms": 420, "d": -6, "spiegel": false, "blok": false})
	var kop := v(127, 204)
	_drijvers.append(["kopboot", kop[0], kop[1], {"y": -5}])
	_ding("damp", "stoom", 132, 126, 5, {"ms": 300, "d": 60, "blok": false})
	# --- het pad
	var m := v(88, 267)
	var punten := w(PAD).map(func(q): return [q[0] - m[0], q[1] - m[1]])
	ding("pad", "knuppels", m[0], m[1], 9, {"p": {"punten": punten, "van": 3, "tot": 11}, "als": "pad", "lus": false, "ver": true, "blok": false})
	zet("knuppels", m[0], m[1], {"p": {"punten": punten, "van": 0, "tot": 3}, "ver": true})
	zet("knuppels", m[0], m[1], {"p": {"punten": punten, "van": 11, "tot": 99}, "ver": true})
	_ding("riet", "rietpol", 8, 270, 4, {"p": {"zaad": 2, "breed": 24, "hoog": 40, "n": 10, "sigaren": 2}, "als": "riet", "ms": 380, "blok": false})
	# --- voor: het kikkerkoor in de inham, suikerklontjes
	_ding("koor", "koor", 246, 256, 11, {"y": -3, "lus": false, "blok": false, "schaduw": false, "spiegel": true})
	_zet("suiker", 214, 338)
	# --- licht
	_ding("licht", "dwaallicht", 188, 246, 9, {"als": "licht", "lus": false, "y": 9, "blok": false})
	for q in [[16, 244, 11, 0.7], [118, 160, 5, 0.5], [262, 214, 9, 0.7], [259, 140, 7, 0.5]]:
		var g := v(q[0], q[1])
		ding("lichtje%d" % q[0], "dwaallicht", g[0], g[1], 4, {"p": {"maat": q[3]}, "als": "lichtje%d" % int(q[3] * 10), "ms": 260 + int(q[0]) % 3 * 40, "y": q[2], "blok": false})
	# --- het koord uit de lucht, en nevel
	var k := v(139, 200)
	ding("koord", "koord", k[0], k[1], 6, {"p": {"x": 139, "y": 200, "lang": 82}, "lus": false, "d": 900, "blok": false})
	var e := v(0, 134)
	ding("nevel", "mist", e[0], e[1], 6, {"als": "nevel", "ms": 520, "ver": true, "p": {"h": 30, "sterk": 0.75}})
	e = v(0, 184)
	ding("nevel_laag", "mist", e[0], e[1], 6, {"als": "nevel_laag", "ms": 640, "ver": true, "p": {"h": 26, "sterk": 0.40, "zaad": 3}})
	# --- 's avonds: de dwaallichtjes, het raam en de deur
	for d in dingen:
		if not str(d.id).begins_with("licht"): continue
		lichtje(d.x, d.z, d.y, 46 if d.id == "licht" else 32)
		# meestal het eerste beeldje: dat is 's avonds de heldere plaat, de rest is dan even gedoofd
		if d.id != "licht": d.beeld = [0, 0, 0, 0, 0, 1, 2, 3].map(func(q): return str(d.plaat).replace("#0", "#%d" % q))
		if not avond:
			platen[d.id + "@avond"] = platen[d.beeld[0]]
			d["avond"] = d.id + "@avond"
	var r := v(214, 178)
	lichtje(r[0], r[1], 0, 44)
	r = v(178, 186)
	lichtje(r[0], r[1], 0, 26)
	if not avond:
		for wat in [["hut", "theehut"], ["koor", "koor"], ["zakje", "zakje"]]: _avondplaat(wat[0], wat[1])
	# --- vooraan. Geen vooraan(): dat blijft licht als het koord het licht uitdoet
	for q in [["wilg_voor", "slierten", 208, 0, {"zaad": 3, "breed": 62, "hoog": 84}], ["riet_voor", "rietpol", 256, 359, {"zaad": 4, "breed": 34, "hoog": 58, "n": 14, "sigaren": 3}]]:
		var hier := v(q[2], q[3])
		ding(q[0], q[1], hier[0], hier[1], 1, {"p": q[4], "als": q[0], "d": 60 if q[3] > 0 else 400, "blok": false})
