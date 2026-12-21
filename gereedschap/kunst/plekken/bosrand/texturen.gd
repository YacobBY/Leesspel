# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het bos zelf, als strook achter de bomen: bovenin donkere kruinen, eronder stammen in de nevel, en in het midden
## een lichte plek waar het pad verdwijnt. Rechts houdt het bos op en zie je de lucht.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "verte"
const WAT := "het bos van de bosrand"
const SOORTEN := ["diep", "wal"]
const LEEG := Color(0, 0, 0, 0)

const MIDDEN := 160.0      ## daar gaat het pad het bos in (pixels)
const LICHT_RIJ := 137.0   ## en op deze rij is het licht het felst
const KRUIN := [Color("#A3CE7E"), Color("#84B974"), Color("#68A06C"), Color("#548D69"), Color("#457A66"), Color("#3B6A62")]
## van diep in het bos naar het licht toe
const DIEP := [Color("#35605B"), Color("#3F6E62"), Color("#4E8068"), Color("#64966D"), Color("#82B077"), Color("#A5C985"), Color("#CBDF9A"), Color("#EBEDB4"), Color("#FDF6CF")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "wal": return _wal(p, px, zaad)
	var x := float(p.x)
	var r := float(px.y - 1 - p.y)          # de rij op het scherm: voet = hoog in verte()
	var top := _top(x, zaad)
	if r < top: return LEEG
	var af := absf(x - MIDDEN)
	var onder := 96.0 + minf(16.0, af * 0.16) + (Ruis.wolk(x, 5.0, 22.0, zaad) - 0.5) * 16.0 + 3.0 * absf(sin(x * 0.29))
	if x > 190.0: onder += (x - 190.0) * 1.1
	if r < onder: return _kruinen(x, r, top, onder, zaad)
	return _binnen(x, r, af, zaad)

static func _top(x: float, zaad: int) -> float:
	var t := 30.0
	if x > 118.0: t = lerpf(30.0, 58.0, smoothstep(118.0, 150.0, x))
	if x > 186.0: t = lerpf(58.0, 156.0, pow((x - 186.0) / 66.0, 1.7))
	# bolle toppen naast elkaar
	var bol := 99.0
	for k in 2:
		var stap := 25.0 if k == 0 else 17.0
		var c0 := floori(x / stap)
		for c in range(c0 - 1, c0 + 2):
			var h := Ruis.heel(c, k, zaad + 3)
			var straal := stap * (0.62 + 0.16 * (h % 10) / 10.0)
			var d := absf(x - (c + 0.5) * stap - (h >> 5) % 5 + 2.0) / straal
			if d < 1.0: bol = minf(bol, straal * (1.0 - sqrt(1.0 - d * d)) + ((h >> 9) % 7) - 3.0 + k * 4.0)
	return t + minf(bol, 14.0) + (Ruis.punt(int(x) >> 1, 3, zaad) - 0.5) * 2.0

## Losse plukken blad over elkaar, de onderste vooraan. 0 = licht .. 1 = donker.
static func _pluk(x: float, r: float, zaad: int, b := 13.0, h := 8.0) -> float:
	var kr := floori(r / h)
	for j: int in [kr + 1, kr, kr - 1]:
		var sch := b * 0.5 if j & 1 else 0.0
		var kx := floori((x + sch) / b)
		for i: int in [kx, kx + 1, kx - 1]:
			var w := Ruis.heel(i, j, zaad)
			var q := Vector2(x + sch - (i + 0.5) * b - w % 5 + 2, r - (j + 0.5) * h - (w >> 4) % 4 + 1)
			var ruw := (Ruis.punt(int(x) >> 1, int(r) >> 1, zaad + 1) - 0.5) * 0.34
			if Vector2(q.x / (b * 0.62), q.y / (h * 0.78)).length() + ruw < 1.0: return clampf(0.45 - q.x * 0.042 + q.y * 0.085 + ruw * 0.5, 0.0, 0.99)
	return 0.99

static func _kruinen(x: float, r: float, top: float, onder: float, zaad: int) -> Color:
	var t := _pluk(x, r, zaad + 11)
	var d := clampf((r - top) / 46.0, 0.0, 1.0)
	var i := 0.4 + t * 2.6 + d * 2.0
	if onder - r < 6.0: i += 0.8                    # de onderkant is het donkerst
	if x > 200.0: i -= 0.5                           # daar schijnt de zon er recht op
	return KRUIN[clampi(int(i), 0, 5)].lerp(Color("#A9CFD0"), 0.12)

static func licht(x: float, r: float) -> float:
	return clampf(1.0 - Vector2((x - MIDDEN) / 60.0, (r - LICHT_RIJ) / 52.0).length(), 0.0, 1.0)

static func _binnen(x: float, r: float, af: float, zaad: int) -> Color:
	var l := licht(x, r)
	var stip := 0.35 if (int(x) + int(r)) % 2 == 0 else 0.0
	var nr := l * 9.4 + stip
	# banen zonlicht die van rechtsboven schuin naar binnen vallen
	var baan := fposmod(x + r * 0.62 + 4.0, 25.0)
	if baan < 9.0 and l > 0.10: nr += 1.0
	# het pad, dat smaller wordt en achter een stam verdwijnt
	var pm := MIDDEN + sin((r - 128.0) * 0.10) * 7.0
	var pb := 2.5 + maxf(0.0, r - 136.0) * 0.52
	if r > 136.0 and absf(x - pm) < pb: return (Palet.ZAND[1] if absf(x - pm) < pb - 2.0 else Palet.ZAND[2]) if r > 145.0 + stip * 6.0 else Palet.ZAND[0]
	# struiken en varens langs de voet, hoger naar de kanten
	var kam := 151.0 - minf(20.0, af * 0.22) + 3.5 * absf(sin(x * 0.36 + 1.0)) + (Ruis.wolk(x, 1.0, 15.0, zaad + 6) - 0.5) * 8.0
	if r > kam:
		var t := _pluk(x, r, zaad + 21, 9.0, 6.0)
		return DIEP[clampi(int(nr * 0.55 + 2.8 - t * 3.0), 0, 6)]
	# stammen: dichtbij dik en donker, ver weg dun en licht
	for k in 3:
		var stap: float = [41.0, 21.0, 11.0][k]
		var c := floori(x / stap)
		var h := Ruis.heel(c, k, zaad + 5)
		var half: float = [4.2, 2.2, 1.1][k] + (h % 3) * float([0.7, 0.4, 0.3][k])
		var mx := (c + 0.5) * stap + ((h >> 4) % 10 - 5) * stap * 0.045 + sin(r * 0.035 + h % 7) * (2.0 - k * 0.6)
		if k == 0: half += maxf(0.0, r - 138.0) * 0.12
		if absf(mx - MIDDEN) < [24.0, 9.0, 0.0][k] or h % 7 == 0 or (k == 0 and x < 30.0): continue
		if absf(x - mx) > half: continue
		var i: float = nr - [3.6, 2.3, 1.2][k] + (0.9 if x > mx + half * 0.3 else 0.0)
		var kl: Color = DIEP[clampi(int(i), 0, 8)]
		return kl.lerp(Palet.HOUT[5], 0.34) if k == 0 else (kl.lerp(Palet.HOUT[4], 0.14) if k == 1 else kl)
	return DIEP[clampi(int(nr), 0, 8)]

## De zanderige kant van de konijnenberg. De kern maakt van een ronde rand om en om lichte en donkere strepen;
## hier wordt dat weggerekend, zodat het een gladde wal is: links in de schaduw, rechts in de zon.
static func _wal(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var y := px.y                                    # hoogte boven de grond in pixels
	var golf := (Ruis.vlek(px.x, 0.0, 17.0, zaad) - 0.5) * 7.0
	var v := Ruis.wolk(px.x, y * 1.6, 13.0, zaad)
	var h := Ruis.heel(px.x >> 1, y >> 1, zaad + 2) % 90
	var c: Color = Palet.ZAND[3] if v < 0.44 else Palet.ZAND[2]
	if absf(y + golf - 21.0) < 1.6: c = Palet.ZAND[4].lerp(Palet.ZAND[3], 0.45)
	elif h == 0: c = Palet.STEEN[1]
	elif h == 1: c = Palet.AARDE[2]
	elif y + golf < 4.0: c = Palet.AARDE[1].lerp(Palet.GRAS[4], 0.35)
	var schuin := clampf((px.x - 50.0) / 62.0, 0.0, 1.0)
	c = Color(c.r, c.g, c.b) * Color(0.76, 0.73, 0.82).lerp(Color(0.95, 0.94, 0.94), schuin)
	var links := px.x - 2 * p.x < 0
	var t := Vector3(0.82, 0.80, 0.88) if links else Vector3(0.97, 0.97, 0.97)
	return Color(minf(1.0, c.r / t.x), minf(1.0, c.g / t.y), minf(1.0, c.b / t.z))
