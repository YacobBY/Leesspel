# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const GEBRUIK := "verte"
const WAT := "glooiende heuvels met struikjes; velden = lappendeken van akkers, ver = blauwgroen, duin, sneeuw"
const SOORTEN := ["", "velden", "ver", "duin", "sneeuw"]

static func _top(x: float, hoog: int, zaad: int) -> int:
	return int(hoog * (0.42 + 0.58 * (Ruis.vlek(x, 0.0, 74.0, zaad) * 0.8 + Ruis.vlek(x, 9.0, 31.0, zaad) * 0.2)))

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var top := _top(p.x, px.y, zaad)
	var rij: Array = {"": Palet.GRAS, "velden": Palet.GRAS, "ver": Palet.MINT, "duin": Palet.ZAND, "sneeuw": Palet.SNEEUW}[soort]
	# struikjes en boompjes op de kam en de helling
	if soort in ["", "velden", "ver"]:
		for i in range(-1, 2):
			var c := floori(p.x / 13.0) + i
			if Ruis.punt(c, 1, zaad + 6) < 0.5: continue
			var bx := c * 13 + Ruis.heel(c, 2, zaad) % 10
			var by := _top(bx, px.y, zaad) - Ruis.heel(c, 3, zaad) % maxi(1, px.y / 2)
			var r := 2.0 + Ruis.punt(c, 4, zaad) * 2.4
			if Jaar.nu == "winter":                       # kale boompjes op een stam, met sneeuw op de zonkant: anders zijn het zwevende bollen
				var u := Vector2(p.x - bx, p.y - by - r - 2.0)
				if u.length() < r + 0.4: return Color("#E9EDF6") if u.x + u.y > r * 0.35 else (Color("#A9A3C0") if u.y < -r * 0.2 else Color("#C3C1D8"))
				if p.x == bx and p.y >= by - 1 and u.y < 0.0: return Color("#8B829F")
				continue
			var d := Vector2(p.x - bx, (p.y - by - r * 0.6) * 0.95).length()
			if d < r: return Palet.LOOF[2 if p.x - bx > 0 and p.y - by > r * 0.5 else 3] if soort != "ver" else Palet.MINT[3]
	if p.y > top: return Color(0, 0, 0, 0)
	var diep := top - p.y
	var i := 1 if diep < 2 else 2
	# de helling die van het licht af ligt; de grens loopt schuin en rafelig naar beneden
	var sx := p.x + diep * 1.5 + (Ruis.punt(p.x >> 2, p.y >> 1, zaad) - 0.5) * 5.0
	if diep > 1 and _top(sx + 7, px.y, zaad) > _top(sx - 7, px.y, zaad) + 1: i += 1
	elif diep > 5 and Ruis.vlek(p.x + p.y * 2.0, p.y * 3.0, 24.0, zaad) < 0.36: i += 1
	if soort == "velden" and diep > 3:
		var vak := floori((p.x + diep * 1.6) / 27.0) * 7 + floori((p.y + p.x * 0.18) / 9.0)
		var t := Ruis.heel(vak, 1, zaad) % 5
		if t == 0: return Palet.WEI[1] if posmod(p.x + p.y * 2, 5) else Palet.WEI[2]
		if t == 1: return Palet.GEEL[1].lerp(Palet.GRAS[1], 0.4)
		if t == 2: return Palet.GRAS[1]
	return rij[clampi(i, 0, rij.size() - 1)]
