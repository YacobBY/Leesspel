# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er bij een jaargetijde hoort: bloemen voor de lente, paddenstoelen en bladerhopen voor de herfst, sneeuw en dorre stengels voor de winter.
## kern/jaargetijde.gd zet ze op de plek van zomerbloemen; je mag ze ook zelf neerzetten (in plekken/<id>/jaargetijden.gd).
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Bomen := preload("res://voorwerpen/bomen.gd")
const Natuur := preload("res://voorwerpen/natuur.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const STEEL := [Color("#8ABF74"), Color("#6FA76B"), Color("#578C63")]
const DOR := [Color("#E3D0B0"), Color("#CDB491"), Color("#AF9678"), Color("#8F7968")]

static func tabel() -> Dictionary:
	return {"narcissen": narcissen, "druifjes": druifjes, "krokussen": krokussen, "heide": heide, "asterpol": asterpol, "bladerhoop": bladerhoop,
		"sneeuwpol": sneeuwpol, "sneeuwhoop": sneeuwhoop, "dorre_zonnebloemen": dorre_zonnebloemen,
		"bloemkrans": bloemkrans, "lentebak": lentebak, "bloesemkuip": bloesemkuip, "bloesemboom": bloesemboom, "pompoenhoop": pompoenhoop, "tulpenkisten": tulpenkisten}

## Bosje narcissen die naar rechts kijken. n, straal (6), zaad.
static func narcissen(p := {}) -> Array:
	return Bomen._bloemen(p, p.get("n", 8), p.get("straal", 6.0), func(v, x, z, r):
		var h: int = 5 + r % 3
		var geel: bool = r % 3 != 0
		Vorm.bx(v, x, 0, z, 1, h, 1, STEEL[1])
		Vorm.bx(v, x + 1, 0, z, 1, 4, 1, STEEL[0])
		Vorm.bx(v, x, 0, z + 1, 1, 3, 1, STEEL[2])
		Vorm.bx(v, x, h, z - 1, 1, 3, 3, Palet.GEEL[1] if geel else Palet.WITHOUT[0])
		Vorm.bx(v, x + 1, h + 1, z, 1, 1, 1, Palet.HERFST[2] if not geel else Palet.GEEL[3]))

## Blauwe druifjes. n, zaad.
static func druifjes(p := {}) -> Array:
	return Bomen._bloemen(p, p.get("n", 14), 5.0, func(v, x, z, r):
		var h: int = 3 + r % 2
		Vorm.bx(v, x, 0, z, 1, h, 1, STEEL[r % 3])
		Vorm.bx(v, x, h, z, 1, 3, 1, Palet.BLAUW[2])
		Vorm.bx(v, x + 1, h, z, 1, 1, 1, Palet.BLAUW[3])
		Vorm.bx(v, x, h, z + 1, 1, 1, 1, Palet.LILA[4]))

## Krokussen, paars, geel en wit. n, zaad.
static func krokussen(p := {}) -> Array:
	return Bomen._bloemen(p, p.get("n", 9), 5.0, func(v, x, z, r):
		var rij: Array = [Palet.LILA, Palet.GEEL, Palet.WITHOUT, Palet.LILA][r % 4]
		Vorm.bx(v, x, 0, z, 1, 1, 1, STEEL[1])
		Vorm.bx(v, x, 1, z, 2, 2, 2, rij[2])
		Vorm.bx(v, x, 3, z, 1, 1, 1, rij[1])
		Vorm.bx(v, x + 1, 3, z + 1, 1, 1, 1, rij[1]))

## Paarse heide, een laag kussen. zaad, breed (11).
static func heide(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	var breed: float = p.get("breed", 11.0)
	for i in int(breed * 3.1):
		var x := roundi((Ruis.punt(i, 1, zaad) - 0.5) * breed)
		var z := roundi((Ruis.punt(i, 2, zaad) - 0.5) * breed)
		var h := 3 + Ruis.heel(i, 3, zaad) % 4 - int(Vector2(x, z).length() * 0.35)
		if h < 1: continue
		Vorm.bx(v, x, 0, z, 1, h, 1, DOR[3] if i % 2 else STEEL[2])
		Vorm.bx(v, x, h, z, 1, 2, 1, Palet.LILA[2 + i % 2] if i % 5 else Palet.ROZE[2])
	return v

## Herfstasters: een dichte bol bloemen. kleur (Color), zaad.
static func asterpol(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	var rij: Array = [Palet.LILA, Palet.HERFST, Palet.ROOD][zaad % 3]
	for i in 15:
		var x := roundi((Ruis.punt(i, 7, zaad) - 0.5) * 9)
		var z := roundi((Ruis.punt(i, 8, zaad) - 0.5) * 9)
		var h := 4 + Ruis.heel(i, 9, zaad) % 4 - int(Vector2(x, z).length() * 0.4)
		Vorm.bx(v, x, 0, z, 1, h, 1, Palet.MOS[4])
		for q in [[-1, 0], [1, 0], [0, -1], [0, 1]]: Vorm.bx(v, x + q[0], h, z + q[1], 1, 1, 1, rij[2])
		Vorm.bx(v, x, h, z, 1, 2, 1, Palet.GEEL[1 if i % 3 else 2])
	return v

## Een hoop bladeren om in te springen. maat, zaad.
static func bladerhoop(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var zaad: int = p.get("zaad", 1)
	var k := [Palet.HERFST[1], Palet.HERFST[2], Palet.HERFST[3], Palet.GEEL[2], Palet.GEEL[3], Palet.ROOD[2]]
	var r := 9.0 * m
	for x in range(-ceili(r) - 2, ceili(r) + 3):
		for z in range(-ceili(r) - 2, ceili(r) + 3):
			var d := Vector2(x, z).length() / r
			var h := roundi((1.0 - d * d) * 9.0 * m + (Ruis.punt(x, z, zaad) - 0.5) * 2.4)
			if d > 1.0: h = 1 if Ruis.punt(x, z, zaad + 1) < 0.25 else 0
			for y in range(maxi(0, h - 3), h): v.append({"x": x, "y": y, "z": z, "k": k[Ruis.heel(x >> 1, (z >> 1) + y * 7, zaad) % 6]})
	return v

## Een hobbel sneeuw waar iets onder zit, met een paar dorre sprieten. hoog, straal (5), zaad.
static func sneeuwpol(p := {}) -> Array:
	var v: Array = []
	var zaad: int = p.get("zaad", 1)
	var r: float = p.get("straal", 5.0)
	_bult(v, r, p.get("hoog", 3), zaad)
	for i in 5:
		var x := roundi((Ruis.heel(i, 1, zaad) % 7 - 3) * r / 5.0)
		var z := roundi((Ruis.heel(i, 2, zaad) % 7 - 3) * r / 5.0)
		Vorm.tak(v, Vector3(x, 2, z), Vector3(x + i % 3 - 1, 5 + Ruis.heel(i, 3, zaad) % 4, z), 0.0, DOR[1 + i % 3])
	return v

## Een gladde hoop sneeuw. maat, hoog, zaad.
static func sneeuwhoop(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	_bult(v, 9.0 * m, roundi(p.get("hoog", 6) * m), p.get("zaad", 1))
	return v

static func _bult(v: Array, r: float, hoog: int, zaad: int) -> void:
	for x in range(-ceili(r), ceili(r) + 1):
		for z in range(-ceili(r), ceili(r) + 1):
			var d := Vector2(x, z).length() / r + (Ruis.vlek(x, z, 4.0, zaad) - 0.5) * 0.35
			if d > 1.0: continue
			var h := maxi(1, roundi((1.0 - d * d) * hoog))
			for y in range(maxi(0, h - 2), h): v.append({"x": x, "y": y, "z": z, "k": Palet.SNEEUW[0 if y == h - 1 else 1]})

## Uitgebloeide zonnebloemen: hangende bruine koppen. n, zaad.
static func dorre_zonnebloemen(p := {}) -> Array:
	return Bomen._bloemen(p, p.get("n", 4), 7.0, func(v, x, z, r):
		var h: int = 15 + r % 6
		Vorm.bx(v, x, 0, z, 1, h, 1, DOR[3])
		Vorm.bx(v, x + 1, h - 1, z, 1, 1, 1, DOR[3])
		for y in range(-2, 2):
			for zz in range(-2, 3): if absi(zz) + absi(y) < 4: v.append({"x": x + 2, "y": h - 3 + y, "z": z + zz, "k": Palet.AARDE[3 if (y + zz) % 2 else 4]}))

# --- groot en feestelijk: een ding dat je meteen ziet

const _TULP := [Palet.ROOD, Palet.GEEL, Palet.ROZE, Palet.ROOD, Palet.WITHOUT, Palet.GEEL, Palet.ROZE]
static func _tulp(v: Array, x: int, y: int, z: int, h: int, rij: Array) -> void:
	Vorm.bx(v, x, y, z, 1, h, 1, STEEL[1])
	Vorm.bx(v, x + 1, y, z, 1, maxi(1, h - 2), 1, STEEL[0])
	Vorm.bx(v, x, y, z + 1, 1, maxi(1, h - 2), 1, STEEL[2])
	Vorm.bx(v, x, y + h, z, 2, 2, 2, rij[2] if rij != Palet.WITHOUT else rij[1])
	Vorm.bx(v, x, y + h + 2, z, 1, 1, 1, rij[1])
	Vorm.bx(v, x + 1, y + h + 2, z + 1, 1, 1, 1, rij[0])

## Een krans tulpen en narcissen om iets ronds (een put, een molen). straal, rijen (2), van en tot (graden; 0 = naar rechtsonder).
static func bloemkrans(p := {}) -> Array:
	var v: Array = []
	for rij in int(p.get("rijen", 2)):
		var r: float = p.get("straal", 13.0) + rij * 3.2
		var n := int(TAU * r / 3.4)
		for i in n:
			var h := TAU * (i + rij * 0.5) / n
			var graden := rad_to_deg(h)
			if graden < p.get("van", 0.0) or graden > p.get("tot", 360.0): continue
			_tulp(v, roundi(cos(h) * r), 0, roundi(sin(h) * r), 2 + (i + rij) % 2 + (1 - rij), _TULP[(i * 3 + rij * 2) % 7] if rij == 0 or i % 2 else [Palet.WITHOUT[0], Palet.GEEL[1], Palet.GEEL[2]])
	return v

## Een houten bak vol tulpen, langs x (draai 1 = langs z). lang (20), rij (kleuren van de bak).
static func lentebak(p := {}) -> Array:
	var v: Array = []
	var half: int = int(p.get("lang", 20)) / 2
	var rij: Array = p.get("rij", Palet.MINT)
	Vorm.bx(v, -half, 0, -3, half * 2, 5, 7, rij[2])
	Vorm.bx(v, -half - 1, 4, -4, half * 2 + 2, 1, 9, rij[1])
	for x in range(-half, half, 5): Vorm.bx(v, x, 0, 4, 1, 4, 1, rij[3])
	var i := 0
	for x in range(-half + 1, half - 1, 3):
		for z in [-2, 1]:
			_tulp(v, x + (1 if z > 0 else 0), 5, z, 3 + (i * 5) % 3, _TULP[(i * 3) % 7])
			i += 1
	return v

## Een bloesemboompje in een kuip. kleur ("roze" "wit"), maat, zaad, rij (kleuren van de kuip).
static func bloesemkuip(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	var rij: Array = p.get("rij", Palet.BLAUW)
	Vorm.cil(v, 0, 0, 0, 4.2, 6, rij[2], 5.0)
	Vorm.cil(v, 0, 6, 0, 5.4, 1, rij[1])
	Vorm.cil(v, 0, 7, 0, 4.2, 1, Palet.AARDE[3])
	Vorm.cil(v, 0, 8, 0, 1.2, int(11 * m), Palet.HOUT[4])
	_bloesem(v, 8 + 14 * m, m * 0.72, p)
	return v

## Een boom vol bloesem. maat (1,0 = ongeveer 45 voxels hoog), kleur ("roze" "wit"), zaad.
static func bloesemboom(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	Natuur._stam(v, 2.2 * m, int(24 * m), p.get("zaad", 1))
	_bloesem(v, 28 * m, m * 1.25, p)
	return v

static func _bloesem(v: Array, y: float, m: float, p: Dictionary) -> void:
	var zaad: int = p.get("zaad", 1)
	var rij: Array = Jaar.WITBLOEI if p.get("kleur", "roze") == "wit" else Jaar.ROZEBLOEI
	for q in [[0, 0, 0, 9.0, 7.0], [6, -2, -3, 6.5, 5.2], [-4, -2, 6, 6.5, 5.2], [4, -1, 5, 6.0, 5.0], [-5, 0, -4, 6.0, 5.0], [1, 6, 0, 6.5, 5.0]]:
		Vorm.loof(v, q[0] * m, y + q[1] * m, q[2] * m, q[3] * m, q[4] * m, q[3] * m, rij, {"zaad": zaad + int(q[0]), "licht": 0.06})

## Drie pompoenen bij elkaar, een groen. maat.
static func pompoenhoop(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	for q in [[0, 0, 7.0, 5.4, Palet.HERFST], [9, 5, 4.6, 3.8, Palet.GEEL], [-3, 10, 4.2, 3.4, Palet.WILG]]:
		var r: float = q[2] * m
		var h: float = q[3] * m
		for x in range(-ceili(r), ceili(r) + 1):
			for z in range(-ceili(r), ceili(r) + 1):
				var hoek := atan2(z, x)
				var d := Vector2(x, z).length() / (r * (0.94 + 0.06 * absf(cos(hoek * 4.0))))
				if d > 1.0: continue
				var top := h + h * sqrt(1.0 - d * d) - (1.2 if d < 0.25 else 0.0)
				for y in range(maxi(0, int(h - h * sqrt(1.0 - d * d))), int(top) + 1):
					if d < 0.7 and y < int(top) - 1: continue
					v.append({"x": x + roundi(q[0] * m), "y": y, "z": z + roundi(q[1] * m), "k": q[4][2 + int(absf(cos(hoek * 4.0)) < 0.35) + int(y < h * 0.6)]})
		Vorm.bx(v, roundi(q[0] * m), int(h * 2 - 1), roundi(q[1] * m), 2, 3, 2, Palet.HOUT[4])
	return v

## Een lage kist vol tulpen, zo van de boot. zaad.
static func tulpenkisten(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -4, 0, -2, 13, 3, 9, Palet.HOUT[2])
	for x in [-4, 2, 8]: Vorm.bx(v, x, 0, 7, 1, 3, 1, Palet.HOUT[4])
	Vorm.bx(v, 9, 0, -2, 1, 3, 1, Palet.HOUT[4])
	for x in range(-3, 8, 3):
		for z in range(-1, 6, 3): _tulp(v, x, 3, z, 1 + Ruis.heel(x, z, 2) % 2, _TULP[posmod(x + z + int(p.get("zaad", 0)), 7)])
	return v
