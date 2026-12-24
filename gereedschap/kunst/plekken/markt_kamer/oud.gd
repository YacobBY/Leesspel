# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op deze plek hetzelfde bleef als elders: overgenomen uit plekken/markt, erbij, erbij3 (de markt, de post) en erbij3/binnensneeuw/_pak.gd.
## Zo hangt deze plek nergens van af. Het nieuwe staat in modellen.gd.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const S: Array = Palet.SNEEUW
const HOUT: Array = Palet.HOUT
const HALS := 20            ## hier begint elke kop van het dier van sneeuw
const KRUIN := 34           ## hier begint elke hoed


static func _om(v: Array, p: Dictionary) -> Array:
	return Vorm.draai(v) if p.get("om", false) else v

## Een plat plaatje van voxels: regels letters, `kl` geeft per letter een kleur of [kleur, z, dik]. Linksonder in (x, y).
static func _plat(v: Array, rijen: Array, x: int, y: int, z: int, kl: Dictionary) -> void:
	for j in rijen.size():
		var r: String = rijen[j]
		for i in r.length():
			var k = kl.get(r[i])
			if k == null: continue
			if k is Array: Vorm.bx(v, x + i, y + rijen.size() - 1 - j, z + k[1], 1, 1, k[2], k[0])
			else: Vorm.bx(v, x + i, y + rijen.size() - 1 - j, z, 1, 1, 1, k)

## Twee grote ogen, op elke zijde van een kop een: je ziet ze allebei. Naar de hoek toe lopen ze op, anders kijkt hij boos.
## `voor` = hoe ver naar voren, `van` = de buitenkant van het oog, b en h de maat. pupil: 1 groot, 2 klein (schrik). dz: de kop staat zoveel scheef.
static func _ogen(v: Array, voor: int, van: int, b: int, y: int, h: int, pupil: int, dz := 0) -> void:
	for i in b:
		var op := (i + 1) / 2
		var y0 := y + op
		var hoog := h if i > 0 and i < b - 1 or b < 4 else h - 1
		for j in hoog:
			var k: Color = WIT[0]
			if pupil == 1 and i >= b - 2 and j < 2 or pupil == 2 and i == b / 2 and j == 1: k = OOG
			Vorm.bx(v, voor, y0 + j, van + i, 1, 1, 1, k)
			Vorm.bx(v, van + i + dz, y0 + j, voor - dz, 1, 1, 1, k)

static func _top(vorm: String, x: int, b: int) -> int:
	var r := mini(x, b - 1 - x)
	match vorm:
		"trap": return mini(r / 3, (b / 2 - 3) / 3) * 4
		"klok":
			var t := (r + 1.0) / (b / 2.0)
			if t < 0.34: return roundi(1 + t * 6.0)
			return roundi(4.0 + 11.0 * sqrt(clampf((t - 0.34) / 0.60, 0.0, 1.0)))
		"tuit": return mini(r + 1, b / 2 - 2)
	return 0

static func _glas(nacht: bool, x: int, y: int) -> Color:
	if nacht: return Palet.LICHT if (x + y) % 5 else Palet.LICHT_D
	return Palet.BLAUW[0] if posmod(x - y, 7) in [0, 1] else Palet.BLAUW[1]

## Raam met kruis, vensterbank en (als `luik` er is) twee open luiken met een ruit erin.
static func _raam(v: Array, x: int, y: int, b: int, h: int, luik, nacht: bool, bloem := false) -> void:
	Vorm.bx(v, x - 1, y - 1, 1, b + 2, h + 2, 1, WIT[0])
	for i in b:
		for j in h:
			if i == b / 2 or j == h * 2 / 3: continue
			Vorm.bx(v, x + i, y + j, 1, 1, 1, 1, _glas(nacht, x + i, y + j))
	Vorm.bx(v, x - 1, y - 2, 1, b + 2, 1, 2, WIT[1])
	if luik != null:
		for x0 in [x - 5, x + b + 1]: _luik(v, x0, y - 1, 4, h + 2, luik)
	if bloem:
		Vorm.bx(v, x - 1, y - 3, 2, b + 2, 3, 2, Palet.HOUT[3])
		for i in b + 2: Vorm.bx(v, x - 1 + i, y, 2 + i % 2, 1, 1 + int(i % 3 == 0), 1, [Palet.LOOF[3], Palet.ROOD[1], Palet.LOOF[2], Palet.ROZE[1]][Ruis.heel(i, x, 2) % 4])

static func _luik(v: Array, x: int, y: int, b: int, h: int, rij: Array) -> void:
	Vorm.bx(v, x, y, 1, b, h, 1, rij[3])
	for i in range(1, b - 1):
		for j in range(1, h - 1):
			if j != h / 2: Vorm.bx(v, x + i, y + j, 1, 1, 1, 1, rij[2])

static func _deur(v: Array, x: int, rij: Array, nacht: bool, b := 12) -> void:
	Vorm.bx(v, x, 0, 1, b, 25, 1, WIT[0])
	Vorm.bx(v, x + 1, 0, 1, b - 2, 19, 1, rij[3])
	for i in range(1, b - 3):
		for j in range(2, 17):
			if j in [8, 9] or i == (b - 2) / 2: continue
			Vorm.bx(v, x + 1 + i, j, 1, 1, 1, 1, rij[2])
	for i in b - 2:                                         # bovenlicht
		for j in 3: Vorm.bx(v, x + 1 + i, 20 + j, 1, 1, 1, 1, _glas(nacht, i, j))
	Vorm.bx(v, x + b - 4, 9, 2, 1, 2, 1, Palet.GEEL[2])
	Vorm.bx(v, x - 1, 0, 1, b + 2, 1, 4, Palet.STEEN[1])

