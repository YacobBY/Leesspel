# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Boven het dal: je bed hangt aan vijf vliegers, en onder je ligt het hele dal als een gebreide lappendeken. Hier loopt niemand: de vloer is twee losse vakjes,
## een onder de speler en een onder het maatje, dus elke weg is leeg en iedereen blijft zitten. Een staplek ligt op zijn eigen pixel (hoogte 1), en alles waar
## iemand op zit is een vlakke laag, dus een figuur staat er altijd voor. Wat waar ligt op de deken: dal.gd. De namen van alle beelden staan bij `_lagen`.
const M := preload("res://plekken/vliegers/modellen.gd")
const Dal := preload("res://plekken/vliegers/dal.gd")
const O := M.O

const ZIT := Vector2(137, 164)                ## de speler, op de deken
const KUSSEN := Vector2(109, 146)             ## Komma, op het kussen
const TJILP := Vector2(208, 170)
const REN := [Vector2(120, 278), Vector2(165, 281)]      ## het paadje waar Flap heen en weer rent

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]
static func hoog(q: Vector2, kant: int) -> Array: return v(q.x, q.y + 2) + [kant, 1, 60]
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})
static func wip(wie: String, q: Vector2, kant: int, rij: Array) -> Array: return rij.map(func(r): return {"zit": wie, "x": q.x, "y": q.y + r[0], "houding": "blij", "kijkt": kant, "wacht": r[1]})

func gegevens() -> Dictionary:
	var a := v(ZIT.x, ZIT.y + 2)
	var k := v(KUSSEN.x, KUSSEN.y + 2)
	var s := func(naam: String, px: float, py: float) -> Dictionary:
		var q := v(px, py)
		return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": ""}
	# de ballon van de lifter hangt met `mond` onder het bed: anders zie je hem er niet op springen
	return {
		"naam": "Boven het dal", "gebied": "hoog", "geluid": "wind", "avond": false, "vast": true,
		# twee losse vakjes met een draad van niets ertussen: zie boven
		"vloer": _vakjes(a, k),
		"staan": {"speler": hoog(ZIT, 0), "maatje": hoog(KUSSEN, 0), "bed": hoog(ZIT, 0), "kussen": hoog(KUSSEN, 0), "gast": hoog(TJILP, 3), "wolk": hoog(M.WOLK + Vector2(1, 3), 0)},
		"eigen_zit": ["speler", "maatje", "bed", "kussen", "gast", "wolk"],
		"bij": {"gast": a, "wolk": a},
		"uitgangen": [{"id": "lijn", "naar": "markt_wit", "vlak": [124, 192, 40, 42], "loop": a, "richting": "voor"}],
		"grapjes": [
			{"id": "vlieger", "ding": "vlieger", "vlak": [4, 14, 262, 74], "geluid": "zwiep", "zin": "Wij dragen een bed. Dat deden wij nog nooit.",
				"doet": b_("vlieger", [[1, 130], [3, 130], [5, 130], [1, 130], [3, 130], [5, 130], [0, 400]]),
				"derde_zin": "Ik ben een vis. Ik zwem in de lucht.",
				"derde": [{"beeld": "vlieger_bel#0", "ms": 500}, {"geluid": "plop"}, {"beeld": "vlieger_bel#1", "ms": 300}, {"beeld": "vlieger_bel#2", "ms": 420}, {"beeld": "vlieger_bel#3", "ms": 500}, {"beeld": "vlieger_bel#4", "ms": 700}, {"geluid": "plop"}, {"deeltjes": "druppel"}, {"beeld": "vlieger#0", "ms": 200}]},
			{"id": "vogel", "ding": "vogel", "mond": [170, 46, 24, 136], "geluid": "tjilp", "zin": "Ik lift mee. Vliegen is zo veel werk.",
				"doet": b_("vogel", [[2, 500], [0, 200], [3, 220], [0, 160], [3, 220], [0, 900], [1, 180], [0, 100]]),
				"derde_zin": "Hop! Even schommelen. Houd je tas vast, muis!",
				"derde": [{"beeld": "vogel#4", "ms": 120}, {"schuif": [-18, -8], "ms": 220}, {"beeld": "vogel#5", "ms": 60}, {"schuif": [-22, 75], "ms": 320}, {"geluid": "boing"}, {"beeld": "vogel#6", "ms": 60}]
					+ wip("maatje", KUSSEN, 0, [[-5, 80], [-9, 90], [-5, 80], [2, 110]]) + wip("speler", ZIT, 0, [[-4, 80], [-7, 90], [-3, 80], [2, 110], [0, 80]])
					+ [{"beeld": "vogel#3", "ms": 260}, {"beeld": "vogel#0", "ms": 900}, {"zit": "speler", "wacht": 40}, {"zit": "maatje", "wacht": 40}, {"beeld": "vogel#4", "ms": 60}, {"schuif": [40, -67], "ms": 420}, {"terug": true}]},
			{"id": "flapje", "ding": "flapje", "vlak": [112, 262, 62, 24], "geluid": "bel", "zin": "Post! Voor wie? Voor iedereen!",
				"doet": b_("flapje", [[4, 200], [5, 200], [4, 200], [5, 200], [4, 200], [5, 900]]),
				"derde_zin": "Kijk! Wit. Wit. Ook wit. Er staat geen naam meer op.",
				"derde": [{"beeld": "flapje#4", "ms": 300}, {"geluid": "zwiep"}] + b_("flapje", [[6, 260], [7, 260], [6, 260], [7, 260], [6, 260], [7, 900]])},
			{"id": "toren", "ding": "toren", "geluid": "toeter", "doet": b_("toren", [[1, 420], [0, 200], [2, 420], [0, 200], [1, 420], [0, 200], [2, 420], [0, 100]])},
			{"id": "drijfwolk", "ding": "drijfwolk", "geluid": "wind", "doet": [{"schuif": [10, 0], "ms": 700}, {"deeltjes": "druppel"}, {"wacht": 500}, {"schuif": [-10, 0], "ms": 900}]}],
		# hier ligt niets: de plek verdwijnt als het feest begint. Vier plekjes omdat elke plek ze heeft
		"verstop": [s.call("op_het_bed", 154, 170), s.call("op_de_wolk", 66, 166), s.call("bij_tjilp", 226, 172), s.call("aan_de_staart", 84, 268)]}

