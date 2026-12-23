# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De sneeuwtop in aflevering 3: het bord met het sneeuwrijm (het laatste woord zit onder het ijs), pakjes, het hoopje met de brief van schors, een tweede
## sneeuwpop die liever niets zegt, en Tjilp en de bende op een bakblik. Hier is het altijd winter: de plek zelf blijft zoals ze is.
const N := preload("res://erbij3/_modellen.gd")
const Top := preload("res://plekken/sneeuwtop/modellen.gd")
const Fig3 := preload("res://kern/figuren3.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Vlok := preload("res://plekken/vlokken/vlok.gd")
const S: Array = Palet.SNEEUW
const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const JAAR := ""

static func tabel() -> Dictionary:
	return {"rijmbord": rijmbord, "ijswegs": ijswegs, "hoop": hoop, "schors": schors, "bewijs": bewijs, "pop2": pop2, "pakhoop": pakhoop, "kaal": kaal, "muts_vliegt": muts_vliegt, "pop": pop, "stoet": stoet, "kier": kier,
		"niets": N.M.niets}.merged(Fig3.tabel())

static func bouw(e) -> void:
	# het bord: hetzelfde voetpunt als in de plek
	var b: Array = [["topbord_ijs", "rijmbord", {"ijs": true}], ["topbord_steen", "rijmbord", {}], ["topbord_goed", "rijmbord", {"goed": true}]]
	for i in 3: b.append(["topbord_springt#%d" % i, "ijswegs", {"hoe": "brul", "beeld": i}])
	for i in 3: b.append(["topbord_druipt#%d" % i, "ijswegs", {"hoe": "brood", "beeld": i}])
	e.los("topbord", b, {"gloed": true})
	e.helder("topbord_goed", "topbord_steen")
	e.los("muts", [["muts_kaal#0", "kaal", {"beeld": 0}], ["muts_kaal#1", "kaal", {"beeld": 1}], ["muts_kaal#2", "kaal", {"beeld": 2}], ["muts_vliegt#0", "muts_vliegt", {"beeld": 0}], ["muts_vliegt#1", "muts_vliegt", {"beeld": 1}],
		["muts_vliegt#2", "muts_vliegt", {"beeld": 2}]])
	var l: Array = []
	for i in 8: l.append(["sneeuwpop_mus#%d" % i, "pop", {"beeld": i, "mus": true}])
	l.append(["sneeuwpop_neus", "pop", {"beeld": 0, "neus": false}])
	e.los("sneeuwpop", l)
	e.ding("hoopje", [["sneeuwhoopje", "hoop", {}], ["sneeuwhoopje_puf#0", "hoop", {"puf": 0}], ["sneeuwhoopje_puf#1", "hoop", {"puf": 1}], ["sneeuwhoopje_puf#2", "hoop", {"puf": 2}], ["sneeuwhoopje_oog", "hoop", {"oog": true}]], 137.5, 111.5, {"schaduw": true})
	e.ding("schors", [["schors", "schors", {}]], 141, 107, {"d": 2, "schaduw": false})
	e.los("topbord", [["bewijs/schors", "bewijs", {}]])
	l = []
	for i in 4: l.append(["pop2#%d" % i, "pop2", {"beeld": i}])
	l.append(["pop2_weg", "pop2", {"beeld": 4}])
	e.ding("pop2", l, 49, 87, {})                       # links voor de deur: die moet open kunnen
	e.ding("deur_kier", [["deur_kier", "kier", {}]], 40, 60, {"ver": true, "gloed": true, "schaduw": false, "als": "pakjes_klaar"})
	_blijft_licht(e, "deur_kier")
	# de vlokken die het kind in de hut maakt, met een rood steekje: een grote die voor je neer dwarrelt, en een kleintje voor in het weer (weer.gd)
	for h: String in Vlok.HARTEN:
		for r: String in Vlok.RANDEN:
			e.platen["dal3"]["jouwvlok_%s_%s" % [h, r]] = Art.Plaat.new(Vlok.op_elkaar(Vlok.groot(h), Vlok.groot(r)), -12, -12)
			e.platen["dal3"]["jouwvlokje_%s_%s" % [h, r]] = Art.Plaat.new(Vlok.met_rand(Vlok.op_elkaar(Vlok.klein(h), Vlok.klein(r)), true), -4, -4)
	e.platen["dal3"]["vlok_gewoon"] = Art.Plaat.new(Vlok.op_elkaar(Vlok.groot("ster", false), Vlok.groot("punt", false)), -12, -12)
	e.ding("pakjes", [["pakjes_2", "pakhoop", {"n": 2}], ["pakjes_1", "pakhoop", {"n": 1}]], 55, 65, {"wanneer": ["niet", "pakjes_klaar"]})
	e.ding("bakblik", [["bakblik#0", "bakblik", {"beeld": 0}], ["bakblik#1", "bakblik", {"beeld": 1}], ["bakblik#2", "bakblik", {"beeld": 2}]], 142, 92, {"als": "slee_geleerd", "d": 1})
	e.ding("stoet", [["stoet#0", "stoet", {"beeld": 0}], ["stoet#1", "stoet", {"beeld": 1}], ["stoet#2", "stoet", {"beeld": 2}]], 15, -7, {"ver": true, "lus": 3, "ms": 380, "als": ["en", "sneeuw_buiten", ["niet", "slot_klaar"]], "nacht": true, "schaduw": false})
	e.leeg()

static func gegevens() -> Dictionary:
	return {"staan": {"gast": [90, 74, 3], "deur": [62, 75, 3], "gast2": [112, 58, 3]}, "blok_ook": ["hoopje"], "niet_samen": ["stoet"],
		"grapjes": [
			{"id": "pop2", "ding": "pop2", "geluid": "kristal", "zin": "Ik ben een pop van sneeuw. Die zeggen niets.",
				"doet": [{"beeld": "pop2#2", "ms": 700}, {"beeld": "pop2#0", "ms": 100}],
				"derde_zin": "Dat was geen poot. Dat was een tak. Kijk maar niet.",
				"derde": [{"beeld": "pop2#2", "ms": 400}, {"geluid": "schuif"}, {"beeld": "pop2#1", "ms": 900}, {"beeld": "pop2#2", "ms": 500}, {"geluid": "schuiffluit_neer"}, {"beeld": "pop2#3", "ms": 900}, {"beeld": "pop2#0", "ms": 100}]},
			{"id": "bakblik", "ding": "bakblik", "geluid": "tjilp", "zin": "Vandaag glijden wij. Ja ja!",
				"doet": [{"beeld": "bakblik#1", "ms": 260}, {"beeld": "bakblik#0", "ms": 160}, {"beeld": "bakblik#1", "ms": 260}, {"beeld": "bakblik#2", "ms": 260}, {"beeld": "bakblik#0", "ms": 100}],
				"derde_zin": "Vandaag vallen wij ook. Maar zacht.",
				"derde": [{"beeld": "bakblik#2", "ms": 200}, {"geluid": "zoef"}, {"schuif": [70, 35], "ms": 420}, {"wacht": 700}, {"geluid": "plof"}, {"deeltjes": "sneeuw"}, {"beeld": "bakblik#1", "ms": 40}, {"schuif": [-70, -35], "ms": 1300}, {"beeld": "bakblik#0", "ms": 100}, {"terug": true}]}]}

const STANDEN := [
	{"naam": "Dot, het woord onder het ijs", "jaar": "", "beeld": {"topbord": "topbord_ijs"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["schaap@dot", "gast"]]},
	{"naam": "de zussen, de muts is weg", "jaar": "", "weg": ["deur_kier"], "beeld": {"topbord": "topbord_druipt#0", "muts": "muts_kaal#1", "pakjes": "pakjes_1"}, "met": ["bakblik"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["schaap@dot", "gast"], ["schaap", "gast2"]]},
	{"naam": "een brul van beneden", "jaar": "", "weg": ["pakjes"], "beeld": {"topbord": "topbord_springt#1", "muts": "muts_vliegt#1", "sneeuwpop": "sneeuwpop_neus", "pop2": "pop2#1"}, "met": ["bakblik"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["schaap@dot", "gast"]]},
	{"naam": "het rijm is goed, Vries is boven", "jaar": "", "weg": ["pakjes"], "beeld": {"topbord": "topbord_goed", "sneeuwpop": "sneeuwpop_mus#0"}, "met": ["bakblik", "deur_kier"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["schaap@dot", "gast"], ["pinguin", "gast2"]]},
	{"naam": "avond, het dal komt boven", "jaar": "", "avond": true, "weg": ["pakjes"], "beeld": {"topbord": "topbord_goed", "pop2": "pop2_weg", "hoopje": "sneeuwhoopje_puf#1"}, "met": ["bakblik", "stoet", "deur_kier"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["schaap@dot", "gast"]]}]

# ------------------------------------------------------------------ het bord

const STEENPLEK := Vector3(3.5, 10, 2)          ## het laatste woord: een losse steen, rechtsonder op het bord

## Het bord bij de hut: twee regels streepjes, het laatste woord een losse steen. ijs: een dikke bobbel ijs eroverheen; goed: de andere steen, die zacht blauw gloeit.
static func bordvorm(p := {}) -> Array:
	var v: Array = Top.topbord()
	for q in v: if q["z"] == 1 and q["y"] > 7 and q["y"] < 20 and q["x"] > -9 and q["x"] < 8: q["k"] = HOUT[1] if posmod(q["y"], 5) else HOUT[2]
	v = v.filter(func(q): return not (q["z"] == 2 and q["y"] < 20 and q["y"] > 7))
	if p.get("steen", true):
		var goed: bool = p.get("goed", false)
		for x in range(0, 8):
			for y in range(8, 13):
				if (x == 0 or x == 7) and (y == 8 or y == 12): continue
				Vorm.bx(v, x, y, 2, 1, 1, 1 if x in [0, 7] or y in [8, 12] else 2, (Palet.BLAUW[0] if y == 12 or x == 7 else Palet.BLAUW[1]) if goed else Palet.STEEN[1 if y > 8 else 3])
		for x in [1, 2, 3, 5, 6]: Vorm.verf(v, x, x, 10, 10, 3, 3, Palet.BLAUW[4] if goed else Palet.STEEN[5])
	return v

static func rijmbord(p := {}) -> Art.Plaat:
	var lijst: Array = [[Top.zacht(bordvorm(p)), 0, 0]]
	lijst.append([N.woorden("z", -4, -33, [[-11, 0, 9], [0, 0, 5], [7, 0, 8]], HOUT[5], 3), 0, 0])
	lijst.append([N.woorden("z", -4, -25, [[-11, 0, 6]], HOUT[5], 3), 0, 0])
	lijst.append([N.woorden("z", -4, -18, [[-11, 0, 5]], HOUT[5], 3), 0, 0])
	if p.get("goed", false): lijst.append([Teken.vel(["..a..", "..a..", "aawaa", "..a..", "..a.."], {"a": Palet.BLAUW[0], "w": Color.WHITE}, 10, -20), 0, 0])
	if p.has("ijs"): lijst.append([_ijs(1.0), 0, 0])
	return N.M.samen(lijst)

## De bobbel ijs, zoveel keer zo groot.
static func _ijs(m: float) -> Art.Plaat:
	var v: Array = []
	Vorm.ell(v, STEENPLEK.x, STEENPLEK.y, 3, 5.6 * m, 4.2 * m, 3.0 * m, Palet.WATER[1], {"e": 2.3})
	for q in v:
		if q["z"] < 2: q["k"] = Palet.WATER[2]
		if posmod(q["x"] - q["y"], 7) == 0: q["k"] = Color.WHITE
		elif posmod(q["x"] - q["y"], 7) == 1: q["k"] = Palet.WATER[0]
	for x in range(0, 8, 2): for y in 1 + Ruis.heel(x, 3, 2) % 4: Vorm.bx(v, x, roundi(STEENPLEK.y - 4 * m) - y, 4, 1, 1, 1, Palet.WATER[0])
	for q in [[-1, 14], [0, 14], [1, 14], [2, 14], [4, 14], [5, 14]]: Vorm.bx(v, q[0], roundi(q[1] * (0.6 + 0.4 * m)), 3, 1, 1, 2, S[0])
	var a := Art.bak(v)
	return a

## Het ijs gaat eraf. brul: 0 barst, 1 springt, 2 de laatste stukjes. brood: 0 het brood erop en stoom, 1 het druipt, 2 de laatste druppels.
static func ijswegs(p := {}) -> Art.Plaat:
	var k: int = p.beeld
	var lijst: Array = [[rijmbord({}), 0, 0]]
	var d := Color("#7FA6BE")
	if p.hoe == "brul":
		if k == 0:
			lijst.append([_ijs(1.0), 0, 0])
			lijst.append([Teken.vel(["....d......", "...d...d...", "..dd..d....", "....ddd....", "...d..dd...", "..d.....d..", ".d......d.."], {"d": d}, 2, -18), 0, 0])
		var stuk := [["cccc..", "cwaabc", "caabbc", ".cbbc.", "..cc.."], [".cc.", "cwac", "cabc", ".cc."], [".ccccc", "cwaabc", "cabbc.", "cccc.."], ["..c..", ".cac.", "cwabc", ".cbc.", "..c.."], ["ccc", "cac", ".cc"]]
		for i in ([] if k == 0 else range(14)):
			var h := -PI * 0.95 + Ruis.punt(i, 1, 4) * PI * 1.1
			var r: float = ([0.0, 16.0, 34.0][k]) * (0.6 + 0.7 * Ruis.punt(i, 2, 4))
			lijst.append([Teken.vel(stuk[i % 5], {"a": Palet.WATER[0], "b": Palet.WATER[2], "c": Palet.WATER[4], "w": Color.WHITE}, 0, 0), roundi(4 + cos(h) * r * 1.5), roundi(-14 + sin(h) * r + (r * 0.5 if k == 2 else 0.0))])
	else:
		if k < 2: lijst.append([_ijs([0.9, 0.62][k]), 0, 0])
		if k == 0:
			var b: Array = []
			Vorm.ell(b, 0, 0, 0, 6.0, 3.0, 3.0, Palet.HERFST[2], {"e": 2.4})
			for q in b:
				if q["y"] > 0: q["k"] = Palet.HERFST[1]
				if posmod(q["x"], 4) == 0 and q["y"] > 0: q["k"] = Palet.PLEISTER[0]
			lijst.append([Art.bak(b), 2, -26])
			for i in 3: lijst.append([Teken.vel([".a.", "a..", ".a.", "..a", ".a."], {"a": S[2]}, 0, 0), -8 + i * 8, -40 - (i % 2) * 4])
		for i in [5, 9, 6][k]:
			lijst.append([Teken.vel([".a.", "aba", ".b."] if i % 3 else ["a", "b"], {"a": Palet.WATER[1], "b": Palet.WATER[3]}, 0, 0), -4 + i * 5 % 22, -9 + (i * 7 + k * 5) % 22])
		lijst.append([Teken.vel([["..aa..", ".abba."], ["..aaaaa...", ".abbbbbba.", "..aaaaa..."], ["..aaaaaaa....", ".abbbbbbbbaa.", "..aabbbbbaa..", "....aaaa....."]][k], {"a": Palet.WATER[1], "b": Palet.WATER[2]}, 0, 0), 0, 9])
	return N.M.samen(lijst)

# ------------------------------------------------------------------ de brief van de mol

## Hetzelfde hoopje als overal, nu wit. puf 0 tot 2; oog: twee oogjes in het gat.
static func hoop(p := {}):
	var v := _hoopvorm()
	if not (p.has("puf") or p.has("oog")): return v
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if p.has("puf"): lijst.append([N.pufwolk(p.puf), 1, 0])
	if p.has("oog"): lijst.append([Teken.vel(["w..w", "k..k"], {"w": WIT[0], "k": N.OOG}, -2, 0), 1, -8])
	return N.M.samen(lijst)

static func _hoopvorm() -> Array:
	var v: Array = []
	for x in range(-6, 7):
		for z in range(-6, 7):
			var d := Vector2(x, z).length() / 5.4
			if d > 1.0 + (Ruis.punt(x, z, 4) - 0.5) * 0.22: continue
			var g := Vector2(x - 0.6, z - 0.6).length()
			var h := maxi(1, roundi((1.0 - d * d) * 6.6 + (Ruis.punt(x, z, 6) - 0.5) * 1.3))
			if g < 2.6: h = maxi(1, h - 2)
			for y in range(maxi(0, h - 3), h):
				var c: Color = S[0 if y == h - 1 else 2]
				if g < 2.6: c = Color("#59413F")
				elif g < 3.4: c = Palet.AARDE[1]
				elif d > 0.86: c = Palet.AARDE[2] if Ruis.punt(x, z, 9) > 0.45 else S[1]
				v.append({"x": x, "y": y, "z": z, "k": c})
	for q in [[-7, 2], [5, 5], [3, -7], [-3, 6]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, Palet.AARDE[2])
	return v

const SCHORS := [Color("#D9B48F"), Color("#C49A74"), Color("#A87F5F"), Color("#8A664F"), Color("#6A4C40")]

## Een stuk schors zo groot als Komma, met drie krassen onder elkaar: een steen, een poot en een hart. Leunt tegen het hoopje.
static func schors(_p := {}) -> Art.Plaat:
	return Art.Plaat.new(_schorsbeeld(17, 24, 1), -8, -22)

static func bewijs(_p := {}) -> Art.Plaat:
	return Art.Plaat.new(_schorsbeeld(48, 58, 3), -24, -58)

static func _schorsbeeld(b: int, h: int, m: int) -> Image:
	var img := N.leeg_beeld(b + 2, h + 2)
	for y in h:
		var in_ := roundi((sin(y * 0.55 / m) * 0.8 + Ruis.vlek(0, y, 4.0 * m, 3) * 2.0) * m * 0.7)
		var uit := roundi((sin(y * 0.41 / m + 2.0) * 0.8 + Ruis.vlek(9, y, 4.0 * m, 5) * 2.0) * m * 0.7)
		for x in range(in_, b - uit):
			var k: Color = SCHORS[1]
			var nerf := Ruis.vlek(x * 1.0, y * 0.22, 2.4 * m, 7)
			if nerf > 0.68: k = SCHORS[2]
			elif nerf < 0.30: k = SCHORS[0]
			if x - in_ < m or y > h - 1 - m: k = SCHORS[3]
			elif b - uit - x <= m or y < m: k = SCHORS[0]
			img.set_pixel(x + 1, y + 1, k)
	var kras: Array = [[["..ddd..", ".dllld.", "dlllldd", "dllllld", ".ddddd."], 0], [["d..d..d", "d..d..d", "..ddd..", ".ddddd.", "..ddd.."], 1], [[".dd.dd.", "ddddddd", "ddddddd", ".ddddd.", "..ddd..", "...d..."], 2]]
	for q: Array in kras:
		var r: Array = q[0]
		for yy in r.size() * m:
			for xx in 7 * m:
				var c: String = r[yy / m][xx / m]
				if c == ".": continue
				N.stip(img, (b + 2) / 2 - 3 * m - 1 + xx + (1 if q[1] == 1 else 0) * m, (2 + q[1] * 7) * m + yy + (1 if m > 1 else 0), SCHORS[4] if c == "d" else SCHORS[1])
	return N.omlijn(img, Color("#59413F"))

# ------------------------------------------------------------------ de tweede sneeuwpop

## Half zo hoog als de eerste, drie scheve bollen, een blauwe helm met een deuk (zonder lamp), een roze neus. 0 staat, 1 schuift de helm recht met een brede
## poot, 2 kijkt opzij, 3 zakt weg, 4 (pop2_weg) een rond kuiltje.
static func pop2(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	if k == 4:
		for x in range(-6, 7):
			for z in range(-6, 7):
				var d := Vector2(x, z).length()
				if d > 6.2: continue
				Vorm.bx(v, x, 0, z, 1, 1 if d < 4.4 else (3 if d < 5.6 else 1), 1, S[0] if d > 4.4 else (S[4] if d > 2.6 else Palet.AARDE[4]))
		return Top.zacht(v)
	var zak := -9 if k == 3 else 0
	Vorm.ell(v, 0, 3.4 + zak * 0.5, 0, 5.4, 4.2, 5.4, S[0], {"e": 2.3, "ymin": 0})
	Vorm.ell(v, 0.6, 9 + zak * 0.8, 0.8, 4.2, 3.4, 4.2, S[0], {"e": 2.3})
	Vorm.ell(v, -0.2, 14 + zak, -0.4, 3.9, 3.6, 3.9, S[0], {"e": 2.4})
	v = v.filter(func(q): return q["y"] >= 0)
	for q in v: if q["y"] < 2: q["k"] = S[2]
	var h := 14 + zak
	var draai: int = 1 if k == 2 else 0
	for z in [-2, 1]: Vorm.oog(v, h, z + draai, 1 if k == 1 else 2, N.OOG)
	Vorm.ell(v, 4.4, h - 1, draai * 0.6, 1.1, 1.0, 1.0, Palet.ROZE[3])
	for t in ([[-1, 1], [1, -1]] if k != 1 else [[1, -1]]):                                     # twee takjes
		if k == 3: break
		Vorm.tak(v, Vector3(0, 9, t[0] * 4), Vector3(1, 12, t[0] * 9), 0.0, HOUT[5])
		Vorm.tak(v, Vector3(1, 11, t[0] * 7), Vector3(3, 13, t[0] * 8), 0.0, HOUT[5])
	var b: Array = Palet.BLAUW                                                                      # de helm
	var scheef: float = 0.0 if k == 1 else 1.0
	for y in 5: Vorm.cil(v, -0.2, h + 2 + y, -0.4 + scheef * y * 0.35, [4.8, 4.6, 4.2, 3.4, 2.2][y], 1, b[3] if y else b[4])
	for q in v: if q["y"] in [h + 4, h + 5] and q["x"] >= 1 and q["x"] <= 3 and q["z"] in [1, 2] and q["k"] == b[3]: q["k"] = b[4]
	Vorm.verf(v, -9, 9, h + 6, h + 6, -9, 9, b[2])
	Vorm.bx(v, 4, h + 2, -3, 2, 1, 6, b[4])
	if k == 1:                                                                                      # die poot is geen tak
		Vorm.tak(v, Vector3(2, 8, 5), Vector3(5, 14, 6), 1.2, Palet.GROT[3])
		Vorm.ell(v, 5, 17, 5, 1.8, 2.4, 2.6, Palet.ROZE[1])
		for z in [3, 5, 7]: Vorm.bx(v, 6, 19, z, 1, 2, 1, WIT[0])
	return Top.zacht(v)

# ------------------------------------------------------------------ de rest

const WARM := [Palet.LICHT, Palet.LICHT_D, Color("#FFF6D6"), Color("#E9B06A")]

## De rode deur van de hut op een kier: hij draait naar binnen, en er valt een streep warm licht over de stoep en de sneeuw. Zelfde voetpunt als de hut.
static func kier(_p := {}) -> Art.Plaat:
	var v: Array = []
	for y in 20:
		for z in range(-5, 6):
			if Vector2(z, maxf(0.0, y - 15.0)).length() >= 5.2: continue
			var c: Color
			if z >= 1:                                       # de kamer: een lichte wand, en onderaan de vloer
				c = WARM[2] if z > 1 and z < 5 and y > 4 else WARM[0]
				if y < 4: c = WARM[3] if posmod(z + y, 3) == 0 else WARM[1]
			else:
				c = Palet.ROOD[1] if z == 0 else Palet.ROOD[2 if posmod(z, 2) else 3]      # de rand van de deur vangt licht; de planken staan schuin
				if [[13, -2], [14, -3], [14, -1], [14, -2], [15, -3], [15, -1], [15, -2], [16, -3], [16, -1]].has([y, z]): c = WARM[0]
				if y in [9, 10] and z == -1: c = Palet.GEEL[2]
			v.append({"x": 1, "y": y, "z": z, "k": c})
	var deur := Art.bak(v)
	var img := Image.create_empty(120, 110, false, Image.FORMAT_RGBA8)
	var o := Vector2i(60, 60)
	for yy in img.get_height():
		for xx in img.get_width():
			for laag in [[1.0, 2.0, 6.0], [0.0, 6.0, 27.0]]:                             # de stoep ligt een voxel hoger dan de sneeuw
				var q := Vector2(yy - o.y + laag[0] * 2.0 + (xx - o.x) / 2.0, yy - o.y + laag[0] * 2.0 - (xx - o.x) / 2.0) / 2.0
				if q.x < laag[1] or q.x >= laag[2]: continue
				var ver := (q.x - 2.0) / 25.0
				if q.y < 0.6 - ver * 1.5 or q.y > 5.4 + ver * 6.5: continue
				if ver > 0.55 and (xx + yy) % 2: continue                               # het rafelt uit
				img.set_pixel(xx, yy, Color(WARM[1], 0.62 - 0.30 * ver))
	img.blend_rect(deur.img, Rect2i(Vector2i.ZERO, deur.img.get_size()), o + Vector2i(deur.dx, deur.dy))
	return Art.Plaat.new(img, -o.x, -o.y)

## Wat hier licht geeft houdt 's avonds de kleur van overdag.
static func _blijft_licht(e, naam: String) -> void:
	var dag: Art.Plaat = e.platen["afl3"][naam]
	if not e.platen["afl3"].has(naam + "@avond"): return
	var av: Art.Plaat = e.platen["afl3"][naam + "@avond"]
	for y in dag.img.get_height():
		for x in dag.img.get_width():
			var k := dag.img.get_pixel(x, y)
			if k.a < 0.9 or WARM.any(func(w: Color) -> bool: return w.is_equal_approx(k)): av.img.set_pixel(x + dag.dx - av.dx, y + dag.dy - av.dy, k)

## Een hoopje pakjes in bruin papier naast de mand. n: 2 of 1.
static func pakhoop(p := {}) -> Array:
	var v: Array = Fig3.pakje({"soort": 0})
	var top := 0
	for q in v: if absi(q["x"]) > 3 and absi(q["z"]) > 2: top = maxi(top, q["y"])
	if p.get("n", 2) > 1:
		for q in Fig3.pakje({"soort": 2}): v.append({"x": q["x"] - 1, "y": q["y"] + top + 1, "z": q["z"], "k": q["k"]})
	return v

static func _schoorsteen() -> Art.Plaat:
	var st: Array = []
	for y in range(-6, 12):
		for x in range(-3, 4):
			for z in range(-3, 4):
				if absi(x) < 3 and absi(z) < 3 and y < 11: continue
				var c: Color = Palet.STEEN[[1, 2, 2][Ruis.heel((x + z + 20) / 3 + y / 3, y / 3, 3) % 3]]
				st.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[3] if posmod(y, 3) == 0 else c})
	Vorm.ell(st, 0.5, -4, 3.5, 5.2, 2.6, 3.6, Top.DAK[0], {"e": 2.2, "ymin": -6})
	Vorm.bx(st, -4, 11, -4, 9, 2, 9, Palet.STEEN[1])
	Vorm.bx(st, -2, 13, -2, 5, 1, 5, Palet.STEEN[4])
	return Top.zacht(st)

