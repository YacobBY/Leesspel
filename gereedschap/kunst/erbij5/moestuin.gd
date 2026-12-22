# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De moestuin in aflevering 5: Knol schreef een bord bij de pan, en er is een letter weg. De sla leest de post mee.
const M := preload("res://erbij5/_modellen.gd")
const Tuin := preload("res://plekken/moestuin/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT

const WEG := []
const LEVEND := ["kookvuur", "sop", "sla5"]
const REGELS := {"winter": {"dun": {"soepbord": 0.5}}}
const VUUR := [60, 92]                      ## waar in aflevering 2 het muurtje kwam: vuur, pan en sop horen bij elkaar

static func tabel() -> Dictionary:
	return M.tabel().merged({"soepbord": soepbord, "kookvuur": kookvuur, "sop": sop, "sla5": sla5, "vuurvorm": vuurvorm, "bordvorm": bordvorm})

static func bouw(e) -> void:
	var q: Vector2 = e.v(112, 254)
	e.ding("soepbord", [["soepbord", "soepbord", {}], ["soepbord_hoed", "soepbord", {"hoed": true}], ["soepbord#1", "soepbord", {"glans": 1}], ["soepbord#2", "soepbord", {"glans": 2}]], q.x, q.y, {"atlas": "dal5", "schaduw": ["bordvorm"]})
	e.ding("kookvuur", [["kookvuur#0", "kookvuur", {"beeld": 0}], ["kookvuur#1", "kookvuur", {"beeld": 1}], ["kookvuur#2", "kookvuur", {"beeld": 2}]], VUUR[0], VUUR[1], {"lus": 3, "ms": 240, "gloed": true, "schaduw": ["vuurvorm"], "als": ["niet", ["dal", "dader", "knol"]]})
	e.ding("sop", [["sop#0", "sop", {"beeld": 0}], ["sop#1", "sop", {"beeld": 1}], ["sop#2", "sop", {"beeld": 2}]], VUUR[0], VUUR[1], {"lus": 3, "ms": 320, "d": 2, "schaduw": false, "als": ["en", "sop_gelezen", ["niet", "dag_klaar"]]})
	e.los("sla", [["sla_leest", "sla5", {}], ["sla_leest#1", "sla5", {"beeld": 1}], ["sla_leest#2", "sla5", {"beeld": 2}], ["sla_schuilt", "sla5", {"dak": true}], ["sla_schuilt#1", "sla5", {"dak": true, "beeld": 1}]])
	e.van("kikkers", "boem", ["boem/kop#0"], 72.4, 62.4, {"y": 18, "d": 2, "vlak": [135, 168, 40, 34], "als": ["en", ["lot", "water", "moestuin"], ["niet", "boem_mee"]]})
	q = e.v(226, 283)
	e.ding("brievenhoop", M.hoop(), q.x, q.y, {"schaduw": false, "als": ["niet", "dag_klaar"]})
	e.los_op(q.x, q.y, 0, [["brievenpap", "brievenpap"]])
	M.plas(e, 172, 279)

static func gegevens() -> Dictionary:
	return {
		"blok_ook": ["soepbord", "kookvuur"], "staan": {"gast2": [120, 124, 3]}, "niet_samen": ["plas", "sop", "boem", "muurtje"], "verstop_weg": ["bij_muur"],
		"toestanden": {
			"soepbord": [{"als": ["niet", "hoed_gekregen"], "beeld": "soepbord_hoed"}, {"beeld": "soepbord"}],
			"sla": [{"als": ["niet", "rijm_goed"], "beeld": "sla_leest"}, {"als": ["niet", "dag_klaar"], "beeld": "sla_schuilt"}],
			"brievenhoop": [{"als": "rijm_goed", "beeld": "brievenpap"}, {"beeld": "brievenhoop"}]},
		"grapjes": [
			M.hoopgrap(), M.plasgrap(),
			# drie kroppen met een brief: ze slaan samen een blad om
			{"id": "sla", "ding": "sla", "als": ["niet", "rijm_goed"], "geluid": "papier", "zin": "Sst! Wij lezen. Het wordt net spannend.",
				"doet": [{"beeld": "sla_leest#1", "ms": 500}, {"geluid": "papier"}, {"beeld": "sla_leest#2", "ms": 700}, {"beeld": "sla_leest#1", "ms": 400}, {"beeld": "sla_leest", "ms": 100}]}]}

const STANDEN := [
	{"naam": "Knol telt brieven", "met": ["kookvuur", "brievenhoop"], "beeld": {"sla": "sla_leest", "soepbord": "soepbord_hoed"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"]]},
	{"naam": "sop, en Krul komt", "met": ["muurtje", "sop", "brievenhoop", "boem"], "beeld": {"sla": "sla_leest"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"], ["leeuw", "gast2"]]},
	{"naam": "avond, dans in de regen", "avond": true, "nat": true, "met": ["kookvuur", "sop", "brievenhoop", "plas"], "beeld": {"sla": "sla_schuilt", "brievenhoop": "brievenpap"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast", "juichA"], ["beer", "gast2", "blijA"]]},
	{"naam": "winter (later)", "jaar": "winter", "weg": ["brievenhoop"], "met": [], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"]]}]

# ------------------------------------------------------------------ modellen

## Het bord van Knol: een plank op een dikke paal, met een soeplepel ernaast en een lege plek waar de e zat. Eronder een rond hoopje; hoed: daarop ligt een strohoed met een sluier.
static func bordvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, -1, 2, 23, 3, Palet.HOUT[4])
	Vorm.bx(v, 0, 23, -1, 2, 1, 3, Palet.HOUT[2])
	Vorm.bx(v, 2, 10, -8, 1, 12, 17, Palet.HOUT[1])
	Vorm.bx(v, 1, 11, -7, 1, 10, 15, Palet.HOUT[3])
	Vorm.verf(v, 2, 2, 21, 21, -8, 8, Palet.HOUT[0])
	Vorm.verf(v, 2, 2, 10, 10, -8, 8, Palet.HOUT[3])
	Vorm.verf(v, 2, 2, 15, 15, -8, 8, Palet.HOUT[2])
	for q in [[20, -7], [20, 7], [11, -7], [11, 7]]: Vorm.verf(v, 2, 2, q[0], q[0], q[1], q[1], Palet.HOUT[5])
	Vorm.ell(v, 2.6, 23.4, -5, 1.0, 1.6, 1.4, Palet.HERFST[2], {"e": 2.0})                 # een wortel op de rand, met loof
	Vorm.bx(v, 2, 25, -5, 1, 2, 1, Palet.LOOF[3])
	return v

static func soepbord(p := {}) -> Art.Plaat:
	var bord := Art.bak(bordvorm())
	var img := Image.create_empty(64, 76, false, Image.FORMAT_RGBA8)
	var o := Vector2i(32, 66)
	M.streepjes(img, o, [[19, [[7.0, 5.5], [0.4, 2.0], [-2.6, 3.0]]], [14, [[7.0, 2.5], [3.4, 1.5]]]], 3.0, p.get("glans", 0))
	for i in 4: for dy in 4: M._zet(img, roundi((3.0 - (1.0 - i / 2.0)) * 2.0) + o.x, roundi(3.0 + 1.0 - i / 2.0 - 28.0) + dy + o.y, Palet.HOUT[0])          # hier hoort de e
	M.streepjes(img, o, [[14, [[-1.4, 1.5]]]], 3.0, p.get("glans", 0))
	M.krasje(img, o.x + 3, o.y - 9)
	var lijst: Array = [[bord, 0, 0], [Art.Plaat.new(img, -o.x, -o.y), 0, 0], [Art.bak(M.hoop_dicht()), 13, 5]]
	if p.get("hoed", false): lijst.append([_imkerhoed(), 14, 1])
	return M.M.samen(lijst)

## Strohoed met een sluier van tule, op het hoopje.
static func _imkerhoed() -> Art.Plaat:
	var kl := {"g": Palet.GEEL[1], "G": Palet.GEEL[2], "h": Palet.GEEL[4], "r": Palet.HOUT[5], "e": Palet.HOUT[5], "t": Color(1, 1, 1, 0.62), "T": Color(0.86, 0.85, 0.93, 0.75)}
	return Teken.vel(["........eeeeee........", "......eegggGGGee......", ".....eggggGGGGhhe.....", ".....egggGGGGGhhe.....", ".....errrrrrrrrre.....", "..eeeeGGrrrrrrhheeee..", ".eggggggGGGGGGGGGhhhe.", "eggggggGGGGGGGGGGhhhhe", ".eeGGGGGGGGGGhhhhhhee.", "...teeeeeeeeeeeeeeT...", "...tTtTtTtTtTtTtTtT...", "..tTtTtTtTtTtTtTtTtT..", "..TtTtTtTtTtTtTtTtTt..", ".tTtT.tTtTtTtT.tTtTtT.", ".Tt....TtTtTt....TtTt."], kl, -11, -15)

## Het vuur zonder muurtje: een krans van keien, takken, de pan op drie poten. 3 beeldjes.
static func kookvuur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = vuurvorm()
	for i in 9:
		var h: int = 3 + (i * 3 + k * 2) % 4
		var q: Array = [[-2, 1], [0, -1], [2, 1], [1, 2], [-1, -2], [3, 3], [2, 3], [3, 1], [0, 3]][i]
		Vorm.bx(v, q[0], 2, q[1], 1, h, 1, Palet.VUUR)
		Vorm.bx(v, q[0], 2, q[1], 1, maxi(1, h - 3), 1, Palet.LICHT)
		Vorm.bx(v, q[0], 1 + h, q[1], 1, 1, 1, Palet.LICHT_D)
	var pl: Art.Plaat = M.ruim(Art.bak(v), 0, 12, 0, 0)
	M.damp(pl.img, -pl.dx - 2, -pl.dy - 33, k, 20)
	return pl

static func vuurvorm(_p := {}) -> Array:
	var v: Array = []
	for a in 9:
		var h := TAU * a / 9.0
		Vorm.ell(v, cos(h) * 5.6, 0.6, sin(h) * 5.6, 1.7, 1.5, 1.7, [Palet.STEEN[3], Palet.ROTS[2], Palet.STEEN[2]][a % 3], {"e": 2.4, "ymin": 0})
	for q in [[-3, 0, 3, 1], [0, -3, 1, 3], [-2, 2, 2, -2]]: Vorm.tak(v, Vector3(q[0], 1, q[1]), Vector3(q[2], 2, q[3]), 0.6, Palet.HOUT[4])
	for q in [[-6, 4], [4, -6], [6, 5]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(q[0] * 0.55, 10, q[1] * 0.55), 0.0, Palet.HOUT[4])
	M.panvorm(v, 9)
	return v

## Sop dat uit de pan loopt, langs de keien, tot op het pad. 3 beeldjes; er drijven bellen op.
static func sop(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(144, 82, false, Image.FORMAT_RGBA8)
	var o := Vector2(30, 40)
	var bol := func(x: float, y: float, r: float) -> void:
		for a in range(-ceili(r), ceili(r) + 1):
			for b in range(-ceili(r), ceili(r) + 1):
				var d := Vector2(a, b).length()
				if d > r + 0.2: continue
				var c: Color = Palet.LILA[1] if d > r - 0.9 and b > -r * 0.2 else (Color.WHITE if b < r * 0.2 else Palet.BLAUW[0])
				M._zet(img, roundi(x) + a, roundi(y) + b, c)
	# de plas sop op het gras: een sliert naar rechts, naar het pad
	for i in 62:
		var t := i / 61.0
		var breed := 9.0 - 3.0 * absf(t - 0.35) * 2.0
		for s in 3:
			var r := 2.4 + Ruis.punt(i, s, 4) * 2.6 + 0.7 * sin(k * 2.1 + i * 1.3 + s)
			if t > 0.86: r *= 0.7
			bol.call(o.x - 6 + t * 104.0 + (Ruis.punt(i, s, 6) - 0.5) * 5.0, o.y + 4 + sin(t * 5.0) * 4.0 + t * 20.0 + (s - 1) * breed * 0.42 + Ruis.punt(i, s, 7) * 3.0, r)
	# een berg schuim in de pan, die er aan alle kanten overheen loopt
	for i in 7: bol.call(o.x - 14 + i * 4.6, o.y - 31.0 - (3.0 if i in [2, 3, 4] else 0.0) - ((i + k) % 3), 4.4)
	for i in 6: bol.call(o.x - 11 + i * 4.4, o.y - 27.0 + ((i + k) % 2), 4.4)
	for i in 8: bol.call(o.x - 15 + i * 4.3, o.y - 22.0 + sin(i / 7.0 * PI) * 4.0, 3.6)
	for s in [[-12, 13], [-3, 24], [5, 10], [12, 20]]:                      # slierten langs de buitenkant
		for i in range(0, s[1], 3): bol.call(o.x + s[0] + sin(i * 0.5 + k), o.y - 20.0 + i, 3.0 - i * 0.03)
	# losse bellen
	for i in 6:
		var x := 8 + i * 17 + (k * 3 + i) % 4
		var y := 14 + (i * 13) % 24 - k * 4 + (12 if i > 2 else 0)
		for q in [[1, 0], [2, 0], [0, 1], [3, 1], [0, 2], [3, 2], [1, 3], [2, 3]]: M._zet(img, x + q[0], y + q[1], Palet.BLAUW[1] if q[1] else Color.WHITE)
		M._zet(img, x + 1, y + 1, Color.WHITE)
	return Art.Plaat.new(img, -int(o.x), -int(o.y))

## Drie kroppen sla achter een open brief: twee oogjes gluren eroverheen. 1 ze kijken naar elkaar, 2 ze slaan om. dak: in de regen houden ze de brief boven hun kop.
static func sla5(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var dak: bool = p.get("dak", false)
	var pl: Art.Plaat = M.ruim(Art.bak(Tuin.slabed({})), 2, 14, 2, 0)
	for i in 3:
		var o := Vector2i(roundi((-12 + i * 12) * 2.0) - pl.dx, -12 + i * 12 - pl.dy)               # het midden van de krop op de grond
		if dak:
			M.brief(pl.img, o.x, o.y - 19 - (1 if (i + k) % 2 else 0), 0.05 + i * 0.1, ["wit", "room", "wit"][i], 11.0, true, 1)
			_oogjes(pl.img, o.x - 4, o.y - 9, 1, true)
			continue
		var x := o.x - 13
		var y := o.y - 9 + (1 if k == 1 and i == 1 else 0)
		for b in 15:                                                              # het open vel, een beetje gebogen
			for h in 10:
				var rand := b in [0, 14] or h in [0, 9]
				var c: Color = M.LIJN if rand else ([WIT[0], Palet.PLEISTER[0], Palet.BLAUW[0]][i])
				if b == 7 and not rand: c = c.darkened(0.12)
				elif not rand and h in [2, 4, 6] and not b in [1, 13] and b > (2 if h != 6 else 5): c = M.INKT
				if k == 2 and b > 7: M._zet(pl.img, x + 14 - (b - 7) / 2, y + h + 1 - (b - 7) / 2, c)
				else: M._zet(pl.img, x + b, y + h + b / 2 - (1 if b in [6, 7, 8] else 0), c)
		_oogjes(pl.img, x + 4, y - 5, [0, 1, 0][k] * (1 if i == 0 else (-1 if i == 2 else 0)), false)
	return pl

static func _oogjes(img: Image, x: int, y: int, kijk: int, blij: bool) -> void:
	for s in 2:
		var ox := x + s * 6
		var oy := y + s * 2
		if blij:
			for q in [[0, 1], [1, 0], [2, 1]]: M._zet(img, ox + q[0], oy + q[1], M.OOG)
			continue
		for a in 4: for b in 4: if not (a in [0, 3] and b in [0, 3]): M._zet(img, ox + a, oy + b, Color("#FFFDF6"))
		for b in 2: for a in 2: M._zet(img, ox + 1 + a + (kijk if a == (1 if kijk > 0 else 0) or true else 0), oy + 2 + b - (1 if kijk else 0), M.OOG)
