# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De beek: een breed, kalm water onder een grote knotwilg, met drie rijen stenen van oever naar oever. Op elke steen staat een gekrast woord.
## Alles is in pixels gezet (`v`). Twee standen: tot `woorden_thuis` ligt de losse laag `woorden` op de stenen, daarna niet meer.
## Over het water kun je alleen langs de linker rij, vanaf `beek_over`: het onzichtbare ding `dicht` houdt die weg tot dan dicht.
const Tex := preload("res://plekken/beek/texturen.gd")
const Mijn := preload("res://plekken/beek/modellen.gd")
const Water := preload("res://texturen/water.gd")
const O := Vector2i(135, 96)

const WILG := Vector2(16, 262)
const TAK := Vector2(58, 170)                 ## de lage tak met de ijsvogel
const KNIE := Vector2(155, 212)
const LEEG := Vector2(201, 211)               ## de vierde plaats van de rechter rij

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))

static func schuil(id_: String, px: float, py: float, achter := "") -> Dictionary:
	var q := v(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter}

static func b_(naam: String, rij: Array) -> Array:
	return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]} if q is Array else {"geluid": q})

func gegevens() -> Dictionary:
	return {
		"naam": "De beek", "gebied": "water", "geluid": "water", "avond": true, "vloer_op_water": true,
		"vloer": vv([[34, 266], [90, 268], [94, 262], [96, 230], [106, 176], [98, 160], [90, 154], [92, 144], [140, 142], [214, 138], [256, 128], [266, 134], [262, 146], [226, 154], [176, 158], [130, 160], [126, 176], [116, 230], [114, 262], [116, 268], [196, 270], [226, 296], [268, 298], [268, 340], [226, 346], [150, 350], [106, 346], [96, 316], [40, 304], [28, 290]]),
		"staan": {"speler": v(154, 294) + [0], "maatje": v(112, 312) + [0], "gast": v(70, 276) + [0], "overkant": v(148, 151) + [0],
			"hoop": v(190, 306) + [0], "tast": v(50, 266) + [3], "knie": v(KNIE.x, KNIE.y) + [2], "val": v(LEEG.x, LEEG.y) + [2], "oever": v(238, 286) + [3]},
		"eigen_zit": ["hoop", "tast", "knie", "val", "oever"],
		"uitgangen": [
			{"id": "viersprong", "naar": "viersprong", "vlak": [234, 300, 36, 44], "loop": v(252, 320), "richting": "rechts"},
			{"id": "perron", "naar": "station_tijd", "vlak": [228, 104, 42, 40], "loop": v(250, 138), "richting": "achter"}],
		"grapjes": [
			{"id": "wilg", "ding": "wilg", "vlak": [2, 62, 92, 148], "geluid": "ritsel", "zin": "Ik hang boven het water. Ik kijk naar mijn haar.",
				"doet": b_("wilg", [[4, 500], [5, 240], [4, 200], [5, 240], [4, 900], [0, 100]]),
				"derde_zin": "Plons! Ik ving een steen. Die lust ik niet.",
				"derde": b_("wilg", [[4, 450], [6, 170], "plons", [7, 620], [8, 260], [9, 1500], [10, 260], "plop", [11, 420], [4, 500], [0, 100]])},
			{"id": "eend", "ding": "eend", "geluid": "kwak", "zin": "Kwak! Dat is geen woord. Dat blijft dus.",
				"doet": b_("eend", [[1, 320], [0, 180], [1, 420], [0, 100]]),
				"derde_zin": "Kwak! Ik lees niet. Ik zwem er omheen.",
				"derde": b_("eend", [[1, 350], [2, 420], [3, 460], [4, 460], [5, 420], [1, 380], [0, 100]])},
			{"id": "vis", "ding": "vis", "vlak": [234, 168, 34, 30], "geluid": "plons", "zin": "Hop! Ik lees ook mee. Van onderen.",
				"doet": b_("vis", [[1, 130], [2, 130], [3, 170], [4, 130], [5, 120], "plons", [6, 380], [0, 100]]) + [{"deeltjes": "druppel"}],
				"derde_zin": "Van onderen staat er: retaw. Raar woord.",
				"derde": b_("vis", ["plop", [7, 900], [8, 160], [7, 900], [8, 160], [7, 500], [0, 100]])},
			{"id": "riet", "ding": "riet", "vlak": [226, 194, 44, 40], "geluid": "ritsel", "zin": "Sst. Wij ruisen. Dat mag zonder woorden.",
				"doet": b_("riet", [[1, 170], [2, 260], [1, 170], [0, 170], [1, 170], [2, 260], [1, 170], [0, 100]]),
				"derde_zin": "Ik ben een streepje. Ik hoor bij geen woord.",
				"derde": b_("riet", [[4, 420], [5, 300], [6, 800], [5, 160], [6, 900], [4, 300], [0, 100]])},
			{"id": "steen", "ding": "steen", "geluid": "klop", "doet": [{"hop": 1}]}],
		"verstop": [
			schuil("onder_de_wilg", 44, 292),
			schuil("in_het_riet", 226, 268),
			schuil("bij_de_stapels", 244, 298),
			schuil("bij_het_bord", 98, 336),
			schuil("aan_de_overkant", 188, 150),
			schuil("bij_het_hoopje", 182, 284)]}

