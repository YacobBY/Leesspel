# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Modellen die in aflevering 5 op meer dan een plek staan: brieven (los, op een hoop, nat), wol, borden met een krasje.
const M := preload("res://erbij/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const LIJN := Color("#8E7F8B")                         ## het randje om een brief: zacht, geen zwart
const INKT := Color("#8593B8")
const GEEL_WOL := [Color("#FBD673"), Color("#E3B057")]
const WOL := [Color("#FBD673"), Color("#FFFDF6"), Color("#F3A9BA")]
const WOL_D := [Color("#D0964A"), Color("#CBC2C2"), Color("#C06A86")]

static func tabel() -> Dictionary:
	return M.tabel().merged({"brievenhoop": brievenhoop, "brievenpap": brievenpap, "plat": plat, "briefje": briefje, "brief_stoep": brief_stoep, "hoop_dicht": hoop_dicht, "kruk": kruk, "pan": pan})

# ------------------------------------------------------------------ brieven

## Een brief plat op de grond, midden op pixel (cx, cy); hoek in rondjes van TAU; groot = lengte in voxels. soort: wit room blauw rood (een witte met een rode zegel).
## open = het vel ligt opengevouwen, met regeltjes; dik = hoeveel pixels hij van de grond komt.
static func brief(img: Image, cx: float, cy: float, hoek: float, soort := "wit", groot := 8.0, open := false, dik := 1) -> void:
	var rij: Array = {"wit": WIT, "room": Palet.PLEISTER, "blauw": Palet.BLAUW, "geel": Palet.GEEL, "rood": WIT}[soort]
	var b := groot / 2.0
	var h := groot * (0.34 if not open else 0.42)
	var cs := cos(hoek)
	var sn := sin(hoek)
	var in_ := func(px: float, py: float) -> Vector2:                      # pixel -> plek op de brief
		var dx := (px - cx) / 2.0
		var dy := py - cy
		var g := Vector2((dy + dx) / 2.0, (dy - dx) / 2.0)
		return Vector2(g.x * cs + g.y * sn, -g.x * sn + g.y * cs)
	var w := img.get_width()
	var hg := img.get_height()
	var rand: Array = []
	for laag in [1, 0]:
		for y in range(floori(cy - groot) - 1, ceili(cy + groot) + 2 + dik):
			for x in range(floori(cx - groot * 1.6) - 1, ceili(cx + groot * 1.6) + 2):
				if x < 0 or y < 0 or x >= w or y >= hg: continue
				var q: Vector2 = in_.call(x, y - (dik if laag == 1 else 0))
				if absf(q.x) > b or absf(q.y) > h: continue
				if laag == 1:
					img.set_pixel(x, y, LIJN)
					continue
				var k: Color = rij[0]
				if soort == "blauw": k = Palet.BLAUW[1]
				if open:
					if absf(q.x) < 0.35: k = rij[2]
					elif absf(absf(q.y) - h * 0.45) < 0.42 and absf(q.x) < b - 1.2 and absf(q.x) > 0.9: k = INKT if absf(q.x) < b - 1.8 or q.y < 0 else k
					elif q.x > 0: k = rij[1]
				else:
					var v := h - absf(q.x) * (h * 1.15 / b)               # de klep: een punt vanaf de lange kant
					if absf(q.y + h - v * 1.05 - 0.1) < 0.40: k = rij[3] if soort != "blauw" else Palet.BLAUW[3]
					elif q.y + h < v * 1.05: k = rij[1] if soort != "blauw" else Palet.BLAUW[0]
				img.set_pixel(x, y, k)
				for s: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
					var r: Vector2 = in_.call(x + s.x, y + s.y)
					if absf(r.x) > b or absf(r.y) > h: rand.append(Vector2i(x, y) + s)
	for q: Vector2i in rand: if q.x >= 0 and q.y >= 0 and q.x < w and q.y < hg: img.set_pixelv(q, LIJN)
	if soort == "rood" and not open: zegel(img, roundi(cx), roundi(cy))

## Een losse brief op de grond, dicht of open; kant 1 is het spiegelbeeld, met een natte hoek.
static func brief_stoep(p := {}) -> Art.Plaat:
	var img := Image.create_empty(44, 30, false, Image.FORMAT_RGBA8)
	for y in range(8, 26): for x in range(4, 38): if Vector2((x - 20) / 16.0, (y - 18) / 6.0).length() < 1.0: img.set_pixel(x, y, Color(0.07, 0.07, 0.47, 0.20))
	var een: bool = p.get("kant", 0) == 1
	brief(img, 22, 15, 0.25 if een else 2.85, "rood" if een else "room", 9.6 if p.get("open", false) else 10.4, p.get("open", false), 2)
	for y in 30:                                                          # de natte hoek
		for x in 44:
			var d := Vector2((x - (34 if een else 12)) / 7.0, (y - 18) / 4.0).length() + (Ruis.punt(x >> 1, y, 4) - 0.5) * 0.4
			if d < 1.0 and img.get_pixel(x, y).a > 0.9: img.set_pixel(x, y, img.get_pixel(x, y).lerp(Palet.BLAUW[3], 0.38))
	return Art.Plaat.new(img, -22, -16)

static func zegel(img: Image, x: int, y: int) -> void:
	for q in [[0, -1, 2], [1, -1, 2], [-1, 0, 2], [0, 0, 1], [1, 0, 2], [2, 0, 3], [-1, 1, 3], [0, 1, 3], [1, 1, 3], [2, 1, 4]]: _zet(img, x + q[0], y + q[1], Palet.ROOD[q[2]])

static func _zet(img: Image, x: int, y: int, k: Color) -> void: if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

## Een hoopje van zes brieven. beeld: 0 ligt, 1 en 2 er leest een slak mee (haar steeltjes boven de rand), 3 en 4 de bovenste vouwt zich tot een vogel, 5 en 6 hij vliegt weg.
static func brievenhoop(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(56, 74, false, Image.FORMAT_RGBA8)
	var o := Vector2(28, 58)
	for y in range(48, 74): for x in 56: if Vector2((x - o.x + 3) / 25.0, (y - o.y - 1) / 11.0).length() < 1.0: img.set_pixel(x, y, Color(0.07, 0.07, 0.47, 0.22))
	for q: Array in [[-13, 0, 0.35, "room", 8.6, true], [13, -3, 2.45, "wit", 8.0, false], [-3, -7, 0.55, "geel", 8.0, false], [12, 5, 0.2, "blauw", 8.0, false], [-6, 7, 2.7, "wit", 8.0, false]]:
		brief(img, o.x + q[0], o.y + q[1], q[2], q[3], q[4], q[5])
	if k in [1, 2]:
		var kl := {"w": WIT[0], "k": OOG, "g": Palet.STEEN[3], "p": Palet.ROZE[2], "P": Palet.ROZE[3], "d": Palet.ROZE[4], "D": Palet.ROZE[5], "z": Palet.ZAND[1], "Z": Palet.ZAND[3], "h": Palet.HOUT[4]}
		var slak: Array = ["..........ggg..ggg.", "....DDDD.gwwwggwwwg", "..DDppppDgkkwggkkwg", ".DppdddppDhww.hhww.", ".DpdPPPdppDzzhzzh..", "DppdPdPPdpDzzzzzzh.", "DpPdPddPdpDzzzzzzh.", "DpPPdPPPdpDzhhzzzh.", "DPPPPPPPPPDzzzzzZh.", "DPPPPPPPPPDZZZZZh.."] if k == 1 else ["...................", "....DDDD..........", "..DDppppD.ggg..ggg.", ".Dppdddppgwwwggwwwg", ".DpdPPPdpgwkkggwkkg", "DppdPdPPdphwwhhwwh.", "DpPdPddPdpDzzzzzzh.", "DpPPdPPPdpDzhhzzzh.", "DPPPPPPPPPDzzzzzZh.", "DPPPPPPPPPDZZZZZh.."]
		var pl := Teken.vel(slak, kl, 0, 0)
		img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(roundi(o.x) - 9, roundi(o.y) - 18))
	if k < 3: brief(img, o.x + 1, o.y - 2 + (1 if k == 2 else 0), 2.9, "rood", 9.0, false, 2)
	else:
		var pl := vogel([0, 1, 2, 1][k - 3])
		img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(roundi(o.x) + [-9, -8, -4, 6][k - 3], roundi(o.y) - [16, 20, 36, 56][k - 3]))
	return Art.Plaat.new(img, -28, -58)

