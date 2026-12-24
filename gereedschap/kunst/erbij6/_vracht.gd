# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat de vijf van het spoor bij zich hebben op weg naar het feest: hoogstens 40 bij 40, staat naast `gast` op de viersprong of bij de beek.
##   vracht_bol  een mand koek      vracht_knol  een kist met kroppen sla      vracht_olifant#0..3  een emmer papieren molentjes die draaien
##   vracht_pinguin_<tent|kast|kist>  zijn sneeuw op een karretje (naar dal.sneeuw)      vracht_roest  een net met flessen
## In erbij6/viersprong.gd en beek.gd:  Vracht.zet(e, px, py)   legt ze daar neer, elk met zijn `als`. Voor los gebruik: Vracht.tabel().
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const S: Array = Palet.SNEEUW
const KOEK := [Color("#F0C48E"), Color("#DFA96F"), Color("#C98D58"), Color("#A96F48")]
const SLA := [Color("#EAF4BC"), Color("#CFE694"), Color("#A9D07A"), Color("#83B566"), Color("#649758")]

const STANDEN := [
	{"naam": "Bol", "met": ["vracht"], "beeld": {"vracht": "vracht_bol"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]},
	{"naam": "Knol", "met": ["vracht"], "beeld": {"vracht": "vracht_knol"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["konijn@knol", "gast"]]},
	{"naam": "Ebbe", "met": ["vracht"], "beeld": {"vracht": "vracht_olifant#0"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["olifant", "gast"]]},
	{"naam": "Vries", "met": ["vracht"], "beeld": {"vracht": "vracht_pinguin_kast"}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast"]]},
	{"naam": "Roest", "met": ["vracht"], "beeld": {"vracht": "vracht_roest"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"]]}]

## Elk met zijn eigen schaduw in de plaat: dan is het op beide plekken precies hetzelfde beeld.
static func tabel() -> Dictionary:
	var uit := {}
	for n: Array in [["mand_koek", mand_koek, 15.0], ["kist_sla", kist_sla, 18.0], ["molentjes", molentjes, 9.0], ["sneeuwkar", sneeuwkar, 20.0], ["net_flessen", net_flessen, 14.0]]:
		uit[n[0]] = func(p := {}) -> Art.Plaat:
			var v = n[1].call(p)
			return load("res://erbij6/_modellen.gd").op_schaduw(v if v is Art.Plaat else Art.bak(v), [Vector2(-2, -1)], Vector2(n[2], n[2] * 0.36))
	return uit

## [wie, beelden, extra voorwaarde]
static func lijst() -> Array:
	var uit := [["bol", [["vracht_bol", "mand_koek"]], null], ["knol", [["vracht_knol", "kist_sla"]], null],
		["olifant", range(4).map(func(k): return ["vracht_olifant#%d" % k, "molentjes", {"beeld": k}]), null], ["roest", [["vracht_roest", "net_flessen"]], null]]
	for w: String in ["tent", "kast", "kist"]: uit.append(["pinguin", [["vracht_pinguin_" + w, "sneeuwkar", {"soort": w}]], ["dal", "sneeuw", w]])
	return uit

## beurt: "eerste" (de viersprong) of "tweede" (de beek); px, py = het voetpunt in pixels van de plaat. Tot `boven`: daarna zijn ze op weg naar de markt.
static func zet(e, beurt: String, px: int, py: int) -> void:
	var q: Vector2 = e.p.voxel(px, py)
	for w: Array in lijst():
		var als: Array = ["en", "%s_%s" % [beurt, w[0]], ["niet", "boven"]] + ([w[2]] if w[2] != null else [])
		e.ding("vracht", w[1], q.x, q.y, {"als": als, "ms": 260, "blok": false, "schaduw": false})

## Een gevlochten mand met een hengsel, vol ronde koeken met stukjes erin, en een geruite theedoek over de rand.
static func mand_koek(_p := {}) -> Art.Plaat:
	var t := Penseel.new(40, 40)
	t.slinger([[6.4, 20], [8.4, 8], [20, 2.8], [31.6, 8], [33.6, 20]], 3.0, HOUT, {"toon": 3})
	for q in [[12.0, 15.0, 6.6], [27.6, 14.6, 6.8], [19.8, 11.4, 6.8], [15.4, 19.4, 6.4], [25.0, 19.6, 6.4]]:
		t.ov(q[0], q[1], q[2], q[2], KOEK, {"toon": 1, "bol": true})
		for w in [[-3, -2], [1, -4], [3, 0], [-1, 1], [-4, 2], [2, 3]]: t.stip([[int(q[0] + w[0]), int(q[1] + w[1])], [int(q[0] + w[0]) + 1, int(q[1] + w[1])]], HOUT[6])
	t.vh([[4, 21], [36, 21], [31.6, 38], [8.4, 38]], HOUT, {"toon": 2})
	t.verf(Rect2i(3, 21, 35, 18), func(x: int, y: int, k: Color): return (HOUT[1] if posmod(x / 4 + (y - 21) / 3, 2) else HOUT[3]) if k in HOUT and k != HOUT[4] and k != HOUT[5] else k)
	t.bk(3, 19.6, 37, 23.4, HOUT, {"toon": 1, "rond": 1.6})
	t.vh([[22, 19.4], [34, 19.4], [35, 28], [28.6, 33.4], [23, 27]], WIT, {"toon": 0})
	t.verf(Rect2i(21, 19, 16, 16), func(x: int, y: int, k: Color): return (Palet.ROOD[2] if x % 4 < 2 and y % 4 < 2 else Palet.ROOD[0]) if k in WIT and (x % 4 < 2 or y % 4 < 2) else k)
	return Art.Plaat.new(t.klaar(), -20, -37)

## Een lage houten kist met vier kroppen sla: gekrulde bladeren met een licht hart.
static func kist_sla(_p := {}) -> Art.Plaat:
	var t := Penseel.new(40, 36)
	for q in [[12.0, 9.4, 1], [27.6, 9.0, 0], [8.8, 16.2, 0], [20.0, 14.6, 1], [31.2, 16.0, 1]]:
		for w in [[-5.6, 1.4, 4.2], [5.6, 1.4, 4.2], [-3.6, -3.4, 4.2], [3.6, -3.4, 4.2], [0, -5.0, 3.8], [0, 3.0, 5.2]]: t.ov(q[0] + w[0], q[1] + w[1], w[2], w[2] * 0.9, SLA, {"toon": 2 + q[2] % 2, "bol": true, "lijn": w[2] > 4.0})
		for w in [[-3.4, 1.4, 3.2], [3.4, 1.4, 3.2], [0, -1.8, 3.6]]: t.ov(q[0] + w[0], q[1] + w[1], w[2], w[2] * 0.9, SLA, {"toon": 1, "bol": true})
		t.ov(q[0], q[1] + 0.6, 2.4, 2.4, SLA, {"toon": 0})
	t.bk(2, 19, 38, 34, HOUT, {"toon": 2, "rond": 1})
	for y in [24, 29]: t.st([[2.6, y], [37.4, y]], 1.0, [HOUT[4]], {"lijn": false, "op": true})
	for y in [20.6, 25.6, 30.6]: t.st([[3, y], [37, y]], 1.0, [HOUT[1]], {"lijn": false, "op": true})
	for x in [2.0, 34.0]: t.bk(x, 18, x + 4, 34.6, HOUT, {"toon": 3})
	for x in [4, 36]: for y in [22, 27, 31]: t.stip([[x - (1 if x > 9 else 0), y]], HOUT[6])
	return Art.Plaat.new(t.klaar(), -20, -33)

## Drie grote papieren molentjes in een emmer. Vier beeldjes zijn een kwart slag.
static func molentjes(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(40, 44)
	var wie := [[9.6, 15.6, 8.6, Palet.ROOD, 0.0], [30.4, 15.6, 8.6, Palet.BLAUW, 0.5], [20.0, 9.8, 8.8, Palet.GEEL, 0.8]]
	for q in wie: t.st([[q[0], q[1]], [20 + (q[0] - 20) * 0.3, 34]], 1.8, HOUT, {"toon": 2})
	t.vh([[11.6, 30], [28.4, 30], [26.4, 42], [13.6, 42]], Palet.MINT, {"toon": 2})
	t.bk(12.2, 34, 27.8, 36.2, [WIT[0]], {"lijn": false, "op": true})
	t.ov(20, 30.4, 8.6, 2.0, Palet.MINT, {"toon": 4})
	for q in wie: t.st([[20 + (q[0] - 20) * 0.5, 27], [20 + (q[0] - 20) * 0.34, 31]], 1.8, HOUT, {"toon": 2, "lijn": false})
	for q in wie:
		var m := Vector2(q[0], q[1])
		for i in 4:
			var h: float = i * PI / 2.0 + k * PI / 8.0 * (1.0 if q[4] > 0.4 else -1.0) + q[4]
			var a: Vector2 = m + Vector2(cos(h), sin(h)) * q[2]
			var b: Vector2 = m + Vector2(cos(h + 0.85), sin(h + 0.85)) * q[2] * 0.92
			t.vh([[m.x, m.y], [a.x, a.y], [b.x, b.y]], WIT if i % 2 else q[3], {"toon": 0 if i % 2 else 2})
		t.ov(m.x, m.y, 1.7, 1.7, Palet.LILA, {"toon": 3})
	return Art.Plaat.new(t.klaar(), -20, -41)

## Een plat karretje op vier wielen met een touw eraan, en daarop zijn sneeuw: in een tent, een kast of een kist. In het klein hetzelfde als bij Vries thuis.
static func sneeuwkar(p := {}) -> Array:
	var v: Array = []
	for q in [[-4, 5], [3, 5], [-4, -6], [3, -6]]:
		for x in range(-1, 2): for y in range(0, 3): if absi(x) + absi(y - 1) < 2: v.append({"x": q[0] + x, "y": y, "z": q[1], "k": Palet.GEEL[2] if x == 0 and y == 1 else Palet.LILA[4]})
	Vorm.bx(v, -6, 2, -5, 12, 2, 10, HOUT[2])
	Vorm.verf(v, -6, 5, 3, 3, -5, 4, HOUT[1])
	for z in [-3, 0, 3]: Vorm.verf(v, -6, 5, 3, 3, z, z, HOUT[3])
	for i in 4: Vorm.bx(v, 6 + i / 2, 2 - i / 2, 1 + i, 1, 1, 1, Palet.ZAND[1])
	match p.get("soort", "tent"):
		"tent":
			for y in 10:
				var r := 4.6 if y < 4 else 5.4 - (y - 4) * 0.95
				for x in range(-6, 7):
					for z in range(-6, 7):
						var d := Vector2(x, z).length()
						if d > r or (y < 9 and d < r - 1.6 and y != 0): continue
						var a := posmod(int(floor(rad_to_deg(Vector2(x, z).angle()) / 30.0)), 2)
						var c: Color = Palet.ROOD[2] if a else WIT[0]
						if y >= 6: c = S[0]
						elif y == 4 and a == 0: c = S[0]
						v.append({"x": x, "y": 4 + y, "z": z, "k": c})
			for q in [[4, 0], [4, 1], [4, -1]]: Vorm.verf(v, q[0], q[0], 4, 6, q[1], q[1], Palet.ROOD[4])
			Vorm.bx(v, 0, 14, 0, 1, 2, 1, HOUT[4])
			Vorm.bx(v, 0, 15, -2, 1, 1, 2, Palet.GEEL[2])
			for q in [[5, 2], [2, 5], [-2, 5], [5, -2]]: Vorm.bx(v, q[0], 6, q[1], 1, 2, 1, Palet.WATER[0])
		"kast":
			Vorm.bx(v, -3, 4, -4, 1, 11, 8, HOUT[4])
			for y in [4, 8]: Vorm.bx(v, -3, y, -4, 5, 1, 8, HOUT[2])
			for z in [-4, 3]: Vorm.bx(v, -3, 4, z, 5, 11, 1, HOUT[3])
			Vorm.bx(v, -2, 9, -3, 4, 3, 6, S[0])
			Vorm.bx(v, -2, 5, -3, 4, 2, 6, S[1])
			Vorm.bx(v, 1, 7, -2, 1, 1, 1, Palet.WATER[1])
			Vorm.bx(v, 1, 7, 1, 1, 1, 1, Palet.WATER[1])
			Vorm.bx(v, -4, 14, -5, 7, 1, 10, HOUT[2])
			Vorm.ell(v, -1, 15, 0, 3.4, 2.2, 4.6, S[0], {"ymin": 15})
			for q in [-5, 4]:
				Vorm.bx(v, 2, 4, q, 4, 10, 1, Palet.BLAUW[2])
				Vorm.verf(v, 5, 5, 4, 13, q, q, Palet.BLAUW[1])
				Vorm.bx(v, 4, 9, q + 1, 1, 1, 1, Palet.GEEL[2])
		_:
			Vorm.bx(v, -5, 4, -3, 10, 5, 7, Palet.BLAUW[3])
			Vorm.verf(v, -5, 4, 6, 6, -3, 3, Palet.BLAUW[4])
			for x in [-3, 2]: Vorm.verf(v, x, x, 4, 8, -3, 3, HOUT[2])
			for q in [[-5, 3], [4, 3], [4, -3]]: Vorm.verf(v, q[0], q[0], 4, 4, q[1], q[1], Palet.GEEL[3])
			for x in range(-5, 5):
				for y in 6: Vorm.bx(v, x, 9 + y, -4 - y / 4, 1, 1, 1, HOUT[1] if x in [-3, 2] else Palet.BLAUW[2])
				Vorm.bx(v, x, 15, -5, 1, 1, 2, S[0])
				for z in range(-3, 4): for y in roundi(1.0 + 2.6 * sqrt(maxf(0.0, 1.0 - pow(x / 5.6, 2) - pow(z / 4.4, 2)))): Vorm.bx(v, x, 9 + y, z, 1, 1, 1, S[0])
			for q in [[-4, 4], [0, 4], [3, 4]]: Vorm.bx(v, q[0], 7, q[1], 1, 2, 1, S[0])
			for q in [-2, 1]: Vorm.bx(v, 5, 7, q, 1, 2, 1, S[0])
	return v

## Een net vol flessen, met een kurk erop en een briefje erin. Drie dobbers aan de rand.
static func net_flessen(_p := {}) -> Art.Plaat:
	var t := Penseel.new(40, 40)
	var glas := [[Color("#DDF3E4"), Color("#A9DCC0"), Color("#7FC3A4"), Color("#5B9F87")], [Color("#E0F1FA"), Color("#ABD5EC"), Color("#7FB5DA"), Color("#5A8FB8")], [Color("#FFF0CC"), Color("#F3CF8C"), Color("#DBA763"), Color("#B07F4C")]]
	for q in [[10.0, 20.0, -24.0, 0], [30.0, 21.0, 26.0, 1], [20.0, 14.0, 2.0, 2], [14.0, 27.0, -52.0, 1], [26.6, 27.6, 48.0, 0]]:
		var r := deg_to_rad(q[2])
		var om := func(p: Array) -> Array: return p.map(func(w): return [q[0] + Vector2(w[0], w[1]).rotated(r).x, q[1] + Vector2(w[0], w[1]).rotated(r).y])
		t.vh(om.call([[-4.4, 9], [-4.4, -2], [-1.8, -5.6], [-1.8, -9.4], [1.8, -9.4], [1.8, -5.6], [4.4, -2], [4.4, 9]]), glas[q[3]], {"toon": 1})
		t.vh(om.call([[-2.2, 6.6], [-2.2, -0.6], [2.4, -0.6], [2.4, 6.6]]), WIT, {"toon": 0, "lijn": false, "op": true})
		t.st(om.call([[-1.2, 1.4], [1.4, 1.4]]), 0.9, [Palet.LILA[3]], {"lijn": false, "op": true})
		t.st(om.call([[-1.2, 3.6], [0.8, 3.6]]), 0.9, [Palet.LILA[3]], {"lijn": false, "op": true})
		t.vh(om.call([[-1.6, -9], [-1.8, -12], [1.8, -12], [1.6, -9]]), HOUT, {"toon": 2})
	# het net: een zak van touw met ruiten, waar je de flessen doorheen ziet
	const TOUW := [Color("#FBE9C4"), Color("#E5C994"), Color("#C4A271"), Color("#94744F")]
	var zak := PackedVector2Array([Vector2(3, 18), Vector2(20, 21), Vector2(37, 18), Vector2(36, 30), Vector2(30, 37.6), Vector2(10, 37.6), Vector2(4, 30)])
	for y in range(17, 39):
		for x in range(2, 39):
			if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), zak): continue
			var bol := roundi(3.0 * sin(PI * (y - 18) / 20.0) * (1.0 if x > 20 else -1.0) * absf(x - 20) / 17.0)
			if posmod(x - bol + y, 6) == 0 or posmod(x - bol - y, 6) == 0: t.stip([[x, y]], TOUW[1 if posmod(x + y, 6) == 0 else 2])
			elif t._haal(x, y) == null: t.stip([[x, y]], Color("#5B7F98"))
	t.slinger([[2.6, 18], [11, 20.8], [20, 21.8], [29, 20.8], [37.4, 18]], 2.2, TOUW, {"toon": 1})
	for q in [[4.0, 18.6], [20.0, 22.0], [36.0, 18.6]]: t.ov(q[0], q[1], 2.7, 2.5, Palet.ROOD, {"toon": 1, "bol": true})
	return Art.Plaat.new(t.klaar(), -20, -37)
