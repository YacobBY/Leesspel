# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "grond en muur"
const WAT := "houten vloer; donker, dek = brede scheepsplanken, steiger = verweerd grijs hout met spijkers en kieren, hut = ruwe planken met kwasten, oud = versleten vloer, ringen = doorgezaagde stam met jaarringen (midden op 34, 34: vloer van een holle boom). Muren: wand = staande planken, wit = witte planken, molenwand = liggende overlappende planken, hutwand = ruwe staande planken"
const SOORTEN := ["", "wand", "wit", "donker", "dek", "steiger", "hut", "oud", "ringen", "molenwand", "hutwand"]
const BREED := [6, 8, 5, 7, 6, 9, 5]          # ruwe planken zijn niet even breed; samen 46

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"steiger", "hut", "oud", "hutwand": return _ruw(p, px, zaad, soort)
		"molenwand": return _molen(p, px, zaad)
		"ringen": return _ringen(p, zaad)
	var staand := soort in ["wand", "wit"]
	var breed := 7 if soort == "dek" else 6
	var dwars := p.x if staand else p.y
	var langs := p.y if staand else p.x
	var nr := floori(dwars / float(breed))
	var stuk := floori((langs + Ruis.heel(nr, 0, zaad) % 40) / 34.0)
	var t := Ruis.punt(nr, stuk, zaad)
	var rij: Array = Palet.WITHOUT if soort == "wit" else Palet.HOUT
	var van := 0 if soort != "donker" else 2
	var naad := posmod(dwars, breed) == 0 or (not staand and posmod(langs + Ruis.heel(nr, 0, zaad) % 40, 34) == 0)
	if naad: return rij[van + 2] if soort != "wit" else rij[2]
	var basis: Color = rij[van].lerp(rij[van + 1], 0.35 + t * 0.6)
	# nerf
	if Ruis.punt(dwars, langs >> 3, zaad + 5) < 0.10: basis = basis.lerp(rij[van + 2], 0.4)
	return basis

static func _ruw(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var staand := soort == "hutwand"
	var dwars := p.x if staand else p.y
	var langs := p.y if staand else p.x
	# de hoeveelste plank, en hoe ver erin
	var nr := floori(dwars / 46.0) * 7
	var rest := posmod(dwars, 46)
	var breed := 6
	for b: int in BREED:
		breed = b
		if rest < b: break
		rest -= b
		nr += 1
	var schuif := langs + Ruis.heel(nr, 0, zaad) % 50
	var lang := 44 if soort != "steiger" else 60
	var stuk := floori(schuif / float(lang))
	var t := Ruis.punt(nr, stuk, zaad)
	var grijs := 0.55 if soort == "steiger" else (0.18 if soort == "oud" else 0.0)
	var licht: Color = Palet.HOUT[1].lerp(Palet.STEEN[1], grijs)
	var midden: Color = Palet.HOUT[2].lerp(Palet.STEEN[2], grijs)
	var donker: Color = Palet.HOUT[3].lerp(Palet.STEEN[3], grijs)
	var kier: Color = Palet.HOUT[5].lerp(Palet.STEEN[5], grijs)
	if rest == 0: return kier if soort == "steiger" or Ruis.punt(nr, langs >> 4, zaad + 2) < 0.55 else donker.lerp(kier, 0.4)
	if not staand and posmod(schuif, lang) == 0: return donker.lerp(kier, 0.5)
	# spijkers op de balken eronder
	var balk := posmod(langs, 23) if not staand else posmod(langs, 34)
	if balk == 11 and rest in [2, breed - 2] and px.y & 1 == 0: return kier
	# kwasten: een donker oogje met een lichte ring
	if soort != "steiger":
		var kx := floori(schuif / 21.0)
		if Ruis.punt(nr, kx, zaad + 3) < (0.30 if soort != "oud" else 0.16):
			var d := Vector2((schuif - kx * 21 - 10) * 0.7, rest - breed * 0.5).length()
			if d < 0.9: return kier.lerp(donker, 0.35)
			if d < 1.9: return donker
	var c := licht.lerp(midden, 0.25 + t * 0.75)
	if rest == 1: c = c.lerp(licht, 0.6)
	if soort == "oud" and Ruis.wolk(p.x, p.y, 23.0, zaad + 6) > 0.58: c = c.lerp(Palet.HOUT[0], 0.45)       # kaalgelopen
	var nerf := Ruis.punt(rest + nr * 11, (langs + rest * 5) >> 3, zaad + 5)
	if nerf < 0.13: c = c.lerp(donker, 0.55)
	elif nerf > 0.93: c = c.lerp(licht, 0.5)
	return c

## Liggende planken die over elkaar vallen, zoals op een molen: licht randje boven, schaduw eronder.
static func _molen(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var nr := floori(px.y / 12.0)
	var y := posmod(px.y, 12)
	var schuif := p.x + Ruis.heel(nr, 0, zaad) % 40
	var stuk := floori(schuif / 40.0)
	var basis: Color = Palet.HOUT[2].lerp(Palet.HOUT[3], 0.25 + 0.5 * Ruis.punt(nr, stuk, zaad))
	if y == 11: return basis.lerp(Palet.HOUT[5], 0.6)
	if y == 0: return basis.lerp(Palet.HOUT[4], 0.7)
	if y == 10: return basis.lerp(Palet.HOUT[4], 0.35)
	if posmod(schuif, 40) == 0: return Palet.HOUT[4]
	if posmod(schuif, 40) in [2, 38] and y == 5 and px.x & 1: return Palet.HOUT[5]
	if y == 9: return basis.lerp(Palet.HOUT[1], 0.6)
	if Ruis.punt(y + nr * 12, p.x >> 3, zaad + 5) < 0.12: return basis.lerp(Palet.HOUT[4], 0.4)
	return basis

static func _ringen(p: Vector2i, zaad: int) -> Color:
	var q := Vector2(p.x - 34, p.y - 34)
	var hoek := q.angle()
	var d := q.length() * (1.0 + 0.09 * sin(hoek * 3.0 + 1.0) + 0.05 * sin(hoek * 7.0))
	d += (Ruis.vlek(p.x, p.y, 11.0, zaad) - 0.5) * 2.4
	# een paar scheuren vanuit het hart
	for i in 5:
		var a := i * 1.257 + Ruis.punt(i, 0, zaad) * 0.7
		if absf(angle_difference(hoek, a + sin(d * 0.21) * 0.05)) * d < 0.55 and d > 3.0 + i * 3 and d < 19.0 + i * 6: return Palet.HOUT[4]
	if d < 2.2: return Palet.HOUT[3]
	var r := fposmod(d + 0.6 * sin(d * 0.4), 4.6)
	if r < 1.5: return Palet.HOUT[2].lerp(Palet.HOUT[1], clampf((d - 30.0) / 40.0, 0.0, 0.55))
	return Palet.HOUT[0].lerp(Palet.HOUT[1], 0.35 if int(d / 9.0) % 2 else 0.75)
