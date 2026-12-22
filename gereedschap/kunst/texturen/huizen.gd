# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const GEBRUIK := "verte"
const WAT := "een dorpje: huisjes met rode daken en verlichte ramen (gloeien in de avondversie); toren = met een kerktoren (20 tot 40 hoog); daken = uitzicht over de daken van dichtbij, met schoorstenen en dakkapellen (50 tot 110 hoog)"
const SOORTEN := ["", "toren", "daken"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "daken": return _daken(p, px.y, zaad)
	for r in 2:                              # voorste rij eerst
		var stap := 17
		for i in range(-1, 2):
			var c := floori((p.x + r * 8) / float(stap)) + i
			if Ruis.punt(c, r, zaad) < 0.22: continue
			var b := 10 + Ruis.heel(c, r, zaad + 1) % 7
			var x := p.x + r * 8 - c * stap - Ruis.heel(c, r, zaad + 2) % 5
			if x < 0 or x >= b: continue
			var muur := int(minf(px.y, 40.0) * (0.30 + 0.16 * r + 0.1 * Ruis.punt(c, r, zaad + 3)))
			var y := p.y
			var dak := b / 2 + 1
			var kl := Ruis.heel(c, r, zaad + 4) % 3
			if y < muur:
				if x == b - 1 or x == 0: return Palet.PLEISTER[3]
				if y > 2 and (muur - y) % 6 in [2, 3] and x % 5 in [2, 3]: return Palet.LICHT if Ruis.punt(c * 5 + x / 5, r * 9 + (muur - y) / 6, zaad) < 0.6 or Jaar.nu == "winter" else Palet.BLAUW[2]
				return [Palet.PLEISTER[0], Palet.PLEISTER[1], Palet.BAKSTEEN[0]][kl]
			if y < muur + dak and absi(x * 2 - b + 1) <= b + 1 - (y - muur) * 2:
				if Jaar.nu == "winter" and y > muur + (x + c) % 3 % 2: return Palet.SNEEUW[0 if x > b / 2 else 2]
				return ([Palet.DAKPAN, Palet.BAKSTEEN, Palet.BLAUW][kl] as Array)[1 if x > b / 2 else 2]
			if x == b - 4 and y < muur + dak and y >= muur: return Palet.BAKSTEEN[3]
	if soort == "toren":
		var x := posmod(p.x, 300) - 172
		if x >= 0 and x < 9 and p.y < px.y * 0.72: return Palet.LICHT if x in [4, 5] and p.y > px.y * 0.52 and p.y < px.y * 0.62 else (Palet.STEEN[1] if x > 4 else Palet.STEEN[2])
		if p.y >= px.y * 0.72 and p.y < px.y and absi(x - 4) <= (px.y - p.y) * 0.4: return Palet.BLAUW[2 if x > 4 else 3] if Jaar.nu != "winter" else Palet.SNEEUW[0 if x > 4 else 3]
	return _rook(p, zaad) if Jaar.nu == "winter" else Color(0, 0, 0, 0)

## Winter: uit sommige schoorstenen kringelt rook.
static func _rook(p: Vector2i, zaad: int) -> Color:
	for c in range(floori(p.x / 17.0) - 1, floori(p.x / 17.0) + 2):
		if Ruis.punt(c, 0, zaad) < 0.22 or Ruis.heel(c, 7, zaad) % 5 > 1: continue
		var b := 10 + Ruis.heel(c, 0, zaad + 1) % 7
		var u := p.y - 18.0 - Ruis.heel(c, 8, zaad) % 4
		if u < 0.0 or u > 16.0: continue
		var m := c * 17 + Ruis.heel(c, 0, zaad + 2) % 5 + b - 4 - u * 0.35 + sin(u * 0.55 + c) * 1.4
		var r := 1.0 + u * 0.13
		if absf(p.x - m) < r and (u < 9.0 or (p.x + p.y) % 2 == 0): return Color("#FFFFFF") if p.x > m else Color("#E3E6F2")
	return Color(0, 0, 0, 0)

## Rijen daken achter elkaar; de voorste rij is het grootst. Om en om een dak met de punt naar voren en een langsdak.
static func _daken(p: Vector2i, hoog: int, zaad: int) -> Color:
	for r in 3:
		var maat := [1.0, 0.78, 0.6][r] as float
		var stap := 46.0 * maat
		var q := floori((p.x + r * 19) / stap)
		for i: int in [q, q + 1, q - 1]:
			var h := Ruis.heel(i, r, zaad)
			var half := stap * (0.46 + (h % 5) * 0.03)
			var x := p.x + r * 19 - (i + 0.5) * stap
			var nok := hoog * (0.46 + 0.20 * r) + (h >> 3) % 100 / 100.0 * hoog * 0.12
			var dak := half * (0.72 if h & 1 else 0.62)
			var muur := nok - dak                # hier begint het dak
			var kl: Array = [Palet.DAKPAN, Palet.BAKSTEEN, Palet.DAKPAN, Palet.BLAUW, Palet.LILA][(h >> 9) % 5]
			var y := float(p.y)
			# schoorsteen met een kap
			var sx := x - half * (0.45 if h & 2 else -0.4)
			if absf(sx) < 3.0 * maat and y > nok - dak * 0.6 and y < nok + 5.0 * maat:
				if y > nok + 3.0 * maat: return Palet.BAKSTEEN[4] if Jaar.nu != "winter" else Palet.SNEEUW[0]
				return Palet.BAKSTEEN[2 if sx > 0.0 else 3]
			if absf(x) <= half and y < muur:
				if y > muur - 2.0: return Palet.PLEISTER[3]
				var wand: Color = [Palet.PLEISTER[0], Palet.PLEISTER[1], Palet.BAKSTEEN[0], Palet.ROZE[0], Palet.MINT[0]][(h >> 12) % 5]
				var rx := fposmod(x + half, half * 0.66) - half * 0.33
				var ry := fposmod(muur - y, 15.0 * maat) - 8.0 * maat
				if absf(rx) < 2.7 * maat and absf(ry) < 3.8 * maat:
					if absf(rx) > 1.8 * maat or absf(ry) > 2.9 * maat: return Palet.WITHOUT[0]
					return Palet.LICHT if Ruis.punt(floori((x + half) / (half * 0.66)) + i * 7, floori((muur - y) / (15.0 * maat)) + r * 3, zaad) < (0.5 if Jaar.nu != "winter" else 0.85) else Palet.BLAUW[1 if rx + ry > 0.0 else 2]
				return wand if x < half - 1.0 else Palet.PLEISTER[3]
			if y < muur or y > nok: continue
			var t := (y - muur) / dak
			if h & 1:
				# puntgevel naar voren: muur met een dakrand
				var rand := (half + 2.0) * (1.0 - t) - absf(x)
				if rand < 0.0: continue
				if rand < 3.6: return kl[1 if x > 0.0 else 3] if Jaar.nu != "winter" or rand > 2.4 else Palet.SNEEUW[0 if x > 0.0 else 2]
				if Vector2(x, y - muur - dak * 0.26).length() < 2.6 * maat: return Palet.LICHT if h % 3 else Palet.BLAUW[1]
				return [Palet.PLEISTER[0], Palet.PLEISTER[1], Palet.BAKSTEEN[0], Palet.ROZE[0], Palet.MINT[0]][(h >> 12) % 5]
			if absf(x) > half + 2.0 - t * half * 0.22: continue
			if Jaar.nu == "winter" and t > 0.10 + 0.05 * sin(p.x * 0.9) and not (h % 3 == 0 and absf(x - half * 0.1) < 5.0 * maat and t > 0.2 and y - muur - dak * 0.22 < 5.0 * maat): return Palet.SNEEUW[0 if x > 0.0 else 1] if posmod(p.x * 3 + p.y * 5, 11) else Palet.SNEEUW[2]
			if t > 0.93: return kl[0]
			# dakkapel
			var kx := absf(x - half * 0.1)
			var ky := y - muur - dak * 0.22
			if h % 3 == 0 and kx < 5.0 * maat and ky > 0.0 and ky < 8.0 * maat - kx * 0.7:
				if kx < 2.6 * maat and ky < 5.0 * maat and ky > 1.0: return Palet.LICHT
				return Palet.WITHOUT[0] if ky < 6.4 * maat - kx * 0.7 else kl[3]
			var pan := posmod(p.y, 4)
			if pan == 0: return kl[2].lerp(kl[3], 0.4)
			if pan == 2 and posmod(p.x + p.y / 4 * 3, 6) == 0: return kl[2].lerp(kl[3], 0.4)
			return kl[1].lerp(kl[2], 0.35 if x > 0.0 else 0.7)
	return Color(0, 0, 0, 0)
