# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De viersprong: midden in het rijpe koren kruisen vier zandpaden, en er staat een bosje palen met samen honderd pijlen. Op geen enkele staat een woord.
## Alles is in pixels gezet (`v`). De plek heeft twee standen: tot `woorden_thuis` is elke pijl leeg, daarna liggen de losse lagen `woorden_*` erop.
## De hoogste paal draait (pijlen_draai, met palen_l_draai, palen_r_draai en palen_a_draai erbij) en wijst daarna met twee pijlen omlaag (pijlen_om).
const Tex := preload("res://plekken/viersprong/texturen.gd")
const Mijn := preload("res://plekken/viersprong/modellen.gd")
const Zes := preload("res://erbij6/_modellen.gd")
const O := Vector2i(135, 96)

const PAAL := Vector2(142, 214)
const LINKS := Vector2(80, 198)               ## de voorste palen van de twee groepen
const RECHTS := Vector2(228, 184)
const ACHTER := Vector2(140, 172)
const TOUW := Vector2(182, 176)
const MOLEN := Vector2(25, 132)

## Van pixel naar voxel op de vlakke grond.
static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))

static func schuil(id_: String, px: float, py: float, achter := "") -> Dictionary:
	var q := v(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter}

static func b_(naam: String, rij: Array) -> Array:
	return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	var rond := [{"beeld": "pijlen_draai#0", "ms": 170}, {"beeld": "pijlen_draai#1", "ms": 170}, {"beeld": "pijlen_draai#2", "ms": 170}, {"beeld": "pijlen_draai#3", "ms": 170}]
	return {
		"naam": "De viersprong", "gebied": "heuvels", "geluid": "wind", "avond": true,
		"vloer": vv([[2, 230], [44, 230], [70, 216], [100, 206], [130, 206], [174, 204], [204, 206], [236, 200], [268, 196], [268, 216], [244, 222], [236, 240], [238, 268], [226, 290], [206, 304], [174, 314], [168, 348], [110, 348], [108, 320], [70, 316], [58, 298], [44, 274], [36, 256], [2, 252]]),
		"staan": {"speler": v(120, 276) + [0], "maatje": v(168, 292) + [3], "gast": v(216, 264) + [3], "hoop": v(74, 308) + [3], "tast": v(40, 236) + [0], "gast2": v(98, 208) + [0]},
		"uitgangen": [
			{"id": "markt", "naar": "markt_wit", "vlak": [110, 322, 58, 38], "loop": v(139, 344), "richting": "voor"},
			{"id": "molen", "naar": "molen_feest", "vlak": [0, 220, 36, 44], "loop": v(18, 242), "richting": "links"},
			{"id": "beek", "naar": "beek", "vlak": [234, 188, 36, 44], "loop": v(252, 210), "richting": "rechts"}],
		"grapjes": [
			{"id": "paal", "ding": "paal", "geluid": "kraak", "zin": "Ik wijs overal heen. Dan klopt er altijd één.",
				"doet": rond + [{"beeld": "pijlen_om", "ms": 100}],
				"derde_zin": "Draai mij nog eens. Ik word er vrolijk van.",
				"derde": rond + rond + rond + [{"beeld": "pijlen_om", "ms": 100}, {"schud": 2}]},
			{"id": "kraai", "ding": "kraai", "geluid": "vleugels", "zin": "Kra! Waar is het feest? Ik vlieg maar rond.",
				"doet": b_("kraai", [[3, 400], [2, 600], [0, 500], [2, 600], [3, 500], [0, 100]]),
				"derde_zin": "Kra! Ik neem een pijl mee. Voor mijn nest.",
				"derde": b_("kraai", [[3, 500], [4, 260], [5, 260], [6, 260], [7, 260], [8, 1500], [4, 220], [0, 100]])},
			{"id": "pijl_op", "ding": "pijl_op", "geluid": "piep", "zin": "Ik wijs omhoog. Daar hangt een bed.",
				"doet": b_("pijl_op", [[1, 300], [0, 200], [1, 300], [2, 2600], [0, 100]]),
				"derde_zin": "Zie je wel? Ik had gelijk. Dag bed!",
				"derde": b_("pijl_op", [[1, 250], [3, 420], [4, 420], [5, 420], [6, 420], [7, 420], [0, 100]])},
			{"id": "pijl_plat", "ding": "pijl_plat", "geluid": "kraak", "zin": "Ik lig. Dus ik wijs naar een mier.",
				"doet": [{"schud": 1}] + b_("pijl_plat", [[1, 900], [0, 100]]),
				"derde_zin": "Dank je. Ik zocht de weg naar huis.",
				"derde": b_("pijl_plat", [[1, 340], [2, 340], [3, 340], [4, 340], [5, 340], [6, 260], [5, 260], [6, 260], [5, 500], [0, 100]])},
			{"id": "koren", "ding": "koren", "geluid": "ritsel", "zin": "Sst! Wij zijn koren. Wij wuiven naar iedereen.",
				"doet": b_("koren", [[1, 160], [2, 220], [1, 160], [0, 160], [1, 160], [2, 220], [1, 160], [0, 100]]),
				"derde_zin": "Mmm. Mijn wangen zitten vol. Zeg jij maar dag.",
				"derde": b_("koren", [[4, 400], [5, 700], [6, 220], [5, 220], [6, 220], [5, 220], [6, 220], [5, 600], [7, 600], [5, 300], [4, 260], [0, 100]])},
			{"id": "mijlpaal", "ding": "mijlpaal", "geluid": "klop", "zin": "Hier stond hoe ver het is. Nu is alles dichtbij.",
				"doet": [{"hop": 2}, {"wacht": 300}, {"hop": 2}],
				"derde_zin": "Ver? Ik spring het in één keer. Dag!",
				"derde": b_("mijlpaal", [[1, 1100], [2, 300], [3, 240], [4, 240], [0, 500]])}],
		"verstop": [
			schuil("achter_de_paal", 160, 204),
			schuil("bij_het_hoopje", 24, 322),
			schuil("in_het_koren", 38, 268),
			schuil("bij_de_mijlpaal", 256, 296),
			schuil("onder_de_pijl", 104, 330),
			schuil("bij_het_touw", 206, 188)]}

