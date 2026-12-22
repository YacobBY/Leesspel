# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De bosrand: een reusachtige oude boom met de hut van de Vliegers, een tak over het pad dat het lichte bos in kronkelt,
## en rechts de berg waar de konijnen wonen. Van achter naar voren: lucht, heuvels met de molen, het bos, de bomen, de berg, het gras.
const Licht := preload("res://texturen/licht.gd")
const O := Vector2i(135, 96)

## Van pixel naar voxel op de vlakke grond.
static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))

static func schuil(id_: String, px: float, py: float, achter := "") -> Dictionary:
	var q := v(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {"naam": "De bosrand", "gebied": "bos", "geluid": "bos", "avond": true,
		"vloer": vv([[4, 282], [66, 262], [84, 236], [112, 214], [146, 187], [173, 185], [181, 206], [182, 240], [264, 252], [264, 300], [204, 316], [204, 354], [60, 354], [4, 316]]),
		"staan": {"gast2": [88, 58, 0], "speler": v(128, 304) + [0], "maatje": v(76, 324) + [0], "gast": v(206, 284) + [3], "ladder": v(116, 233) + [2]},
		"uitgangen": [
			{"id": "bijenwei", "naar": "bijenwei", "vlak": [0, 264, 34, 60], "loop": v(20, 298), "richting": "links"},
			{"id": "openplek", "naar": "openplek", "vlak": [140, 112, 42, 60], "loop": v(159, 192), "richting": "achter"},
			{"id": "boomhut", "naar": "boomhut", "vlak": [84, 124, 40, 84], "loop": v(112, 222), "richting": "achter"},
			{"id": "vijver", "naar": "vijver", "vlak": [140, 318, 62, 42], "loop": v(170, 340), "richting": "voor"}],
		"grapjes": [
			{"id": "deur", "ding": "deur", "geluid": "klop", "zin": "Nee, we kopen niets!",
				"doet": [{"beeld": "deur#1", "ms": 550}, {"beeld": "deur#2", "ms": 450}, {"beeld": "deur#3", "ms": 220}, {"beeld": "deur#2", "ms": 160}, {"beeld": "deur#3", "ms": 220}, {"beeld": "deur#2", "ms": 160}, {"beeld": "deur#3", "ms": 260}, {"beeld": "deur#2", "ms": 500}, {"geluid": "bons"}, {"beeld": "deur#0", "ms": 60}, {"schud": 2}, {"deeltjes": "stof"}]},
			{"id": "holen", "ding": "holen", "geluid": "piep",
				"doet": [{"beeld": "holen#1", "ms": 260}, {"beeld": "holen#2", "ms": 620}, {"beeld": "holen#1", "ms": 120}, {"beeld": "holen#0", "ms": 260}, {"beeld": "holen#3", "ms": 160}, {"geluid": "piep"}, {"beeld": "holen#4", "ms": 700}, {"beeld": "holen#3", "ms": 120}, {"beeld": "holen#0", "ms": 80}],
				"derde": [{"beeld": "holen#1", "ms": 300}, {"beeld": "holen#5", "ms": 700}, {"beeld": "holen#6", "ms": 900}, {"geluid": "giechel"}, {"beeld": "holen#7", "ms": 220}, {"beeld": "holen#6", "ms": 220}, {"beeld": "holen#7", "ms": 220}, {"beeld": "holen#6", "ms": 700}, {"deeltjes": "hart"}, {"beeld": "holen#5", "ms": 200}, {"beeld": "holen#0", "ms": 80}],
				"derde_zin": "Ik ben ook een konijn. Echt waar!"},
			{"id": "wortel", "ding": "wortel", "geluid": "ritsel",
				"doet": [{"beeld": "wortel#1", "ms": 120}, {"beeld": "wortel#0", "ms": 120}, {"beeld": "wortel#1", "ms": 120}, {"beeld": "wortel#2", "ms": 180}, {"geluid": "plop"}, {"beeld": "wortel#3", "ms": 600}, {"geluid": "knaag"}, {"deeltjes": "kruimel"}, {"wacht": 700}, {"geluid": "plop"}, {"beeld": "wortel#4", "ms": 160}, {"beeld": "wortel#5", "ms": 1100}, {"beeld": "wortel#3", "ms": 500}, {"beeld": "wortel#2", "ms": 150}, {"beeld": "wortel#0", "ms": 80}]},
			{"id": "specht", "ding": "specht", "geluid": "tok", "zin": "Au! Wat is die boom hard.",
				"doet": [{"beeld": "specht#1", "ms": 160}, {"beeld": "specht#2", "ms": 80}, {"beeld": "specht#1", "ms": 100}, {"beeld": "specht#2", "ms": 80}, {"beeld": "specht#1", "ms": 100}, {"beeld": "specht#2", "ms": 80}, {"beeld": "specht#3", "ms": 500}, {"beeld": "specht#4", "ms": 110}, {"beeld": "specht#5", "ms": 110}, {"beeld": "specht#4", "ms": 110}, {"beeld": "specht#5", "ms": 110}, {"beeld": "specht#4", "ms": 110}, {"beeld": "specht#5", "ms": 110}, {"geluid": "plop"}, {"beeld": "specht#6", "ms": 1500}]},
			{"id": "eekhoorn", "ding": "eekhoorn", "geluid": "ritsel", "zin": "Oeps. Dat was mijn kast!",
				"doet": [{"beeld": "eekhoorn#2", "ms": 450}, {"beeld": "eekhoorn#3", "ms": 350}, {"beeld": "eekhoorn#2", "ms": 500}, {"geluid": "rommel"}, {"schud": 2}, {"beeld": "eekhoorn#4", "ms": 170}, {"beeld": "eekhoorn#5", "ms": 170}, {"beeld": "eekhoorn#4", "ms": 150}, {"beeld": "eekhoorn#5", "ms": 150}, {"beeld": "eekhoorn#6", "ms": 260}, {"beeld": "eekhoorn#7", "ms": 1500}]},
			{"id": "vlieger", "ding": "vlieger", "geluid": "vlieger",
				"doet": [{"schud": 2}, {"deeltjes": "blad", "aantal": 5}, {"geluid": "ritsel"}, {"beeld": "vlieger#1", "ms": 450}, {"geluid": "tjilp"}, {"beeld": "vlieger#2", "ms": 350}, {"beeld": "vlieger#1", "ms": 350}, {"beeld": "vlieger#3", "ms": 700}, {"beeld": "vlieger#0", "ms": 100}]},
			{"id": "raam", "ding": "raam", "vlak": [78, 92, 26, 34], "geluid": "piep", "zin": "Kijk, deze vliegt heel ver!",
				"doet": [{"beeld": "raam#1", "ms": 500}, {"beeld": "raam#2", "ms": 700}, {"beeld": "raam#3", "ms": 220}, {"beeld": "raam#4", "ms": 420}, {"beeld": "raam#5", "ms": 160}, {"geluid": "bons"}, {"beeld": "raam#6", "ms": 350}, {"beeld": "raam#7", "ms": 1200}]},
			{"id": "paddo", "ding": "paddo", "geluid": "klik",
				"doet": [{"beeld": "paddo#1", "ms": 500}, {"beeld": "paddo#2", "ms": 700}, {"beeld": "paddo#1", "ms": 200}, {"beeld": "paddo#3", "ms": 900}, {"beeld": "paddo#1", "ms": 300}, {"geluid": "klik"}, {"beeld": "paddo#0", "ms": 100}]}],
		"verstop": [
			schuil("achter_varen", 90, 212, "varen_boom"),
			schuil("bij_wijzer", 68, 262),
			schuil("tussen_bloemen", 140, 188, "klokjes_roze"),
			schuil("achter_paddo", 206, 322, "paddo"),
			schuil("tussen_klokjes", 238, 280, "klokjes_paars"),
			schuil("vooraan", 42, 340)]}

# ------------------------------------------------------------------ hulpjes

## Zet iets neer op een plek in pixels: (px, py) is het voetpunt op het scherm als de grond daar vlak is.
func neer(naam: String, px: float, py: float, op := {}) -> void:
	var q := v(px, py)
	zet(naam, q[0], q[1], op)

func los(id_: String, naam: String, px: float, py: float, beeld := 1, op := {}) -> void:
	var q := v(px, py)
	ding(id_, naam, q[0], q[1], beeld, op.merged({"als": id_}))

func ov(px: float, py: float, r: float) -> Gebied:
	var q := voxel(px, py)
	return ovaal(q.x, q.y, r, r)

## Een klein plaatje meteen in de verte tekenen; `laag` VERTE, dan kleurt het 's avonds mee.
func ver_weg(q: Art.Plaat, px: int, py: int) -> void:
	for y in q.img.get_height():
		for x in q.img.get_width():
			var c := q.img.get_pixel(x, y)
			var i := (py + q.dy + y) * b + px + q.dx + x
			if c.a < 0.5 or px + q.dx + x >= b: continue
			_kl[i] = Art.rgb(c)
			_laag[i] = VERTE

## Het licht dat uit het bos over het pad naar buiten valt, in trapjes.
func _bosmond() -> void:
	var zelf: WeakRef = weakref(self)
	na_grond(func() -> void:
		var hier = zelf.get_ref()
		for y in range(158, 236):
			for x in range(60, 216):
				var i: int = y * hier.b + x
				if hier._laag[i] != GROND: continue
				# een schuine baan naar linksonder, breed bij het bos en dun op het gras
				var m := 160.0 - (y - 160.0) * 0.62
				var br := 25.0 + (y - 160.0) * 0.16
				var t := (1.0 - absf(x - m) / br) * (1.0 - (y - 160.0) / 72.0) * 1.5
				if t <= 0.0: continue
				var trap := ceilf(minf(t, 1.0) * 4.0 + (0.4 if (x + y) % 2 else 0.0) - 0.2) / 4.0
				hier.punt(x, y, Color("#FFF1BE") if not hier.avond else Color("#A9B6E8"), trap * (0.42 if not hier.avond else 0.20))
	)

## 's Avonds brandt er licht: het ding krijgt dan een eigen plaat.
func nachtplaat(id_: String, naam: String) -> void:
	if avond: return
	for d in dingen:
		if d.id != id_: continue
		platen[id_ + "@avond"] = uitsnede(platen[naam], pixel(d.x, d.z, d.y))
		d["avond"] = id_ + "@avond"

# ------------------------------------------------------------------ bouwen

func bouw() -> void:
	maat(270, 360, O)
	# --- ver weg: de lucht, het dal, en de molen die stil staat
	lucht("dag", 130, {"zon": Vector2i(236, 26), "maan": Vector2i(236, 26)})
	wolk(196, 40, 34, 3)
	verte("bergen/groen", 128, 40, {"nevel": 0.35, "zaad": 4, "schuif": 60})
	verte("heuvels/ver", 134, 30, {"nevel": 0.2, "zaad": 6})
	verte("heuvels/velden", 146, 34, {"zaad": 3, "nevel": 0.06, "schuif": 30})
	ver_weg(Teken.vel(["A...........A", ".A.........A.", "..A..RRR..A..", "...ARRRRRA...", "...RARRRAR...", "....zAZA.....", "....zAAZ.....", "....AzZA.....", "...AzzZZA....", "..A.zzZZ.A...", ".A.zzzZZZ.A..", "A..zzAAZZ..A.", "...zzAAZZ...."]), 247, 121)
	verte("eigen/diep", 168, 168)
	# --- de grond
	grond("gras", 160, {"golf": 2.0})
	verhoog(samen(ov(256, 202, 21).ruw(1.6, 9.0, 4), ov(216, 211, 10)), 36, 0.0, {"zij": "eigen/wal"})
	verhoog(ov(256, 198, 16), 8, 9.0)
	pad(vv([[250, 238], [226, 254], [190, 258], [156, 254]]), 5.5, "aarde/pad", {"ruw": 1.6})
	pad(vv([[150, 262], [104, 268], [62, 284], [-30, 300]]), 12)
	pad(vv([[180, 390], [172, 338], [152, 304], [142, 276], [152, 250], [165, 230], [166, 212], [158, 196], [154, 180], [160, 150]]), 13)
	_bosmond()
	Licht.vlekjes(self, ov(74, 214, 30), {"dicht": 0.9, "sterk": 0.40, "zaad": 3})
	Licht.vlekjes(self, ov(120, 318, 34), {"dicht": 0.5, "sterk": 0.26, "zaad": 8})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 150, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein", "boterbloem"], ov(26, 318, 15), 15, {"op": ["gras"], "groep": 4})
	strooi(["madelief", "madelief_klein"], ov(232, 262, 14), 7, {"op": ["gras"], "groep": 3})
	strooi(["klokje"], ov(120, 206, 12), 6, {"op": ["gras"], "groep": 3})
	# --- de oude boom en de berk
	neer("reus", 44, 176, {"los": false, "blok": false})
	neer("berk", 201, 172, {"p": {"zaad": 2}, "los": false, "blok": false})
	neer("varens", 201, 179, {"p": {"zaad": 6, "lang": 11, "n": 7}, "y": 0, "d": 9, "los": false})
	los("vlieger", "vlieger", 200, 66, 4, {"ver": true, "lus": false, "blok": false})
	neer("varens", 8, 206, {"p": {"zaad": 3, "lang": 24}, "los": false})
	los("varen_boom", "varens", 74, 218, 1, {"p": {"zaad": 5, "lang": 24}, "blok": false})
	los("klokjes_roze", "vingerhoed", 131, 190, 1, {"p": {"zaad": 2}, "blok": false})
	# --- wat bij de hut hoort
	los("ladder", "ladder", 104, 213, 1, {"p": {"neer": false}, "schaduw": false, "blok": false})
	# de twee standen heten zoals het verhaal ze noemt
	platen["ladder_op"] = platen["ladder#0"]
	platen.erase("ladder#0")
	dingen[-1].merge({"plaat": "ladder_op", "beeld": ["ladder_op"]}, true)
	beeldje("ladder_neer", "ladder", {"neer": true})
	los("raam", "raam", 91, 110, 8, {"lus": false})
	# --- de berg van de konijnen
	los("holen", "holen", 211, 232, 11, {"lus": false, "blok": false, "y": 0})
	los("deur", "deur", 250, 236, 4, {"lus": false, "y": 0})
	los("wortel", "wortels", 230, 214, 6, {"lus": false})
	neer("pijp", 258, 206, {"los": false})
	los("rook", "rook", 260, 151, 6, {"y": 0, "ms": 260})
	# --- op het gras
	los("wegwijzer", "wijzer", 44, 262)
	los("paddo", "paddohuis", 240, 334, 4, {"lus": false})
	neer("paddo_klein", 206, 350, {"blok": false})
	los("klokjes_paars", "vingerhoed", 256, 286, 1, {"p": {"zaad": 6, "rij": Palet.LILA}, "blok": false})
	# --- de bewoners
	los("specht", "specht", 21, 152, 7, {"lus": false})
	los("eekhoorn", "eekhoorn", 166, 82, 8, {"lus": false})
	dingen[-1]["beeld"] = ["eekhoorn#0", "eekhoorn#1", "eekhoorn#0", "eekhoorn#1", "eekhoorn#0", "eekhoorn#0"]
	dingen[-1].merge({"lus": true, "ms": 300}, true)
	los("stof", "stof", 160, 160, 6, {"ver": true, "ms": 420})
	los("bij", "bij", 28, 330, 2, {"ms": 80, "deint": 1, "d": 20})
	# --- waar het licht uit het bos valt is geen schaduw
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			var p := pixel(x, z)
			if p.y > 236 or p.y < 150: continue
			if absf(p.x - 160.0 + (p.y - 160.0) * 0.62) < 21.0 + (p.y - 160.0) * 0.10 + Ruis.punt(x, z, 4) * 3.0: _sch[_i(x, z)] = 0
	# --- helemaal vooraan
	vooraan("varens", 8, 366, {"zaad": 8, "lang": 40, "n": 9, "rij": Palet.LOOF.slice(1)})
	vooraan("varens", 268, 372, {"zaad": 9, "lang": 34, "n": 9, "rij": Palet.LOOF.slice(1)})
	# --- 's avonds: licht in de hut, bij de konijnen en in de paddenstoel, en vuurvliegjes
	for q: Array in [[92, 108, 30], [138, 88, 40], [250, 214, 40], [238, 312, 46]]: lichtjes.append([Vector2i(q[0], q[1]), q[2], Palet.LICHT_D])
	lichtjes.append([Vector2i(160, 146), 56, Color("#B9C6F2")])
	if avond:
		for q: Array in [[146, 128], [168, 118], [176, 142], [152, 152], [116, 176], [186, 190], [66, 196], [140, 214], [208, 178], [24, 236], [98, 238]]:
			zet("vuurvlieg", 0, 0, {"y": 0, "d": 400, "schaduw": false, "blok": false})
			_spullen[-1][1] = voxel(q[0], q[1]).x
			_spullen[-1][2] = voxel(q[0], q[1]).y
	beeldje("raam_licht", "raam", {"beeld": 0, "licht": true})
	nachtplaat("raam", "raam_licht")
	platen.erase("raam_licht")
	nachtplaat("deur", "deur#0")
	nachtplaat("paddo", "paddo#1")
