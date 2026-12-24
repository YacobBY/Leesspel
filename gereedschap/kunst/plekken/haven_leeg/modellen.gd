# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Modellen van de lege haven (aflevering 5). De boot van Roest staat in twee standen: "droog" ligt hij op zijn buik in het zand, een beetje
## scheef; anders drijft hij recht. Alles aan boord (ogen, was, bord) gaat door dezelfde kantel() en past dus vanzelf.
## `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Oud := preload("res://plekken/haven/modellen.gd")
const Vijf := preload("res://erbij5/_modellen.gd")

const OOG := Color("#4A3F47")
const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const IJZER := [Color("#A9B4C6"), Color("#8797B0"), Color("#6C7C99"), Color("#566480")]
const LEVEND := ["krab", "vliegbrief", "meeuw", "laars"]

static func tabel() -> Dictionary:
	return {"boot": boot, "bootogen": bootogen, "was": was, "botbord": botbord, "kraan": kraan, "meeuwhaak": meeuwhaak, "tonpoot": Oud.tonpoot, "laars": Oud.laars,
		"havenbord": havenbord, "trap": trap, "anker": anker, "ketting": ketting, "hoopje": hoopje, "krab": krab, "fles": fles, "dobber": dobber, "stop": stop, "schelp": schelp, "zeester": zeester,
		"eilandbrief": eilandbrief, "eiland": eiland, "vliegbrief": vliegbrief, "wier": wier, "wolpak": wolpak, "flaprol": flaprol, "duinhek": duinhek, "poelglans": poelglans, "vuurlicht": vuurlicht, "niets": niets, "tros": Oud.tros, "woldraad": woldraad}

