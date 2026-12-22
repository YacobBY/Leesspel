# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de holle boom. `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const OOG := Color("#4A3F47")
const STRAAL := 53.0            ## binnenkant van de stam, in voxels
const TREDEN := 7
const SLAK_TREE := 5             ## hier zit de slak, van onderen geteld

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["vuurvlieg", "specht", "damp"]

static func tabel() -> Dictionary:
	return {"trap": trap, "rand": rand, "bed": bed, "snurkblad": snurkblad, "lamp": lamp, "vuurvlieg": vuurvlieg, "kast": kast, "slak": slak, "specht": specht,
		"mat": mat, "kruk": kruk, "tafel_stam": tafel_stam, "damp": damp, "stofjes": stofjes, "boombordje": boombordje, "portret": portret,
		"eikelmand": eikelmand}

# ------------------------------------------------------------------ de ronde kamer

## Voxel (x, z) vanaf het midden van de kamer, op `graad` langs de muur (0 = recht achter, min = links) en afstand `r`.
static func rond(graad: float, r := STRAAL) -> Vector2:
	var t := deg_to_rad(graad)
	return Vector2((sin(t) - cos(t)) * r, -(sin(t) + cos(t)) * r) / sqrt(2.0)

## Omgekeerd: [graad, afstand].
static func naar_rond(x: float, z: float) -> Vector2:
	return Vector2(rad_to_deg(atan2(x - z, -(x + z))), Vector2(x, z).length())

static func trede_graad(k: int) -> float: return 10.0 + 7.2 * k
static func trede_hoog(k: int) -> int: return 5 + 7 * k

## De wenteltrap: elfenbankjes die uit de wand groeien, elk een tree hoger. Voetpunt = midden van de kamer.
static func trap(_p := {}) -> Array:
	var v: Array = []
	for k in TREDEN:
		var g := trede_graad(k)
		var y := trede_hoog(k)
		var m := rond(g, STRAAL - 6)
		for x in range(floori(m.x) - 11, ceili(m.x) + 12):
			for z in range(floori(m.y) - 11, ceili(m.y) + 12):
				var q := naar_rond(x, z)
				if q.y > STRAAL + 0.6: continue
				var e := (STRAAL - q.y) / 11.5
				var s := deg_to_rad(q.x - g) * STRAAL / 6.4
				var d := sqrt(maxf(e, 0.0) ** 2 + s * s) + (Ruis.vlek(x, z, 4.0, k) - 0.5) * 0.10
				if d > 1.0: continue
				var c: Color = Palet.PLEISTER[0]
				if d < 0.30: c = Palet.MINT[4]
				elif d < 0.42: c = Palet.MINT[2]
				elif d < 0.62: c = Palet.MINT[3]
				elif d < 0.70: c = Palet.MINT[1]
				elif d < 0.84: c = Palet.MINT[2]
				var dik := 1 + roundi((1.0 - d) * 4.0)
				for j in dik + 1:
					v.append({"x": x, "y": y - j, "z": z, "k": c if j == 0 else (Palet.PLEISTER[1] if j == 1 else Palet.PLEISTER[3])})
	return v

## De rand van de stam vooraan: het zaagvlak met mos erop, en de bast die naar beneden loopt. Hoort in voor.png.
static func rand(_p := {}) -> Array:
	var v: Array = []
	for x in range(-62, 63):
		for z in range(-62, 63):
			var q := naar_rond(x, z)
			if x + z < 18 or absi(x - z) > 72: continue
			var bult := (Ruis.wolk(q.x * 1.2 + 400.0, 0.0, 9.0, 4) - 0.5) * 3.0
			if q.y < STRAAL + 1.5 + bult * 0.4 or q.y > STRAAL + 8.5 + bult: continue
			var af := STRAAL + 8.5 + bult - q.y
			var mos := Ruis.wolk(x + 200.0, z + 200.0, 12.0, 7) > 0.60
			var c: Color = Palet.HOUT[0] if int(af) % 3 else Palet.HOUT[1]
			if af < 1.8: c = Palet.HOUT[4]
			if mos: c = Palet.MOS[2] if Ruis.punt(x, z, 3) > 0.35 else Palet.MOS[1]
			v.append({"x": x, "y": 2 + int(mos), "z": z, "k": c})
			if mos: v.append({"x": x, "y": 2, "z": z, "k": Palet.MOS[3]})
			if af >= 2.4: continue
			var groef := Ruis.vlek(q.x * 2.2 + 300.0, 0.0, 3.0, 9)
			for y in range(-30, 2):
				var b := Ruis.vlek(q.x * 2.2 + 300.0, y * 0.22, 2.4, 11) * 0.6 + groef * 0.4
				var k: Color = Palet.HOUT[5] if b < 0.36 else (Palet.HOUT[4] if b < 0.62 else Palet.HOUT[3])
				if mos and y > -3 - Ruis.heel(x, z, 5) % 5: k = Palet.MOS[3]
				v.append({"x": x, "y": y, "z": z, "k": k})
	return v

# ------------------------------------------------------------------ wie hier woont

