# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de koepel staat: de grote kijker op zijn voet, de zwengel, de kijkstoel, het trapje van boeken, het telraam, de beker, het laken over de kapstok, de katrollen,
## de lampjes langs het tandwiel en het klokje. Bijna alles is rond en glad: zie smeed.gd.
const Smeed := preload("res://plekken/koepel/smeed.gd")
const Schil := preload("res://plekken/koepel/schil.gd")
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")

static func tabel() -> Dictionary:
	return {"spleet": Schil.spleet, "ster": Schil.ster, "kijker": kijker, "voet": voet, "voetvorm": voetvorm, "zwengel": zwengel, "kaartje": kaartje, "stoel": stoel, "stoelvorm": stoelvorm, "boekentrap": boekentrap,
		"telraam": telraam, "tafeltje": tafeltje, "beker": beker, "spook": spook, "spookvorm": spookvorm, "katrol": katrol, "lampjes": lampjes, "klokje": klokje, "lantaarn": lantaarn,
		"kaartenmand": kaartenmand, "leeg": leeg}

const K := [Color("#FFEDB8"), Color("#FBD07E"), Color("#E9AE58"), Color("#C98A44"), Color("#9C6638"), Color("#74492F")]      ## koper
const KD := [Color("#E9AE58"), Color("#C98A44"), Color("#9C6638"), Color("#74492F"), Color("#573A2E")]
const BL := [Color("#C6E4F6"), Color("#93C6EA"), Color("#689FD6"), Color("#4B7EBB"), Color("#3B639A"), Color("#304D7E")]      ## het blauw van de kijker
const BD := [Color("#93C6EA"), Color("#689FD6"), Color("#4B7EBB"), Color("#3B639A"), Color("#304D7E")]
const HO := [Color("#F1D6AA"), Color("#E2C094"), Color("#D0A87A"), Color("#B98F62"), Color("#9A7450"), Color("#7A5B45")]
const HD := [Color("#C99A68"), Color("#B08055"), Color("#926748"), Color("#75503F"), Color("#5A3E3A")]
const LI := [Color("#F0E6FA"), Color("#DACBF0"), Color("#BEAADF"), Color("#9F8AC8"), Color("#806EAB"), Color("#66588C")]
const WI := [Color("#FFFDF6"), Color("#F7F0E6"), Color("#E6DDE2"), Color("#CDC2D6"), Color("#AFA4C2")]
const RO := [Color("#F9B9A8"), Color("#EF937F"), Color("#DE6F62"), Color("#BE5555"), Color("#964650")]
const INKT := Color("#4A3F47")

