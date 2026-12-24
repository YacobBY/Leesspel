# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De wand van de gang, pixel voor pixel. Steen als een stapel kussens: rond, zacht, blauw en paars, onder een laag dak. Van links naar rechts: de donkere boog
## van de oude tunnel (daar komen de rails uit), een hoek, de scheve spleet naar buiten, en de wand met het deurtje.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const O := Vector2i(135, 96)
const X0 := 17.0                     ## de linker wand staat op x = X0, de rechter op z = Z0 (voxels)
const Z0 := 15.0
const HOEK_L := 58.0                 ## van hier tot HOEK_R kijk je recht op de achterwand
const HOEK_R := 204.0
const RAIL := 74.0                   ## de rails lopen langs z = RAIL
const STEEN := [Color("#CFCBF2"), Color("#ACA8E0"), Color("#8E8ACC"), Color("#7571B5"), Color("#605C9E"), Color("#4D4988"), Color("#3D3A72"), Color("#302D5E"), Color("#27254F")]
const RAND := [Color("#DCCDE4"), Color("#C2AED0"), Color("#A48FB8"), Color("#846F9E"), Color("#5E4D7E")]
const DIEP := [Color("#6C67A2"), Color("#5A558E"), Color("#4A457C"), Color("#3A3668"), Color("#2E2A57"), Color("#252148"), Color("#1F1C40")]

static func voet(x: float) -> float:
	if x < HOEK_L: return 169.0 + (HOEK_L - x) * 0.5
	if x > HOEK_R: return 160.0 + (x - HOEK_R) * 0.5
	var t := (x - HOEK_L) / (HOEK_R - HOEK_L)
	return lerpf(169.0, 160.0, t) - sin(t * PI) * 7.0

static func dak(x: float) -> float:
	return 25.0 + pow(absf(x - 150.0) / 135.0, 2.0) * 44.0 + (Ruis.vlek(x, 0.0, 19.0, 12) - 0.5) * 11.0 + (Ruis.vlek(x, 4.0, 6.0, 13) - 0.5) * 3.0

static func trap(rij: Array, t: float) -> Color:
	return rij[clampi(int(t), 0, rij.size() - 1)]

