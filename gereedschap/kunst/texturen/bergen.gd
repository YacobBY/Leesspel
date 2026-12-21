# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "verte"
const WAT := "bergen met sneeuwtoppen (30 tot 60 hoog); groen = lage groene bergen, hoog = grote besneeuwde toppen dichtbij (60 tot 140 hoog), rood = warme rotsbergen"
const SOORTEN := ["", "groen", "hoog", "rood"]
const LEEG := Color(0, 0, 0, 0)

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	# voorste rij bergen eerst: laag; daarachter de hoge toppen
	for r: int in [0, 1]:
		var c := _rij(p, px.y, zaad + r * 40, soort, r)
		if c.a > 0.0: return c
	return LEEG

static func _rij(p: Vector2i, hoog: int, zaad: int, soort: String, r: int) -> Color:
	var maat := clampf(hoog / 44.0, 0.7, 2.2)
	var stap := (52.0 if r == 0 else 78.0) * maat
	var beste := 0.0
	var mx := 0.0
	var top := 0.0
	for i in range(-2, 3):
		var c := floori(p.x / stap) + i
		var x := (c + 0.5 + (Ruis.punt(c, 0, zaad) - 0.5) * 0.7) * stap
		var t := hoog * ((0.30 + 0.24 * Ruis.punt(c, 2, zaad)) if r == 0 else (0.66 + 0.34 * Ruis.punt(c, 2, zaad)))
		if soort == "groen": t *= 0.8
		var schuin := (0.95 if p.x > x else 0.75) + 0.3 * Ruis.punt(c, 4, zaad)
		# de rand springt in en uit, maar nooit pluizig
		var lijn := t - absf(p.x - x) * schuin + (Ruis.vlek(p.x, c * 9.0, 7.0 * maat, zaad) - 0.5) * 7.0 * maat * clampf(absf(p.x - x) / 9.0, 0.0, 1.0)
		if lijn > beste:
			beste = lijn
			mx = x
			top = t
	if p.y >= beste: return LEEG
	var diep := top - p.y                         # hoe ver onder de top
	# de kam slingert van de top naar beneden; rechts ervan licht, links schaduw
	var kam := mx - diep * 0.16 + (Ruis.vlek(p.y, mx, 8.0 * maat, zaad + 1) - 0.5) * 11.0 * maat * clampf(diep / 8.0, 0.0, 1.0)
	var licht := p.x > kam
	# op elke flank lopen ribben schuin naar beneden
	var u := (p.x - kam) if licht else (kam - p.x)
	var rib := fposmod(u - diep * 0.42 + Ruis.vlek(p.x, p.y, 9.0 * maat, zaad + 2) * 7.0 * maat, 17.0 * maat)
	var i := (1 if rib > 6.0 * maat else 2) if licht else (4 if rib < 6.0 * maat else 3)
	var rij: Array = {"": Palet.LILA, "hoog": Palet.LILA, "groen": Palet.MINT, "rood": Palet.ROTS}[soort]
	if soort == "groen":
		return rij[clampi(i - (1 if i > 3 else 0) + (0 if r == 0 else -1), 0, 5)]
	if soort in ["", "hoog"]:
		# de sneeuwgrens hangt lager in de geulen
		var grens := top * (0.60 if soort == "" else 0.34) + (6.0 if rib < 6.0 * maat else 0.0) * maat - absf(fposmod(p.x, 9.0 * maat) - 4.5 * maat) * 1.1 - Ruis.vlek(p.x, 3.0, 6.0, zaad) * 5.0 * maat
		if r == 1 and p.y > grens: return Palet.SNEEUW[[0, 0, 1, 3, 4][i]]
	return rij[i].lerp(rij[maxi(0, i - 1)], 0.35 if r == 1 else 0.0)