static func leeg(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

# ------------------------------------------------------------------ de kijker

const SPIL := 33.0
## [hoek omhoog, draai naar rechts achter]: scheef, drie beeldjes ertussen, goed
const STAND := [[-17.0, -12.0], [0.0, 2.0], [18.0, 14.0], [35.0, 26.0], [48.0, 35.0]]
const VOORKANT := 48.0
const STAART := 34.0

## p: stand 0..4, heel (alle drie de delen erin), glim (het glas blinkt), deel ("wiel" "touw" "glas": alleen dat, met de rest er onzichtbaar voor)
static func kijker(p := {}) -> Art.Plaat:
	var s := Smeed.new()
	var st: Array = STAND[p.get("stand", 0)]
	var h := deg_to_rad(st[0])
	var a := deg_to_rad(st[1])
	var d := Vector3(cos(h) * cos(a), sin(h), -cos(h) * sin(a))
	var zij := Vector3(sin(a), 0, cos(a))                                 # naar de kijker toe
	var op := zij.cross(d) if zij.cross(d).y > 0 else d.cross(zij)
	var c := Vector3(0, SPIL, 0)
	var heel: bool = p.get("heel", false)
	var deel: String = p.get("deel", "")
	s.deel = "lijf"
	s.zon = Vector3(0.24, 0.74, -0.20)
	# de vork waar hij in hangt; die draait mee
	s.buis(Vector3(0, 17, 0), Vector3(0, 20, 0), 8.5, 8.5, K)
	s.buis(-zij * 12.0 + Vector3(0, 21, 0), zij * 12.0 + Vector3(0, 21, 0), 2.6, 2.6, HO)
	for k: float in [-1.0, 1.0]:
		s.buis(zij * k * 11.5 + Vector3(0, 20, 0), zij * k * 11.5 + Vector3(0, SPIL, 0), 2.8, 2.4, HO)
		s.schijf(c + zij * k * 11.5, zij, 5.0, 3.0, func(u: float, v: float): return KD if Vector2(u, v).length() < 3.4 and Vector2(u, v).length() > 2.6 else K)
	# de buis
	var stuk := func(van: float, tot: float, ra: float, rb: float, kl, op_ := {}) -> void: s.buis(c + d * van, c + d * tot, ra, rb, kl, op_)
	stuk.call(-STAART, -STAART + 3.0, 3.6, 3.6, KD)
	stuk.call(-STAART + 3.0, -26.0, 2.8, 2.8, K)
	stuk.call(-26.0, -14.0, 4.6, 5.0, BD)
	stuk.call(-26.5, -24.0, 5.4, 5.4, K)
	stuk.call(-14.0, -12.0, 8.6, 8.6, K)
	var lak := func(van: float, tot: float, r: float) -> Callable:         # blauwe lak met gouden sterretjes
		return func(t: float, ho: float) -> Array:
			var x := lerpf(van, tot, t)
			for q: Array in [[-8.0, 0.4], [8.5, 0.0], [14.0, 0.8], [20.0, 0.3], [32.0, 0.75], [38.0, 0.1]]:
				var u: float = x - q[0]
				var w: float = wrapf(ho - q[1], -PI / 4.0, PI / 4.0) * r          # viermaal rondom, dan zie je er altijd een paar
				if Vector2(u, w).length() < 1.75 + 0.95 * cos(atan2(w, u) * 5.0): return [K[0], K[0], K[1], K[1]]
			return BL
	stuk.call(-12.0, 24.0, 7.6, 7.9, lak.call(-12.0, 24.0, 7.8))
	stuk.call(-4.0, -1.5, 8.6, 8.6, K)
	stuk.call(1.5, 4.0, 8.6, 8.6, K)
	stuk.call(24.0, 27.0, 9.8, 9.8, K)
	stuk.call(27.0, 43.0, 9.2, 9.6, lak.call(27.0, 43.0, 9.4))
	var glim: bool = p.get("glim", false)
	var glas := func(z: float, _e: int, w: Vector3):
		if z > 0.84: return [K[0], K[1], K[2]]
		var hoog := w.dot(op)
		var links := w.dot(zij)
		if glim and absf(hoog - links * 0.6 - 1.0) < 2.2: return [Color.WHITE, Color.WHITE]
		if Vector2(hoog - 4.0, links + 1.5).length() < 1.7 or glim and z < 0.5: return [Color("#FFFFFF"), Color("#FFFFFF")]
		return [Color("#D8F3F6"), Color("#D8F3F6")] if hoog > 1.5 + absf(links) * 0.3 else [Color("#A7DDEA"), Color("#A7DDEA")]
	var gat := func(z: float, _e: int, w: Vector3):
		if z > 0.84: return [K[1], K[2], K[3]]
		return [Color("#1E1B33"), Color("#1E1B33")] if z < 0.62 or w.dot(op) > 0.0 else [Color("#34305A"), Color("#34305A")]
	var in_glas := heel or deel == "glas"
	if in_glas: s.deel = "glas"
	stuk.call(VOORKANT - 0.6, VOORKANT, 11.0, 11.0, K, {"kap": glas if in_glas else gat})
	s.deel = "lijf"
	stuk.call(43.0, VOORKANT - 0.6, 11.0, 11.0, K)
	# het zoekertje
	s.buis(c + d * 2.0 + op * 11.4, c + d * 20.0 + op * 11.4, 2.0, 2.4, func(t: float, _h: float) -> Array: return K if t < 0.14 or t > 0.84 else RO)
	for x: float in [6.0, 15.0]: s.buis(c + d * x + op * 7.0, c + d * x + op * 10.4, 1.0, 1.0, KD)
	# de as waar het wiel op hoort, en de katrol waar het touw door hoort
	var naaf := c + zij * 13.0
	s.buis(naaf, naaf + zij * 5.0, 1.7, 1.7, RO)
	var kat := c + d * 17.0 + zij * 12.0 - op * 1.0
	s.buis(c + d * 17.0 + zij * 6.0, kat, 1.5, 1.5, KD)
	s.schijf(kat, zij, 5.0, 2.4, func(u: float, v: float):
		var z := Vector2(u, v).length()
		return K if z < 1.5 else (HD if z < 3.6 else HO))
	if heel or deel == "wiel":
		s.deel = "wiel"
		s.schijf(naaf + zij * 2.4, zij, 12.0, 2.6, Smeed.tandwiel(12.0, 11, 5, h * 2.0, [K[0], K[1], K[2], K[3]], RO), {"vlak": 0.45})
	if heel or deel == "touw":
		s.deel = "touw"
		var haak := kat + zij * 1.8
		var TW := [Color("#FFFDF6"), Color("#F8E4BD"), Color("#D9A96A"), Color("#B9814F")]
		s.schijf(haak, zij, 4.4, 1.2, func(u: float, v: float): return TW if Vector2(u, v).length() > 2.9 else null)
		s.touw(haak + op * 4.0, naaf + zij * 3.0 + op * 3.0 - d * 2.0, 1.0, TW)
		var eind := haak + d * 4.0 - Vector3(0, 9, 0)
		s.touw(haak + d * 4.0, eind, 1.0, TW)
		s.bol(eind - Vector3(0, 1.6, 0), Vector3(2.0, 2.4, 2.0), RO)
	return s.plaat([deel] if deel != "" else [])

## De ronde voet: een houten trommel met koperen banden, en een zuil.
static func voet(_p := {}) -> Art.Plaat:
	var s := Smeed.new()
	s.buis(Vector3(0, 0, 0), Vector3(0, 2.5, 0), 16.0, 16.0, K)
	s.buis(Vector3(0, 2.5, 0), Vector3(0, 8, 0), 14.6, 14.0, func(t: float, h: float) -> Array: return HD if fposmod(h * 14.0, 5.5) < 0.8 and t < 1.0 else HO)
	s.buis(Vector3(0, 8, 0), Vector3(0, 9.4, 0), 14.8, 14.8, K)
	s.buis(Vector3(0, 9, 0), Vector3(0, 18, 0), 8.6, 6.4, func(t: float, h: float) -> Array: return KD if fposmod(h * 7.0, 4.4) < 0.7 and t < 1.0 else HO)
	s.buis(Vector3(0, 11, 0), Vector3(0, 12.4, 0), 8.8, 8.6, K)
	for i in 14:
		var a := i * TAU / 14.0
		s.bol(Vector3(cos(a) * 12.6, 9.4, sin(a) * 12.6), Vector3(0.9, 0.7, 0.9), KD)
	return s.plaat()

static func voetvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 15.0, 8, HO[2])
	return v