## De beelden van de hoop voor e.ding(), en zijn grapje: er leest een slak mee; de derde keer vouwt de bovenste brief zich tot een vogel en gaat er zelf vandoor.
static func hoop() -> Array: return range(7).map(func(k): return ["brievenhoop" + ("" if k == 0 else "#%d" % k), "brievenhoop", {"beeld": k}])

static func hoopgrap(o := {}) -> Dictionary:
	return {"id": "brievenhoop", "ding": "brievenhoop", "als": ["niet", "rijm_goed"], "geluid": "papier", "zin": "Sst! Het wordt net spannend.",
		"doet": [{"beeld": "brievenhoop#2", "ms": 300}, {"beeld": "brievenhoop#1", "ms": 900}, {"beeld": "brievenhoop#2", "ms": 260}, {"beeld": "brievenhoop#1", "ms": 900}, {"beeld": "brievenhoop#2", "ms": 200}, {"beeld": "brievenhoop", "ms": 100}],
		"derde_zin": "Ik bezorg mij zelf wel.",
		"derde": [{"beeld": "brievenhoop#3", "ms": 420}, {"geluid": "papier"}, {"beeld": "brievenhoop#4", "ms": 300}, {"geluid": "vleugels"}, {"beeld": "brievenhoop#5", "ms": 200}, {"beeld": "brievenhoop#6", "ms": 260}, {"wacht": 500}, {"geluid": "papier"}, {"beeld": "brievenhoop", "ms": 100}]}.merged(o, true)

