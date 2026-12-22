# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Modellen die op meer dan een plek bij komen (aflevering 2): de paal van de lijn, het ronde hoopje, plaatjes op elkaar.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const KOPER := [Color("#FFE0B4"), Color("#F8BC86"), Color("#E89A66"), Color("#C77A55"), Color("#9A5B4E")]
const LIJN := Color("#8A7A86")

## Blad dat meekleurt met de herfst zet je in REGELS.alle.bomen; hier de regels die voor alle plekken gelden.
const BOMEN := ["paal", "paalvorm"]

static func tabel() -> Dictionary:
	return {"paal": paal, "paalvorm": paalvorm, "hoopje": hoopje, "niets": niets, "vlagsnoer": vlagsnoer}

static func niets(_p := {}) -> Art.Plaat:
	return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Plaatjes over elkaar: [[Plaat, dx, dy], ...] wordt een Plaat met hetzelfde voetpunt.
static func samen(lijst: Array) -> Art.Plaat:
	var r := Rect2i()
	for i in lijst.size():
		var p: Art.Plaat = lijst[i][0]
		var q := Rect2i(p.dx + lijst[i][1], p.dy + lijst[i][2], p.img.get_width(), p.img.get_height())
		r = q if i == 0 else r.merge(q)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for l in lijst:
		var p: Art.Plaat = l[0]
		img.blend_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(p.dx + l[1], p.dy + l[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Een draad van (x0, y0) naar (x1, y1) px met een bocht van `zak` px; om de zoveel pixels een lichter puntje, dan glimt hij.
static func draad(x0: int, y0: int, x1: int, y1: int, zak := 6.0, k := LIJN) -> Art.Plaat:
	var a := Vector2i(mini(x0, x1), mini(y0, y1) - 2)
	var img := Image.create_empty(absi(x1 - x0) + 1, absi(y1 - y0) + ceili(zak) + 5, false, Image.FORMAT_RGBA8)
	var n := absi(x1 - x0) * 2
	for i in n + 1:
		var t := float(i) / n
		var q := Vector2i(roundi(lerpf(x0, x1, t)), roundi(lerpf(y0, y1, t) + sin(PI * t) * zak)) - a
		if q.y >= 0 and q.y < img.get_height(): img.set_pixelv(q, k if q.x % 9 else k.lightened(0.35))
	return Art.Plaat.new(img, a.x, a.y)

## Een paal van de lijn: anderhalf dier hoog, met een dwarsbalkje, een koperen hoorntje en resten klimop.
## links, rechts: [dx, dy] waar de draad heen gaat, in px vanaf de top van de paal; weg = geen draad. blad: er ligt een blad met een woord onder.
static func paal(p := {}) -> Art.Plaat:
	var lijst: Array = []
	for kant in ["links", "rechts"]:
		if not p.has(kant): continue
		var van := Vector2i(-8 if kant == "links" else 8, -62)
		lijst.append([draad(van.x, van.y, van.x + int(p[kant][0]), van.y + int(p[kant][1]), p.get("zak", 7.0)), 0, 0])
	lijst.append([Art.bak(paalvorm(p)), 0, 0])
	lijst.append([_hoorntje(), 2, -36])
	if p.get("blad", false): lijst.append([blad(), 10, 4])
	return samen(lijst)

## Een paal van de lijn. Hij blijft staan (atlas dal, elk jaargetijde); het blad met een woord ligt er alleen in aflevering 2 (afl2).
static func zet_paal(e, naam: String, p: Dictionary, x: float, z: float, met_blad := true) -> void:
	if met_blad:
		e.ding("paal", [[naam + "_blad", "paal", p.merged({"blad": true})]], x, z, {"schaduw": ["paalvorm"]})
		e.dingen.pop_back()
	e.ding("paal", [[naam, "paal", p]], x, z, {"atlas": "dal", "schaduw": ["paalvorm"]})

static func paalvorm(_p := {}) -> Array:
	var v: Array = []
	var h := 31
	for q in [[-1, 0], [1, 1], [0, -1], [1, 0]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, Palet.STEEN[2])
	for y in range(0, h):
		for x in (range(0, 2) if y < 9 else [0]):
			for z in (range(0, 2) if y < 9 else [0]): v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[3] if (y * 3 + x + z) % 8 else Palet.HOUT[4]})
	Vorm.bx(v, 0, h, 0, 1, 1, 1, Palet.HOUT[1])
	# het dwarsbalkje loopt van links naar rechts in beeld; op elk eind een wit potje
	for i in range(-2, 3): Vorm.bx(v, i, h - 3, -i, 1, 1, 1, Palet.HOUT[2])
	for q in [[-2, 2], [2, -2]]:
		Vorm.bx(v, q[0], h - 2, q[1], 1, 2, 1, WIT[0])
		Vorm.bx(v, q[0], h, q[1], 1, 1, 1, Palet.MINT[2])
	# klimop: een sliert die omhoog kruipt, onderaan een pol
	for i in 24:
		var y := 1 + i * 20 / 24
		var a := i * 0.95
		var r := 1.7 if y < 9 else 1.0
		var x := roundi(0.3 + cos(a) * r)
		var z := roundi(0.3 + sin(a) * r)
		if i < 15 or i % 3: Vorm.bx(v, x, y, z, 1, 1 + int(i % 3 == 0), 1, Palet.LOOF[1 + Ruis.heel(i, 3, 5) % 4])
	for i in 7: Vorm.bx(v, Ruis.heel(i, 1, 9) % 6 - 2, 0, Ruis.heel(i, 2, 9) % 5 - 1, 1, 1 + i % 2, 1, Palet.LOOF[1 + i % 4])
	return v

