# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/leesding.gd"
## Het leesding van aflevering 4; onderdelen/leesding.gd roept het aan (zelfde afspraken: [penseel, tekstvlak]):
##   kijker     een bord door de kijker van Tuur gezien: de koperen ring, daarin de nacht aan de rand van de wereld, het bord van de halte van dichtbij
##              (de blauwe schijf met de zon erboven, sneeuw erop), en links onder de gloed en de wang van wie daar zit te wachten
const KOPER_ := [Color("#FFE6B0"), Color("#FBD07E"), Color("#E9AE58"), Color("#C98A44"), Color("#9C6638"), Color("#74492F")]
const LUCHT_ := [Color("#4A5694"), Color("#3C467F"), Color("#2F386B"), Color("#262E5C")]
const WARM_ := [Color("#FFDFA0"), Color("#F3B58F"), Color("#C98DA6"), Color("#8B74AC"), Color("#5E5C9B")]
const HOUT_ := [Color("#C99263"), Color("#AD7850"), Color("#8E5F42"), Color("#704A38"), Color("#573A31")]
const SNEEUW_ := [Color("#FFFFFF"), Color("#EEF4FF"), Color("#D3E0F6"), Color("#B4C7EA")]
const ZON_ := [Color("#FFF6CC"), Color("#FFEB9C"), Color("#FFDC70"), Color("#F8C650"), Color("#E5A344")]

static func kijker(h: int, n: int) -> Array:
	var hoog := maxi(h + 96, 226)
	var t := Penseel.new(B, hoog + 4)
	var m := Vector2(126, (hoog + 2) / 2.0)
	var ry := hoog / 2.0
	var e := 2.1 + 0.6 * (n - 1)
	var vorm := func(f: float) -> Array:
		var uit := []
		for i in 72:
			var a := TAU * i / 72.0
			uit.append([m.x + signf(cos(a)) * pow(absf(cos(a)), 2.0 / e) * (125.0 - f), m.y + signf(sin(a)) * pow(absf(sin(a)), 2.0 / e) * (ry - f)])
		return uit
	t.vh(vorm.call(0.0), KOPER_, {"toon": 3})
	t.vh(vorm.call(2.4), [KOPER_[1]], {"lijn": false})
	t.vh(vorm.call(4.6), [KOPER_[2]], {"lijn": false})
	t.vh(vorm.call(8.6), [KOPER_[4]], {"lijn": false})
	t.vh(vorm.call(10.4), [LUCHT_[1]], {"lijn": false})
	for i in 12:
		var a := TAU * (i + 0.5) / 12.0
		t.ov(m.x + signf(cos(a)) * pow(absf(cos(a)), 2.0 / e) * 119.4, m.y + signf(sin(a)) * pow(absf(sin(a)), 2.0 / e) * (ry - 5.6), 1.8, 1.8, KOPER_, {"toon": 4})
	var ring: Array = t._kl.duplicate()          # wat verder uitsteekt dan het gat zit straks achter het koper
	# de lucht: nacht, en links onder steeds warmer, want daar zit hij
	var zon := Vector2(8.0, m.y + ry * 0.86)
	t.verf(Rect2i(0, 0, B, hoog + 4), func(x: int, y: int, k: Color):
		if k != LUCHT_[1]: return k
		var af := Vector2(x, y).distance_to(zon) / 44.0 + (0.35 if (x + y) % 2 else 0.0)
		if af < 5.0: return WARM_[clampi(int(af), 0, 4)]
		return LUCHT_[clampi(int((y - m.y + ry) / hoog * 3.4 + (0.3 if (x + y) % 2 else 0.0)), 0, 3)])
	for i in 26:
		var q := Vector2(20 + Ruis.punt(i, 1, 14) * 214, 14 + Ruis.punt(i, 2, 14) * (hoog - 30))
		if q.distance_to(zon) > 150.0: t.stip([[int(q.x), int(q.y)]] if i % 4 else [[int(q.x), int(q.y)], [int(q.x) + 1, int(q.y)], [int(q.x), int(q.y) + 1], [int(q.x) - 1, int(q.y)], [int(q.x), int(q.y) - 1]], Color("#FFF6CC") if i % 3 else Color("#AEB9E8"))
	# een stukje van zijn wang, en een straal die over de rand komt
	t.ov(zon.x, zon.y + 6, 52, 44, ZON_, {"op": true, "bol": true, "lijn": false})
	t.ov(zon.x + 30, zon.y - 9, 6.5, 3.6, [Color("#F9B37F")], {"op": true, "lijn": false})
	# het bord: een paal, de schijf met de zon erop, en het witte bord met een lijst van hout
	var br: int = [188, 196, 206][n - 1]
	var y0 := m.y - h / 2.0 + 6.0
	t.bk(119, y0 + h, 133, hoog, HOUT_, {"op": true, "toon": 2})
	t.ov(126, y0 - 14, 27, 25, HOUT_, {"op": true, "toon": 2})
	t.ov(126, y0 - 14, 23.5, 21.5, [Color("#8CC3EE"), Color("#6FAEE4"), Color("#5B9AD6"), Color("#4A82BE")], {"op": true, "toon": 1})
	for i in 10:
		var a := TAU * i / 10.0 + 0.2
		t.st([[126 + cos(a) * 11.5, y0 - 15 + sin(a) * 11], [126 + cos(a) * 17.5, y0 - 15 + sin(a) * 16.5]], 2.2, [ZON_[2]], {"op": true, "lijn": false})
	t.ov(126, y0 - 15, 9.5, 9.2, ZON_, {"op": true, "toon": 1})
	var x0 := 126 - br / 2.0 - 7.0
	var x1 := 126 + br / 2.0 + 7.0
	t.vh(_rand(x0, y0 - 7, x1, y0 + h + 7, 0.6, 17, 41 + n, 5), HOUT_, {"op": true, "toon": 1})
	t.vh(_rand(x0 + 4.4, y0 - 2.6, x1 - 4.4, y0 + h + 2.6, 0.4, 17, 47 + n, 3), [Color("#FFFDF6")], {"op": true, "lijn": true})
	t.verf(Rect2i(0, 0, B, hoog + 4), func(x: int, y: int, k: Color): return Color("#FFF8E8") if k == Color("#FFFDF6") and Ruis.wolk(x, y, 19.0, 9) > 0.66 else k)
	# een mutsje sneeuw op de rand, dun genoeg om de regels vrij te laten
	var top: Array = [[x0 - 1, y0 - 3]]
	for i in 15: top.append([x0 + (x1 - x0) * i / 14.0, y0 - 9.5 - 2.4 * sin(i * 1.7) - (1.6 if i % 3 == 0 else 0.0)])
	top.append([x1 + 1, y0 - 3])
	for i in 15: top.append([x1 - (x1 - x0) * i / 14.0, y0 - 4.6 + 1.6 * sin(i * 2.3)])
	t.vh(top, SNEEUW_, {"op": true, "toon": 1})
	t.ov(126, y0 - 38, 13, 3.6, SNEEUW_, {"op": true, "toon": 1})
	for y in hoog + 4:
		for x in B: if pow(absf((x + 0.5 - m.x) / 115.4), e) + pow(absf((y + 0.5 - m.y) / (ry - 9.6)), e) > 1.0: t._kl[y * B + x] = ring[y * B + x]
	return [t, [126 - br / 2, int(y0), br, h]]