## Het bed van bladeren: een nest van takjes en herfstblad, met een groot groen blad als deken.
## 0 slaapt, 1 en 2 de staart steekt eruit en zwaait, 3 de deken over de kop: dan ligt de staart nog verder bloot.
static func bed(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for x in range(-15, 16):
		for z in range(-11, 12):
			var d := Vector2(x / 14.6, z / 10.6).length()
			if d > 1.0 or d < 0.55: continue
			var h := 4 + int(3.0 * (1.0 - absf(d - 0.86) / 0.16)) if absf(d - 0.86) < 0.16 else 5
			for y in h:
				var r := Ruis.punt((x + z * 2 + y * 3) >> 2, y + (x - z) >> 1, 5)
				v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[5] if r < 0.25 else (Palet.HOUT[4] if r < 0.6 else Palet.HOUT[3])})
	# blad dat over de rand steekt
	for i in 13:
		var h := TAU * i / 13.0 + 0.2
		var m := Vector2(cos(h) * 12.0, sin(h) * 8.4)
		var kl: Color = [Palet.HERFST[1], Palet.HERFST[3], Palet.GEEL[2], Palet.HERFST[2], Palet.ROOD[2]][i * 3 % 5]
		for x in range(-3, 4):
			for z in range(-3, 4):
				var langs := x * cos(h) + z * sin(h)
				var dwars := -x * sin(h) + z * cos(h)
				if absf(langs) / 3.2 + absf(dwars) / 2.2 > 1.0: continue
				var y := 7 - maxi(0, roundi(langs * 0.9)) - int(absf(dwars) > 1.2)
				v.append({"x": roundi(m.x) + x, "y": y, "z": roundi(m.y) + z, "k": kl if absf(dwars) > 0.6 else kl.lerp(Palet.HERFST[4], 0.35)})
	# kussen
	Vorm.ell(v, -9.0, 6.0, 0, 4.0, 3.4, 7.4, Palet.WITHOUT[1], {"e": 2.8, "ymin": 2})
	var vacht: Array = Palet.HERFST
	# de kop met een slaapmuts, ogen dicht
	if k != 3:
		var n := v.size()
		Vorm.ell(v, -6.0, 11.0, 0, 4.4, 4.4, 5.0, vacht[3], {"e": 2.6})
		Vorm.ell(v, -2.2, 9.4, 0, 2.0, 1.9, 3.0, Palet.PLEISTER[1], {"e": 2.6})
		Vorm.bx(v, 0, 10, 0, 1, 1, 1, Palet.ROOD[4])
		for z in [-4, -3, 3, 4]: Vorm.oog(v, 11, z, 1, OOG, n)
		for z in [-5, 4]: Vorm.bx(v, -8, 14, z, 2, 3, 2, vacht[4])
		var m := v.size()
		Vorm.ell(v, -7.4, 14.6, 0, 3.6, 3.4, 3.8, Palet.BLAUW[2], {"e": 2.6, "ymin": 14})
		for q in range(m, v.size()):
			if v[q]["y"] == 14: v[q]["k"] = Palet.WITHOUT[0]
		Vorm.tak(v, Vector3(-9, 17, 0), Vector3(-13, 13, 4), 0.9, Palet.BLAUW[2])
		Vorm.ell(v, -13.5, 11.0, 5, 1.7, 1.7, 1.7, Palet.WITHOUT[0], {"e": 2.4})
	# de deken: een blad met een getande rand, een hoofdnerf en zijnerven
	var bol := 0.6 if k == 0 else 1.0
	var van := -2.5 if k != 3 else -12.0
	var tot: float = [13.0, 8.5, 8.5, 5.0][k]
	for x in range(-13, 15):
		for z in range(-11, 12):
			if x < van or x > tot: continue
			var t := (x - van) / (tot - van)
			var breed := 10.0 * sqrt(maxf(0.0, 1.0 - pow(absf(t - 0.42) / 0.64, 2.4))) - 0.9 * float(posmod(x + (absi(z) >> 1), 3) == 0)
			if absf(z) > breed: continue
			var top := 5.0 + (3.6 + bol) * sqrt(maxf(0.0, 1.0 - pow(z / (breed + 0.6), 2.0))) * (0.72 + 0.28 * sin(clampf(t * 1.25, 0.0, 1.0) * PI))
			var c: Color = Palet.LOOF[2] if absf(z) < breed - 1.6 else Palet.LOOF[1]
			if z == 0: c = Palet.LOOF[0]
			elif posmod(x * 2 + absi(z) * 2, 9) < 2: c = Palet.LOOF[3]
			for y in range(maxi(4, roundi(top) - 3), roundi(top) + 1): v.append({"x": x, "y": y, "z": z, "k": c})
	# de staart: een dikke pluim die omkrult
	if k > 0:
		var kant: float = [2.5, -3.5, 0.0][k - 1]
		for i in 17:
			var t := i / 16.0
			var x := 9.0 + 7.5 * sin(t * PI * 0.75) - 1.5 * t
			var r := 1.8 + 1.9 * sin(clampf(t * 1.1, 0.0, 1.0) * PI * 0.85)
			Vorm.ell(v, x, 6.0 + 15.0 * t, kant * t * t, r, r, r, vacht[2] if t < 0.9 else Palet.PLEISTER[1], {"e": 2.1})
	return v

