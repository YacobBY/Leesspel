# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De wand van de grot, pixel voor pixel: een boog naar het strand, een nis naar een verre zaal, het plafond en de druipstenen.
## Het licht komt van de grote glinstersteen: dichtbij zeegroen en licht, langs de rand donker paars.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const LICHT := Vector2(178, 118)                       ## hier schijnt de glinstersteen
const RAMP := [Color("#B9B2CC"), Color("#9E96B8"), Color("#837BA2"), Color("#6A638A"), Color("#544E72"), Color("#413C5B"), Color("#352F4E")]

static func tint(t: float) -> Color:
	t = clampf(snappedf(t, 0.5), 0.0, RAMP.size() - 1.0)
	var i := mini(int(t), RAMP.size() - 2)
	return RAMP[i].lerp(RAMP[i + 1], t - i)

## Zet een pixel als muur (dan valt er later ook licht op).
static func _zet(plek, x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= plek.b or y >= plek.h: return
	plek._kl[y * plek.b + x] = Art.rgb(k)
	plek._laag[y * plek.b + x] = plek.MUUR

# ------------------------------------------------------------------ de boog naar het strand (in de linker wand, die schuin wegloopt)

const BOOG_X := 80                                    ## rechterkant van de boog
const BOOG_B := 60.0
const BOOG_H := 74.0
static func voet_links(x: float) -> float: return 146.0 + (BOOG_X - x) * 0.5

static func _boog(u: float, v: float) -> bool:
	if v < 0.0: return u > 0.0 and u < BOOG_B
	var r := pow(absf(u - BOOG_B / 2.0) / (BOOG_B / 2.0), 2.3) + pow(v / BOOG_H, 2.3)
	return r < 1.0 + (Ruis.vlek(u + 40.0, v, 9.0, 4) - 0.5) * 0.34

## 0 = wand, 1 = open, 2 = de dikte van de wand (daar valt daglicht op)
static func boog(x: int, y: int) -> int:
	var u := float(BOOG_X - x)
	var v := voet_links(x) - y
	if not _boog(u, v): return 0
	return 1 if _boog(u - 9.0, v - 9.0) else 2

# ------------------------------------------------------------------ de gang naar de tunnel (rechter wand, loopt schuin naar voren)

const GANG_X := 228
const GANG_B := 38.0
static func voet_rechts(x: float) -> float: return 148.0 + (x - GANG_X) * 0.5

## Kleur van de gang, of doorzichtig: donker, met verderop een tweede stut en een lampje.
static func _gang(x: int, y: int) -> Color:
	var u := float(x - GANG_X)
	var v := voet_rechts(x) - y
	if u < 0.0 or u > GANG_B or v > 56.0 or v < -3.0: return Color(0, 0, 0, 0)
	var c := Color("#5A4A60") if u < 7.0 - v * 0.03 else Color("#46395A")
	if u < 2.0: c = Color("#6E5A6C")
	# dieper de gang in: alles schuift naar de hoek toe en wordt kleiner
	var a := u - 6.0
	var b := v - 7.0
	if a > 2.0 and b > 0.0:
		c = Color("#3E3354")
		if a < 28.0 and b < 44.0:
			var stut := a < 6.0 or a > 24.0 or b > 39.0
			c = Color("#6B5358") if stut else Color("#352C4A")
	elif v < 8.0: c = Color("#6A5C78")
	return c

# ------------------------------------------------------------------ de nis naar de verre zaal

static func nis(x: int, y: int) -> float:
	var u := (x - 178.0) / 39.0
	var v := (150.0 - y) / 104.0
	if v < 0.0: return 1.0 - absf(u)
	return 1.0 + (Ruis.vlek(x, y, 12.0, 21) - 0.5) * 0.26 - pow(absf(u), 2.2) - pow(v, 2.4)

const ZAAL := [Color("#A9DCDD"), Color("#86C3D0"), Color("#6CA6C2"), Color("#5B8AB0"), Color("#4F719C"), Color("#475B87"), Color("#3E4871")]

static func _ver(x: int, y: int) -> Color:
	# nevelige zaal: licht van onderen, met rijen druipstenen als scherm
	var d := Vector2((x - 178.0) * 1.1, y - 128.0).length() / 26.0
	var t := 0.6 + d + (Ruis.vlek(x, y * 2.0, 13.0, 3) - 0.5) * 0.9
	for laag in 2:
		var stap: float = [13.0, 21.0][laag]
		for k in range(floori(x / stap) - 1, floori(x / stap) + 2):
			var h := Ruis.heel(k, laag, 31)
			var cx := k * stap + h % 9
			var lang: float = [22.0, 34.0][laag] + (h >> 5) % 26
			var w: float = [3.4, 4.6][laag] * (1.0 - (y - 44.0) / lang)
			if absf(x - cx) < w: t = maxf(t, 0.0) + [0.9, 1.7][laag]
			var op: float = [12.0, 20.0][laag] + (h >> 11) % 12
			w = [4.0, 5.6][laag] * (1.0 - (150.0 - y) / op)
			if absf(x - cx - 7.0) < w: t += [0.9, 1.6][laag]
	return ZAAL[clampi(int(t + (0.25 if (x + y) % 2 else 0.0)), 0, 6)]

# ------------------------------------------------------------------ de rots zelf

## Grote platte vlakken; de kant naar het licht is lichter. Geeft een trap in RAMP.
static func rots(x: float, y: float, zaad: int, mb := 36.0, mh := 27.0) -> float:
	var wx := x + (Ruis.vlek(x, y, 11.0, zaad + 8) - 0.5) * 10.0
	var wy := y + (Ruis.vlek(x, y, 11.0, zaad + 9) - 0.5) * 9.0
	var kx := floori(wx / mb)
	var ky := floori(wy / mh)
	var beste := 1e9
	var tweede := 1e9
	var wie := 0
	var q := Vector2.ZERO
	for i in range(-1, 2):
		for j in range(-1, 2):
			var h := Ruis.heel(kx + i, ky + j, zaad)
			var d := Vector2(wx - (kx + i + 0.12 + 0.76 * (h & 255) / 255.0) * mb, (wy - (ky + j + 0.12 + 0.76 * (h >> 9 & 255) / 255.0) * mh) * 1.2)
			var l := d.length()
			if l < beste:
				tweede = beste
				beste = l
				wie = h
				q = d
			elif l < tweede: tweede = l
	var t := ((wie >> 18) % 3) * 0.35
	var naar := (LICHT - Vector2(x, y)).normalized()
	var rand := tweede - beste
	if rand < 2.0: t += 1.1
	elif q.normalized().dot(naar) > 0.45 and beste > 5.0: t -= 0.8
	elif q.normalized().dot(naar) < -0.5 and beste > 6.0: t += 0.5
	return t

const GLOED := [Color("#8FD3D2"), Color("#6CB4C6"), Color("#5F93BC"), Color("#6078AE"), Color("#5F639A")]

static func _wandkleur(x: int, y: int) -> Color:
	var p := Vector2(x, y)
	var d := (p - LICHT).length() / 100.0
	var t := 2.3 + minf(d, 1.6) * 1.55 + rots(x, y, 5)
	if y < 60: t += (60 - y) / 60.0 * 0.9
	var c := tint(t)
	# de gloed van de steen, in ringen met een rafelrandje: van zeegroen via blauw naar paars
	var g := (d - 0.40) * 6.0 + (0.3 if (x + y) % 2 else 0.0)
	if g < 5.0:
		var i := clampi(int(g), 0, 4)
		c = c.lerp(GLOED[i], [0.62, 0.52, 0.42, 0.30, 0.18][i])
	# daglicht om de boog heen
	var u := Vector2(x - 50, (y - 130) * 0.8).length() + (3.0 if (x + y) % 2 else 0.0)
	if u < 40.0: c = c.lerp(Palet.ROZE[1], 0.34)
	elif u < 50.0: c = c.lerp(Palet.ROZE[2], 0.17)
	return c

static func plafond(x: int) -> float:
	return 9.0 + Ruis.wolk(x, 0.0, 34.0, 13) * 17.0 + maxf(0.0, absf(x - 135.0) - 95.0) * 0.35

## Een glad, licht stuk wand: daar staan de tekeningen op.
const DOEK := Vector2(113, 112)
static func _doek(x: int, y: int, k: Color) -> Color:
	var r := pow(absf(x - DOEK.x) / 27.0, 2.2) + pow(absf(y - DOEK.y) / 31.0, 2.2) + (Ruis.wolk(x, y, 15.0, 41) - 0.5) * 1.1
	if (x + y) % 2: r += 0.05
	if r > 1.16: return k
	var c := Color("#CDBFCB") if Ruis.vlek(x, y * 1.4, 12.0, 43) > 0.42 else Color("#BDB0C4")
	return k.lerp(c, 0.45 if r > 1.0 else (0.7 if r > 0.86 else 0.9))

## Schildert alles achter de vloer. Aanroepen na lucht() en verte().
static func schilder(plek) -> void:
	for y in 250:
		for x in plek.b:
			var bo := boog(x, y)
			if bo == 1: continue
			if bo == 2:
				var t := rots(x, y, 9, 20.0, 18.0)
				_zet(plek, x, y, tint(0.4 + t * 0.9).lerp(Palet.ZAND[1], 0.42))
				continue
			var g := _gang(x, y)
			if g.a > 0.0:
				_zet(plek, x, y, g)
				continue
			var n := nis(x, y)
			if n > 0.0:
				if n < 0.10: _zet(plek, x, y, tint(3.9))
				else: _zet(plek, x, y, _ver(x, y))
				continue
			var k := _doek(x, y, _wandkleur(x, y))
			if n > -0.09: k = k.lerp(Palet.MINT[2], 0.42)           # het randje dat licht vangt
			_zet(plek, x, y, k)

## Het plafond en de hangende druipstenen, voor de wand langs.
static func dak(plek, pegels: Array) -> void:
	for x in plek.b:
		var c := plafond(x)
		for y in int(c) + 1:
			var t := 5.4 + rots(x * 1.0, y * 1.6, 17, 30.0, 20.0) * 0.5
			if y > c - 1.5: t = 4.0
			_zet(plek, x, y, tint(t))
	for q in pegels: pegel(plek, q[0], int(plafond(q[0])) - 4, q[1], q[2], q[3] if q.size() > 3 else 4.2)

## Een hangende druipsteen: x, bovenkant, lengte, halve breedte, trap in RAMP.
static func pegel(plek, x0: float, y0: int, lang: float, half: float, t0: float) -> void:
	var kant := signf(LICHT.x - x0)
	var z := int(x0)
	for y in int(lang):
		var r := 1.0 - y / lang
		var w := half * pow(r, 0.8) * (0.86 + 0.34 * Ruis.vlek(y, 0.0, 6.5, z)) + maxf(0.0, 9.0 - y) * 0.35
		var m := x0 + (Ruis.vlek(y, 9.0, 16.0, z) - 0.5) * 3.0 * (1.0 - r)
		for x in range(floori(m - w - 1), ceili(m + w + 1) + 1):
			var u := (x - m) / maxf(w, 0.6) * kant
			if absf(u) > 1.0 + 0.9 / maxf(w, 0.8): continue
			var t := t0
			if absf(u) > 1.0: t = t0 + 1.3
			else:
				u += (Ruis.vlek(x * 2.0, y, 5.0, z + 3) - 0.5) * 0.5
				t = t0 - 1.5 if u > 0.45 else (t0 - 0.7 if u > -0.1 else (t0 if u > -0.65 else t0 + 0.6))
				if Ruis.vlek(0.0, y, 4.0, z + 7) > 0.72: t += 0.5
			if y < 10: t = maxf(t, t + (10 - y) * 0.22)
			var c := tint(minf(t, 5.5 if y < 6 else 6.0))
			if absf(u) <= 1.0 and u > 0.45 and y > 7: c = c.lerp(GLOED[1], 0.35)
			_zet(plek, x, y0 + y, c)

## Waar de punt van een druipsteen zit (rij).
static func punt_van(x0: float, lang: float) -> int: return int(plafond(int(x0))) - 5 + int(lang)

## Aanroepen met na_grond(): maakt de naad tussen wand en vloer zacht en donker.
static func voet(plek) -> void:
	for x in plek.b:
		for y in range(60, plek.h - 8):
			var i: int = y * plek.b + x
			if plek._laag[i] != plek.GROND and plek._laag[i] != plek.WATER: continue
			if boog(x, y - 1) == 1 or boog(x, y - 3) == 1: break
			for d in 7:
				var f := 0.76 if d < 2 else (0.86 if d < 4 or (x + d) % 2 else 0.93)
				plek._kl[i + d * plek.b] = Art._donker(plek._kl[i + d * plek.b], Vector3(f, f, minf(1.0, f + 0.05)))
			break

# ------------------------------------------------------------------ het spoor uit de tunnel: het komt door de poort, buigt om het meer heen en houdt dan op

const SPOOR := [Vector2(61, -4), Vector2(61, 3), Vector2(62.5, 7), Vector2(66, 12), Vector2(71, 17.5), Vector2(77, 23.5), Vector2(83, 29.5)]

## [opzij van het midden, hoe ver langs het spoor]; x en z in voxels.
static func _langs(q: Vector2) -> Vector2:
	var af := 0.0
	var beste := Vector2(99, 0)
	for i in SPOOR.size() - 1:
		var a: Vector2 = SPOOR[i]
		var r: Vector2 = SPOOR[i + 1] - a
		var t := clampf((q - a).dot(r) / r.length_squared(), 0.0, 1.0)
		var d := (q - a - r * t).length()
		if d < absf(beste.x): beste = Vector2(d * (1.0 if r.cross(q - a) > 0.0 else -1.0), af + r.length() * t)
		af += r.length()
	return beste

static func _rail(plek, x: int, y: int) -> bool:
	var v: Vector2 = plek.voxel(x, y)
	var s := _langs(v)
	return absf(absf(s.x) - 5.0) < 0.62 and s.y > 0.2 and s.y < (35.0 if s.x > 0.0 else 38.5)

## Aanroepen met na_grond().
static func spoor(plek) -> void:
	for y in range(136, 222):
		for x in range(170, plek.b):
			var i: int = y * plek.b + x
			var gang: bool = plek._laag[i] == plek.MUUR and _gang(x, y).a > 0.0 and voet_rechts(x) - y < 8.0
			if plek._laag[i] != plek.GROND and not gang: continue
			var d := 0.62 if gang else (0.82 if y < 172 else 1.0)
			var k: Color
			if _rail(plek, x, y): k = Color("#D9D2DC")
			elif _rail(plek, x, y - 1) or _rail(plek, x + 1, y): k = Color("#6B5F86")
			else:
				var s := _langs(plek.voxel(x, y))
				var om := fposmod(s.y + 1.0, 7.0)
				if absf(s.x) > 8.0 - Ruis.punt(floori(s.y / 7.0), 1, 3) * 1.5 or om > 3.4 or s.y < 0.2 or s.y > 38.0: continue
				k = Palet.HOUT[5] if om > 2.7 else (Palet.HOUT[4] if Ruis.vlek(s.x * 0.6, s.y * 3.0, 3.0, 6) > 0.45 else Palet.HOUT[3])
				k = k.lerp(RAMP[2], 0.25)
			plek._kl[i] = Art.rgb(Color(k.r * d, k.g * d, minf(1.0, k.b * d * 1.04)))

## De glinstersteen spiegelt in het meer: `pl` op zijn kop, met een golfje. `m` = de pixel van zijn voet.
static func spiegel(plek, pl, m: Vector2i) -> void:
	for y in range(m.y - 20, m.y + 60):
		var golf: int = [0, 1, 1, 0, -1, -1][(y / 2) % 6]
		var sy: int = -pl.dy - int((y - m.y - 8) * 1.7)
		if sy < 0 or sy >= pl.img.get_height() or y % 5 == 0: continue
		for x in range(maxi(0, m.x + pl.dx), mini(plek.b, m.x + pl.dx + pl.img.get_width())):
			var i: int = y * plek.b + x
			if plek._laag[i] != plek.WATER: continue
			var sx: int = x - m.x - pl.dx + golf
			if sx < 0 or sx >= pl.img.get_width(): continue
			var c: Color = pl.img.get_pixel(sx, sy)
			if c.a > 0.5: plek._kl[i] = plek._meng(plek._kl[i], Art.rgb(c), 0.46)
