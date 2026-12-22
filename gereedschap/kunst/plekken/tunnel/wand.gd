# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De wanden van de tunnel, pixel voor pixel: aardlagen als een taart, links een gemetselde boog met licht aan het eind,
## rechts een poort waar het zeegroen van de grot in schijnt, en bovenaan de aarde met wortels.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Jaar := preload("res://kern/jaargetijde.gd")

const O := Vector2i(160, 110)                          ## de hoek van de tunnel: voxel (0, 0, 0)

## [bovenkant in voxels, licht, midden, donker], van de vloer omhoog
const LAGEN := [
	[7.0, Color("#A68BB0"), Color("#957AA0"), Color("#82698E")],
	[16.0, Color("#CFA3AE"), Color("#BF92A0"), Color("#AC8092")],
	[22.0, Color("#EBB094"), Color("#DD9F85"), Color("#C98C79")],
	[27.0, Color("#FBE9CE"), Color("#F1D9BC"), Color("#DEC1A8")],
	[36.0, Color("#DDA193"), Color("#CD9186"), Color("#B97F7B")],
	[40.0, Color("#F5D2A4"), Color("#E9C293"), Color("#D3A985")],
	[50.0, Color("#C08F8C"), Color("#B08082"), Color("#9D7078")],
	[999.0, Color("#96737A"), Color("#87656F"), Color("#765763")]]
const DONKER := Color("#3C2E4E")
const WARM := Color("#FFDFA6")
const RECHTS := Vector3(0.86, 0.85, 0.95)

## De lampen aan het snoer: pixel, straal.
const LAMPEN := [[Vector2(20, 60), 52.0], [Vector2(160, 66), 78.0], [Vector2(256, 72), 50.0], [Vector2(90, 40), 44.0]]

# --- de boog naar het station (linker wand; a loopt langs z)
const BOOG_A := 44.0
const BOOG_R := 18.0
const BOOG_Y := 22.0
const VLUCHT := Vector2(8.0, 16.0)                     ## daar komen alle lijnen samen: iets naar links en omhoog
const OOG := 21.0
const EIND := 3.5
# --- de poort naar de grot (rechter wand; a loopt langs x)
const POORT_A := 28.0
const POORT_B := 13.0
const POORT_H := 30.0
const VLUCHT2 := Vector2(4.5, 12.0)

## Pixel -> [links?, a (voxels langs de wand), y (voxels hoog)]
static func waar(x: int, y: int) -> Array:
	var links := x < O.x
	var ap := (O.x - 1 - x) if links else (x - O.x)
	return [links, ap / 2.0, (O.y + ap / 2 - y) / 2.0]