## Een los blaadje dat boven de neus van de slaper op en neer gaat: uit, in, uit, in. 6 beeldjes.
static func snurkblad(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0)) % 6
	var q: Vector2i = [Vector2i(0, 0), Vector2i(1, -4), Vector2i(2, -8), Vector2i(1, -10), Vector2i(-1, -7), Vector2i(-1, -3)][k]
	var blad: Array = [["...EEE..", ".EEyyrE.", "EyyrrrE.", "ErrrrE..", ".EEEE.EE"], ["..EEEE..", ".EyyrrE.", "EyrrrrEE", ".ErrrE..", "..EEE..."], ["EE.EEE..", ".EEyyrE.", ".EyrrrrE", "..ErrrrE", "...EEEE."]][[0, 1, 2, 2, 1, 0][k]]
	return Teken.vel(blad, {"y": Palet.ROOD[0], "r": Palet.ROOD[1], "E": Palet.ROOD[4]}, q.x - 4, q.y - 5)

## Het bordje "voeten vegen" (vlak x = 0): een grote poot en een streepje, met twee spijkers vastgezet.
static func boombordje(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, -6, 1, 13, 13, Palet.HOUT[0])
	for q in v:
		if absi(q["z"]) == 6 or q["y"] == 12 or q["y"] == 0: q["k"] = Palet.HOUT[2]
	for z in [-4, 4]: Vorm.verf(v, 0, 0, 10, 10, z, z, Palet.STEEN[4])
	var rood: Color = Palet.ROOD[3]
	Vorm.verf(v, 0, 0, 5, 6, -1, 1, rood)
	Vorm.verf(v, 0, 0, 4, 5, -2, 2, rood)
	for t: Array in [[-3, 7], [-1, 8], [1, 8], [3, 7]]: Vorm.verf(v, 0, 0, t[1], t[1] + 1, t[0], t[0], rood)
	Vorm.verf(v, 0, 0, 2, 2, -4, 4, Palet.HOUT[4])
	return v

