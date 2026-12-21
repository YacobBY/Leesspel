# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "verte"
const WAT := "een plat veld als strook (voor het uitzicht door een raam); zand, sneeuw en bloemen; koren = goudgeel graan, tulpen = banen bloembollen, akker = voren: deze drie lopen naar een punt aan de einder (20 tot 70 hoog)"
const SOORTEN := ["", "zand", "sneeuw", "bloemen", "koren", "tulpen", "akker"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort in ["koren", "tulpen", "akker"]: return _rijen(p, px.y, zaad, soort)
	var rij: Array = {"": Palet.GRAS, "zand": Palet.ZAND, "sneeuw": Palet.SNEEUW, "bloemen": Palet.GRAS}[soort]
	var v := Ruis.vlek(p.x, p.y * 3.0, 30.0, zaad)
	if soort == "bloemen":
		# dichtbij twee pixels breed, ver weg een; in groepen van een kleur
		var g := 1 if p.y < px.y * 0.5 else 0
		var h := Ruis.heel(p.x >> g, p.y, zaad)
		if h % 100 < 16.0 * smoothstep(0.35, 0.8, Ruis.wolk(p.x, p.y * 2.5, 24.0, zaad + 5)) + 1.5: return [Palet.ROZE[2], Palet.GEEL[1], Color("#FFFDF6"), Palet.LILA[2], Color("#FFFDF6")][int(Ruis.vlek(p.x, p.y * 3.0, 16.0, zaad + 6) * 6.0 + h % 3) % 5]
	return rij[1 if v > 0.6 else (2 if v > 0.3 else 3)]

## Rijen die naar een verdwijnpunt lopen. `diep` is 1 aan de einder en 0 vooraan.
static func _rijen(p: Vector2i, hoog: int, zaad: int, soort: String) -> Color:
	var af := hoog - p.y + 3.0
	var baan := (p.x - 150.0) / af * 6.0 + 400.0
	var nr := floori(baan)
	var u := baan - nr
	var ver := absf(baan - 400.0) > af * 0.9 or af < 9.0        # hier zijn de rijen te smal om te zien
	var dicht := not ver                      # dichtbij genoeg om de voren te zien
	match soort:
		"koren":
			var v := Ruis.vlek(p.x, p.y * 2.5, 26.0, zaad)
			if posmod(nr, 6) == 0 and dicht: return Palet.WEI[3]             # een karrespoor
			var h := Ruis.heel(p.x, p.y >> 1, zaad) % 100
			if dicht and h < 12: return Palet.GEEL[0] if p.y & 1 else Palet.GEEL[3]
			return Palet.GEEL[1 if v > 0.62 else 2].lerp(Palet.ZAND[2], 0.3) if v > 0.3 else Palet.GEEL[3].lerp(Palet.ZAND[2], 0.45)
		"tulpen":
			var bed := posmod(nr, 7)
			if ver: bed = posmod(floori((af * 1.4 + p.x * 0.03) / 3.0), 7)         # banen dwars aan de einder
			elif u > 0.80: return Palet.GRAS[2 if u < 0.9 else 3]
			var rij: Array = [Palet.ROZE, Palet.GEEL, Palet.ROOD, Palet.LILA, Palet.WITHOUT, Palet.HERFST, Palet.ROZE][bed]
			var i := 2 if bed in [0, 1, 2, 3] else 1
			var h := Ruis.heel(p.x >> 1, p.y, zaad) % 100
			if dicht and h < 9: return Palet.GRAS[2]
			return rij[i - 1] if h > (74 if dicht else 88) else rij[i]
	if ver: return Palet.AARDE[1].lerp(Palet.AARDE[2], 0.7 if p.y & 1 else 0.3)
	u = fposmod(baan * 2.0, 1.0)
	return Palet.AARDE[1] if u < 0.3 else (Palet.AARDE[2] if u < 0.72 else Palet.AARDE[3].lerp(Palet.AARDE[2], 0.4))
