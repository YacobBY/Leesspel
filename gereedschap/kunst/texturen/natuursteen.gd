# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "muur"
const WAT := "muur van onregelmatige natuursteen in warme tinten; grijs = koele veldkeien, mos = met mos in de voegen, berg = ruw gestapeld zonder voegen"
const SOORTEN := ["", "grijs", "mos", "berg"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var beste := 99.0
	var tweede := 99.0
	var h := 0
	var hoog := 0.0
	var r0 := floori(px.y / 11.0)
	for r: int in [r0 - 1, r0, r0 + 1]:
		var x := px.x + Ruis.heel(r, 5, zaad) % 19
		var k0 := floori(x / 19.0)
		for k: int in [k0 - 1, k0, k0 + 1]:
			var n := Ruis.heel(k, r, zaad)
			var dx := absf(x - k * 19 - 5.0 - n % 9)
			var dy := px.y - r * 11 - 3.0 - (n >> 5) % 5
			# bijna rechthoekig: stenen, geen bellen
			var d := maxf(dx * 0.56, absf(dy)) + (dx * 0.56 + absf(dy)) * 0.35
			if d < beste:
				tweede = beste
				beste = d
				h = n >> 9
				hoog = dy
			elif d < tweede: tweede = d
	var rand := tweede - beste
	var grijs := soort == "grijs" or (soort == "berg" and h % 3 == 0)
	var voeg: Color = Palet.ROTS[3] if soort == "berg" else (Palet.STEEN[3] if grijs else Palet.PLEISTER[3])
	if soort == "mos" and Ruis.wolk(px.x, px.y, 21.0, zaad + 2) + Ruis.vlek(px.x, px.y, 3.0, zaad + 3) * 0.12 > (0.55 if rand < 1.6 else 0.74): return Palet.MOS[2 if Ruis.vlek(px.x, px.y, 4.0, zaad) + (0.3 if hoog > 1.0 else 0.0) > 0.5 else 3].lerp(Palet.GRAS[4], 0.3)
	if rand < 1.2: return voeg
	var kl: Array = [Palet.ROTS[1], Palet.ROTS[0], Palet.PLEISTER[2], Palet.STEEN[2], Palet.ROTS[1]] if not grijs else [Palet.STEEN[1], Palet.STEEN[2], Palet.STEEN[1], Palet.STEEN[2], Palet.ROTS[1]]
	var c: Color = kl[h % 5]
	if rand < 2.6: return c.lerp(Color.WHITE, 0.32) if hoog > 0.0 else c.lerp(voeg, 0.45)
	if Ruis.punt(px.x >> 1, px.y, zaad + 6) < 0.05: return c.lerp(voeg, 0.3)
	return c