# ------------------------------------------------------------------ hulpjes

func los(id_: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(id_, naam, w[0], w[1], beeld, {"als": id_, "schaduw": false}.merged(op, true))

## De slagschaduw en het blok van iets dat plat getekend is.
func schaduw(q: Vector2, r: float, hoog: float, blok_ := true) -> void:
	var w := v(q.x, q.y)
	_schaduw_en_blok("zuil", w[0], w[1], {"blok": blok_}, {"r": r, "h": int(hoog)})

func ver(naam: String, q: Vector2, p := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], {"ver": true, "schaduw": false, "blok": false, "p": p})

func _punt(x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	_kl[y * b + x] = Art.rgb(k)
	if _laag[y * b + x] == LUCHT: _laag[y * b + x] = VERTE

func bouw() -> void:
	tint = Vector3(0.90, 0.79, 0.86)
	maat(270, 360, O)
	lucht([Color("#83C3EC"), Color("#95CDF0"), Color("#AAD9F3"), Color("#C1E4F4"), Color("#D8EDEF"), Color("#EDF2E0"), Color("#FBF0D2")], 122, {"zon": Vector2i(206, 34), "maan": Vector2i(206, 34)})
	wolk(94, 34, 46, 5)
	wolk(250, 66, 34, 9)
	wolk(120, 70, 22, 3)
	_verte()
	grond("eigen/zand", Tex.EINDER)
	var koren := _stof("eigen/koren")
	for x in range(_x0, _x0 + _nx): for z in range(_z0, _z0 + _nz):
		var q := pixel(x, z)
		if _mt[_i(x, z)] >= 0 and Tex.zand(q.x, q.y) > 3.0: _mt[_i(x, z)] = koren
	na_grond(_veld)
	# --- ver weg
	ver("wilgen", Vector2(243, 126))
	ver("vuurtoren", Vector2(188, 117), {"licht": avond})
	var m := v(MOLEN.x, MOLEN.y)
	ding("molen_ver", "molen", m[0], m[1], 3, {"ms": 520, "ver": true, "blok": false, "schaduw": false, "p": {"licht": avond}})
	# --- de wind over het veld
	var nul := {"ver": true, "blok": false, "schaduw": false, "ms": 420}
	ding("golf_l", "golf", 0, 0, 4, nul.merged({"als": "golf_l", "p": {"vak": Rect2i(0, 146, 112, 80)}}))
	ding("golf_r", "golf", 0, 0, 4, nul.merged({"als": "golf_r", "p": {"vak": Rect2i(204, 146, 66, 60)}}))
	ding("golf_v", "golf", 0, 0, 4, nul.merged({"als": "golf_v", "p": {"vak": Rect2i(216, 220, 54, 140)}}))
	# --- de palen
	los("palen_a", "palen", ACHTER, 1, {"p": {"groep": "achter"}, "blok": false})
	los("zeeweg", "zeeweg", TOUW, 1, {"blok": false})
	los("palen_l", "palen", LINKS, 1, {"p": {"groep": "links"}, "blok": false})
	los("palen_r", "palen", RECHTS, 1, {"p": {"groep": "rechts"}, "blok": false})
	los("paal", "paal", PAAL, 1)
	dingen[-1]["loop"] = v(112, 246)                       # links ervoor: rechts liggen straks de twee stenen, die moet je kunnen zien
	schaduw(PAAL, 3.0, 54)
	schaduw(TOUW + Vector2(-23, 2), 1.0, 12, false)
	schaduw(TOUW + Vector2(23, 0), 1.0, 12, false)
	for k in 4:
		beeldje("pijlen_draai#%d" % k, "paal", {"beeld": k + 1})
		for q in [["palen_l", "links"], ["palen_r", "rechts"], ["palen_a", "achter"]]: beeldje("%s_draai#%d" % [q[0], k], "palen", {"groep": q[1], "beeld": k + 1})
	beeldje("pijlen_om", "paal", {"om": true})
	# de woorden: alleen als ze weer thuis zijn
	for q in [["paal", "paal", {"om": true}, PAAL], ["l", "palen", {"groep": "links"}, LINKS], ["r", "palen", {"groep": "rechts"}, RECHTS], ["a", "palen", {"groep": "achter"}, ACHTER], ["zee", "zeeweg", {}, TOUW], ["plat", "pijl_plat", {}, Vector2(78, 336)]]:
		los("woorden_" + q[0], "woorden", q[3], 1, {"p": {"van": q[1], "p": q[2]}, "d": 0.5, "blok": false})
		dingen[-1]["als"] = "woorden_thuis"
	los("kraai", "kraai", PAAL + Vector2(-3, -130 + 0), 1, {"blok": false})
	var top := v(PAAL.x, PAAL.y)
	dingen[-1].merge({"x": top[0], "z": top[1], "y": 60, "d": 1}, true)
	dingen[-1].merge({"beeld": ["kraai#0", "kraai#0", "kraai#0", "kraai#1", "kraai#0", "kraai#0", "kraai#2", "kraai#2", "kraai#1"], "plaat": "kraai#0", "lus": true, "ms": 620}, true)
	for k in 9: beeldje("kraai#%d" % k, "kraai", {"beeld": k})
	platen.erase("kraai")
	# --- links voor
	los("koren", "koren", Vector2(20, 290), 4, {"ms": 460, "blok": false})
	for k in range(4, 8): beeldje("koren#%d" % k, "koren", {"beeld": k})
	los("hoopje", "hoopje", Vector2(44, 312), 1)
	schaduw(Vector2(44, 312), 4.0, 4)
	for k in 4: beeldje("hoopje_puf#%d" % k, "hoopje", {"beeld": k})
	los("pijl_op", "pijl_op", LINKS + Vector2(-10, 1), 1, {"blok": false, "lus": false})
	dingen[-1]["y"] = 53
	for k in 8: beeldje("pijl_op#%d" % k, "pijl_op", {"beeld": k})
	los("pijl_plat", "pijl_plat", Vector2(78, 336), 1)
	for k in 7: beeldje("pijl_plat#%d" % k, "pijl_plat", {"beeld": k})
	# --- rechts
	los("spoorstenen", "stenen", Vector2(180, 203), 1, {"d": -4, "blok": false, "p": {"lijst": Zes.TWEE}})
	los("kiezels", "kiezels", Vector2(176, 227), 1, {"d": -14, "blok": false})
	dingen[-1]["als"] = ["niet", "woorden_thuis"]
	los("mijlpaal", "mijlpaal", Vector2(240, 320), 1)
	schaduw(Vector2(240, 320), 5.0, 8)
	for k in 5: beeldje("mijlpaal#%d" % k, "mijlpaal", {"beeld": k})
	los("deegje", "niets", Vector2(240, 320), 1, {"als": "deegje_weg", "d": 4, "blok": false})
	dingen[-1]["y"] = 5
	for k in 3: beeldje("deegje#%d" % k, "deegje", {"beeld": k})
	los("bord", "bord", Vector2(194, 332), 1, {"p": {"stand": "vol"}})
	schaduw(Vector2(194, 332), 1.4, 12)
	for n in ["bord", "paal", "palen_l", "palen_r", "palen_a"]: verschoven(n, n + "#0", Vector2i.ZERO)
	beeldje("bord_kras", "bord", {"stand": "kras"})
	for k in 2: beeldje("bord_los#%d" % k, "bord", {"stand": "los", "beeld": k})
	los("vlinder", "vlinder", Vector2(246, 262), 2, {"ms": 190, "d": 30, "blok": false})
	dingen[-1]["y"] = 22
	vooraan("pol", 6, 372, {"rx": 34.0, "ry": 5.0, "h": 32, "zaad": 5})
	vooraan("pol", 262, 374, {"rx": 30.0, "ry": 5.0, "h": 30, "zaad": 8})
	lichtje_px(MOLEN.x, MOLEN.y - 38, 60)

func lichtje_px(px: float, py: float, straal: int, kleur := Palet.LICHT_D) -> void:
	lichtjes.append([Vector2i(int(px), int(py)), straal, kleur])

## De zee met de vuurtoren, en links en rechts daarvan zachte heuvels.
func _verte() -> void:
	var zee := [Color("#A9DBE6"), Color("#93CFE0"), Color("#7FC2D8")]
	for y in range(108, 122):
		for x in range(140, 236):
			var k: Color = zee[clampi((y - 108) / 4, 0, 2)]
			if y > 108 and Ruis.punt(x / 5, y, 4) < 0.16: k = Color("#D3F0F0")
			_punt(x, y, k)
	var ver_ := [Color("#C9DDC6"), Color("#B9D3B4")]
	var dicht := [Color("#D8DFA4"), Color("#C6D394")]
	for x in b:
		var opzij := clampf((absf(x - 194.0) - 16.0) / 60.0, 0.0, 1.0)
		var h1 := int(20.0 * smoothstep(0.0, 1.0, opzij) * (0.72 + 0.5 * Ruis.vlek(x, 0.0, 40.0, 3)))
		var h2 := int(12.0 * smoothstep(0.0, 1.0, opzij) * (0.5 + 0.9 * Ruis.vlek(x, 9.0, 24.0, 8)))
		for y in h1: _punt(x, 121 - y, ver_[0 if y > h1 - 4 else 1])
		for y in h2: _punt(x, 121 - y, dicht[0 if y > h2 - 3 else 1])

## Het hele veld, aar voor aar, van ver naar dichtbij; dan bloemen langs de kant en het spoor van de zak.
func _veld() -> void:
	var zet_ := func(x: int, y: int, k: Color) -> void: _punt(x, y, k)
	for i in 46:                                            # het sleepspoor: van het pad van de markt naar het hoopje
		var t := i / 45.0
		var q := Vector2(lerpf(134, 52, t), lerpf(318, 309, t) - sin(t * PI) * 16.0)
		for z in [[0, 0], [1, 0], [0, 1], [1, 1]]: if Ruis.punt(i, 2, 3) > 0.2: _punt(int(q.x) + z[0], int(q.y) + z[1], Tex.Z[3 if z[1] else 4])
		if i % 3 == 0: _punt(int(q.x), int(q.y) + 3, Tex.Z[0])
	for q: Array in Tex.veld(Rect2i(-6, Tex.EINDER, 284, 270)):
		Tex.halm(zet_, q[0], q[1], q[2], q[3], q[4])
		var r := Ruis.punt(q[0], q[1], 31)
		var af := Tex.zand(q[0], q[1])
		if q[2] > 12 and af < 13.0 and r < 0.075:           # korenbloemen, en een enkele klaproos
			var kl: Array = [Palet.BLAUW[2], Palet.BLAUW[3]] if r < 0.055 else [Palet.ROOD[1], Palet.ROOD[2]]
			var x: int = q[0] + 1
			var y: int = q[1] - q[2] + 6
			for z in [[0, 0, 0], [1, 0, 0], [-1, 0, 1], [0, -1, 0], [1, -1, 0], [0, 1, 1]]: _punt(x + z[0], y + z[1], kl[z[2]])