## De zwengel op de voet: een koperen wiel met een houten handvat. beeld 0..5 = een zesde slag verder.
static func zwengel(p := {}) -> Art.Plaat:
	var s := Smeed.new()
	var a: float = int(p.get("beeld", 0)) * TAU / 6.0 + 0.6
	var n := Vector3(0.80, 0, 0.60)
	var c := Vector3(0, 0, 0)
	s.buis(c - n * 7.0, c + n * 3.5, 1.8, 1.8, KD)
	s.schijf(c + n * 1.5, n, 7.4, 2.2, func(u: float, v: float):
		var z := Vector2(u, v).length()
		if z > 5.6: return K
		if z < 2.0: return RO
		return KD if absf(sin(wrapf(atan2(v, u) - a, -PI / 3.0, PI / 3.0))) * z < 1.0 else null)
	var dw := Vector3.UP.cross(n)
	var h := c + n * 2.6 + (dw * cos(a) + n.cross(dw) * sin(a)) * 6.4
	s.buis(h, h + n * 5.0, 1.3, 1.7, RO)
	s.bol(h + n * 5.4, Vector3(1.9, 1.9, 1.9), RO)
	return s.plaat()

## Een kaartje aan een touwtje.
static func kaartje(_p := {}) -> Art.Plaat:
	return Teken.vel([".......kk.......", "......k..k......", ".....k....k.....", "...kkkkkkkkkk...", "..kwwwwwwwwwwk..", ".kwwwwwoowwwwwk.", ".kwwwwwoowwwwwk.", ".kwwwwwwwwwwwwk.", ".kweeeeweeeeewk.", ".kwwwwwwwwwwwwk.", ".kweeweeeeeewwk.", ".kwwwwwwwwwwwwk.", ".kweeeeeweeewwk.", ".kwwwwwwwwwwwwk.", ".kweeeewwwwwwwk.", ".kWWWWWWWWWWWWk.", "..kkkkkkkkkkkk.."], {"k": Color("#74492F"), "e": Color("#8A7480"), "o": Color("#DE6F62")}, -7, 0)

# ------------------------------------------------------------------ de kijkstoel

