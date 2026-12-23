# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## put
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const M := preload("res://erbij/_modellen.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT

const Y := 14                      ## hoogte van het tafelblad
const SOEP := [Color("#FBC97F"), Color("#F0AA69"), Color("#DB8A5E"), Color("#BC6F58")]

static func _om(v: Array, p: Dictionary) -> Array:
	return Vorm.draai(v) if p.get("om", false) else v

static func _ogen(v: Array, x: int, z: int, dx: int, y: int, h: int, kijk: int) -> void:
	for q in [[x, z], [z, x]]:
		var langs: bool = q[0] > q[1]
		for k in 2:
			for i in 2:
				Vorm.bx(v, q[0], y + k * 0, q[1], 1, 1, 1, WIT[0])
	for q in [[x, z - 1, true], [z - 1, x, false]]:
		Vorm.bx(v, q[0], y, q[1], 1 if q[2] else dx, h, dx if q[2] else 1, WIT[0])
		Vorm.bx(v, q[0], y + kijk, q[1] + (1 if q[2] else 0), 1 if q[2] else 2, 2, 2 if q[2] else 1, OOG)

## De put als soeppan: dezelfde keien en hetzelfde rode dak, maar tot de rand vol soep. beeld 0 stil, 1 en 2 een bel die groeit, 3 plop,
## 4 er komt iets paars boven, 5 en 6 de inktvis roert, met in elke arm een lepel.
static func pan(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.cil(v, 0, 0, 0, 14.0, 2, Palet.STEEN[1])
	for q in v:
		var d := Vector2(q["x"], q["z"]).length()
		if q["y"] == 0 or (int(rad_to_deg(Vector2(q["x"], q["z"]).angle()) + 360) % 30 < 5 and d > 10.0): q["k"] = Palet.STEEN[2]
	for x in range(-10, 11):
		for z in range(-10, 11):
			var d := Vector2(x, z).length()
			if d > 10.4: continue
			if d < 7.4:
				var r := posmod(roundi(d * 1.1 + Vector2(x, z).angle() * 1.3) + (k if k < 4 else k * 2), 5)
				var c: Color = SOEP[1 if r else 0]
				if d > 6.6: c = SOEP[2]
				var s := Ruis.heel(x >> 1, z >> 1, 9) % 13              # wortel, prei en een balletje
				if d < 6.0 and s == 1: c = Palet.HERFST[3]
				elif d < 6.0 and s == 2: c = Palet.MINT[3]
				Vorm.bx(v, x, 13, z, 1, 1, 1, c)
				continue
			var a := rad_to_deg(Vector2(x, z).angle()) + 360.0
			for y in range(2, 13):
				var laag := (y - 2) / 4
				var voeg := (y - 2) % 4 == 3 or fposmod(a + laag * 17.0, 34.0) < 5.0
				v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[4] if voeg else [Palet.STEEN[2], Palet.ROTS[1], Palet.STEEN[1]][Ruis.heel(int((a + laag * 17.0) / 34.0), laag, 5) % 3]})
			Vorm.bx(v, x, 13, z, 1, 1 if x + z > -4 else 2, 1, Palet.STEEN[0] if int(a) % 36 > 5 else Palet.STEEN[2])
	# soep die over de rand liep
	for q in [[7, 7, 5], [8, 6, 3], [6, 8, 7], [10, 1, 3], [10, 2, 6], [10, 3, 2]]: Vorm.bx(v, q[0], 13 - q[2], q[1], 1, q[2] + 1, 1, SOEP[1])
	for q in [[-9, -1], [8, -1], [-1, -9], [-1, 8]]: Vorm.bx(v, q[0], 13, q[1], 2, 19, 2, Palet.HOUT[3])
	Vorm.bx(v, -8, 29, -1, 17, 2, 2, Palet.HOUT[4])
	for j in 13:                                            # het puntdak; er ligt wat blad op en er mist een pan
		var r := 13.6 - j * 1.02
		for x in range(-14, 15):
			for z in range(-14, 15):
				var d := Vector2(x, z).length()
				if d > r or d < r - 2.6: continue
				var a := rad_to_deg(Vector2(x, z).angle()) + 360.0 + (j / 2 % 2) * 11.0
				var naad := fposmod(a, 22.0) < 3.0 or (j % 2 == 0 and d > r - 0.6)
				var c: Color = Palet.DAKPAN[3] if naad else Palet.DAKPAN[1 if Ruis.heel(int(a / 22.0), j / 2, 4) % 4 == 0 else 2]
				if j / 2 == 2 and int(a / 22.0) == 18: c = Palet.HOUT[5]
				Vorm.bx(v, x, 31 + j, z, 1, 1, 1, c)
	Vorm.cil(v, 0, 44, 0, 1.4, 2, Palet.GEEL[3])
	if k < 4:                                               # een pollepel leunt tegen de paal
		Vorm.tak(v, Vector3(3, 13, 4), Vector3(9, 22, 4), 0.3, Palet.HOUT[5])
	match k:
		1: Vorm.ell(v, 2, 12.6, 5, 2.2, 1.8, 2.2, SOEP[0], {"e": 2.0, "ymin": 13})
		2: Vorm.ell(v, 2, 13.4, 5, 3.6, 3.8, 3.6, SOEP[0], {"e": 2.0, "ymin": 13})
		3: for q in [[2, 17, 9], [6, 19, 6], [-2, 18, 8], [8, 16, 5], [3, 21, 6], [0, 15, 9]]: Vorm.bx(v, q[0], q[1], q[2], 1, 2, 1, SOEP[1])
		4:
			Vorm.ell(v, 1, 15, 1, 5.0, 5.0, 5.0, Palet.LILA[2], {"e": 2.4, "ymin": 13})
			for q in [[6, 1], [6, 3], [1, 6], [3, 6]]: Vorm.bx(v, q[0], 16, q[1], 1, 2, 1, OOG)
	if k > 4:
		Vorm.ell(v, 6, 19.4, 6, 5.2, 6.0, 5.2, Palet.LILA[2], {"e": 2.4, "ymin": 13})
		for q in [[11, 5, 1, 3], [5, 11, 3, 1]]:
			Vorm.bx(v, q[0], 18, q[1], q[2], 4, q[3], WIT[0])
			Vorm.bx(v, q[0], 18, q[1] + int(q[3] > 1), 1 if q[2] == 1 else 2, 2, 2 if q[3] > 1 else 1, OOG)
		for q in [[10, 9], [9, 10], [10, 10]]: Vorm.bx(v, q[0], 16, q[1], 1, 1, 1, Palet.ROZE[3])
		# acht armen met acht lepels, vier aan elke kant: om en om hoog en laag. Het gezicht blijft vrij.
		var n := 0
		for q in [[17, 4, 11], [18, -2, 17], [14, -8, 22], [9, -13, 26]]:
			for kant in 2:
				var hoog: bool = (n + kant + k) % 2 == 0
				var e := Vector3(q[0], q[2] + (3 if hoog else 0), q[1])
				if kant: e = Vector3(e.z, e.y, e.x)
				var a := Vector3(9, 16, 3) if kant == 0 else Vector3(3, 16, 9)
				Vorm.tak(v, a, e, 0.8, Palet.LILA[3])
				Vorm.bx(v, roundi(e.x) - 1, roundi(e.y), roundi(e.z) - 1, 2, 2, 2, Palet.ROZE[2])
				Vorm.bx(v, roundi(e.x), roundi(e.y) + 2, roundi(e.z), 1, 4, 1, Palet.HOUT[3])
				Vorm.ell(v, roundi(e.x), roundi(e.y) + 7, roundi(e.z), 1.3, 1.9, 1.3, Palet.HOUT[1])
			n += 1
	return v