static func _vakjes(a: Array, k: Array) -> Array:
	return [[a[0] - 0.5, a[1] - 0.5], [a[0] + 0.5, a[1] - 0.5], [a[0] + 0.5, a[1] + 0.5], [a[0] - 0.5, a[1] + 0.5], [a[0] - 0.5, a[1] - 0.5],
		[k[0] - 0.5, k[1] - 0.5], [k[0] + 0.5, k[1] - 0.5], [k[0] + 0.5, k[1] + 0.5], [k[0] - 0.5, k[1] + 0.5], [k[0] - 0.5, k[1] - 0.5]]

func bouw() -> void:
	maat(270, 360, O)
	_lucht()
	_dal()
	_lagen()

## De losse lagen, van achter naar voren (alles vlak, dus onder de figuren). Tussen haakjes: een toestand die het verhaal aanzet.
##   spoor     spoor#0 (tot de markt) | spoor#1 | #2 | #3 | spoor#4 (tot in de tunnel)
##   vlakjes   vlakjes#0 (alle zeven wit) | #1 .. #7 (zoveel kregen hun kleur terug, van de markt tot de wagon)
##   krasje    krasje | krasje_twee          bord_a .. bord_d   bord_a | bord_a_heel ...
##   omlaag    leeg | omlaag#0 .. #3         lijn               lijn
func _lagen() -> void:
	platen["leeg"] = M.leeg()
	_laag_("glinster", "glinster", 4, {"ms": 420})
	_laag_("spoor", "spoor", 5, {"lus": false})
	_laag_("vlakjes", "vlakjes", 8, {"lus": false})
	_laag_("wieken", "wieken", 6, {"ms": 260})
	_flapje()
	_op("drijfwolk", "drijfwolk", 26, 202, 1, {"deint": 1, "ms": 900})
	_op("drijfwolk2", "drijfwolk", 184, 206, 1, {"deint": 1, "ms": 1100, "als": "drijfwolk2", "p": {"soort": 1}})
	_op("zeilboot", "zeilboot", 226, 150, 1, {"deint": 1, "ms": 700})
	_laag_("toren", "toren", 3, {"lus": false})
	_laag_("lijn", "lijn", 1)
	_laag_("staart", "staart", 4, {"ms": 420})
	for i in 4:
		var n: String = "bord_" + "abcd"[i]
		_laag_(n, "bord", 1, {"als": n, "p": {"nr": i}})
		verschoven(n, n + "#0", Vector2i.ZERO)
		beeldje(n + "_heel", "bord", {"nr": i, "heel": true})
		dingen[-1]["loop"] = v(ZIT.x, ZIT.y + 2)
	_laag_("wolk", "wolk", 1)
	_laag_("puf", "puf", 4, {"ms": 700})
	_laag_("vlieger", "vliegers", 6, {"als": "vlieger", "ms": 380})
	for k in 5: beeldje("vlieger_bel#%d" % k, "vliegers", {"bel": k + 1})
	# de lifter springt straks voor de speler langs op het bed: hij hoort dus voor de figuren
	_op("vogel", "lifter", M.LIFT.x, M.LIFT.y, 2, {"als": "vogel", "ms": 1500, "ver": false, "d": 390})
	for k in range(2, 7): beeldje("vogel#%d" % k, "lifter", {"beeld": k})
	_laag_("mouw", "mouw", 4, {"ms": 260})
	_op("bed", "bed", M.BED.x, M.BED.y, 3, {"lus": false})
	_op("krasje", "krasje", M.BED.x, M.BED.y, 1, {"als": "krasje"})
	verschoven("krasje", "krasje#0", Vector2i.ZERO)
	beeldje("krasje_twee", "krasje", {"twee": true})
	_laag_("touwen", "touwen", 1)
	dingen.append({"id": "omlaag", "plaat": "leeg", "x": 0, "z": 0, "y": 0, "d": 0, "ver": true, "beeld": ["leeg"], "ms": 300, "lus": false})
	for k in 4: beeldje("omlaag#%d" % k, "omlaag", {"beeld": k})
	# de voorste rand van de wolk valt over Soes heen
	_laag_("wolk_voor", "wolk_voor", 1, {"ver": false, "d": 400})
	# waar je op het dal kunt tikken: een onzichtbaar ding met een vlak
	for q in [["p_markt", 118, 232, 46, 34], ["p_hoopje", 168, 246, 32, 24], ["p_viersprong", 206, 222, 46, 36], ["p_beek", 178, 276, 48, 32], ["p_perron", 88, 294, 56, 36], ["p_tunnel", 8, 266, 54, 36], ["p_molen", 212, 170, 54, 44], ["p_wagon", 22, 312, 54, 32]]:
		var m := v(q[1] + q[3] / 2.0, q[2] + q[4] / 2.0)
		dingen.append({"id": q[0], "plaat": "leeg", "x": m[0], "z": m[1], "y": 0, "d": 0, "ver": true, "beeld": ["leeg"], "ms": 300, "lus": false, "vlak": q.slice(1), "loop": v(ZIT.x, ZIT.y + 2)})
	for d in dingen: if d.id in ["spoor", "bed", "vlieger"]: d["loop"] = v(ZIT.x, ZIT.y + 2)

