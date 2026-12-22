# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De glinstergrot. Links de boog naar het strand (je ziet de zee en het wrak), waar zand naar binnen is gewaaid. In het midden het
## ondergrondse meertje met de grote glinstersteen, die de hele grot verlicht. Rechts de gestutte gang naar de tunnel.
## Wie hier wonen: een vleermuizengezin met een eettafel aan het plafond, een mol achter een ronde deur, een olm in het meer en een slak
## in het theekopje dat van de tafel viel. Lang geleden woonde hier iemand die kon tekenen. De wand zelf staat in wand.gd.
const Wand := preload("res://plekken/grot/wand.gd")
const Water := preload("res://texturen/water.gd")
const Licht := preload("res://texturen/licht.gd")

func gegevens() -> Dictionary:
	return {
		"naam": "De glinstergrot", "gebied": "diep", "binnen": true, "geluid": "grot", "avond": true,
		"vloer": _vox([[26, 184], [74, 164], [80, 206], [96, 224], [140, 232], [186, 224], [216, 196], [232, 162], [262, 178], [262, 230], [240, 250], [204, 300], [206, 346], [64, 346], [60, 284], [62, 236], [36, 212]]),
		"staan": {"speler": _sta(106, 270, 0), "maatje": _sta(148, 316, 3), "gast": _sta(182, 256, 3)},
		"uitgangen": [
			{"id": "strand", "naar": "strand", "vlak": [18, 88, 58, 92], "loop": _sta(48, 188), "richting": "links"},
			{"id": "tunnel", "naar": "tunnel", "vlak": [226, 98, 44, 76], "loop": _sta(238, 180), "richting": "achter"}],
		"grapjes": [
			# een liedje van licht: elke kleur om de beurt, dan allemaal
			{"id": "kristal", "ding": "kristal", "geluid": "kristal",
				"doet": [{"beeld": "kristal#1", "ms": 380}, {"geluid": "kristal"}, {"beeld": "kristal#2", "ms": 380}, {"geluid": "kristal"}, {"beeld": "kristal#3", "ms": 380}, {"geluid": "tover"}, {"deeltjes": "noot"}, {"beeld": "kristal#4", "ms": 750}, {"beeld": "kristal#0", "ms": 100}]},
			# wie hangt hier nu verkeerd om?
			{"id": "vleermuis", "ding": "vleermuis", "vlak": [78, 20, 98, 44], "geluid": "vleugels", "zin": "Hé, jij staat op je kop!",
				"doet": [{"beeld": "vleermuis#2", "ms": 450}, {"beeld": "vleermuis#3", "ms": 600}, {"geluid": "giechel"}, {"beeld": "vleermuis#5", "ms": 220}, {"beeld": "vleermuis#3", "ms": 220}, {"beeld": "vleermuis#5", "ms": 600}, {"beeld": "vleermuis#4", "ms": 280}, {"beeld": "vleermuis#2", "ms": 500}, {"beeld": "vleermuis#0", "ms": 100}]},
			# de tekening leeft: de vlieger neemt het hondje mee
			{"id": "tekening", "ding": "tekening", "geluid": "vlieger",
				"doet": [{"beeld": "tekening#1", "ms": 260}, {"beeld": "tekening#2", "ms": 220}, {"beeld": "tekening#3", "ms": 220}, {"beeld": "tekening#4", "ms": 240}, {"beeld": "tekening#5", "ms": 480}, {"beeld": "tekening#4", "ms": 240}, {"beeld": "tekening#2", "ms": 200}, {"geluid": "plof"}, {"deeltjes": "stof"}, {"beeld": "tekening#0", "ms": 100}]},
			# belletjes, een snorkel, en dan pas wie eronder zit
			{"id": "olm", "ding": "olm", "vlak": [104, 174, 40, 36], "geluid": "bubbel",
				"doet": [{"beeld": "olm#1", "ms": 350}, {"schuif": [10, 2], "ms": 600}, {"beeld": "olm#2", "ms": 260}, {"beeld": "olm#3", "ms": 800}, {"geluid": "spetter"}, {"beeld": "olm#4", "ms": 450}, {"deeltjes": "druppel"}, {"geluid": "giechel"}, {"beeld": "olm#5", "ms": 1000}, {"beeld": "olm#2", "ms": 160}, {"geluid": "plonsje"}, {"beeld": "olm#1", "ms": 160}, {"beeld": "olm#0", "ms": 100}]},
			# het kopje kruipt weg, want er woont een slak in; als hij je ziet duikt hij erin en sluipt terug
			{"id": "kopje", "ding": "kopje", "geluid": "pot",
				"doet": [{"schud": 1}, {"beeld": "kopje#1", "ms": 500}, {"beeld": "kopje#2", "ms": 300}, {"schuif": [6, 0], "ms": 450}, {"beeld": "kopje#3", "ms": 250}, {"schuif": [6, 0], "ms": 450}, {"beeld": "kopje#4", "ms": 700}, {"geluid": "oei"}, {"beeld": "kopje#5", "ms": 350}, {"geluid": "pot"}, {"beeld": "kopje#0", "ms": 600}, {"beeld": "kopje#1", "ms": 100}, {"schuif": [-12, 0], "ms": 900}, {"beeld": "kopje#0", "ms": 100}]},
			# de echo zegt je na; elke derde keer is de mol het zat
			{"id": "gat", "ding": "gat", "geluid": "hee", "zin": "Hallo, hallo, hallo!",
				"doet": [{"wacht": 420}, {"geluid": "hee"}, {"wacht": 420}, {"geluid": "hee"}, {"wacht": 500}, {"beeld": "gat#1", "ms": 260}, {"beeld": "gat#0", "ms": 100}],
				"derde": [{"beeld": "gat#1", "ms": 600}, {"geluid": "gaap"}, {"beeld": "gat#2", "ms": 700}, {"beeld": "gat#3", "ms": 1700}, {"beeld": "gat#2", "ms": 300}, {"beeld": "gat#1", "ms": 500}, {"beeld": "gat#0", "ms": 100}],
				"derde_zin": "Stil toch! Ik wil slapen."},
			# de lichtjes op het plafond schuiven op tot een gezicht dat knipoogt
			{"id": "wormen", "ding": "wormen", "geluid": "ster",
				"doet": [{"beeld": "wormen#1", "ms": 220}, {"beeld": "wormen#2", "ms": 220}, {"beeld": "wormen#3", "ms": 700}, {"geluid": "giechel"}, {"beeld": "wormen#4", "ms": 350}, {"beeld": "wormen#3", "ms": 600}, {"beeld": "wormen#2", "ms": 220}, {"beeld": "wormen#1", "ms": 220}, {"beeld": "wormen#0", "ms": 100}]}],
		"verstop": [
			_leg("achter_steen", 66, 252, "grotwand"),
			_leg("oever", 150, 232, ""),
			_leg("bij_de_mol", 196, 306, "gat"),
			_leg("bij_de_gang", 222, 184, ""),
			_leg("bij_kopje", 98, 330, "kopje")],
	}

