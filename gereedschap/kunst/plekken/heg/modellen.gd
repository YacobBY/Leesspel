# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De reuzenheg. Alles in de maten van de wagon die eronder zit (plekken/wagon): x langs, z naar voren, y omhoog; het midden van de wagon is (0, 0).
## De heg loopt van X0 tot X1, Z0 tot Z1 en is HOOG voxels hoog; de holte zit waar het bed van de wagon staat.
const Vorm := preload("res://kern/vorm.gd")
const Bontmuts := preload("res://voorwerpen/bontmuts.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const M := preload("res://erbij/_modellen.gd")
const Kuil := preload("res://erbij/bosrand.gd")
const Markt := preload("res://erbij/markt.gd")
const Station := preload("res://plekken/station/modellen.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const H: Array = Palet.HOUT
const X0 := -37
const X1 := 37
const Z0 := -13
const Z1 := 14
const HOOG := 52
const BOCHT := 7.0

## Alles wat zijn eigen kleur houdt in de herfst (jaargetijden.gd: laat).
const EIGEN := ["heghuis", "trapje", "bed", "mouw", "briefje", "wiel", "pijpje", "gordijn", "hoeden", "hoedje", "was", "egel", "wegwijs", "hoedrand", "vlaggen", "waai", "tunnelver", "knotwilg", "scheve_paal", "paalvorm", "heg_rolt", "heg_sleep", "kuil", "hoopje", "rad", "wortels", "dijkje"]

static func tabel() -> Dictionary:
	return {"heghuis": heghuis, "trapje": trapje, "bed": bed, "mouw": mouw, "briefje": briefje, "wiel": wiel, "pijpje": pijpje, "gordijn": gordijn, "hoeden": hoeden, "hoedje": hoedje, "was": was, "egel": egel,
		"wegwijs": wegwijs, "hoedrand": Markt.hoedrand, "vlaggen": vlaggen, "waai": waai, "tunnelver": tunnelver, "scheve_paal": scheve_paal, "paalvorm": M.paalvorm, "heg_rolt": heg_rolt, "heg_sleep": heg_sleep,
		"kuil": Kuil.kuil, "hoopje": M.hoopje, "rad": Station.reuzenrad, "knotwilg": knotwilg, "niets": M.niets}

# ------------------------------------------------------------------ de heg

const _GROEN := [Color("#A9C878"), Color("#86B06C"), Color("#689662"), Color("#527F5B"), Color("#426A55"), Color("#36574D")]
const _BINNEN := [Color("#54785C"), Color("#456751"), Color("#3A5849"), Color("#314B42")]

## Hoe ver een punt buiten de afgeronde doos ligt (negatief = erin).
static func _doos(x: float, y: float, z: float) -> float:
	var q := Vector3(maxf(X0 + BOCHT - x, x - X1 + BOCHT), y - HOOG + BOCHT, maxf(Z0 + BOCHT - z, z - Z1 + BOCHT))
	return Vector3(maxf(q.x, 0), maxf(q.y, 0), maxf(q.z, 0)).length() + minf(maxf(q.x, maxf(q.y, q.z)), 0.0) - BOCHT

## De holte: 1 = de rand; kleiner is erin.
static func _hol(x: float, y: float) -> float:
	var ny := (y - 22.0) / (18.5 if y > 22.0 else 14.5)
	return pow(pow(absf(x + 18.5) / 14.0, 3.2) + pow(absf(ny), 2.8 if y > 22.0 else 5.0), 1.0 / 3.0) + (Ruis.punt(floori(x / 2.0), floori(y / 2.0), 21) - 0.5) * 0.09

static func _vol(x: int, y: int, z: int) -> bool:
	if y < 0: return false
	var d := _doos(x, y, z)
	if d > 0.9: return false
	if d > -2.6:                         # plukjes blad: op de ronde hoeken meer, anders worden het treden
		var rond: bool = int(x < X0 + BOCHT or x > X1 - BOCHT) + int(z < Z0 + BOCHT or z > Z1 - BOCHT) + int(y > HOOG - BOCHT) > 1
		var n := Ruis.vlek(x + y * 0.6, z + y * 0.8, 3.1, 5) - 0.5
		if d > 0.1 + n * (2.5 if rond else 0.7): return false
	return not (z > -8 and _hol(x, y) < 1.0)

## Blaadjes: elke cel van `m` groot is een blad, met een lichte bovenkant en een donker randje. Geeft [welk blad, hoe licht (-1..1), hoe ver van de rand].
static func _blad(u: float, w: float, zaad: int, m := Vector2(3.3, 3.7)) -> Array:
	var cu := floori(u / m.x)
	var cw := floori(w / m.y)
	var beste := 99.0
	var tweede := 99.0
	var id := Vector2i.ZERO
	var l := 0.0
	for a in range(cu - 1, cu + 2):
		var scheef := Ruis.punt(a, 7, zaad + 2) - 0.5                  # elke kolom begint ergens anders, dan ontstaan er geen rijen
		for b in range(cw - 2, cw + 3):
			var du := u - (a + 0.15 + 0.7 * Ruis.punt(a, b, zaad)) * m.x
			var dw := w - (b + 0.15 + 0.7 * Ruis.punt(a, b, zaad + 1) + scheef) * m.y
			var d := Vector2(du + dw * 0.35, dw - du * 0.2).length()
			if d < beste:
				tweede = beste
				beste = d
				id = Vector2i(a, b)
				l = clampf((dw + du * 0.5) / 2.2, -1.0, 1.0)
			elif d < tweede: tweede = d
	return [id, l, tweede - beste]

static func heghuis(_p := {}) -> Array:
	var v: Array = []
	for x in range(X0 - 1, X1 + 2):
		for z in range(Z0 - 1, Z1 + 2):
			for y in range(0, HOOG + 1):
				if not _vol(x, y, z): continue
				var vz := not _vol(x, y, z + 1)
				var vx := not _vol(x + 1, y, z)
				var vy := not _vol(x, y + 1, z)
				if not (vz or vx or vy): continue
				v.append({"x": x, "y": y, "z": z, "k": _kleur(x, y, z, vz, vx, vy)})
	# de vloer van de holte: een nest van takjes
	for x in range(-32, -4):
		for z in range(-7, 14):
			if _hol(x, 9) > 1.0: continue
			var r := Ruis.heel(x + z, z >> 1, 31) % 5
			Vorm.bx(v, x, 8, z, 1, 1 + int(r == 0), 1, [H[3], H[4], H[2], H[5], H[4]][r])
	return v

static func _kleur(x: int, y: int, z: int, vz: bool, vx: bool, vy: bool) -> Color:
	var binnen: bool = z > -10 and z < Z1 - 1 and _hol(x, y) < 1.22 and _doos(x, y, z) < -1.4
	var b: Array
	var boven := vy and y > HOOG - 6
	if boven: b = _blad(x, -z, 41, Vector2(2.9, 2.9))
	elif vx and not vz: b = _blad(-z, y, 47)
	else: b = _blad(x + z * 0.6, y, 53)
	var t: float = 0.44 - b[1] * 0.075 + (0.14 if b[2] < 0.55 else 0.0) + (Ruis.punt(b[0].x, b[0].y, 60) - 0.5) * 0.36
	if binnen:
		if y < 13 and Ruis.punt(b[0].x, b[0].y, 63) > 0.6: return H[4]
		return _BINNEN[clampi(int(t * 4.0 + (0.7 if y > 30 else 0.0)), 0, 3)]
	# de onderste rand is donker en houtig: daar zitten de wortels
	if y < 4 and not vy:
		if y < 1 + Ruis.heel(x >> 1, z >> 1, 71) % 4: return [H[5], H[6], Color("#36574D")][Ruis.heel((x + z) >> 1, 1, 72) % 3]
		t += 0.25
	t += (0.5 - float(y) / HOOG) * 0.16
	if vz and z >= Z1 - 2 and _hol(x, y) < 1.12: t -= 0.24          # de rand om de holte is pas geknipt: lichter blad
	if boven: t -= 0.06
	# herfst, in plukken; dit blad kleurt mee met de keuze van het kind (Jaar.GOUD en Jaar.ORANJE: erbij.sh masker heg)
	var pluk := Ruis.wolk(x * 1.0 + z * 0.6 + 200, y * 1.1 + z * 0.9 + 100, 13.0, 84)
	var kans := clampf((pluk - 0.40) * 2.4, 0.08, 0.60)
	if Ruis.punt(b[0].x, b[0].y, 83) < kans:
		var rij: Array = Jaar.ORANJE if Ruis.punt(b[0].x, b[0].y, 84) < 0.4 else Jaar.GOUD
		return rij[clampi(int(1.0 + t * 4.4), 1, 4)]
	return _GROEN[clampi(int(t * 6.0), 0, 5)]

## Een trapje van takken, van de holte schuin omlaag.
static func trapje(_p := {}) -> Array:
	var v: Array = []
	for x in [0, 8]:
		Vorm.tak(v, Vector3(x, 0, 7), Vector3(x - 0.6, 15, 0), 0.5, H[4])
		Vorm.bx(v, x - 1, 15, 0, 1, 2, 1, H[2])
	for i in 5:
		var y := 1.6 + i * 3.0
		Vorm.tak(v, Vector3(-1.6, y + (i % 2) * 0.8, 7.4 - y * 0.47), Vector3(9.4, y + 0.8 - (i % 2) * 0.8, 7.4 - y * 0.47), 0.4, H[1] if i % 2 else H[2])
	for q in [[10, 4, 6], [-1, 9, 3], [9, 12, 2]]:
		Vorm.bx(v, q[0], q[1], q[2], 2, 1, 1, Jaar.GOUD[2])
		Vorm.bx(v, q[0], q[1] + 1, q[2], 1, 1, 1, Jaar.GOUD[3])
	return v

# ------------------------------------------------------------------ het bed

## Laat weg wat achter het blad verdwijnt: het bed staat in de holte, en de voorkant van de heg valt eroverheen. (x, y, z) = waar het model staat.
static func _in_heg(v: Array, x: int, y: int, z: int) -> Array:
	return v.filter(func(q: Dictionary) -> bool:
		var a := Vector3i(q["x"] + x, q["y"] + y, q["z"] + z)
		for t in range(1, maxi(0, Z1 - a.z) + 1): if _vol(a.x + t, a.y + t, a.z + t): return false
		return true)
const BED := [-19, 8, 6]                 ## waar het bed staat (x, y, z)

const _STREEP := [Palet.ROOD[2], Palet.WITHOUT[0], Palet.MINT[2], Palet.MINT[2], Palet.GEEL[2], Palet.BLAUW[2]]

static func _mouw(v: Array, x: int, y: int, z: int, uit_: float, omhoog: float, zwaai := 0.0) -> void:
	var van := v.size()
	for i in 13:
		var t := i / 12.0
		var p := Vector3(x + zwaai * t * t * 5.0, y + (omhoog * t if omhoog > 0.0 else omhoog * t * t), z + uit_ * sin(t * PI * 0.5))
		Vorm.ell(v, p.x, p.y, p.z, 1.9, 1.7, 1.7, _STREEP[(i / 2) % 6] if i < 11 else Palet.ROOD[2], {"e": 2.4})
	if van < 0: pass

## Het logeerbed: een creme matras met een dik kussen, en de trui met zes mouwen als deken. Langs x, het hoofd links.
## 0 stil, 1 ingeveerd, 2 omhoog, 3 en 4 mouw zes komt overeind en zwaait.
static func bed(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var op: int = [0, -1, 3, 0, 0][k]
	Vorm.bx(v, -12, 0, -6, 24, 1, 14, H[4])
	for x in range(-13, 13):
		for z in range(-7, 9):
			if x in [-13, 12] and z in [-7, 8]: continue
			Vorm.bx(v, x, 1 + maxi(0, op), z, 1, 5 + mini(0, op), 1, WIT[0] if posmod(x, 6) else Palet.BLAUW[1])
	var y := 6 + op
	Vorm.verf(v, -13, 12, y - 3, y - 3, 8, 8, WIT[2])
	Vorm.ell(v, -9, y + 1.4, 0.5, 3.6, 2.5, 6.2, WIT[0], {"e": 2.7})
	Vorm.verf(v, -13, -5, y, y, 4, 9, WIT[2])
	# de trui
	for x in range(-3, 13): for z in range(-7, 10):
		var h := y + int(Ruis.punt(x >> 2, z >> 2, 5) > 0.55)
		var kl: Color = _STREEP[posmod(x + 3, 6)]
		if z < 9: Vorm.bx(v, x, h, z, 1, 1, 1, kl)
		else: Vorm.bx(v, x, h - 4, z, 1, 4, 1, kl)
	Vorm.bx(v, -4, y + 1, -4, 2, 2, 9, Palet.ROOD[2])                       # de col, omgeslagen
	for x in ([-1, 5] if k < 3 else [-1]): _mouw(v, x, y, 9, 2.5, -9.0)
	if k >= 3: _mouw(v, 5, y + 1, 5, 1.0, 13.0, -0.9 if k == 3 else 0.9)
	return _in_heg(v, BED[0], BED[1], BED[2])

## De mouw die in de wind wappert, rechts aan het bed.
static func mouw(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	for i in 14:
		var t := i / 13.0
		var g := sin(t * 4.2 - k * PI * 0.5) * t
		Vorm.ell(v, 9 + t * 3.0, 6 - t * 5.0 + g * 2.2 + t * 2.0, 9 + t * 7.5, 1.9, 1.7, 1.7, _STREEP[(i / 2) % 6] if i < 12 else Palet.ROOD[2], {"e": 2.4})
	return v

static func briefje(_p := {}) -> Array:
	var v: Array = []
	for x in 5: for z in 4: Vorm.bx(v, x, (4 - x) / 3, z, 1, 1, 1, Palet.GEEL[0] if (x != 2 and x != 3) or z == 0 else H[4])
	Vorm.verf(v, 0, 0, 0, 9, 1, 2, Palet.ROOD[2])
	return v

# ------------------------------------------------------------------ wat erin hangt

## Het wiel van de wagon, half in de grond, met een vlaggetje van Kluit ernaast.
static func wiel(_p := {}) -> Array:
	var v: Array = []
	for a in range(-8, 9):
		for y in range(0, 9):
			var d := Vector2(a, y).length()
			if d > 8.3: continue
			var spaak := d < 2.2 or a == 0 or absi(absi(a) - y) < 1
			Vorm.bx(v, a, y, 0 if spaak or d > 6.7 else -1, 1, 1, 2 if spaak or d > 6.7 else 1, Palet.GEEL[3] if d > 6.7 else (Palet.GEEL[1] if spaak else H[6]))
	Vorm.verf(v, -6, 1, 6, 9, 1, 1, Palet.GEEL[1])
	for q in [[-7, 2, 3], [-6, 3, 2], [6, 2, 3], [7, 1, 2], [2, 3, 1], [-2, 3, 1]]: Vorm.bx(v, q[0], 0, q[1], 2, 1 + q[2] % 2, 2, Palet.AARDE[2 + q[2] % 2])
	Vorm.bx(v, 10, 0, 3, 1, 14, 1, H[3])
	for j in 5: Vorm.bx(v, 11, 9 + j, 3, 7 - absi(j - 2) * 2, 1, 1, Palet.BLAUW[2] if j else Palet.BLAUW[3])
	return v

const _VOGEL := {"b": Palet.BLAUW[2], "B": Palet.BLAUW[3], "D": Palet.BLAUW[4], "w": WIT[0], "k": OOG, "y": Palet.GEEL[3], "r": Palet.ROOD[2], "n": Palet.HOUT[4], "N": Palet.HOUT[5], "h": Palet.HOUT[2]}

## Een kachelpijpje dat uit de heg steekt, met een nest erop. 0 alleen het nest met een staartje, 1 de vogel kijkt, 2 hij praat, 3 drie kuikens kijken op, 4 ze piepen.
static func pijpje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for y in range(-2, 7): Vorm.cil(v, 0, y, 0, 1.9, 1, Color("#6B6480") if y != 3 else Palet.GEEL[3])
	Vorm.cil(v, 0, 7, 0, 2.8, 1, Palet.STEEN[4])
	var nest := ["nNn.nnnhnnnn.Nn", ".nnhnnNnnnhnnn.", "NnnNnnnnnNnnnnN", ".NnnnnhnnnnnNn.", "..NNnNNnNNnNN..", "n...NNNNNNN...n"]
	var boven: Array = [
		["....DD.........", "...DBb.........", "..DBbbb........"],
		["....bbbb.......", "...bbbbbb......", "..bbwkbbkw.....", "..bbbbyybb.....", "..bbbbyybb.....", "...bbwwwbb.DD..", "...bbwwwbbbBD.."],
		["....bbbb.......", "...bbbbbb......", "..bbwkbbkw.....", "..bbbyyyyb.....", "..bbb.rr.b.....", "..bbbbyybb.....", "...bbwwwbb.DD..", "...bbwwwbbbBD.."],
		[".bb...bb...bb..", "bbbb.bbbb.bbbb.", "bkbk.bkbk.bkbk.", "bbyb.bbyb.bbyb.", "bbbb.bbbb.bbbb."],
		[".yy...yy...yy..", "yrry.yrry.yrry.", "bkkb.bkkb.bkkb.", "bbbb.bbbb.bbbb.", "bbbb.bbbb.bbbb."]][k]
	var r: Array = boven + nest
	return M.samen([[Art.bak(v), 0, 0], [Teken.vel(r, _VOGEL, -7, -r.size() + 1), 0, -15]])

## Een reep roze gordijn die half uit het blad hangt, met een mot. 0, 1 hij hangt en waait een beetje, 2 een kier met oogjes, 3 en 4 open met de mot (hij klapt), 5 en 6 de mot buigt.
static func gordijn(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var ro: Array = Palet.ROZE
	Vorm.bx(v, -8, 17, 1, 17, 1, 1, Palet.GEEL[3])
	for x in [-9, 9]: Vorm.bx(v, x, 16, 1, 1, 3, 2, Palet.GEEL[2])
	for kant in [-1, 1]:
		var half: int = [8, 8, 6, 3, 3, 3, 3][k]
		for i in half:
			var x: int = -7 + i if kant < 0 else 7 - i
			var onder: int = (1 if kant < 0 else 4) + int(i % 3 == 1) + (1 if k == 1 and i > 4 else 0) + (2 if k >= 3 and i == 2 else 0)
			for y in range(onder, 17):
				var plooi := posmod(i + (y / 7 if k == 1 else y / 9), 3)
				Vorm.bx(v, x, y, 1 + int(plooi == 0), 1, 1, 1, ro[3] if y == onder else (ro[1] if plooi == 0 else (ro[2] if y > 3 else WIT[0])))
	var lijst: Array = [[Art.bak(v), 0, 0]]
	var kl := {"m": WIT[0], "M": Palet.GEEL[1], "l": Palet.AARDE[3], "k": OOG, "w": WIT[0], "r": Palet.ROZE[3], "d": Palet.AARDE[4], "o": Palet.ROOD[2], "z": Color("#3A5849")}
	if k == 2: lijst.append([Teken.vel(["zzzzzzzz", "zwwzzwwz", "zwkzzwkz", "zzzzzzzz"], kl, -4, 0), 0, -20])
	if k >= 3:
		var gat := PackedStringArray()
		for y in 26: gat.append("zzzzzzzzzzzzzzzz")
		var mot: Array = {3: ["...l......l...", "....l....l....", "dddd.mmmm.dddd", "dMMMdmmmmdMMMd", "dMoMmkmmkmMoMd", "dMMMmkmmkmMMMd", ".dMMmmrrmmMMd.", "..ddMmmmmMdd..", "....dMMMMd....", ".....d..d....."],
			4: ["...l......l...", "....l....l....", ".....mmmm.....", "dd..dmmmmd..dd", "dMMdmkmmkmdMMd", "dMoMmkmmkmMoMd", ".dMMmmrrmmMMd.", ".dMMMmmmmMMMd.", "..ddMMMMMMdd..", ".....d..d....."],
			5: ["..............", "..............", "...l......l...", "dddddmmmmddddd", "dMMMmmmmmmMMMd", "dMoMmkmmkmMoMd", ".dMMmmmmmmMMd.", "..dddmrrmddd..", ".....d..d.....", ".............."],
			6: ["..............", "..............", "..............", "..............", "ddd..mmmm..ddd", "dMMddmmmmddMMd", "dMoMmmmmmmMoMd", ".dMMmkmmkmMMd.", "..ddllmmlldd..", "....ld..dl...."]}[k]
		lijst.push_front([Teken.vel(Array(gat), kl, -8, 0), 0, -32])
		lijst.append([Teken.vel(mot, kl, -7, 0), 0, -22])
	return M.samen(lijst)

## Een weggewaaid hoedje. soort: stro, bol, punt, pet, klok, muts.
static func hoedje(p := {}) -> Array:
	var v: Array = []
	var s: String = p.get("soort", "stro")
	var a: Array = {"stro": Palet.GEEL, "bol": Palet.BLAUW, "punt": Palet.LILA, "pet": Palet.ROOD, "klok": Palet.MINT, "muts": Palet.MINT}[s]
	var band: Color = {"stro": Palet.ROOD[2], "bol": Palet.GEEL[2], "punt": Palet.GEEL[1], "pet": Palet.GEEL[2], "klok": Palet.ROZE[3], "muts": Palet.LILA[3]}[s]
	match s:
		"punt":
			Vorm.cil(v, 0, 0, 0, 3.4, 1, a[3])
			Vorm.cil(v, 0, 1, 0, 2.4, 7, a[2], 0.3)
			Vorm.verf(v, -9, 9, 2, 2, -9, 9, band)
			Vorm.ell(v, 0, 8, 0, 1, 1, 1, band)
		"pet":
			Vorm.ell(v, 0, 1, 0, 2.8, 2.6, 2.8, a[2], {"ymin": 0})
			Vorm.bx(v, 1, 0, 1, 3, 1, 3, a[3])
			Vorm.bx(v, 0, 4, 0, 1, 1, 1, band)
		"muts":
			Bontmuts.klein(v, 0, 1, 0, 2.8, a[2], 0, {"hoog": 3.6, "lang": 3.2})      # een bontmuts met oorflappen
		_:
			Vorm.cil(v, 0, 0, 0, 4.9 if s != "bol" else 4.2, 1, a[2] if s != "stro" else a[1])
			Vorm.ell(v, 0, 1, 0, 2.6, 3.4, 2.6, a[2], {"ymin": 1, "e": 2.8})
			Vorm.verf(v, -2, 9, 1, 1, -9, 9, band)
	if p.has("scheef"):                      # hij hangt aan een takje, schuin tegen de heg
		for q in v: q["y"] = q["y"] + roundi(q["x"] * float(p.scheef))
	return v

## Een kraai met drie van de zes hoeden, boven op de rand. 0 hij kijkt ernaar, 1 een hoed op, 2 hij draait zijn kop, 3 twee, 4 drie hoeden op.
static func hoeden(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"k": Color("#5A5374"), "K": Color("#443E5C"), "l": Color("#777095"), "y": Palet.GEEL[3], "Y": Palet.GEEL[4], "w": WIT[0], "o": OOG}
	var links: Array = ["......kkkk........", "....kkllkkk.......", "....kwwkkkkk......", "yyyykwokkkkk......", ".yYYkkkkkkkk......", "....kkkkkkkkk.....", "....klkkkkkkkk....", "....kllkkKkkkkk...", "....kkllkKKkkkkk..", ".....kkkkKKKKkkkK.", "......kkkkKKKKKKKK", ".......kkkkkk..KKK", "........Y..Y......", ".......YY.YY......"]
	var rechts: Array = ["......kkkk........", ".....kkkllkk......", "....kkkkkwwk......", "....kkkkkowkyyyy..", "....kkkkkkkkYYy...", "...kkkkkkkkk......", "..kkkkkkkklk......", ".kkkkkKkkllk......", "kkkkkKKkllkk......", "KkkkKKKKkkk.......", "KKKKKKKkkk........", "KKK..kkkkkk.......", "......Y..Y........", ".....YY.YY........"]
	var lijst: Array = []
	var los := {"stro": [16, 6], "bol": [-20, -6], "punt": [28, 12]}
	var op_: Array = [[], ["stro"], ["stro"], ["stro", "bol"], ["stro", "bol", "punt"]][k]
	for s: String in los: if not s in op_: lijst.append([Art.bak(hoedje({"soort": s})), los[s][0], los[s][1]])
	lijst.append([Teken.vel(rechts if k == 2 else links, kl, -9, -13), 0, 0])
	var y := -22
	for s: String in op_:
		lijst.append([Art.bak(hoedje({"soort": s})), 1 if k == 2 else 0, y])
		y -= {"stro": 8, "bol": 8, "punt": 0}[s]
	return M.samen(lijst)

## De waslijn met drie sokken, schuin langs de heg. 0 tot 3 wapperen, 4 en 5 de gele sok kijkt en praat, 6 hij draait zich om.
static func was(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	const B := 54
	var lijst: Array = [[M.draad(0, 0, B, B / 2, 6.0, WIT[1]), 0, 0]]
	var sok: Array = ["aaaaaa...", "wwwwww...", "aaaaaa...", "aaaaab...", "aaaaab...", "wwwwwb...", "aaaaab...", "aaaaaab..", "aaaaaaaab", "caaaawwab", "ccaaaaaab", ".cbbbbbb."]
	var kleuren := [Palet.ROOD, Palet.GEEL, Palet.BLAUW]
	for i in 3:
		var x := 7 + i * 16
		var y := roundi(x * 0.5 + sin(PI * x / B) * 6.0)
		var r: Array = kleuren[i]
		var kl := {"a": r[2], "b": r[3], "c": r[4] if i else r[3], "w": WIT[0], "k": OOG, "h": H[1], "r": Palet.ROOD[3]}
		var t: Array = sok.duplicate()
		var praat := i == 1 and k >= 4
		if praat and k in [4, 5]:
			t[3] = "awwaww..."
			t[4] = "awkawk..."
			t[6] = "aakkab..." if k == 4 else "aarrab..."
			if k == 5: t[7] = "aarraab.."
		if praat and k == 6:
			for j in t.size(): t[j] = (t[j] as String).reverse()
			t[3] = "...awwaww"
			t[4] = "...akwakw"
		if i == 2:
			t.insert(6, "aaaaab...")
		# wapperen: onderaan schuift de sok opzij
		var gang := 0.0 if praat else sin(k * PI * 0.5 + i * 1.1) * 1.6 + 1.0
		var breed := 15
		var uit := []
		for j in t.size():
			var s := roundi(gang * float(j) / t.size() * 1.6)
			uit.append(".".repeat(3 + s) + t[j] + ".".repeat(maxi(0, breed - 3 - s - 9)))
		lijst.append([Teken.vel(uit, kl, -6 + (-3 if praat and k == 6 else 0), 1), x, y])
		lijst.append([Teken.vel(["h", "h", "h"], kl, 0, -1), x, y])
		lijst.append([Teken.vel(["h", "h", "h"], kl, 0, -1), x - 3, y - 1])
	return M.samen(lijst)

## De hoop blad die een egel is. 0 een hoop blad, 1 oogjes en een neus, 2 hij knipoogt, 3 hij staat op pootjes, 4 stapje.
static func egel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var op := 2 if k >= 3 else 0
	for x in range(-9, 10):
		for z in range(-8, 9):
			var d := Vector2(x / 8.4, z / 7.2).length()
			if d <= 1.0: for y in maxi(1, roundi(sqrt(1.0 - d * d) * 7.0)): v.append({"x": x, "y": y + op, "z": z, "k": Jaar.ORANJE[5 if y < 2 else 4]})
	var lijst: Array = []
	var kl := {"z": Palet.ZAND[2], "Z": Palet.ZAND[4], "k": OOG, "w": WIT[0], "n": H[6], "r": Palet.ROZE[3]}
	lijst.append([Art.bak(v), 0, 0])
	# losse bladeren als dakpannen over elkaar, van achter naar voren
	const BLAD := [["..aa..", ".aabbd", "aabbbd", "abbbd.", ".dbd..", "d....."], ["..aa.", ".aabd", "aabbd", "abbbd", ".dbd.", "..d.."], [".aa...", "aabbd.", "abbbbd", ".abbbd", "..dbd.", "....d."], [".aa.aa.", "aabbabd", ".abbbd.", "..dbd..", "...d..."]]
	var plek_: Array = []
	for i in 130:
		var hoek := Ruis.punt(i, 1, 23) * TAU
		var ver := sqrt(Ruis.punt(i, 2, 23))
		var om := i >= 120                                       # de laatste tien liggen los om de hoop heen
		var x := cos(hoek) * (ver * 29.0 if not om else 35.0)
		var y := sin(hoek) * (ver * 15.0 if not om else 14.0) - (0.0 if om else (1.0 - ver * ver) * 9.0 + 1.0)
		if om and sin(hoek) < -0.2: continue
		plek_.append([y, x, i, om])
	plek_.sort_custom(func(a, b): return a[0] < b[0])
	for q in plek_:
		var nr := Ruis.heel(q[2], 5, 13)
		var r: Array = [Jaar.GOUD, Jaar.ORANJE, Jaar.ROOD, Jaar.GOUD, Jaar.ORANJE, Palet.AARDE][nr % 6]
		var licht: int = 1 if q[1] > 2 and q[0] < -8 else 0
		lijst.append([Teken.vel(BLAD[(nr >> 4) % 4], {"a": r[2 - licht], "b": r[3 - licht], "d": r[5 - licht]}, -3, -3), roundi(q[1]), roundi(q[0]) - (0 if q[3] else op * 2)])
	if k >= 3:                                              # vier pootjes; bij 4 zijn er twee opgetild
		var stap := 2 if k == 4 else 0
		for q in [[-17, 7 - stap], [-6, 11], [7, 11 - stap], [18, 7]]: lijst.append([Teken.vel([".ddd.", "dzzzd", "dzZzd", "dzzzd", "zzzzz", "zZzZz"], kl.merged({"d": H[5]}), -2, 0), q[0], q[1] - 2])
	if k >= 1:
		var g: Array = {1: ["..zzzzzzz..", ".zzzzzzzzz.", "zwkzzzzwkzz", "zkkzzzzkkzz", "zzzznnzzzzz", ".zzznnzzzz.", "..zzzzzzz.."],
			2: ["..zzzzzzz..", ".zzzzzzzzz.", "zwkzzzzzzzz", "zkkzzzzkkkz", "zzzznnzzzzz", ".zzkzzkzzz.", "..zzkkzzz.."]}.get(k, ["..zzzzzzz..", ".zzzzzzzzz.", "zwkzzzzwkzz", "zkkzzzzkkzz", "zrzznnzzrzz", ".zzkzzkzzz.", "..zzkkzzz.."])
		lijst.append([Teken.vel(g, kl, -5, -7), 1, 1 - op * 2])
	return M.samen(lijst)

## Een houten bord dat van ver kwam, scheef in de heg. soort: kasteel (paars, een kroontje) of moeras (groen, een theepot). kant x = aan de kopse kant.
static func wegwijs(p := {}) -> Array:
	var v: Array = []
	var kasteel: bool = p.get("soort", "kasteel") == "kasteel"
	var rand: Color = Palet.LILA[3] if kasteel else Palet.MOS[3]
	var helling := 0.22 if kasteel else -0.26
	var teken := ["k.k.k", "kkkkk", "kkkkk"] if kasteel else [".kkk..k", "kkkkkk.", "kkkkk.."]
	for a in range(-7, 8):
		for y in range(0, 11):
			if absi(a) == 7 and y in [0, 10]: continue
			var r := absi(a) == 7 or y in [0, 10]
			var kl: Color = rand if r else (H[0] if y % 4 else H[1])
			if y in [2, 4] and a > -5 and a < (5 if y == 4 else 3) and a != 0: kl = H[5]
			var ty := 8 - y
			if ty >= 0 and ty < 3 and a >= -3 and a + 3 < teken[ty].length() and teken[ty][a + 3] == "k": kl = Palet.GEEL[3] if kasteel else Palet.ROOD[3]
			v.append({"x": a, "y": y + roundi(a * helling), "z": 0, "k": kl})
	for y in 6: Vorm.bx(v, 1, -6 + y, -1, 2, 1, 1, H[4])
	if p.get("kant", "z") == "x":
		for q in v:
			var x: int = q["x"]
			q["x"] = q["z"]
			q["z"] = -x
	return v

## De vlaggetjes van het feest, langs de bovenrand gewaaid, met twee lampions. nacht: de lampions branden.
static func vlaggen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	const PUNTEN := [[0, 0], [40, 18], [84, 41], [118, 62]]
	var img := Image.create_empty(150, 96, false, Image.FORMAT_RGBA8)
	var o := Vector2(14, 8)
	var kl := [Palet.ROZE[2], Palet.GEEL[2], Palet.MINT[2], Palet.BLAUW[2]]
	var baan: Array[Vector2] = []
	for i in PUNTEN.size() - 1:
		var a := Vector2(PUNTEN[i][0], PUNTEN[i][1])
		var b := Vector2(PUNTEN[i + 1][0], PUNTEN[i + 1][1])
		var n := ceili(a.distance_to(b))
		for t in n: baan.append(a.lerp(b, float(t) / n) + Vector2(0, sin(PI * t / n) * 4.0) + o)
	for i in baan.size():
		if i % 12 != 6: continue
		var m := baan[i].round()
		var nr := i / 12
		var scheef := -0.35 + sin(k * PI * 0.5 + nr * 1.3) * 0.45
		if nr in [2, 8]:                                        # een lampion
			for y in range(-5, 6): for x in range(-5, 6):
				if Vector2(x / 4.6, y / 5.0).length() > 1.0: continue
				var c: Color = Palet.ROOD[2] if nr == 2 else Palet.GEEL[2]
				if p.get("nacht", false): c = Palet.LICHT if absi(x) < 3 else Palet.LICHT_D
				elif posmod(x, 3) == 0: c = c.darkened(0.12)
				elif x > 0 and y < 0: c = c.lightened(0.25)
				img.set_pixel(int(m.x) + x + roundi(scheef), int(m.y) + y + 7, c if absi(y) < 5 else H[5])
			continue
		for y in 9:
			for x in range(-4 + (y + 1) / 2, 5 - (y + 1) / 2):
				img.set_pixel(int(m.x) + x + roundi(y * scheef), int(m.y) + y + 1, (kl[nr % 4] as Color).darkened(0.16 if x == 4 - (y + 1) / 2 or y == 8 else 0.0))
	for q in baan: img.set_pixelv(Vector2i(q.round()), H[5])
	return Art.Plaat.new(img, -int(o.x), -int(o.y))

## Blaadjes die op de wind langs komen. 8 beeldjes.
static func waai(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(232, 70, false, Image.FORMAT_RGBA8)
	for i in 6:
		var t := fposmod(k / 8.0 / 2.0 + i / 6.0 + (0.5 if i % 2 else 0.0), 1.0)
		var x := roundi(226 - t * 222.0)
		var y := roundi(8 + i * 9 + sin(t * 9.0 + i) * 6.0)
		var rij: Array = [Jaar.GOUD, Jaar.ORANJE, Jaar.ROOD][i % 3]
		var vorm: Array = [[[0, 0, 1], [1, 0, 2], [2, 0, 2], [1, 1, 3], [2, 1, 3], [3, 1, 4]], [[1, 0, 1], [0, 1, 1], [1, 1, 2], [1, 2, 3], [2, 1, 3]], [[0, 1, 2], [1, 1, 2], [2, 1, 3], [1, 0, 1], [2, 0, 1], [3, 0, 4]]][(k + i) % 3]
		for q in vorm: if x + q[0] < 232 and y + q[1] >= 0: img.set_pixel(x + q[0], y + q[1], rij[q[2]])
	return Art.Plaat.new(img, 0, 0)

# ------------------------------------------------------------------ eromheen

## Een paal van de praatlijn, scheef gewaaid, met klimop en een koperen hoorntje. blad: er ligt een blad met een woord onder.
static func scheve_paal(p := {}) -> Art.Plaat:
	var lijst: Array = []
	lijst.append([M.draad(17, -61, 40, -70, 5.0), 0, 0])
	lijst.append([M.draad(1, -62, -12, -26, -3.0), 0, 0])                  # de afgewaaide kant krult los langs de paal
	var v := M.paalvorm()
	for q in v: q["x"] = q["x"] + q["y"] / 8
	lijst.append([Art.bak(v), 0, 0])
	lijst.append([M._hoorntje(), 6, -34])
	if p.get("blad", false): lijst.append([M.blad(), -9, 8])
	return M.samen(lijst)

## De donkere boog van de tunnel met het hart, ver weg in een heuveltje; de dijk loopt eronderdoor.
static func tunnelver(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("nacht", false)
	const B := 92
	var img := Image.create_empty(B, 52, false, Image.FORMAT_RGBA8)
	var bleek := Color("#C9D6DE")
	var zet := func(x: int, y: int, c: Color, ver := 0.24) -> void: if x >= 0 and y >= 0 and x < B and y < 52: img.set_pixel(x, y, c.lerp(bleek, ver))
	for x in B:
		var t := (x - 46.0) / 46.0
		var top := 50 - roundi(pow(maxf(0.0, 1.0 - t * t), 0.7) * 42.0)
		for y in range(top, 52):
			var rij: Array = Palet.MOS
			zet.call(x, y, rij[1 if y - top < 2 else (3 if Ruis.wolk(x, y * 2, 9.0, 3) > 0.52 else 2)])
	for x in range(24, 70):
		for y in range(14, 52):
			var d := Vector2(x - 46.5, minf(0.0, y - 38.0)).length()
			if d < 11.5: zet.call(x, y, Palet.GROT[5] if d < 9.5 else Palet.GROT[4], 0.12)
			elif d < 16.0: zet.call(x, y, Palet.STEEN[1] if int(atan2(minf(0.0, y - 38.0), x - 46.5) * 9.0 + (y / 5 if y > 38 else 0)) % 2 else Palet.STEEN[2], 0.1)
			elif d < 17.0: zet.call(x, y, Palet.STEEN[4])
	for r in 6:
		var rij: String = [".kk.kk.", "kkkkkkk", "kkkkkkk", ".kkkkk.", "..kkk..", "...k..."][r]
		for c in 7: if rij[c] == "k": zet.call(43 + c, 19 + r, Palet.ROZE[3] if c < 5 else Palet.ROZE[4], 0.0)
	for q in [[16, 17], [74, 20], [80, 27]]:                       # struikjes
		for x in range(-4, 5): for y in range(-4, 2): if Vector2(x, y * 1.2).length() < 4.4: zet.call(q[0] + x, q[1] + y, Jaar.ORANJE[3 if y < -1 else 4])
	if nacht: pass
	return Art.Plaat.new(img, -46, -46)

## Een knotwilg in de verte, bijna kaal.
static func knotwilg(p := {}) -> Art.Plaat:
	var kl := {"s": Palet.ROTS[4].lerp(Color("#C9D6DE"), 0.3), "S": Palet.ROTS[5].lerp(Color("#C9D6DE"), 0.3), "t": Palet.MOS[4].lerp(Color("#C9D6DE"), 0.25), "g": Jaar.GOUD[3]}
	var a: Array = ["t..t...t...t", ".t.t.g.t..t.", ".g.t.t.t.t..", "..t.tt.tt..t", "t.tt.t.t.tg.", ".tt.ssss.t..", "...sSssss...", "...ssSsss...", "....ssss....", "....sSss....", "....ssSs....", "....sSss....", "...sssss...."]
	if p.get("klein", false): a = a.slice(2, 11)
	return Teken.vel(a, kl)

# ------------------------------------------------------------------ los: hij rijdt weg

## De hele heg zonder grond, met alles wat erin zit, in een plaat; het voetpunt is het midden van de wagon (W in plekken/wagon/plek.gd).
## Het herfstblad is Jaar.GOUD en Jaar.ORANJE: het bladmasker vindt het vanzelf.
static func heg_rolt(p := {}) -> Art.Plaat:
	var op := func(x: float, z: float, y: float) -> Vector2i: return Vector2i(roundi((x - z) * 2.0), roundi(x + z - y * 2.0))
	var lijst: Array = [[Art.bak(heghuis()), 0, 0]]
	for d in LOS:
		var q: Vector2i = op.call(d[1], d[2], d[3])
		var m = tabel()[d[0]].call(d[4] if d.size() > 4 else {})
		lijst.append([Art.bak(m) if m is Array else m, q.x, q.y])
	return M.samen(lijst)

## De heg klein, in de verte achter aan de trein (ongeveer 60 breed), met de grote hoed, het pijpje en het bed. Voetpunt = midden onder.
static func heg_sleep(_p := {}) -> Art.Plaat:
	var v: Array = []
	for x in range(-14, 15):
		for z in range(-5, 6):
			for y in range(0, 19):
				var q := Vector3(maxf(0, absf(x) - 11.5), maxf(0, y - 15.5), maxf(0, absf(z) - 2.5))
				if q.length() > 2.9: continue
				if z > -2 and x < -2 and x > -13 and y > 3 and Vector2((x + 7.5) / 5.5, (y - 4) / 11.0).length() < 1.0: continue
				var n := Ruis.punt(x >> 1, (y >> 1) * 31 + (z >> 1), 9)
				var blad: bool = Ruis.vlek(x + z, y + z, 5.0, 12) > 0.55 and n > 0.35
				v.append({"x": x, "y": y, "z": z, "k": Jaar.GOUD[2 + int(n * 3.0)] if blad else _GROEN[2 + int(n * 3.0)]})
	Vorm.bx(v, -12, 4, -1, 10, 3, 6, WIT[0])                                # het bed
	for x in range(-8, -2): Vorm.bx(v, x, 5, -1, 1, 3, 7, _STREEP[posmod(x, 6)])
	Vorm.cil(v, -5, 18, -2, 0.8, 5, Color("#6B6480"))                       # het pijpje met het nest
	Vorm.cil(v, -5, 23, -2, 1.6, 1, H[4])
	Vorm.cil(v, 9, 18, 0, 3.4, 2, Palet.ROZE[2])                            # de grote hoed
	Vorm.cil(v, 9, 20, 0, 4.4, 1, Palet.ROZE[1])
	Vorm.cil(v, 9, 20, 0, 2.6, 1, Palet.ROZE[3])
	Vorm.bx(v, 4, 7, 6, 4, 5, 1, Palet.ROZE[2])                             # het gordijn
	for q in [[-1, 12, 2], [2, 11, 0], [5, 13, 1]]: Vorm.bx(v, q[0], q[1], 6, 1, 3, 1, [Palet.ROOD, Palet.BLAUW, Palet.GEEL][q[2]][2])
	return Art.bak(v)

## Wat er in en aan de heg zit: model, x, z, y in de maten van de wagon, instellingen. plek.gd zet dezelfde dingen neer.
const LOS := [
	["pijpje", -16, -7, 52], ["hoeden", 3, 4, 52], ["hoedrand", 25, -1, 52, {"kant": 0}], ["hoedrand", 25, -1, 52, {"kant": 1}],
	["bed", -19, 6, 8], ["briefje", -31, 5, 17],
	["hoedje", 31, 15, 42, {"soort": "klok", "scheef": -0.3}], ["hoedje", 38, -7, 38, {"soort": "pet", "scheef": 0.4}], ["hoedje", -36, 13, 12, {"soort": "muts", "scheef": 0.5}],
	["was", -2, 15, 43], ["wegwijs", 5, 15, 17, {"soort": "kasteel"}], ["gordijn", 26, 14, 14], ["wegwijs", 38, 2, 16, {"soort": "moeras", "kant": "x"}],
	["vlaggen", -34, 12, 51], ["mouw", -19, 6, 8], ["wiel", 14, 14, 0]]