## Een ronde stoel op wieltjes. beeld 0..7 = een achtste slag gedraaid; 8 = duizelig scheef
static func stoel(p := {}) -> Art.Plaat:
	var s := Smeed.new()
	var k: int = p.get("beeld", 0)
	var a := deg_to_rad(18.0 + k * 45.0) if k < 8 else deg_to_rad(18.0)
	var scheef := Vector3(1.6, 0, 0) if k == 8 else Vector3.ZERO
	for i in 5:
		var b := a + i * TAU / 5.0
		var v := Vector3(cos(b) * 8.0, 2.6, sin(b) * 8.0)
		s.buis(Vector3(0, 4, 0), v, 1.3, 1.0, KD)
		s.bol(v - Vector3(0, 1.2, 0), Vector3(1.5, 1.5, 1.5), HD)
	s.buis(Vector3(0, 3, 0), Vector3(0, 10, 0) + scheef * 0.5, 1.5, 1.5, K)
	s.buis(Vector3(0, 9, 0) + scheef * 0.5, Vector3(0, 10.6, 0) + scheef * 0.5, 7.6, 7.6, HO)
	s.bol(Vector3(0, 11.6, 0) + scheef * 0.6, Vector3(7.6, 2.6, 7.6), LI)
	var n := Vector3(cos(a), 0.10, sin(a))
	var m := Vector3(0, 22, 0) - Vector3(cos(a), 0, sin(a)) * 7.8 + scheef * 1.6
	for z: float in [-1.0, 1.0]:
		var zij := Vector3(-sin(a), 0, cos(a)) * z * 3.6
		s.buis(Vector3(0, 9.5, 0) - Vector3(cos(a), 0, sin(a)) * 6.6 + zij, m + zij - Vector3(0, 4, 0), 0.9, 0.9, KD)
	s.schijf(m, n, 8.0, 2.4, func(u: float, v: float):                        # de rug is een kussen met een maan erin
		var q := pow(absf(u) / 7.4, 3.0) + pow(absf(v) / 6.4, 3.0)
		if q > 1.0: return null
		if q > 0.72: return HO
		if Vector2(u, v).length() < 3.4 and Vector2(u - 1.5, v + 0.8).length() > 2.8: return [K[0], K[1], K[1]]
		return LI)
	var pl := s.plaat()
	return pl

static func stoelvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 8.0, 12, HO[2])
	return v

# ------------------------------------------------------------------ het trapje van boeken

const BOEKRIJ := [[RO, 0], [LI, 1], [BL, 2]]