## De mat die niet stil blijft liggen. 0 ligt, 1 en 2 loopt op pootjes, 3 niest.
static func mat(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var y: int = [0, 3, 3, 3][k]
	for x in range(-5, 6):
		for z in range(-9, 10):
			var c: Color = Palet.PLEISTER[0] if (z + 9) % 4 < 2 else Palet.GEEL[2]
			if absi(x) == 5 or absi(z) >= 8: c = Palet.ROOD[2]
			if absi(z) == 9 and x % 2 == 0: c = Palet.ROOD[1]
			var op := roundi(maxf(0.0, x + 1) * 1.1) if k == 3 else 0
			v.append({"x": x, "y": y + op, "z": z, "k": c})
			if k > 0: v.append({"x": x, "y": y + op - 1, "z": z, "k": Palet.GEEL[4]})
	if k == 0: return v
	# eronder zit een dikke kever
	Vorm.ell(v, 1, 1.0, 0, 5.4, 1.0, 5.0, Palet.LILA[4], {"e": 2.6, "ymin": 1})
	Vorm.ell(v, 6.6, 2.2, 0, 2.6, 2.4, 3.8, Palet.LILA[3], {"e": 2.6, "ymin": 1})
	for z in [-2, 2]:
		Vorm.bx(v, 9, 3, z - 1, 1, 2, 2, Palet.WITHOUT[0])
		Vorm.bx(v, 10, 3, z, 1, 1, 1, OOG)
	if k == 3: Vorm.bx(v, 9, 1, -1, 1, 1, 2, Palet.ROOD[3])
	for i in 3:
		var stap := 1 if (i + k) % 2 else -1
		for z in [-7, 7]: Vorm.bx(v, -4 + i * 4 + stap, 0, z, 1, 3, 1, OOG)
	return v

## Slak op de trap. 0 zit bovenaan, 1 in het huisje, 2..6 rolt tree voor tree naar beneden, 7 en 8 over de vloer, 9 duizelig, 10 en 11 klimt terug.
static func slak(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var waar: Array = [SLAK_TREE, SLAK_TREE, 4, 3, 2, 1, 0, -1, -2, -2, 1, 3]
	var v := _slak(0 if k in [0, 9, 10, 11] else 1, k)
	var hier := _tree_plek(waar[k]) - _tree_plek(SLAK_TREE)
	var hop := 3 if k in [3, 5, 7] else 0
	for q in v:
		q["x"] += roundi(hier.x)
		q["y"] += roundi(hier.y) + hop
		q["z"] += roundi(hier.z)
	return v

static func _tree_plek(k: int) -> Vector3:
	if k < 0:
		var q := rond(8.0 + 3.0 * k, STRAAL - 14 + 4.0 * k)
		return Vector3(q.x, 0, q.y)
	var q := rond(trede_graad(k), STRAAL - 6)
	return Vector3(q.x, trede_hoog(k) + 1, q.y)

static func _slak(soort: int, k: int) -> Array:
	var v: Array = []
	var y := 0 if soort == 1 else 1
	# het huisje: een krul in roze en room
	for x in range(-5, 5):
		for h in range(0, 10):
			for z in range(-3, 4):
				var q := Vector2(x + 0.5, h - 4.5)
				if pow(q.length() / 4.9, 2.4) + pow(absf(z) / 3.4, 2.4) > 1.0: continue
				var a := q.angle() + (k * 1.9 if soort == 1 else 0.0)
				var krul := fposmod(q.length() - a / TAU * 2.6, 2.6)
				v.append({"x": x, "y": h + y, "z": z, "k": Palet.ROZE[3] if krul < 1.0 else (Palet.ROZE[1] if absi(z) < 3 else Palet.ROZE[2])})
	if soort == 1: return v
	var c: Color = Palet.WEI[1]
	Vorm.bx(v, -6, 0, -1, 13, 2, 3, c)
	Vorm.ell(v, 6.5, 3.5, 0, 2.2, 3.2, 1.9, c, {"e": 2.6, "ymin": 0})
	for z in [-2, 2]:
		var scheef := 1 if k == 9 and z > 0 else 0
		Vorm.bx(v, 7, 6, z, 1, 3 - scheef, 1, c)
		Vorm.bx(v, 7, 9 - scheef * 2, z, 1, 1, 1, OOG)
	return v

# ------------------------------------------------------------------ meubels

## Tafeltje van een stuk stam, met een mok soep.
static func tafel_stam(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 6.6, 2, Palet.HOUT[4])
	Vorm.cil(v, 0, 0, 0, 5.4, 9, Palet.HOUT[4])
	Vorm.spikkel(v, 0, [Palet.HOUT[3], Palet.HOUT[5]], 0.35, 4)
	Vorm.cil(v, 0, 9, 0, 8.8, 1, Palet.HOUT[4])
	for x in range(-10, 11):
		for z in range(-10, 11):
			var d := Vector2(x, z).length()
			if d <= 8.95: v.append({"x": x, "y": 10, "z": z, "k": Palet.HOUT[3] if d > 8.0 else (Palet.HOUT[1] if int(d) % 3 == 0 else Palet.HOUT[0])})
	# een grote mok soep, en een kommetje van een eikeldop
	Vorm.cil(v, -2, 11, -2, 4.2, 7, Palet.BLAUW[2])
	Vorm.verf(v, -9, 9, 13, 15, -9, 9, Palet.WITHOUT[0])
	Vorm.cil(v, -2, 17, -2, 3.1, 1, Palet.HERFST[3])
	Vorm.bx(v, -2, 17, -4, 1, 1, 1, Palet.HERFST[1])
	Vorm.bx(v, -3, 17, -1, 1, 1, 1, Palet.LOOF[2])
	for q: Array in [[3, 12], [4, 13], [4, 14], [4, 15], [3, 16]]: Vorm.bx(v, q[0], q[1], -3, 1, 1, 2, Palet.BLAUW[3])
	Vorm.cil(v, 3, 11, 5, 1.6, 1, Palet.AARDE[3])
	Vorm.cil(v, 3, 12, 5, 2.2, 1, Palet.AARDE[4])
	Vorm.bx(v, 3, 12, 5, 1, 1, 1, Palet.HERFST[1])
	return v

## Kruk van een vliegenzwam. 0 gewoon, 1 plat, 2 uitgerekt, en dan kijkt hij je aan.
static func kruk(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var steel: int = [7, 3, 11][k]
	var r: float = [7.0, 8.4, 6.0][k]
	var ry: float = [4.6, 3.4, 5.6][k]
	Vorm.cil(v, 0, 0, 0, 3.6 if k != 1 else 4.4, steel, Palet.PLEISTER[0], 2.8 if k != 1 else 3.8)
	Vorm.cil(v, 0, steel, 0, r - 0.8, 1, Palet.PLEISTER[2])
	Vorm.ell(v, 0, steel + 1, 0, r, ry, r, Palet.ROOD[2], {"e": 2.4, "ymin": steel + 1})
	for i in 6:
		var h := TAU * i / 5.0 + 0.4
		var a := r * 0.68 if i < 5 else 0.0
		var y := steel + 1 + ry * sqrt(maxf(0.0, 1.0 - pow(a / r, 2.0)))
		Vorm.verf(v, cos(h) * a - 1.1, cos(h) * a + 1.1, y - 1.7, y + 1.6, sin(h) * a - 1.1, sin(h) * a + 1.1, Palet.WITHOUT[0])
	if k == 2:
		for z in [-2, 1]: Vorm.oog(v, 7, z, 2)
		for z in [-1, 0]: Vorm.oog(v, 5, z, 1, Palet.ROOD[3])
	return v

## Mand vol eikels, met een klein beetje mos op de rand.
static func eikelmand(_p := {}) -> Array:
	var v: Array = []
	for y in 8:
		var r := 5.4 + y * 0.28
		for x in range(-8, 9):
			for z in range(-8, 9):
				var d := Vector2(x, z).length()
				if d > r or (d < r - 1.7 and y > 0): continue
				v.append({"x": x, "y": y, "z": z, "k": Palet.GEEL[4] if ((x - z) / 2 + y) % 2 else Palet.GEEL[3]})
	for q in v:
		if q["y"] == 7: q["k"] = Palet.GEEL[5]
	Vorm.cil(v, 0, 5, 0, 5.4, 2, Palet.AARDE[4])
	for e: Array in [[-3, -4, 3], [-4, 3, 2], [4, -3, 2], [3, 4, 3]]: _eikel(v, e[0], 9, e[1], e[2])
	return v

## Een dikke eikel: gouden noot met een dop erop; `dop` = welke tint.
static func _eikel(v: Array, x: int, y: int, z: int, dop: int) -> void:
	Vorm.cil(v, x, y - 2, z, 2.0, 5, Palet.GEEL[2])
	Vorm.verf(v, x + 1, x + 2, y - 2, y + 2, z - 1, z - 1, Palet.GEEL[1])
	Vorm.cil(v, x, y + 3, z, 2.5, 1, Palet.AARDE[4])
	Vorm.cil(v, x, y + 4, z, 2.2, 1, Palet.AARDE[dop])
	Vorm.cil(v, x, y + 5, z, 1.0, 1, Palet.AARDE[dop - 1])
	Vorm.bx(v, x, y + 6, z, 1, 1, 1, Palet.AARDE[5])

# ------------------------------------------------------------------ getekend: dit hangt recht achterin en kijkt je aan

static func _vak(img: Image, x: int, y: int, b: int, h: int, k: Color) -> void:
	img.fill_rect(Rect2i(x, y, b, h).intersection(Rect2i(Vector2i.ZERO, img.get_size())), k)

static func _druk(img: Image, rijen: Array, x: int, y: int, eigen := {}) -> void:
	var q := Teken.vel(rijen, eigen).img
	img.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(x, y))

## Een omlijning van een pixel buiten het silhouet, in de donkere kleur van de buur: net als bij de voxels.
static func _omlijn(img: Image) -> void:
	var bron: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if bron.get_pixel(x, y).a > 0.0: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := bron.get_pixelv(q)
				if c.a > 0.0:
					img.set_pixel(x, y, Color(c.r * 0.58, c.g * 0.58, c.b * 0.58))
					break

const EIKEL := [["...D...", ".DDDDD.", "DdDdDdD", ".aeaab.", ".aeaab.", "..aab..", "...b..."], ["....D..", ".DDDDD.", "DDdDdDD", ".baabb.", ".baabc.", "..bbc..", "...c..."]]
const KLEUR_EIKEL := {"D": Color("#83604F"), "d": Color("#9F765B"), "e": Color("#FBD673"), "a": Color("#EDB952"), "b": Color("#D0964A"), "c": Color("#A97648")}

static func _eikels(img: Image, x: int, y: int, n: int, stap: int, zaad: int) -> void:
	for i in n: _druk(img, EIKEL[Ruis.heel(i, 1, zaad) % 2], x + i * stap, y - Ruis.heel(i, 2, zaad) % 2, KLEUR_EIKEL)

## De eikelkast, 60 x 82. 0 dicht, 1 op een kier met oogjes, 2 open, 3 en 4 eikels rollen eruit, 5 de hamster zit ertussen.
static func kast(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var hoog := 100
	var img := Image.create_empty(72, hoog, false, Image.FORMAT_RGBA8)
	var o := Vector2i(6, 3)
	var hout: Color = Palet.HOUT[2]
	var licht: Color = Palet.HOUT[1]
	var don: Color = Palet.HOUT[4]
	var gat: Color = Palet.AARDE[5]
	# romp met een ronde kap
	for y in 82:
		var in_ := 0
		if y < 12: in_ = roundi(30.0 - sqrt(maxf(0.0, 1.0 - pow((12.0 - y) / 12.0, 2.0))) * 30.0)
		_vak(img, o.x + in_, o.y + y, 60 - in_ * 2, 1, licht if y > 11 else hout)
	for y in range(3, 14):
		var in_ := roundi(27.0 - sqrt(maxf(0.0, 1.0 - pow((14.0 - y) / 11.0, 2.0))) * 27.0)
		_vak(img, o.x + 3 + in_, o.y + y, 54 - in_ * 2, 1, licht)
	_vak(img, o.x + 56, o.y + 12, 4, 70, hout)
	_vak(img, o.x, o.y + 12, 1, 70, Palet.HOUT[0])
	# twee open planken vol eikels
	for r in 2:
		var y := o.y + 10 + r * 17
		var smal := 5 if r == 0 else 0
		_vak(img, o.x + 4 + smal, y, 51 - smal * 2, 13, gat)
		if r == 0: _vak(img, o.x + 13, y - 2, 33, 2, gat)
		_vak(img, o.x + 4 + smal, y, 51 - smal * 2, 2, gat.lerp(OOG, 0.5))
		if r == 1: _eikels(img, o.x + 9, y + 2, 6, 7, 3)
		_eikels(img, o.x + 5 + smal, y + 6, 5 if r == 0 else 7, 8 if r == 0 else 7, 7 + r)
		_vak(img, o.x + 2, y + 13, 56, 3, hout)
		_vak(img, o.x + 2, y + 13, 56, 1, Palet.HOUT[0])
		_vak(img, o.x + 2, y + 16, 54, 1, don)
	# de deurtjes
	var dy := o.y + 46
	_vak(img, o.x + 4, dy, 52, 32, gat)
	if k in [2, 3, 4, 5]:
		for r in 5: _eikels(img, o.x + 5 + r % 2 * 3, dy + 1 + r * 6, 7 - r % 2, 7, 20 + r)
	# 1 kijkt je aan, 6 kijkt opzij, 7 knippert
	if k in [1, 6]:
		for x in [34, 41]: _vak(img, o.x + x, dy + 11, 4, 4, Palet.WITHOUT[0])
		for x in [35, 42]: _vak(img, o.x + x + (1 if k == 1 else -1), dy + 12, 2, 3, OOG)
	if k == 7:
		for x in [34, 41]: _vak(img, o.x + x, dy + 13, 4, 1, Palet.WITHOUT[3])
	if k == 5: _hamster(img, o.x + 30, dy + 31)
	var kier := k in [1, 6, 7]
	if k == 0 or kier: _deur(img, o.x + 4, dy, 26, false)
	if k == 0: _deur(img, o.x + 30, dy, 26, true)
	elif kier: _deur(img, o.x + 48, dy, 10, true)
	else:
		_deur(img, o.x - 4, dy, 8, false)
		_deur(img, o.x + 56, dy, 8, true)
	_vak(img, o.x, o.y + 78, 60, 4, hout)
	_vak(img, o.x, o.y + 78, 60, 1, Palet.HOUT[0])
	_vak(img, o.x, o.y + 81, 60, 1, don)
	# rollende eikels
	if k in [3, 4, 5]:
		var n: int = [6, 9, 8][k - 3]
		for i in n:
			var q := Vector2i(4 + (i * 23 + Ruis.heel(i, 3, 5) % 5) % 58, dy + 22 + Ruis.heel(i, 4 + (k if k < 5 else 4), 5) % 18)
			if k >= 4: q.y = o.y + 77 + (i % 3) * 5 + Ruis.heel(i, 6, 5) % 2
			_druk(img, EIKEL[i % 2], q.x, q.y, KLEUR_EIKEL)
	_omlijn(img)
	return Art.Plaat.new(img, -36, -o.y - 82)

static func _deur(img: Image, x: int, y: int, b: int, rechts: bool) -> void:
	_vak(img, x, y, b, 32, Palet.HOUT[4])
	_vak(img, x + 1, y + 1, b - 2, 30, Palet.HOUT[1])
	if b < 14:
		_vak(img, x + 1, y + 1, b - 2, 30, Palet.HOUT[2])
		_vak(img, x + 2, y + 3, b - 5, 25, Palet.HOUT[3])
		return
	_vak(img, x + 1, y + 1, b - 2, 1, Palet.HOUT[0])
	_vak(img, x + 4, y + 5, b - 8, 22, Palet.HOUT[2])
	_vak(img, x + 4, y + 26, b - 8, 1, Palet.HOUT[0])
	# een eikel in het hout gesneden
	_druk(img, ["...DD...", "..DDDD..", ".DDDDDD.", ".dddddd.", "..aaaa..", "..aaaa..", "..aaab..", "...ab..."], x + 9, y + 11, {"D": Palet.HOUT[4], "d": Palet.HOUT[5], "a": Palet.HOUT[3], "b": Palet.HOUT[4]})
	var kx := x + 2 if rechts else x + b - 4
	_vak(img, kx, y + 15, 2, 3, Palet.GEEL[2])
	_vak(img, kx, y + 17, 2, 1, Palet.GEEL[4])

## Hamster met wangen vol eikels; (x, y) = middenonder.
static func _hamster(img: Image, x: int, y: int) -> void:
	_druk(img, [
		"......oo..........oo......",
		".....oppo........oppo.....",
		".....oppooooooooooppo.....",
		"......oollllllllllloo.....",
		".....ollllllllllllllo.....",
		"....ollllllllllllllllo....",
		"....olllkkllllllkklllo....",
		"...ollllkkllllllkkllllo...",
		"..olllllllllpplllllllllo..",
		".ollwwwwwwwwkkwwwwwwwwllo.",
		"ollwwwwwwwwkwwkwwwwwwwwllo",
		"olwwwwwwwwwwwwwwwwwwwwwwlo",
		"olwwwwwwwwwttttwwwwwwwwwlo",
		"olWwwwwwwwwttttwwwwwwwwWlo",
		".olWWwwwwwwwwwwwwwwwwWWlo.",
		"..oollWWWwwwwwwwwWWWlloo..",
		"....ooollllllllllllooo....",
		".....olollwwwwwwllolo.....",
		".....olollwwwwwwllolo.....",
		"......oolllllllllloo......"], x - 13, y - 21, {"l": Palet.GEEL[2], "o": Palet.GEEL[4], "w": Palet.WITHOUT[0], "W": Palet.PLEISTER[1], "k": OOG, "p": Palet.ROZE[2], "t": Palet.PLEISTER[1]})

## De lantaarn: een glazen pot met een eikeldop als deksel, aan een touw. aan (true), touw (px).
static func lamp(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", true)
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 5.0, 1, Palet.HOUT[4])
	for y in 12:
		var r := 5.9 if y > 1 and y < 10 else 5.2
		for x in range(-6, 7):
			for z in range(-6, 7):
				var d := Vector2(x, z).length()
				if d > r: continue
				var c: Color = (Palet.LICHT if y > 2 and y < 9 else Palet.LICHT_D) if aan else (Palet.MOERAS[2] if y > 2 and y < 9 else Palet.MOERAS[3])
				if (x == 4 and z in [1, 2] and y in [6, 7, 8]) or (z == 5 and x == -1 and y in [7, 8]): c = Palet.WITHOUT[0]
				v.append({"x": x, "y": y + 1, "z": z, "k": c})
	Vorm.ell(v, 0, 13, 0, 6.4, 3.8, 6.4, Palet.AARDE[3], {"e": 2.4, "ymin": 13})
	for q in v:
		if q["y"] >= 13 and (int(q["x"]) + int(q["y"]) * 2 + 40) % 4 == 0 or q["y"] == 13: q["k"] = Palet.AARDE[4]
	Vorm.bx(v, 0, 17, 0, 1, 2, 1, Palet.AARDE[4])
	var kern := Art.bak(v)
	var touw: int = p.get("touw", 60)
	var img := Image.create_empty(kern.img.get_width(), kern.img.get_height() + touw, false, Image.FORMAT_RGBA8)
	for y in touw + 2:
		img.set_pixel(-kern.dx, y, Palet.HOUT[1] if y % 4 < 2 else Palet.HOUT[2])
		img.set_pixel(-kern.dx - 1, y, Palet.HOUT[4])
	img.blend_rect(kern.img, Rect2i(Vector2i.ZERO, kern.img.get_size()), Vector2i(0, touw))
	return Art.Plaat.new(img, kern.dx, kern.dy - touw)

const VLIEG_UIT := [["ww...ww", ".ww.ww.", "..EEE..", ".kEEly.", ".kEElly", "..EEly."], [".......", "wwwwwww", "..EEE..", ".kEEly.", ".kEElly", "..EEly."]]

## De vuurvlieg. 0..3 zoemt in de pot; 4..9 vliegt een rondje buiten, en dan is de pot donker.
static func vuurvlieg(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	if k < 4:
		var q: Vector2i = [Vector2i(-5, -13), Vector2i(0, -16), Vector2i(-7, -16), Vector2i(-2, -11)][k]
		return Teken.vel(VLIEG_UIT[k % 2], {"w": Palet.WITHOUT[0], "l": Palet.VUUR, "E": Palet.HOUT[5], "y": Palet.VUUR}, q.x, q.y)
	var pot := lamp({"aan": false, "touw": 0})
	var img := Image.create_empty(110, 80, false, Image.FORMAT_RGBA8)
	var o := Vector2i(55, 60)
	img.blend_rect(pot.img, Rect2i(Vector2i.ZERO, pot.img.get_size()), o + Vector2i(pot.dx, pot.dy))
	var baan: Array = [Vector2i(22, -20), Vector2i(38, -34), Vector2i(20, -46), Vector2i(-24, -40), Vector2i(-40, -22), Vector2i(-20, -8)]
	var m: Vector2i = o + baan[k - 4]
	for y in range(-9, 10):
		for x in range(-9, 10):
			var d := Vector2(x, y).length()
			if d < 5.5 or (d < 9.0 and (x + y) % 2 == 0): img.set_pixelv(m + Vector2i(x, y), Palet.LICHT if d < 5.5 else Palet.LICHT_D)
	var vl := Teken.vel(VLIEG_UIT[k % 2], {"w": Palet.WITHOUT[0], "l": Palet.VUUR, "E": Palet.HOUT[5], "y": Palet.GEEL[2]}).img
	img.blend_rect(vl, Rect2i(Vector2i.ZERO, vl.get_size()), m - Vector2i(3, 3))
	return Art.Plaat.new(img, -o.x, -o.y)

## Specht in het kijkgat. 0 alleen een blaadje, 1 kijkt om de hoek, 2 haalt uit, 3 klopt.
static func specht(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var tak := ["....g....", "..g.gg...", ".ggg.gGg.", "..gG.GG..", "g..GG...."]
	if k == 0: return Teken.vel(tak, {"g": Palet.LOOF[2], "G": Palet.LOOF[4]}, -5, -4)
	var kop := [
		".........rrrrr.....",
		".......rrrrrrrrr...",
		"......rrrrRRrrrrr..",
		".....rrrRRrrrrrrrr.",
		"....kkkkkkkRRrrrrr.",
		"...kkkkkkkkkkRRkkkk",
		"...kwwwwwwkkkkkkkkk",
		"..kwwoooowwkkkkkkkk",
		"S.kwwokkowwwkkkkkkK",
		"SSSwwokkowwwwkkkkkK",
		"sSSSwoooowwwwkkkkkK",
		".sSSwwwwwwwwwkkkkKK",
		"...kkwwwwwwwkkkkkKK",
		"....kkkwwwwkkkkkKKK",
		".....kkkkwwwkkkkKKK",
		"......kkrrwwwkkkKKK",
		"......krrrrwwkkkKKK",
		".....krrrrrrwkkkKKK"]
	var x: int = [0, 0, 4, -6][k]
	var y: int = [0, 0, -1, 2][k]
	return Teken.vel(kop, {"k": Palet.GROT[5], "K": Palet.GROT[4], "w": Palet.WITHOUT[0], "r": Palet.ROOD[2], "R": Palet.ROOD[3], "o": Palet.GEEL[1], "s": Palet.STEEN[2], "S": Palet.STEEN[4]}, -9 + x, -17 + y)

## Damp van de soep, 4 beeldjes: twee sliertjes die omhoog kringelen.
static func damp(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(16, 22, false, Image.FORMAT_RGBA8)
	for s in 2:
		for y in 22:
			var t := y / 21.0                          # 0 = boven, daar wordt de sliert dun
			if posmod(y + k * 3 + s * 6, 12) > 5 + int(t * 6.0): continue
			var x := 4 + s * 7 + roundi(1.6 * sin((y + k * 3) * PI / 6.0 + s * 2.0))
			img.set_pixel(x, y, Palet.WITHOUT[0])
			if t > 0.2: img.set_pixel(x + 1, y, Palet.WITHOUT[1])
	return Art.Plaat.new(img, -8, -21)

## Stofjes die in het zonlicht dansen, 4 beeldjes van 70 x 90.
static func stofjes(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(70, 90, false, Image.FORMAT_RGBA8)
	for i in 11:
		var x := 4 + Ruis.heel(i, 1, 6) % 60
		var y := 4 + Ruis.heel(i, 2, 6) % 78
		var q := Vector2i(x + [0, 1, 2, 1][(k + i) % 4], posmod(y - k * 1, 88))
		if (k + i) % 4 == 3: continue
		img.set_pixelv(q, Palet.WITHOUT[0] if i % 3 else Palet.LICHT)
		if i % 4 == 0: img.set_pixelv(q + Vector2i(1, 0), Palet.LICHT)
	return Art.Plaat.new(img, 0, 0)

## Het portret van de bewoner, in een ovale lijst. beeld: 0 rust, 1 knippert, 2 en 3 knaagt aan zijn eikel, 4 de eikel is op.
static func portret(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(30, 36, false, Image.FORMAT_RGBA8)
	for y in 36:
		for x in 30:
			var d := Vector2((x - 14.5) / 13.5, (y - 17.5) / 16.5).length()
			if d > 1.0: continue
			img.set_pixel(x, y, (Palet.GEEL[2] if x + (35 - y) > 32 else Palet.GEEL[3]) if d > 0.82 else (Palet.GEEL[5] if d > 0.76 else Palet.MINT[1]))
	var tekening := [
		"...........hh...",
		"..o...o..hHHHh..",
		"..Oo.oO.hHHhHHh.",
		"..oooooohHh.hHh.",
		".ooooooohHh.hHh.",
		".okoookoohHhHHh.",
		".owwowwoohHHHh..",
		"..wwkwwo.hHHHh..",
		"..wwwwo..HHHh...",
		"...ooooohHHh....",
		"..oowwoohHHh....",
		".oowwwwoHHh.....",
		".oDDwwwooHh.....",
		"..ddwwwoo.......",
		"..ddwwwoo......."]
	if k == 1:
		tekening[5] = ".oooooooohHhHHh."
		tekening[6] = ".okkwwkkohHHHh.."
	if k in [2, 3]:                                          # de eikel gaat naar zijn mond
		tekening[8] = "..wDDwo..HHHh..." if k == 2 else "..wddwo..HHHh..."
		tekening[9] = "...ddooohHHh...." if k == 2 else "...oooooohHHh..."
	if k >= 2:
		tekening[12] = ".owwwwwooHh....."
		tekening[13] = "..owwwwoo......."
		tekening[14] = "..owwwwoo......."
	if k == 4:                                               # bolle wangen
		tekening[7] = ".wwwkwwwohHHHh.."
		tekening[8] = ".wwwwwwwoHHHh..."
	_druk(img, tekening, 7, 13, {"o": Palet.HERFST[3], "O": Palet.HERFST[4], "h": Palet.HERFST[2], "H": Palet.HERFST[3], "w": Palet.PLEISTER[0], "k": OOG, "D": Palet.AARDE[4], "d": Palet.GEEL[2]})
	_omlijn(img)
	return Art.Plaat.new(img, -15, -18)