static func hooptoestand() -> Dictionary: return {"brievenhoop": [{"als": "rijm_goed", "beeld": "brievenpap"}, {"beeld": "brievenhoop"}]}

## Een plas uit de atlas `leven`, met zijn midden op pixel (x, y); nr = welke van de drie.
static func plas(e, x: int, y: int, nr := 0) -> void:
	var q: Vector2 = e.v(x, y)
	e.van("leven", "plas", ["plas#%d" % nr], q.x, q.y, {"y": 0, "ver": true, "vlak": [x - 25, y - 17, 50, 34], "als": "rijm_goed"})

static func plasgrap() -> Dictionary:
	return {"id": "plas", "ding": "plas", "als": "rijm_goed", "geluid": "plons", "doet": [{"schud": 2}, {"deeltjes": "druppel", "aantal": 14}, {"geluid": "spetter"}, {"schud": 1}, {"deeltjes": "druppel"}]}

## Een brief die zich tot een vogel vouwde. 0 half gevouwen, 1 vleugels omhoog, 2 vleugels omlaag.
static func vogel(k: int) -> Art.Plaat:
	var kl := {"a": WIT[0], "b": WIT[1], "c": WIT[2], "l": LIJN, "r": Palet.ROOD[2], "k": OOG, "o": Palet.HERFST[2]}
	return Teken.vel([["..................", "......ll..........", ".....laal.........", "....laabbl....ll..", "..llaaabbbl..lakl.", ".laaaaarrbbllaabo.", ".lcccaarrbbbbbbl..", "..lllccbbbbbccl...", ".....llllllll....."],
		["...ll....ll.......", "...labl..labl.....", "....labl.labbl....", "....laabllabbl.ll.", ".l...labblabblakl.", ".lal..labbabbaaboo", ".laclllaaarraabl..", "..lccaaaaarrbbl...", "...lllccbbbbcl....", "......lllllll....."],
		["..................", "..............ll..", ".l...........lakl.", ".lal..llllllllabo.", ".laclaaaaaaaaabl..", "..lcabbbbabbbbbl..", "...llabblabbcll...", ".....labllabl.....", "......lal.lal.....", ".......l...l......"]][k], kl, 0, 0)

## Klein leven. 0 tot 2 een brief die dwarrelt (plat, gekanteld, op zijn kant); 3 en 4 een vogel van papier, 5 hij landt, 6 klapt open, 7 ligt.
static func briefje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k in [3, 4, 5]: 
		var v := vogel([1, 2, 0][k - 3])
		return Art.Plaat.new(v.img, -9, -9)
	var img := Image.create_empty(24, 18, false, Image.FORMAT_RGBA8)
	match k:
		0: brief(img, 12, 9, 2.7, "rood", 6.6, false, 1)
		1: brief(img, 12, 9, 1.3, "rood", 6.0, false, 2)
		2: for i in 13: for j in 3: _zet(img, 6 + i, 5 + i / 2 + j, LIJN if j in [0, 2] or i in [0, 12] else WIT[0])
		6: brief(img, 12, 9, 1.9, "wit", 6.6, true, 2)
		7: brief(img, 12, 10, 2.8, "wit", 7.6, true, 1)
	return Art.Plaat.new(img, -12, -11)

