# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "muur"
const WAT := "tentdoek met banen en plooien: rood met wit; blauw, geel en groen net zo, doek = effen zeildoek met naden, nacht = donkerblauw met sterren (voor een waarzegster of circus)"
const SOORTEN := ["", "blauw", "geel", "groen", "doek", "nacht"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var breed := 22 if soort != "doek" else 44
	# het doek hangt een beetje: de banen golven mee
	var x := px.x + 2200 + roundi(sin(px.y * 0.035) * 1.6)
	var baan := floori(x / float(breed))
	var u := posmod(x, breed)
	var rij: Array = {"": Palet.ROOD, "blauw": Palet.BLAUW, "geel": Palet.GEEL, "groen": Palet.MINT, "doek": Palet.PLEISTER, "nacht": Palet.BLAUW}[soort]
	var licht := baan & 1 == 0
	var c: Color = Palet.WITHOUT[0] if licht else (rij[0].lerp(rij[1], 0.55) if soort != "geel" else rij[1].lerp(rij[2], 0.5))
	var schaduw: Color = Palet.WITHOUT[2] if licht else rij[1].lerp(rij[2], 0.35)
	if soort == "doek":
		c = Palet.PLEISTER[1]
		schaduw = Palet.PLEISTER[2]
	if soort == "nacht":
		c = Palet.BLAUW[4].lerp(Palet.LILA[4], 0.45 if licht else 0.7)
		schaduw = Palet.BLAUW[5].lerp(Palet.LILA[5], 0.5)
		var k := Vector2i(floori(x / 17.0), floori(px.y / 15.0))
		if Ruis.punt(k.x, k.y, zaad) < 0.5:
			var q := Vector2i(posmod(x, 17) - 4 - Ruis.heel(k.x, k.y, zaad) % 9, posmod(px.y, 15) - 4 - Ruis.heel(k.x, k.y, zaad + 1) % 7)
			var groot := 2 if Ruis.heel(k.x, k.y, zaad + 2) % 4 == 0 else (1 if Ruis.heel(k.x, k.y, zaad + 2) % 4 == 1 else 0)
			if (q.x == 0 and absi(q.y) <= groot) or (q.y == 0 and absi(q.x) <= groot): return Palet.GEEL[0]
	if u == 0: return schaduw.lerp(rij[3], 0.25)
	# plooien: een brede schaduw naast de naad en een smalle halverwege, naar onderen toe breder
	var plooi := 2.0 + 2.0 * Ruis.vlek(baan * 7.0, px.y, 40.0, zaad)
	if u < plooi or (u < plooi + 2 and (u + px.y) % 2 == 0): return schaduw
	var m := breed * 0.55 + (Ruis.vlek(baan * 5.0 + 40.0, px.y, 60.0, zaad) - 0.5) * 8.0
	if absf(u - m) < 1.0: return c.lerp(schaduw, 0.55)
	return c
