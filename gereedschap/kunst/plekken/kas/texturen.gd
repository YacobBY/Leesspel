# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## land: het droge herfstland (B: sneeuw). vloer: het tegelpad en de aarde van de kas (A: onder een dun pak sneeuw).
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Steen := preload("res://texturen/steen.gd")
const Sneeuw := preload("res://texturen/sneeuw.gd")
const SOORTEN := ["land", "vloer"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var winter := Jaar.nu == "winter"
	if soort == "land":
		if winter: return Sneeuw.kleur(p, px, zaad, "")
		var v := Ruis.wolk(p.x, p.y, 14.0, zaad) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.25
		var r := [Color("#C9AA78"), Color("#B9966A"), Color("#A8855F"), Color("#957356")]
		return r[clampi(int((v - 0.2) * 6.0), 0, 3)]
	# het pad: van de deur links, voor het bed langs, naar de achterdeur en naar voren
	var x := (p.x - p.y) * 2 + 135
	var y := p.x + p.y + 160
	var af := minf(absf(y - 262.0 + absf(x - 135) * 0.32) - 20.0, Vector2((x - 135) / 62.0, (y - 292) / 34.0).length() * 30.0 - 30.0)
	af = minf(af, maxf(absf(x - 135) - 11.0, y - 262.0))
	var tegel := _tegel(p, zaad)
	var los := Ruis.vlek(p.x, p.y, 4.0, zaad + 3) * 6.0 - 3.0
	var c: Color = tegel if af + los < 0.0 else _aarde(p, zaad)
	if winter: return c
	var dek := Ruis.wolk(p.x, p.y, 11.0, zaad + 9)
	if af + los < 0.0 and dek < 0.52: return c.lerp(Color("#CAD3E6"), 0.35)
	return Sneeuw.kleur(p, px, zaad, "")

static func _tegel(p: Vector2i, zaad: int) -> Color:
	var a := posmod(p.x, 8)
	var c := posmod(p.y, 8)
	if a == 0 or c == 0: return Color("#B9A793")
	var r := Ruis.punt(floori(p.x / 8.0), floori(p.y / 8.0), zaad)
	var t: Color = [Color("#EFE4D2"), Color("#E7D9C6"), Color("#F3EADB"), Color("#DFD2C4")][int(r * 3.99)]
	if a == 1 or c == 1: return t.lerp(Color.WHITE, 0.3)
	return t.darkened(0.05) if Ruis.punt(p.x, p.y, zaad + 1) < 0.06 else t

static func _aarde(p: Vector2i, zaad: int) -> Color:
	var v := Ruis.punt(p.x, p.y, zaad + 2)
	if Ruis.wolk(p.x, p.y, 7.0, zaad + 4) > 0.70: return Palet.MOS[3 if v < 0.6 else 2]
	return Palet.AARDE[2 if v < 0.70 else (1 if v < 0.9 else 3)]
