# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "muur"
const WAT := "de binnenkant van een holle boom: warm hout met lange vezels en knoesten; bast = ruwe schors van buiten, berk = witte berkenbast"
const SOORTEN := ["", "bast", "berk"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var x := px.x + 4000.0
	var y := float(px.y)
	if soort == "berk":
		var s := Ruis.heel(floori(x / 13.0), floori(y / 5.0), zaad)
		var u := posmod(int(x), 13)
		if s % 4 == 0 and posmod(px.y, 5) in [1, 2] and u > s / 7 % 5 and u < 7 + s / 31 % 6: return Palet.STEEN[4] if posmod(px.y, 5) == 1 else Palet.STEEN[3]
		return Palet.WITHOUT[0] if Ruis.vlek(x, y * 0.2, 9.0, zaad) > 0.4 else Palet.WITHOUT[1]
	# knoesten duwen de vezels opzij
	var knoest := 9.0
	var cx := floori(x / 66.0)
	var cy := floori(y / 74.0)
	for i in range(-1, 2):
		for j in range(-1, 2):
			if Ruis.punt(cx + i, cy + j, zaad + 3) > 0.5: continue
			var m := Vector2((cx + i) * 66 + 12 + Ruis.heel(cx + i, cy + j, zaad + 4) % 42, (cy + j) * 74 + 14 + Ruis.heel(cx + i, cy + j, zaad + 5) % 46)
			var d := Vector2(x - m.x, (y - m.y) * 0.62)
			var r := 5.0 + Ruis.heel(cx + i, cy + j, zaad + 6) % 3
			knoest = minf(knoest, d.length() / r)
			if d.length() < r * 4.0: x += signf(d.x) * -r * 0.9 * pow(1.0 - d.length() / (r * 4.0), 2.0) * 2.0
	if knoest < 1.0 and soort == "":
		if knoest < 0.34: return Palet.HOUT[4]
		return Palet.HOUT[2] if fposmod(knoest * 3.2, 1.0) > 0.45 else Palet.HOUT[3]
	x += (Ruis.wolk(px.x + 300.0, y, 46.0, zaad + 1) - 0.5) * 26.0
	var v := Ruis.vlek(x, y * 0.10, 8.0, zaad) * 0.62 + Ruis.vlek(x, y * 0.16, 3.4, zaad + 2) * 0.38
	if soort == "bast":
		# lange groeven van boven naar beneden, met hier en daar een dwarsbarst
		var groef := absf(Ruis.vlek(x, y * 0.09, 9.0, zaad + 7) - 0.5)
		if groef < 0.05: return Palet.HOUT[5].lerp(Palet.ROTS[4], 0.4)
		var baan := floori(x / 9.0)
		if posmod(px.y + Ruis.heel(baan, 1, zaad) % 31, 31) == 0 and v < 0.6: return Palet.HOUT[4].lerp(Palet.ROTS[4], 0.5)
		if groef < 0.11: return Palet.HOUT[4].lerp(Palet.ROTS[3], 0.4)
		return Palet.HOUT[3].lerp(Palet.ROTS[3], 0.5) if v < 0.45 else (Palet.HOUT[3].lerp(Palet.ROTS[2], 0.6) if v < 0.66 else Palet.HOUT[2].lerp(Palet.ROTS[2], 0.6))
	if v < 0.24: return Palet.HOUT[4].lerp(Palet.HOUT[3], 0.45)
	if v < 0.40: return Palet.HOUT[3].lerp(Palet.HOUT[2], 0.35)
	return Palet.HOUT[2].lerp(Palet.HOUT[1], 0.10 if v < 0.60 else 0.55)