func _laag_(id_: String, naam: String, n: int, op := {}) -> void:
	ding(id_, naam, 0, 0, n, {"y": 0, "ver": true, "blok": false, "schaduw": false}.merged(op, true))
func _op(id_: String, naam: String, px: float, py: float, n: int, op := {}) -> void:
	var q := v(px, py)
	ding(id_, naam, q[0], q[1], n, {"y": 0, "ver": true, "blok": false, "schaduw": false, "spiegel": false}.merged(op, true))

## Flap rent heen en weer: twee beeldjes, telkens een stukje verder.
func _flapje() -> void:
	var m := (REN[0] + REN[1]) / 2.0
	_op("flapje", "flapje", m.x, m.y, 8, {"lus": false})
	var rij: Array = []
	for kant in 2:
		var n := 12
		for i in n:
			var q: Vector2 = REN[kant].lerp(REN[1 - kant], (i + 0.5) / n) - m
			var naam := "flapje_ren#%d" % (kant * n + i)
			verschoven(naam, "flapje#%d" % (kant * 2 + i % 2), Vector2i(q.round()))
			rij.append(naam)
	dingen[-1].merge({"beeld": rij, "plaat": rij[0], "lus": true, "ms": 170}, true)

# ------------------------------------------------------------------ lucht, zee en dal

