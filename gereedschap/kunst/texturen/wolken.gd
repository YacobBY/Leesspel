# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "verte"
const WAT := "een bank stapelwolken boven de einder (20 tot 60 hoog); sluier = dunne veegjes hoog in de lucht, avond = roze wolken, regen = grijze buienwolken met strepen regen, mist = nevelsliert om voor een bosrand of over een moeras te leggen (6 tot 20 hoog)"
const SOORTEN := ["", "sluier", "avond", "regen", "mist"]
const LEEG := Color(0, 0, 0, 0)

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"sluier": return _sluier(p, px.y, zaad)
		"mist": return _mist(p, px.y, zaad)
	var rij: Array = {
		"": [Color("#FFFFFF"), Color("#F1F6FB"), Color("#DCE8F4"), Color("#C9DAEC")],
		"avond": [Color("#FFE3CF"), Color("#F8C6BC"), Color("#D9A3BC"), Color("#AE88B8")],
		"regen": [Color("#DCE3EB"), Color("#C2CCDA"), Color("#A6B2C6"), Color("#8E9AB2")]}[soort]
	var hoog := px.y
	var voet := hoog * 0.30 if soort == "regen" else 0.0
	if soort == "regen" and p.y < voet:
		# schuine strepen onder de bui, naar onderen steeds ijler
		if Ruis.vlek(p.x + p.y * 0.4, 7.0, 40.0, zaad) < 0.45: return LEEG
		return rij[1] if posmod(p.x * 2 - p.y + Ruis.heel(floori((p.x * 2 - p.y) / 7.0), 1, zaad) % 3, 7) == 0 and Ruis.punt(p.y >> 2, p.x, zaad) < p.y / voet else LEEG
	# rijen bollen over elkaar, de laagste vooraan; de bank heeft hoge torens en lage stukken
	for r in 4:
		var stap := hoog * [0.34, 0.36, 0.40, 0.42][r] as float
		var c0 := floori(p.x / stap)
		var beste := -1.0
		var kant := 0.0
		for c in range(c0 - 1, c0 + 3):
			var h := Ruis.heel(c, r, zaad)
			var toren := smoothstep(0.25, 0.8, Ruis.vlek(c * stap, r * 9.0, hoog * 1.5, zaad + 9))
			if toren < r * 0.2 - 0.05: continue
			var straal := stap * (0.62 + (h % 8) * 0.035)
			var my := voet + (hoog - voet) * (0.02 + r * 0.19 * (0.55 + 0.5 * toren)) + (h >> 3) % 8 * hoog * 0.012
			if my + straal > hoog - 1: my = hoog - 1 - straal
			var q := Vector2(p.x - (c + (h >> 6) % 10 * 0.05) * stap, p.y - my) / straal
			var d := 1.0 - q.length()
			if d > beste and d > 0.0:
				beste = d
				kant = q.x * 0.22 + q.y
		if beste < 0.0 and p.y > voet + hoog * 0.07: continue
		if beste < 0.0: kant = 0.0
		if soort != "regen" and p.y < 3 and (p.x + p.y) % 2 == 0: return LEEG       # de onderkant lost op
		var vaag := (p.x + p.y) % 2 * 0.12
		var t := 0 if kant + vaag > 0.30 else (1 if kant + vaag > -0.30 else 2)
		if p.y < voet + hoog * 0.10: t += 1
		if r == 3 and t == 0 and kant < 0.4: t = 1
		return rij[clampi(t, 0, 3)]
	return LEEG

static func _sluier(p: Vector2i, hoog: int, zaad: int) -> Color:
	var v := Ruis.vlek(p.x + p.y * 2.2, p.y * 9.0, 70.0, zaad) * 0.7 + Ruis.vlek(p.x + p.y * 2.2, p.y * 6.0, 23.0, zaad + 2) * 0.3
	v -= absf(p.y / float(hoog) - 0.5) * 0.35
	if v > 0.62: return Color("#FFFFFF")
	if v > 0.55 and (p.x + p.y * 2) % 3 != 0: return Color("#EEF5FA")
	if v > 0.50 and p.y % 2 == 0 and (p.x + p.y) % 4 == 0: return Color("#EEF5FA")
	return LEEG

static func _mist(p: Vector2i, hoog: int, zaad: int) -> Color:
	var v := 1.12 - p.y / float(hoog) + (Ruis.wolk(p.x + p.y * 2.5, p.y * 2.0, 58.0, zaad) - 0.5) * 1.0
	var k := Color("#EAF0EC")
	if v > 0.72: return k
	if v > 0.52: return k if (p.x + p.y) % 2 == 0 else LEEG
	if v > 0.36: return k if p.y % 2 == 0 and (p.x + p.y) % 4 == 0 else LEEG
	return LEEG