static func doek(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
static func zet(img: Image, x: int, y: int, k: Color) -> void: if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func niets(_p := {}) -> Art.Plaat: return Teken.vel(["."])

# ------------------------------------------------------------------ de boot

## Ligt hij droog, dan helt hij naar ons toe en ligt zijn boeg wat hoger. Schuiven in plaats van draaien, dus er vallen geen gaten.
static func kantel(v: Array, droog: bool) -> Array:
	if droog:
		for q in v:
			var x := int(q["x"])
			var y := int(q["y"])
			q["x"] = x + roundi(y * 0.17)
			q["y"] = y - roundi(x * 0.17 - int(q["z"]) * 0.05) + 1
	return v

static func waar(x: float, y: float, z: float, droog: bool) -> Vector2i:
	var q: Dictionary = kantel([{"x": roundi(x), "y": roundi(y), "z": roundi(z)}], droog)[0]
	return Vector2i((q["x"] - q["z"]) * 2, q["x"] + q["z"] - 2 * q["y"])

## De boot van Roest, met de boeg naar linksvoor (+z). droog: in het zand, met zijn rode buik bloot. Anders ligt hij tot de rode lijn in het water.
static func boot(p := {}) -> Array:
	var droog: bool = p.get("droog", false)
	var v: Array = Oud.vissersboot({"zeil": "slap"})
	for q in v: q["z"] = -int(q["z"])                                      # zelfde boot, andere kant op
	if not droog: v = v.filter(func(q): return q["y"] >= 3)
	else:
		# wat er onder water aan zijn buik groeide: schelpjes en een sliert wier
		for s in [[-14, 3], [-3, 2], [9, 4], [17, 5]]: _erop(v, s[0], s[1])
	kantel(v, droog)
	if droog:
		v = v.filter(func(q): return q["y"] >= Ruis.vlek(int(q["z"]) + 40.0, 3.0, 6.0, 5) * 3.4 - 0.6)      # hij ligt een stukje in het zand
	return v

static func _erop(v: Array, z: int, y: int) -> void:
	for d in [[0, 0, WIT[0]], [1, 0, WIT[2]], [0, 1, WIT[1]], [-1, 0, WIT[1]]]:
		var x := -99
		for q in v: if q["z"] == z + d[0] and q["y"] == y + d[1]: x = maxi(x, q["x"])
		if x > -99: v.append({"x": x + 1, "y": y + d[1], "z": z + d[0], "k": d[2]})

## De raampjes van het hok zijn zijn ogen. 0 niets, 1 half dicht, 2 kijkt naar zijn buik, 3 kijkt naar ons, 4 blij.
static func bootogen(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var droog: bool = p.get("droog", false)
	var img := doek(64, 64)
	var o := Vector2i(4, 60)
	if k == 0: return Art.Plaat.new(img, -o.x, -o.y)
	for zz: int in [-4, -11]:
		var m := Vector2(waar(7, 11, zz, droog)) + Vector2(-1.0, 0.5)
		for y in 64:
			for x in 64:
				var q := Vector2(x + 0.5, y + 0.5) - Vector2(o) - m
				q.y += q.x * 0.5
				if q.length() > 5.9: continue
				var c: Color = WIT[0]
				if q.length() > 4.9: c = HOUT[5]
				elif k == 1: c = Palet.ROOD[1] if q.y < 1.0 else c
				elif k == 4: c = OOG if absf(q.y - absf(q.x) * 0.8 + 1.4) < 1.0 and absf(q.x) < 4.0 else c
				else:
					var pu := q - (Vector2(0.4, 1.9) if k == 2 else Vector2(-1.2, 0.8))
					if pu.length() < 2.7: c = OOG
					if (pu - Vector2(0.9, -1.1)).length() < 0.9: c = WIT[0]
				img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -o.x, -o.y)

## De was: een lijn van de mast naar de boeg, met de trui, de broek met hartjes en een sok. 0 en 1 hangt (een zuchtje), 2 en 3 danst.
static func was(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var droog: bool = p.get("droog", false)
	var a := Vector2(waar(1, 40, 9, droog))
	var b := Vector2(waar(0, 21, 27, droog))
	var img := doek(76, 96)
	var o := Vector2(58, 92)
	var punt := func(t: float) -> Vector2: return (a.lerp(b, t) + o + Vector2(0, sin(PI * t) * 5.0)).round()
	for i in 121:
		var q: Vector2 = punt.call(i / 120.0)
		zet(img, int(q.x), int(q.y), Palet.ZAND[1])
		zet(img, int(q.x), int(q.y) + 1, HOUT[4])
	var zw: float = [0.0, 0.6, 2.2, -2.2][k]
	# [t, breed, hoog, soort]: elk stuk hangt recht omlaag aan de schuine lijn
	for s: Array in [[0.10, 17, 15, "trui"], [0.50, 15, 17, "broek"], [0.83, 6, 11, "sok"]]:
		for x in range(-2 if s[3] == "trui" else 0, int(s[1]) + (2 if s[3] == "trui" else 0)):
			var links: Vector2 = punt.call(s[0])
			var stap: float = (b.x - a.x)
			var t: float = s[0] + x / absf(stap)
			var q: Vector2 = punt.call(t)
			for y in int(s[2]):
				var c := _stof(s[3], x, y, int(s[1]), int(s[2]))
				if c.a == 0.0: continue
				var sch := roundi(zw * y / float(s[2]) * (1.0 if s[3] != "broek" or x < s[1] / 2 else -1.0))
				zet(img, int(q.x) + sch, int(q.y) + 1 + y, c)
			if x in [2, int(s[1]) - 3] or (s[3] == "sok" and x == 2): for y in 3: zet(img, int(q.x), int(q.y) - 1 + y, HOUT[1] if y < 2 else HOUT[3])
	return Art.Plaat.new(omlijn(img), -int(o.x), -int(o.y))

static func _stof(soort: String, x: int, y: int, b: int, h: int) -> Color:
	var niets := Color(0, 0, 0, 0)
	match soort:
		"trui":
			if (x < 3 or x >= b - 3) and (y > 9 or y < 1): return niets
			if x < 0 or x >= b: return Palet.BLAUW[3] if y > 1 and y % 5 < 2 and y < 10 else (WIT[0] if y > 1 and y < 10 else niets)
			if y < 2 and x > b / 2 - 3 and x < b / 2 + 3: return niets if y == 0 else WIT[2]
			return Palet.BLAUW[3] if y % 5 < 2 else WIT[0]
		"broek":
			if y > 7 and absi(x - b / 2) < 1: return niets
			if y > h - 3 or y < 2: return Palet.ROZE[2]
			if (x + y * 2) % 7 in [0, 1] and (y / 2) % 3 == 1: return Palet.ROOD[2]
			return Palet.ROZE[0 if x > b / 2 else 1]
	if y > h - 4: return Palet.MINT[3]
	return niets if x > 3 else (Palet.GEEL[2] if y % 4 < 2 else Palet.MINT[2])

static func omlijn(img: Image) -> Image:
	var uit: Image = img.duplicate()
	for y in range(1, img.get_height() - 1):
		for x in range(1, img.get_width() - 1):
			if img.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
				var c := img.get_pixel(x + d.x, y + d.y)
				if c.a > 0.5:
					uit.set_pixel(x, y, c.darkened(0.42).lerp(Palet.LILA[5], 0.25))
					break
	return uit

## Het bord van Roest uit aflevering 4, aan de mast. heel: er staat "boot" (de o is terug); anders is er een kale plek. glans 1, 2.
static func botbord(p := {}) -> Art.Plaat:
	var droog: bool = p.get("droog", false)
	var v: Array = []
	Vorm.bx(v, 2, 26, 1, 1, 12, 15, HOUT[1])
	Vorm.verf(v, 2, 2, 26, 26, 1, 15, HOUT[3])
	Vorm.verf(v, 2, 2, 37, 37, 1, 15, HOUT[0])
	Vorm.verf(v, 2, 2, 32, 32, 1, 15, HOUT[2])
	for q in [[27, 1], [27, 15], [36, 1], [36, 15]]: Vorm.verf(v, 2, 2, q[0], q[0], q[1], q[1], HOUT[5])
	Vorm.bx(v, 1, 38, 7, 1, 2, 3, IJZER[2])
	kantel(v, droog)
	var pl := Art.bak(v)
	var o := Vector2i(waar(3, 38, 15, droog)) + Vector2i(-pl.dx, -pl.dy)         # linksboven op het blad
	var glans: int = p.get("glans", 0)
	for r: Array in [[7, [[3, 5], [10, 4], [21, 5]]], [15, [[3, 9], [14, 10]]]]:
		for w: Array in r[1]:
			for i in int(w[1]):
				var x: int = w[0] + i
				for dy in 3:
					var licht := posmod(x * 5 + int(r[0]) * 3 + glans * 4, 11)
					zet(pl.img, o.x + x, o.y - x / 2 + int(r[0]) + dy, Palet.GEEL[0] if licht == 0 and dy < 2 and glans > 0 else HOUT[5])
	for i in 5: for dy in 4: zet(pl.img, o.x + 15 + i, o.y - (15 + i) / 2 + 7 + dy, HOUT[0])
	if p.get("heel", false): for q in [[1, 0], [2, 0], [0, 1], [3, 1], [0, 2], [3, 2], [1, 3], [2, 3]]: zet(pl.img, o.x + 15 + q[0], o.y - (15 + q[0]) / 2 + 7 + q[1], Palet.GROT[4])
	return pl

# ------------------------------------------------------------------ op de kade

## De kraan van altijd, met een korter been: anders valt de meeuw op een tablet boven uit beeld.
const KORTER := 9
static func kraan(_p := {}) -> Array:
	var v: Array = Oud.kraan().filter(func(q): return not ((q["y"] >= 3 and q["y"] < 8) or (q["y"] >= 28 and q["y"] < 32) or (q["k"] == HOUT[4] and q["x"] > 2 and q["y"] > 20 and q["y"] < 35)))
	for q in v: q["y"] = int(q["y"]) - (0 if q["y"] < 3 else (5 if q["y"] < 28 else KORTER))
	Vorm.tak(v, Vector3(2, 14, -2), Vector3(9, 25, -9), 0.7, HOUT[4])
	return v

## Touw en haak. 0 hangt, 1 zakt, 2 op de bodem, 3 boven met een brief, 4 de brief draait.
static func haak(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lang: int = [20, 40, 66, 20, 20][k]
	var img := doek(40, 100)
	for y in lang:
		zet(img, 19, y, HOUT[2] if y % 4 < 2 else HOUT[1])
		zet(img, 20, y, HOUT[4])
	var haakje := Teken.vel([".SSSS.", ".SssS.", "..SS..", "..SS..", "..SS.S", "S.SS.S", "SSSSSS", ".SSSS."], {"S": Palet.STEEN[5], "s": Palet.STEEN[2]})
	img.blend_rect(haakje.img, Rect2i(0, 0, 6, 8), Vector2i(17, lang))
	if k >= 3:
		var br := doek(26, 24)
		Vijf.brief(br, 13, 12, 2.7 if k == 3 else 1.3, "rood", 8.0, false, 2)
		img.blend_rect(br, Rect2i(0, 0, 26, 24), Vector2i(7, lang + 2))
	return Art.Plaat.new(img, -20, 0)

## De meeuw op de arm van de kraan, met de haak eronder: samen een plaat, want hij vist zelf. Voetpunt = zijn pootjes; de haak hangt op HAAK.
## [meeuw, haak]: 0 zit, 1 kijkt opzij, 2 krijst; 3 tot 6 de haak zakt en komt terug met een brief.
const HAAK := Vector2i(16, 2)
static func meeuwhaak(p := {}) -> Art.Plaat:
	var s: Array = [[0, 0], [1, 0], [2, 0], [1, 1], [1, 2], [2, 3], [0, 4]][int(p.get("beeld", 0))]
	var m := Art.bak(Oud.meeuw({"beeld": s[0]}))
	var hk := haak({"beeld": s[1]})
	var img := doek(84, 138)
	var o := Vector2i(36, 34)
	img.blend_rect(hk.img, Rect2i(Vector2i.ZERO, hk.img.get_size()), o + HAAK + Vector2i(hk.dx, 0))
	img.blend_rect(m.img, Rect2i(Vector2i.ZERO, m.img.get_size()), o + Vector2i(m.dx, m.dy))
	return Art.Plaat.new(img, -o.x, -o.y)

## Het havenbord, een maat kleiner dan van dichtbij: een blad met een visje erboven.
static func havenbord(_p := {}) -> Array:
	var v: Array = []
	for x in [-9, 7]:
		Vorm.bx(v, x, 0, 0, 2, 20, 2, HOUT[4])
		Vorm.bx(v, x, 20, 0, 2, 1, 2, HOUT[1])
	Vorm.bx(v, -10, 6, 1, 20, 12, 2, HOUT[3])
	Vorm.bx(v, -8, 8, 3, 16, 8, 1, Palet.PLEISTER[0])
	for q in [[-6, 14, 11], [-6, 12, 12], [-6, 10, 7]]: Vorm.verf(v, q[0], q[0] + q[2], q[1], q[1], 3, 3, HOUT[5])
	for q in [[-3, 20, 7, 3], [-2, 19, 5, 5], [4, 19, 1, 1], [4, 23, 1, 1], [5, 18, 1, 7]]: Vorm.bx(v, q[0], q[1], 0, q[2], q[3], 2, Palet.BLAUW[2])
	Vorm.verf(v, -2, -2, 22, 22, 1, 1, OOG)
	Vorm.bx(v, 0, 18, 0, 2, 2, 2, HOUT[4])
	return v

## De trap langs de muur omlaag. x = 0 is de voet, hij klimt naar -x; hoog = 17 treden.
static func trap(_p := {}) -> Array:
	var v: Array = []
	for i in 17:
		var y := i
		var x := -i
		Vorm.bx(v, x, y, -7, 2, 1, 14, HOUT[1 if i % 2 else 2])
		if i % 2 == 0: Vorm.bx(v, x, y - 1, -7, 1, 1, 14, HOUT[4])
	for z in [-8, 7]:
		for i in range(-1, 18): Vorm.bx(v, -i + 1, maxi(0, i - 2), z, 1, 3 if i > 1 else i + 2, 1, HOUT[3])
		for i in [0, 8, 16]: Vorm.bx(v, -i, i, z, 1, 11, 1, HOUT[4])
		Vorm.tak(v, Vector3(0, 11, z), Vector3(-16, 27, z), 0.0, HOUT[2])
	for q in [[-3, 3], [-6, 5], [-9, -4]]: Vorm.verf(v, q[0], q[0] + 1, -q[0], -q[0], q[1] - 2, q[1] + 1, Palet.MOS[4])   # wier op de onderste treden
	return v

# ------------------------------------------------------------------ op de zandbank

## Het grote anker, schuin in het zand. 0 rust, 1 ogen half open, 2 kijkt, 3 knipoogt, 4 lacht.
static func anker(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	# plat gemaakt in het vlak x = 0 en 1, en dan schuin gezet; de ene arm zit diep in het zand
	var deel := func(z: float, y: float, bz: int, by: int, kl: Color) -> void: Vorm.bx(v, 0, roundi(y), roundi(z), 3, by, bz, kl)
	deel.call(-1, 6, 3, 25, IJZER[1])
	deel.call(-8, 24, 17, 3, HOUT[3])
	deel.call(-9, 23, 2, 5, HOUT[1])
	deel.call(8, 23, 2, 5, HOUT[1])
	for i in range(-13, 14): deel.call(i, i * i / 15.0 + 1, 1, 4, IJZER[1 if absi(i) < 9 else 2])
	for s in [-1, 1]:
		for j in 6: deel.call((-17 if s < 0 else 12) + (j if s < 0 else 0), 9 + j, 6 - j, 1, IJZER[2])
	for i in 40:
		var h := i * TAU / 40.0
		var ry := roundi(35.0 + sin(h) * 5.0)
		var rz := roundi(0.0 + cos(h) * 5.0)
		Vorm.bx(v, 1, ry, rz, 1, 1, 1, IJZER[1])
		if absf(cos(h)) > 0.55: Vorm.bx(v, 1, ry, rz + (1 if cos(h) > 0.0 else -1), 1, 1, 1, IJZER[2])
	for q in [[2, 4, 2], [12, 0, 1], [18, -1, 1], [5, -9, 2], [6, 8, 1]]: Vorm.verf(v, 2, 2, q[0], q[0] + 1, q[1], q[1] + q[2] - 1, Palet.HERFST[4])
	for i in 8: Vorm.bx(v, 3, 11 - i, 9, 1, 1, 1 + int(i < 4), Palet.MOS[3 + i % 2])
	# het gezicht zit waar de armen samenkomen
	for z in [-4, 2]:
		if k >= 1:
			Vorm.bx(v, 3, 4, z, 1, 1 if k in [1, 4] or (k == 3 and z > 0) else 4, 3, WIT[0] if k not in [1, 4] and not (k == 3 and z > 0) else OOG)
			if k == 2 or (k == 3 and z < 0): Vorm.bx(v, 4, 4, z + 1, 1, 3, 2, OOG)
		else: Vorm.bx(v, 3, 5, z, 1, 1, 3, IJZER[3])
	if k >= 2: Vorm.bx(v, 3, 1, -1, 1, 1 if k < 4 else 2, 3, Palet.ROOD[4])
	for q in v:                                                              # leunt achterover, en zakt links in het zand
		q["x"] = int(q["x"]) - roundi(int(q["y"]) * 0.16)
		q["y"] = int(q["y"]) - roundi(int(q["z"]) * 0.14) - 1
	v = v.filter(func(q): return q["y"] >= 0 and not (int(q["z"]) > 2 and q["y"] < 1 + int(q["z"]) % 3))
	return v

## Een stuk ketting plat op het zand, van [0, 0] langs punten in pixels.
static func ketting(p := {}) -> Art.Plaat:
	var punten: Array = p.get("punten", [[0, 0], [20, 6]])
	var img := doek(120, 60)
	var o := Vector2(60, 30)
	var n := 0
	for i in punten.size() - 1:
		var a := Vector2(punten[i][0], punten[i][1])
		var b := Vector2(punten[i + 1][0], punten[i + 1][1])
		var stap := ceili(a.distance_to(b) / 5.0)
		for t in stap:
			var q := (a.lerp(b, float(t) / stap) + o).round()
			var plat := n % 2 == 0
			n += 1
			var rijen: Array = [".kkkk.", "kaaaak", "ka..bk", "kbbbbk", ".kkkk."] if plat else ["......", ".kkkk.", ".aabb.", ".kkkk.", "......"]
			for y in 5: for x in 6:
				var l: String = rijen[y][x]
				if l != ".": zet(img, int(q.x) + x - 3, int(q.y) + y - 2, {"k": IJZER[3].darkened(0.15), "a": IJZER[0], "b": IJZER[2]}[l])
	return Art.Plaat.new(img, -60, -30)

## Een grote schelp, waaiervormig, rechtop in het zand. 0 dicht, 1 een kier, 2 en 3 open: hij luistert zelf.
static func schelp(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := doek(40, 40)
	var m := Vector2(20, 33)
	var ro: Array = Palet.ROZE
	var op: float = [0.0, 3.0, 7.0, 7.0][k]
	for laag in 2:                                                             # achter: de binnenkant; voor: de waaier
		for y in 40:
			for x in 40:
				var q := Vector2(x + 0.5, y + 0.5) - m
				if laag == 1: q.y += op * 0.2
				var hk := atan2(-q.y, q.x)
				var straal := 21.0 + absf(sin(hk * 6.5)) * 1.6 if laag == 0 else 21.0 - op + absf(sin(hk * 6.5)) * 1.6
				if hk < 0.32 or hk > PI - 0.32 or q.length() > straal: continue
				if laag == 0:
					if k > 0: img.set_pixel(x, y, ro[0] if q.length() < straal - 2.0 else ro[2])
				else:
					var rib := fposmod(hk * 6.5 / PI + 0.5, 1.0)
					var c: Color = ro[1] if rib > 0.35 and rib < 0.75 else (ro[2] if rib > 0.18 else ro[3])
					if absf(q.length() - 13.0 + op * 0.4) < 0.8: c = WIT[0]
					if q.x > 7 and rib > 0.35: c = c.lerp(WIT[0], 0.3)
					img.set_pixel(x, y, c)
	if k >= 2:
		for s in [-5, 4]: for d in [[0, 0], [1, 0], [0, 1], [1, 1], [0, 2], [1, 2]]: zet(img, 20 + s + d[0], 15 + d[1] - int(k == 3), OOG if d != [1, 0] else WIT[0])
	for d in range(-8, 9): for y in 3: if absi(d) < 8 - y: zet(img, 20 + d, 32 + y, Palet.ZAND[2 if y else 1])
	for d in range(-4, 5): zet(img, 20 + d, 31, ro[3])
	return Art.Plaat.new(omlijn(img), -20, -34)

## De krab met zijn parasolletje, aan de rand van zijn poel. 0 zit, 1 knippert, 2 en 3 een schaar open en dicht, 4 en 5 allebei.
static func krab(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var stok := Vector3(-7, 0, 1)
	Vorm.bx(v, stok.x, 0, stok.z, 1, 17, 1, HOUT[2])
	for y in 5:
		var r := 9.4 - y * 2.0 - (1.4 if y == 4 else 0.0)
		for x in range(-10, 11):
			for z in range(-10, 11):
				var d := Vector2(x, z).length()
				if d > r or (d < r - 3.4 and y < 4): continue
				var baan := int(fposmod(atan2(z, x) / TAU * 8.0, 2.0))
				v.append({"x": roundi(stok.x) + x, "y": 15 + y, "z": roundi(stok.z) + z, "k": Palet.GEEL[1] if baan else WIT[0]})
	Vorm.bx(v, stok.x, 20, stok.z, 1, 2, 1, Palet.ROOD[2])
	var kr: Array = preload("res://plekken/strand/modellen.gd").krab({"beeld": k})
	v.append_array(kr)
	return v

# ------------------------------------------------------------------ op de bodem

## Een rond hoopje verse aarde op het natte zand. maat 1.0 = vooraan.
static func hoopje(p := {}) -> Array:
	var m: float = p.get("maat", 1.0)
	var z0: int = p.get("zaad", 1)
	var v: Array = []
	var r := 4.3 * m
	for x in range(-9, 10):
		for z in range(-9, 10):
			var d := Vector2(x, z).length() / r + (Ruis.punt(x, z, z0) - 0.5) * 0.12
			if d > 1.0: continue
			var h := maxi(1, roundi(sqrt(1.0 - d * d) * 4.2 * m))
			for y in range(maxi(0, h - 3), h):
				var t := Ruis.punt(x, z * 3 + y * 7, z0 + 5)
				v.append({"x": x, "y": y, "z": z, "k": Palet.AARDE[1 if t < 0.16 else (3 if t > 0.80 or y == 0 else 2)]})
	return v

## Een fles, half in het zand, met een rolletje papier erin. kleur 0..2; scheef -1 of 1.
static func fles(p := {}) -> Array:
	var gl: Array = [Palet.MINT, Palet.LOOF, Palet.BLAUW][int(p.get("kleur", 0))]
	var s: float = p.get("scheef", 1.0)
	var v: Array = []
	for i in 9:
		var c := Vector3(-i * 0.20 * s, i, -i * 0.42 * s)
		Vorm.ell(v, c.x, c.y, c.z, 3.4 if i < 7 else 2.5, 0.8, 3.4 if i < 7 else 2.5, gl[1 if i % 3 else 2], {"e": 2.4, "ymin": 0})
	for i in range(1, 7): Vorm.bx(v, 3 - roundi(i * 0.20 * s), i, -1 - roundi(i * 0.42 * s), 1, 1, 3, WIT[0] if i % 2 else Palet.ZAND[1])
	for i in range(9, 13): Vorm.bx(v, -1 - roundi(i * 0.2 * s), i, -1 - roundi(i * 0.42 * s), 2, 1, 2, gl[2])
	Vorm.bx(v, -1 - roundi(2.6 * s), 13, -1 - roundi(5.4 * s), 2, 2, 2, HOUT[3])
	return v

## De fles dobbert: hij hangt scheef, onder de waterlijn schemert hij door het water, met een kring van schuim. 0 en 1: het water klotst.
static func dobber(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var pl := Art.bak(fles(p))
	var b := pl.img.get_width()
	var h := pl.img.get_height()
	var lijn: int = h - [13, 11][k]                                          # hier staat het water
	var uit := doek(b + 12, h + 4)
	for y in h:
		for x in b:
			var c := pl.img.get_pixel(x, y)
			if c.a < 0.5: continue
			if y <= lijn: uit.set_pixel(x + 6, y, c)
			elif y < lijn + 5: uit.set_pixel(x + 6, y, Color(c.lerp(Palet.ZEE[3], 0.72), 1.0))
	var m: float = b / 2.0 + 6.0 + [-1, 0][k]
	for i in range(-14, 15):
		var a := i / 14.0
		var y := lijn + 1 + roundi(3.0 * sqrt(1.0 - a * a))
		if posmod(i + k * 2, 7) < 5: zet(uit, roundi(m + i * 0.8), y, Color.WHITE)
		if posmod(i + k * 3, 9) < 4: zet(uit, roundi(m + i), y + 2, Palet.ZEE[0])
	return Art.Plaat.new(uit, pl.dx - 6, pl.dy)

## De stop van de zee, als van een bad: een dikke rubberen dop in een ring van steen, met een ketting. 0 zit, 1 komt een stukje omhoog, 2 kijkt verschrikt, 3 zucht.
static func stop(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var op: int = [0, 2, 3, 0][k]
	for x in range(-12, 13):
		for z in range(-12, 13):
			var d := Vector2(x, z).length()
			if d > 10.8 or d < 7.6: continue
			var vak := int(fposmod(atan2(z, x) / TAU * 12.0, 12.0))
			for y in 2: v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[1 + (vak + y) % 2] if fposmod(atan2(z, x) / TAU * 12.0, 1.0) > 0.1 else Palet.STEEN[4]})
	var r: Array = Palet.GROT
	Vorm.cil(v, 0, 0, 0, 7.4, 2 + op, r[3])
	Vorm.cil(v, 0, 2 + op, 0, 8.0, 1, r[2])
	Vorm.cil(v, 0, 3 + op, 0, 6.0, 1, r[1])
	for q in [[-2, 0, 1, 5], [2, 0, 1, 5], [-1, 4, 3, 2]]: Vorm.bx(v, -1, 4 + op + q[1], q[0], 2, q[3], q[2], IJZER[1 if q[2] > 1 else 2])      # de beugel voor de ketting
	if k in [1, 2, 3]:
		for z in [-4, 2]:
			if k != 3: Vorm.bx(v, 6, 3 + op, z, 1, 3, 3, WIT[0])
			Vorm.bx(v, 7 if k != 3 else 6, 3 + op, z + (1 if z < 0 else 0), 1, 2 if k != 3 else 1, 2, OOG)
	return v

## Een zeester die ligt te zonnen, met een zonnebril. 0 ligt, 1 tilt een arm, 2 zwaait, 3 bril omhoog.
static func zeester(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := doek(46, 32)
	var m := Vector2(23, 17)
	var o: Array = Palet.HERFST
	for y in 32:
		for x in 46:
			var q := Vector2(x + 0.5, y + 0.5) - m
			q.y *= 1.55
			var hk := atan2(q.y, q.x) + PI / 2.0
			var arm := fposmod(hk / TAU * 5.0 + 0.5, 1.0) - 0.5
			var nr := int(fposmod(roundf(hk / TAU * 5.0), 5.0))
			var lang := 19.0
			if nr == 1 and k in [1, 2]: arm += 0.06 if k == 1 else -0.08
			var r := lerpf(lang, 7.4, pow(clampf(absf(arm) * 2.0, 0.0, 1.0), 0.62))
			var d := q.length()
			if d > r: continue
			var c: Color = o[2] if d < r - 2.4 else o[3]
			if absf(arm) < 0.055 and d > 5.0 and int(d) % 4 < 2: c = o[1]
			elif Ruis.punt(x >> 1, y >> 1, 4) > 0.88: c = o[1]
			img.set_pixel(x, y, c)
	var by := 14 if k != 3 else 10
	for s in [-6, 1]:                                                           # zijn brilletje
		for y in 4: for x in 6: if not (y == 3 and x in [0, 5]): zet(img, 23 + s + x, by + y, Palet.GROT[5] if not (x == 1 and y == 0) else Palet.BLAUW[1])
	zet(img, 23, by + 1, Palet.GROT[5])
	if k == 3: for s in [-4, 3]: for y in 2: zet(img, 23 + s, 15 + y, OOG)
	for d in [[-2, 20], [-1, 21], [0, 21], [1, 21], [2, 20]]: zet(img, 23 + d[0], d[1], Palet.ROOD[4])
	return Art.Plaat.new(omlijn(img), -23, -17)

## Het paaltje waar het eiland lag, met een briefje. 0 stil, 1 het briefje wappert.
static func eilandbrief(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 2, 13, 2, HOUT[3])
	Vorm.bx(v, 0, 13, 0, 2, 1, 2, HOUT[1])
	for q in [[-2, 1], [2, -1], [1, 2], [-1, -2]]: Vorm.bx(v, q[0], 0, q[1], 2, 1, 2, Palet.MOS[4])
	var pl := Art.bak(v)
	var img := doek(30, 40)
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(13 + pl.dx, 36 + pl.dy))
	for y in 12:
		for x in 11:
			var dx := (1 if k == 1 and y > 6 else 0)
			var c: Color = WIT[0] if x > 0 and y < 11 else WIT[2]
			if y in [4, 6, 8] and x > 1 and x < (9 if y != 8 else 6): c = Palet.BLAUW[4]
			zet(img, 9 + x + dx, 12 + y, c)
	for d in [[0, 0], [1, 0], [0, 1], [1, 1]]: zet(img, 14 + d[0], 11 + d[1], Palet.ROOD[2])
	return Art.Plaat.new(omlijn(img), -13, -36)

## Een sliert wier plat op het zand.
static func wier(p := {}) -> Art.Plaat:
	var z: int = p.get("zaad", 1)
	var img := doek(44, 22)
	for s in 3:
		var a := Ruis.punt(s, 1, z) * TAU
		for i in 17:
			var q := Vector2(22, 11) + Vector2(cos(a), sin(a) * 0.45) * i + Vector2(0, sin(i * 0.7 + s) * 1.6)
			zet(img, int(q.x), int(q.y), Palet.MOS[4 if i % 4 else 2])
			zet(img, int(q.x), int(q.y) + 1, Palet.MOS[5])
			if i % 5 == 3: zet(img, int(q.x) + 1, int(q.y) - 1, Palet.MOS[3])
	return Art.Plaat.new(img, -22, -11)

static func poelglans(p := {}) -> Art.Plaat:
	return Teken.vel([
		["..wwww.................", ".......................", "...............c.......", ".......................", ".........wwwww........."],
		["...wwwwww..............", "...............w.......", "..............w.w......", "...............w.......", "..........www.........."],
		["......ww...............", "...............w.......", ".......................", "...www.................", "......................."],
		[".......................", ".......................", ".......................", "..wwwwww...............", "................www...."]][int(p.get("beeld", 0)) % 4], {}, -11, -2)

## Het paaltje met een touw langs het pad over het duin.
static func duinhek(p := {}) -> Array:
	var v: Array = []
	var h: int = p.get("hoog", 11)
	Vorm.bx(v, 0, 0, 0, 2, h, 2, HOUT[3])
	Vorm.bx(v, 0, h, 0, 2, 1, 2, HOUT[1])
	Vorm.bx(v, 0, h - 3, 0, 2, 1, 2, Palet.ZAND[1])
	return v

# ------------------------------------------------------------------ stand B

## Het eiland ligt er weer. Na 0 (stil) spuit het zachtjes een fonteintje: 1 klein, 2 hoger, 3 zakt.
static func eiland(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var pl: Art.Plaat = Oud.walvis({"beeld": 0})
	var r := pl.img.get_used_rect()
	var img := doek(r.size.x + 4, r.size.y + 22)
	img.blit_rect(pl.img, r, Vector2i(2, 22))
	var mx := img.get_width() * 5 / 8
	var top := 0
	for y in img.get_height(): if img.get_pixel(mx, y).a > 0.5: top = y; break
	var hoog: int = [0, 7, 15, 10][k]
	for y in hoog:
		zet(img, mx, top - y, WIT[0])
		if y < hoog - 3: zet(img, mx + 1, top - y, Palet.ZEE[0])
	if hoog > 0:
		for i in range(1, 6): for s in [-1, 1]: zet(img, mx + s * i, top - hoog + (i * i) / 4, WIT[0] if i % 2 else Palet.ZEE[0])
	for x in range(1, img.get_width() - 1):                                         # een randje schuim om zijn voet
		for y in range(img.get_height() - 1, 0, -1):
			if img.get_pixel(x, y).a > 0.5:
				if (x + k) % 5 != 0: img.set_pixel(x, y, Color("#F8FFFC"))
				break
	return Art.Plaat.new(img, pl.dx + r.position.x - 2, pl.dy + r.position.y - 22)

static func vuurlicht(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := doek(200, 60)
	var hk: float = [PI + 0.02, PI - 0.16, PI - 0.05, PI + 0.10][k]
	var r := Vector2.from_angle(-hk)
	for y in 60:
		for x in 180:
			var q := Vector2(x - 176, y - 30)
			var langs := q.dot(r)
			if langs < 4.0: continue
			var naast := absf(q.x * r.y - q.y * r.x)
			var half := 1.5 + langs * 0.10
			if naast > half: continue
			img.set_pixel(x, y, Color(Palet.GEEL[0], snappedf((0.80 if naast < half * 0.5 else 0.45) * clampf(1.0 - langs / 178.0, 0.0, 1.0), 0.05)))
	for y in range(-4, 5): for x in range(-5, 6): if Vector2(x, y).length() < 4.4: zet(img, 176 + x, 30 + y, Color("#FFFBE8"))
	return Art.Plaat.new(img, -176, -30)

# ------------------------------------------------------------------ post, en Flap in de wol

## Drie brieven die ver weg omlaag dwarrelen. 12 beeldjes voor een hele val; baan 0..2 begint ergens anders.
static func vliegbrief(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var start: int = p.get("start", 0)
	var t := posmod(k + start, 12)
	var img := doek(24, 18)
	var vorm: Array = [
		[".kkkkkkkkkkkk.", "kwwwwwwwwwwwwk", "kwswwwwwwwwswk", "kwwswwwwwwswwk", "kwwwswrrwswwwk", "kwwwwsrrswwwwk", "kwwwwwwwwwwwwk", "kwwwwwwwwwwwwk", ".kkkkkkkkkkkk."],
		["....kkkkkkkkk.", "...kwwwwwwwwwk", "..kwwsswwwsswk", ".kwwwwwrrwwwk.", ".kwwwwwrrwwk..", "kwwwwwwwwwk...", "kkkkkkkkkk...."],
		["..............", ".kkkkkkkkkkkk.", "kwwwwwwwwwwwwk", "kswwwwrrwwwwsk", ".kkkkkkkkkkkk."],
		[".kkkkkkkkk....", "kwwwwwwwwwk...", "kwsswwwsswwk..", ".kwwwrrwwwwwk.", "..kwwrrwwwwwk.", "...kwwwwwwwwwk", "....kkkkkkkkkk"]][t % 4]
	for y in vorm.size(): for x in 14:
		var l: String = vorm[y][x]
		if l != ".": zet(img, x + 5, y + 4, {"k": Palet.BLAUW[3], "w": WIT[0], "s": WIT[3], "r": Palet.ROOD[2]}[l])
	return Art.Plaat.new(img, -12 + roundi(sin(t * TAU / 6.0) * 8.0), -7 + t * 9)

## De wol om Flap en om het anker. Voetpunt = waar Flap staat (staplek gast2); anker = waar het anker staat, in pixels daarvandaan.
## 0: een bol, alleen zijn kop steekt eruit. 1: zijn neus en poten zijn vrij. 2: bijna los, de wol ligt op het zand.
static func wolpak(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var a: Array = p.get("anker", [14, -20])
	var img := doek(110, 90)
	var x := 50.0
	var y := 72.0
	var ax: float = x + a[0]
	var ay: float = y + a[1]
	# van Flap naar het anker, en een paar slagen eromheen
	for i in (4 if k < 2 else 2): Vijf.wol(img, [[ax - 7, ay - 26 + i * 3], [ax - 1, ay - 23 + i * 3], [ax + 7, ay - 27 + i * 3]], 0.3, 2)
	if k == 2:
		Vijf.wol(img, [[ax - 6, ay - 8], [ax - 12, ay + 6], [x - 6, y + 9], [x - 26, y + 6], [x - 36, y - 1], [x - 24, y - 5]], 1.0, 2)
		Vijf.wol(img, [[x - 20, y + 11], [x - 2, y + 14], [x + 20, y + 10], [x + 28, y + 5]], 1.0, 2)
		return Art.Plaat.new(img, -50, -72)
	Vijf.wol(img, [[ax + 6, ay - 17], [ax + 17, ay - 4], [x + 34, y - 9], [x + 22, y - 2]], 0.8, 2)       # rechts om zijn kop heen: zijn gezicht blijft vrij
	var n: int = [9, 4][k]
	for i in n:
		var h: float = y - 17.0 + i * 2.2 if k == 0 else y - 13.0 + i * 3.4
		var b: float = [22.5, 25.0][k] + sin(i * 1.9) * 1.6 - (absf(i - 4.0) * 0.7 if k == 0 else 0.0)
		var sch: float = [2.0, -2.5, 0.5, 3.0, -1.0, -3.0, 1.5, -0.5, 2.5][i]
		var af: float = maxf(0.0, 6.4 - i * [0.7, 1.4][k])                         # links hoog om zijn rug, rechts laag onder zijn kin: van voren zie je zijn hele gezicht
		Vijf.wol(img, [[x - b, h - 4 + sch - af * 0.4], [x - b * 0.62, h + 1 + sch * 0.6], [x, h + 3.4 + af * 0.5], [x + b * 0.62, h + 1 - sch * 0.3 + af * 1.1], [x + b, h - 4 - sch * 0.4 + af * 1.2]], 0.35, 2)
	return Art.Plaat.new(img, -50, -72)

## De sliert wol van de trap naar het anker, plat op het zand (in pixels van het beeld).
static func woldraad(_p := {}) -> Art.Plaat:
	var img := doek(120, 300)
	Vijf.wol(img, [[8, 190], [26, 200], [44, 218], [58, 234], [64, 246], [82, 246], [98, 240]], 1.6, 2)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

## Flap rolt als bol wol over het zand: 0 kop boven, 1 op zijn zij, 2 op zijn kop (alleen poten).
static func flaprol(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := doek(56, 52)
	var m := Vector2(28, 28)
	var hond: Array = [Color("#C98F5E"), Color("#A96F48"), Color("#8A5A3E")]
	for y in 52:
		for x in 56:
			var d := Vector2(x + 0.5, y + 0.5) - m
			if d.length() < 18.5: img.set_pixel(x, y, Vijf.WOL_D[0].lerp(Palet.LILA[4], 0.2) if d.y > 8 else Vijf.WOL_D[0])
	var draai := k * PI * 0.62
	for i in 9:
		var pun: Array = []
		for j in 5:
			var u := (j - 2) / 2.0
			var h := (i - 4) * 4.0
			var half := sqrt(maxf(4.0, 330.0 - h * h))
			var q := Vector2(u * half, h + (1.0 - u * u) * 3.5).rotated(draai)
			pun.append([m.x + q.x, m.y + q.y])
		Vijf.wol(img, pun, 0.3, 2)
	var kop := m + Vector2(4, -19).rotated(draai)
	if k < 2:
		for y in 52:
			for x in 56:
				var q := (Vector2(x + 0.5, y + 0.5) - kop).rotated(-draai * 0.7)
				var c := Color(0, 0, 0, 0)
				if (q - Vector2(-9, 3)).length() < 4.2 or (q - Vector2(9, 3)).length() < 4.2: c = hond[2]
				if q.length() < 8.6: c = hond[0]
				if (q - Vector2(1, 4)).length() < 4.4: c = WIT[0]
				if (q - Vector2(1, 2)).length() < 1.5 or (q - Vector2(-4, -1)).length() < 1.3 or (q - Vector2(5, -1)).length() < 1.3: c = OOG
				if (q - Vector2(0, -8)).length() < 5.0 and q.y < -5.0: c = Palet.BLAUW[4]
				if c.a > 0.0: img.set_pixel(x, y, c)
	else:
		for s in [-9, -2, 5]:
			for y in 9: for x in 4: zet(img, int(m.x) + s + x, int(m.y) - 24 + y + absi(s) / 4, hond[0] if y > 2 else WIT[0])
	return Art.Plaat.new(omlijn(img), -28, -46)