static func _hoed(v: Array, x: float, y: int, z: float, soort: String) -> void:
	match soort:
		"zon":                                              # brede roze hoed met een wit lint en een bloem
			Vorm.cil(v, x, y, z, 5.0, 1, Palet.ROZE[2])
			Vorm.cil(v, x, y + 1, z, 3.0, 1, WIT[0])
			Vorm.ell(v, x, y + 2, z, 2.9, 3.6, 2.9, Palet.ROZE[1], {"e": 2.0, "ymin": y + 2})
			for q in [[3, 1, 1], [3, 1, 3], [3, 2, 2], [4, 1, 2]]: Vorm.bx(v, x + q[0], y + q[1], z + q[2] - 1, 1, 1, 1, Palet.GEEL[2] if q[1] == 1 else WIT[0])
		"bol":                                              # groen jagershoedje met een veer
			Vorm.cil(v, x, y, z, 4.0, 1, Palet.NAALD[3])
			Vorm.ell(v, x, y + 1, z, 3.0, 4.4, 3.0, Palet.NAALD[2], {"e": 2.0, "ymin": y + 1})
			for i in 6: Vorm.bx(v, x + 1 - i / 3, y + 2 + i, z - 4 - i / 3, 1, 1, 1, Palet.ROOD[1] if i < 4 else Palet.ROOD[0])
		"hoog":
			Vorm.cil(v, x, y, z, 4.2, 1, Palet.LILA[4])
			Vorm.cil(v, x, y + 1, z, 2.6, 7, Palet.LILA[3])
			Vorm.cil(v, x, y + 1, z, 2.8, 1, Palet.GEEL[2])
		"feest":                                            # punthoed, blauw met gele stippen
			for j in 10:
				var n := v.size()
				Vorm.cil(v, x, y + j, z, 3.4 - j * 0.32, 1, Palet.BLAUW[2] if j else Palet.GEEL[2])
				for i in range(n, v.size()): if j in [2, 5, 8] and (int(v[i]["x"]) * 2 + int(v[i]["z"]) + j + 60) % 5 == 0: v[i]["k"] = Palet.GEEL[1]
			Vorm.ell(v, x, y + 10.4, z, 1.4, 1.4, 1.4, Palet.GEEL[2], {"e": 2.2})
		"pot":
			Vorm.cil(v, x, y, z, 2.4, 4, Palet.HERFST[3], 3.0)
			Vorm.cil(v, x, y + 4, z, 3.5, 1, Palet.HERFST[2])
			Vorm.bx(v, x, y + 5, z, 1, 4, 1, Palet.LOOF[4])
			for q in [[1, 0, 0], [2, 1, 0], [0, 0, 1], [0, 1, 2]]: Vorm.bx(v, x + q[0], y + 5 + q[1], z + q[2], 1, 1, 1, Palet.LOOF[3])
			for q in [[1, 0], [-1, 0], [0, 1], [0, -1]]: Vorm.bx(v, x + q[0] * 2 - int(q[0] > 0), y + 9, z + q[1] * 2 - int(q[1] > 0), 2 if q[0] else 1, 2, 2 if q[1] else 1, Palet.ROZE[1])
			Vorm.bx(v, x, y + 9, z, 1, 2, 1, Palet.GEEL[2])

static func niets(_p := {}) -> Art.Plaat:
	return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Plaatjes over elkaar: [[Plaat, dx, dy], ...] wordt een Plaat met hetzelfde voetpunt.