## Vier treden van dikke boeken naar het kijkgat. 0 gewoon, 1 oogjes open, 2 het bovenste boek klapt op, 3 en 4 ze zakken in en veren terug
static func boekentrap(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var MI := [Palet.MINT[1], Palet.MINT[2], Palet.MINT[3], Palet.MINT[4]]
	var GE := [Palet.GEEL[1], Palet.GEEL[2], Palet.GEEL[3], Palet.GEEL[4]]
	var RZ := [Palet.ROZE[1], Palet.ROZE[2], Palet.ROZE[3], Palet.ROZE[4]]
	var boek := func(x: int, y: int, z: int, b: int, h: int, d: int, rij: Array) -> void:
		Vorm.bx(v, x, y, z, b, h, d, WI[1])
		Vorm.bx(v, x, y, z, b, 1, d, rij[2])
		Vorm.bx(v, x, y + h - 1, z, b, 1, d, rij[1])
		Vorm.bx(v, x + b - 1, y, z, 1, h, d, rij[2])                        # de rug kijkt naar rechts
		Vorm.verf(v, x + b - 1, x + b - 1, y, y + h - 1, z + 2, z + 2, K[1])
		Vorm.verf(v, x + b - 1, x + b - 1, y, y + h - 1, z + d - 3, z + d - 3, K[1])
	var zak: int = [0, 0, 0, 1, 0][k]
	var rijen := [[[-9, 9], [RO, MI, LI, GE]], [[-2, 7], [BL, MI, RZ]], [[4, 7], [LI, RO]], [[10, 6], [MI]]]
	# van hoog (links achter) naar laag (rechts voor)
	for t in 4:
		var x: int = rijen[t][0][0]
		var y := 0
		var stapel: Array = rijen[t][1]
		for i in stapel.size():
			var hoog := 3 - (zak if i == stapel.size() - 1 else 0)
			boek.call(x, y, -6 + (i * 5 + t) % 3 - 1, rijen[t][0][1], hoog, 13, stapel[i])
			y += hoog
	if k == 2:                                                             # het bovenste boek gaat open
		for i in 7: Vorm.bx(v, -8, 12 + i, -6, 1, 1, 13, WI[0] if i < 6 else GE[1])
		for i in 7: Vorm.bx(v, -9, 12 + i, -6, 1, 1, 13, GE[2])
	if k in [1, 3, 4]:                                                     # de rug van het bovenste boek kijkt je aan
		for z: int in [-4, 1]: Vorm.verf(v, -1, -1, 10 - zak, 10 if k != 3 else 9, z, z, INKT)
		Vorm.verf(v, -1, -1, 9 - zak, 9 - zak, -2, -1, INKT if k != 1 else Palet.ROOD[3])
	return v

# ------------------------------------------------------------------ het telraam

const KRALEN := [["R", "B", "Y", "R"], ["L", "M", "R", "B"], ["Y", "L", "M"]]
## beeld 0 = elf kralen links; 1 en 2 = ze schuiven; 3 = een nieuwe kraal komt eraan, 4 = twaalf
static func telraam(p := {}) -> Art.Plaat:
	var s := Smeed.new()
	var k: int = p.get("beeld", 0)
	var kl := {"R": RO, "B": BL, "Y": [K[0], K[1], K[2], K[3]], "L": LI, "M": Palet.MINT.slice(1, 6), "G": [Color("#FFF6CC"), Color("#FFE48A"), Color("#FBD673"), Color("#EDB952")]}
	# het raam loopt langs x, dus het kijkt naar linksvoor; pootjes
	for x: float in [-11.0, 11.0]:
		s.buis(Vector3(x, 0, 0), Vector3(x, 25, 0), 1.5, 1.5, HO)
		s.buis(Vector3(x, 1.2, -4), Vector3(x, 1.2, 4), 1.3, 1.3, HD)
		s.bol(Vector3(x, 26, 0), Vector3(1.9, 1.9, 1.9), K)
	for y: float in [3.5, 24.0]: s.buis(Vector3(-11, y, 0), Vector3(11, y, 0), 1.3, 1.3, HO)
	for r in 3:
		var y := 20.0 - r * 6.0
		s.buis(Vector3(-11, y, 0), Vector3(11, y, 0), 0.5, 0.5, KD)
		var rij: Array = KRALEN[r].duplicate()
		if r == 2 and k >= 3: rij.append("G")
		for i in rij.size():
			var x := -7.6 + i * 4.6
			if k == 1 and (i + r) % 2 == 0 and i == rij.size() - 1: x += 2.2
			if k == 2 and i >= rij.size() - 2: x += 2.0
			if k == 3 and r == 2 and i == 3: x = 9.0
			s.bol(Vector3(x, y, 0), Vector3(2.3, 2.7, 2.3), kl[rij[i]])
	return s.plaat()

# ------------------------------------------------------------------ het tafeltje met de beker

static func tafeltje(_p := {}) -> Array:
	var v: Array = []
	for q in [[-8, -8], [7, -8], [-8, 7], [7, 7]]: Vorm.bx(v, q[0], 0, q[1], 2, 11, 2, HD[1])
	Vorm.bx(v, -8, 3, -8, 17, 1, 17, HD[0])
	Vorm.bx(v, -9, 11, -9, 19, 2, 19, HO[2])
	Vorm.bx(v, -9, 12, -9, 19, 1, 19, HO[1])
	for i in 3: Vorm.bx(v, -6 + i * 4, 4, -7, 3, 3, 15, [WI[1], LI[1], WI[1]][i])            # rollen kaart op de onderste plank
	for i in 3: Vorm.verf(v, -6 + i * 4, -4 + i * 4, 4, 6, 7, 7, [HO[4], LI[3], HO[4]][i])
	return v

## Een dikke beker met een dekentje om. 0 stil, 1 en 2 hij rilt, 3 tot 5 er komt een dampje af en hij bloost
static func beker(p := {}) -> Art.Plaat:
	var s := Smeed.new()
	var k: int = p.get("beeld", 0)
	var x: Vector3 = Vector3([0.0, -0.6, 0.6, 0.0, 0.0, 0.0][k], 0, [0.0, 0.6, -0.6, 0.0, 0.0, 0.0][k])
	s.schijf(x + Vector3(5.4, 6.2, -5.4), Vector3(1, 0, 1), 4.0, 1.8, func(u: float, v: float): return WI if Vector2(u, v).length() > 2.0 else null)
	s.buis(x, x + Vector3(0, 12, 0), 5.6, 6.0, WI, {"kap": func(z: float, _e: int, _w: Vector3): return WI if z > 0.82 else [Color("#9C6B52"), Color("#83553F")]})
	s.buis(x + Vector3(0, 0.6, 0), x + Vector3(0, 6.6, 0), 6.9, 6.6, func(t: float, h: float) -> Array:
		if t > 0.86 or t < 0.12: return [LI[0], LI[1], LI[2]]
		return LI if fposmod(h * 6.0 + int(t * 6.0) % 2 * 1.5, 3.0) < 1.5 else [LI[1], LI[2], LI[3], LI[4]])
	var pl := s.plaat()
	# het snoetje, in pixels
	var img := Image.create_empty(pl.img.get_width(), pl.img.get_height() + 16, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(0, 16))
	var o := Vector2i(-pl.dx + roundi((x.x - x.z) * 2.0), -pl.dy + 16)
	var zet := func(q: Array, c: Color) -> void: for w: Array in q: img.set_pixel(o.x + w[0], o.y + w[1], c)
	if k < 3: zet.call([[-4, -11], [-4, -10], [4, -11], [4, -10], [-1, -8], [0, -9], [1, -8]], INKT)
	else:
		zet.call([[-5, -10], [-4, -11], [-3, -10], [3, -10], [4, -11], [5, -10], [-1, -9], [0, -8], [1, -9]], INKT)
		zet.call([[-7, -9], [-6, -9], [6, -9], [7, -9]], Color("#F3A9BA"))
		for d: Array in [[-3, 0], [3, 2]]:
			for j in 15:
				var h := j + (k - 3) * 2
				if h > 19: continue
				var xx: int = d[0] + roundi(sin((h + d[1]) * 0.75) * 1.8)
				zet.call([[xx, -29 - h]], Color("#FFFDF6") if j < 9 else Color("#DCD3DF"))
				if j % 5 < 3 and j < 11: zet.call([[xx + 1, -29 - h]], Color("#EDE5EA"))
	return Art.Plaat.new(img, pl.dx, pl.dy - 16)

# ------------------------------------------------------------------ het spook

## Een laken over een kapstok. 0 hangt, 1 bolt op, 2 en 3 Boe! met de armen omhoog, 4 zakt in en slaapt half
static func spook(p := {}) -> Art.Plaat:
	var s := Smeed.new()
	s.glans = false
	var k: int = p.get("beeld", 0)
	var hoog: float = [27.0, 28.5, 30.0, 29.0, 25.5][k]
	for q: Array in [[-6, 2], [5, 4], [2, -6]]: s.buis(Vector3(q[0], 0.8, q[1]), Vector3(0, 3, 0), 1.0, 1.2, HD)
	s.buis(Vector3(0, 2, 0), Vector3(0, 8, 0), 1.2, 1.2, HD)
	var zoom := func(t: float, h: float):
		if t < 0.10 + 0.05 * sin(h * 6.0 + k): return null
		return WI if sin(h * 6.0 + k) > -0.35 or t > 0.75 else WI.slice(1)
	s.buis(Vector3(0, 4, 0), Vector3(0, hoog - 6.0, 0), [7.8, 8.6, 9.2, 9.2, 8.4][k], 4.6, zoom)
	s.bol(Vector3(0, hoog - 5.4, 0), Vector3(5.6, 5.8, 5.6), WI)
	var dw := Vector3(1, 0, -1).normalized()                                # opzij in beeld
	for z: float in [-1.0, 1.0]:                                             # de haken van de kapstok steken als armpjes uit
		var van := dw * z * 4.0 + Vector3(0, hoog - 11.0, 0)
		var naar: Vector3 = dw * z * [7.4, 8.4, 10.6, 10.0, 7.0][k] + Vector3(0, hoog + [-12.0, -10.0, -3.0, -4.5, -15.0][k], 0)
		s.buis(van, naar, 3.0, 2.0, WI)
		s.bol(naar, Vector3(2.3, 2.3, 2.3), WI)
	var pl := s.plaat()
	var o := Vector2i(-pl.dx, -pl.dy - roundi(2.0 * (hoog - 5.4)))
	var zet := func(q: Array, c: Color) -> void: for w: Array in q: pl.img.set_pixel(o.x + w[0], o.y + w[1], c)
	var D := Color("#4F466B")
	if k == 4: zet.call([[-5, 2], [-4, 3], [-3, 2], [3, 2], [4, 3], [5, 2]], D)
	else: for x: int in [-5, 3]: for y in range(-1, 3): zet.call([[x, y], [x + 1, y]] + ([[x + 2, y]] if y in [0, 1] else []), D)
	if k in [2, 3]: for y in range(5, 9): zet.call([[-1, y], [0, y], [1, y]] + ([[-2, y], [2, y]] if y in [6, 7] else []), D)
	elif k == 1: zet.call([[-1, 6], [0, 6], [1, 6]], D)
	zet.call([[-7, 4], [-6, 4], [6, 4], [7, 4]], Color("#F3C3CF"))
	return pl

static func spookvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 7.0, 20, WI[2])
	return v

