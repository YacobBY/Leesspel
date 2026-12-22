# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het strand in aflevering 6. Overdag hangt Tjilp de lampjes op, ze zijn half klaar. 's Avonds het feest: lampjes, slingers in jouw kleur, Stoer op zijn stoeltje, de bak sneeuw van
## Vries, een sok van de zussen, en alle vaste beestjes die je dit jaar aantikte.
const M := preload("res://erbij6/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const WIT: Array = Palet.WITHOUT
const LEVEND := ["koelte", "lampjes"]
const PALEN := [[8, 262], [72, 246], [134, 230], [180, 136]]      ## de stokken langs de vloedlijn, in px; het laatste punt is de voorsteven van het wrak
const HOOG := 50
const FEEST := ["en", "feest_begint", ["niet", "feest_klaar"]]

## De vierentwintig vaste beestjes, elk op een eigen plek: [plaat, x, y] (px van het midden). De volgorde is die van het plakboek: nummer k is er als het kind 3k grapjes vond.
const BEESTJES := [["bakkerij", 100, 208], ["bijenwei", 362, 262], ["boomhut", 340, 300], ["bosrand", 388, 146], ["grot", 262, 66], ["haven", 26, 186], ["holleboom", 206, 336], ["kermis", 284, 340], ["markt", 300, 200], ["moeras", 270, 262], ["moestuin", 188, 280],
	["molen", 352, 212], ["molenbinnen", 196, 104], ["openplek", 386, 196], ["post", 86, 226], ["ruine", 300, 346], ["sneeuwtop", 222, 286], ["station", 40, 52], ["sterrenwacht", 380, 238], ["strand", 336, 262], ["tunnel", 88, 116], ["vijver", 14, 232], ["vuurtoren", 222, 96], ["zolder", 378, 342]]

static func tabel() -> Dictionary: return M.tabel().merged({"lampjes": lampjes, "koelte": koelte, "sok6": sok, "vlieger6": vlieger})

static func bouw(e) -> void:
	M.krasje(e, "strandbord")
	var q: Vector2 = e.p.voxel(PALEN[2][0], PALEN[2][1])
	e.ding("lampjes", [["lampjes_half", "lampjes", {}], ["lampjes_aan#0", "lampjes", {"aan": true, "beeld": 0}], ["lampjes_aan#1", "lampjes", {"aan": true, "beeld": 1}], ["lampjes_uit", "lampjes", {"heel": true}]], q.x, q.y, {"schaduw": false, "gloed": true, "vlak": [4, 180, 170, 84]})
	M.helder(e, "afl6", ["lampjes_aan#0", "lampjes_aan#1"], 1.5)
	q = e.p.voxel(181, 84)
	var sl := func(k: String) -> Dictionary: return {"kleur": k, "zak": 12.0, "punten": [[-62, 6], [0, 0], [141, -30]]}
	e.ding("slingers", [["strand_goud", "slinger6", sl.call("goud")], ["strand_rood", "slinger6", sl.call("rood")], ["strand_roze", "slinger6", sl.call("roze")]], q.x, q.y, {"d": -30, "schaduw": false, "als": "feest_begint"})
	q = e.p.voxel(28, 324)
	e.ding("koelte", [["koelte#0", "koelte", {"beeld": 0}], ["koelte#1", "koelte", {"beeld": 1}]], q.x, q.y, {"lus": 2, "ms": 1100, "als": FEEST, "schaduw": ["zuil", {"r": 6.0, "h": 6}], "blok": []})
	e.ding("stoeltje_s", [["stoel_feest", "stoeltje_s", {}]], 74, 60, {"d": -12, "als": FEEST, "schaduw": ["zuil", {"r": 4.0, "h": 14}]})
	e.ding("sok", [["sok", "sok6", {}]], 74, 60, {"d": -11, "als": FEEST, "schaduw": false, "vlak": [194, 194, 26, 32]})      # over de buitenkant van de rug: Stoer zit ervoor, met zijn gezicht vrij
	# de vlieger van Stoer: de lijn begint in zijn poot. Eerst klimt hij (op#0 tot #3), daarna trekt hij heen en weer
	e.ding("vlieger_mol", [["vlieger_mol#0", "vlieger6", {"hoog": 148, "zwaai": 0}], ["vlieger_mol#1", "vlieger6", {"hoog": 151, "zwaai": 1}]] + range(4).map(func(k): return ["vlieger_mol_op#%d" % k, "vlieger6", {"hoog": 58 + k * 26, "zwaai": k % 2}]), 69.5, 54.5, {"d": 300, "lus": 2, "ms": 700, "als": FEEST, "schaduw": false, "gloed": true})
	M.helder(e, "afl6", ["vlieger_mol#0", "vlieger_mol#1", "vlieger_mol_op#0", "vlieger_mol_op#1", "vlieger_mol_op#2", "vlieger_mol_op#3"], 1.0)
	e.staat_in_de_weg("koelte", [47, 127, 62, 140])
	e.tikvlak("beestjes", [326, 244, 56, 72], {"als": FEEST, "d": 400})       # waar de drie eerste zitten; elk beestje heeft ook een eigen id
	for k in BEESTJES.size():
		var b: Array = BEESTJES[k]
		q = e.p.voxel(b[1], b[2])
		var lucht: bool = b[0] in ["bijenwei", "grot", "molenbinnen", "openplek", "station", "sterrenwacht", "haven", "vuurtoren", "vijver"]
		e.vreemd("beestje_%d" % k, "plakboek_beestjes", [b[0] + "#1"], q.x, q.y, {"d": (300 if b[0] in ["bijenwei", "openplek", "sterrenwacht"] else (-10 if lucht else 24)), "bij": {"als": FEEST if k < 3 else ["en", FEEST, ["grapjes", 3 * k]]}})

static func gegevens() -> Dictionary:
	var ids := BEESTJES.map(func(b): return "beestje_%d" % BEESTJES.find(b))
	return {
		"staan": {"rots": [62, 84, 0], "feest_mol": [69.5, 54.5, 0], "feest_beer": [99, 155, 0], "feest_pinguin": [55, 141, 0], "feest_uil": [29.5, 20.5, 0], "feest_draak": [48, -44, 3]},
		"wissel": ["rots"], "eigen_zit": ["feest_beer", "feest_pinguin", "feest_mol", "feest_uil", "feest_draak"],
		"niet_samen": ["koelte", "stoeltje_s", "sok", "slingers", "beestjes", "vlieger_mol"] + ids,
		"samen": [["speler", "maatje", "gast", "rots"], ["feest_beer", "feest_flap"], ["feest_pinguin", "feest_tjilp"]],
		"toestanden": M.krasstand(["strandbord"]).merged({
			"lampjes": [{"als": "feest_begint", "beeld": "lampjes_aan"}, {"beeld": "lampjes_half"}],
			"vliegers": [{"als": "feest_begint", "beeld": "vliegers_op"}], "vlieger_mol": [{"als": "feest_gevierd", "beeld": "vlieger_mol"}, {"beeld": "leeg"}],
			"slingers": [{"als": ["dal", "kleur", "rood"], "beeld": "strand_rood"}, {"als": ["dal", "kleur", "roze"], "beeld": "strand_roze"}, {"beeld": "strand_goud"}]})}

const ALLE := ["beestje_0", "beestje_1", "beestje_2", "beestje_3", "beestje_4", "beestje_5", "beestje_6", "beestje_7", "beestje_8", "beestje_9", "beestje_10", "beestje_11", "beestje_12", "beestje_13", "beestje_14", "beestje_15", "beestje_16", "beestje_17", "beestje_18",
	"beestje_19", "beestje_20", "beestje_21", "beestje_22", "beestje_23"]
const STANDEN := [
	{"naam": "overdag: de lampjes half", "beeld": {"strandbord": "strandbord_kras", "lampjes": "lampjes_half"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["vogel", "gast"], ["leeuw", "rots"]]},
	{"naam": "het feest", "licht": "avond", "beeld": {"lampjes": "lampjes_aan#0", "slingers": "strand_goud", "vliegers": "vliegers_op"}, "met": ["slingers", "koelte", "stoeltje_s", "sok", "vlieger_mol"] + ALLE,
		"dieren": [["konijn@speler", "feest"], ["muis@komma", "maatje"], ["gans@dons", "feest_dons", "blijA"], ["kangoeroe@bakker", "feest_bol", "blijA"], ["konijn@knol", "feest_knol"], ["poes@dommel", "feest_dommel"], ["vos@schipper", "feest_roest"], ["hond@postbode", "feest_flap", "blijA"], ["vogel", "feest_tjilp", "juichA"],
			["leeuw", [19.5, -13.5, 3]], ["wasbeer", [-1.25, 25.25, 0]], ["mol", "feest_mol", "zit"], ["beer", "feest_beer", "slaaptA"], ["pinguin", "feest_pinguin"], ["uil", "feest_uil"], ["draak", "feest_draak"]]}]

# ------------------------------------------------------------------ modellen

const KLEUREN := [Color("#FBD673"), Color("#F3A9BA"), Color("#9DD5BF"), Color("#8DBCE4"), Color("#F0AA69")]

## Het snoer met gekleurde lampjes aan stokken langs de vloedlijn. gewoon: half; het eerste stuk hangt, de rest ligt nog in het zand. heel: alles hangt. aan: en het brandt (twee beeldjes, ze twinkelen).
static func lampjes(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var heel: bool = aan or p.get("heel", false)
	var k := int(p.get("beeld", 0))
	var b := 276
	var h := 190
	var o := Vector2i(PALEN[2][0] + 2, 150)                      # het voetpunt van de derde stok in de plaat
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var pal: Array = PALEN.map(func(q): return Vector2i(q[0] - PALEN[2][0], q[1] - PALEN[2][1]) + o)
	var lamp := func(x: int, y: int, i: int, brandt: bool) -> void:
		var c: Color = KLEUREN[i % 5]
		if brandt:
			var r := 8.0 if (i + k) % 3 else 6.0
			for dy in range(-8, 9):
				for dx in range(-8, 9):
					var d := Vector2(dx, dy).length() / r
					if d > 1.0 or x + dx < 0 or x + dx >= b or y + 3 + dy < 0 or y + 3 + dy >= h: continue
					if img.get_pixel(x + dx, y + 3 + dy).a < 0.4: img.set_pixel(x + dx, y + 3 + dy, Color(c.lerp(Palet.LICHT, 0.5), 0.34 if d < 0.55 or (dx + dy) % 2 == 0 else 0.16))
		var kl := {"h": Palet.HOUT[5], "a": Palet.LICHT if brandt else c.lightened(0.45), "c": c, "d": c.darkened(0.22)}
		var q := Teken.vel([".hh.", ".cc.", "cacd", "caad" if brandt else "cccd", "cccd", ".dd."], kl).img
		img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(x - 2, y))
	for i in 3:
		var m: Vector2i = pal[i]
		if i < 2 or heel:
			for y in HOOG:
				for x in 2: img.set_pixel(clampi(m.x + x, 0, b - 1), m.y - y, Palet.HOUT[2 if x else 4] if y % 11 else Palet.HOUT[5])
			for x in range(-4, 6): img.set_pixel(clampi(m.x + x, 0, b - 1), m.y + 1, Palet.ZAND[4])
			for x in range(-3, 5): img.set_pixel(clampi(m.x + x, 0, b - 1), m.y, Palet.ZAND[2])
		else:                                                      # deze stok ligt nog klaar
			for x in range(-18, 18):
				for y in 2: img.set_pixel(clampi(m.x + x, 0, b - 1), m.y - 2 + y + x / 6, Palet.HOUT[2 if y == 0 else 4])
	var nr := 0
	for i in pal.size() - 1:
		var a: Vector2i = pal[i] - Vector2i(0, HOOG - 2)
		var c: Vector2i = pal[i + 1] - Vector2i(0, HOOG - 2)
		if i > 1 and not heel: break
		var n := absi(c.x - a.x)
		for x in n + 1:
			var t := float(x) / n
			var y := roundi(lerpf(a.y, c.y, t) + sin(PI * t) * (n * 0.16))
			img.set_pixel(a.x + x, y, Palet.HOUT[5])
			if x % 14 == 9 and x < n - 4:
				lamp.call(a.x + x, y + 1, nr, aan)
				nr += 1
	if not heel:                                                  # de rest van het snoer: van de stok naar beneden, en dan in lussen in het zand
		var c := Curve2D.new()
		for q in [[62, 14], [74, 20], [90, 18], [96, 10], [86, 6], [78, 12], [86, 24], [104, 22], [112, 12], [104, 6], [98, 14], [106, 28], [120, 22], [128, 14]]: c.add_point(Vector2(pal[2]) + Vector2(q[0], q[1]))
		var i := 0
		for q in c.tessellate(3, 4.0):
			i += 1
		for s in int(c.get_baked_length()):
			var q := Vector2i(c.sample_baked(s).round())
			img.set_pixelv(q, Palet.HOUT[5])
		for s in range(8, int(c.get_baked_length()), 15):
			var q := Vector2i(c.sample_baked(s).round())
			lamp.call(q.x, q.y, nr, false)
			nr += 1
	return Art.Plaat.new(img, -o.x, -o.y)

## De koelte van Vries: een houten bak vol sneeuw met een schepje, en een rij van drie kleine beestjes die op hun beurt wachten. 1: de rij schuift op, de voorste heeft een balletje.
static func koelte(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for x in range(-7, 8):
		for z in range(-6, 7):
			var rand := absi(x) == 7 or absi(z) == 6
			if rand: for y in 7: v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[2 if y % 3 else 4]})
			else: Vorm.bx(v, x, 6 + int(1.6 * maxf(0.0, 1.0 - Vector2(x / 7.0, z / 6.0).length())), z, 1, 2, 1, Palet.SNEEUW[0 if (x + z) % 3 else 2])
	Vorm.tak(v, Vector3(-3, 8, -2), Vector3(-7, 15, -4), 0.0, Palet.HOUT[3])
	Vorm.bx(v, -3, 7, -3, 3, 2, 3, Palet.STEEN[3])
	for q in [[2, 9, 2], [3, 9, -2]]: Vorm.ell(v, q[0], q[1], q[2], 1.6, 1.6, 1.6, Palet.SNEEUW[0])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	var kl := {"o": Palet.HERFST[3], "O": Palet.HERFST[4], "k": M.OOG, "w": WIT[0], "g": Palet.LOOF[3], "G": Palet.LOOF[5], "y": Palet.GEEL[2], "Y": Palet.GEEL[4], "s": Palet.STEEN[2], "S": Palet.STEEN[4], "p": Palet.ROZE[2], "z": Palet.SNEEUW[0], "Z": Palet.SNEEUW[4]}
	var kuiken := ["...y....", "..yyyy..", ".ykyyky.", ".yyoOyy.", "yyyyyyyy", "yyyyyyyY", ".yyyyyY.", "..O..O.."]
	var kikker := [".ww..ww.", ".wk..wk.", "gggggggg", "gGGGGGGg", "gwwwwwwg", ".gwwwwg.", "gg.gg.gg"]
	var muis := ["ss...ss.", "sps.sps.", ".sssss..", "skssskSp", ".sspss..", ".sssssS.", "..s..s.S"]
	var rij := [kuiken, kikker, muis]
	for i in 3:
		var j := (i + k) % 3
		var x := 15 - i * 13
		var y := 19 + (i % 2) * 2 - (2 if k == 1 and i == 0 else 0)
		lijst.append([Teken.vel(rij[j], kl, -4, -7), x, y])
	if k == 1: lijst.append([Teken.vel([".zz.", "zzzZ", "zzZZ", ".ZZ."], kl, -2, -2), 23, 5])
	return M.samen(lijst)