static func _zet(plek, x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= plek.b or y >= plek.h: return
	plek._kl[y * plek.b + x] = Art.rgb(k)
	plek._laag[y * plek.b + x] = plek.MUUR

# ------------------------------------------------------------------ de scheve spleet

const SPLEET := [Vector2(136, 158), Vector2(131, 141), Vector2(140, 125), Vector2(137, 108), Vector2(149, 91), Vector2(150, 74), Vector2(164, 57), Vector2(167, 41), Vector2(186, 27),
	Vector2(181, 44), Vector2(191, 56), Vector2(187, 71), Vector2(200, 86), Vector2(193, 101), Vector2(200, 116), Vector2(191, 131), Vector2(197, 146), Vector2(191, 158)]

static func in_spleet(x: float, y: float) -> bool:
	x += (Ruis.vlek(x, y, 5.0, 61) - 0.5) * 2.6
	var in_ := false
	var k := SPLEET.size() - 1
	for i in SPLEET.size():
		var a: Vector2 = SPLEET[i]
		var b: Vector2 = SPLEET[k]
		if (a.y > y) != (b.y > y) and x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x: in_ = not in_
		k = i
	return in_

## Hoe hoog de sneeuw op de drempel ligt, en waar je echt naar buiten kijkt (de wand is dik: links en onder zie je de binnenkant).
static func drempel(x: float) -> float: return 151.0 + sin(x * 0.13) * 1.6 + (Ruis.vlek(x, 0.0, 7.0, 66) - 0.5) * 2.0
static func open(x: float, y: float) -> bool:
	return y < drempel(x) and in_spleet(x, y) and in_spleet(x - 7.0, y + 2.0) and in_spleet(x - 3.5, y + 1.0)

# ------------------------------------------------------------------ steen als kussens

static func kussens(x: float, y: float, zaad: int, mb := 31.0, mh := 24.0) -> float:
	var wx := x + (Ruis.vlek(x, y, 12.0, zaad + 8) - 0.5) * 6.0
	var wy := y + (Ruis.vlek(x, y, 12.0, zaad + 9) - 0.5) * 5.0
	var ky := floori(wy / mh)
	var beste := 1e9
	var tweede := 1e9
	var wie := 0
	var q := Vector2.ZERO
	for j in range(-1, 2):
		var schuif := 0.5 * ((ky + j) & 1)
		var kx := floori(wx / mb - schuif)
		for i in range(-1, 2):
			var h := Ruis.heel(kx + i, ky + j, zaad)
			var d := Vector2(wx - (kx + i + schuif + 0.28 + 0.44 * (h & 255) / 255.0) * mb, (wy - (ky + j + 0.3 + 0.4 * (h >> 9 & 255) / 255.0) * mh) * mb / mh)
			var l := d.length()
			if l < beste:
				tweede = beste
				beste = l
				wie = h
				q = d
			elif l < tweede: tweede = l
	var rand := tweede - beste
	var t := ((wie >> 18) % 3) * 0.25
	if rand < 2.0: return t + 2.0
	var bol := clampf(1.0 - rand / 13.0, 0.0, 1.0)                 # 0 = midden op het kussen, 1 = aan de naad
	var naar := q.normalized().dot(Vector2(0.62, -0.78))
	t -= bol * naar * 1.55
	if rand < 4.5: t += 0.55
	if naar > 0.6 and bol > 0.25 and bol < 0.62: t -= 0.55
	return t

static func _wand(x: int, y: int) -> Color:
	var om := 0.22 if (x + y) % 2 else 0.0
	var hoog := voet(x) - y
	var t := 3.0 + kussens(x, y, 5) + om
	t += clampf((96.0 - y) / 62.0, 0.0, 1.0) * 1.6
	t += clampf((52.0 - x) / 70.0, 0.0, 1.0) * 0.9 + clampf((x - 236.0) / 34.0, 0.0, 1.0) * 0.8
	if hoog < 9.0: t += 0.6
	if y - dak(x) < 7.0: t += 1.0
	if x < HOEK_L: t += 0.35
	var c := trap(STEEN, t)
	# paars aan de randen, blauw bij de nacht
	var bij := Vector2(x - 166.0, (y - 104.0) * 0.62).length()
	if bij < 62.0: c = c.lerp(Color("#8FB4EA"), 0.30 if bij + om * 12.0 < 44.0 else 0.15)
	else: c = c.lerp(Color("#8A5FA8"), clampf((bij - 62.0) / 200.0, 0.0, 0.26))
	return c

# ------------------------------------------------------------------ de boog van de oude tunnel

const BR := 11.0
const BH := 10.0
## [u, y] in voxels op de linker wand: u = 0 midden tussen de rails.
static func op_links(x: float, y: float) -> Vector2:
	var z := X0 - (x - O.x) / 2.0
	return Vector2(z - RAIL, (O.y + X0 + z - y) / 2.0)
static func in_boog(q: Vector2, r := BR) -> bool:
	return absf(q.x) < r and (q.y < BH or Vector2(q.x, q.y - BH).length() < r)

static func _lijst(q: Vector2) -> Color:
	if q.y < 0.0 or not in_boog(q, BR + 4.6): return Color(0, 0, 0, 0)
	var ver: float
	var w: float
	if q.y < BH:
		ver = absf(q.x) - BR
		w = (q.y - BH) / 5.4 + (100 if q.x > 0 else 0)
	else:
		var r := Vector2(q.x, q.y - BH)
		ver = r.length() - BR
		w = atan2(r.y, r.x) * (BR + 2.0) / 5.4 + 40
	var in_ := w - floorf(w)
	if in_ < 0.13 or ver > 4.1: return RAND[4]
	var i := 1 + Ruis.heel(floori(w), 3, 5) % 2
	if ver > 3.3 or in_ > 0.8: i -= 1
	if ver < 0.8: i += 1
	return RAND[i]

## In de boog: de vloer en de zijwand lopen een paar meter door en dan is het donker. Zacht donker, geen zwart.
static func _tunnel(x: int, y: int) -> Color:
	var om := 0.3 if (x + y) % 2 else 0.0
	var v := Vector2((y - O.y + (x - O.x) / 2.0) / 2.0, (y - O.y - (x - O.x) / 2.0) / 2.0)
	if v.x < X0 and absf(v.y - RAIL) < BR:
		var diep := X0 - v.x
		return trap(DIEP, diep / 2.7 + om)
	var xw := RAIL - BR + (x - O.x) / 2.0
	var yw := (O.y + xw + RAIL - BR - y) / 2.0
	if xw < X0 and yw >= 0.0 and yw < BH + 5.0:
		var diep := X0 - xw
		var naad := fposmod(yw, 5.0) < 0.9 or fposmod(diep + (int(yw / 5.0) & 1) * 4.0, 8.0) < 0.8
		return trap(DIEP, 1.0 + diep / 3.4 + (0.8 if naad else 0.0) + om)
	return DIEP[6]

# ------------------------------------------------------------------ alles bij elkaar

static func schilder(plek) -> void:
	for x in plek.b:
		var c := dak(x)
		for y in range(0, 214):
			if y > voet(x) + 3.0 and not (x < HOEK_L and in_boog(op_links(x, y)) ): continue
			var q := op_links(x, y)
			if x < HOEK_L and q.y >= -0.6:
				if in_boog(q):
					_zet(plek, x, y, _tunnel(x, y))
					continue
				var k := _lijst(q)
				if k.a > 0.0:
					_zet(plek, x, y, k.lerp(STEEN[5], 0.12 + clampf((30 - x) / 60.0, 0.0, 0.4)))
					continue
			if in_spleet(x, y) or (y >= drempel(x) and x > 132 and x < 196):
				_zet(plek, x, y, _binnenkant(x, y))
				continue
			if y < c:
				_zet(plek, x, y, _dak(x, y, c))
				continue
			var k2 := _wand(x, y)
			# een randje maanlicht om de spleet
			if in_spleet(x + 3, y + 1) and x < 175: k2 = k2.lerp(STEEN[7], 0.35)
			elif in_spleet(x - 2, y + 1) or in_spleet(x, y + 2): k2 = STEEN[1] if (x + y) % 3 else STEEN[0]
			_zet(plek, x, y, k2)

## De dikte van de wand in de spleet: daar strijkt het maanlicht langs. Onderin ligt sneeuw.
static func _binnenkant(x: int, y: int) -> Color:
	if y >= drempel(x):
		var d := y - drempel(x)
		return Palet.SNEEUW[0 if d < 2.5 else (1 if d < 5.0 else (2 if d < 8.0 else 3))]
	var t := 1.2 + kussens(x * 1.6, y, 9, 20.0, 17.0) * 0.8 + (0.25 if (x + y) % 2 else 0.0) + clampf((70.0 - y) / 40.0, 0.0, 1.0)
	return trap(STEEN, clampf(t, 0.0, 4.0)).lerp(Color("#A9CDF4"), 0.35)

static func _dak(x: int, y: int, c: float) -> Color:
	var t := 6.1 + kussens(x, y * 1.3, 17, 38.0, 22.0) * 0.55 + (0.25 if (x + y) % 2 else 0.0)
	if y > c - 1.5: t = 7.6
	elif y > c - 4.0: t -= 0.9
	var h := Ruis.heel(x, y, 71)
	if h % 331 == 0: return STEEN[2]
	return trap(STEEN, clampf(t, 5.0, 8.0)).lerp(Color("#6A3F7E"), 0.22)

## Donker waar wand en vloer elkaar raken. Met na_grond().
static func naad(plek) -> void:
	for x in plek.b:
		if x < HOEK_L and in_boog(op_links(x, voet(x) - 1.0)): continue
		var v := ceili(voet(x))
		var sneeuw: bool = x > 134 and x < 194
		for d in 7:
			var i: int = (v + d) * plek.b + x
			if plek._laag[i] != plek.GROND: continue
			if sneeuw:
				if d < 7 - absf(x - 164.0) / 8.0 + (Ruis.vlek(x, 0.0, 6.0, 67) - 0.5) * 5.0: plek._kl[i] = Art.rgb(Palet.SNEEUW[2 if d < 2 else (3 if d < 5 else 4)])
				continue
			var f := 0.72 if d < 2 else (0.84 if d < 4 or (x + d) % 2 else 0.93)
			plek._kl[i] = Art._donker(plek._kl[i], Vector3(f, f, minf(1.0, f + 0.06)))

## De rails: uit het donker van de boog tot onder het stootblok.
static func rails(plek, tot: float) -> void:
	for y in range(150, 280):
		for x in range(0, 170):
			var i: int = y * plek.b + x
			var v: Vector2 = plek.voxel(x, y)
			if v.x > tot or absf(v.y - RAIL) > 11.2: continue
			var in_gang: bool = x < HOEK_L and v.x < X0
			if in_gang and not in_boog(op_links(x, y)): continue
			if absf(v.x - X0) < 3.2 and absf(v.y - RAIL) < BR and plek._laag[i] != plek.LUCHT:                 # de drempel van de tunnel: vloer, geen rand
				plek._laag[i] = plek.GROND
				plek._kl[i] = Art.rgb(DIEP[0 if v.x > X0 + 0.8 - 1.2 * float((x + y) % 2) else 1])
				in_gang = v.x < X0
			if not in_gang and plek._laag[i] != plek.GROND: continue
			var u := absf(v.y - RAIL)
			var k: Color
			if absf(u - 8.0) < 0.62: k = Color("#E3E2F6")
			elif absf(plek.voxel(x, y - 1).y - RAIL) < 8.62 and absf(plek.voxel(x, y - 1).y - RAIL) > 7.38: k = Color("#6D6796")
			else:
				var om := fposmod(v.x + 2.0, 6.6)
				if u > 10.6 - Ruis.punt(floori(v.x / 6.6), 1, 3) * 1.2 or om > 3.1: continue
				k = Palet.HOUT[5] if om > 2.5 else (Palet.HOUT[3] if Ruis.vlek(v.y * 0.7, v.x * 3.0, 3.0, 6) > 0.45 else Palet.HOUT[4])
				k = k.lerp(STEEN[3], 0.28)
			if in_gang: k = k.lerp(DIEP[6], clampf((X0 - v.x) / 13.0, 0.1, 1.0))
			plek._kl[i] = Art.rgb(k)