func _lucht() -> void:
	lucht([Color("#86C3EE"), Color("#98CEF1"), Color("#ACD9F4"), Color("#C2E4F6"), Color("#D8EDF5"), Color("#EBF4EE"), Color("#FBF4E0"), Color("#FFECCB")], 158)
	# het lage ochtendlicht komt van rechts
	var m := Vector2(262, 122)
	for y in 158:
		for x in b:
			var d := Vector2(x - m.x, (y - m.y) * 1.25).length()
			var t := floorf(clampf(1.0 - d / 120.0, 0.0, 1.0) * 6.0 + (0.42 if (x + y) & 1 else 0.0)) / 6.0
			if t > 0.0: punt(x, y, Color("#FFF6D6"), minf(0.9, t))
	# de zee
	for y in range(143, 158):
		for x in b:
			punt(x, y, Color("#A9D8E8") if y < 146 else (Color("#94CBE0") if posmod(x + y * 7, 13) > 3 else Color("#BFE4EE")), 0.94)
			_laag[y * b + x] = VERTE
	# de witte berg
	for y in range(104, 158):
		for x in range(118, 226):
			var top := 106.0 + absf(x - 176.0) * (0.92 if x < 176 else 0.80) + (Ruis.wolk(x, 3.0, 7.0, 2) - 0.5) * 7.0
			if y < top: continue
			var licht := x > 176 + (Ruis.wolk(x, y, 9.0, 8) - 0.5) * 14.0 + (y - 106) * 0.12
			var k := Color("#FFFFFF") if licht else Color("#D6DFF2")
			if y > top + 26 + Ruis.wolk(x, 1.0, 6.0, 4) * 14.0: k = Color("#C7D3EA") if licht else Color("#B4C1E0")
			punt(x, y, k, 0.93)
			_laag[y * b + x] = VERTE

