# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vloer van het terras: kringen van steen om het midden (MX, MZ), met in de buitenste kring de maan van nieuw tot vol en terug.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["terras"]
const MX := 60.0
const MZ := 60.0
const R := 40.0

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, _soort: String) -> Color:
	var q := Vector2(p.x - MX, p.y - MZ)
	var d := q.length()
	var hk := rad_to_deg(atan2(q.y, q.x)) + 180.0
	if d > R - 2.0: return Palet.STEEN[1] if posmod(floori(hk / 7.5), 2) else Palet.STEEN[2]
	if d > R - 3.0: return Palet.STEEN[4]
	if d > R - 14.0:
		# de band met de manen
		if d < R - 13.0: return Palet.STEEN[4]
		var n := floori(hk / 45.0)
		var m := deg_to_rad(n * 45.0 + 22.5 - 180.0)
		var w := q - Vector2(cos(m), sin(m)) * (R - 8.0)
		if w.length() < 4.4: return _maan(w, n)
		return Palet.STEEN[2].lerp(Palet.LILA[1], 0.35) if Ruis.wolk(p.x, p.y, 7.0, zaad) > 0.4 else Palet.STEEN[2].lerp(Palet.LILA[2], 0.30)
	# het midden: rustige grote stenen in kringen
	var kring := floori(d / 7.0)
	var stuk := floori(hk / (360.0 / maxi(1, kring * 6)) + kring * 0.4)
	var voeg := d - kring * 7.0 < 0.8 or (kring > 0 and fposmod(hk / (360.0 / (kring * 6)) + kring * 0.4, 1.0) * d * TAU / (kring * 6) < 0.8)
	if voeg: return Palet.STEEN[2].lerp(Palet.STEEN[3], 0.35)
	var t := Ruis.punt(stuk, kring, zaad)
	return Palet.STEEN[1].lerp(Palet.PLEISTER[1], 0.6) if t < 0.35 else (Palet.STEEN[1].lerp(Palet.PLEISTER[1], 0.3) if t < 0.8 else Palet.STEEN[1])

## Schijf nr `n` van acht: het lichte deel groeit van links naar rechts, op het scherm gezien.
static func _maan(w: Vector2, n: int) -> Color:
	var sx := (w.x - w.y) / 6.2          # -1 .. 1 over de schijf
	var fase: float = [-1.0, -0.4, 0.0, 0.4, 1.1, 0.4, 0.0, -0.4][n]
	var licht := (sx < fase) if n < 4 else (sx > -fase)
	return Palet.GEEL[1] if licht else Palet.LILA[4].lerp(Palet.STEEN[4], 0.4)