# ------------------------------------------------------------------ de katrollen aan het dak

## Twee katrollen aan een balkje, met een touw en een zak zand. beeld 0 1 2 = ze draaien en de zak zakt; 3 = de zak schiet omhoog, 4 = hij valt een stuk
static func katrol(p := {}) -> Art.Plaat:
	var s := Smeed.new()
	var k: int = p.get("beeld", 0)
	var n := Vector3(1, 0, 1).normalized()                                     # recht naar voren
	var dw := Vector3(1, 0, -1).normalized()
	var zak: float = [0.0, -2.0, -1.0, 7.0, -5.0][k]
	var draai: float = [0.0, 0.5, 1.0, 1.9, 2.6][k]
	var wiel := func(c: Vector3, r: float, h: float) -> void:
		s.touw(c + Vector3(0, r + 1.0, 0), c + Vector3(0, r + 48.0, 0), 0.7)
		s.schijf(c, n, r, 3.0, func(u: float, v: float):
			var z := Vector2(u, v).length()
			if z < 1.5: return RO
			if z > r - 1.3: return K
			return HD.slice(1) if absf(sin(wrapf(atan2(v, u) + h, -PI / 3.0, PI / 3.0))) * z > 1.0 else K.slice(1))
		s.buis(c + n * 2.0, c + n * 2.0 + Vector3(0, r + 1.0, 0), 1.0, 1.0, HO)
		s.bol(c + n * 1.0 + Vector3(0, r + 1.6, 0), Vector3(1.8, 1.8, 1.8), K)
	var a := dw * -6.0 + Vector3(0, 4, 0)
	var b := dw * 6.5 + Vector3(0, -3, 0)
	wiel.call(a, 5.4, draai)
	wiel.call(b, 4.2, -draai)
	var v := n * 2.2
	s.touw(a - dw * 5.0 + v, a - dw * 5.0 + v - Vector3(0, 30 + zak, 0), 0.8)
	s.touw(a + dw * 4.6 + v + Vector3(0, 2, 0), b - dw * 3.8 + v + Vector3(0, 1, 0), 0.8)
	s.touw(b + dw * 3.9 + v, b + dw * 3.9 + v - Vector3(0, 18 - zak, 0), 0.8)
	var z := b + dw * 3.9 + v - Vector3(0, 21 - zak, 0)
	s.bol(z - Vector3(0, 2, 0), Vector3(4.0, 4.6, 4.0), HO)
	s.buis(z + Vector3(0, 1.6, 0), z + Vector3(0, 3.4, 0), 1.6, 2.4, RO)
	s.bol(a - dw * 5.0 + v - Vector3(0, 30 + zak, 0), Vector3(1.5, 2.2, 1.5), RO)
	return s.plaat()

