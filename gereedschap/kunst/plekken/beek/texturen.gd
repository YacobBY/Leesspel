# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het water van de beek: een groot, kalm, blauwgroen vlak. Langs de kant is het ondiep en zie je de bodem; onder de wilg en onder de dijk spiegelt het groen.
## Ook waar de oevers lopen (`voor_y`, `achter_y`) en waar elke steen ligt (`steen`): de plek en de modellen rekenen er allebei mee.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["beek"]
const O := Vector2i(135, 96)

## helder beekwater, van glans naar diep
const B := [Color("#F2FFF6"), Color("#CDF2E6"), Color("#A9E3DB"), Color("#8AD2D0"), Color("#6FBFC6"), Color("#58A8B8"), Color("#478FA5")]
const BODEM := [Color("#DDE8C6"), Color("#C3DAC0"), Color("#A9CBBB")]

## De waterlijn aan onze kant en aan de overkant, in pixels.
static func voor_y(x: float) -> float: return 259.0 + 5.0 * sin(x * 0.021 + 0.4) - 7.0 * smoothstep(70.0, 0.0, x) - 5.0 * smoothstep(210.0, 275.0, x)
static func achter_y(x: float) -> float: return 163.0 + 3.0 * sin(x * 0.034 + 2.0) + 3.0 * smoothstep(110.0, 0.0, x)

## De drie rijen: [onderaan x, y, bovenaan x, y, aantal]
const RIJ := {"over": [104.0, 247.0, 116.0, 175.0, 6], "door": [154.0, 249.0, 157.0, 176.0, 6], "val": [206.0, 251.0, 197.0, 174.0, 7]}

## Midden van steen i (0 = de voorste) en zijn maat (1 = vooraan, kleiner naar achter).
static func steen(rij: String, i: int) -> Vector3:
	var r: Array = RIJ[rij]
	var t := i / float(r[4] - 1)
	var u := t * (1.12 - 0.12 * t)                    # naar achter iets dichter op elkaar
	var schots := (Ruis.punt(i, 3, 7 if rij == "over" else 12) - 0.5) * (5.0 if rij != "val" else 11.0)
	return Vector3(lerpf(r[0], r[2], t) + schots, lerpf(r[1], r[3], u), lerpf(1.0, 0.80, t))

static func kleur(_p: Vector2i, px: Vector2i, _zaad: int, _soort: String) -> Color:
	px += O
	var x := float(px.x)
	var y := float(px.y)
	var vb := voor_y(x) - y
	var ab := y - achter_y(x)
	var t := clampf(ab / maxf(1.0, ab + vb), 0.0, 1.0)
	var golf := Ruis.wolk(x * 0.55, y * 2.6, 24.0, 4)
	# de lucht spiegelt in brede, platte banen; het midden is het lichtst
	var i := 4
	if golf > 0.60: i = 3
	elif golf < 0.36: i = 5
	if t > 0.24 and t < 0.80 and Ruis.wolk(x * 0.4 + 60.0, y * 1.9, 30.0, 9) > 0.52: i -= 1
	# onder de dijk spiegelt de oever
	var rand := 9.0 + 8.0 * Ruis.punt(px.x / 3, 2, 5)
	if ab < rand: return B[5].lerp(Palet.GRAS[5], 0.42 if ab < rand * 0.6 else 0.26)
	# onder de wilg hangt een groene spiegeling in slierten
	var w := smoothstep(118.0, 30.0, x + 26.0 * (Ruis.vlek(px.x / 2 * 2, y * 0.18, 5.0, 3) - 0.5))
	if w > 0.32 and y < 236.0 + 14.0 * Ruis.punt(px.x / 3, 4, 8):
		var g := B[clampi(i, 0, 6)] as Color
		return g.lerp(Palet.WILG[4] if posmod(px.x / 3, 3) else Palet.WILG[5], 0.36 if w > 0.6 else 0.20)
	# ondiep: de bodem schijnt erdoor, met kiezels
	if vb < 19.0 + 9.0 * (Ruis.wolk(x, y, 11.0, 6) - 0.5):
		var k: Color = B[2].lerp(BODEM[1], 0.55) if vb < 9.0 else B[3].lerp(BODEM[2], 0.28)
		var s := Ruis.punt(px.x / 3, px.y / 2, 21)
		if s < 0.09: k = k.lerp(Palet.STEEN[3], 0.42)
		elif s > 0.93: k = k.lerp(BODEM[0], 0.6)
		return k
	return B[clampi(i, 2, 6)]
