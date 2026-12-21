# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "muur"
const WAT := "behang met stippen; streep, bloem, ster, stip (kleine stipjes), ruit en blad (ranken) zijn andere patronen (geef een kleur mee)"
const SOORTEN := ["", "streep", "bloem", "ster", "stip", "ruit", "blad"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var licht: Color = Palet.ROZE[0]
	var donker: Color = Palet.ROZE[1]
	var basis := licht.lerp(donker, 0.45)
	if soort == "streep": return licht if posmod(p.x, 10) < 5 else basis
	match soort:
		"stip":
			var r := floori(px.y / 8.0)
			var a := posmod(px.x + (6 if r & 1 else 0), 12)
			return Color("#FFFDF6") if a < 2 and posmod(px.y, 8) < 2 else basis
		"ruit":
			var a := posmod(px.x + px.y, 20)
			var c := posmod(px.x - px.y, 20)
			if a < 2 and c < 2: return Palet.GEEL[1]
			if a == 0 or c == 0: return Color("#FFFDF6")
			return licht if posmod(floori((px.x + px.y) / 20.0) + floori((px.x - px.y) / 20.0), 2) else basis
		"blad":
			# een slingerende rank om de 26 pixels, met om en om een blaadje
			var baan := floori(px.x / 26.0)
			var y := px.y + baan * 9
			var mx := baan * 26 + 13 + roundi(sin(y * TAU / 36.0) * 4.0)
			var d := px.x - mx
			if absi(d) < 1: return Palet.GRAS[3].lerp(basis, 0.25)
			var u := posmod(y, 9) - 4
			var kant := 1 if floori(y / 9.0) & 1 else -1
			var q := Vector2(d * kant - 4.5, u + (d * kant - 4) * 0.5)
			if q.x * q.x / 13.0 + q.y * q.y / 3.6 < 1.0: return Palet.GRAS[1 if q.y > 0 else 2].lerp(basis, 0.2)
			if floori(y / 9.0) % 4 == 0 and Vector2(d * kant + 5, u).length() < 2.3: return Color("#FFFDF6") if Vector2(d * kant + 5, u).length() > 1.0 else Palet.GEEL[2]
			return basis
	var rij := floori(px.y / 22.0)
	var q := Vector2i(posmod(px.x + (11 if rij & 1 else 0), 22) - 10, posmod(px.y, 22) - 10)
	match soort:
		"bloem":
			if absi(q.x) + absi(q.y) <= 1: return Palet.GEEL[2]
			if absi(q.x) <= 3 and absi(q.y) <= 3 and not (absi(q.x) == 3 and absi(q.y) == 3) and (absi(q.x) >= 1 or absi(q.y) >= 1): return Color("#FFFDF6")
			if q.x == 0 and q.y < -3 and q.y > -8: return Palet.GRAS[2]
			if q.y == -6 and absi(q.x) == 1: return Palet.GRAS[2]
		"ster":
			if (q.x == 0 and absi(q.y) <= 3) or (q.y == 0 and absi(q.x) <= 3) or (absi(q.x) <= 1 and absi(q.y) <= 1): return Color("#FFF6D0")
		_:
			if q.x * q.x + q.y * q.y <= 5: return Color("#FFFDF6")
	return basis