func _dal() -> void:
	var rivier := Dal.glad(Dal.RIVIER)
	var paden: Array = Dal.PADEN.map(func(l): return Dal.glad(l, 5.0))
	var rails: Array = Dal.RAILS.map(func(l): return Dal.glad(l, 5.0))
	for x in b:
		var top := Dal.RAND - 1 - int(4.0 * Ruis.wolk(x, 0.0, 30.0, 12))
		for y in range(top, h):
			var k: Color = Dal.veld(x, y) if y >= Dal.RAND + 1 else Color("#DCE7D2")
			var q := Vector2(x, y)
			for l in paden:
				var d := Dal.af(q, l)
				if d < 2.8: k = Palet.ZAND[1] if posmod(x + y, 3) else Palet.ZAND[2]
				elif d < 3.8: k = k.lerp(Palet.ZAND[4], 0.5)
			for l in rails: k = _rail(q, l, k)
			var d := Dal.af(q, rivier)
			var br := 5.4 + 2.2 * clampf(q.x / 270.0, 0.0, 1.0)
			if d < br:
				k = Palet.WATER[3] if posmod(y * 2 + int(2.4 * sin(x * 0.45)), 7) > 1 else Palet.WATER[2]
				if d > br - 1.6: k = Palet.WATER[5]
				elif d > br - 2.8 and posmod(x, 4) < 2: k = Palet.WATER[1]
			elif d < br + 1.4: k = k.lerp(Palet.WEI[5], 0.45)
			punt(x, y, k)
			_laag[y * b + x] = VERTE
	# schaduw van de wolken, van het bed en van de vijf vliegers: zo zie je hoe hoog je hangt
	for s in [[30, 214, 34, 8], [98, 200, 22, 5], [176, 226, 20, 5], [228, 316, 30, 10]]: _schaduw(s)
	for q in [[18, 176, "bosje", {"z": 1}], [58, 172, "bosje", {}], [186, 168, "bosje", {"z": 2}], [112, 172, "bosje", {"z": 4}], [250, 164, "bosje", {"z": 3}],
		[10, 210, "boompje", {"r": 5.5}], [20, 213, "boompje", {"r": 4.5, "kleur": "geel"}], [52, 206, "boompje", {"r": 4.5}], [128, 208, "boompje", {"r": 4.5, "kleur": "geel"}], 
		[262, 238, "boompje", {"r": 5.5}], [254, 304, "boompje", {"r": 6.5}], [264, 310, "boompje", {"r": 5.5, "kleur": "geel"}], [168, 340, "boompje", {"r": 6.0}], [240, 330, "boompje", {"r": 6.0, "kleur": "geel"}], [100, 300, "boompje", {"r": 0.1}]]:
		if q[3].get("r", 5.0) > 1.0: _plak_op(_plaat(q[2], q[3]), Vector2(q[0], q[1]))
	for n in ["molen", "viersprong", "markt", "hoopje", "stapstenen", "tunnel", "perron", "wagon"]: _plak_op(_plaat(n, {}), Vector2(O))
	vooraan("wolk_onder", O.x, O.y)
	_plak_op(_plaat("hoopje", {"op": Dal.WAGON + Vector2(9, 3)}), Vector2(O))

func _rail(q: Vector2, l: Array, k: Color) -> Color:
	var beste := 99.0
	var kant := 0.0
	var langs := 0.0
	var som := 0.0
	for i in l.size() - 1:
		var a := Vector2(l[i][0], l[i][1])
		var c := Vector2(l[i + 1][0], l[i + 1][1])
		var p := Geometry2D.get_closest_point_to_segment(q, a, c)
		var d := q.distance_to(p)
		if d < beste:
			beste = d
			kant = (c - a).normalized().cross(q - p)
			langs = som + a.distance_to(p)
		som += a.distance_to(c)
	if beste > 4.6: return k
	if absf(absf(kant) - 2.4) < 0.62: return Palet.STEEN[4]
	if fposmod(langs, 4.0) < 1.8 and beste < 4.2: return Palet.HOUT[4]
	return k.lerp(Palet.STEEN[2], 0.45)

func _schaduw(s: Array) -> void:
	for y in range(s[1] - s[3], s[1] + s[3] + 1):
		for x in range(s[0] - s[2], s[0] + s[2] + 1):
			var r := Vector2(float(x - s[0]) / s[2], float(y - s[1]) / s[3]).length() + (Ruis.wolk(x, y, 7.0, 6) - 0.5) * 0.4
			if r < 0.9: punt(x, y, Color("#8A8FC6"), 0.24)

func _plak_op(pl: Art.Plaat, op: Vector2) -> void:
	# een zachte schaduw naar links, dan het speelgoed zelf
	var hoek := Vector2i(op) + Vector2i(pl.dx, pl.dy)
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			if c.a == 0.0: continue
			punt(hoek.x + x, hoek.y + y, c)
			if hoek.x + x >= 0 and hoek.x + x < b and hoek.y + y < h and hoek.y + y >= 0: _laag[(hoek.y + y) * b + hoek.x + x] = VERTE
