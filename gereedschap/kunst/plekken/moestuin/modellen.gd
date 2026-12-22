# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de moestuin van Knol. `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Helm := preload("res://kern/mol_helm.gd")
const Bomen := preload("res://voorwerpen/bomen.gd")

const OOG := Color("#4A3F47")
const DONKER := Color("#5E3F48")
const STRO: Array = Palet.GEEL
const JUTE: Array = Palet.ZAND
const MOL := [Color("#A08BA6"), Color("#86718F"), Color("#6C5A78"), Color("#574963")]
const RUPS := [Color("#DCEB9A"), Color("#BFDB7E"), Color("#9CC56C"), Color("#7BA963")]
const BONT := [Color("#D9B391"), Color("#BC9072"), Color("#94705E")]

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["vliegers", "molentje", "bij"]

static func tabel() -> Dictionary:
	return {"pompoen": pompoen, "lampje": lampje, "kas": kas, "stroman": stroman, "bonentent": bonentent, "regenton": regenton,
		"druppel": druppel, "wortelbed": wortelbed, "slabed": slabed, "molshoop": molshoop, "vliegers": vliegers,
		"molentje": molentje, "koolwit": koolwit, "bij": bij, "pruimenboom": pruimenboom}

# ------------------------------------------------------------------ de pruimenboom