## De vlieger van Stoer, groter dan alle andere, met een helm erop en vijf strikjes aan zijn staart. De lijn loopt met een boog van zijn poot omhoog. Het voetpunt is dat van Stoer.
static func vlieger(p := {}) -> Art.Plaat:
	var hoog := float(p.get("hoog", 148))
	var z := int(p.get("zwaai", 0))
	const B := 92
	const H := 206
	var o := Vector2(54, 202)                                     # het voetpunt in de plaat
	var poot := o + Vector2(18, -30)                               # houding `houdt`: hij staat op zijn stoeltje, met zijn poot omhoog
	var m := o + Vector2(-9.0 + (3.0 if z else 0.0), -hoog)
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var c := Curve2D.new()                                        # de lijn, met een buik in de wind
	c.add_point(poot, Vector2.ZERO, Vector2(7.0, -hoog * 0.30))
	c.add_point(m + Vector2(0, 8), Vector2(5.0, hoog * 0.34), Vector2.ZERO)
	for s in int(c.get_baked_length()):
		var q := Vector2i(c.sample_baked(s).round())
		if q.x >= 0 and q.y >= 0 and q.x < B and q.y < H: img.set_pixelv(q, WIT[0])
	var t := Penseel.new(B, H)
	t.vh([[m.x, m.y - 22], [m.x + 16, m.y - 5], [m.x, m.y - 5]], Palet.GEEL, {"toon": 1})
	t.vh([[m.x, m.y - 22], [m.x - 16, m.y - 5], [m.x, m.y - 5]], Palet.BLAUW, {"toon": 1})
	t.vh([[m.x, m.y + 19], [m.x + 16, m.y - 5], [m.x, m.y - 5]], Palet.BLAUW, {"toon": 2})
	t.vh([[m.x, m.y + 19], [m.x - 16, m.y - 5], [m.x, m.y - 5]], Palet.GEEL, {"toon": 2})
	t.ov(m.x, m.y - 4, 6.5, 6.0, [WIT[0], WIT[1]], {"toon": 0})        # een wit rondje met zijn helm
	t.bk(m.x - 4.4, m.y - 4.4, m.x + 4.4, m.y - 2.6, Palet.BLAUW, {"toon": 4, "lijn": false, "glad": true})
	t.ov(m.x, m.y - 5.4, 3.4, 2.8, Palet.BLAUW, {"toon": 3, "lijn": false, "glad": true})
	var kl := [Palet.ROOD, Palet.GEEL, Palet.MINT, Palet.ROZE, Palet.BLAUW]      # de staart, met strikjes
	var vorig := Vector2(m.x, m.y + 19)
	for i in 5:
		var q := Vector2(m.x - 7.0 - i * 4.2 + sin(i * 1.7 + z * 1.6) * 4.0, m.y + 24.0 + i * 5.6)
		if q.y > H - 6: break
		t.st([[vorig.x, vorig.y], [q.x, q.y]], 1.0, [WIT[1]], {"lijn": false, "glad": true})
		t.vh([[q.x, q.y], [q.x - 4, q.y - 2.5], [q.x - 4, q.y + 2.5]], kl[i], {"toon": 1, "glad": true})
		t.vh([[q.x, q.y], [q.x + 4, q.y - 2.5], [q.x + 4, q.y + 2.5]], kl[i], {"toon": 2, "glad": true})
		vorig = q
	var v := t.klaar()
	img.blend_rect(v, Rect2i(Vector2i.ZERO, v.get_size()), Vector2i.ZERO)
	return Art.Plaat.new(img, -int(o.x), -int(o.y))

