# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Texturen van de zolder: een stoffige plankenvloer, de topgevel, het lage muurtje onder het dak en de zijkant van het trapgat.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["vloer", "gevel", "muurtje", "kant"]
const STOF := [Color("#DECBB6"), Color("#D2BCA6"), Color("#C5AE9B"), Color("#B09888"), Color("#947C73"), Color("#7C675F")]   # hout met een laag stof

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"gevel": return _gevel(p, px, zaad)
		"muurtje": return Palet.HOUT[4].lerp(Palet.GROT[3], 0.18) if posmod(p.y, 6) == 0 else Palet.HOUT[3].lerp(Palet.HOUT[4], 0.35 + 0.4 * Ruis.punt(p.x >> 4, p.y / 6, zaad)).lerp(Palet.GROT[2], 0.12)
		"kant": return Palet.HOUT[5] if posmod(p.y, 5) == 0 else Palet.HOUT[4]
	return _vloer(p, zaad)

## Brede planken die naar het raam toe lopen (langs z), zacht van tint zodat een dier er goed op te zien is.
static func _vloer(p: Vector2i, zaad: int) -> Color:
	var nr := floori(p.x / 8.0)
	var rest := posmod(p.x, 8)
	var langs := p.y + Ruis.heel(nr, 0, zaad) % 60
	var stuk := floori(langs / 52.0)
	var t := Ruis.punt(nr, stuk, zaad)
	if rest == 0: return STOF[4] if Ruis.punt(nr, p.y >> 3, zaad + 2) < 0.6 else STOF[3]
	if posmod(langs, 52) == 0: return STOF[4]
	if posmod(langs, 52) == 3 and rest in [2, 6]: return STOF[3]
	var c: Color = STOF[1].lerp(STOF[2], t)
	if rest == 1: c = c.lerp(STOF[0], 0.45)
	var nerf := Ruis.punt(rest + nr * 11, langs >> 3, zaad + 5)
	if nerf < 0.08: c = c.lerp(STOF[3], 0.45)
	elif nerf > 0.95: c = c.lerp(STOF[0], 0.4)
	return c

## Staande planken van de topgevel; rustig, want hier staat alles voor.
static func _gevel(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var nr := floori(p.x / 9.0)
	var rest := posmod(p.x, 9)
	var t := Ruis.punt(nr, 0, zaad)
	var c: Color = Palet.HOUT[2].lerp(Palet.HOUT[3], 0.35 + t * 0.5).lerp(Palet.LILA[3], 0.10)
	if rest == 0: return c.lerp(Palet.HOUT[5], 0.55)
	if rest == 1: return c.lerp(Palet.HOUT[1], 0.35)
	var nerf := Ruis.punt(rest + nr * 13, p.y >> 4, zaad + 5)
	if nerf < 0.10: return c.lerp(Palet.HOUT[4], 0.4)
	var kx := floori(p.y / 26.0)
	if Ruis.punt(nr, kx, zaad + 3) < 0.35:
		var d := Vector2(rest - 5, (p.y - kx * 26 - 12) * 0.6).length()
		if d < 0.8: return Palet.HOUT[5]
		if d < 1.8: return c.lerp(Palet.HOUT[4], 0.7)
	return c