# ------------------------------------------------------------------ hulpjes

func los(id_: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(id_, naam, w[0], w[1], beeld, {"als": id_, "schaduw": false, "spiegel": false, "y": 0}.merged(op, true))

## Een laag plat op het water of op de grond: onder alle figuren.
func plat(id_: String, naam: String, beeld := 1, op := {}) -> void:
	ding(id_, naam, 0, 0, beeld, {"als": id_, "y": 0, "ver": true, "blok": false, "schaduw": false, "spiegel": false}.merged(op, true))

func schaduw(q: Vector2, r: float, hoog: float, blok_ := true) -> void:
	var w := v(q.x, q.y)
	_schaduw_en_blok("zuil", w[0], w[1], {"blok": blok_}, {"r": r, "h": int(hoog)})

func ver(naam: String, q: Vector2, p := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], {"ver": true, "schaduw": false, "blok": false, "spiegel": false, "y": 0, "p": p})

func bouw() -> void:
	tint = Vector3(0.88, 0.80, 0.90)
	maat(270, 360, O)
	lucht([Color("#86C6EC"), Color("#98D0F0"), Color("#AEDBF3"), Color("#C5E7F3"), Color("#DBF0EC"), Color("#EEF4DF"), Color("#FAF1D4")], 112, {"zon": Vector2i(238, 30), "maan": Vector2i(238, 30)})
	wolk(150, 40, 44, 4)
	wolk(214, 68, 28, 7)
	wolk(112, 74, 20, 2)
	verte("heuvels/ver", 104, 26, {"nevel": 0.34, "zaad": 11, "schuif": 24})
	verte("heuvels/velden", 110, 20, {"nevel": 0.14, "zaad": 5, "schuif": 70})
	verte("bos", 114, 11, {"zaad": 6, "schuif": 12, "nevel": 0.12})
	# --- de grond: de dijk, het water, onze oever
	grond("gras", 116)
	verhoog(strook(vv([[-60, 122], [330, 119]]), 6), 14, 12.0)
	var rand: Array = []
	for x in range(-60, 340, 10): rand.append(v(x, Tex.achter_y(x)))
	for x in range(330, -70, -10): rand.append(v(x, Tex.voor_y(x)))
	water(veelhoek(rand), {"diep": 5, "soort": "eigen/beek", "oever": "zand/nat", "oeverbreed": 3.0})
	pad(vv([[300, 322], [250, 320], [200, 312], [160, 296], [112, 286], [104, 262]]), 19, "aarde/pad", {"rafel": 0.5})
	pad(vv([[116, 158], [150, 151], [206, 146], [240, 137], [262, 122], [290, 110]]), 11, "aarde/pad", {"rafel": 0.5})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 130, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein"], overal(), 26, {"op": ["gras"], "groep": 4})
	strooi(["klokje"], overal(), 10, {"op": ["gras"], "groep": 3, "zaad": 6})
	strooi(["kiezel", "kiezels"], overal(), 14, {"op": ["zand", "aarde"]})
	na_grond(_licht)
	# --- ver weg: het perron
	ver("klok", Vector2(196, 112), {"licht": avond})
	var r := v(163, 97)                                  # uit de schoorsteen van de loc, en niet uit een dak
	ding("rook", "rook", r[0], r[1], 4, {"ms": 420, "ver": true, "blok": false, "schaduw": false, "y": 0})
	# --- het water beweegt
	Water.beweeg(self, {"soort": "beek", "stroom": 1, "dicht": 30, "ms": 420})
	# --- de drie rijen
	for n in ["door", "val", "over"]:
		plat("rij_" + n, "rij", 1, {"p": {"soort": n}})
		verschoven("rij_" + n, "rij_%s#0" % n, Vector2i.ZERO)
	for k in 4: beeldje("over#%d" % k, "rij", {"soort": "over", "beeld": k})
	plat("woorden", "woorden")
	dingen[-1]["als"] = ["niet", "woorden_thuis"]
	platen["leeg"] = Mijn.Oud.niets()
	los("waad", "niets", KNIE, 1, {"blok": false, "d": 14, "als": "waad_uit"})
	dingen[-1]["y"] = 2                                        # zo komt het water tot zijn knieen
	for k in 4: beeldje("door#%d" % k, "waad", {"beeld": k})
	los("plons", "niets", LEEG, 1, {"blok": false, "d": 16, "als": "plons_uit"})
	for k in 4: beeldje("val#%d" % k, "plons", {"beeld": k})
	los("kopsteen", "niets", Vector2(148, 151), 1, {"blok": false, "d": 6, "als": "kopsteen_uit"})
	dingen[-1]["y"] = 22
	beeldje("kopsteen", "kopsteen")
	# de weg over de stenen is dicht tot het kind een rij las
	var m := v(106, 212)
	dingen.append({"id": "dicht", "plaat": "leeg", "x": m[0], "z": m[1], "y": 0, "d": 0, "ver": true, "beeld": ["leeg"], "ms": 300, "lus": false, "als": ["niet", "beek_over"], "blok": [m[0] - 20, m[1] - 20, m[0] + 20, m[1] + 20]})
	los("kiezels", "kiezels", Vector2(214, 143), 1, {"blok": false, "d": -14})
	dingen[-1]["als"] = ["niet", "woorden_thuis"]
	# --- de wilg
	var w := v(WILG.x, WILG.y)
	zet("wilg_stam", w[0], w[1], {"schaduw": false, "blok": false, "los": false, "y": 0, "spiegel": false})
	schaduw(WILG, 5.0, 40)
	los("lok_a", "lok", Vector2(96, 112), 4, {"ms": 460, "blok": false, "p": {"lijst": [[-14, -10, 34, 2], [-9, -8, 42, 1], [-4, -4, 38, 0], [2, -6, 46, 1], [7, 0, 40, 0], [12, 4, 34, 0]]}})
	los("lok_b", "lok", Vector2(8, 128), 4, {"ms": 520, "blok": false, "p": {"lijst": [[-8, -8, 78, 3], [-3, -4, 92, 2], [2, -10, 80, 3], [7, -4, 70, 2]]}})
	los("wilg", "wilg", TAK, 4, {"ms": 480, "blok": false})
	dingen[-1]["loop"] = v(68, 278)
	for k in range(4, 12): beeldje("wilg#%d" % k, "wilg", {"beeld": k})
	# --- links voor
	los("steen", "steen", Vector2(30, 330), 1)
	schaduw(Vector2(30, 330), 5.0, 8)
	los("deegje", "niets", Vector2(30, 330), 1, {"als": "deegje_weg", "d": 4, "blok": false})
	dingen[-1]["y"] = 5
	for k in 3: beeldje("deegje#%d" % k, "deegje", {"beeld": k})
	los("bord", "bord", Vector2(72, 338), 1, {"p": {"stand": "vol"}})
	schaduw(Vector2(72, 338), 1.4, 12)
	verschoven("bord", "bord#0", Vector2i.ZERO)
	beeldje("bord_kras", "bord", {"stand": "kras"})
	for k in 2: beeldje("bord_los#%d" % k, "bord", {"stand": "los", "beeld": k})
	# --- rechts
	los("riet", "riet", Vector2(250, 250), 4, {"ms": 360, "blok": false, "p": {"zaad": 3}})
	for k in range(4, 7): beeldje("riet#%d" % k, "riet", {"beeld": k, "zaad": 3})
	los("eend", "eend", Vector2(240, 244), 1, {"blok": false, "lus": false, "d": 6})
	for k in 6: beeldje("eend#%d" % k, "eend", {"beeld": k})
	los("vis", "vis", Vector2(229, 182), 1, {"blok": false, "lus": false})
	for k in 9: beeldje("vis#%d" % k, "vis", {"beeld": k})
	los("hoopje", "hoopje", Vector2(212, 284), 1)
	schaduw(Vector2(212, 284), 4.0, 4)
	for k in 4: beeldje("hoopje_puf#%d" % k, "hoopje", {"beeld": k})
	los("stapels", "stapels", Vector2(248, 278), 1)
	dingen[-1]["als"] = ["niet", "woorden_thuis"]
	los("libel", "libel", Vector2(132, 232), 2, {"ms": 80, "blok": false, "d": 20})
	dingen[-1]["y"] = 12
	# --- helemaal vooraan
	vooraan("pol", 6, 356, {"breed": 42, "hoog": 34, "zaad": 3, "bloem": Palet.BLAUW})
	vooraan("pol", 258, 358, {"breed": 36, "hoog": 30, "zaad": 8, "bloem": Palet.ROZE})
	lichtjes.append([Vector2i(216, 82), 34, Palet.LICHT_D])

