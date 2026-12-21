# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de bijenwei: "eigen/bloemheuvel" voor de verte, "eigen/weide" (warm gras), "eigen/bloemzee" en "eigen/lavendel" op de grond.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["bloemheuvel", "bloemzee", "lavendel", "weide", "weidekant"]
const STEMPELS := {
	"wei_wit": [".w.", "wyw", ".w.", ".G.", ".G."],
	"wei_geel": [".y.", "yYy", ".y.", ".G."],
	"wei_lila": [".v.", "vVv", ".v.", ".V.", ".G."],
	"wei_roos": [".p.", "pPp", ".p.", ".G."],
}

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"bloemheuvel": return _heuvel(p, px.y, zaad)
		"lavendel": return _lavendel(p, px, zaad)
		"weide": return _weide(p, px, zaad)
		"weidekant":        # de treetjes van een helling: wat lichter, want een zijkant wordt vanzelf donker
			var k := _weide(p, px, zaad)
			return Color(minf(1.0, k.r / 0.89), minf(1.0, k.g / 0.88), minf(1.0, k.b / 0.93))
	return _zee(p, px, zaad)

static func _top(x: float, hoog: int, zaad: int) -> float:
	return hoog * (0.40 + 0.60 * (Ruis.vlek(x, 0.0, 88.0, zaad) * 0.85 + Ruis.vlek(x, 9.0, 37.0, zaad) * 0.15))

## Ronde heuvels met banen lavendel, koolzaad en klaver; de banen lopen met de bolling mee.
static func _heuvel(p: Vector2i, hoog: int, zaad: int) -> Color:
	var top := int(_top(p.x, hoog, zaad))
	if p.y > top: return Color(0, 0, 0, 0)
	var diep := top - p.y
	if diep < 2: return Palet.GRAS[1]
	var t := diep + p.x * 0.30 + (Ruis.vlek(p.x, p.y * 2.0, 40.0, zaad + 2) - 0.5) * 10.0
	var veld := floori(t / 11.0)
	var u := fposmod(t, 11.0)
	var schaduw := _top(p.x + diep + 8, hoog, zaad) > _top(p.x + diep - 8, hoog, zaad) + 1.5
	if u < 1.4: return Palet.GRAS[4 if schaduw else 3]
	var wat := Ruis.heel(veld, 3, zaad) % 5
	var rij := posmod(int(u), 3) == 0
	match wat:
		0, 1: return Palet.LILA[(2 if rij else 1) + int(schaduw)]
		2: return Palet.GEEL[(2 if rij else 1) + int(schaduw)].lerp(Palet.WEI[1], 0.15)
		3: return Palet.GRAS[(2 if rij else 1) + int(schaduw)]
	return Palet.WEI[(1 if rij else 0) + int(schaduw)]

## Een zee van bloemen: gras met stippen, in groepen van een kleur, dicht op elkaar.
static func _zee(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var v := Ruis.wolk(p.x, p.y, 15.0, zaad) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.3
	var gras: Color = Palet.GRAS[2 if v > 0.6 else (3 if v > 0.35 else 4)]
	# een bloem is een blokje van drie breed: licht boven, donker onder, en een steeltje
	var ky := floori(px.y / 4.0)
	var x := px.x + (ky & 1) * 3
	var kx := floori(x / 6.0)
	var h := Ruis.heel(kx, ky, zaad + 4)
	var dicht := smoothstep(0.30, 0.66, Ruis.wolk(p.x, p.y, 17.0, zaad + 8))
	if (h % 100) / 100.0 > 0.10 + 0.72 * dicht: return gras
	var u := posmod(x, 6) - (h >> 8) % 3
	var w := posmod(px.y, 4)
	if u < 0 or u > 2: return gras
	if w == 3 or (w == 0 and u != 1): return Palet.GRAS[5] if w == 3 and u == 1 else gras
	var groep := Ruis.vlek(p.x + 40, p.y + 90, 14.0, zaad + 12) + ((h >> 12) % 10 - 5) * 0.012
	var rij: Array = Palet.LILA if groep < 0.42 else (Palet.GEEL if groep < 0.58 else (Palet.ROZE if groep < 0.72 else Palet.WITHOUT))
	var i := 1 if groep < 0.72 else 0
	return rij[i + (0 if w == 0 or (w == 1 and u > 0) else (1 if w == 1 or u > 0 else 2))]

## Rijen lavendel, langs z.
static func _lavendel(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var u := posmod(p.x, 7)
	if u >= 5: return Palet.GRAS[4 if u == 5 else 3]
	var h := Ruis.heel(px.x, px.y, zaad) % 100
	var i := 1 if u == 0 else (2 if u < 3 else 3)
	if h < 18: i = maxi(1, i - 1)
	elif h > 88: return Palet.GRAS[4]
	return Palet.LILA[i]

## Kort gras met wat geel erin: warmer dan het gewone gras, en rustig genoeg om dieren op te zetten.
static func _weide(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var v := Ruis.wolk(p.x, p.y, 21.0, zaad) * 0.95 + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.20
	var i := 0 if v > 0.66 else (1 if v > 0.34 else 2)
	if Ruis.heel(px.x, px.y >> 1, zaad + 9) % 41 == 0: i += -1 if px.y & 1 == 0 else 1
	i = clampi(i, 0, 3)
	return Palet.GRAS[i + 1].lerp(Palet.WEI[i + 1], 0.55)