static func _zet(plek, x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= plek.b or y >= plek.h: return
	plek._kl[y * plek.b + x] = Art.rgb(k)
	plek._laag[y * plek.b + x] = plek.MUUR

static func _trap(rij: Array, t: float) -> Color: return rij[clampi(int(t), 0, rij.size() - 1)]

static func in_boog(u: float, y: float, r := BOOG_R) -> bool:
	if absf(u) > r: return false
	return y <= BOOG_Y or Vector2(u, y - BOOG_Y).length() <= r

static func in_poort(u: float, y: float) -> bool:
	return absf(u) <= POORT_B and y <= POORT_H - maxf(0.0, absf(u) - 8.0)

## Zo ver als je de lijn vanaf het vluchtpunt kunt rekken tot de rand van de opening: 1 = vooraan, groter = dieper.
static func _rek(vorm: Callable, v: Vector2, p: Vector2) -> float:
	var lo := 1.0
	var hi := 60.0
	for i in 13:
		var m := (lo + hi) / 2.0
		var q := v + (p - v) * m
		if q.y >= 0.0 and vorm.call(q.x, q.y): lo = m
		else: hi = m
	return lo

# ------------------------------------------------------------------ licht en rots

static func licht(x: float, y: float) -> float:
	var b := 0.0
	for l in LAMPEN: b = maxf(b, 1.0 - (Vector2(x, y) - l[0]).length() / l[1])
	return b

static func _facet(x: float, y: float, zaad: int, mb: float, mh: float) -> int:
	var wx := x + (Ruis.vlek(x, y, 11.0, zaad + 8) - 0.5) * 9.0
	var wy := y + (Ruis.vlek(x, y, 11.0, zaad + 9) - 0.5) * 6.0
	var kx := floori(wx / mb)
	var ky := floori(wy / mh)
	var beste := 1e9
	var tweede := 1e9
	var q := Vector2.ZERO
	var wie := 0
	for i in range(-1, 2):
		for j in range(-1, 2):
			var h := Ruis.heel(kx + i, ky + j, zaad)
			var d := Vector2(wx - (kx + i + 0.12 + 0.76 * (h & 255) / 255.0) * mb, (wy - (ky + j + 0.12 + 0.76 * (h >> 9 & 255) / 255.0) * mh) * mb / mh * 0.8)
			var l := d.length()
			if l < beste:
				tweede = beste
				beste = l
				q = d
				wie = h
			elif l < tweede: tweede = l
	if tweede - beste < 1.4: return 2
	if q.x - q.y > 6.0 and tweede - beste < 9.0: return 0
	return 1 if (wie >> 18) % 4 else 0

## De aardlaag bij een plek; s loopt door om de hoek heen (links onder nul).
static func laag(s: float, y: float) -> Array:
	var golf := (Ruis.vlek(s + 300.0, 0.0, 30.0, 4) - 0.5) * 9.0 + (Ruis.vlek(s + 300.0, 5.0, 9.0, 6) - 0.5) * 2.4 + s * 0.05
	if s > 47.0: golf -= 6.0                            # een breuk: hier is de aarde ooit verschoven
	var h := y - golf
	var i := 0
	while h > LAGEN[i][0]: i += 1
	var onder: float = LAGEN[i - 1][0] if i > 0 else -99.0
	return [i, h - onder, LAGEN[i][0] - h]

static func _rots(x: int, y: int, m: Array) -> Color:
	var s: float = -m[1] if m[0] else m[1]
	var l := laag(s, m[2])
	var k: Array = LAGEN[l[0]]
	var f := _facet(s * 2.0, m[2] * 2.0, 11 + l[0], 46.0, 18.0)
	if l[2] < 0.6: f = 0                               # elke laag heeft een licht randje boven en een schaduw eronder
	elif l[1] < 0.6: f = 2
	var c: Color = k[1 + f]
	# steentjes en schelpjes in de lichte lagen
	if l[0] in [3, 5] and Ruis.heel(int(s * 2.0) >> 1, int(m[2] * 2.0) >> 1, 17) % 23 == 0: c = k[3]
	return belicht(c, x, y, m[0], m[2])

static func belicht(c: Color, x: int, y: int, links: bool, hoog: float, sterk := 1.0) -> Color:
	var om := 0.05 if (x + y) % 2 else 0.0
	var b := licht(x, y) + om
	if not links: c = Color(c.r * RECHTS.x, c.g * RECHTS.y, c.b * RECHTS.z)
	if b > 0.70: return c.lerp(WARM, 0.46 * sterk)
	if b > 0.50: return c.lerp(WARM, 0.27 * sterk)
	if b > 0.30: return c.lerp(WARM, 0.11 * sterk)
	var d := 0.10 if b > 0.10 else (0.22 if b > -0.12 else 0.32)
	if hoog < 3.0: d += 0.10
	return c.lerp(DONKER, d)

# ------------------------------------------------------------------ de gemetselde boog

const STEEN := [Color("#F7DCC4"), Color("#E9BFA8"), Color("#D9A08E"), Color("#C08579"), Color("#9C6A6B")]
const GANG := [Color("#40304F"), Color("#573F58"), Color("#744F60"), Color("#956669"), Color("#B78072"), Color("#D8A181"), Color("#F1C79B"), Color("#FFE8C2")]

## De lijst van losse stenen om de boog; geeft doorzichtig buiten de lijst.
static func _lijst(u: float, y: float) -> Color:
	if y < 0.0 or not in_boog(u, y, BOOG_R + 5.0): return Color(0, 0, 0, 0)
	var ver: float
	var w: float
	if y <= BOOG_Y:
		ver = absf(u) - BOOG_R
		w = (y - BOOG_Y) / 6.6
	else:
		var q := Vector2(u, y - BOOG_Y)
		ver = q.length() - BOOG_R
		w = atan2(q.y, absf(q.x)) * (BOOG_R + 2.0) / 6.0
	var nr := floori(w)
	var in_ := w - nr
	var sluit := y > BOOG_Y and absf(u) < 3.4
	if sluit:                                         # de sluitsteen
		if absf(u) > 2.7 or ver > 4.4: return STEEN[4]
		return STEEN[0] if ver > 3.6 else STEEN[1]
	if in_ < 0.13 or ver > 4.5: return STEEN[4]
	var k := 1 + (Ruis.heel(nr, 1 if u > 0 else 2, 5) % 2)
	if in_ > 0.85 or ver > 3.8: k -= 1
	if ver < 0.8: k += 1
	return STEEN[k]

static func _tunnel(x: int, y: int, u: float, h: float) -> Color:
	var p := Vector2(u, h)
	var t := _rek(in_boog, VLUCHT, p)
	var om := 0.4 if (x + y) % 2 else 0.0
	if t > EIND: return _buiten(x, y)
	var q := VLUCHT + (p - VLUCHT) * t
	var diep := (t - 1.0) * OOG
	# licht: van de kamer hier, van een lamp halverwege, en van het daglicht aan het eind
	var l := maxf(0.9 - diep / 9.0, 0.0) * 1.4 + maxf(0.0, 1.0 - absf(diep - 22.0) / 11.0) * 3.0 + pow(clampf(diep / 50.0, 0.0, 1.0), 2.0) * 7.0
	if q.y < 0.35:
		var over := absf(q.x)
		if absf(over - 6.0) < 0.9 + t * 0.12: return _trap(GANG, l + 3.4 + om)
		if over < 9.6 and fposmod(diep + 5.0, 8.0) < 3.6 and t < 3.3: return _trap(GANG, l + 1.9 + om)
		return _trap(GANG, l + 1.0 + om)
	# ribben: om de zoveel meter een gemetselde ring
	for r: float in [13.0, 28.0, 43.0]:
		if diep > r and diep < r + 4.4: return _trap(GANG, l + (2.6 if diep < r + 1.4 else 1.9) + om * 0.5)
		if diep >= r + 4.4 and diep < r + 7.0: l -= 0.6
	var rond := q.y if q.y <= BOOG_Y else BOOG_Y + atan2(q.y - BOOG_Y, absf(q.x)) * BOOG_R
	var kant := 0.5 if q.x < -4.0 else (-0.4 if q.x > 6.0 else 0.0)
	var rij := floori(rond / 3.4)
	if t < 2.6 and (fposmod(rond, 3.4) < 0.42 * t or fposmod(diep + (rij & 1) * 4.0, 8.0) < 0.55 * t): l -= 0.7
	elif Ruis.heel(rij, floori((diep + (rij & 1) * 4.0) / 8.0), 7) % 5 == 0: l += 0.45
	return _trap(GANG, l + 0.9 + kant + om * 0.6)

## Het eind van de tunnel: een stukje dag, met het stationnetje.
static func _buiten(x: int, y: int) -> Color:
	var m := waar(x, y)
	var u: float = m[1] - BOOG_A - VLUCHT.x
	var h: float = m[2] - VLUCHT.y
	var q := Vector2i(-roundi(u * 2.0) + 7, 12 - roundi(h * 2.0 - u * 0.5))
	if q.y >= 0 and q.y < STATION.size() and q.x >= 0 and q.x < STATION[0].length() and STATION[q.y][q.x] != ".":
		var c: Color = ST_KL[STATION[q.y][q.x]]
		return Palet.SNEEUW[1] if Jaar.nu == "winter" and (q.y == 0 or STATION[q.y - 1][q.x] == "." or STATION[q.y - 2][q.x] == ".") and q.y < 9 else (Jaar.gras(3) if Jaar.nu != "" and STATION[q.y][q.x] == "g" else c)
	if q.y < 7: return (Color("#CDEBF5") if q.y < 1 else Color("#E4F4F3")) if Jaar.nu == "" else Jaar.LUCHT[Jaar.nu][3 if q.y < 1 else 5]
	if q.y >= 17: return Palet.ZAND[1] if Jaar.nu != "winter" else Jaar.PLAT[0]
	return Palet.GRAS[1] if Jaar.nu == "" else (Palet.SNEEUW[0] if Jaar.nu == "winter" else Jaar.gras(1))

## Het stationnetje van de plek hiernaast: paars dak met een torentje, en een gele klok.
const STATION := [
	"......y...........",
	".....rrR..........",
	"....rrrRR.........",
	"...rrrrrRRrrrr....",
	"..rrrrrrRRRrRRR...",
	"...wwyywwWwwwW....",
	"...wwyywwWwkkW....",
	"...wwwwwwWwkkW..g.",
	"g..wwbbwwWwwwW.ggg",
	"gg.wwbbwwWwwwWgggg",
	"zzzzzzzzzzzzzzzzzz"]
const ST_KL := {"r": Color("#A98FD0"), "R": Color("#8A72B4"), "w": Color("#FFF6DC"), "W": Color("#E6D3BC"), "k": Color("#8DBCE4"), "b": Color("#5FA79A"), "y": Color("#F2B84E"), "g": Color("#97C680"), "z": Color("#F8E4BD")}

# ------------------------------------------------------------------ de poort naar de grot

const KIL := [Color("#33284A"), Color("#40345A"), Color("#4E446E"), Color("#5A5A88"), Color("#5C7BA4"), Color("#67A0BC"), Color("#86C6CF"), Color("#B4E4DD")]

static func _grotgang(x: int, y: int, u: float, h: float) -> Color:
	var p := Vector2(u, h)
	var t := _rek(in_poort, VLUCHT2, p)
	var om := 0.5 if (x + y) % 2 else 0.0
	var q := VLUCHT2 + (p - VLUCHT2) * t
	var diep := (t - 1.0) * 18.0 + (Ruis.vlek(q.x + 40.0, q.y, 6.0, 12) - 0.5) * 5.0
	var gloed := 1.0 - Vector2(p.x - 6.5, (p.y - 9.0) * 0.9).length() / 17.0
	var l := 0.3 + clampf(gloed, 0.0, 1.0) * 6.0
	if diep > 19.0: return _trap(KIL, l + 1.5 + om)                           # de bocht: daar komt het licht vandaan
	if q.y < 0.35:
		var over := absf(q.x)
		if absf(over - 6.0) < 1.0 + t * 0.1: return _trap(KIL, l + 2.9 + om)
		if over < 9.2 and fposmod(diep + 5.0, 7.8) < 3.3: return _trap(KIL, l + 1.6 + om)
		return _trap(KIL, l + 0.8 + om)
	var f := _facet(q.x * 3.0 + diep * 2.0, q.y * 3.0, 31, 22.0, 18.0)
	return _trap(KIL, l + [0.9, 0.3, -0.6][f] + om * 0.6 + (0.5 if q.x < 0.0 else 0.0))

## Een spitse steen: voet (x, y), hoog, halve breedte, helling, kleuren.
static func _kristal(plek, x0: int, y0: int, hoog: int, half: float, schuin: float, rij: Array) -> void:
	for y in hoog:
		var w := minf(half, (hoog - y) * 0.75)
		var m := x0 + y * schuin
		for x in range(floori(m - w - 1.0), ceili(m + w + 1.0) + 1):
			var u := x - m
			if absf(u) > w + 0.9: continue
			_zet(plek, x, y0 - y, rij[4] if absf(u) > w else (rij[0] if u > w * 0.25 else (rij[1] if u > -w * 0.4 else rij[2])))

# ------------------------------------------------------------------ de aarde bovenaan

static func plafond(x: float) -> float:
	return 8.0 + Ruis.wolk(x, 0.0, 30.0, 13) * 14.0 + maxf(0.0, absf(x - 135.0) - 96.0) * 0.22

const AARDE := [Color("#7B5A62"), Color("#674A57"), Color("#543C4D"), Color("#443144")]

## Een wortel die naar beneden kronkelt.
static func wortel(plek, x0: float, y0: float, lang: float, zaad: int, dik := 1.6) -> void:
	var x := x0
	for i in int(lang):
		x += (Ruis.vlek(i, zaad, 7.0, 3) - 0.5) * 1.5
		var w := dik * (1.0 - i / lang) + maxf(0.0, 3.0 - i) * 0.5
		for d in range(-2, 3):
			if absf(d) > w + 0.3: continue
			_zet(plek, roundi(x + d), int(y0) + i, Color("#B08A7C") if d > 0 or w < 0.7 else Color("#8D6A68"))
		if i > 4 and Ruis.heel(i, zaad, 9) % 9 == 0:
			var kant := 1 if Ruis.heel(i, zaad, 5) % 2 else -1
			for j in 5: _zet(plek, roundi(x + kant * (1 + j)), int(y0) + i + j / 2, Color("#A07B72"))

# ------------------------------------------------------------------ alles bij elkaar

## Schildert alles achter de vloer: de eerste stap van bouw().
static func schilder(plek) -> void:
	for y in 250:
		for x in plek.b:
			var m := waar(x, y)
			if m[2] < -1.0: continue
			var k: Color
			if m[0]:
				var u: float = m[1] - BOOG_A
				if in_boog(u, m[2]):
					_zet(plek, x, y, _tunnel(x, y, u, maxf(0.0, m[2])))
					continue
				k = _lijst(u, m[2])
				if k.a > 0.0:
					_zet(plek, x, y, belicht(k, x, y, true, 9.0, 0.7))
					continue
			else:
				var u: float = m[1] - POORT_A
				if in_poort(u, m[2]):
					_zet(plek, x, y, _grotgang(x, y, u, maxf(0.0, m[2])))
					continue
			_zet(plek, x, y, _rots(x, y, m))
	# glinsterstenen om de bocht
	_kristal(plek, 226, 124, 24, 3.4, 0.12, Palet.MINT)
	_kristal(plek, 220, 124, 13, 2.6, -0.22, Palet.ROZE)
	_kristal(plek, 233, 127, 15, 2.6, 0.24, Palet.BLAUW)
	# een visje van heel lang geleden, in de steen; het loopt met de laag mee omhoog
	var vis := ["a....a.a.a..aaa..", "aa...a.a.a.aaaaa.", ".aa..a.a.a.aabaaa", "..aaaaaaaaaaaaaa.", ".aa..a.a.a.aaaaaa", "aa...a.a.a..aaa..", "a.....a.a........"]
	for y in vis.size():
		for x in vis[y].length():
			if vis[y][x] == ".": continue
			var py: int = 113 + y - x / 2
			_zet(plek, 123 + x, py + 1, Color("#A5757A"))
	for y in vis.size():
		for x in vis[y].length():
			if vis[y][x] != ".": _zet(plek, 123 + x, 113 + y - x / 2, Color("#FBE9D0") if vis[y][x] == "a" else Color("#8A5F68"))
	# de aarde boven je hoofd
	for x in plek.b:
		var c := plafond(x)
		for y in int(c) + 1:
			var f := _facet(x, y * 1.5, 41, 26.0, 16.0)
			_zet(plek, x, y, AARDE[3] if y > c - 1.5 else AARDE[clampi(1 + f - (1 if y > c - 7.0 else 0) + (1 if y < 6 else 0), 0, 3)])