## Zonnevlekken door het blad op onze oever, en het sleepspoor van de zak: van het hoopje naar het water.
func _licht() -> void:
	for y in range(250, 360):
		for x in 150:
			if _laag[y * b + x] != GROND: continue
			var s := smoothstep(150.0, 60.0, x + absf(y - 285.0) * 0.9)
			if s < 0.15: continue
			var n := Ruis.wolk(x, y * 2.0, 13.0, 7)
			var groen := Color.hex((_kl[y * b + x] << 8) | 255)
			if n < 0.42 + 0.20 * s: punt(x, y, Color("#5B7F92") if groen.g > groen.r else Color("#B98F74"), 0.20 if groen.g > groen.r else 0.13)
			elif n > 0.66: punt(x, y, Color("#FFF7C8"), 0.26)
	# het sleepspoor: een platgetrokken baan door het gras, met korrels zand
	for i in 90:
		var t := i / 89.0
		var q := Vector2(lerpf(200, 176, t), lerpf(284, 261, t) + sin(t * PI) * 7.0)
		for z in range(-4, 5):
			var r := Ruis.punt(int(q.x) + z, int(q.y), 9)
			var k: Color = Palet.WEI[1]
			if absi(z) == 4:
				if r < 0.6: continue
				k = Palet.GRAS[5]
			elif r < 0.24: k = Palet.AARDE[1]
			elif r > 0.8 or absi(z) == 3: k = Palet.WEI[3]
			punt(int(q.x) + z, int(q.y), k, 0.85)
	# de dijk: een lichte kruin en een helling in de schaduw, met grassprieten
	for x in b:
		var top := 0
		while top < h and _laag[top * b + x] != GROND: top += 1
		var tot := top + 12 + int(3.0 * Ruis.vlek(x, 3.0, 9.0, 4))
		for y in range(top + 3, tot):
			var i := y * b + x
			if _laag[i] != GROND or Color.hex((_kl[i] << 8) | 255).g < Color.hex((_kl[i] << 8) | 255).r: continue
			punt(x, y, Palet.GRAS[5] if Ruis.punt(x, y / 4, 3) < 0.3 else Palet.GRAS[4], 0.62 * (1.0 - 0.5 * float(y - top) / 15.0))
