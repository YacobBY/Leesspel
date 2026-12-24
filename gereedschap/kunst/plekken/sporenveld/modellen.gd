# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van het veld in de nacht: de lantaarn, de boom met rijp, het bruggetje, wie er in en op het ijs slaapt, en ver weg de berg met de
## spleet, het kasteel met de koepel en de molen met zijn muts. `beeld` kiest het bewegingsplaatje. `nacht` = de lichtjes ver weg branden.
const Vorm := preload("res://kern/vorm.gd")
const Bontmuts := preload("res://voorwerpen/bontmuts.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Maat := preload("res://kern/gasten_maat.gd")
const Tex := preload("res://plekken/sporenveld/texturen.gd")
const Kuil := preload("res://erbij4/_modellen.gd")
const OOG := Color("#4A3F47")
const S: Array = Tex.S
const HOUT: Array = Palet.HOUT
const IJZER := [Color("#8C86B0"), Color("#6F6A98"), Color("#5A5580"), Color("#48446A")]

static func tabel() -> Dictionary:
	return {"lantaarn": lantaarn, "lantaarn_vorm": lantaarn_vorm, "lampbord": lampbord, "boom": boom, "steen": steen, "brug": brug, "leuning": leuning, "eend": eend, "kikker": kikker,
		"bootje": bootje, "berg": berg, "kasteel": kasteel, "molen": molen, "riet": riet, "dans": dans, "fonkel": fonkel, "ster": ster, "gras": gras,
		"hoop": hoop, "vlieg": Kuil.vuurvlieg}

static func samen(lijst: Array) -> Art.Plaat: return Kuil.M.samen(lijst)

# ------------------------------------------------------------------ de lantaarn

const KAP := 31                     ## hier begint het lampenhuis, in voxels boven de sneeuw

## aan: hij brandt. motten: 0 = geen, 1 .. 4 = vlokken die als motten om de lamp dansen. blij: de kap wipt op.
static func lantaarn(p := {}) -> Art.Plaat:
	var v := lantaarn_vorm(p)
	var lijst: Array = [[Art.bak(v), 0, 0]]
	var m: int = [0, 0, 0, 1, 2, 3, 4][int(p.get("beeld", 0))]
	if m > 0:
		var voor := Image.create_empty(64, 44, false, Image.FORMAT_RGBA8)
		for i in 9:
			var a := TAU * (i / 9.0 + m / 4.0 * (0.5 if i % 2 else -0.5))
			var r := 17.0 + 5.0 * sin(i * 2.4 + m * 1.6)
			var q := Vector2i(32 + roundi(cos(a) * r * 1.3), 22 + roundi(sin(a) * r * 0.75))
			var wijd := (i + m) % 2 == 0                      # vleugels open of dicht
			for s: Array in ([[0, 0], [0, 1], [-1, -1], [1, -1], [-2, -1], [2, -1], [-2, -2], [2, -2], [-1, 0], [1, 0]] if wijd else [[0, 0], [0, 1], [-1, -1], [1, -1], [-1, -2], [1, -2], [0, -1]]):
				voor.set_pixel(clampi(q.x + s[0], 0, 63), clampi(q.y + s[1], 0, 43), Color("#FFFDF6") if s[0] == 0 else Palet.LICHT)
		lijst.append([Art.Plaat.new(voor, -32, -KAP * 2 - 32), 0, 0])
	return samen(lijst)

static func lantaarn_vorm(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var aan: bool = p.get("aan", false) or k > 0
	var wip := 1 if k in [1, 3, 5] else 0
	# een voet in drie treden, met sneeuw ertegenaan
	Vorm.cil(v, 0, 0, 0, 4.6, 2, IJZER[3])
	Vorm.cil(v, 0, 2, 0, 3.4, 3, IJZER[2])
	Vorm.cil(v, 0, 5, 0, 2.3, 2, IJZER[1])
	Vorm.bx(v, -1, 7, -1, 2, KAP - 8, 2, IJZER[2])
	for y in [10, 24]: Vorm.cil(v, -0.5, y, -0.5, 1.7, 1, IJZER[0])
	# het lampenhuis: onder smal, boven breed
	Vorm.cil(v, -0.5, KAP - 2, -0.5, 2.4, 2, IJZER[1])
	for y in range(KAP, KAP + 10):
		var r := 3 + int((y - KAP) / 5.0)
		for x in range(-r - 1, r + 1):
			for z in range(-r - 1, r + 1):
				var rx := x in [-r - 1, r]
				var rz := z in [-r - 1, r]
				if not (rx or rz): continue
				var c: Color = IJZER[2]
				if not (rx and rz) and y > KAP:
					var hart := absi(y - KAP - 4) < 3 and absf((z if rx else x) + 0.5) < 2.0
					c = (Palet.LICHT if not hart else Color("#FFF9E4")) if aan else (Palet.BLAUW[1] if (y + (z if rx else x)) % 6 else Palet.BLAUW[0])
					if aan and (y == KAP + 1 or y == KAP + 9): c = Palet.LICHT_D
				v.append({"x": x, "y": y, "z": z, "k": c})
	# de kap, met een dot sneeuw als muts
	var t := KAP + 10 + wip
	for j in 3: Vorm.bx(v, -6 + j, t + j, -6 + j, 12 - j * 2, 1, 12 - j * 2, IJZER[1 if j else 2])
	for x in range(-6, 7):
		for z in range(-6, 7):
			var d := Vector2(x + 0.5, z + 0.5).length() + (Ruis.vlek(x * 1.0, z * 1.0, 3.0, 5) - 0.5) * 2.0
			var h := roundi(sqrt(maxf(0.0, 1.0 - pow(d / 6.0, 2.0))) * 4.0)
			for y in h: v.append({"x": x, "y": t + (1 if maxi(absi(x), absi(z)) > 4 else 3) + y, "z": z, "k": S[0] if y == h - 1 else S[2]})
	Vorm.bx(v, -1, t + 7, -1, 1, 3, 1, IJZER[1])
	Vorm.cil(v, -1, t + 9, -1, 1.0, 1, Palet.GEEL[3])
	return v

## Het bordje aan de paal: twee regels en een vlammetje.
static func lampbord(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, -6, 1, 9, 12, HOUT[2])
	Vorm.verf(v, 0, 0, 0, 0, -6, 6, HOUT[4])
	Vorm.verf(v, 0, 0, 8, 8, -6, 6, HOUT[0])
	Vorm.bx(v, 1, 1, -5, 1, 7, 10, Palet.PLEISTER[0])
	for z in range(-4, 1): Vorm.verf(v, 1, 1, 5, 5, z, z, HOUT[5])
	for z in range(-3, 4): Vorm.verf(v, 1, 1, 3, 3, z, z, HOUT[5])
	for q in [[5, 3], [6, 3], [5, 2]]: Vorm.verf(v, 1, 1, q[0], q[0], q[1], q[1], Palet.VUUR)
	for z in range(-6, 6): Vorm.bx(v, 0, 9, z, 2, 2 if absi(z) < 4 else 1, 1, S[0])
	return v

# ------------------------------------------------------------------ boom, steen, riet

static func _tak(v: Array, a: Vector3, richt: Vector3, lang: float, diep: int, zaad: int) -> void:
	var b := a + richt * lang
	Vorm.tak(v, a, b, [0.0, 0.0, 0.0, 0.5, 1.2][diep], HOUT[4] if diep > 2 else HOUT[3])
	if diep == 0: return
	for i in 2:
		var r := Ruis.punt(zaad, i, 7)
		var kant := 1.0 if (i + diep) % 2 else -1.0
		# de takken gaan opzij op het scherm (x en z tegengesteld), dan staat hij open en zie je er de lucht doorheen
		var nieuw := (richt + Vector3(kant * (0.62 + 0.5 * r), 0.10 + 0.2 * r, -kant * (0.62 + 0.4 * r)) + Vector3(1, 0, 1) * (r - 0.5) * 0.5).normalized()
		_tak(v, a.lerp(b, 0.62 + 0.38 * i), nieuw, lang * (0.66 + 0.16 * r), diep - 1, zaad * 3 + i + 1)

## Een kale boom; boven op elke tak ligt rijp.
static func boom(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.8, 3, HOUT[4], 2.0)
	_tak(v, Vector3(0, 2, 0), Vector3(-0.08, 1, 0.06).normalized(), 15.0, 4, p.get("zaad", 3))
	var hoogst := {}
	for q in v:
		var c := Vector2i(q["x"], q["z"])
		var h: Dictionary = hoogst.get(c, {})
		h[int(q["y"])] = true
		hoogst[c] = h
	for q in v:
		if q["y"] > 13 and not hoogst[Vector2i(q["x"], q["z"])].has(int(q["y"]) + 1): q["k"] = S[0] if Ruis.punt(q["x"], q["z"], 4) < 0.7 else S[2]
	return v

static func steen(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 0, 0, 6.4, 6.0, 5.4, Palet.STEEN[3], {"e": 2.5, "ymin": 0})
	Vorm.spikkel(v, 0, [Palet.STEEN[2], Palet.STEEN[4]], 0.35, 6)
	Vorm.ell(v, 0.4, 5.0, 0, 5.4, 3.4, 4.8, S[0], {"e": 2.3, "ymin": 4})
	for q in v: if q["y"] == 4 and q["k"] == S[0]: q["k"] = S[3]
	return v

## Riet met rijp, half in de wind. 4 beeldjes.
static func riet(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(34, 40, false, Image.FORMAT_RGBA8)
	for i in 9:
		var x0 := 4 + i * 3
		var h := 18 + Ruis.heel(i, 2, 5) % 15
		var buig: float = (Ruis.punt(i, 3, 5) - 0.4) * 7.0 + [0.0, 0.7, 1.2, 0.6][(k + i / 3) % 4]
		for y in h:
			var t := float(y) / h
			var x := clampi(roundi(x0 + buig * t * t), 0, 33)
			img.set_pixel(x, 39 - y, Palet.ZAND[3] if i % 3 else Palet.ZAND[4])
			if i % 3 == 0 and y > h - 8:                      # een pluim met rijp
				for d in [-1, 0, 1]: img.set_pixel(clampi(x + d, 0, 33), 39 - y, S[0] if d == 1 or y == h - 1 else Palet.ZAND[2])
			elif y == h - 1 or (y % 7 == i % 7 and y > 6): img.set_pixel(x, 39 - y, S[0])
	return Art.Plaat.new(img, -17, -37)

## Dor gras vooraan, met een duin van sneeuw. breed in pixels.
static func gras(p := {}) -> Art.Plaat:
	var b: int = p.get("breed", 60)
	var img := Image.create_empty(b, 40, false, Image.FORMAT_RGBA8)
	var zaad: int = p.get("zaad", 1)
	for i in b / 5:
		var x0 := 4 + Ruis.heel(i, 1, zaad) % maxi(1, b - 10)
		var h := 9 + Ruis.heel(i, 2, zaad) % 14
		var buig := (Ruis.punt(i, 3, zaad) - 0.5) * 9.0
		for y in h + 12:
			var t := float(y) / (h + 12)
			var x := clampi(roundi(x0 + buig * t * t), 0, b - 1)
			img.set_pixel(x, 39 - y, Palet.ZAND[4] if y < h + 6 else S[1])
	for x in b:
		var h := 12.0 * sin(PI * clampf((x + 0.5) / b, 0.0, 1.0)) + 3.0 * Ruis.vlek(x, 0.0, 9.0, zaad)
		for y in int(h): img.set_pixel(x, 39 - y, S[0] if y > h - 2.5 else (S[2] if y > h - 6.0 else S[3]))
	return Art.Plaat.new(img, -b / 2, -39)

# ------------------------------------------------------------------ het bruggetje (de planken liggen dwars, je loopt langs z)

const LANG := 13                    ## van het midden tot het eind

static func _boog(z: float) -> int: return roundi(2.6 * (1.0 - pow(absf(z) / (LANG + 1.0), 2.0)))

static func brug(_p := {}) -> Array:
	var v: Array = []
	for z in range(-LANG, LANG + 1):
		var y := _boog(z)
		var plank := posmod(z, 4)
		Vorm.bx(v, -6, y, z, 12, 1, 1, HOUT[4] if plank == 3 else [HOUT[2], HOUT[1], HOUT[2]][plank])
		Vorm.bx(v, 6, 0, z, 1, y + 1, 1, HOUT[3])
		# sneeuw langs de kant, in het midden is hij schoongelopen
		var s := 1.5 + 2.4 * Ruis.vlek(z, 2.0, 4.0, 3)
		for x in range(-6, 6): if x < -6 + s or x > 5 - s * 0.6: Vorm.bx(v, x, y + 1, z, 1, 1, 1, S[0])
	return v

## Eén leuning, aan de verste kant. 0 stil, 1 en 2 hij kraakt en buigt door, 3 .. 7: een schaapje van damp springt erover.
static func leuning(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var zak: int = [0, 1, 2, 0, 0, 0, 0, 0][k]
	for z in [-LANG + 1, -4, 4, LANG - 1]:
		Vorm.bx(v, 0, _boog(z), z - 1, 2, 12, 2, HOUT[4])
		Vorm.bx(v, 0, _boog(z) + 12, z - 1, 2, 1, 2, S[0])
	for z in range(-LANG, LANG + 1):
		var y := _boog(z) + 9 - (zak if absi(z) < 5 else (zak + 1) / 2 if absi(z) < 9 else 0)
		Vorm.bx(v, 0, y, z, 2, 2, 1, HOUT[2] if posmod(z, 9) else HOUT[3])
		if Ruis.vlek(z, 1.0, 3.0, 8) > 0.35: Vorm.bx(v, 0, y + 2, z, 2, 1, 1, S[0])
		Vorm.bx(v, 0, y - 5, z, 1, 1, 1, HOUT[3])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if k >= 3:
		var q: Array = [[36, 4], [30, -24], [14, -38], [0, -26], [-6, -12]][k - 3]
		lijst.insert(1 if k < 7 else 0, [schaapje(k in [4, 5, 6]), q[0], q[1]])
	return samen(lijst)

## Een schaapje van damp, het kijkt naar links.
static func schaapje(springt: bool) -> Art.Plaat:
	var kl := {"w": Color("#FFFFFF"), "s": S[3], "S": S[5], "g": Palet.LILA[3], "G": Palet.LILA[4], "k": OOG}
	var lijf: Array = ["......SSS.SSS.....", ".gg.SSwwwSwwwSS...", "ggggwwwwwwwwwwwS..", "gkggwwwwwwwwwwwwS.", "ggggwwwwwswwwwswS.", ".gggwswwwwwswwwwS.", "...Swwwswwwwwwss..", "....SssssssssssS.."]
	return Teken.vel(lijf + (["..GG.......GG.....", ".GG.........GG...."] if springt else [".....GG...GG......", ".....GG...GG......"]), kl)

# ------------------------------------------------------------------ op en in het ijs

## Een eend die slaapt op een poot, zijn kop onder zijn vleugel. 0 en 1 ademen, 2 een oog open, 3 hij wipt, 4 op de andere poot, 5 weer slapen op die poot.
static func eend(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var wakker: bool = k in [2, 3, 4]
	var anders: bool = k in [4, 5]
	var img := Image.create_empty(44, 44, false, Image.FORMAT_RGBA8)
	var wit: Array = [Color("#FFFDF6"), Color("#F1ECEA"), Color("#DDD6DF"), Color("#C2BACB")]
	var y0: float = 25.0 - (3.0 if k == 3 else 0.0)
	var in_: float = 0.8 if k == 1 else 0.0
	# de poot: lang en dun, met een breed vlies
	if k != 3:
		var x := 24 if anders else 19
		for y in range(33, 41): for d in 2: img.set_pixel(x + d, y, Palet.HERFST[2 + d])
		for q in [[-2, 41], [-1, 41], [0, 41], [1, 41], [2, 41], [3, 41], [4, 41], [-1, 40], [2, 40], [3, 40]]: img.set_pixel(x + q[0], q[1], Palet.HERFST[2])
	else: for x in [17, 24]: for q in [[0, 0], [0, 1], [0, 2], [-1, 3], [0, 3], [1, 3], [2, 3]]: img.set_pixel(x + q[0], 31 + q[1], Palet.HERFST[2])
	_ei(img, 20, y0, 15.0 + in_ * 0.5, 9.0 + in_, wit)
	for q in [[5, -6], [4, -7], [4, -6], [6, -5], [5, -5], [3, -8], [6, -6]]: img.set_pixel(q[0], int(y0) + q[1], wit[0 if q[1] < -6 else 1])      # het staartje
	if wakker:
		_ei(img, 31, y0 - 7, 4.6, 7.0, wit)
		_ei(img, 32, y0 - 13, 6.4, 6.0, [Palet.MINT[2], Palet.MINT[3], Palet.MINT[4], Palet.MINT[5]])
		for x in 6: for y in 2: img.set_pixel(37 + x, int(y0) - 12 + y, Palet.GEEL[3 + y])
		for q in [[0, 0], [1, 0], [0, 1], [1, 1], [0, 2], [1, 2]]: img.set_pixel(33 + q[0], int(y0) - 15 + q[1], OOG)
		img.set_pixel(34, int(y0) - 15, Color("#FFFDF6"))
	else:                                              # de kop ligt achterom op zijn rug, de snavel zit onder de vleugel
		_ei(img, 23, y0 - 8 - in_, 7.4, 6.0, [Palet.MINT[2], Palet.MINT[3], Palet.MINT[4], Palet.MINT[5]])
		for q in [[0, 0], [1, 1], [2, 1], [3, 0]]: img.set_pixel(21 + q[0], int(y0 - in_) - 8 + q[1], OOG)      # een dicht oog
		for x in 4: for y in 2: img.set_pixel(14 + x, int(y0 - in_) - 6 + y, Palet.GEEL[3 + y])
	_ei(img, 16, y0 + 0.5 - in_, 9.6, 5.4, [wit[1], wit[1], wit[2], wit[3]])
	for i in 3: for x in 5 - i: img.set_pixel(7 + i * 5 + x, int(y0) + 2 + (i % 2), wit[3])
	# omtrek
	var uit: Image = img.duplicate()
	for y in range(1, 43): for x in range(1, 43): if img.get_pixel(x, y).a == 0.0:
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: if img.get_pixel(x + d.x, y + d.y).a > 0.0: uit.set_pixel(x, y, Color("#6B6484"))
	return Art.Plaat.new(uit, -20, -41)

## Een gevuld ei met licht van rechtsboven; `rij` = vier tinten.
static func _ei(img: Image, mx: float, my: float, rx: float, ry: float, rij: Array) -> void:
	for y in range(floori(my - ry), ceili(my + ry) + 1): for x in range(floori(mx - rx), ceili(mx + rx) + 1):
		var a := Vector2((x - mx) / rx, (y - my) / ry)
		if a.length() > 1.0: continue
		var t := a.y * 0.62 - a.x * 0.34
		img.set_pixel(x, y, rij[0 if t < 0.12 else (1 if t < 0.42 else (2 if t < 0.72 else 3))])

## Een kikker die onder het ijs slaapt, onder een lelieblad; je kijkt van boven door een schone plek. 0 .. 2 de bel uit zijn neus groeit, 3 een oog open, 4 hij kwaakt, 5 hij draait zich om.
static func kikker(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(47, 23, false, Image.FORMAT_RGBA8)
	for y in 23:
		for x in 47:
			var d := Vector2((x - 23) / 22.5, (y - 11) / 10.8).length()
			if d > 1.0: continue
			img.set_pixel(x, y, Color("#E4F4F8") if d > 0.88 else (Palet.WATER[4] if d > 0.74 and y < 11 else Palet.WATER[3]))
	var kl := {"g": Palet.GRAS[2], "G": Palet.GRAS[4], "d": Palet.GRAS[6], "l": Palet.WEI[0], "k": OOG, "b": Palet.LOOF[4], "B": Palet.LOOF[5], "w": Color("#FFFFFF"), "p": Palet.ROZE[2]}
	var kop: Array = {0: ["...dd....dd..", "..dggddddggd.", ".dgkkggggkkgd", ".dgggggggggpd", ".dgllkkkkllgd", "..dllllllldd."],
		3: ["...dd....dd..", "..dkgddddggd.", ".dgkkggggkkgd", ".dgggggggggpd", ".dgllkkkkllgd", "..dllllllldd."],
		4: ["...dd....dd..", "..dkgddddkgd.", ".dgkkggggkkgd", ".dggkkkkkkgpd", ".dglkppppklgd", "..dlkkkkklld."]}.get(k, [])
	if kop.is_empty(): kop = ["...dd....dd..", "..dggddddggd.", ".dgkkggggkkgd", ".dgggggggggpd", ".dgllkkkkllgd", "..dllllllldd."]
	if k == 5:                                          # met zijn rug naar ons toe
		kop = ["...dd....dd..", "..dggddddggd.", ".dggggggggggd", ".dggGggggGggd", ".dgggggggggGd", "..dgGgggGGdd."]
	var hoog := -1 if k in [1, 4] else 0
	var lijst: Array = [[Art.Plaat.new(img, -23, -11), 0, 0], [Teken.vel(kop, kl), -3, 0 + hoog],
		[Teken.vel(["...bbbbbbbbbbb...", ".bbbbbbBbbbbbbbb.", "bbbBBbbBbbbBBbbbb", ".bbbbBBBBBBbbbbb.", "...bbbbbbbbbbb..."], kl), -2, 5]]
	if k in [0, 1, 2]:
		var bel: Array = [[".w.", "w.w", ".w."], [".www.", "w...w", "w.w.w", "w...w", ".www."], ["..www..", ".w...w.", "w..w..w", "w.....w", "w.....w", ".w...w.", "..www.."]][k]
		lijst.append([Teken.vel(bel, {"w": Color("#F6FCFE")}), 8 + k, -1])
	return samen(lijst)

## Een halve noot als bootje, met een blad als zeil, vast in het ijs. 0 stil, 1 en 2 hij wiebelt, 3 een lieveheersbeest met een bontmuts komt kijken, 4 het gaapt.
static func bootje(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var noot: Array = Palet.HERFST
	Vorm.ell(v, 0, 5.0, 0, 9.0, 5.4, 5.4, noot[4], {"e": 2.2})
	v = v.filter(func(q): return q["y"] >= 0 and q["y"] <= 5)
	for q in v:
		var r := Vector2(q["x"] / 7.6, q["z"] / 4.2).length()
		if q["y"] == 5: q["k"] = noot[1] if r > 1.0 else HOUT[5]
		elif Ruis.vlek(q["x"] * 1.0, q["y"] * 2.5 + q["z"], 2.6, 4) > 0.55: q["k"] = noot[3]
	v = v.filter(func(q): return not (q["y"] == 5 and Vector2(q["x"] / 7.0, q["z"] / 3.6).length() < 1.0) or q["y"] < 5)
	for q in [[-8, 0], [-7, 2], [-7, -2], [7, 2], [8, 0], [7, -2]]: Vorm.bx(v, q[0], 6, q[1], 1, 1, 1, S[0])
	var pl := Art.bak(v)
	# een rand ijs om de romp: hij zit echt vast
	var ijs := Image.create_empty(45, 15, false, Image.FORMAT_RGBA8)
	for y in 15:
		for x in 45:
			var d := Vector2((x - 22) / 21.0, (y - 7) / 7.0).length() + 0.10 * sin(x * 0.9)
			if d < 1.0: ijs.set_pixel(x, y, Color("#F6FCFE") if d > 0.82 else Color("#C8E4F1"))
	# een blad als zeil, aan een takje: met nerven en een randje rijp
	var zl := {"d": Color("#8E3F4D"), "r": Palet.ROOD[2], "l": Palet.ROOD[1], "n": Palet.ROOD[0], "h": HOUT[4], "w": Color("#FFFDF6")}
	var zeil := Teken.vel([".........w.........", "........wdw........", ".......wdndw.......", "......wdrnldw......", ".....wdrrnlldw.....", "....wdrrrnllldw....", "...wdrnrrnllnldw...", "...drrrnrnlnllld...", "..wdrrrrnnnllllldw.", "..drnrrrrnlllllnd..", "..drrnrrrnllllnld..", "..drrrnrrnlllnlld..", "...drrrnrnlnllld...", "...ddrrrnnnllldd...", ".....ddrrnlldd.....", ".......ddndd.......", ".........h.........", ".........h.........", ".........h.........", ".........h.........", ".........h........."], zl)
	var w: int = [0, 1, -1, 0, 0][k]
	var lijst: Array = [[Art.Plaat.new(ijs, -22, -7), 0, 0], [pl, w, 0], [zeil, w * 2 + 8, -5]]
	if k >= 3:                                         # een lieveheersbeest met een bontmuts, tot zijn armen in de noot
		var bl := {"d": Color("#48446A"), "r": Palet.ROOD[2], "R": Palet.ROOD[3], "l": Palet.ROOD[1], "z": IJZER[3], "o": Color("#FFFDF6"), "b": Palet.BLAUW[2], "B": Palet.BLAUW[1], "f": Bontmuts.BONT[1], "F": Bontmuts.BONT[2], "p": Palet.ROZE[2]}
		var muts: Array = ["....bbbbb.....", "..bBBbbbbbb...", ".bBBbbbbbbbb..", ".ffFfffFfffF..", "fFfffFfffFfff."]
		var kop: Array = [".dzzzzzzzzzd..", ".zzoozzzoozz..", ".zzozzzzozzz..", ".zzzzzzzzzzz..", "..zzzppzzzz..."] if k == 3 else [".dzzzzzzzzzd..", ".zoozzzzzooz..", ".zzzzpppzzzz..", ".zzzzpppzzzz..", "..zzzpppzzz..."]
		for j in 5: kop[j] = ("fF" + kop[j].substr(2, 9) + "fF." if j < 4 else ".b" + kop[j].substr(2, 9) + "b..")      # de oorflappen, met een kwastje
		lijst.append([Teken.vel(muts + kop + [".drlrrRrrrrd..", "drlzrrRrrzrrd.", "drrrrrRrrrrrd.", "drrzrrRrrzrrd."], bl), -8, -7])
	return samen(lijst)

# ------------------------------------------------------------------ licht en lucht

## Vlokjes die in het licht van de lamp langzaam naar beneden dwarrelen. 8 beeldjes; voetpunt = de lamp.
static func dans(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(72, 74, false, Image.FORMAT_RGBA8)
	for i in 7:
		var t := fposmod(i / 7.0 + k / 8.0 + Ruis.punt(i, 4, 2) * 0.4, 1.0)
		var x := 36 + roundi((Ruis.punt(i, 1, 2) - 0.5) * (22.0 + 44.0 * t) + sin(t * TAU + i) * 2.5)
		var y := int(t * 72.0)
		if t < 0.06 or t > 0.94: continue
		img.set_pixel(clampi(x, 1, 70), clampi(y, 0, 73), Color("#FFFDF6"))
		if i % 2 == 0: for d in [-1, 1]: img.set_pixel(clampi(x + d, 0, 71), clampi(y, 0, 73), Color("#FFF6CC"))
	return Art.Plaat.new(img, -36, 0)

## Een schittering in de sneeuw. 4 beeldjes.
static func fonkel(p := {}) -> Art.Plaat:
	return Teken.vel([[".....", ".....", ".....", ".....", "....."], [".....", ".....", "..w..", ".....", "....."], ["..w..", "..w..", "wwwww", "..w..", "..w.."], [".....", "..w..", ".www.", "..w..", "....."]][int(p.get("beeld", 0)) % 4], {"w": Color("#FFFFFF")}, -2, -2)

## Een ster die knippert. 4 beeldjes.
static func ster(p := {}) -> Art.Plaat:
	return Teken.vel([["...", ".y.", "..."], [".y.", "yly", ".y."], ["...", ".l.", "..."], ["...", ".y.", "..."]][int(p.get("beeld", 0)) % 4], {"y": Palet.LICHT_D, "l": Palet.LICHT}, -1, -1)

# ------------------------------------------------------------------ ver weg

## De berg met de scheve spleet, met de hand in pixels. Voetpunt: het midden van de drempel.
const TOP := [[-60, 60], [-44, 84], [-36, 92], [-24, 112], [-14, 124], [-8, 121], [0, 108], [8, 101], [14, 104], [22, 92], [34, 72], [46, 58], [54, 40], [64, 26], [76, 8], [86, 0]]
## de spleet: [hoogte, midden, half]
const SPLEET := [[0, 0.0, 10.0], [8, -1.0, 10.5], [16, 1.0, 9.0], [24, 4.5, 7.5], [32, 6.5, 6.0], [40, 10.0, 4.2], [47, 12.5, 2.2], [52, 15.0, 0.0]]

static func _tussen(rij: Array, x: float, wat := 1) -> float:
	if x <= rij[0][0]: return rij[0][wat]
	for i in rij.size() - 1:
		if x < rij[i + 1][0]: return lerpf(rij[i][wat], rij[i + 1][wat], (x - rij[i][0]) / float(rij[i + 1][0] - rij[i][0]))
	return rij[-1][wat]

static func berg(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("nacht", false)
	var sneeuw: Array = [S[0], S[1], S[3], S[4], S[5]]
	var rots: Array = [Color("#B9B2D0"), Color("#9C94BC"), Color("#8079A6"), Color("#676192")]
	if nacht:
		sneeuw = [Color("#C9D0EC"), Color("#AEB6DB"), Color("#8E96C4"), Color("#7A82B2"), Color("#6A72A3")]
		rots = [Color("#6E6A9C"), Color("#5D598B"), Color("#4E4A7A"), Color("#413D6B")]
	var img := Image.create_empty(148, 128, false, Image.FORMAT_RGBA8)
	for px in 148:
		var x := px - 61
		var ruw := (Ruis.wolk(px, 3.0, 11.0, 5) - 0.5) * 7.0
		var top := _tussen(TOP, x) + ruw * clampf(_tussen(TOP, x) / 30.0, 0.0, 1.0)
		for y in range(-3, int(top) + 1):
			if y < -2 and px % 3: continue
			# de graat loopt van de top schuin naar beneden: rechts ervan valt het maanlicht
			var graat := -12.0 + (120 - y) * 0.26 + 9.0 * sin(y * 0.11) + (Ruis.vlek(y, 2.0, 9.0, 8) - 0.5) * 6.0
			var licht := x > graat
			var rib := Ruis.wolk(x * 1.5 + y * (0.9 if licht else -0.9), y * 0.5, 15.0, 9)
			var c: Color = sneeuw[(0 if rib > 0.44 else 1) if licht else (2 if rib > 0.50 else 3)]
			if top - y < 2.0: c = sneeuw[0 if licht else 1]
			# rots komt eronderuit, vooral om de spleet
			var m := _tussen(SPLEET, y, 1)
			var af := absf(x - m) - (_tussen(SPLEET, y, 2) if y < 52 else 0.0)
			var bij := maxf(af, (y - 50.0) * 0.9)
			var kaal := bij < 9.0 + (Ruis.wolk(x * 1.0, y * 1.0, 8.0, 12) - 0.5) * 13.0
			if kaal or (rib < 0.27 and top - y > 7.0 and y > 8): c = rots[(0 if rib > 0.5 else 1) if x > m else (2 if rib > 0.42 else 3)]
			if kaal and Ruis.punt(x >> 2, y >> 1, 6) > 0.84: c = c.lightened(0.14)
			if af <= 0.0 and y < 52:
				# het donker erachter, met blauw licht dat van beneden komt en twee kristalletjes
				var t := y / 52.0
				c = Color("#3B4580").lerp(Color("#2C3568"), clampf(t * 1.6, 0.0, 1.0))
				var diep := absf(x - m + 1.0) / maxf(1.0, _tussen(SPLEET, y, 2))
				if diep < 0.62 - t * 0.3: c = Color("#5E8FC8")
				if diep < 0.40 - t * 0.3: c = Color("#8CC6EE")
				if af > -2.0 and x > m: c = rots[0].lerp(Color("#A4DAE8"), 0.5)         # het licht raakt de rechterwand
				elif af > -1.2: c = rots[3]
				if y < 3: c = sneeuw[0]                          # een drempel van sneeuw
			if y < 3.0 + 6.0 * Ruis.vlek(x, 4.0, 13.0, 15) and af > 1.0: c = sneeuw[1] if licht else sneeuw[2]
			img.set_pixel(px, 124 - y, c)
	return Art.Plaat.new(img, -61, -124)

## Een toren of muur van ver, met de hand in pixels: links in de schaduw, rechts in het licht. `kant`: tot waar de schaduw loopt (0 .. 1). `tand`: kantelen.
static func _toren(img: Image, x0: int, voet: int, b: int, h: int, rij: Array, kant := 0.45, tand := true, smal := 0.0) -> void:
	for y in h:
		var in_ := roundi(smal * y / h)
		for x in range(in_, b - in_):
			var c: Color = rij[1] if x < b * kant else rij[0]
			if Ruis.punt((x + y / 3 * 2) >> 2, y / 3, x0) > 0.80: c = rij[2] if x < b * kant else rij[1]
			img.set_pixel(x0 + x, voet - y, c)
	if tand:
		for x in b: if x % 4 < 2:
			img.set_pixel(x0 + x, voet - h, rij[0])
			img.set_pixel(x0 + x, voet - h - 1, rij[3])
	else: for x in range(roundi(smal), b - roundi(smal)): img.set_pixel(x0 + x, voet - h, rij[3])

static func _raam(img: Image, x: int, y: int, nacht: bool, hoog := 3) -> void:
	for j in hoog:
		img.set_pixel(x, y - j, Palet.LICHT_D if nacht else Color("#7C75A2"))
		img.set_pixel(x + 1, y - j, Palet.LICHT if nacht else Color("#8C86B0"))

## Een heuvel van sneeuw onder een gebouw, die onderaan in het veld overgaat.
static func _bult(img: Image, midden: float, voet: int, half: float, hoog: float, nacht: bool, zaad: int) -> void:
	var rij: Array = [Color("#BAC2E2"), Color("#9AA2CC"), Color("#838BBA")] if nacht else [S[0], S[2], S[3]]
	for x in range(maxi(0, floori(midden - half)), mini(img.get_width(), ceili(midden + half))):
		var t := (x - midden) / half
		var top := hoog * pow(cos(t * PI * 0.5), 1.3) + (Ruis.vlek(x, 1.0, 7.0, zaad) - 0.5) * 3.0
		for y in range(0, int(top) + 1):
			var af := top - y
			var licht := t > -0.25 + (Ruis.vlek(x, y, 9.0, zaad + 1) - 0.5) * 0.7
			img.set_pixel(x, voet - y, rij[0] if af < 1.6 else ((rij[1] if licht else rij[2]) if y > 3 + int(3.0 * Ruis.vlek(x, 3.0, 8.0, zaad)) else rij[1]))

## Het oude kasteel op zijn heuvel; erboven, op de rots, de koepel van de sterrenwacht met een streep licht.
static func kasteel(p := {}) -> Art.Plaat:
	var n: bool = p.get("nacht", false)
	var img := Image.create_empty(86, 96, false, Image.FORMAT_RGBA8)
	var st: Array = [Color("#9C96C2"), Color("#7A74A8"), Color("#6A6498"), Color("#CBD2EC")] if n else [Color("#EFE6EA"), Color("#CFC5DA"), Color("#BDB2CE"), S[0]]
	var rots: Array = [Color("#7A74A8"), Color("#625C90"), Color("#524D80"), Color("#CBD2EC")] if n else [Color("#CFC5DA"), Color("#B0A6C6"), Color("#9D93B8"), S[0]]
	# de rots met de sterrenwacht erop
	for y in range(0, 52):
		var b := 11.0 + (52 - y) * 0.20 + (Ruis.wolk(3.0, y * 1.0, 6.0, 4) - 0.5) * 5.0
		var b2 := 10.0 + (52 - y) * 0.24 + (Ruis.wolk(9.0, y * 1.0, 6.0, 5) - 0.5) * 5.0
		for x in range(int(30 - b), int(30 + b2)):
			var r := Ruis.wolk(x * 1.6, y * 0.7, 9.0, 7)
			var c: Color = rots[1] if x > 28 + (r - 0.5) * 16.0 else rots[2]
			if r > 0.62 and x > 26: c = rots[0]
			if (y > 47 + 4.0 * Ruis.vlek(x, 0.0, 5.0, 3)) or r < 0.22: c = rots[3] if x > 24 else (Color("#A3AAD2") if n else S[2])
			img.set_pixel(x, 90 - y, c)
	_toren(img, 19, 40, 24, 9, st, 0.42, false)
	for y in range(0, 14):                                    # de koepel
		var w := 13.0 * sqrt(1.0 - pow(y / 14.0, 2.0))
		for x in range(ceili(-w), floori(w) + 1):
			var g := absf(x - 3.0 + y * 0.10) - 0.6
			var t := (x + y * 0.6) / 13.0
			var c: Color = st[3] if t > 0.10 else (st[0] if t > -0.55 else st[1])
			if g < 1.6 and y > 0: c = Palet.LICHT_D if n else Palet.GEEL[3]
			if g < 0.6 and y > 1: c = Palet.LICHT if n else Palet.GEEL[2]
			if y == 0: c = st[1]
			img.set_pixel(31 + x, 30 - y, c)
	for i in 7: img.set_pixel(35 + i, 20 - i, IJZER[1] if i < 5 else Palet.GEEL[3]); img.set_pixel(36 + i, 20 - i, IJZER[2])      # het puntje van de kijker
	_bult(img, 46.0, 93, 40.0, 26.0, n, 5)
	# het kasteel: een hoge toren die afgebrokkeld is, twee lage en een muur ertussen
	_toren(img, 58, 73, 13, 33, st)
	for q in [[58, 40], [59, 40], [58, 41], [60, 39], [62, 39]]: img.set_pixel(q[0], q[1], Color(0, 0, 0, 0))
	_toren(img, 38, 78, 34, 12, st, 0.0)
	_toren(img, 31, 80, 11, 21, st)
	_toren(img, 69, 79, 9, 16, st)
	for y in 9:                                               # de poort
		for x in range(-3, 4): if y < 6 or absi(x) < 9 - y: img.set_pixel(51 + x, 78 - y, Color("#4E4A7A") if n else Color("#8C86B0"))
	_raam(img, 65, 54, n, 4)
	_raam(img, 37, 70, n)
	_raam(img, 74, 72, n)
	for i in 9: img.set_pixel(64, 38 - i, IJZER[2])            # de vlag
	for y in 5: for x in range(0, 8 - absi(y - 2)): img.set_pixel(65 + x, 30 + y + (x / 4), Palet.ROOD[1] if y < 3 else Palet.ROOD[2])
	return Art.Plaat.new(img, -46, -93)

## De molen met zijn bontmuts, van ver; zijn wieken hangen slap.
static func molen(p := {}) -> Art.Plaat:
	var n: bool = p.get("nacht", false)
	var img := Image.create_empty(70, 84, false, Image.FORMAT_RGBA8)
	var steen_: Array = [Color("#A98BB0"), Color("#86709C"), Color("#78648F"), Color("#CBD2EC")] if n else [Palet.BAKSTEEN[0], Palet.BAKSTEEN[1], Palet.BAKSTEEN[2], S[0]]
	var riet_: Array = [Color("#C3B2BE"), Color("#9A8CAC"), Color("#8A7DA0"), Color("#CBD2EC")] if n else [HOUT[0], HOUT[1], HOUT[2], S[0]]
	_bult(img, 34.0, 81, 32.0, 14.0, n, 9)
	_toren(img, 23, 74, 24, 17, steen_, 0.42, false, 1.0)
	for x in range(19, 51):                                    # de omloop, met sneeuw
		img.set_pixel(x, 57, HOUT[4] if not n else Color("#6E6090"))
		img.set_pixel(x, 56, HOUT[3] if not n else Color("#86709C"))
		img.set_pixel(x, 55, steen_[3])
		if x % 5 == 4: for j in 4: img.set_pixel(x, 54 - j, HOUT[3] if not n else Color("#86709C"))
		img.set_pixel(x, 51, steen_[3])
	_toren(img, 26, 55, 18, 23, riet_, 0.42, false, 2.6)
	_raam(img, 38, 48, n, 4)
	_raam(img, 30, 48, n, 4)
	for y in 9: for x in 5: img.set_pixel(36 + x, 74 - y, Palet.MINT[4] if x in [0, 4] or y == 8 else Palet.MINT[3])
	# wieken: een kruis dat stilstaat, de uiteinden zakken een beetje door
	for a: float in [0.74, PI - 0.74, -0.74, PI + 0.74]:
		var u := Vector2(cos(a), sin(a))
		var m := Vector2(-u.y, u.x) * (1.0 if u.x > 0.0 else -1.0)
		for i in range(2, 24):
			var q := Vector2(35, 46) + u * i + Vector2(0, i * i * 0.010)
			if i > 6: for w in range(1, 6): _zet(img, q + m * w, (HOUT[4] if w == 5 or i % 5 == 1 or i == 23 else Palet.WITHOUT[0]))
			_zet(img, q, HOUT[5])
	for y in range(-2, 3): for x in range(-2, 3): if absi(x) + absi(y) < 4: _zet(img, Vector2(35 + x, 46 + y), HOUT[4] if x + y < 1 else HOUT[2])
	if n: _bontmuts(img, Vector2(35, 33), 1.0)
	else:                                              # overdag is hij wakker: zijn eigen kap, en de muts hangt aan een wiek te drogen
		for y in 9: for x in range(-roundi(10.0 * sqrt(1.0 - y * y / 90.0)), roundi(10.0 * sqrt(1.0 - y * y / 90.0)) + 1): _zet(img, Vector2(35 + x, 32 - y), S[0] if y > 5 else Palet.DAKPAN[1 if x > -3 else 2])
		_bontmuts(img, Vector2(53, 44), 0.6)
	return Art.Plaat.new(img, -34, -81)

## Nachtblauw met gele sterretjes, een klep van bont en twee oorflappen: dezelfde bontmuts als op plekken/molen_deken. q = het midden van de onderkant, m = de maat.
static func _bontmuts(img: Image, q: Vector2, m: float) -> void:
	var nb: Array = Palet.LUCHT["nacht"]
	var groot := m > 0.8
	for y in range(2, roundi(19 * m) + 1):
		var half := 11.0 * m * sqrt(maxf(0.0, 1.0 - pow((y - 3.0 * m) / (16.6 * m), 2.0))) if y > 3.0 * m else 11.0 * m
		for x in range(roundi(q.x - half), roundi(q.x + half) + 1): _zet(img, Vector2(x, q.y - y), nb[4] if x > q.x - half * 0.3 else nb[3])
	for p: Array in ([[4, 10], [-4, 12], [1, 16], [-8, 8]] if groot else [[2, 5], [-2, 7]]):      # de sterretjes: een kruisje, of klein een stip
		for d: Vector2 in ([Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)] if groot else [Vector2.ZERO]):
			_zet(img, q + Vector2(p[0], -p[1]) + d, Palet.GEEL[1] if d == Vector2.ZERO else Palet.GEEL[2])
	var fb := roundi(5.0 * m)
	for s in [-1, 1]:                                          # de flappen, met een kwastje
		var x0 := roundi(q.x + s * 12.0 * m)
		for y in range(-roundi(3 * m), roundi(14 * m) + 1):
			var h := fb / 2 - (1 if y == roundi(14 * m) and groot else 0)
			for x in range(-h, h + 1): _zet(img, Vector2(x0 + x, q.y + y), Bontmuts.BONT[3] if absi(x) == h and groot or y == roundi(14 * m) else Bontmuts.BONT[1 if x > -1 else 2])
		for y in roundi(5 * m): for x in (3 if groot and y > 1 else 1): _zet(img, Vector2(x0 + x - (1 if groot and y > 1 else 0), q.y + roundi(14 * m) + 1 + y), nb[4])
	var b := roundi(11 * m)                                    # de klep
	for x in range(-b, b + 1): for y in range(-1, roundi(6 * m)): if absi(x) < b or y in [0, 1, 2]: _zet(img, Vector2(q.x + x, q.y - y), Bontmuts.BONT[2 if y == -1 or posmod(x + y * 2, 5) == 0 else (0 if y > 3 * m and x > -4 * m else 1)])
	if groot:
		var hoek := PackedVector2Array()
		for i in 10: hoek.append(Vector2.from_angle(-PI / 2 + i * PI / 5) * (5.0 if i % 2 == 0 else 2.5))
		for y in range(-6, 7): for x in range(-6, 7): if Geometry2D.is_point_in_polygon(Vector2(x, y), hoek): _zet(img, q + Vector2(x, y - 4), Palet.GEEL[1 if x - y > -2 else 2])

static func _zet(img: Image, q: Vector2, k: Color) -> void:
	var x := roundi(q.x)
	var y := roundi(q.y)
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

# ------------------------------------------------------------------ de hoop

## Een hoop sneeuw met een kuil waar een kangoeroe in past, zacht getekend. kant 0 = de kuil en de achterste rand, 1 = de voorste rand. leeg: twee lange voeten in de kuil.
## damp: 0 .. 2, er komt warmte af. laag: hij is ingezakt.
static func hoop(p := {}) -> Art.Plaat:
	var voor: bool = p.get("kant", 0) == 1
	var zak: float = 4.0 if p.get("laag", false) else 0.0
	var img := Image.create_empty(80, 52, false, Image.FORMAT_RGBA8)
	var vol := {}                                       # de hele hoop, van voor en van achter: alleen daaromheen komt een omtrek
	const MX := 40.0
	const MY := 32.0
	for y in 52:
		for x in 80:
			var a := atan2((y - MY) * 2.0, x - MX)
			var bob := 1.0 + 0.05 * sin(a * 5.0 + 1.0) + 0.04 * sin(a * 3.0)
			var buiten := Vector2(x - MX, (y - MY - 1.0) * 2.05).length() / (37.0 * bob)
			var rug := MY - 14.0 + zak                                 # zo hoog staat de rand op
			var boven := Vector2(x - MX, (y - rug - 6.0) * 2.0).length() / (31.0 * bob)
			var kuil := Vector2(x - MX, (y - rug - 6.5) * 2.1).length() / 23.0
			var in_ := buiten < 1.0 or boven < 1.0 or (absf(x - MX) < 34.0 * bob and y > rug + 6.0 and y < MY)
			if not in_: continue
			vol[Vector2i(x, y)] = true
			var vooraan := kuil >= 1.0 and y > rug + 6.0
			if voor != vooraan: continue
			var c: Color
			if kuil < 1.0: c = S[4] if y < rug + 6.0 - (x - MX) * 0.12 else S[3]
			elif boven < 1.0 or not vooraan: c = S[0] if boven < 0.93 else S[1]
			else:
				var t := (y - rug - 8.0) / 22.0 - (x - MX) / 120.0 + (Ruis.vlek(x, y * 2.0, 9.0, 3) - 0.5) * 0.35
				c = S[0] if t < 0.28 else (S[1] if t < 0.55 else (S[2] if t < 0.86 else S[3]))
			if kuil >= 1.0 and kuil < 1.06: c = S[1]
			img.set_pixel(x, y, c)
	# een zachte omtrek
	var uit: Image = img.duplicate()
	for y in 52: for x in 80:
		if vol.has(Vector2i(x, y)) or voor != (y > MY - 8.0): continue
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: if vol.has(Vector2i(x, y) + d): uit.set_pixel(x, y, S[5])
	if p.get("leeg", false) and not voor:
		for q: Array in [[33, 24], [45, 26]]: for y in range(-2, 3): for x in range(-7, 8): if Vector2(x / 7.0, y / 2.4).length() < 1.0: uit.set_pixel(q[0] + x, q[1] + y, S[5])
	var lijst: Array = [[Art.Plaat.new(uit, -40, -32), 0, 0]]
	if p.has("damp"): for q: Array in [[-24, -20, 3], [2, -26, 1], [26, -19, 5]]: lijst.append([Kuil.damp(int(p.damp) + q[2], 13, q[2]), q[0], q[1]])
	return samen(lijst)
