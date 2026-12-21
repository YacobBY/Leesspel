# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Stempels := preload("res://texturen/stempels.gd")
const GEBRUIK := "grond"
const WAT := "gras; kort = gemaaid met banen, hoog = hoge halmen, bloem = wei vol bloemetjes, wei = geel hooiland, bos = donker onder bomen, nat = drassig, herfst = met gevallen blad, confetti = platgelopen kermisgras met confetti"
const SOORTEN := ["", "kort", "hoog", "bloem", "wei", "bos", "nat", "herfst", "confetti"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "hoog": return _hoog(p, px, zaad)
	var rij: Array = Palet.GRAS
	var van := 1
	match soort:
		"wei": rij = Palet.WEI
		"bos": van = 3
		"nat":
			rij = Palet.MOS
			van = 2
	var v := Ruis.wolk(p.x, p.y, 17.0, zaad) * 0.95 + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.26
	var stil := false
	match soort:
		"kort": v = 0.40 + (0.22 if posmod(p.x, 16) < 8 else 0.0) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.2
		"bloem":
			# de bloemen staan in groepen: waar de vlek licht is staan er veel
			var c := Stempels.strooi(px, Vector2i(9, 7), 0.12 + 0.62 * smoothstep(0.42, 0.75, Ruis.wolk(p.x, p.y, 21.0, zaad + 31)), ["madelief", "madelief_klein", "boterbloem", "madelief", "spriet", "klaver"], zaad + 30)
			if c.a > 0.0: return c
			c = Stempels.strooi(px, Vector2i(19, 13), 0.30, ["korenbloem", "klaproos", "spriet_hoog", "graspluim"], zaad + 34)
			if c.a > 0.0: return c
		"herfst":
			var c := Stempels.strooi(px, Vector2i(11, 8), 0.10 + 0.6 * smoothstep(0.35, 0.75, Ruis.wolk(p.x, p.y, 19.0, zaad + 32)), ["blad_oranje", "blad_geel", "blad_oranje", "takje"], zaad + 30)
			if c.a > 0.0: return c
		"confetti":
			var c := Stempels.strooi(px, Vector2i(7, 5), 0.16 + 0.6 * smoothstep(0.40, 0.8, Ruis.wolk(p.x, p.y, 23.0, zaad + 33)), ["confetti_r", "confetti_b", "confetti_y", "confetti_p", "confetti_v", "confetti_w"], zaad + 30)
			if c.a > 0.0: return c
			c = Stempels.strooi(px, Vector2i(31, 19), 0.42, ["slinger_r", "slinger_b", "slinger_y"], zaad + 35)
			if c.a > 0.0: return c
			# waar veel gelopen is wordt het gras geel en kaal
			var plat := Ruis.wolk(p.x, p.y, 26.0, zaad + 36) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.16
			if plat > 0.70: return Palet.ZAND[2].lerp(Palet.WEI[1], 0.35)
			if plat > 0.57: return Palet.WEI[2 if v < 0.5 else 1]
			stil = true
	var i := van + (0 if v > 0.64 else (1 if v > 0.33 else 2))
	# losse sprietjes: een licht puntje op een donker steeltje
	var h := Ruis.heel(px.x, px.y >> 1, zaad + 9)
	if h % (61 if soort == "kort" or stil else 27) == 0: i += -1 if px.y & 1 == 0 else 1
	return rij[clampi(i, 0, rij.size() - 1)]

## Pollen van halmen over elkaar, de voorste het laatst; elke pol waaiert uit en staat net ergens anders.
static func _hoog(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var v := Ruis.wolk(p.x, p.y, 19.0, zaad) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.10
	var licht := 0 if v > 0.60 else (1 if v > 0.34 else 2)
	var k0 := floori(px.y / 4.0)
	for k in range(k0 + 3, k0 - 1, -1):
		var x := px.x + Ruis.heel(k, 7, zaad) % 60
		var pol := floori(x / 9.0)
		for i: int in [pol, pol + 1, pol - 1]:
			var h := Ruis.heel(i, k, zaad)
			if h % 5 == 0: continue
			var voet: int = (k + 1) * 4 - (h >> 3) % 3
			var d := voet - 1 - px.y
			if d < 0: continue
			var mx: int = i * 9 + 2 + (h >> 5) % 6
			# drie halmen: links en rechts buigen naar buiten, de middelste is het langst
			var hoog: int = 7 + (h >> 8) % 5
			var u := x - mx
			var bocht := d * d / 26
			var tip := -1
			if u == (1 if h & 1 and d > 5 else 0) and d < hoog: tip = hoog - d
			elif u == -1 - bocht and d < hoog - 3: tip = hoog - 3 - d
			elif u == 1 + bocht and d < hoog - 2: tip = hoog - 2 - d
			elif absi(u) <= 1 and d < 2: tip = 9
			if tip < 0: continue
			if tip == 1 and hoog == 11 and h % 3 == 1: return Palet.WEI[0]
			return Palet.GRAS[licht + (0 if tip < 3 else (1 if tip < 6 else 2))]
	return Palet.GRAS[licht + 2]