## Een koperen hoorntje op een plankje, de mond schuin naar ons toe.
static func _hoorntje() -> Art.Plaat:
	var kl := {"a": KOPER[0], "b": KOPER[1], "c": KOPER[2], "d": KOPER[3], "e": KOPER[4], "x": Color("#6E4A4C")}
	return Teken.vel([
		"......eee..",
		"....eebbbe.",
		"..eebaxxxbe",
		".ecbbxxxxbe",
		"eccbbxxxxae",
		"edcbbxxxxae",
		".edcbbxxabe",
		"..eddcbbbe.",
		"....eeeee.."], kl, -4, -4)

## Een groot blad met een woord erop: drie streepjes.
static func blad() -> Art.Plaat:
	var kl := {"a": Palet.HERFST[0], "b": Palet.HERFST[1], "c": Palet.HERFST[2], "d": Palet.HERFST[4], "s": Palet.HERFST[5]}
	return Teken.vel([
		"...dd..dddd....",
		"..dabddbbbbd...",
		".dabbbbbbbbcd..",
		"dabssssbssbbcd.",
		"dbbbbbbbbbbbbcd",
		".dbbssssssbbccd",
		"..dbbbbbbbcccd.",
		"...ddcbbccddd.s",
		".....ddddd..ss."], kl, -7, -5)

## Een rond hoopje verse aarde met een donker gat erin, zo groot als Komma. beeld 0 ligt stil, 1 tot 3 een wolkje aarde dat opveert, 4 twee oogjes in het gat.
static func hoopje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var bol := 0.6 if k == 1 else 0.0
	for x in range(-6, 7):
		for z in range(-6, 7):
			var d := Vector2(x, z).length() / 5.4
			if d > 1.0 + (Ruis.punt(x, z, 4) - 0.5) * 0.22: continue
			var hoog := (1.0 - d * d) * 6.6 + (Ruis.punt(x, z, 6) - 0.5) * 1.3 + bol
			var g := Vector2(x - 0.6, z - 0.6).length()
			var h := maxi(1, roundi(hoog))
			if g < 2.6: h = maxi(1, h - 2)
			for y in range(maxi(0, h - 3), h):
				var c: Color = Palet.AARDE[1 + Ruis.heel(x >> 1, (z >> 1) * 5 + y, 3) % 3]
				if g < 2.6: c = Color("#59413F")
				elif g < 3.6 and y == h - 1: c = Palet.AARDE[0]
				v.append({"x": x, "y": y, "z": z, "k": c})
	for q in [[-7, 2], [5, 5], [3, -7], [-3, 6]]: Vorm.bx(v, q[0], 0, q[1], 1, 1, 1, Palet.AARDE[2])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if k in [1, 2, 3]:
		var wolk: Array = [["..bcb..", ".babab.", "bcaaacb", ".bcccb."], ["...bb....", ".bbaabb..", "baaaaaab.", "bcaaaacab", ".bcbbccb.", "..c...c..", ".c......c"], ["b...bb..b", "..b....b.", "b..bab..b", ".c.....c.", "...c.c...", "c.......c"]][k - 1]
		lijst.append([Teken.vel(wolk, {"a": Palet.AARDE[0], "b": Palet.AARDE[1], "c": Palet.AARDE[3]}, -4, -6), 1, [-10, -15, -20][k - 1]])
	if k == 4: lijst.append([Teken.vel(["w..w", "k..k"], {"w": WIT[0], "k": OOG}, -2, 0), 1, -8])
	return samen(lijst)

## De vlaggetjes van het feest, verwaaid: een snoer dat ergens in is blijven hangen. punten: [[x, y], ...] in px vanaf het voetpunt; zak: hoe diep het hangt.
static func vlagsnoer(p := {}) -> Art.Plaat:
	var punten: Array = p.punten
	var r := Rect2i(punten[0][0], punten[0][1], 1, 1)
	for q in punten: r = r.expand(Vector2i(q[0], q[1]))
	r = r.grow(16)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	var kl := [Palet.ROZE[2], Palet.GEEL[2], Palet.MINT[2], Palet.BLAUW[2]]
	var baan: Array[Vector2] = []
	for i in punten.size() - 1:
		var a := Vector2(punten[i][0], punten[i][1])
		var b := Vector2(punten[i + 1][0], punten[i + 1][1])
		var n := ceili(a.distance_to(b))
		for t in n: baan.append(a.lerp(b, float(t) / n) + Vector2(0, sin(PI * t / n) * float(p.get("zak", 6.0))) - Vector2(r.position))
	for i in baan.size():
		if i % 11 != 5: continue
		var m := baan[i].round()
		var scheef := (Ruis.punt(i, 2, 8) - 0.5) * 0.9
		for y in 7:
			for x in range(-3 + y / 2, 4 - y / 2):
				var q := Vector2i(m) + Vector2i(x + roundi(y * scheef), y + 1)
				if q.x >= 0 and q.y >= 0 and q.x < r.size.x and q.y < r.size.y: img.set_pixelv(q, (kl[i / 11 % 4] as Color).darkened(0.18 if x == 3 - y / 2 or y == 6 else 0.0))
	for q in baan: img.set_pixelv(Vector2i(q.round()), Palet.HOUT[4])
	return Art.Plaat.new(img, r.position.x, r.position.y)