# ------------------------------------------------------------------ lampjes, klok, hanglamp, mand

## Een rij lampjes onder het tandwiel, op de ribben. Plat, in pixels van de plaat; ze twinkelen om de beurt.
static func lampjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 200, false, Image.FORMAT_RGBA8)
	for i in Schil.BOLLEN.size():
		var q := Schil.pix(Schil.wand(Schil.BOLLEN[i], Schil.BOLHOOG, Schil.R - 1.5))
		var fel := (i * 2 + k) % 4 != 0
		for y in range(-13, 14):
			for x in range(-13, 14):
				var z := Vector2(x, y).length()
				if q.x + x < 0 or q.x + x >= 270: continue
				if z > 5.0 and z < (12.5 if fel else 9.0) and (x + y) % 2 == 0 and y > -5: img.set_pixel(q.x + x, q.y + y, Color(1.0, 0.86, 0.52, 0.34 if z < 7.0 else 0.18))
				if z < 4.0: img.set_pixel(q.x + x, q.y + y, Color("#FFFDEC") if Vector2(x - 0.6, y + 0.6).length() < (3.0 if fel else 1.6) else Color("#FFD27A"))
				elif z < 5.0: img.set_pixel(q.x + x, q.y + y, Color("#9C6638"))
		for y in range(-9, -3): for x in range(-2, 3): if q.x + x >= 0 and q.x + x < 270: img.set_pixel(q.x + x, q.y + y, K[1] if x == 1 else (K[4] if absi(x) == 2 else K[2]))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 135, r.position.y - 96)