## De schoorsteen zonder muts. De rook krult en wordt een hartje: drie beeldjes, een lus.
static func kaal(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	return N.M.samen([[_schoorsteen(), 0, 0], [Top._wolkje(2.4), [-1, 1, 0][k], -31 - k], [Top._wolkje(3.0), [2, 0, 3][k], -38 - k], [Teken.vel(Top.HART if k else Top.HARTJE, Top.HART_KL), 5 + k * 2, -46 - k * 4]])

## De brul blaast de muts van de schoorsteen: 0 hij komt los, 1 hoog in de lucht, 2 hij zakt weer, scheef.
static func muts_vliegt(p := {}) -> Art.Plaat:
	var k: int = p.beeld
	var m: Array = []
	Top._muts(m, [16, 34, 22][k], [1.2, 1.0, 1.0][k], [0, 1, 1][k])
	return N.M.samen([[_schoorsteen(), 0, 0], [Top._wolkje(3.4), -6, -31], [Top._wolkje(4.0), 5, -33], [Top.zacht(m), [0, 7, 3][k], 0]])

## De sneeuwpop met een mus in plaats van zijn oorwarmers (die heb jij), of zonder neus (die is even weggebruld).
static func pop(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = Top.sneeuwpop({"beeld": k})
	if p.get("mus", false): v = v.filter(func(q): return not q["k"] in Palet.MINT)
	if not p.get("neus", true): v = v.filter(func(q): return not q["k"] in [Palet.HERFST[2], Palet.HERFST[3]])
	var lijst: Array = [[Top.zacht(v), 0, 0]]
	if p.get("mus", false):
		var top := 0
		for q in v: top = maxi(top, q["y"])
		var hx: int = [3, 0, 7, 3, 3, 3, 0, 6][k]
		lijst.append([Fig3.mus3({"beeld": [2, 3, 0, 3, 2, 3, 1, 1][k]}), hx, -2 * top - 1 - (5 if k == 2 else 0)])
	return N.M.samen(lijst)

## De rij lichtjes: het hele dal loopt de berg op, met lantaarns. Hoort bij de avond; het voetpunt is dat van de berg.
static func stoet(p := {}) -> Art.Plaat:
	var k: int = p.beeld
	var img := N.leeg_beeld(120, 82)
	for i in 15:
		var t := (i + k / 3.0) / 15.0
		var q := Vector2(8 + t * 78.0, 70 - t * 34.0 + sin(t * 10.0) * 6.0)
		var x := roundi(q.x)
		var y := roundi(q.y) - (1 if (i + k) % 3 == 0 else 0)
		for d in [[-2, 0], [2, 0], [0, -2], [0, 2], [-1, -1], [1, 1], [-1, 1], [1, -1]]: N.stip(img, x + d[0], y + d[1], Color(Palet.LICHT_D, 0.45))
		for d in [[-1, 0], [1, 0], [0, -1], [0, 1]]: N.stip(img, x + d[0], y + d[1], Palet.VUUR)
		N.stip(img, x, y, Palet.LICHT)
		N.stip(img, x, y + 2, Color("#5A4A7A"))
	return Art.Plaat.new(img, -44, 4)