const NUL := Vector2i(135, 96)              ## de pixel van voxel (0, 0, 0)
## Pixel naar [x, z] in voxels, zoals plek.json ze wil.
func _xz(px: float, py: float) -> Array:
	return [roundi((py - NUL.y + (px - NUL.x) / 2.0) / 2.0), roundi((py - NUL.y - (px - NUL.x) / 2.0) / 2.0)]
func _vox(punten: Array) -> Array: return punten.map(func(q): return _xz(q[0], q[1]))
func _sta(px: float, py: float, kijkt := -1) -> Array: return _xz(px, py) + ([kijkt] if kijkt >= 0 else [])
func _leg(naam: String, px: float, py: float, achter: String) -> Dictionary:
	var q := _xz(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": achter}

const DRUIP := 76                            ## hier hangt en staat het paar druipstenen
const DRUIPLANG := 64

## Een veelhoek uit pixels in plaats van voxels.
func _pix(punten: Array) -> Gebied:
	return veelhoek(punten.map(func(q): return voxel(q[0], q[1])))

func bouw() -> void:
	maat(270, 360, NUL)
	# --- ver weg: het strand door de boog
	lucht("dag", 190)
	verte("zee", 146, 22, {"zaad": 3})
	for y in range(143, 190):
		for x in range(0, 90):
			if y > 146 or Ruis.vlek(x, 0.0, 12.0, 8) * 4.0 > 146 - y: _buiten(x, y, (Palet.ZAND if Jaar.nu != "winter" else Palet.SNEEUW)[1 if Ruis.vlek(x, y * 3.0, 14.0, 3) > 0.4 else 0])
	_verre_kust()
	Wand.schilder(self)
	Wand.dak(self, [[4, 66, 8.0], [17, 34, 5.0], [DRUIP, DRUIPLANG, 6.5], [226, 40, 6.0], [264, 60, 8.0], [251, 34, 5.0]])
	# --- grond
	grond("eigen/vloer", 100, {"zij": "rots/grot"})
	var meer := samen(ovaal(48, 42, 24, 24), ovaal(46, 22, 14, 15)).ruw(3.0, 14.0, 3)
	water(meer, {"soort": "eigen/meer", "diep": 6, "oever": "", "zij": "rots/grot"})
	pad([[66, 14], [74, 30], [84, 52], [91, 74], [92, 92]], 16, "eigen/pad", {"rafel": 0.8})
	vlak(zonder(_pix([[14, 176], [76, 144], [82, 168], [92, 206], [108, 232], [122, 250], [120, 266], [102, 270], [80, 258], [56, 238], [30, 212]]).ruw(3.0, 9.0), meer), "eigen/zand", {"rafel": 0.5})
	_knip(_pix([[-20, 196], [20, 176], [80, 146], [110, 141], [150, 137], [200, 137], [226, 146], [300, 183], [300, 500], [-20, 500]]).ruw(1.6, 8.0))
	var zwak: WeakRef = weakref(self)                 # niet vasthouden, anders ruimt Godot de plek nooit op
	na_grond(func() -> void:
		var hier = zwak.get_ref()
		Wand.voet(hier)
		Wand.spoor(hier)
		Wand.spiegel(hier, hier._plaat("kristal", {}), hier.pixel(46, 24)))
	Water.beweeg(self, {"soort": "grot"})
	# --- achteraan
	_wand_vast("hert", 112, 107)
	_wand_ding("tekening", "tekening", 114, 140, 6)
	dingen[-1]["avond"] = "tekening#0"
	_wand_ding("wormen", "wormen", 44, 56, 5)
	dingen[-1]["avond"] = "wormen#0"
	Licht.schijn(self, voxel(112, 58).x, voxel(112, 58).y, 30, {"y": 0.01, "sterk": 0.22, "kleur": Color("#F7B3B0")})
	_wand_vast("plafondtafel", 129, 21)
	_wand_ding("vleermuis", "vleermuis", 93, 21, 2, {"lus": true, "ms": 900})
	for k in [2, 3, 4, 5]: beeldje("vleermuis#%d" % k, "vleermuis", {"beeld": k})
	_wand_ding("kleintje", "kleintje", 163, 21, 2, {"lus": true, "ms": 700})
	Licht.schijn(self, 62, 17, 30, {"sterk": 0.30, "kleur": Color("#F9C7A6")})
	zet("mijnpoort", 49, 4, {"blok": [46, 1, 53, 8]})
	zet("eiland", 46, 24, {"y": -3, "blok": false, "los": false})
	ding("kristal", "kristal", 46, 24, 1, {"blok": false})
	for k in 4: beeldje("kristal#%d" % (k + 1), "kristal", {"aan": ["m", "b", "r", "mbr"][k]})
	dingen[-1]["avond"] = "kristal#0"                 # hij geeft zelf licht: ook in de avond op volle kleur
	ding("glim", "glim", 46, 24, 8, {"d": 0.4, "ms": 260, "blok": false})
	# --- het paar druipstenen: boven valt om de zoveel tijd een druppel
	zet("druipsteen", 17, 47, {"p": {"hoog": 38, "r": 11.0, "zaad": 4}})
	blok.append([13, 43, 21, 51])
	var top := Wand.punt_van(DRUIP, DRUIPLANG)
	_druppel(DRUIP, top, pixel(17, 47, 19).y + 1 - top)
	# --- midden en voor
	ding("olm", "olm", 45, 51, 6, {"lus": false, "y": -3, "blok": false})
	ding("grotwand", "steenplaat", 54, 112)
	ding("kopje", "slakkop", 93, 121, 6, {"lus": false, "als": "kopje"})
	blok.append([89, 117, 98, 125])
	ding("gat", "molgat", 127, 74, 4, {"lus": false, "als": "gat"})
	blok.append([111, 58, 141, 92])
	zet("kei", 30, 59, {"p": {"zaad": 3, "maat": 0.6}, "blok": false})
	vooraan("voorrand", 0, 0)
	# --- in de avond: de steen, de kaars en de lampen
	lichtje(46, 24, 26, 210, Palet.MINT[1])
	lichtje(46, 24, 0, 96, Palet.MINT[1])
	lichtje(63, 8, 21, 34)
	lichtje(voxel(113, 56).x, voxel(113, 56).y, 0, 22)

## Een druppel in een lus met lange pauzes: twaalf tellen, waarvan er zeven iets te zien is.
func _druppel(px: int, py: int, hoog: int) -> void:
	for k in 8: beeldje("druppel#%d" % k, "druppel", {"beeld": k, "hoog": hoog})
	beeldje("druppel#8", "druppel", {"beeld": 0, "hoog": hoog})
	var v := voxel(px, py)
	var rij := [8, 8, 8, 0, 0, 1, 2, 3, 4, 5, 6, 7]
	dingen.append({"id": "druppel", "plaat": "druppel#8", "x": v.x, "z": v.y, "y": 0, "d": 64.5 - v.x - v.y, "ver": false,
		"beeld": rij.map(func(k): return "druppel#%d" % k), "ms": 150, "lus": true})

## Een pixel van het uitzicht. Hoort bij de verte, dus hij kleurt 's avonds mee.
func _buiten(x: int, y: int, k: Color) -> void:
	punt(x, y, k)
	_laag[y * b + x] = VERTE

## Door de boog: een wolk, het wrak dat op het strand ligt (met slap zeil, want er is geen wind), en schuim langs het zand.
func _verre_kust() -> void:
	wolk(54, 108, 24, 3)
	var ho := [Palet.HOUT[2], Palet.HOUT[3], Palet.HOUT[5]]
	for x in range(0, 90):
		var y := 145 - int(Ruis.vlek(x, 0.0, 12.0, 8) * 4.0)
		_buiten(x, y, Palet.WITHOUT[0])
		if x % 5 < 3: _buiten(x, y - 2, Palet.ZEE[0])
	for y in range(100, 150):
		for x in range(20, 66):
			var u := x - 40.0
			var dek := 131.0 - pow(absf(u) / 17.0, 2.0) * 9.0 - u * 0.12       # de lijn van het dek loopt aan beide kanten op
			var kiel := 144.0 - pow(absf(u) / 15.0, 4.0) * 6.0
			if absf(u) < 17.0 and y >= dek and y < dek + 2.0 and Jaar.nu == "winter": _buiten(x, y, Palet.SNEEUW[0 if y < dek + 1.0 else 2])
			elif absf(u) < 17.0 and y >= dek and y <= kiel: _buiten(x, y, ho[2] if y < dek + 1.0 or y > kiel - 1.0 else (ho[0] if u > 3.0 and int(y - dek) % 4 else ho[1]))
	for y in range(101, 131): _buiten(37 + int((131 - y) * 0.12), y, ho[2])
	for x in range(-3, 13): _buiten(41 + x, 106 - int(x * 0.2), ho[2])
	for y in range(107, 125):
		var w := 11 - int(absf(y - 112.0) * 0.55) - (y / 3) % 2
		for x in range(0, w): _buiten(38 + int((131 - y) * 0.12) + x, y - int(x * 0.2), Palet.MINT[2] if x > 2 and x < 7 and y > 110 and y < 116 else Palet.WITHOUT[0 if x % 5 > 1 else 2])   # met de groene lap van het echte wrak

func _wand_vast(naam: String, px: int, py: int) -> void:
	var v := voxel(px, py)
	zet(naam, v.x, v.y, {"ver": true})

## Iets plats aan de wand, met het voetpunt op een pixel.
func _wand_ding(ding_id: String, naam: String, px: int, py: int, beelden := 1, opties := {}) -> void:
	var v := voxel(px, py)
	var op := {"ver": true, "lus": false}
	op.merge(opties, true)
	ding(ding_id, naam, snappedf(v.x, 0.25), snappedf(v.y, 0.25), beelden, op)

## Haalt de grond weg buiten een gebied: daar staat de wand.
func _knip(g: Gebied) -> void:
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			if g.af(x, z) > 0.0: _mt[_i(x, z)] = -1