## Een rond klokje met een slinger, plat aan de wand. beeld 0..3
static func klokje(p := {}) -> Art.Plaat:
	var s := Smeed.new()
	var k: int = p.get("beeld", 0)
	var n := Vector3(0.15, 0, 1.0).normalized()
	var u := Vector3.UP.cross(n)
	var a: float = [-0.42, 0.0, 0.42, 0.0][k]
	var eind := Vector3(0, -5, 0) + (u * sin(a) - Vector3.UP * cos(a)) * 11.0
	s.blok(Vector3(-6, -17, -3), Vector3(12, 2, 2), HD)
	s.buis(Vector3(0, -5, 0), eind, 0.6, 0.6, K)
	s.schijf(eind, n, 2.8, 1.2, K)
	s.schijf(Vector3.ZERO, n, 7.6, 3.0, func(x: float, y: float):
		var z := Vector2(x, y).length()
		if z > 5.9: return HO
		if z > 5.2: return KD
		if absf(x) < 0.55 and y > -0.4 and y < 3.8 or absf(y) < 0.55 and x > -0.4 and x < 2.8: return [INKT, INKT]
		return [WI[0], WI[1], WI[1]])
	s.bol(Vector3(0, 8.4, 0), Vector3(2.0, 1.6, 2.0), K)
	return s.plaat()

## Een koperen lantaarn op de vloer, met een vlammetje. beeld 0..3
static func lantaarn(p := {}) -> Art.Plaat:
	var s := Smeed.new()
	var k: int = p.get("beeld", 0)
	s.buis(Vector3(0, 0, 0), Vector3(0, 2, 0), 6.0, 5.4, K)
	s.glans = false
	s.buis(Vector3(0, 2, 0), Vector3(0, 11, 0), 4.6, 4.6, func(t: float, h: float) -> Array:
		if fposmod(h + 0.11, PI / 2.0) < 0.22: return KD
		var y := t * 9.0 - 3.6
		var u := absf(wrapf(h + 0.785, -PI, PI))
		return [Color("#FFFDF0"), Color("#FFFDF0")] if y * y / 14.0 + u * u * (9.0 if k % 2 else 7.0) < 1.0 else ([Color("#FFE48A"), Color("#FFE48A")] if t < 0.8 else [Color("#FFC765"), Color("#FFC765")]))
	s.glans = true
	s.buis(Vector3(0, 11, 0), Vector3(0, 14, 0), 5.8, 2.2, K)
	s.bol(Vector3(0, 15, 0), Vector3(1.6, 1.4, 1.6), K)
	for i in 9:
		var a := PI * i / 9.0
		var b := PI * (i + 1) / 9.0
		var dw := Vector3(1, 0, -1).normalized()
		s.buis(dw * cos(a) * 4.0 + Vector3(0, 15.5 + sin(a) * 5.0, 0), dw * cos(b) * 4.0 + Vector3(0, 15.5 + sin(b) * 5.0, 0), 0.6, 0.6, KD)
	return s.plaat()

## Vooraan: een mand met opgerolde sterrenkaarten, met een strik eromheen.
static func kaartenmand(_p := {}) -> Art.Plaat:
	var s := Smeed.new()
	var perk := [Color("#FFF3D2"), Color("#F5DEB0"), Color("#E3C28C"), Color("#C79F6E")]
	for q: Array in [[-3, -3, 27, -4, 0, perk, RO], [3, -2, 32, 3, -3, BD, [K[0], K[1], K[2]]], [-2, 3, 25, -5, 4, BD, RO], [3, 3, 23, 7, 2, perk, LI]]:
		var rol: Array = q[5]
		var lint: Array = q[6]
		var kaart := func(t: float, h: float) -> Array:
			if absf(t - 0.80) < 0.055: return lint
			if t > 0.97: return rol.slice(1)
			return [K[0], K[1]] if rol == BD and (absf(t - 0.6) < 0.035 and absf(sin(h * 1.5)) < 0.2 or absf(t - 0.92) < 0.03 and absf(sin(h * 1.5 + 1.0)) < 0.2) else rol
		s.buis(Vector3(q[0], 4, q[1]), Vector3(q[0] + q[3], q[2], q[1] + q[4]), 2.3, 2.3, kaart, {"kap": func(z: float, _e: int, _w: Vector3): return rol.slice(2) if z > 0.45 and z < 0.7 or z < 0.2 else rol})
	s.buis(Vector3(0, 0, 0), Vector3(0, 13, 0), 7.4, 9.0, func(t: float, h: float) -> Array:
		if t > 0.88: return HO
		return HO if (int(t * 6.0) + int(floorf((h + PI) * 3.4))) % 2 else HD, {"kap": HD.slice(2)})
	return s.plaat()
