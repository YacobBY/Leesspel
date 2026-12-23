# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het perron in aflevering 2: de grote hoorn op de dakrand (scheef, tot Ebbe de omgewaaide boom optilt), het tafeltje van Tinus, een kuiken op de wagon,
## en de sleep van drie wagons die in het slot uit de tunnel komt. Alles links van de klok staat op de dakrand van het station.
const M := preload("res://erbij/_modellen.gd")
const Fig := preload("res://kern/figuren2.gd")
const Trein := preload("res://plekken/station/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const WIT: Array = Palet.WITHOUT
const K: Array = M.KOPER

const LAPJES := [["spoor_leeg", ["loco", "wagon", "rook"], "afl2", ["en", "trein_weg", ["niet", "slot_klaar"]]]]
const WEG := ["tunnel"]                       ## de pijl naar de tunnel: die plek is er in dit verhaal niet; er staat een bordje
const LEVEND := ["kuiken", "rem", "sleep", "hoorn", "lichtbundel", "heg_klein"]
const REGELS := {"alle": {"bomen": M.BOMEN + ["omboom", "omtak"]}}

static func tabel() -> Dictionary:
	return M.tabel().merged(Fig.tabel()).merged({"hoorn": hoorn, "omboom": omboom, "omtak": omtak, "tafeltje": tafeltje, "dop": dop, "sleep": sleep, "lichtbundel": lichtbundel, "tinus_stoel": tinus_stoel, "losse_ballon": losse_ballon, "in_slurf": in_slurf, "tunnelbord": tunnelbord, "heg_klein": heg_klein})

static func bouw(e) -> void:
	# de hoorn staat op de dakrand, links van de klok; hij blijft
	var h: Array = [["hoorn_scheef", "hoorn", {"stand": "scheef"}], ["hoorn_recht", "hoorn", {"stand": "recht"}], ["hoorn_half", "hoorn", {"stand": "half"}]]
	for k in 4: h.append(["hoorn_gloeit#%d" % k, "hoorn", {"stand": "recht", "gloed": k + 1}])
	e.ding("hoorn", h, 12, 53, {"atlas": "dal", "y": 26, "d": 26, "ms": 260, "schaduw": false, "gloed": true})
	e.ding("boom", [["boom_ligt", "omboom", {}], ["boom_half", "omboom", {"til": 0.45}], ["boom_staat", "omboom", {"til": 1.0}]], 51, 110, {"d": -80})
	e.ding("boom_voor", [["boom_voor", "omtak", {}], ["boom_licht", "lichtbundel", {}], ["leeg", "niets", {}]], 47, 95, {"d": 8, "schaduw": false})
	e.ding("rem", [["rem", "rem", {"beeld": 0}], ["rem_wuift#0", "rem", {"beeld": 1}], ["rem_wuift#1", "rem", {"beeld": 2}]], 40, 61, {"y": -2, "d": -13, "ms": 420})
	e.ding("kuiken", [["kuiken", "kuiken", {"beeld": 0}], ["kuiken#1", "kuiken", {"beeld": 1}], ["kuiken_kaart", "kuiken", {"beeld": 2}]], 43, 17, {"y": 25.5, "d": 4})
	e.ding("tafeltje", [["la_dicht", "tafeltje", {}], ["la_open", "tafeltje", {"open": true}]], 74, 33, {"gloed": true})
	e.ding("hoopje", [["hoopje", "hoopje", {}], ["hoopje_puf#0", "hoopje", {"beeld": 1}], ["hoopje_puf#1", "hoopje", {"beeld": 2}], ["hoopje_puf#2", "hoopje", {"beeld": 3}], ["hoopje_oog", "hoopje", {"beeld": 4}]], 86, 114, {"atlas": "dal", "ms": 140, "blok": false})
	e.ding("dop", [["dop", "dop", {}]], 148, 98, {"d": 6, "als": ["niet", "dop_gevonden"]})
	# Ebbe tilt de stoel van Tinus op, en de rug blijft in zijn slurf; of een ballon glipt weg (de baan van Ebbe)
	e.ding("stoel", [["tinus_stoel", "tinus_stoel", {}], ["tinus_stoel_kaal", "tinus_stoel", {"kapot": true}]], 71, 53, {"blok": false})
	e.ding("losse_ballon", [["leeg", "niets", {}], ["losse_ballon#0", "losse_ballon", {}], ["losse_ballon#1", "losse_ballon", {"beeld": 1}]], 100, 88, {"y": 14, "d": 30, "blok": false, "schaduw": false})
	for k in 4: e._leg("afl2", "dracht/ballonnen#%d" % k, in_slurf({"beeld": k}), Vector2i.ZERO, {})      # de twee die hij wel vasthoudt (schermen/wereld/dracht.gd)
	var s: Array = [["leeg", "niets", {}]]
	for k in 17: s.append(["sleep#%d" % k, "sleep", {"tot": -2 + k * 6}])
	for k in 2: s.append(["sleep_wuift#%d" % k, "sleep", {"tot": 94, "wuif": k + 1}])
	e.ding("sleep", s, 40, 0, {"y": -2, "d": 46, "ms": 110, "schaduw": false})
	var g: Array = [["leeg", "niets", {}]]                            # en helemaal achteraan, nog uit de tunnel: jouw heg
	for k in 8: g.append(["heg_sleep#%d" % k, "heg_klein", {"tot": 4 + k * 6}])
	e.ding("heg_sleep", g, 40, 0, {"y": -2, "d": 40, "ms": 110, "schaduw": false})
	e.ding("tunnelbord", [["tunnelbord", "tunnelbord", {}]], 58, 1, {"y": 13, "schaduw": false, "blok": false})

static func gegevens() -> Dictionary:
	return {
		"uitgangen": [{"id": "wagon", "naar": "wagon", "vlak": [0, 236, 40, 52], "loop": [90, 113], "richting": "links"}, {"id": "loc", "naar": "loc", "vlak": [118, 140, 42, 52], "loop": [72, 80], "richting": "deur"}],
		"niet_samen": ["dop", "sleep", "heg_sleep", "spoor_leeg", "losse_ballon"], "blok_ook": ["tafeltje"],
		"grapjes": [
			{"id": "kuiken", "ding": "kuiken", "geluid": "piep", "zin": "Ik ga mee. Waarheen? Dat zie ik onderweg.",
				"doet": [{"beeld": "kuiken#1", "ms": 500}, {"hop": 4}, {"beeld": "kuiken#1", "ms": 1300}, {"beeld": "kuiken", "ms": 100}],
				"derde_zin": "Wij zijn hier. Of daar.",
				"derde": [{"beeld": "kuiken#1", "ms": 300}, {"geluid": "blad"}, {"beeld": "kuiken_kaart", "ms": 1500}, {"schud": 2}, {"beeld": "kuiken_kaart", "ms": 700}, {"beeld": "kuiken", "ms": 100}]},
			{"id": "hoopje", "ding": "hoopje", "geluid": "poef",
				"doet": [{"beeld": "hoopje_puf#0", "ms": 140}, {"beeld": "hoopje_puf#1", "ms": 160}, {"beeld": "hoopje_puf#2", "ms": 180}, {"beeld": "hoopje", "ms": 100}]}],
	}

const STANDEN := [
	{"naam": "begin", "kleur": "dof", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast"]], "weg": ["sleep", "heg_sleep", "spoor_leeg"]},
	{"naam": "de lamp aan, Ebbe komt", "kleur": "dof", "beeld": {"boom_voor": "boom_licht", "tafeltje": "la_open"}, "met": ["dop"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["olifant", "gast2"], ["wasbeer", "gast"]], "weg": ["sleep", "heg_sleep", "spoor_leeg"]},
	{"naam": "hoorn recht, de sleep komt", "kleur": "goud", "beeld": {"boom": "boom_staat", "hoorn": "hoorn_gloeit#1", "sleep": "sleep_wuift#0", "ballonnen": "ballonnen_twee"}, "weg": ["loco", "wagon", "rook", "rem", "kuiken", "boom_voor"],
		"dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["olifant", "gast2"], ["wasbeer", "gast"]]},
	{"met": ["spoor_leeg"], "naam": "avond, het spoor is leeg", "kleur": "roze", "avond": true, "beeld": {"boom": "boom_staat", "hoorn": "hoorn_gloeit#2"}, "weg": ["loco", "wagon", "rook", "rem", "kuiken", "boom_voor", "sleep", "heg_sleep"],
		"dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"]]}]

# ------------------------------------------------------------------ de hoorn

## De grote hoorn: koper, zo groot als de klok, op een zwenkarm. stand: "scheef" (de mond kijkt naar de lucht), "half", "recht" (naar het perron). gloed 1 tot 4: het rijm op de rand licht rond.
## Voetpunt = de voet van de arm op de dakrand.
static func hoorn(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "recht")
	var gl: int = p.get("gloed", 0)
	var keel: Vector2 = {"scheef": Vector2(3, -13), "half": Vector2(7, -16), "recht": Vector2(9, -19)}[stand]
	var as_: Vector2 = {"scheef": Vector2(-9, -21), "half": Vector2(-18, -10), "recht": Vector2(-19, 7)}[stand]
	var kort: float = {"scheef": 0.42, "half": 0.60, "recht": 0.78}[stand]           # hoe rond je de mond ziet
	const R := 17.5
	const B := 84
	var img := Image.create_empty(B, B, false, Image.FORMAT_RGBA8)
	var o := Vector2(52, 62)
	var zet := func(x: int, y: int, c: Color) -> void: if x >= 0 and y >= 0 and x < B and y < B: img.set_pixel(x, y, c)
	# de arm: een voet, een stang en een bocht met een schroef
	for y in range(-20, 1): for x in range(-1, 2): zet.call(int(o.x) + 9 + x, int(o.y) + y, Palet.STEEN[3 if x < 1 else 2])
	for y in range(-3, 2): for x in range(-5, 6): zet.call(int(o.x) + 9 + x, int(o.y) + y, Palet.STEEN[2 if y == -3 else 4])
	var n := as_.normalized()
	var d := Vector2(-n.y, n.x)                                                    # dwars
	var mond := o + keel + as_
	# de buis achter de keel krult terug naar de arm
	for i in 40:
		var t := i / 39.0
		var q := o + keel - n * (8.0 * t) + Vector2(0, 5.0 * t * t)
		for y in range(-3, 4): for x in range(-3, 4): if Vector2(x, y).length() < 3.0: zet.call(roundi(q.x) + x, roundi(q.y) + y, K[1 if x - y > 1 else (3 if x - y < -1 else 2)])
	# de kelk: schijven die steeds groter worden, van de keel naar de mond
	for i in 121:
		var t := i / 120.0
		var r := 2.6 + (R - 2.6) * pow(t, 2.1)
		var c := o + keel + as_ * t
		var band: bool = absf(t - 0.42) < 0.035 or absf(t - 0.16) < 0.03
		for y in range(floori(c.y - r) - 1, ceili(c.y + r) + 2):
			for x in range(floori(c.x - r) - 1, ceili(c.x + r) + 2):
				var v := Vector2(x, y) - c
				var a := v.dot(d) / r
				var b := v.dot(n) / (r * kort)
				if a * a + b * b > 1.0: continue
				var licht := -(v.x * -0.62 + v.y * 0.78) / r                            # licht van rechtsboven
				var k: Color = K[clampi(2 - roundi(licht * 1.9), 0, 4)]
				if band: k = Palet.GEEL[clampi(2 - roundi(licht * 1.6), 1, 4)]
				zet.call(x, y, k)
	# de mond: een dikke rand, en binnenin steeds donkerder naar de keel
	for y in range(-20, 21):
		for x in range(-20, 21):
			var v := Vector2(x, y)
			var a := v.dot(d) / R
			var b := v.dot(n) / (R * kort)
			var q := sqrt(a * a + b * b)
			if q > 1.0: continue
			var m := mond.round() + v
			if q > 0.80:
				zet.call(int(m.x), int(m.y), K[0] if x - y > 6 else (K[1] if x - y > -8 else K[2]))
				continue
			var w := (v + n * 4.4 * (1.0 - q))                                        # het gat ligt dieper, dus naar de keel toe geschoven
			var diep := sqrt(pow((w + n * -1.0).dot(d) / R, 2.0) + pow((v + n * 5.0).dot(n) / (R * kort), 2.0))
			var k: Color = Color("#5E3D45") if diep < 0.24 else (K[4] if diep < 0.46 else (K[3] if x - y < 4 or diep < 0.60 else K[2]))
			zet.call(int(m.x), int(m.y), k)
	# het rijm op de rand: streepjes, en een losse steen onderaan
	for i in 34:
		var h := TAU * i / 34.0
		if i % 5 == 4: continue
		var q := (mond + d * cos(h) * R * 0.9 + n * sin(h) * R * kort * 0.9).round()
		var aan: bool = gl > 0 and (i / 5 + gl * 2) % 7 < 3
		zet.call(int(q.x), int(q.y), Palet.LICHT if aan else (Palet.LICHT_D if gl > 0 else K[4]))
		if aan: zet.call(int(q.x) + 1, int(q.y), Palet.LICHT_D)
	var steen := (mond + d * cos(1.25) * R * 0.92 * (1.0 if d.y > 0.0 else -1.0) + n * sin(0.9) * R * kort * 0.95).round()
	for y in range(-3, 3): for x in range(-3, 4): if absi(x) + absi(y) < 5: zet.call(int(steen.x) + x, int(steen.y) + y, Palet.LICHT if gl > 0 and absi(x) < 2 and y in [-1, 0] else (Palet.STEEN[1] if x - y > 1 else (Palet.STEEN[2] if x - y > -3 else Palet.STEEN[3])))
	if gl == 0: for x in range(-1, 2): zet.call(int(steen.x) + x, int(steen.y), Palet.STEEN[5])
	_omlijn(img)
	return Art.Plaat.new(img, -int(o.x), -int(o.y))

static func _omlijn(img: Image) -> void:
	var bron: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if bron.get_pixel(x, y).a > 0.5: continue
			for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var a := x + q.x
				var b := y + q.y
				if a < 0 or b < 0 or a >= img.get_width() or b >= img.get_height() or bron.get_pixel(a, b).a < 0.5: continue
				var c := bron.get_pixel(a, b)
				img.set_pixel(x, y, Color(c.r * 0.56, c.g * 0.52, c.b * 0.60))
				break

# ------------------------------------------------------------------ de boom

## Een slanke berk. til 0: omgewaaid, de voet in het gras, de stam voor de neus van de loc langs, de kruin tegen de dakrand onder de hoorn; 1: hij staat weer. Voetpunt = de voet.
static func omboom(p := {}) -> Array:
	var v: Array = []
	var t: float = p.get("til", 0.0)
	var top: Vector3 = Vector3(-35, 27, -52).lerp(Vector3(-3, 52, 3), smoothstep(0.0, 1.0, t))
	var lang := top.length()
	var n := top / lang
	# de stam, onderaan dikker, met donkere streepjes
	var vol := {}
	for i in range(0, int(lang * 0.92 * 2)):
		var a := i / 2.0
		var c := n * a
		var r := lerpf(1.9, 0.7, a / lang)
		for x in range(floori(c.x - r), ceili(c.x + r) + 1):
			for y in range(floori(c.y - r), ceili(c.y + r) + 1):
				for z in range(floori(c.z - r), ceili(c.z + r) + 1):
					var q := Vector3i(x, y, z)
					if vol.has(q) or Vector3(q).distance_to(c) > r + 0.2 or y < 0: continue
					vol[q] = true
					v.append({"x": x, "y": y, "z": z, "k": Color("#8A7E80") if Ruis.punt(int(a) / 2, x + z, 4) < 0.2 else Color("#F2EDE6")})
	# de kruin: trossen blad om de bovenste helft
	var zij := n.cross(Vector3(0.3, 1, 0.2)).normalized() if t < 0.9 else Vector3(1, 0, 0)
	var hoog := zij.cross(n)
	for i in 7:
		var a := lang * (0.62 + 0.062 * i)
		var h := i * 2.4
		var c := n * a + zij * cos(h) * 3.0 + hoog * sin(h) * 2.6
		var r := 6.6 - absf(i - 3) * 0.6
		Vorm.loof(v, c.x, c.y, c.z, r, r * 0.86, r, Palet.LOOF, {"zaad": 31 + i, "ruw": 0.6})
	# de wortels met een kluit aarde
	if t < 0.9:
		var w := v.size()
		Vorm.ell(v, 1, 2, 1, 5.0, 4.0, 4.6, Palet.AARDE[3], {"ymin": 0})
		Vorm.spikkel(v, w, [Palet.AARDE[4], Palet.AARDE[2]], 0.6, 5)
		for q in [Vector3(7, 5, 4), Vector3(4, 7, 7), Vector3(8, 1, 1), Vector3(2, 1, 8)]: Vorm.tak(v, Vector3(2, 2, 2), q, 0.3, Palet.HOUT[4])
	else:
		for i in 26: Vorm.bx(v, Ruis.heel(i, 1, 2) % 11 - 5, 0, Ruis.heel(i, 2, 2) % 11 - 5, 1, 1 + i % 2, 1, Palet.AARDE[1 + i % 3])
	var op := roundi(smoothstep(0.0, 1.0, t) * 4.5)                              # rechtop staat hij een eindje van de rand van het beeld
	for q in v:
		q["x"] += op
		q["z"] -= op
	return v.filter(func(q): return q["y"] >= 0)

## De tak die onder de neus van de loc klem zit, met blad ervoor.
static func omtak(_p := {}) -> Array:
	var v: Array = []
	Vorm.tak(v, Vector3(-6, 6, 7), Vector3(4, 1, -9), 0.5, Color("#EAE3DA"))
	Vorm.tak(v, Vector3(0, 3, -2), Vector3(-3, 2, -9), 0.0, Color("#EAE3DA"))
	for q in [[4, 2, -9, 3.0], [-2, 3, -7, 2.6], [1, 4, -3, 2.2]]: Vorm.loof(v, q[0], q[1], q[2], q[3], q[3] * 0.8, q[3], Palet.LOOF, {"zaad": 7 + int(q[0]), "ruw": 0.6})
	return v.filter(func(q): return q["y"] >= -1)

## Een lamp van de loc schijnt op de tak: de bundel, met de tak erin.
static func lichtbundel(p := {}) -> Art.Plaat:
	var tak := Art.bak(omtak(p)) if Art.Jaar.nu == "" else Art.bak(load("res://kern/jaarmodel.gd").voxels("omtak", {}, omtak(p)))
	var img := Image.create_empty(90, 90, false, Image.FORMAT_RGBA8)
	var van := Vector2(66, 16)                                          # de lamp, ten opzichte van het voetpunt op (45, 66): (21, -50)
	for y in 90:
		for x in 90:
			var q := Vector2(x, y) - van
			var langs := q.dot(Vector2(-0.52, 0.854))
			var dwars := absf(q.dot(Vector2(0.854, 0.52)))
			if q.length() < 5.0: img.set_pixel(x, y, Color(1.0, 0.93, 0.68, 0.85))
			elif langs > 0.0 and langs < 66.0 and dwars < 4.0 + langs * 0.30: img.set_pixel(x, y, Color(1.0, 0.90, 0.58, 0.62 if langs < 26 else (0.50 if langs < 46 or (x + y) % 2 else 0.28)))
	return M.samen([[tak, 0, 0], [Art.Plaat.new(img, -45, -66), 0, 0]])

# ------------------------------------------------------------------ op het perron

## Het tafeltje van Tinus: een la, een klokje en een bord met een halve boterham. open: de la staat open, er ligt iets in het fluweel.
static func tafeltje(p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	for q in [[-7, -5], [6, -5], [-7, 4], [6, 4]]: Vorm.bx(v, q[0], 0, q[1], 1, 9, 1, h[4])
	Vorm.bx(v, -7, 9, -5, 14, 4, 10, h[3])
	Vorm.bx(v, -8, 13, -6, 16, 1, 12, h[1])
	Vorm.bx(v, -4, 13, -6, 8, 1, 12, Palet.BLAUW[2])                    # een loper
	for z in [-6, 5]: Vorm.verf(v, -4, 3, 13, 13, z, z, Palet.GEEL[2])
	var uit := 4 if p.get("open", false) else 0
	if uit > 0:
		Vorm.verf(v, 6, 6, 9, 12, -4, 3, Color("#59413F"))
		Vorm.bx(v, 7, 9, -4, uit, 1, 8, h[4])
		for z in [-4, 3]: Vorm.bx(v, 7, 9, z, uit, 3, 1, h[2])
		Vorm.bx(v, 7, 10, -3, uit, 1, 6, Palet.ROOD[2])
		Vorm.bx(v, 8, 11, -1, 1, 1, 3, Palet.GEEL[1])
	Vorm.bx(v, 7 + uit, 9, -4, 1, 4, 8, h[2])
	Vorm.bx(v, 8 + uit, 10, -1, 1, 2, 2, Palet.GEEL[2])
	Vorm.cil(v, 1, 14, 0, 3.6, 1, WIT[0])                               # het bord en de halve boterham
	for x in range(-2, 4):
		for z in range(-2, 3):
			if x + z < 3: Vorm.bx(v, x, 15, z, 1, 2, 1, Palet.HERFST[2] if x == -2 or z == -2 else (Palet.GEEL[1] if (x + z) % 3 else Palet.PLEISTER[0]))
	Vorm.cil(v, -5, 14, 2, 1.4, 3, Palet.MINT[2])                       # een kop thee
	Vorm.bx(v, -5, 17, 2, 1, 1, 1, Palet.HERFST[4])
	return v

## De stoel van Tinus: een rond kussen op vier poten, met een rug. kapot: de rug ligt ernaast (zo staat hij vanavond aan tafel, erbij/markt.gd).
static func tinus_stoel(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 5, 6, 5, 4.2, 2, Palet.LILA[2])
	Vorm.verf(v, -9, 19, 7, 7, -9, 19, Palet.LILA[1])
	for q in [[10, 5], [5, 10], [8, 8]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(5 + (q[0] - 5) * 0.4, 5, 5 + (q[1] - 5) * 0.4), 0.3, Palet.HOUT[4])
	if p.get("kapot", false):
		for q in [[9, 1], [1, 9]]: Vorm.bx(v, q[0], 8, q[1], 1, 2, 1, Palet.HOUT[4])
		Vorm.bx(v, 15, 0, 4, 2, 1, 9, Palet.HOUT[2])
		for z in [5, 8, 11]: Vorm.bx(v, 17, 0, z, 5, 1, 1, Palet.HOUT[4])
		return v
	for q in [[1, 5], [1, 1], [5, 1]]: Vorm.bx(v, q[0], 8, q[1], 1, 9, 1, Palet.HOUT[4])
	Vorm.bx(v, 1, 15, 1, 1, 3, 5, Palet.HOUT[2])
	Vorm.bx(v, 1, 15, 1, 5, 3, 1, Palet.HOUT[2])
	return v

## De twee ballonnen die Ebbe in zijn slurf houdt, boven zijn hoed; 4 beeldjes, ze wiegen. Voetpunt = waar hij ze vastheeft.
static func in_slurf(p := {}) -> Art.Plaat:
	var t := int(p.get("beeld", 0)) / 4.0 * TAU
	var lijst: Array = []
	var img := Image.create_empty(48, 80, false, Image.FORMAT_RGBA8)
	for i in 2:
		var m := Vector2([-7, 10][i] + sin(t + i * 1.7) * 2.0, [-44, -54][i] + cos(t + i * 2) * 1.2).round()
		for j in 80:
			var q := Vector2.ZERO.lerp(m, j / 79.0)
			img.set_pixel(24 + roundi(q.x + sin(j / 79.0 * PI) * [3, -2][i]), 76 + roundi(q.y), Palet.STEEN[4])
		var kl: Array = [Palet.ROZE, Palet.BLAUW][i]
		var v: Array = []
		Vorm.ell(v, 0, 5, 0, 3.9, 4.6, 3.9, kl[2], {"e": 2.1})
		Vorm.ell(v, 2, 7, 0, 1.5, 1.5, 1.5, kl[0], {"e": 2.2})
		Vorm.bx(v, 0, 0, 0, 1, 1, 1, kl[3])
		lijst.append([Art.bak(v), int(m.x), int(m.y)])
	return M.samen([[Art.Plaat.new(img, -24, -76), 0, 0], lijst[0], lijst[1]])

## De gele ballon die Ebbe laat glippen: hij stijgt op uit zijn slurf, midden voor het perron langs.
static func losse_ballon(p := {}) -> Art.Plaat:
	var v: Array = []
	Vorm.ell(v, 0, 5, 0, 3.9, 4.6, 3.9, Palet.GEEL[2], {"e": 2.1})
	Vorm.ell(v, 2, 7, 0, 1.5, 1.5, 1.5, Palet.GEEL[0], {"e": 2.2})
	Vorm.bx(v, 0, 0, 0, 1, 1, 1, Palet.GEEL[3])
	var img := Image.create_empty(9, 18, false, Image.FORMAT_RGBA8)
	for y in 18: img.set_pixel(4 + roundi(sin(y / 17.0 * TAU + (PI if p.get("beeld", 0) == 1 else 0.0)) * 2.0), y, Palet.STEEN[4])
	return M.samen([[Art.Plaat.new(img, -4, 0), 15, -18], [Art.bak(v), 15, -18]])

## Een blauwe dop van een fles.
static func dop(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 1.5, 2, Palet.BLAUW[3])
	Vorm.cil(v, 0, 2, 0, 0.8, 1, Palet.BLAUW[1])
	return v

## Drie wagons achter elkaar: lila, roze en geel (dan steekt de giraf af); uit het dakluik van de middelste kijkt de giraf. `tot` = zo ver is de voorkant uit de tunnel (z); de rest zit er nog in. wuif 1, 2.
static func sleep(p := {}) -> Array:
	var v: Array = []
	var tot: int = p.get("tot", 94)
	for w in 3:
		var mid := tot - 16 - w * 32
		if mid + 17 < -2: continue
		var rij: Array = [Palet.LILA, Palet.ROZE, Palet.GEEL][w]
		var bron: Array = Trein.wagon({"beeld": (3 if p.get("wuif", 0) == 2 else 2) if w == 1 else 0})
		for q in bron:
			var z: int = q["z"] + mid
			if z < -2 or (w != 1 and q["k"] == Palet.GEEL[2] and q["x"] < 6 and q["y"] < 23 and q["y"] > 13 and absi(q["z"]) < 5): continue            # de giraf rijdt maar in een wagon
			if w != 1 and q["k"] in [Palet.HERFST[4], Palet.HERFST[3]]: continue
			var k: Color = q["k"]
			var i := Palet.MINT.find(k)
			if i >= 0: k = rij[i]
			v.append({"x": q["x"], "y": q["y"], "z": z, "k": k})
	if v.is_empty(): v.append({"x": 0, "y": 0, "z": -2, "k": Palet.GROT[5]})
	return v

## Een houten bordje aan de muur naast de donkere tunnel, met twee regels erop.
static func tunnelbord(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -7, 0, 0, 15, 11, 1, Palet.HOUT[2])
	Vorm.bx(v, -7, 10, 0, 15, 1, 2, Palet.HOUT[1])
	Vorm.bx(v, -6, 1, 1, 13, 9, 1, Palet.WITHOUT[1])
	for q in [[7, -4, 9], [4, -4, 6]]: Vorm.bx(v, q[1], q[0], 1, q[2], 1, 1, Palet.LILA[4])
	return v

## De heg, klein: hij hangt achter de allerlaatste wagon en komt met zijn voorkant tot `tot` uit de tunnel (z); wat er nog in zit zie je niet. Zelfde kleuren als plekken/heg.
static func heg_klein(p := {}) -> Array:
	const GROEN := [Color("#689662"), Color("#527F5B"), Color("#426A55"), Color("#36574D")]
	var tot: int = p.get("tot", 40)
	var v: Array = []
	var bx := func(x: int, y: int, z: int, b: int, h: int, d: int, k: Color) -> void: Vorm.bx(v, x, y, z + tot - 19, b, h, d, k)
	for z in range(-18, 19):
		for x in range(-8, 9):
			for y in range(1, 24):
				var q := Vector3(maxf(0, absf(z) - 15.0), maxf(0, y - 20.0), maxf(0, absf(x) - 5.4)).length()
				if q > 3.0: continue
				var hol := Vector2((z - 7.0) / 7.0, (y - 5) / 13.0).length() < 1.0 and y > 4
				if x > 1 and hol: continue
				var rand := q > 1.9 or x == 8 or z == 18 or y == 23 or hol
				if not rand: continue
				var n := Ruis.punt((z + x) >> 1, y >> 1, 9)
				var blad := Ruis.vlek(z + x, y + x, 5.0, 12) > 0.55 and n > 0.35
				bx.call(x, y, z, 1, 1, 1, Jaar.GOUD[2 + int(n * 3.0)] if blad else GROEN[mini(3, int(n * 4.0))])
	bx.call(2, 5, 1, 6, 3, 13, WIT[0])                                     # jouw bed, met de bonte trui
	for z in range(1, 9): bx.call(2, 7, z, 7, 1, 1, [Palet.ROOD[2], WIT[0], Palet.MINT[2], Palet.MINT[2], Palet.GEEL[2], Palet.BLAUW[2]][z % 6])
	bx.call(3, 8, 10, 4, 2, 3, WIT[1])
	bx.call(-2, 23, 3, 3, 6, 3, Color("#6B6480"))                          # het pijpje
	bx.call(-3, 28, 2, 5, 1, 5, Palet.HOUT[4])
	for a in range(-5, 6): for b in range(-5, 6):                          # de grote roze hoed
		if a * a + b * b < 28: bx.call(a, 24, b - 9, 1, 1, 1, Palet.ROZE[1])
		if a * a + b * b < 14: bx.call(a, 25, b - 9, 1, 2, 1, Palet.ROZE[2])
	bx.call(8, 6, -12, 1, 9, 6, Palet.ROZE[2])                             # en het gordijn
	v = v.filter(func(q: Dictionary) -> bool: return q["z"] >= -2)
	if v.is_empty(): v.append({"x": 0, "y": 0, "z": -2, "k": Palet.GROT[5]})
	return v
