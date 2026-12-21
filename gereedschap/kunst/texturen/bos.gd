# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "verte"
const WAT := "bosrand van ronde kruinen; den = spitse dennen, herfst = oranje, bloesem = roze (12 tot 40 hoog); ver = lage blauwgroene bosrand aan de einder (6 tot 16 hoog), dichtbij = stammen, kruinen en struiken van dichtbij en dennen = dennenstammen van dichtbij (60 tot 150 hoog, dekt de lucht af)"
const SOORTEN := ["", "den", "herfst", "bloesem", "ver", "dichtbij", "dennen"]
const LEEG := Color(0, 0, 0, 0)

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "ver": return _ver(p, px.y, zaad)
	if soort in ["dichtbij", "dennen"]: return _dichtbij(p, px.y, zaad, soort == "dennen")
	var rij: Array = {"": Palet.LOOF, "den": Palet.NAALD, "herfst": Palet.HERFST, "bloesem": Palet.BLOESEM}[soort]
	var hoog := px.y
	var stap := maxi(7, hoog / 3)
	# drie rijen bomen, de voorste het laagst en het lichtst
	for r in 3:
		var beste := -1.0
		var kant := 0.0
		var op := 0.0
		for i in range(-1, 2):
			var c := floori((p.x + r * stap / 3) / float(stap)) + i
			var mx := c * stap - r * stap / 3 + Ruis.heel(c, r, zaad) % maxi(1, stap / 2)
			var top := hoog * (0.52 + 0.22 * r) + (Ruis.punt(c, r, zaad + 2) - 0.5) * hoog * 0.3
			top = minf(top, hoog - 1.0)
			if soort == "den":
				var b := (top - p.y) * 0.34
				b = minf(b, stap * 0.8) * (0.62 + 0.38 * fposmod((top - p.y) / 6.0, 1.0))
				if p.y < top and absf(p.x - mx) < b:
					beste = 1.0
					kant = (p.x - mx) / maxf(1.0, b)
					op = 1.0 - fposmod((top - p.y) / 6.0, 1.0)
			else:
				var straal := stap * (0.62 + 0.2 * Ruis.punt(c, r, zaad + 3))
				var dy := p.y - (top - straal)
				var d := Vector2(p.x - mx, dy).length() + Ruis.punt(p.x >> 1, p.y >> 1, zaad) * 1.6
				if (d < straal or (dy < 0 and absf(p.x - mx) < straal)) and straal - d > beste:
					beste = maxf(0.0, straal - d)
					kant = (p.x - mx) / straal
					op = clampf(dy / straal, -1.0, 1.0)
		if beste >= 0.0:
			var t := kant * 0.5 + op * 0.7 + (Ruis.punt(p.x >> 1, p.y >> 1, zaad + r) - 0.5) * 0.5
			return rij[clampi(2 + r + (0 if t > 0.45 else (1 if t > -0.2 else 2)) - (1 if r == 0 and t > 0.8 else 0), 0, rij.size() - 1)]
	# onder de kruinen: struiken en schaduw, zodat er nooit een gat zit
	if p.y < hoog * 0.34: return rij[mini(rij.size() - 1, 4 + int(Ruis.punt(p.x >> 1, p.y >> 1, zaad) > 0.6))]
	return LEEG

static func _ver(p: Vector2i, hoog: int, zaad: int) -> Color:
	for r in 2:
		var c0 := floori(p.x / 6.0)
		for c: int in [c0, c0 + 1, c0 - 1]:
			var h: int = Ruis.heel(c, r, zaad)
			var straal: float = 2.6 + h % 4 * 0.6
			var top: float = hoog * (0.55 + 0.35 * r) - (h >> 3) % 4 * hoog * 0.06 + (Ruis.vlek(p.x, r * 7.0, 40.0, zaad) - 0.5) * hoog * 0.35
			var dx: float = p.x - c * 6 - 3 - (h >> 6) % 3 + 1
			var dy: float = p.y - (top - straal)
			if dy < 0.0 or dx * dx + dy * dy < straal * straal:
				var t: Color = Palet.NAALD[3 if r == 0 else 2].lerp(Palet.MINT[2], 0.35 + 0.2 * r)
				return t.lerp(Palet.LOOF[1], 0.28) if dy > 0.0 and dx + dy > straal * 0.5 else t
	return LEEG