## Een gebreide sok met een kaartje eraan, over de buitenkant van de rug van het stoeltje; de teen wijst van Stoer af. Hoort op de plaats van het stoeltje.
static func sok(_p := {}) -> Art.Plaat:
	var t := Penseel.new(30, 34)
	var r := [Palet.MINT[1], Palet.MINT[2], Palet.MINT[3], Palet.MINT[4], Palet.MINT[5]]
	t.vh([[8, 4], [17, 3], [17, 17], [25, 21], [25, 27], [12, 27], [8, 20]], r, {"toon": 1})
	for y in [7, 12]: t.st([[8, y + 1], [17, y]], 2.4, [WIT[0]], {"op": true, "lijn": false, "glad": true})
	t.ov(22.5, 24, 3.4, 3.2, [Palet.ROZE[2], Palet.ROZE[3]], {"toon": 0, "op": true, "lijn": false, "glad": true})
	for i in 4: t.stip([[9 + i * 2, 5]], r[3])
	t.st([[9, 9], [4, 14]], 1, [Palet.HOUT[5]], {"lijn": false})
	t.bk(0.6, 14, 8, 20, WIT, {"toon": 0})
	t.stip([[2, 16], [3, 16], [5, 16], [6, 16], [2, 18], [3, 18], [4, 18]], Palet.HOUT[5])
	var img := t.klaar()
	img.flip_x()
	return Art.Plaat.new(img, -40, -46)