## Het kleed van een tafelstuk: strepen dwars over het blad, met een schulprand die over de voorkant hangt. a0..a1 langs de tafel.
static func _kleed(v: Array, a0: int, a1: int, rij: Array, lang: int, fase: int, open := -99) -> void:
	for x in range(a0, a1 + 1):
		var streep := posmod(x + fase, 10) < 5
		var k: Color = rij[2] if streep else WIT[0]
		var plooi := 1 if posmod(x + fase, 5) == 2 else 0
		var op := x >= open and open > -90
		for z in range(-10, 11):
			Vorm.bx(v, x, Y, z, 1, 1, 1, k if z % 7 or not streep else rij[1])
		if op: continue
		var tot := lang - (1 if posmod(x + fase, 5) in [1, 2, 3] else 0)
		for y in range(tot, Y): Vorm.bx(v, x, y, 10 + (plooi if y < Y - 2 else 0), 1, 1, 1, (rij[3] if plooi == 0 and posmod(x + fase, 5) == 0 and streep else k) if y > tot else (rij[3] if streep else WIT[2]))

## De kaaskraam op zijn kant, met zijn gele luifel als kleed. beeld 0 stil, 1 en 2 de punt waait op, 3 de uil slaapt eronder, 4 een oog open, 5 hij gaapt.
static func kleed(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var h: Array = Palet.HOUT
	# de toonbank ligt op zijn kant: die houdt het blad op
	Vorm.bx(v, -10, 0, -9, 21, Y, 2, h[4])
	Vorm.bx(v, -11, 0, -8, 1, Y, 16, h[4])
	Vorm.bx(v, 9, 0, -9, 3, Y, 18, h[2])                    # het eind, met de planken van de toonbank
	for z in range(-9, 9, 3): Vorm.verf(v, 11, 11, 0, Y, z, z, h[3])
	for y in [0, 13]: Vorm.verf(v, 11, 11, y, y, -9, 9, h[4])
	Vorm.bx(v, -10, 0, 5, 20, 1, 3, h[5])                   # donker eronder
	for x in range(-10, 9): Vorm.bx(v, x, 0, 6, 1, Y, 1, h[5] if posmod(x, 5) else h[4])
	# het bordje van de kaas zit er nog op, een kwartslag gedraaid
	Vorm.bx(v, 12, 3, -4, 1, 9, 7, WIT[0])
	for q in [[4, -2, 6, 2], [5, 0, 5, 1], [6, 1, 3, 1]]: Vorm.bx(v, 12, q[0], q[1], 1, q[2], q[3], Palet.GEEL[2])
	for q in [[6, -2], [8, 0]]: Vorm.bx(v, 12, q[0], q[1], 1, 1, 1, Palet.GEEL[4])
	# de poten van de kraam steken opzij
	for z in [-9, 7]:
		Vorm.bx(v, 12, 11, z, 6, 2, 2, h[3])
		Vorm.bx(v, 18, 11, z, 1, 2, 2, h[1])
	var open: int = [-99, 5, 1, -1, -1, -1][k]
	_kleed(v, -12, 12, Palet.GEEL, 4, 2, open)
	if k > 0:                                               # de punt klapt om, over het blad
		var hoog: int = [0, 1, 3, 3, 3, 3][k]
		for x in range(open, 13):
			var kl: Color = Palet.GEEL[3] if posmod(x + 2, 10) < 5 else WIT[1]
			var t := float(x - open) / (12.0 - open)
			for i in 8:
				var z := 11 - i if k > 1 else 11 + int(i * 0.5)
				var y := Y + 1 + roundi(hoog * t * sin(minf(1.0, i / 4.0) * PI * 0.5)) if k > 1 else Y - i + roundi(t * 3.0)
				Vorm.bx(v, x, y, z, 1, 1, 1, kl)
	if k >= 3:                                              # de uil, op een kussen
		var u: Array = Palet.HOUT
		Vorm.bx(v, 0, 0, 7, 9, 2, 4, Palet.LILA[2])
		Vorm.bx(v, 0, 2, 7, 9, 10, 3, u[3])
		Vorm.bx(v, 2, 2, 10, 5, 3, 1, u[0])                   # zijn buik
		for q in [[3, 3], [5, 3], [4, 4]]: Vorm.bx(v, q[0], q[1], 10, 1, 1, 1, u[2])
		for x in [0, 5]:                                      # twee ronde ogen, dicht
			Vorm.bx(v, x, 6, 10, 4, 4, 1, WIT[0])
			if k == 4 and x == 5: Vorm.bx(v, x + 1, 6, 10, 2, 3, 1, OOG)
			else: Vorm.bx(v, x, 7, 10, 4, 1, 1, OOG)
		Vorm.bx(v, 4, 5, 10, 1, 3, 2, Palet.GEEL[3])
		if k == 5: Vorm.bx(v, 3, 4, 10, 3, 2, 1, Palet.ROOD[3])
		for x in [0, 8]: Vorm.bx(v, x, 11, 10, 1, 2, 1, u[4])  # oorpluimpjes
	return _om(v, p)

## De hoedenkraam op zijn kop: de groene luifel is het kleed, en zijn vier poten staan in de lucht. beeld 1 en 2 wiebelen, 3 en 4 met schoentjes aan.
static func kraam_om(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var h: Array = Palet.HOUT
	for x in range(-11, 12):
		Vorm.bx(v, x, 0, 6, 1, Y, 1, h[5] if posmod(x, 5) else h[4])
		Vorm.bx(v, x, 0, -9, 1, Y, 1, h[4])
	Vorm.bx(v, 11, 0, -9, 1, Y, 16, h[4])
	_kleed(v, -12, 12, Palet.MINT, 3, 0)
	for z in range(-10, 11): Vorm.bx(v, 12, 5, z, 1, Y - 5, 1, WIT[0] if posmod(z, 10) < 5 else Palet.MINT[2])
	var i := 0
	for q in [[-11, -9], [10, -9], [-11, 8], [10, 8]]:
		var scheef := 0.0
		if k in [1, 3]: scheef = 2.4 if i % 2 else -2.4
		elif k in [2, 4]: scheef = -2.4 if i % 2 else 2.4
		var top := Vector3(q[0] + scheef, Y + 13, q[1])
		for y in range(Y + 1, Y + 14):
			var t := (y - Y - 1) / 12.0
			Vorm.bx(v, roundi(q[0] + scheef * t), y, q[1], 2, 1, 2, h[3] if (y + i) % 7 else h[4])
		if k >= 3:                                          # schoentjes
			Vorm.bx(v, roundi(top.x), Y + 13, q[1], 2, 2, 2, WIT[0])
			Vorm.bx(v, roundi(top.x) - 1, Y + 15, q[1], 3, 2, 4, Palet.ROOD[2])
			Vorm.bx(v, roundi(top.x) - 1, Y + 17, q[1], 3, 1, 4, Palet.ROOD[4])
		else: Vorm.bx(v, roundi(top.x) - 1, Y + 14, q[1] - 1, 4, 1, 4, h[1])
		i += 1
	return _om(v, p)

## Losse planken op de rand van de put, met een smalle geruite loper. links: true = het stuk links van de put (met een schraag eronder).
static func planken(p := {}) -> Array:
	var v: Array = []
	var n: int = p.get("lang", 12)
	var h: Array = Palet.HOUT
	for z in range(-10, 11):
		var rij := floori((z + 10) / 5.0)
		var uit_: int = [0, 2, 1, 3, 0][rij]
		for x in range(-uit_ if p.get("links", false) else 0, n + (0 if p.get("links", false) else uit_)):
			var c: Color = h[1 + rij % 2]
			if posmod(z + 10, 5) == 4: c = h[4]
			elif Ruis.punt(x >> 1, z, 8) < 0.14: c = h[3]
			if absi(z) < 4: c = _ruit(x, z)
			Vorm.bx(v, x, Y, z, 1, 1, 1, c)
			if z == 10 or z == -10: Vorm.bx(v, x, Y - 1, z, 1, 1, 1, h[3])
	var s: int = n - 4 if p.get("links", false) else 3
	for z in [-8, 7]:
		Vorm.tak(v, Vector3(s, Y - 1, z), Vector3(s - 3, 0, z), 0.6, h[3])
		Vorm.tak(v, Vector3(s, Y - 1, z), Vector3(s + 3, 0, z), 0.6, h[4])
	return _om(v, p)

static func _ruit(x: int, z: int) -> Color:
	var a := posmod(x, 4) < 2
	var b := posmod(z, 4) < 2
	return Palet.ROOD[2] if a and b else (Palet.ROZE[1] if a or b else WIT[0])

## Wat er op tafel staat. stuk 0 = links, 1 = rechts van de put. kaars: de kaarsen branden ('s avonds).
static func dis(p := {}) -> Array:
	var v: Array = []
	var vuur: bool = p.get("kaars", false)
	var lijst: Array = [
		[["bord", -8, 6, 1], ["beker", -4, 5, 0], ["bord", -6, -5, 0], ["bord", 9, -4, 2], ["beker", 5, -6, 1], ["kaars", -7, 0, 0], ["kaars", 10, 1, 0], ["appel", 9, 5, 0], ["appel", 11, 6, 1]],
		[["bord", 5, 6, 2], ["beker", 9, 5, 1], ["bord", -6, 6, 0], ["beker", -2, 5, 2], ["bord", 4, -5, 1], ["bord", -5, -5, 0], ["kaars", 2, 0, 1], ["kaars", 10, -3, 0], ["brood", -5, 0, 0]]][p.get("stuk", 0)]
	for q in lijst:
		var x: float = q[1]
		var z: float = q[2]
		var kl: Array = [Palet.BLAUW, Palet.ROZE, Palet.MINT][q[3]]
		match q[0]:
			"bord":
				Vorm.cil(v, x, 0, z, 2.6, 1, WIT[0])
				Vorm.cil(v, x, 1, z, 1.3, 1, kl[1])
			"beker":
				Vorm.cil(v, x, 0, z, 1.0, 3, kl[2])
				Vorm.bx(v, x, 2, z, 1, 1, 1, kl[4])
			"appel":
				Vorm.ell(v, x, 1, z, 1.3, 1.4, 1.3, Palet.ROOD[2] if q[3] else Palet.GEEL[2], {"e": 2.2, "ymin": 0})
			"kaars":
				Vorm.cil(v, x, 0, z, 1.6, 1, Palet.GEEL[3])
				Vorm.bx(v, x, 1, z, 1, 4, 1, WIT[0])
				if vuur: Vorm.bx(v, x, 5, z, 1, 2, 1, Palet.VUUR)
				else: Vorm.bx(v, x, 5, z, 1, 1, 1, Palet.HOUT[5])
			"brood":
				Vorm.ell(v, x, 1.4, z, 4.0, 2.4, 2.2, Palet.HERFST[2], {"e": 2.3, "ymin": 0})
				for i in 3: Vorm.bx(v, x - 2 + i * 2, 3, z - 1, 1, 1, 3, Palet.PLEISTER[0])
	return _om(v, p)

## Een karwiel. plat: hij ligt op een blok en is een krukje; anders leunt hij tegen de tafel.
static func wiel(p := {}) -> Array:
	var v: Array = []
	var plat: bool = p.get("plat", false)
	const R := 6.2
	if plat: Vorm.cil(v, 0, 0, 0, 2.6, 5, Palet.HOUT[4])
	for a in range(-7, 8):
		for b in range(-7, 8):
			var d := Vector2(a, b).length()
			if d > R: continue
			var c: Color
			if d > R - 1.7: c = Palet.HOUT[4] if d > R - 0.8 else Palet.HOUT[3]
			elif d < 1.8: c = Palet.GEEL[3]
			elif a == 0 or b == 0 or absi(a) == absi(b): c = Palet.HOUT[2]
			else: continue
			if plat: Vorm.bx(v, a, 5, b, 1, 2, 1, c)
			else: Vorm.bx(v, a, b + 7, 0, 1, 1, 2, c)
	if plat: Vorm.cil(v, 0, 7, 0, 4.4, 2, Palet.ROZE[1])       # een kussen
	return _om(v, p)

## Het prijskaartje van de hoedenkraam: het hangt er nog aan, op zijn kop.
static func kaartje(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -5, 0, 0, 10, 8, 1, WIT[0])
	Vorm.bx(v, -5, 0, 0, 10, 1, 1, WIT[2])
	for q in [[-3, 2, 4], [-4, 4, 7], [-3, 6, 5]]: Vorm.bx(v, q[0], q[1], 0, q[2], 1, 1, WIT[4])
	Vorm.bx(v, 0, 8, 0, 1, 2, 1, Palet.ROOD[3])
	return _om(v, p)