static func samen(lijst: Array) -> Art.Plaat:
	var r := Rect2i()
	for i in lijst.size():
		var p: Art.Plaat = lijst[i][0]
		var q := Rect2i(p.dx + lijst[i][1], p.dy + lijst[i][2], p.img.get_width(), p.img.get_height())
		r = q if i == 0 else r.merge(q)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for l in lijst:
		var p: Art.Plaat = l[0]
		img.blend_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(p.dx + l[1], p.dy + l[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Een rond hoopje verse aarde met een donker gat erin, zo groot als Komma. beeld 0 ligt stil, 1 tot 3 een wolkje aarde dat opveert, 4 twee oogjes in het gat.
static func hoopje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var bol := 0.6 if k == 1 else 0.0
	for x in range(-6, 7):
		for z in range(-6, 7):
			var d := Vector2(x, z).length() / 5.4
			if d > 1.0 + (Ruis.punt(x, z, 4) - 0.5) * 0.22: continue
			var hoog := (1.0 - d * d) * 6.6 + (Ruis.punt(x, z, 6) - 0.5) * 1.3 + bol
			var g := Vector2(x - 0.6, z - 0.6).length()
			var h := maxi(1, roundi(hoog))
			if g < 2.6: h = maxi(1, h - 2)
			for y in range(maxi(0, h - 3), h):
				var c: Color = Palet.AARDE[1 + Ruis.heel(x >> 1, (z >> 1) * 5 + y, 3) % 3]
				if g < 2.6: c = Color("#59413F")
				elif g < 3.6 and y == h - 1: c = Palet.AARDE[0]
				v.append({"x": x, "y": y, "z": z, "k": c})
	for q in [[-7, 2], [5, 5], [3, -7], [-3, 6]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, Palet.AARDE[2])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if k in [1, 2, 3]:
		var wolk: Array = [["..bcb..", ".babab.", "bcaaacb", ".bcccb."], ["...bb....", ".bbaabb..", "baaaaaab.", "bcaaaacab", ".bcbbccb.", "..c...c..", ".c......c"], ["b...bb..b", "..b....b.", "b..bab..b", ".c.....c.", "...c.c...", "c.......c"]][k - 1]
		lijst.append([Teken.vel(wolk, {"a": Palet.AARDE[0], "b": Palet.AARDE[1], "c": Palet.AARDE[3]}, -4, -6), 1, [-10, -15, -20][k - 1]])
	if k == 4: lijst.append([Teken.vel(["w..w", "k..k"], {"w": WIT[0], "k": OOG}, -2, 0), 1, -8])
	return samen(lijst)

## Klein houten stoeltje (rug naar -x, dus zitten met je gezicht naar +x). Op de rug een lichte, kale plek in de vorm van een S. letter: de S zit er nog op (strand, aflevering 1). hoed: er ligt een blauwe punthoed met sterren op.
static func stoeltje(p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	for q in [[-4, -4], [3, -4], [-4, 3], [3, 3]]: Vorm.bx(v, q[0], 0, q[1], 1, 5, 1, h[4])
	Vorm.bx(v, -4, 5, -4, 8, 1, 8, h[2])
	Vorm.bx(v, -4, 4, 3, 8, 1, 1, h[3])
	Vorm.bx(v, 3, 4, -4, 1, 1, 8, h[3])
	Vorm.bx(v, -4, 6, -4, 1, 13, 8, h[3])
	Vorm.bx(v, -4, 19, -3, 1, 1, 6, h[2])
	Vorm.verf(v, -4, -4, 6, 18, -4, -4, h[2])
	Vorm.verf(v, -4, -4, 6, 18, 3, 3, h[4])
	# de plek waar jaren een letter zat: licht hout, met twee spijkergaatjes. Rechts in beeld is -z.
	var s := ["###", "#..", "###", "..#", "###"]
	for r in 5:
		for a in 3: if s[r][a] == "#": Vorm.verf(v, -4, -4, 16 - r, 17 - r, 1 - a, 1 - a, h[0] if not p.get("letter", false) else Palet.BLAUW[3])
	if not p.get("letter", false): for q in [[8, 1], [8, -2]]: Vorm.verf(v, -4, -4, q[0], q[0], q[1], q[1], h[5])
	if p.get("hoed", false):
		Vorm.cil(v, 0, 6, 0, 4.6, 1, Palet.BLAUW[4])
		for j in 12:
			var n := v.size()
			Vorm.cil(v, 0.0 - j * 0.12, 7 + j, 0, 3.3 - j * 0.27, 1, Palet.BLAUW[3])
			for i in range(n, v.size()): if (int(v[i]["x"]) - int(v[i]["z"]) + j / 2 * 3 + 60) % 7 == 0 and j % 4 != 3: v[i]["k"] = Palet.GEEL[1]
	return v

## Het bord van Dons: op twee poten, met glinsterende streepjes (het rijm), eronder een rond hoopje. oren: er liggen twee nepoortjes aan een band op het hoopje;
## r: een piepkleine letter van potlood voor het tweede streepje; glans 1, 2: een glinster loopt over het bord. In de linker poot een krasje: een poot en een hart.
static func brilbord(p := {}) -> Art.Plaat:
	var v: Array = []
	for z in [-9, 8]:
		Vorm.bx(v, 0, 0, z, 2, 27, 2, Palet.HOUT[4])
		Vorm.bx(v, 0, 27, z, 2, 1, 2, Palet.HOUT[2])
		Vorm.bx(v, -1, 0, z - 1, 4, 1, 4, Palet.AARDE[2])
	Vorm.bx(v, 0, 11, -7, 2, 15, 15, Palet.HOUT[3])
	Vorm.bx(v, 2, 11, -8, 1, 15, 17, Palet.HOUT[1])
	Vorm.verf(v, 2, 2, 11, 11, -8, 8, Palet.HOUT[3])
	Vorm.verf(v, 2, 2, 25, 25, -8, 8, Palet.HOUT[0])
	for y in [15, 20]: Vorm.verf(v, 2, 2, y, y, -8, 8, Palet.HOUT[2])
	for q in [[24, -7], [24, 7], [12, -7], [12, 7]]: Vorm.verf(v, 2, 2, q[0], q[0], q[1], q[1], Palet.HOUT[5])
	var bord := Art.bak(v)
	# de streepjes: op de pixel, langs het bord (rechts in beeld loopt het omhoog); donker, met een glinster erin
	var img := Image.create_empty(64, 90, false, Image.FORMAT_RGBA8)
	var glans: int = p.get("glans", 0)
	var zet := func(r: float, z: float, dy: int, c: Color) -> void: img.set_pixel(roundi((3.0 - z) * 2.0) + 32, roundi(3.0 + z - r * 2.0) + dy + 80, c)
	for r: Array in [[24, [[6.5, 3.5], [1.0, 3.0], [-4.0, 2.5]]], [19, [[6.5, 2.0], [2.0, 4.5]]], [14, [[6.5, 5.5], [-1.0, 4.0]]]]:
		for w: Array in r[1]:
			for i in int(w[1] * 2.0):
				var z: float = w[0] - i / 2.0
				var licht := posmod(i * 5 + int(r[0]) * 3 + glans * 4, 13)
				for dy in 3: zet.call(r[0], z, dy, Palet.GEEL[0] if licht == 0 and dy < 2 else (Palet.GEEL[3] if licht in [1, 12] else Palet.HOUT[5]))
	for i in 5: for dy in 4: zet.call(19, 4.0 - i / 2.0, dy, Palet.HOUT[0])               # de kale plek: hier hoort nog een letter
	if p.get("r", false): for q in [[1, 0], [1, 1], [1, 2], [1, 3], [2, 1], [3, 0]]: zet.call(19, 4.0 - q[0] / 2.0, q[1], Palet.GROT[4])     # een r van potlood
	# het krasje op de linker poot: een hart, met drie teentjes erboven
	for q in [[0, 0], [2, 0], [0, 1], [1, 1], [2, 1], [1, 2], [0, -3], [1, -4], [2, -3]]: img.set_pixel(32 - 15 + q[0], 80 + 1 + q[1], Palet.HOUT[1])
	var hoop: Array = []
	for x in range(-4, 5):
		for z in range(-5, 6):
			var d := Vector2(x / 4.2, z / 5.0).length()
			if d > 1.0: continue
			var h := maxi(1, roundi((1.0 - d * d) * 4.4 + Ruis.punt(x, z, 3) - 0.4))
			for y in range(maxi(0, h - 2), h): hoop.append({"x": x, "y": y, "z": z, "k": Palet.AARDE[1 + Ruis.heel(x >> 1, (z >> 1) + y * 3, 5) % 3]})
	var lijst: Array = [[bord, 0, 0], [Art.Plaat.new(img, -32, -80), 0, 0], [Art.bak(hoop), 12, 6]]
	if p.get("oren", false):
		var w := {"w": Palet.ROTS[0], "W": Palet.ROTS[2], "p": Palet.ROZE[2], "d": Palet.ROTS[5], "b": Palet.ROOD[3], "B": Palet.ROOD[4]}
		lijst.append([Teken.vel(["..dd........dd..", ".dwwd......dwwd.", ".dwpwd....dwpwd.", ".dwppd....dppwd.", "..dwpwd..dwpwd..", "..dwppd..dppwd..", "...dwpwddwpwd...", "...dWppddppWd...", "....bbbbbbbb....", "...bB......Bb...", "...bB......Bb..."], w, -8, -11), 13, 2])
	return samen(lijst)

static func leeg_beeld(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func bol(img: Image, cx: float, cy: float, rx: float, ry: float, rij: Array) -> void:
	for y in range(floori(cy - ry), ceili(cy + ry) + 1):
		for x in range(floori(cx - rx), ceili(cx + rx) + 1):
			var q := Vector2((x - cx) / rx, (y - cy) / ry)
			if q.length() > 1.0: continue
			var l := q.x * 0.5 - q.y
			stip(img, x, y, rij[0] if l > -0.15 else (rij[1] if l > -0.75 else rij[2]))

## Een donker randje van een pixel om alles wat er staat, zoals om alles in het spel.
static func omlijn(img: Image, k: Color) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height() and img.get_pixelv(q).a > 0.5:
					uit.set_pixel(x, y, k)
					break
	return uit

## Een bult sneeuw om op iets te leggen (voxels): rx, rz, hoog, zaad.
static func bult(v: Array, cx: float, y0: int, cz: float, rx: float, rz: float, hoog: float, zaad := 1) -> void:
	for x in range(floori(cx - rx), ceili(cx + rx) + 1):
		for z in range(floori(cz - rz), ceili(cz + rz) + 1):
			var d := Vector2((x - cx) / rx, (z - cz) / rz).length() + (Ruis.vlek(x, z, 4.0, zaad) - 0.5) * 0.3
			if d > 1.0: continue
			var h := maxi(1, roundi((1.0 - d * d) * hoog))
			for y in range(maxi(0, h - 3), h): v.append({"x": x, "y": y0 + y, "z": z, "k": S[0 if y == h - 1 else 1]})

## Het hoopje dat een wolkje sneeuw puft: beeld 0 tot 2, als los plaatje over het hoopje heen (zelfde voetpunt). met: Plaat of voxels van het hoopje zelf.
static func pufwolk(k: int) -> Art.Plaat:
	return Teken.vel([["...ss...", "..swws..", ".swwwws.", "..wwww..", "...ww..."], ["...ssss...", ".sswwwwss.", "swwwwwwwws", "swwwswwwws", ".wwwwwwww.", "...s..s...", "..w....w.."],
		["w...ss...w", "..s....s..", ".w..ww..s.", "s........w", "..w....s..", "w...s....s"]][k], {"w": S[0], "s": S[4]}, -5, [-20, -27, -32][k])

## Het wolkje van Vries: hangt boven de plek waar het altijd sneeuwt, met vlokken eronder. beeld 0 tot 2 (een lus), b breed, val = zoveel px vallen ze, zaad.
static func sneeuwwolk(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var b: int = p.get("b", 34)
	var val: int = p.get("val", 40)
	var img := leeg_beeld(b + 8, 20 + val)
	for q: Array in [[0.18, 11, 0.16, 5], [0.38, 8, 0.20, 7], [0.62, 9, 0.20, 6], [0.82, 12, 0.15, 4.4]]:
		bol(img, 4 + b * q[0], q[1] + (1 if k == 1 else 0), b * q[2], q[3], [Color("#FFFFFF"), Color("#EEF3FA"), Color("#CFDAEC")])
	for x in range(6, b + 2): for y in range(12, 15): if img.get_pixel(x, y).a > 0.5 or y < 14: stip(img, x, y, Color("#DCE5F2") if y > 12 else Color("#EEF3FA"))
	img = omlijn(img, Color("#8FA3C8"))
	for i in val / 3:
		var x := 6 + Ruis.heel(i, 1, 5) % (b - 4)
		var y := 17 + posmod(Ruis.heel(i, 2, 5) % val + k * val / 3, val)
		stip(img, x, y, S[0])
		if i % 3 == 0: for d in [[1, 0], [0, 1], [1, 1]]: stip(img, x + d[0], y + d[1], S[1] if d[0] else S[2])
	return Art.Plaat.new(img, -b / 2 - 4, 0)

static func snij(p: Art.Plaat) -> Art.Plaat:
	var r := p.img.get_used_rect()
	return Art.Plaat.new(p.img.get_region(r), p.dx + r.position.x, p.dy + r.position.y)

## De leunstoel van Dons: lila, met oren aan de rug en een gehaakt kleedje. kant 0 = rug, zitting en de achterste leuning; 1 = de voorste leuning, de rand
## van de zitting en het voetenbankje. Daartussen zit zij, met haar gezicht naar +x. puf: het kussen veert op.
static func zetel(p := {}) -> Array:
	var v: Array = []
	var r: Array = Palet.LILA
	if p.get("kant", 0) == 1:
		Vorm.ell(v, 0, 4, 8, 7.0, 4.4, 2.2, r[2], {"e": 3.4, "ymin": 1})
		Vorm.ell(v, 1, 7.6, 8, 6.2, 1.4, 2.2, r[1], {"e": 2.6})
		Vorm.ell(v, 6.6, 3, 0, 1.8, 2.6, 6.6, r[3], {"e": 3.4, "ymin": 1})
		Vorm.verf(v, 7, 9, 3, 4, 6, 9, r[4])
		for q in [[14, -2], [18, -2], [14, 3], [18, 3]]: Vorm.bx(v, q[0], 0, q[1], 1, 2, 1, HOUT[4])
		Vorm.ell(v, 16.5, 3, 0.8, 3.4, 2.0, 4.0, r[2], {"e": 3.2, "ymin": 2})
		Vorm.verf(v, 12, 20, 4, 6, -5, 6, r[1])
		for z in [-2, 1, 4]: Vorm.verf(v, 12, 20, 4, 6, z, z, WIT[0])
		return v
	for q in [[-8, -8], [5, -8], [-8, 7]]: Vorm.bx(v, q[0], 0, q[1], 2, 2, 2, HOUT[4])
	Vorm.ell(v, 0, 3, 0, 7.6, 2.4, 7.6, r[3], {"e": 3.6, "ymin": 1})
	Vorm.ell(v, 1, 5 if not p.get("puf", false) else 7, 0, 6.4, 1.8, 6.0, r[1], {"e": 3.2})
	Vorm.ell(v, -7, 13, 0, 2.6, 11.6, 7.8, r[2], {"e": 3.2, "ymin": 2})                          # de rug
	for z in [-8, 8]: Vorm.ell(v, -4.6, 18, z, 3.4, 6.0, 1.6, r[2], {"e": 2.6})                    # de oren
	Vorm.ell(v, 0, 5, -8, 7.0, 4.0, 2.2, r[2], {"e": 3.2, "ymin": 2})                              # de achterste leuning
	for q in [[20, -3], [20, 0], [20, 3], [16, -2], [16, 2]]: Vorm.oog(v, q[0], q[1], 1, r[4])
	for z in range(-5, 6):                                                                         # het gehaakte kleedje, met een schulprand
		var lang := 7 - absi(z) / 3 + int(z % 3 == 0) * 2
		var top := -1
		for q in v: if q["z"] == z and q["x"] < -4: top = maxi(top, q["y"])
		for q in v:
			if q["z"] != z or q["x"] > -3: continue
			if q["y"] > top - lang and (q["y"] >= top or q["x"] >= -6): q["k"] = [WIT[0], Palet.ROZE[1], WIT[1]][posmod(q["y"] + z, 3)] if posmod(q["y"] * 2 + z, 5) else r[2]
	return v

## Bol bakt buiten: een kring keien met vuur, een rooster op vier pootjes met drie broden (een zwart), de schep ernaast en een krijtbordje ertegen.
## beeld 0 tot 2 flakkert; 3: het zwarte brood ploft en rookt.
static func vuurvorm(p := {}) -> Array:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for i in 9:
		var h := TAU * i / 9.0 + 0.2
		Vorm.ell(v, cos(h) * 6.6, 1, sin(h) * 6.6, 2.0, 1.9, 2.0, Palet.STEEN[2 + i % 2], {"ymin": 0})
	for q in [[-4, 1, 4, -1], [1, -4, -1, 4]]: Vorm.tak(v, Vector3(q[0], 1, q[1]), Vector3(q[2], 2, q[3]), 0.9, HOUT[4])
	for q in [[0, 0, 9, 3.0], [4, 1, 8, 2.2], [0, 4, 9, 2.4], [2, -3, 7, 1.8], [4, 5, 6, 2.0]]:
		var top: int = q[2] + [0, 2, -1, 1][(k + q[0] + 4) % 4]
		for y in mini(top, 10):
			var s: float = q[3] * (1.0 - pow(float(y) / top, 1.6)) + 0.2
			Vorm.cil(v, q[0], 2 + y, q[1], s, 1, Palet.LICHT if y < top * 0.4 else (Palet.LICHT_D if y < top * 0.7 else Palet.VUUR))
	for q in [[-7, -7], [6, -7], [-7, 6], [6, 6]]: Vorm.bx(v, q[0], 0, q[1], 1, 12, 1, Palet.STEEN[5])
	for a in range(-7, 7):
		for z in [-7, 6]: Vorm.bx(v, a, 12, z, 1, 1, 1, Palet.STEEN[4])
		for x in [-7, -4, -1, 2, 5, 6]: Vorm.bx(v, x, 12, a, 1, 1, 1, Palet.STEEN[4])
	for q in [[-4, -3, 0], [-3, 4, 1], [4, 1, 0]]:
		var n := v.size()
		var zwart: bool = q[2] == 1
		var hop := 3 if zwart and k == 3 else 0
		Vorm.ell(v, q[0], 14.6 + hop, q[1], 2.8, 2.4, 4.0, Palet.HERFST[2] if not zwart else Palet.GROT[4], {"e": 2.4, "ymin": 13 + hop})
		for i in range(n, v.size()):
			var w: Dictionary = v[i]
			if posmod(w["z"] - q[1] + 9, 3) == 0 and w["y"] > 15 + hop: w["k"] = Palet.PLEISTER[0] if not zwart else Palet.GROT[2]
			elif w["y"] > 15 + hop: w["k"] = Palet.HERFST[1] if not zwart else Palet.GROT[3]
	Vorm.tak(v, Vector3(10, 1, -10), Vector3(4, 21, -9), 0.0, HOUT[3])                              # de broodschep leunt tegen het rooster
	for q in [[21, 4], [22, 4], [23, 4], [24, 3], [25, 3], [26, 3]]: Vorm.bx(v, q[1] - 1, q[0], -9, 1, 1, 1, HOUT[1])
	for y in range(21, 27): Vorm.bx(v, 2, y, -11, 1, 1, 5, HOUT[1] if y < 26 else HOUT[0])
	return v

static func vuur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var lijst: Array = [[Art.bak(vuurvorm(p)), 0, 0]]
	if k == 3: lijst.append([Teken.vel(["...aa.", ".aabba", "abbbba", ".abba.", "..aa..", "...a.."], {"a": Palet.STEEN[3], "b": Palet.STEEN[2]}, -3, 0), -14, -44])
	else: lijst.append([Teken.vel([["..a.", ".ab.", "..b."], [".a..", "..b.", ".ab."], ["a..a", ".bb.", "..a."]][k], {"a": Palet.STEEN[1], "b": Palet.STEEN[2]}, -2, 0), -13 + k, -42 - k * 2])
	# het krijtbordje, schuin tegen de keien
	lijst.append([Teken.vel(["ooooooooooo..", "ozzzzzzzzzoo.", "ozwwzwwwzzoe.", "ozzzzzzzzzoe.", "ozwwwzwwzzoe.", "ozzzzzzzzzoe.", "ozwzwwwwzzoe.", "ozzzzzzzzzoe.", "ooooooooooo..", ".e.......e..."],
		{"o": HOUT[2], "z": Color("#5F7F7C"), "w": WIT[0], "e": HOUT[4]}, 0, 0), -15, 4])
	return samen(lijst)

## Een schaap van sneeuw dat rent, naar rechts; voetpunt = midden onder zijn poten.
static func sneeuwschaap(p := {}) -> Art.Plaat:
	var img := leeg_beeld(60, 48)
	_schaap(img, Vector2(30, 24), true, 1.0, int(p.get("beeld", 0)))
	return snij(Art.Plaat.new(img, -30, -38))

static func _schaap(img: Image, m: Vector2, rechts: bool, maat: float, stap: int) -> void:
	var los := leeg_beeld(60, 48)
	var r := 1.0 if rechts else -1.0
	var q := Vector2(30, 24)
	for i in 4:
		var x: float = q.x + r * [-8, -4, 5, 9][i] * maat
		var uit: float = r * ([-3, 2][(i + stap) % 2]) * maat
		for t in 7: for d in 2: stip(los, roundi(x + uit * t / 6.0) + d, roundi(q.y + 6 * maat + t * maat), S[3])
	bol(los, q.x - r * 13 * maat, q.y - 2 * maat, 3 * maat, 2.6 * maat, [S[0], S[1], S[2]])
	for w: Array in [[-7, 1, 6.5], [0, 2, 7.0], [7, 1, 6.0], [-4, -4, 6.0], [4, -4, 6.0]]: bol(los, q.x + r * w[0] * maat, q.y + w[1] * maat, w[2] * maat, w[2] * maat * 0.86, [S[0], S[1], S[3]])
	bol(los, q.x + r * 14 * maat, q.y - 6 * maat, 4.6 * maat, 4.4 * maat, [S[2], S[3], S[4]])       # de kop
	bol(los, q.x + r * 12 * maat, q.y - 10 * maat, 4.0 * maat, 2.4 * maat, [S[0], S[0], S[2]])      # het krulletje
	bol(los, q.x + r * 10 * maat, q.y - 6 * maat, 1.4 * maat, 2.8 * maat, [S[3], S[4], S[4]])       # het oor
	for d in 2: stip(los, roundi(q.x + r * 15 * maat), roundi(q.y - 7 * maat) + d, Palet.BLAUW[5])
	los = omlijn(los, S[5])
	img.blend_rect(los, Rect2i(0, 0, 60, 48), Vector2i(m.round()) - Vector2i(30, 24))

## Het lijf: rond, lang (dun en hoog op zijn achterpoten), vleugels, of bal: de eerste bal die Dot rolt.
static func dier_lijf(p := {}) -> Array:
	var v: Array = []
	var s: String = p.get("soort", "rond")
	match s:
		"rond":
			Vorm.ell(v, 0, 9.6, 0, 9.4, 10.4, 9.4, S[0], {"e": 2.3, "ymin": 0})
			for z in [-6, 6]: Vorm.ell(v, 7, 1.4, z, 4.0, 2.4, 3.2, S[0], {"ymin": 0})
			for z in [-9, 9]: Vorm.ell(v, 4, 11, z, 3.4, 2.4, 2.4, S[0])
		"bal":
			Vorm.ell(v, 0, 9.0, 0, 10.0, 11.4, 10.0, S[0], {"e": 2.2, "ymin": 0})
			bult(v, 8, 0, 10, 5, 4, 3, 4)
		"lang":
			Vorm.ell(v, 0, 4.6, 0, 6.8, 5.4, 6.8, S[0], {"e": 2.4, "ymin": 0})
			Vorm.ell(v, 0, 12, 0, 4.8, 9.4, 4.8, S[0], {"e": 2.6})
			for z in [-5, 5]:
				Vorm.ell(v, 6, 1.2, z, 4.2, 2.0, 2.4, S[0], {"ymin": 0})
				Vorm.tak(v, Vector3(2, 15, z), Vector3(5, 8, z * 1.5), 1.2, S[0])
			Vorm.tak(v, Vector3(-6, 2, 0), Vector3(-10, 7, 5), 1.3, S[0])
		"vleugels":
			Vorm.ell(v, 0, 9.4, 0, 7.4, 10.4, 6.8, S[0], {"e": 2.3, "ymin": 0})
			for kant in [-1, 1]:
				for i in 5: Vorm.ell(v, -1 - i * 0.8, 15 + i * 1.6 - absf(i - 2) * 0.4, kant * (7 + i * 2.0), 3.4 - i * 0.3, 3.6 - i * 0.35, 1.8, S[0])
				for i in 4: Vorm.ell(v, -2 - i, 11 + i * 2.2, kant * (8 + i * 2.2), 1.6, 2.6, 1.3, S[1])
			for z in [-3, 3]: Vorm.ell(v, 6, 1, z, 3.4, 1.6, 2.2, Palet.HERFST[1], {"ymin": 0})
	Vorm.ell(v, 0, HALS - 0.5, 0, 4.6, 1.8, 4.6, S[0])
	for q in v:
		if q["k"] != S[0]: continue
		if q["y"] < 2: q["k"] = S[2]
		elif q["y"] < 5 or q["y"] in [HALS - 1, HALS]: q["k"] = S[1]
	if s != "bal":                                                                                  # een sjaaltje, zodat kop en lijf bij elkaar horen
		for x in range(-8, 9): for z in range(-8, 9):
			var d := Vector2(x, z).length()
			if d < 7.6 and d > 4.0: Vorm.bx(v, x, HALS - 2, z, 1, 2 if d < 7.0 else 1, 1, Palet.LILA[3] if posmod(int(Vector2(x, z).angle() * 5.0 + 40.0), 4) < 3 else Palet.LILA[1])
		Vorm.bx(v, 7, HALS - 9, 4, 2, 8, 3, Palet.LILA[3])
		Vorm.verf(v, 7, 8, HALS - 9, HALS - 8, 4, 6, Palet.LILA[1])
		Vorm.verf(v, 7, 8, HALS - 5, HALS - 5, 4, 6, Palet.LILA[1])
	return v

## De kop kijkt naar +x, een tikje omhoog. oren, slurf of snavel; knipoog.
static func dier_kop(p := {}) -> Art.Plaat:
	var v: Array = []
	var s: String = p.get("soort", "oren")
	Vorm.ell(v, 1, HALS + 7, 0, 7.0, 7.6, 7.0, S[0], {"e": 2.4})
	for q in v: if q["y"] < HALS + 2: q["k"] = S[1]
	var n := v.size()
	match s:
		"oren":
			for z in [-5, 5]:
				for i in 9: Vorm.ell(v, -3 - i * 0.9, HALS + 11 + i * 1.7, z * (1.0 + i * 0.06), 1.9 - absf(i - 4) * 0.12, 1.8, 2.2 - absf(i - 4) * 0.2, S[0])
				for i in range(2, 7): Vorm.ell(v, -1.6 - i * 0.9, HALS + 11 + i * 1.7, z * (1.0 + i * 0.06), 1.2, 1.4, 1.0, Palet.ROZE[1])
			Vorm.ell(v, 6.6, HALS + 4, 2, 2.6, 2.6, 3.4, S[0])
			Vorm.ell(v, 9.0, HALS + 5.4, 2, 1.0, 1.0, 1.4, Palet.ROZE[3])
		"slurf":
			for z in [-1, 1]: Vorm.ell(v, -1, HALS + 8, z * 9, 2.0, 6.4, 5.0, S[0], {"e": 2.4})
			for z in [-1, 1]: Vorm.ell(v, 0.6, HALS + 8, z * 9.4, 1.2, 4.4, 3.2, S[2])
			for i in 9:
				var t := i / 8.0
				Vorm.ell(v, 7 + sin(t * 2.4) * 5.6, HALS + 5 - t * 7.0 + maxf(0.0, t - 0.6) * 14.0, 2.0 + t * 1.5, 2.5 - t * 0.9, 2.1 - t * 0.5, 2.5 - t * 0.9, S[0 if i % 3 else 1])
		"snavel":
			for i in 5: Vorm.ell(v, 7 + i * 1.3, HALS + 5 - i * 0.25, 2, 1.4, 1.9 - i * 0.3, 3.0 - i * 0.5, Palet.HERFST[1])
			Vorm.verf(v, 6, 14, HALS + 4, HALS + 4, -4, 6, Palet.HERFST[3])
			for i in 3: Vorm.ell(v, -4 - i, HALS + 13 + i, 0, 1.6, 1.8, 1.2, S[0])
	if s != "snavel": for q in [-4, 6]: for zz in 2: Vorm.oog(v, HALS + 5, q + zz, 1, Palet.ROZE[1], 0)
	# ogen van kool, op de pixel; hij kijkt een beetje naar ons. Een knipoog is een boogje.
	var kl := {"k": OOG, "w": WIT[0], "s": S[4]}
	var oog := Teken.vel([".kk.", "kwkk", "kkkk", "kkkk", ".kk."], kl, 0, 0)
	var dicht := Teken.vel(["....", ".kk.", "k..k", "....", "...."], kl, 0, 0)
	return samen([[Art.bak(v), 0, 0], [oog, 14, -54], [dicht if p.get("knipoog", false) else oog, -1, -50]])

## Wat hij op heeft. Elke hoed past op elke kop: hij staat op de kruin.
static func dier_hoed(p := {}) -> Array:
	var v: Array = []
	match p.get("soort", "muts"):
		"muts":
			Vorm.cil(v, 0, KRUIN - 2, 0, 5.8, 3, Palet.GEEL[3])
			for y in 7: Vorm.cil(v, 0, KRUIN + y, 0, 5.2 - y * y * 0.075, 1, [Palet.LILA[4], Palet.LILA[3]][y / 2 % 2])
			for q in v: if q["y"] < KRUIN and posmod(q["x"] - q["z"], 3) == 0: q["k"] = Palet.GEEL[4]
			Vorm.ell(v, 0, KRUIN + 8.4, 0, 2.4, 2.2, 2.4, Palet.GEEL[1])
		"hoog":
			Vorm.cil(v, 0, KRUIN - 2, 0, 7.4, 1, Palet.GROT[3])
			Vorm.cil(v, 0, KRUIN - 1, 0, 4.6, 12, Palet.GROT[4], 5.2)
			for q in v:
				if q["y"] in [KRUIN, KRUIN + 1, KRUIN + 2]: q["k"] = Palet.ROOD[2]
				elif q["y"] == KRUIN + 10: q["k"] = Palet.GROT[3]
		"pan":
			for y in 6: Vorm.cil(v, 0, KRUIN - 2 + y, 0, 6.4, 1, Palet.BLAUW[3] if y else Palet.BLAUW[4])
			Vorm.cil(v, 0, KRUIN + 4, 0, 5.6, 1, Palet.BLAUW[2])
			Vorm.verf(v, -3, 3, KRUIN + 4, KRUIN + 4, -3, 3, Palet.BLAUW[1])
			Vorm.bx(v, 6, KRUIN + 1, -1, 8, 1, 2, HOUT[3])
			Vorm.bx(v, 13, KRUIN + 1, -1, 1, 1, 2, HOUT[1])
	return v

## Wat er in zijn buik zit, met een kransje eromheen: een zaadje, een belletje of een koek.
static func dier_buik(p := {}) -> Art.Plaat:
	var kl := {"s": S[4], "S": S[5], "a": HOUT[2], "A": HOUT[4], "l": Palet.GEEL[1], "g": Palet.GEEL[2], "G": Palet.GEEL[4], "k": Palet.HERFST[1], "K": Palet.HERFST[3], "c": HOUT[5], "m": Palet.GRAS[3]}
	var r: Array = {"zaadje": ["...sssss..", "..s.m.m.s.", ".s..mm...s", "s...aaa..s", "s..alaaA.s", "s..aaaAA.S", "s...aAA..S", ".s...A..S.", "..sssSSS.."],
		"bel": ["...ssss...", "..s.GG.s..", ".s..gg..s.", "s..glgG..s", "s..glgG..s", "s.gllggG.S", ".s.GGGGG.S", "..s..c..S.", "...ssSSS.."],
		"koek": ["...ssss...", "..skkkks..", ".skkckkKs.", "skckkkkkKs", "skkkkckkKs", "skkckkkkKS", ".skkkkcKS.", "..sKKKKS..", "...ssSS..."]}[p.get("soort", "zaadje")]
	return Teken.vel(r, kl, 5, -15)

## Het hoopje (uit de plek zelf) puft een wolkje sneeuw.
static func puf(p := {}) -> Art.Plaat:
	var oud = hoopje({"beeld": 0})
	return samen([[oud if oud is Art.Plaat else Art.bak(oud), 0, 0], [pufwolk(p.beeld), 1, 0]])

## Een dier uit de gebakken vellen, zodat Wolle en Komma precies zijn zoals overal.
static func _dier(wie: String, houding: String, r: int) -> Art.Plaat:
	var pad := "res://../../spel/beeld/dieren/" + wie
	var pl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json")).platen
	var n := "%s/%s/%d" % [wie, houding, r]
	if not pl.has(n): n = "%s/rust/%d" % [wie, r]
	var img := Image.new()
	img.load_png_from_buffer(FileAccess.get_file_as_bytes(pad + ".png"))
	img.convert(Image.FORMAT_RGBA8)
	var q: Dictionary = pl[n]
	return Art.Plaat.new(img.get_region(Rect2i(q.x, q.y, q.b, q.h)), q.dx, q.dy)

## Sneeuw heeft geen donkere omlijning maar een blauw randje, alleen aan de onderkant: zo hoort een bult bij het pak op de vloer.
static func zacht(v: Array) -> Art.Plaat:
	var a := Art.bak(v, false)
	var b := a.img.get_width()
	var h := a.img.get_height()
	var img := Image.create_empty(b + 2, h + 1, false, Image.FORMAT_RGBA8)
	a.img.convert(Image.FORMAT_RGBA8)
	img.blit_rect(a.img, Rect2i(0, 0, b, h), Vector2i(1, 0))
	for x in range(0, b + 2):
		for y in range(h, 0, -1):
			if img.get_pixel(x, y).a < 0.5 and img.get_pixel(x, y - 1).a > 0.5 and img.get_pixel(x, y - 1) != S[5]: img.set_pixel(x, y, S[4])
	return Art.Plaat.new(img, a.dx - 1, a.dy)