## 0 rust, 1 een meesje kijkt uit de blaadjes met een pruim in zijn snavel, 2 oeps: hij valt, 3 de pruim ligt in het gras.
static func pruimenboom(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = Bomen.appelboom({"zaad": 3, "maat": 0.95, "vrucht": Palet.LILA[4]})
	if k == 0: return v
	var y := 27
	var n := v.size()
	Vorm.ell(v, 11, y, 9, 3.6, 3.6, 3.4, Palet.BLAUW[2], {"e": 2.4})
	Vorm.verf(v, 12, 16, y - 4, y - 1, 5, 13, Palet.GEEL[1])
	Vorm.verf(v, 12, 16, y, y + 1, 5, 13, Palet.WITHOUT[0])
	for z in [7, 11]: Vorm.oog(v, y, z, 2 if k == 3 else 1, OOG, n)
	Vorm.bx(v, 15, y - 1, 9, 2, 1, 1, Palet.HERFST[3])
	var hier: Array = [[17, y - 2, 8], [15, 12, 11], [9, 0, 8]][k - 1]
	Vorm.bx(v, hier[0], hier[1], hier[2], 3, 3, 3, Palet.LILA[4])
	Vorm.bx(v, hier[0] + 1, hier[1] + 3, hier[2] + 1, 1, 1, 1, Palet.LOOF[5])
	return v

# ------------------------------------------------------------------ de reuzenpompoen

static func _pomp(v: Array, cx: float, cy: float, cz: float, r: float, h: float, ribben: int, zaad: int) -> void:
	var rij: Array = Palet.HERFST
	for x in range(floori(cx - r), ceili(cx + r) + 1):
		for z in range(floori(cz - r), ceili(cz + r) + 1):
			var d := Vector2(x - cx, z - cz).length() / r
			if d > 1.0: continue
			var hoek := atan2(z - cz, x - cx) + 0.18
			var g := absf(cos(hoek * ribben / 2.0))
			var bult := 1.0 - 0.13 * pow(1.0 - g, 2.0)
			var kuil := 1.0 + 0.20 * exp(-pow(d / 0.34, 2.0))
			for y in range(maxi(0, floori(cy - h)), ceili(cy + h) + 1):
				var ny := (y - cy) / h
				var f := pow(d / bult, 2.4) + pow(absf(ny) * (kuil if ny > 0.0 else 1.0), 2.4)
				if f > 1.0 or f < 0.70: continue
				var k := 2
				if g < 0.17: k = 4
				elif g < 0.40: k = 3
				elif g > 0.90 and ny > 0.05 and d > 0.35: k = 1
				if (ny < -0.62 or (ny < -0.45 and (x + y + z) % 2 == 0)) and k < 4: k += 1
				if k == 2 and Ruis.punt(floori(hoek * 9.0), y >> 1, zaad + 4) < 0.05: k = 1
				v.append({"x": x, "y": y, "z": z, "k": rij[k]})

static func _blad(v: Array, x: float, y: float, z: float, r: float, zaad: int) -> void:
	for a in range(floori(x - r), ceili(x + r) + 1):
		for b in range(floori(z - r), ceili(z + r) + 1):
			var d := Vector2(a - x, b - z).length()
			var hoek := atan2(b - z, a - x)
			if d > r * (0.80 + 0.22 * cos(hoek * 5.0 + zaad)): continue
			var nerf := absi(roundi(a - x)) == absi(roundi(b - z)) or roundi(a - x) == 0
			v.append({"x": a, "y": roundi(y + 1.6 - d * d * 0.12), "z": b, "k": Palet.LOOF[1] if nerf else Palet.LOOF[3 if d > r * 0.6 else 2]})

## De reuzenpompoen. 0 heel, 1 een gaatje, 2 een gat met oogjes, 3 de rups kijkt en kauwt, 4 de rups boert, 5 een pleister erop.
static func pompoen(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	_pomp(v, 0, 13, 0, 18.6, 14.0, 10, 3)
	# de steel, met een krul
	Vorm.cil(v, 0, 23, 0, 3.6, 3, Palet.MOS[4], 2.4)
	Vorm.tak(v, Vector3(0, 26, 0), Vector3(-2, 31, 2), 1.6, Palet.MOS[3])
	Vorm.tak(v, Vector3(-2, 31, 2), Vector3(-6, 33, 4), 1.1, Palet.MOS[2])
	_blad(v, 7, 27, 6, 6.4, 1)
	_blad(v, -8, 25, 9, 5.6, 2)
	if k == 0: return v
	# het gat zit rechts voor
	var gx := 16.4
	var gz := 6.0
	var gy := 12.0
	var r: float = [0.0, 2.3, 4.6, 5.4, 5.4, 0.0][k]
	for q in v:
		var d := Vector3(q["x"] - gx, q["y"] - gy, q["z"] - gz).length()
		if q["x"] < 10 or q["y"] > 20: continue
		if d <= r: q["k"] = DONKER
		elif d <= r + 1.3 and r > 0.0: q["k"] = Palet.HERFST[0]
	if k == 5:
		# een pleister over het gat
		for q in v:
			var dy := absf(q["y"] - gy)
			var dz := absf(q["z"] - gz)
			if q["x"] < 12 or dy > 2.0 or dz > 6.0 or (dy > 1.0 and dz > 5.0): continue
			q["k"] = Palet.ROZE[2] if dz < 2.0 else (Palet.PLEISTER[2] if dy < 1.0 and int(dz) == 4 else Palet.PLEISTER[0])
		return v
	if k == 2:
		for z in [4, 8]: Vorm.bx(v, 18, 12, z, 1, 2, 2, Color("#FFFDF6"))
		for z in [4, 8]: Vorm.bx(v, 19, 12, z, 1, 1, 1, OOG)
	if k >= 3:
		var kop := Vector3(26, 19, 5) if k == 3 else Vector3(27, 20, 5)
		Vorm.ell(v, 17, 11, 6, 3.4, 3.4, 3.4, RUPS[3], {"e": 2.4})
		Vorm.ell(v, 21, 12, 6, 3.4, 3.4, 3.4, RUPS[2], {"e": 2.4})
		Vorm.ell(v, 24, 15, 5, 3.3, 3.3, 3.3, RUPS[3], {"e": 2.4})
		var n := v.size()
		Vorm.ell(v, kop.x, kop.y, kop.z, 4.4, 4.2, 4.8, RUPS[1], {"e": 2.6})
		for q in range(n, v.size()):
			if v[q]["y"] < kop.y - 1 and v[q]["x"] > kop.x: v[q]["k"] = RUPS[0]
		for z in [-2, 2]:
			if k == 3:
				Vorm.oog(v, int(kop.y), int(kop.z) + z, 2, OOG, n)
			else:
				Vorm.oog(v, int(kop.y) + 1, int(kop.z) + z, 1, OOG, n)
			Vorm.tak(v, kop + Vector3(0, 4, z), kop + Vector3(1, 7, z * 1.6), 0.0, RUPS[3])
			Vorm.bx(v, kop.x + 1, kop.y + 7, kop.z + z * 1.6, 1, 2, 1, Palet.ROZE[2])
		for z in [-4, 4]: Vorm.oog(v, int(kop.y) - 2, int(kop.z) + z, 1, Palet.ROZE[2], n)
		if k == 3:
			# bolle wangen, en een hapje pompoen
			for z in [-3, 3]: Vorm.ell(v, kop.x + 3, kop.y - 2, kop.z + z, 1.6, 1.6, 1.8, RUPS[0])
			Vorm.bx(v, kop.x + 4, kop.y - 3, kop.z - 1, 2, 2, 3, Palet.HERFST[2])
		else:
			for z in [-1, 0, 1]: Vorm.oog(v, int(kop.y) - 3, int(kop.z) + z, 3, DONKER, n)
			Vorm.oog(v, int(kop.y) - 3, int(kop.z), 1, Palet.ROOD[1], n)
	return v

# ------------------------------------------------------------------ het kasje

## Glazen kasje langs x, de deur kijkt naar rechts. Voetpunt = midden. beeld 0 gewoon, 1 de plant groeit, 2 het dakraam gaat open,
## 3 een grote bloem kijkt naar buiten, 4 hatsjoe.
static func kas(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var lx := 27
	var lz := 19
	var h := 14
	var groei: float = [9.0, 14.0, 20.0, 22.0, 22.0][k]
	var aan: bool = p.get("licht", false)      # het lampje binnen brandt
	var lijst: Color = Palet.MINT[4]
	var licht: Color = Palet.MINT[3]
	var kleur := func(a: int, y: int, zijde: int, rand: bool) -> Color:
		if rand: return lijst if zijde != 1 else licht
		# planten achter het glas, met een vage bovenrand
		var top := groei * (0.62 + 0.55 * Ruis.vlek(a * 1.0 + zijde * 40.0, 3.0, 3.6, 5))
		var glans := posmod(a * 2 + y * 2 + zijde * 5, 23)
		if y < top:
			var r := Ruis.punt(a, y, 7 + zijde)
			if r < 0.09 and y > 4: return Palet.ROOD[1].lerp(Palet.WATER[0], 0.15)
			return [Palet.LOOF[1], Palet.LOOF[2], Palet.LOOF[3]][int(r * 3.0)].lerp(Palet.WATER[1], 0.32 if y < top - 2 else 0.6)
		if aan: return Palet.LICHT if glans < 14 else Palet.LICHT_D
		if glans in [0, 1, 2, 6]: return Color("#FFFFFF")
		return Palet.WATER[0] if glans < 14 else Palet.WATER[1].lerp(Palet.WATER[0], 0.5)
	# stenen voet
	for x in lx:
		for z in lz:
			if x > 0 and x < lx - 1 and z > 0 and z < lz - 1: continue
			for y in 3: v.append({"x": x - 13, "y": y, "z": z - 9, "k": Palet.BAKSTEEN[3 if y == 1 and (x + z) % 5 == 0 or y == 2 and (x + z) % 5 == 2 else (1 if y == 2 else 2)]})
	# linkerwand (z hoog) en voorgevel (x hoog)
	for x in lx:
		for y in range(3, h + 1):
			var rand: bool = x % 6 == 1 or x == 0 or x == lx - 1 or y == h or y == 3
			v.append({"x": x - 13, "y": y, "z": lz - 10, "k": kleur.call(x, y, 0, rand)})
	for z in lz:
		var top := h + mini(z, lz - 1 - z)
		for y in range(3, top + 1):
			var deur := z >= 6 and z <= 12
			var rand: bool = z == 0 or z == lz - 1 or y >= top or (not deur and (y == h or y == 3))
			if deur: continue
			v.append({"x": lx - 14, "y": y, "z": z - 9, "k": kleur.call(z, y, 1, rand)})
	for z in range(6, 13):
		var top := h + mini(z, lz - 1 - z)
		for y in range(0, top + 1):
			var c: Color
			if y > 15: c = kleur.call(z, y, 1, y >= top or y == 16)
			elif z == 6 or z == 12 or y == 15: c = Palet.WITHOUT[0]
			elif z in [7, 11] or y in [0, 1, 2, 3, 8, 14]: c = Palet.HOUT[2]
			else: c = kleur.call(z, y, 1, false)
			v.append({"x": lx - 14, "y": y, "z": z - 9, "k": c})
	Vorm.bx(v, lx - 13, 7, 2, 1, 2, 1, Palet.GEEL[3])
	# het dak: de kant die we zien loopt naar +z omlaag
	for x in range(-1, lx + 1):
		for z in range(9, lz + 1):
			var y := h + lz - 1 - z + 1
			var a := x - 9
			var raam: bool = a >= 0 and a <= 8 and z >= 11 and z <= 16
			if raam and k >= 2:
				if a in [0, 8] or z in [11, 16]: v.append({"x": x - 13, "y": y, "z": z - 9, "k": licht})
				else: v.append({"x": x - 13, "y": y - 2, "z": z - 9, "k": Palet.LOOF[3 + (x + z) % 2]})
				continue
			var rand: bool = x % 6 == 1 or x == -1 or x == lx or z == 9 or z == lz or (raam and (a in [0, 8] or z in [11, 16]))
			var c: Color = lijst if rand and z != 9 else kleur.call(x, y, 2, rand)
			if raam and rand: c = licht
			v.append({"x": x - 13, "y": y, "z": z - 9, "k": c})
	Vorm.bx(v, -14, h + 10, 0, lx + 2, 1, 1, licht)
	if k >= 2:
		# het raam staat open, schuin omhoog
		for x in 9:
			for j in 7:
				var c: Color = licht if x in [0, 8] or j in [0, 6] else (Color("#FFFFFF") if (x + j) % 7 < 2 else Palet.WATER[1])
				v.append({"x": x - 4, "y": h + 9 + j, "z": 1 + j / 2, "k": c})
	if k == 2:
		for q in [[-1, 9.0, 4], [2, 8.0, 5], [0, 11.0, 3]]: Vorm.ell(v, q[0], h + q[1], q[2], 2.4, 1.8, 2.4, Palet.LOOF[2], {"e": 2.2})
	if k >= 3:
		var c := Vector3(3, h + 27, 6) if k == 3 else Vector3(6, h + 24, 7)
		Vorm.tak(v, Vector3(0, h + 5, 5), Vector3(-1, h + 14, 5), 0.8, Palet.LOOF[3])
		Vorm.tak(v, Vector3(-1, h + 14, 5), c, 0.8, Palet.LOOF[3])
		Vorm.ell(v, -4, h + 12, 6, 3.4, 1.2, 2.2, Palet.LOOF[2])
		Vorm.ell(v, 3, h + 14, 4, 3.4, 1.2, 2.2, Palet.LOOF[1])
		for i in 9:
			var a := TAU * i / 9.0 + (0.18 if k == 4 else 0.0)
			var r := 6.6 if k == 3 else (7.4 if i % 2 else 6.0)
			Vorm.ell(v, c.x - (0.6 if k == 3 else 1.6), c.y + sin(a) * r, c.z + cos(a) * r, 1.4, 2.8, 2.8, Palet.ROZE[1 if i % 2 else 2], {"e": 2.4})
		var n := v.size()
		Vorm.ell(v, c.x + 1, c.y, c.z, 2.6, 4.6, 4.6, Palet.GEEL[1], {"e": 2.6})
		for z in [-2, 2]:
			if k == 3: Vorm.oog(v, int(c.y) + 1, int(c.z) + z, 2, OOG, n)
			else: Vorm.oog(v, int(c.y) + 1, int(c.z) + z, 1, OOG, n)
			Vorm.oog(v, int(c.y) - 1, int(c.z) + z + signi(z), 1, Palet.ROZE[2], n)
		if k == 3:
			for z in [-1, 0, 1]: Vorm.oog(v, int(c.y) - 2, int(c.z) + z, 1, Palet.ROOD[3], n)
		else:
			for z in [-1, 0, 1]: Vorm.oog(v, int(c.y) - 3, int(c.z) + z, 3, DONKER, n)
	return v

# ------------------------------------------------------------------ de stroman

static func _kraai(v: Array, x: int, y: int, z: int, stand: String) -> void:
	var a := Color("#6B6482")
	var b := Color("#585270")
	var n := v.size()
	if stand == "vliegt":
		Vorm.ell(v, x, y + 4, z, 3.6, 2.4, 2.4, a, {"e": 2.4})
		for s in [-1, 1]:
			for i in 7: Vorm.bx(v, x - 2 + i / 3, y + 4 + i, z + s * (2 + i) - (0 if s > 0 else 0), 4 - i / 3, 1, 1, b if i % 2 else a)
		Vorm.ell(v, x + 4, y + 6, z, 2.3, 2.3, 2.3, a, {"e": 2.6})
		Vorm.bx(v, x + 6, y + 7, z, 3, 1, 1, Palet.GEEL[3])
		Vorm.bx(v, x + 6, y + 5, z, 2, 1, 1, Palet.GEEL[3])
		for zz in [z - 1, z + 1]: Vorm.oog(v, y + 7, zz, 1, Color("#FFFDF6"), n)
		return
	Vorm.ell(v, x, y + 3, z, 3.4, 3.0, 2.5, a, {"e": 2.4, "ymin": y})
	Vorm.bx(v, x - 5, y + 2, z - 1, 3, 2, 2, b)
	for zz in [-1, 1]: Vorm.verf(v, x - 3, x + 1, y + 2, y + 4, z + zz * 2, z + zz * 3, b)
	if stand == "opzij":
		Vorm.ell(v, x + 1, y + 7, z + 1, 2.3, 2.3, 2.3, a, {"e": 2.6})
		Vorm.bx(v, x + 1, y + 6, z + 3, 1, 2, 3, Palet.GEEL[3])
		Vorm.bx(v, x + 3, y + 7, z + 2, 1, 1, 1, Color("#FFFDF6"))
		Vorm.bx(v, x + 2, y + 7, z + 3, 1, 1, 1, Color("#FFFDF6"))
	else:
		var hy := 1 if stand == "kijkt" else 0
		Vorm.ell(v, x + 2, y + 7 + hy, z, 2.3, 2.3, 2.3, a, {"e": 2.6})
		Vorm.bx(v, x + 4, y + 6 + hy, z, 3, 2, 1, Palet.GEEL[3])
		for zz in [z - 1, z + 1]: Vorm.oog(v, y + 8 + hy, zz, 1, Color("#FFFDF6"), n)

## De stroman, kijkt naar rechts. 0 en 1 rust (de kraai kijkt om), 2 de hoed wipt op, 3 er zit een kuikentje onder,
## 4 BOE! (de kraai vliegt weg), 5 hij lacht, 6 hij knipoogt.
static func stroman(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var jas: Array = Palet.BLAUW
	var sprong := 2 if k == 4 else 0
	Vorm.bx(v, -1, 0, -1, 2, 14 + sprong, 2, Palet.HOUT[4])
	Vorm.bx(v, -2, 0, -2, 4, 1, 4, Palet.AARDE[3])
	var y0 := 11 + sprong
	# stro onder de jas uit, dan de jas die naar onderen wijder wordt
	for i in 14:
		var h := TAU * i / 14.0
		Vorm.bx(v, cos(h) * 3.6, y0 - 1 - i % 3, sin(h) * 4.8, 1, 3, 1, STRO[1 + i % 2])
	for y in 16:
		var r := 4.4 - y * 0.05 + maxf(0.0, 4 - y) * 0.35
		for x in range(-5, 6):
			for z in range(-7, 8):
				var d := pow(absf(x / (r * 0.86)), 2.8) + pow(absf(z / (r * 1.26)), 2.8)
				if d > 1.0 or d < 0.35: continue
				v.append({"x": x, "y": y0 + y, "z": z, "k": jas[2] if y > 0 else jas[3]})
	# lapje, knopen en een touw om zijn middel
	Vorm.verf(v, 3, 6, y0 + 9, y0 + 12, -4, -2, Palet.ROZE[2])
	Vorm.verf(v, 3, 6, y0 + 1, y0 + 4, 2, 5, Palet.GEEL[2])
	for y in [8, 12]: Vorm.verf(v, 3, 6, y0 + y, y0 + y, 1, 1, Palet.WITHOUT[0])
	Vorm.verf(v, -6, 6, y0 + 6, y0 + 6, -8, 8, Palet.HOUT[1])
	# de armen langs z: slap, of omhoog
	for s in [-1, 1]:
		var a := Vector3(0, y0 + 13, s * 4)
		var b := Vector3(0, y0 + 12, s * 16)
		if k == 4: b = Vector3(2, y0 + 24, s * 12)
		if k == 5: b = Vector3(2, y0 + 18, s * 14)
		if k == 6: b = Vector3(0, y0 + 13, s * 15)
		var n := v.size()
		Vorm.tak(v, a, b, 1.4, jas[2])
		for i in range(n, v.size()):
			if (int(v[i]["z"]) + 60) % 5 == 0: v[i]["k"] = jas[3]
		var stap := (b - a).normalized()
		for q in [[0, 0], [1, 1], [-1, 1], [0, 2], [1, -1], [-1, -1]]:
			var e: Vector3 = b + stap * 4.0 + Vector3(q[0], (-2.0 if k < 4 or k == 6 else 0.6) + q[1] * 0.8, 0)
			Vorm.tak(v, b + Vector3(q[0], q[1] * 0.6, 0), e, 0.0, STRO[1 + absi(q[0])])
	# sjaal, hoofd van jute
	var hy := y0 + 21
	Vorm.cil(v, 0, y0 + 15, 0, 4.6, 2, Palet.ROOD[1])
	Vorm.bx(v, 4, y0 + 10, 2, 1, 6, 2, Palet.ROOD[1])
	Vorm.bx(v, 4, y0 + 10, 2, 1, 1, 2, Palet.ROOD[2])
	var n := v.size()
	Vorm.ell(v, 0.8, hy, 0, 5.8, 5.8, 6.2, JUTE[1], {"e": 2.9})
	for i in range(n, v.size()):
		if Ruis.punt(v[i]["x"] + v[i]["z"] * 3, v[i]["y"], 4) < 0.12: v[i]["k"] = JUTE[2]
	for z in [-4, 4]: Vorm.oog(v, hy - 2, z, 1, Palet.ROZE[1], n)
	if k in [0, 1, 2, 3]:
		# knoopogen, een dichtgenaaide mond
		for z in [-2, 2]: Vorm.oog(v, hy, z, 2, OOG, n)
		for z in range(-2, 3): Vorm.oog(v, hy - 3, z, 1, Palet.HOUT[5] if z % 2 == 0 else Palet.HOUT[4], n)
	elif k == 4:
		for z in [-3, -2, 2, 3]: Vorm.oog(v, hy, z, 3, Color("#FFFDF6"), n)
		for z in [-2, 2]: Vorm.oog(v, hy + 1, z, 1, OOG, n)
		for z in [-1, 0, 1]: Vorm.oog(v, hy - 4, z, 3, DONKER, n)
	elif k == 5:
		for z in [-3, -2, 2, 3]: Vorm.oog(v, hy + 1, z, 1, OOG, n)
		for z in [-2, -1, 0, 1, 2]: Vorm.oog(v, hy - 3, z, 2, DONKER, n)
		for z in [-1, 0, 1]: Vorm.oog(v, hy - 3, z, 1, Palet.ROOD[1], n)
	else:
		Vorm.oog(v, hy, 2, 2, OOG, n)
		for z in [-3, -2, -1]: Vorm.oog(v, hy, z, 1, OOG, n)
		for z in range(-1, 3): Vorm.oog(v, hy - 3, z, 1, Palet.HOUT[5], n)
		Vorm.oog(v, hy - 2, 3, 1, Palet.HOUT[5], n)
	Vorm.bx(v, 6, hy - 1, 0, 1, 1, 1, Palet.ROOD[1])
	for z in [-6, 6]: Vorm.bx(v, 0, hy - 3, z, 2, 5, 1, STRO[1])
	# kuikentje onder de hoed
	var op: int = [0, 0, 2, 13, 9, 1, 0][k]
	if k == 3:
		var m := v.size()
		Vorm.ell(v, 1.0, hy + 9, 0, 4.2, 5.0, 4.4, Palet.GEEL[2], {"e": 2.4, "ymin": hy + 5})
		for z in [-2, 2]: Vorm.oog(v, hy + 9, z, 2, OOG, m)
		Vorm.bx(v, 5, hy + 8, 0, 2, 1, 1, Palet.HERFST[3])
		Vorm.bx(v, 5, hy + 6, 0, 2, 1, 1, Palet.HERFST[3])
	# strohoed met een brede rand
	var o := hy + 5 + op
	Vorm.cil(v, -0.5, o, 0, 7.6, 1, STRO[2])
	Vorm.cil(v, -0.5, o + 1, 0, 7.0, 1, STRO[1])
	for q in v:
		if q["y"] in [o, o + 1] and Vector2(q["x"], q["z"]).length() > 5.0 and (absi(int(q["x"]) * 2 + int(q["z"]))) % 5 == 0: q["k"] = STRO[3]
	Vorm.cil(v, 0, o + 2, 0, 5.0, 5, STRO[1], 3.8)
	Vorm.verf(v, -6, 6, o + 2, o + 3, -6, 6, Palet.ROZE[2])
	Vorm.bx(v, 4, o + 3, 3, 2, 4, 1, Palet.LOOF[2])
	# de kraai op zijn rechterarm
	if k == 4: _kraai(v, -4, y0 + 30, -20, "vliegt")
	elif k < 4: _kraai(v, 0, y0 + 14, -16, ["rust", "opzij", "rust", "kijkt"][k])
	return v

# ------------------------------------------------------------------ de bonentent, waar Knol slaapt

## Bonenstaken als een tentje, begroeid met bladeren, bloemen en bonen; de opening kijkt naar rechts.
static func bonentent(p := {}) -> Array:
	var v: Array = []
	var top := 38
	var r0 := 12.5
	var zaad: int = p.get("zaad", 2)
	# staken: ze kruisen boven elkaar, vastgebonden met touw, en steken er los bovenuit
	for i in 6:
		var h := TAU * (i + 0.5) / 6.0
		var uit := Vector3(cos(h), 0, sin(h))
		Vorm.tak(v, uit * (r0 + 1.5), Vector3(0, top, 0) + uit * 0.8, 0.0, Palet.HOUT[2 if i % 2 else 3])
		Vorm.tak(v, Vector3(0, top, 0) + uit * 0.8, Vector3(0, top + 9 + i % 3 * 2, 0) - uit * (4.0 + i % 2), 0.0, Palet.HOUT[2 if i % 2 else 3])
	Vorm.cil(v, 0, top - 1, 0, 1.8, 3, Palet.GEEL[1])
	# binnen is het donker, met een bedje op stro
	for y in range(0, top - 4):
		var r := r0 * (1.0 - float(y) / top) - 0.6
		for x in range(-13, 14):
			for z in range(-13, 14):
				var d := Vector2(x, z).length()
				if d > r: continue
				if y == 0: v.append({"x": x, "y": 0, "z": z, "k": Palet.GEEL[2 if (x * 3 + z + 60) % 4 else 1]})
				elif d > r - 1.6 and not (x > 0 and absf(z) < _poort(y)): v.append({"x": x, "y": y, "z": z, "k": Palet.LOOF[5] if (x + y) % 5 else Palet.LOOF[6]})
	# een deken met ruitjes, omgeslagen, en een kussen
	for x in range(-7, 9):
		for z in range(-5, 6):
			var bol := 3 + int(sqrt(maxf(0.0, 26.0 - z * z)) * 0.55)
			for y in range(1, bol + 1):
				var c: Color = Palet.ROOD[1] if (x + 30) % 5 == 0 or (z + 30) % 5 == 0 else Palet.WITHOUT[0]
				if x < -3: c = Palet.WITHOUT[1]
				v.append({"x": x, "y": y, "z": z, "k": c})
	Vorm.ell(v, -5, 7, 0, 3.0, 2.8, 5.0, Palet.WITHOUT[0], {"e": 3.0})
	# een lampje boven de opening
	Vorm.bx(v, 9, 17, -1, 3, 4, 3, Palet.LICHT_D)
	Vorm.bx(v, 9, 21, -1, 3, 1, 3, Palet.HOUT[4])
	Vorm.bx(v, 9, 16, -1, 3, 1, 3, Palet.HOUT[4])
	# bladeren: bolletjes in kringen om de staken
	var n := v.size()
	for rij in 8:
		var y := 3.0 + rij * 4.4
		var r := r0 * (1.0 - y / top) + 0.6
		var stuks := maxi(3, roundi(TAU * r / 5.2))
		for i in stuks:
			var h := TAU * (i + 0.5 * (rij % 2)) / stuks + Ruis.punt(i, rij, zaad) * 0.4
			var x := cos(h) * r
			var z := sin(h) * r
			if x > 0.0 and absf(z) < _poort(roundi(y)) + 2.6: continue
			var m := 3.3 + Ruis.punt(i, rij, zaad + 1) * 1.0 - rij * 0.12
			Vorm.loof(v, x, y, z, m, m * 0.95, m, Palet.LOOF, {"zaad": zaad + rij * 9 + i, "ruw": 0.7, "licht": 0.05 + 0.014 * rij})
	for i in range(n, v.size()):
		if Ruis.heel(v[i]["x"], v[i]["y"] * 43 + v[i]["z"], zaad + 5) % 34 == 0: v[i]["k"] = Palet.ROOD[1]
	# lange bonen
	for i in 15:
		var h := TAU * i / 15.0 + 0.2
		var y := 14 + Ruis.heel(i, 2, zaad) % 18
		var r := r0 * (1.0 - float(y - 4) / top) + 4.0
		var x := cos(h) * r
		var z := sin(h) * r
		if x > 0.0 and absf(z) < _poort(y - 6) + 2.0: continue
		for j in 6 + i % 3: v.append({"x": roundi(x), "y": y - j, "z": roundi(z), "k": Palet.WILG[0 if j % 3 else 1] if j else Palet.LOOF[3]})
	return v.filter(func(q): return q["y"] >= 0)

## Halve breedte van de opening op hoogte y.
static func _poort(y: int) -> float:
	return 7.0 * (1.0 - pow(y / 25.0, 1.9)) if y < 25 else -9.0

# ------------------------------------------------------------------ de regenton

## Regenton met een kraantje. 0 rust, 1 belletjes, 2 een badmuts, 3 een mus met een borstel, 4 alleen de muts en boze oogjes.
static func regenton(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var rij: Array = Palet.HOUT
	for y in range(0, 18):
		var r := 6.2 + sin(PI * y / 17.0) * 1.5
		for x in range(-8, 9):
			for z in range(-8, 9):
				var d := Vector2(x, z).length()
				if d > r + 0.1 or (d < r - 1.7 and y != 16): continue
				var c: Color
				if d < r - 1.7: c = Palet.WATER[2 if (x + z) % 5 else 1]
				elif y in [5, 13]: c = Palet.STEEN[3]
				elif y == 17: c = rij[1]
				else: c = rij[3 if (x - z + 40) % 4 else 4]
				v.append({"x": x, "y": y, "z": z, "k": c})
	# kraantje
	Vorm.bx(v, 1, 7, 7, 1, 2, 4, Palet.GEEL[3])
	Vorm.bx(v, 1, 6, 10, 1, 1, 1, Palet.GEEL[4])
	Vorm.bx(v, 0, 9, 8, 3, 1, 1, Palet.GEEL[2])
	if k == 0: return v
	var wit := Color("#FFFFFF")
	for i in ([4, 9, 14, 11][k - 1] as int):
		var h := TAU * Ruis.punt(i, k, 4)
		var d := 1.5 + 4.0 * Ruis.punt(i, 2, 6)
		Vorm.ell(v, cos(h) * d, 17.4 + Ruis.punt(i, 3, 2) * 1.6, sin(h) * d, 1.3, 1.2, 1.3, wit if i % 3 else Palet.WATER[0], {"e": 2.0})
	if k == 1: return v
	var y: int = [0, 0, 12, 21, 17][k]
	var n := v.size()
	Vorm.ell(v, 0, y, 0, 4.8, 7.0, 5.2, BONT[1], {"e": 2.8, "ymin": 17})
	for i in range(n, v.size()):
		if v[i]["x"] > 1 and v[i]["y"] < y + 1: v[i]["k"] = Palet.PLEISTER[0]
	if k > 2: _ogen(v, y + 1, 0, 1, n, k == 4)
	# badmuts met stippen en een randje
	Vorm.ell(v, -0.8, y + 6, 0, 4.8, 3.4, 5.4, Palet.ROZE[1], {"e": 2.4, "ymin": y + 5})
	for i in range(n, v.size()):
		if v[i]["y"] == y + 5 and v[i]["k"] == Palet.ROZE[1]: v[i]["k"] = Palet.ROZE[2]
		elif v[i]["y"] > y + 5 and v[i]["k"] == Palet.ROZE[1] and (int(v[i]["x"]) * 2 + int(v[i]["z"]) + 30) % 5 == 0: v[i]["k"] = wit
	if k == 2: return v
	Vorm.bx(v, 5, y - 1, -1, 2, 1, 2, Palet.GEEL[3])
	if k == 3:
		Vorm.bx(v, 5, y - 2, -1, 1, 1, 2, DONKER)
		Vorm.bx(v, 5, y - 3, -1, 2, 1, 2, Palet.GEEL[4])
		# een borstel in zijn vleugel
		Vorm.tak(v, Vector3(0, y - 1, 5), Vector3(1, y + 2, 9), 0.8, BONT[2])
		Vorm.tak(v, Vector3(1, y + 2, 9), Vector3(1, y + 8, 10), 0.0, Palet.HOUT[2])
		Vorm.bx(v, 0, y + 8, 9, 3, 4, 2, Palet.HOUT[1])
		Vorm.bx(v, 0, y + 8, 11, 3, 4, 2, wit)
	return v

## Een druppel aan het kraantje: 0 niets, 1 hangt, 2 en 3 valt, 4 spat.
static func druppel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var c := {"c": Palet.WATER[3], "w": Palet.WATER[0], "b": Palet.WATER[5]}
	match k:
		1: return Teken.vel(["c", "."], c, 0, 0)
		2: return Teken.vel(["w", "c", "c"], c, 0, 0)
		3: return Teken.vel(["w", "c", "c"], c, 0, 7)
		4: return Teken.vel(["c...c", ".c.c."], c, -2, 13)
	return Teken.vel(["c"], c, 0, 0)

# ------------------------------------------------------------------ de bedden

static func _bed(v: Array, lx: int, lz: int, zaad: int) -> void:
	for x in lx:
		for z in lz:
			var rand := x == 0 or z == 0 or x == lx - 1 or z == lz - 1
			if rand:
				Vorm.bx(v, x - lx / 2, 0, z - lz / 2, 1, 3, 1, Palet.HOUT[2 if (x + z) % 9 else 3])
				continue
			var y := 2 if absf(z - (lz - 1) / 2.0) < 2.6 else 1
			var r := Ruis.punt(x, z, zaad)
			Vorm.bx(v, x - lx / 2, y - 1, z - lz / 2, 1, 2, 1, Palet.AARDE[3 if r < 0.3 else (2 if r < 0.8 else 4)])

static func _wortelloof(v: Array, x: float, y: int, z: float, zaad: int) -> void:
	for i in 5:
		var h := TAU * i / 5.0 + zaad * 1.3
		var r := 1.7 if i else 0.0
		var e := Vector3(x + cos(h) * r, y + 5 + (i * 2 + zaad) % 3, z + sin(h) * r)
		Vorm.tak(v, Vector3(x, y, z), e, 0.0, Palet.LOOF[3 if i % 2 else 2])
		v.append({"x": roundi(e.x + cos(h) * 0.8), "y": roundi(e.y), "z": roundi(e.z + sin(h) * 0.8), "k": Palet.LOOF[1]})

static func _wortel(v: Array, x: int, y: int, z: int, lang: int) -> void:
	for j in lang:
		var r := 1.9 * (1.0 - float(j) / (lang + 2))
		Vorm.cil(v, x, y - j, z, r, 1, Palet.HERFST[3] if j % 3 == 2 else Palet.HERFST[2])

## Twee grote ogen op de voorkant van een kop, elk twee breed; y = de onderste rij. `van` = vanaf deze voxel.
static func _ogen(v: Array, y: int, z: int, uit: int, van: int, dicht := false) -> void:
	for s in [-1, 1]:
		for w in 2:
			var zz: int = z + s * (uit + w) - (1 if s < 0 and uit == 0 else 0)
			if dicht: Vorm.oog(v, y + 1, zz, 1, OOG, van)
			else:
				Vorm.oog(v, y, zz, 3, Color("#FFFDF6"), van)
				if w == 0: Vorm.oog(v, y, zz, 2, OOG, van)

## De mol met zijn helm, kijkt naar rechts; y = midden van zijn kop.
static func _mol(v: Array, x: float, y: float, z: float, ogen: String, vanaf := 3) -> void:
	var n := v.size()
	Vorm.ell(v, x, y - 2.0, z, 4.4, 6.6, 5.0, MOL[1], {"e": 2.7, "ymin": vanaf})
	for i in range(n, v.size()):
		if v[i]["y"] < y - 4.0 and v[i]["x"] > x + 1: v[i]["k"] = MOL[0]
	_ogen(v, int(y), int(z), 2, n, ogen == "dicht")
	Vorm.ell(v, x + 4.6, y - 2.4, z, 2.4, 1.4, 1.8, MOL[0], {"e": 2.4})
	Vorm.bx(v, x + 7, y - 2, z - 1, 1, 2, 2, Palet.ROZE[2])
	Helm.vox(v, x, int(y) + 4, z, 4.5)

## Zeven wortels op een rij, langs x. 0 rust, 1 een wortel komt omhoog, 2 er zit een mol onder, 3 de mol ziet jou, 4 weg: een gat,
## 5 er komt alweer een sprietje.
static func wortelbed(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	_bed(v, 36, 12, 5)
	for i in 7:
		var x := -15 + roundi(i * 4.8)
		if i == 6 and k > 0:
			match k:
				1:
					_wortel(v, x, 7, 0, 6)
					_wortelloof(v, x, 7, 0, i)
				2, 3:
					_mol(v, x, 9, 0, "dicht" if k == 2 else "open")
					for zz in [-5, 4]: Vorm.bx(v, x + 1, 3, zz, 4, 2, 2, Palet.ROZE[1])
					_wortel(v, x - 1, 23, 0, 7)
					_wortelloof(v, x - 1, 23, 0, i)
				4:
					for a in range(-2, 3): for b in range(-2, 3): if absi(a) + absi(b) < 4: Vorm.bx(v, x + a, 2, b, 1, 1, 1, DONKER)
					for q in [[-4, 1], [3, -2], [2, 3], [-3, -3]]: Vorm.bx(v, x + q[0], 2, q[1], 2, 2, 2, Palet.AARDE[2])
				5: Vorm.bx(v, x, 3, 0, 1, 2, 1, Palet.LOOF[1])
			continue
		Vorm.cil(v, x, 2, 0, 2.0, 2, Palet.HERFST[2], 1.5)
		_wortelloof(v, x, 4, 0, i)
	return v

## Drie kroppen sla langs x, elk met een telstokje. 0 rust, 1 oogjes op steeltjes, 2 een slak die kauwt, 3 en 4 de slak schoffelt.
static func slabed(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	_bed(v, 38, 14, 8)
	for i in 3:
		var x := -12 + i * 12
		_krop(v, x, 0, i)
		# telstokje met een, twee, drie streepjes
		Vorm.bx(v, x, 0, 7, 1, 4, 1, Palet.HOUT[3])
		Vorm.bx(v, x - i - 1, 3, 8, 3 + i * 2, 5, 1, Palet.WITHOUT[0])
		for j in i + 1: Vorm.verf(v, x - i + j * 2, x - i + j * 2, 4, 6, 8, 8, Palet.HOUT[5])
	if k == 0: return v
	var y: int = [0, 6, 10, 10, 10][k]
	var huid: Color = Palet.HERFST[1]
	var wit := Color("#FFFDF6")
	if k == 1:
		for z in [-2, 2]:
			Vorm.bx(v, 1, 7, z, 1, 4, 1, huid)
			Vorm.bx(v, 1, 11, z - 1, 2, 2, 2, wit)
			Vorm.bx(v, 2, 11, z - 1, 1, 1, 1, OOG)
		return v
	# de slak zit boven op de krop: een huisje met een krul, en een kop met ogen op steeltjes
	Vorm.ell(v, 0, y - 1, 0, 7.4, 1.8, 2.8, huid, {"e": 2.4, "ymin": y - 2})
	for x in range(-6, 4):
		for h in 10:
			var d := Vector2(x + 1.5, h - 4.4).length()
			if d > 4.7: continue
			for z in range(-3, 4):
				if absi(z) == 3 and d > 3.4: continue
				var krul := int(d * 1.05 + atan2(h - 4.4, x + 1.5) / TAU * 2.0 + 4.0) % 2
				v.append({"x": x, "y": y + h, "z": z, "k": Palet.ROZE[4] if krul and absi(z) >= 2 else Palet.ROZE[2]})
	var n := v.size()
	Vorm.ell(v, 6, y + 2.6, 0, 2.6, 3.4, 2.9, huid, {"e": 2.6})
	for z in [-2, 2]:
		Vorm.bx(v, 6, y + 5, z, 1, 4, 1, huid)
		Vorm.bx(v, 6, y + 9, z - 1, 2, 3, 2, wit)
		Vorm.bx(v, 7, y + (10 if k > 2 else 9), z - 1, 1, 2, 1, OOG)
	if k == 2:
		Vorm.ell(v, 9, y + 1, 0, 1.8, 1.2, 3.4, Palet.LOOF[1], {"e": 2.2})
	else:
		# een klein schoffeltje: het bordje zegt wie hier moet wieden
		for z in [-1, 0, 1]: Vorm.oog(v, y + (1 if z else 0), z, 1, DONKER, n)
		var bx := 9 if k == 3 else 4
		Vorm.tak(v, Vector3(6, y + 7, 5), Vector3(bx, 4, 9), 0.0, Palet.HOUT[3])
		Vorm.bx(v, bx - 1, 1, 9, 4, 3, 1, Palet.STEEN[2])
		Vorm.bx(v, 6, y + 2, 3, 2, 2, 3, huid)
	return v

static func _krop(v: Array, cx: int, cz: int, zaad: int) -> void:
	# een kraag van donkere bladeren, en daarin een lichte bol met nerven
	for i in 8:
		var h := TAU * (i + 0.3 * zaad) / 8.0
		var n := v.size()
		Vorm.ell(v, cx + cos(h) * 3.5, 2.6, cz + sin(h) * 3.5, 1.6, 1.8 + i % 2 * 0.6, 1.6, Palet.LOOF[3], {"e": 2.0, "ymin": 1})
		for j in range(n, v.size()):
			if v[j]["y"] >= 3 + i % 2: v[j]["k"] = Palet.LOOF[2]
	var n := v.size()
	Vorm.ell(v, cx, 5.0, cz, 3.6, 3.6, 3.6, Palet.LOOF[1], {"e": 2.3, "ymin": 2})
	for j in range(n, v.size()):
		var a := atan2(v[j]["z"] - cz, v[j]["x"] - cx) + zaad
		var d := Vector2(v[j]["x"] - cx, v[j]["z"] - cz).length()
		if v[j]["y"] < 7 and d > 1.0 and absf(sin(a * 2.5)) < 0.30: v[j]["k"] = Palet.LOOF[2]
		elif v[j]["y"] >= 7 or d < 2.0: v[j]["k"] = Palet.WILG[0]

# ------------------------------------------------------------------ molshopen

## Molshoop met een periscoop. 0 hoop, 1 de aarde komt omhoog, 2 periscoop naar rechts, 3 naar links, 4 hij kijkt jou aan,
## 5 de mol zelf, met een kopje thee, 6 hij neemt een slok.
static func molshoop(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	_hoop(v, 6.2, 6.0 + (0.8 if k == 1 else 0.0), 3)
	# het gat bovenin
	v = v.filter(func(q): return q["y"] < 4 or (q["y"] < (5 if q["x"] + q["z"] > 0 else 6) and Vector2(q["x"], q["z"]).length() > 3.2))
	Vorm.cil(v, 0, 4, 0, 3.1, 1, DONKER)
	if k == 1:
		for q in [[-3, 6, 2], [2, 7, -2], [0, 5, 0], [4, 5, 3]]: Vorm.bx(v, q[0], q[1], q[2], 2, 2, 2, Palet.AARDE[2])
	var kop: Array = Palet.MINT
	if k in [2, 3, 4]:
		var h := 15 if k == 4 else 14
		Vorm.cil(v, 0, 4, 0, 1.3, h - 4, kop[3])
		Vorm.verf(v, -2, 2, 8, 8, -2, 2, kop[1])
		Vorm.ell(v, 0, h + 1, 0, 2.6, 2.4, 2.6, kop[3], {"e": 3.0})
		if k != 3:
			Vorm.bx(v, 2, h - 1, -2, 3, 5, 5, kop[2])
			Vorm.verf(v, 4, 4, h, h + 2, -1, 1, Palet.WATER[0])
			if k == 2: Vorm.verf(v, 4, 4, h, h + 1, 0, 1, OOG)
			else:
				Vorm.verf(v, 4, 4, h - 1, h + 3, -2, 2, Color("#FFFDF6"))
				Vorm.verf(v, 4, 4, h, h + 2, -1, 1, Palet.BLAUW[3])
				Vorm.verf(v, 4, 4, h + 1, h + 1, 0, 0, OOG)
		else:
			Vorm.bx(v, -2, h - 1, 2, 5, 5, 3, kop[2])
			Vorm.verf(v, -1, 1, h, h + 2, 4, 4, Palet.WATER[0])
			Vorm.verf(v, 0, 1, h, h + 1, 4, 4, OOG)
	if k >= 5:
		_mol(v, 0, 11, 0, "open" if k == 5 else "dicht", 4)
		# een alpinopet boven op zijn helm, en een kopje thee
		Vorm.ell(v, -0.8, 20, 0, 4.2, 1.8, 4.4, Palet.ROOD[1], {"e": 2.4, "ymin": 19})
		Vorm.bx(v, 0, 22, 0, 1, 1, 1, Palet.ROOD[3])
		var ky := 6 if k == 5 else 9
		for y in 4: Vorm.cil(v, 8, ky + y, 4, 1.7 + y * 0.25, 1, Palet.BLAUW[2] if y == 1 else Palet.WITHOUT[0])
		Vorm.cil(v, 8, ky + 3, 4, 1.4, 1, Palet.HOUT[4])
		v = v.filter(func(q): return q["y"] != ky + 3 or q["k"] != Palet.WITHOUT[0] or Vector2(q["x"] - 8, q["z"] - 4).length() > 1.5)
		Vorm.tak(v, Vector3(3, 7, 4), Vector3(6, ky + 1, 5), 0.6, MOL[1])
		Vorm.bx(v, 3, 5, -6, 3, 2, 2, Palet.ROZE[1])
	return v

## Losse aarde in kluitjes: een bult van r breed en h hoog.
static func _hoop(v: Array, r: float, h: float, zaad: int) -> void:
	var w: Array = []
	Vorm.loof(w, 0, 0, 0, r, h, r, Palet.AARDE.slice(1, 5), {"zaad": zaad, "ruw": 0.75, "licht": -0.06})
	# een krans van losse kluitjes eromheen
	for i in 7:
		var a := TAU * i / 7.0 + zaad
		Vorm.ell(w, cos(a) * (r + 0.4), 0.6, sin(a) * (r + 0.4), 1.2, 1.3, 1.2, Palet.AARDE[2 + i % 2], {"e": 2.0})
	for q in w: if q["y"] >= 0: v.append(q)

# ------------------------------------------------------------------ van Knol

## Drie vliegers voor het feest, met knijpers aan een lijn tussen het kasje en de appelboom. waait (true): na het windlied dansen ze
## boven de lijn; beeld 0..3.
static func vliegers(p := {}) -> Art.Plaat:
	var waait: bool = p.get("waait", false)
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(76, 84, false, Image.FORMAT_RGBA8)
	var touw: Color = Palet.HOUT[5]
	var lijn := func(x: float) -> int:
		var t := x / 62.0
		return roundi(45.0 - 21.0 * t + 20.0 * t * (1.0 - t))
	for x in 63: img.set_pixel(x, lijn.call(x), touw)
	var kl := [[Palet.ROOD, Palet.GEEL], [Palet.BLAUW, Palet.ROZE], [Palet.LILA, Palet.GEEL]]
	for i in 3:
		var x0: int = [10, 29, 48][i]
		var y0: int = lijn.call(x0) + 1
		var golf: int = [0, 1, 0, -1][(k + i) % 4]
		if waait:
			x0 += 4
			y0 -= 23 + golf + [0, 4, 0][i] as int
			for j in 8: img.set_pixel(x0 - 4 + j / 2, lijn.call(x0 - 4) - j, touw)
		# staart
		for j in 11:
			var sx: int = [0, 0, 1, 1, 1, 0, 0, -1, -1, 0, 0][(j + (k * 3 if waait else 0)) % 11]
			var q := Vector2i(x0 + sx, y0 + 17 + j) if not waait else Vector2i(x0 - j, y0 + 16 + sx + j / 5)
			img.set_pixelv(q, touw)
			if j in [4, 9]:
				for e in [-2, -1, 1, 2]:
					var w := Vector2i(e, 0) if not waait else Vector2i(0, e)
					var u := q + w + (Vector2i(0, signi(e) * (absi(e) - 1)) if not waait else Vector2i(signi(e) * (absi(e) - 1), 0))
					img.set_pixelv(u, kl[i][int(j == 4)][2])
		for y in 17:
			var half := y if y < 6 else roundi((16 - y) * 0.6)
			half = mini(half, 6)
			for x in range(-half, half + 1):
				var a: Array = kl[i][0]
				var b: Array = kl[i][1]
				var c: Color
				if y < 6: c = a[2] if x < 0 else b[1]
				else: c = b[2] if x < 0 else a[1]
				if x == 0 or y == 6: c = c.darkened(0.22)
				if absi(x) == half or y == 0 or y == 16: c = a[4].lerp(touw, 0.3)
				img.set_pixel(x0 + x, y0 + y, c)
		if not waait: img.set_pixel(x0, y0 - 2, Palet.WITHOUT[0])
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 4, r.position.y - 78)

# ------------------------------------------------------------------ ver weg, en wat vliegt

## De molen op de heuvel, klein en licht. De wieken staan stil.
static func molentje(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 5.4, 6, Palet.BAKSTEEN[1], 5.0)
	Vorm.cil(v, 0, 6, 0, 6.4, 1, Palet.HOUT[1])
	Vorm.cil(v, 0, 7, 0, 4.6, 10, Palet.HOUT[1], 3.4)
	for q in v:
		var d := Vector2(q["x"], q["z"]).length()
		if q["y"] > 6 and (int(q["x"]) - int(q["z"]) + 40) % 3 == 0: q["k"] = Palet.HOUT[2]
		elif q["y"] < 6 and absi(q["z"]) < 2 and q["x"] > 3 and q["y"] < 5: q["k"] = Palet.MINT[3]
		elif q["y"] == 6 and d > 5.4: q["k"] = Palet.WITHOUT[0]
	Vorm.ell(v, 0, 17, 0, 4.4, 4.4, 4.4, Palet.DAKPAN[1], {"e": 2.2, "ymin": 17})
	Vorm.bx(v, 4, 17, 0, 2, 1, 1, Palet.HOUT[4])
	for i in 4:
		var h := 0.35 + i * PI / 2.0
		for j in range(1, 14):
			var y := 17 + sin(h) * j
			var z := cos(h) * j
			v.append({"x": 6, "y": roundi(y), "z": roundi(z), "k": Palet.HOUT[4]})
			if j > 3:
				for w in [1, 2]: v.append({"x": 6, "y": roundi(y + cos(h) * w), "z": roundi(z - sin(h) * w), "k": Palet.DAKPAN[1] if j > 11 else (Palet.WITHOUT[0] if j % 3 else Palet.HOUT[2])})
	return v

## Koolwitje: 2 beeldjes.
static func koolwit(p := {}) -> Art.Plaat:
	var eigen := {"x": Palet.WITHOUT[4]}
	if int(p.get("beeld", 0)) == 0: return Teken.vel(["ww....ww", "wwwxxwww", "wxwkkwxw", ".wwkkww.", ".Ww..wW."], eigen, -4, -3)
	return Teken.vel(["..w..w..", "..wxxw..", "..wkkw..", "..WkkW..", "........"], eigen, -4, -3)

static func bij(p := {}) -> Art.Plaat:
	if int(p.get("beeld", 0)) == 0: return Teken.vel([".cc..", "yKyK.", "yKyKk", "....."], {}, -2, -2)
	return Teken.vel([".....", "yKyK.", "yKyKk", ".cc.."], {}, -2, -2)

## Een lampje boven de deur van het kasje.
static func lampje(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 3, 0, 3, 1, 5, Palet.HOUT[4])
	Vorm.bx(v, 0, 0, 1, 2, 3, 3, Palet.LICHT_D)
	return v