## Een bol gebladerte van losse plukjes; geeft de tint 0 (licht) .. 1 (donker), of -1 als er niets is.
static func _loof(x: float, y: float, rand: float, zaad: int) -> float:
	# rand = hoeveel pixels deze plek binnen de omtrek ligt
	if rand < 0.0: return -1.0
	var beste := -1.0
	var ky := floori(y / 7.0)
	for j: int in [ky - 1, ky, ky + 1]:
		var kx := floori((x + (5.0 if j & 1 else 0.0)) / 10.0)
		for i: int in [kx, kx + 1, kx - 1]:
			var h := Ruis.heel(i, j, zaad)
			var q := Vector2(x - i * 10.0 - h % 7 + (5.0 if j & 1 else 0.0), y - j * 7.0 - (h >> 4) % 5)
			var d := 1.0 - Vector2(q.x / 6.6, q.y / 4.8).length()
			if d > 0.0 and j * 100 < 1e6:
				var t := 0.5 - q.x * 0.045 - q.y * 0.10
				if beste < 0.0 or d > 0.35: beste = t
	return clampf(beste, 0.0, 1.0) if beste >= 0.0 else 0.95

static func _dichtbij(p: Vector2i, hoog: int, zaad: int, den: bool) -> Color:
	var rij: Array = Palet.NAALD if den else Palet.LOOF
	var maat := clampf(hoog / 100.0, 0.7, 1.4)
	# 1. struiken en varens langs de voet
	var kam := hoog * 0.10 + (Ruis.wolk(p.x, 2.0, 26.0, zaad) - 0.4) * hoog * 0.22 + 2.4 * absf(sin(p.x * 0.42))
	if p.y < kam:
		var t := _loof(p.x, p.y, kam - p.y, zaad + 1)
		return rij[clampi(1 + int(t * 3.4) + int(p.y < kam * 0.35), 1, 5)]
	# 2. de kruinen: onderrand golvend, daarboven alles dicht
	var onder := hoog * (0.62 if not den else 0.66) + (Ruis.wolk(p.x, 40.0, 34.0, zaad) - 0.5) * hoog * 0.34 + 3.0 * absf(sin(p.x * 0.31 + 1.0))
	var boven := hoog * 0.90 + (Ruis.wolk(p.x, 80.0, 36.0, zaad) - 0.5) * hoog * 0.34 + 3.0 * absf(sin(p.x * 0.24))
	if den:
		# spitse toppen van ongelijke hoogte
		boven = 0.0
		for r in 2:
			var stap := (24.0 if r == 0 else 17.0) * maat
			for c in range(floori(p.x / stap) - 1, floori(p.x / stap) + 2):
				var h := Ruis.heel(c, r, zaad + 8)
				var af := absf(p.x - (c + 0.3 + h % 5 * 0.1) * stap)
				var t := hoog * (0.86 + (h >> 4) % 8 * 0.02)
				boven = maxf(boven, t - af * 1.9 + fposmod(af, 4.0) * 0.8)
		boven = maxf(boven, hoog * 0.72)
	if p.y > boven: return LEEG
	if p.y > onder:
		var t := _loof(p.x, p.y, 1.0, zaad + 2)
		var diep := clampf((boven - p.y) / hoog * 1.6, 0.0, 1.0)
		return rij[clampi(1 + int(t * 2.6 + diep * 1.7), 1, 5)]
	# 3. dikke stammen, dan dunne in de nevel, dan licht tussen de bomen
	for r in 2:
		var stap := (44.0 if r == 0 else 19.0) * maat
		var c := floori(p.x / stap)
		var h := Ruis.heel(c, r, zaad + 5)
		var half := ((3.4 + h % 3) if r == 0 else 1.6 + h % 2 * 0.6) * maat
		var mx := (c + 0.5) * stap + (h >> 4) % 100 / 100.0 * (stap * 0.5) - stap * 0.25 + sin(p.y * 0.05 + h % 7) * 1.5
		if r == 0: half += maxf(0.0, 5.0 - (p.y - kam) * 0.5) * 0.6 + 1.0
		var dx := p.x - mx
		if absf(dx) > half or (r == 0 and h % 9 == 0): continue
		if r == 1: return Palet.HOUT[3].lerp(rij[1], 0.62) if dx > 0.0 else Palet.HOUT[4].lerp(rij[2], 0.60)
		var schors := Ruis.punt(floori(dx), (p.y + h) >> 3, zaad) < 0.2
		var i := 3 if dx > half * 0.35 else (4 if dx > -half * 0.5 else 5)
		return Palet.HOUT[mini(6, i + int(schors))].lerp(rij[4], 0.18)
	var ver := (p.y - kam) / maxf(1.0, onder - kam)
	var nevel := Palet.GRAS[1].lerp(Palet.PLEISTER[0], 0.55) if not den else Palet.NAALD[0].lerp(Palet.PLEISTER[0], 0.45)
	return nevel if ver > 0.30 and ver < 0.72 else (nevel.lerp(rij[1], 0.28) if ver > 0.12 else nevel.lerp(rij[2], 0.45))
