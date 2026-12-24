# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grond om de molen. In de nacht liggen de akkers als een deken om de molen: waar ze lagen is kale sneeuw met de afdruk van elk lapje. Overdag
## liggen ze er weer, onder een dun laagje sneeuw. Beide gebruiken dezelfde lapjes (lap), dus ze passen op elkaar.
##   "eigen/sneeuw"  de sneeuw waarop gelopen wordt        "eigen/pad"    platgetrapt, langs de voorrand
##   "eigen/afdruk"  de afdruk van de lapjes (nacht)       "eigen/akkers" de lapjes zelf (dag)
##   verte("eigen/dal_nacht"), verte("eigen/dal_dag"), verte("eigen/dorp_nacht"), verte("eigen/dorp_dag")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Oud := preload("res://plekken/molen/texturen.gd")
const SOORTEN := ["sneeuw", "pad", "afdruk", "akkers", "dal_nacht", "dal_dag", "dorp_nacht", "dorp_dag"]
const S: Array = Palet.SNEEUW
const PAD := [Color("#DAD3E4"), Color("#CCC3DB"), Color("#BDB2D0")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"pad": return PAD[clampi(int(Ruis.wolk(p.x, p.y, 7.0, zaad) * 3.4 - 0.4 + (Ruis.punt(p.x, p.y, zaad) - 0.5) * 0.8), 0, 2)]
		"afdruk": return _afdruk(p, px, zaad)
		"akkers": return _akkers(p, px, zaad)
		"dal_nacht", "dal_dag": return _dal(p, px, zaad, soort == "dal_dag")
		"dorp_nacht", "dorp_dag": return _dorp(p, px, soort == "dorp_dag")
	return _sneeuw(p, px, zaad)

static func _sneeuw(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var v := Ruis.wolk(p.x, p.y, 22.0, zaad)
	if Ruis.heel(px.x, px.y, zaad + 3) % 210 == 0: return S[3]
	return S[0 if v > 0.60 else (1 if v > 0.38 else 2)]

## Een lapje van de deken, of een stuk akker: [soort, langs, dwars, naad, omgedraaid]. u en w in voxels.
static func lap(u: float, w: float) -> Array:
	u += (Ruis.vlek(w, 3.0, 23.0, 5) - 0.5) * 3.0
	w += (Ruis.vlek(u, 7.0, 27.0, 6) - 0.5) * 3.0
	var rij := floori(w / 11.0)
	var kol := u / 14.0 + rij * 0.43
	var k := floori(kol)
	var a := (kol - k) * 14.0
	var b := w - rij * 11.0
	return [LAPPEN[posmod(k * 3 + rij * 5, LAPPEN.size())], a, b, a < 1.0 or b < 1.0, posmod(k + rij, 2) == 0]
const LAPPEN := ["lila", "roze", "lila2", "geel", "mint", "groen2", "groen", "koren"]

## Geel dat niet op lamplicht lijkt: dat laat het spel in de nacht branden (avond.gdshader, GLOEI).
const KOREN := [Color("#EFC55C"), Color("#F3D27A")]

## De kleur binnen een lapje: rijen bloemen, koren of sla. Rustig: een kleur, en om de vier een donkere rij.
static func gewas(soort: String, a: float, b: float, om: bool) -> Color:
	var i := floori(a)
	var j := floori(b)
	var rij := posmod(j if om else i, 4)
	var langs := i if om else j
	match soort:
		"lila": return Palet.LILA[3 if rij == 0 else (1 if rij == 2 and posmod(langs, 2) == 0 else 2)]
		"lila2": return Palet.LILA[2 if rij == 0 else 1]
		"geel": return Palet.GEEL[3] if rij == 0 else (KOREN[1] if rij == 2 and posmod(langs, 2) == 0 else KOREN[0])
		"groen": return Palet.GRAS[4 if rij == 0 else 2]
		"groen2": return Palet.GRAS[4] if posmod(i, 4) == 2 and posmod(j, 4) == 2 else Palet.GRAS[1]
		"roze": return Palet.ROZE[3 if rij == 0 else (1 if rij == 2 and posmod(langs, 2) == 0 else 2)]
		"mint": return Palet.MINT[4] if posmod(i, 4) == 2 and posmod(j, 4) == 2 else Palet.MINT[2]
	return KOREN[0] if rij == 0 else Color("#F5DE98")

static func _afdruk(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var l := lap((p.x - p.y) * 0.75, (p.x + p.y) * 0.9)
	if l[3]: return S[4] if Ruis.punt(p.x, p.y, 3) < 0.8 else S[3]
	if l[1] < 2.0 or l[2] < 2.0: return S[0]
	var rij := posmod(floori(l[2] if l[4] else l[1]), 4)
	if rij == 0 and Ruis.punt(p.x >> 1, p.y >> 1, zaad) < 0.72: return S[3]
	return S[1 if l[0] in ["lila", "groen", "roze", "mint"] else 2]

static func _akkers(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var l := lap((p.x - p.y) * 0.75, (p.x + p.y) * 0.9)
	if l[3]: return Palet.GRAS[4].lerp(S[2], 0.3) if Ruis.punt(p.x >> 1, p.y >> 1, 3) < 0.7 else S[1]
	var dek := Ruis.wolk(p.x, p.y, 11.0, zaad + 2)
	if dek > 0.70: return S[0 if dek > 0.76 else 1]
	var rij := posmod(floori(l[2] if l[4] else l[1]), 4)
	if rij in [1, 2]: return S[1 if rij == 1 else 2]                             # tussen de rijen ligt sneeuw
	return gewas(l[0], l[1], l[2], l[4]).lerp(S[1], 0.10)

static func _dal(p: Vector2i, px: Vector2i, zaad: int, dag: bool) -> Color:
	var c: Color = Oud.kleur(p, px, zaad, "dal")
	var heg: bool = c in [Palet.LOOF[3], Palet.GRAS[4]]
	var weg: bool = c in [Palet.ZAND[0], Palet.ZAND[1], Palet.ZAND[3]]
	if dag:
		if heg: return Palet.GRAS[4].lerp(S[3], 0.35)
		if weg: return PAD[0] if c != Palet.ZAND[3] else PAD[2]
		return c.lerp(S[0], 0.42) if Ruis.wolk(p.x, p.y * 2.0, 13.0, 4) < 0.60 else S[1]
	if heg: return S[4]
	if weg: return PAD[0] if c != Palet.ZAND[3] else PAD[2]
	var licht := c.r * 0.3 + c.g * 0.59 + c.b * 0.11
	return S[1 if licht > 0.80 else 2]

static func _dorp(p: Vector2i, px: Vector2i, dag: bool) -> Color:
	var c: Color = Oud.kleur(p, px, 1, "dorp")
	if c.a < 0.5: return c
	var boven: Color = Oud.kleur(Vector2i(p.x, p.y + 2), px, 1, "dorp")
	if boven.a < 0.5 and p.y > 4: return S[0]                                        # sneeuw op het dak
	if c in [Palet.LOOF[3], Palet.LOOF[2]]: return S[2 if c == Palet.LOOF[3] else 0]
	if c == Palet.LICHT: return Palet.LICHT if dag else Palet.GROT[3]                 # alle lichten uit
	return c if dag else c.lerp(Palet.GROT[2], 0.35)