## Wat er na de regen van de hoop over is: een natte witte vlek met inkt die uitloopt.
static func brievenpap(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(52, 24, false, Image.FORMAT_RGBA8)
	for y in 24:
		for x in 52:
			var d := Vector2((x - 26) / 23.0, (y - 12) / 9.0).length() + (Ruis.vlek(x, y * 2.0, 9.0, 12) - 0.5) * 0.7
			if d > 1.0: continue
			var k: Color = WIT[1] if d < 0.62 else (WIT[2] if d < 0.86 else Color(Palet.BLAUW[1], 0.75))
			if d < 0.8 and Ruis.vlek(x, y * 2.0, 6.0, 31) > 0.66: k = Palet.BLAUW[1]
			if d < 0.5 and Ruis.vlek(x + 40, y * 2.0, 5.0, 8) > 0.70: k = WIT[0]
			img.set_pixel(x, y, k)
	brief(img, 19, 10, 0.4, "wit", 7.0, true)
	brief(img, 34, 12, 2.5, "rood", 6.4)
	for y in 24: for x in 52: if img.get_pixel(x, y).a > 0.9: img.set_pixel(x, y, img.get_pixel(x, y).lerp(Color("#B9C9E6"), 0.22 if (x + y) % 3 else 0.34))
	for q in [[14, 7], [15, 7], [36, 15], [25, 5], [26, 5]]: img.set_pixel(q[0], q[1], Color.WHITE)
	return Art.Plaat.new(img, -26, -13)

## Alleen voor de schaduw van iets dat in pixels getekend is: een platte schijf van r breed en h hoog.
static func plat(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, p.get("r", 6.0), p.get("h", 2), WIT[0])
	return v

# ------------------------------------------------------------------ een kruk en een pan

## Een laag rond krukje op drie poten, het blad op h.
static func kruk(p := {}) -> Array:
	var v: Array = []
	var h: int = p.get("h", 6)
	for q in [[-3, 2], [3, -2], [2, 3]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(q[0] * 0.6, h - 1, q[1] * 0.6), 0.2, Palet.HOUT[4])
	Vorm.cil(v, 0, h, 0, p.get("r", 4.4), 1, Palet.HOUT[1])
	return v

## De soeppan van Knol, van binnen met soep. op = zo hoog staat hij; beeld 0 tot 2: de damp erboven.
static func panvorm(v: Array, op: int, vol := Palet.HERFST[2]) -> void:
	Vorm.cil(v, 0, op, 0, 3.4, 5, Palet.STEEN[4], 3.9)
	Vorm.cil(v, 0, op + 5, 0, 4.1, 1, Palet.STEEN[3])
	Vorm.cil(v, 0, op + 5, 0, 3.0, 1, vol)
	Vorm.verf(v, -9, 9, op + 2, op + 2, -9, 9, Palet.STEEN[3])
	for s in [-1, 1]: Vorm.bx(v, s * 4 + (s if s > 0 else 0), op + 3, -1, 1, 1, 3, Palet.HOUT[4])
	for q in [[1, 1], [-2, 0], [0, -2], [2, -1]]: Vorm.verf(v, q[0], q[0], op + 5, op + 5, q[1], q[1], Palet.HERFST[0] if q[0] > 0 else Palet.LOOF[2])

static func damp(img: Image, x: int, y: int, k: int, hoog := 26) -> void:
	for s in 2:
		for i in hoog:
			var t := float(i) / hoog
			var a := roundi(x + (s * 7 - 3) + sin(i * 0.38 + k * 2.1 + s * 2.0) * (1.0 + t * 2.4))
			if fposmod(i + k * 3 + s * 5, 13.0) < 3.0: continue
			for d in (3 if t < 0.5 else 2): _zet(img, a + d, y - i, Color(1, 1, 1, 0.80 - t * 0.55))

static func pan(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = kruk({"h": 4, "r": 3.8})
	panvorm(v, 5)
	var pl := ruim(Art.bak(v), 4, 26, 8, 0)
	damp(pl.img, -pl.dx, -pl.dy - 24, k)
	kaartje(pl.img, 6 - pl.dx, -14 - pl.dy)
	return pl

static func ruim(pl: Art.Plaat, l: int, b: int, r: int, o: int) -> Art.Plaat:
	var img := Image.create_empty(pl.img.get_width() + l + r, pl.img.get_height() + b + o, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(l, b))
	return Art.Plaat.new(img, pl.dx - l, pl.dy - b)

## Een klein briefje met een punaise, rechtop: 9 x 10, met drie regeltjes.
static func kaartje(img: Image, x: int, y: int, punaise := Palet.ROOD[2]) -> void:
	for j in 11:
		for i in 10:
			var rand := i in [0, 9] or j in [0, 10]
			if (i in [0, 9]) and (j in [0, 10]): continue
			_zet(img, x + i, y + j, LIJN if rand else (INKT if j in [4, 6, 8] and i > 1 and i < (8 if j < 8 else 6) else WIT[0]))
	for q in [[4, 1], [5, 1], [4, 2], [5, 2]]: _zet(img, x + q[0], y + q[1], punaise)

# ------------------------------------------------------------------ borden

## Een houten bord van aflevering 2 tot 6: streepjes die glinsteren (glans 0 tot 2) op het vlak dat naar rechtsvoor kijkt (z breed). regels: [[hoogte, [[z, lengte], ...]], ...].
static func streepjes(img: Image, o: Vector2i, regels: Array, x: float, glans := 0, gewoon := Palet.HOUT[5]) -> void:
	for r: Array in regels:
		for w: Array in r[1]:
			for i in int(w[1] * 2.0):
				var z: float = w[0] - i / 2.0
				var licht := posmod(i * 5 + int(r[0]) * 3 + glans * 4, 13)
				for dy in 3: _zet(img, roundi((x - z) * 2.0) + o.x, roundi(x + z - r[0] * 2.0) + dy + o.y, Palet.GEEL[0] if licht == 0 and dy < 2 else (Palet.GEEL[3] if licht in [1, 12] else gewoon))

## Het krasje van de mol: een poot (drie teentjes) en een hart.
static func krasje(img: Image, x: int, y: int, k := Palet.HOUT[1]) -> void:
	for q in [[0, 0], [2, 0], [0, 1], [1, 1], [2, 1], [1, 2], [0, -3], [1, -4], [2, -3]]: _zet(img, x + q[0], y + q[1], k)

## Een rond hoopje zonder gat, onder een bord.
static func hoop_dicht(_p := {}) -> Array:
	var v: Array = []
	for x in range(-4, 5):
		for z in range(-5, 6):
			var d := Vector2(x / 4.2, z / 5.0).length()
			if d > 1.0: continue
			var h := maxi(1, roundi((1.0 - d * d) * 4.4 + Ruis.punt(x, z, 3) - 0.4))
			for y in range(maxi(0, h - 2), h): v.append({"x": x, "y": y, "z": z, "k": Palet.AARDE[1 + Ruis.heel(x >> 1, (z >> 1) + y * 3, 5) % 3]})
	return v

# ------------------------------------------------------------------ wol

## Een draad in drie kleuren langs punten [x, y] in pixels van img: om de drie stappen een andere kleur, met een donker randje eronder. los: hoe erg hij kronkelt.
static func wol(img: Image, punten: Array, los := 1.6, dik := 2) -> void:
	var baan: Array[Vector2] = []
	for i in punten.size() - 1:
		var a := Vector2(punten[i][0], punten[i][1])
		var b := Vector2(punten[i + 1][0], punten[i + 1][1])
		var v0 := Vector2(punten[maxi(0, i - 1)][0], punten[maxi(0, i - 1)][1])
		var v1 := Vector2(punten[mini(punten.size() - 1, i + 2)][0], punten[mini(punten.size() - 1, i + 2)][1])
		var n := ceili(a.distance_to(b) * 1.5)
		for t in n: baan.append(a.cubic_interpolate(b, v0, v1, float(t) / n))
	for laag in 2:
		var langs := 0.0
		for i in baan.size():
			if i > 0: langs += baan[i].distance_to(baan[i - 1])
			var q := baan[i] + Vector2(0, sin(langs * 0.16) * los + sin(langs * 0.053 + 1.0) * los * 1.3)
			var c := int(langs / 7.0) % 3
			for d in dik:
				if laag == 0: _zet(img, roundi(q.x), roundi(q.y) + dik, WOL_D[c].lerp(LIJN, 0.35))
				else: _zet(img, roundi(q.x), roundi(q.y) + d, WOL[c] if int(langs) % 4 or d else WOL_D[c].lerp(WOL[c], 0.5))
