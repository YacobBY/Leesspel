# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## DE BONTMUTS (muts met oorflappen): de warme muts van iedereen in dit dal. Een ronde kap zonder punt en zonder bol, vooraan een omgeslagen klep van bont, aan
## twee kanten een oorflap die langs de wang hangt, en aan elke flap een koordje met een kwastje. De kap heeft de kleur van wie hem draagt; het bont is overal
## hetzelfde warme bruin met een donker randje, nooit wit of creme.
##   delen(o)         de bollen waar hij uit bestaat, voor dieren van gladde vormen
##   op(d, o)         zet ze op een dier van kern/dier_rond.gd, in het stelsel d._T (y omhoog, x naar de neus, 0 = vlak boven de ogen)
##   portret(d, o)    van voren op een portret (kern/portret_doek.gd)
##   klein(t, ...)    heel klein met het penseel
##   voxels(v, o)     in voxels, voor een model op een plek
const Palet := preload("res://kern/palet.gd")
const V := preload("res://kern/vorm.gd")
const BONT := Palet.GEEL[4]
const BONT_L := Palet.GEEL[3]
const BONT_D := Palet.HOUT[5]

## o: kl = de kap; r = [halve lengte, hoogte, halve breedte] van de kap; flap = [x, hoe ver opzij, lengte, halve breedte]; klep = halve hoogte
## van de klep; koord = lengte van het koordje (0 = geen); wijd = zoveel staan de flappen naar buiten (graden); dik = zoveel keer zo dik zijn ze.
static func delen(o: Dictionary) -> Array:
	var kl: Color = o["kl"]
	var r: Array = o["r"]
	var f: Array = o["flap"]
	var uit: Array = []
	var zet := func(m: Vector3, s: Vector3, k: Color, g: String, h := Vector3.ZERO) -> void: uit.append({"m": m, "r": s, "k": k, "g": g, "h": h})
	zet.call(Vector3(-0.3, 0, 0), Vector3(r[0], r[1], r[2]), kl, "kap")
	# het bont loopt laag om de hele kap heen
	zet.call(Vector3(-0.3, -0.1, 0), Vector3(r[0] + 0.6, 1.2, r[2] + 0.6), BONT, "bont")
	# de klep: plukken bont tegen het voorhoofd, van slaap tot slaap, met een donker randje erachter
	var hoog: float = o.get("klep", 2.0)
	var dik: float = o.get("dik", 1.0)
	for i in 7:
		var a := deg_to_rad(-72.0 + i * 24.0)
		var q := Vector3(cos(a) * (r[0] - 0.1) - 0.3, hoog * 0.62, sin(a) * (r[2] - 0.1))
		var h_ := hoog * (1.0 - absf(i - 3) * 0.05)
		zet.call(q, Vector3(1.5, h_ + 0.6, 1.9), BONT_D, "klep")
		zet.call(q + Vector3(cos(a), 0.0, sin(a)) * 0.6, Vector3(1.5, h_, 1.9), BONT, "klep")
	for s: float in [-1.0, 1.0]:
		var g := "flap%d" % int(s)
		var a := deg_to_rad(float(o.get("wijd", 8.0))) * s
		var b := Basis.from_euler(Vector3(-a, 0, 0))
		var top := Vector3(f[0], 0.6, s * float(f[1]))
		var neer := func(y: float, z := 0.0) -> Vector3: return top + b * Vector3(0, -y, z * s)
		var l: float = f[2]
		var w: float = f[3]
		zet.call(neer.call(l * 0.5), Vector3(w + 0.55, l * 0.5 + 1.1, 0.95 * dik), BONT_D, g, Vector3(-a, 0, 0))
		zet.call(neer.call(l * 0.5, 0.35), Vector3(w, l * 0.5 + 0.55, 1.15 * dik), BONT, g, Vector3(-a, 0, 0))
		var k: float = o.get("koord", 2.2)
		if k > 0.0:
			zet.call(neer.call(l + 0.8 + k * 0.5, 0.2), Vector3(0.5, k * 0.5 + 0.5, 0.5), kl, "koord%d" % int(s), Vector3(-a, 0, 0))
			zet.call(neer.call(l + 1.5 + k, 0.3), Vector3(1.05, 1.35, 1.05), kl, "koord%d" % int(s))
	return uit

## Erbij: ring = een baan in een andere kleur rond de kap; baan = banen van onder naar boven; naam = voorvoegsel van de groepen.
static func op(d, o: Dictionary) -> void:
	var naam := str(o.get("naam", "muts"))
	for q: Dictionary in delen(o): d._bol(q["m"], q["r"], q["k"], naam + q["g"], 0.0, q["h"])
	var r: Array = o["r"]
	d._kleur(Vector3(0, -21.0, 0), Vector3(20, 20.4, 20), BONT_D, naam + "kap")                 # van binnen donker, als hij opwipt
	if o.has("ring"): d._kleur(Vector3(0, float(r[1]) * 0.70, 0), Vector3(20, float(r[1]) * 0.11, 20), o["ring"], naam + "kap")
	if o.has("baan"): for i in 4: d._kleur(Vector3(-0.3, 0, 0), Vector3(20, 20, float(r[2]) * 0.11), o["baan"], naam + "kap", Vector3(0, i * PI / 4.0 + 0.2, 0))

## Van voren. o: kl, ring en baan zoals hierboven; brei = kleur van de breisteken; y = rij van het voorhoofd (de onderkant van de klep komt er net onder); w = halve breedte van de kop daar;
## hoog = hoogte van de kap; lang = lengte van een flap; flap = halve breedte; uit = zoveel hangt een flap buiten w; top = midden van de kap opzij.
static func portret(d, o: Dictionary) -> void:
	var kl: Color = o["kl"]
	var y: float = o["y"]
	var w: float = o["w"]
	var hoog: float = o.get("hoog", 25.0)
	var lang: float = o.get("lang", 27.0)
	var b: float = o.get("flap", 7.0)
	var uit: float = o.get("uit", 1.5)
	d.bol(44, y, w + 0.5, hoog, kl, {"e": 2.25, "ytot": y + 2.0})
	if o.has("ring"): d.bol(44, y, w + 0.5, hoog, o["ring"], {"e": 2.25, "yvan": y - hoog * 0.62, "ytot": y - hoog * 0.44})
	if o.has("baan"):
		for i in 5:                                              # vakken die boven bij elkaar komen
			var u := (i - 2.0) / 2.0
			var x := sin(u * 1.32) * w
			d.hoeken([[44 + x * 0.24 - 0.6, y - hoog], [44 + x * 0.24 + 0.6, y - hoog], [44 + x + 3.0 * cos(u * 1.2) + 0.6, y + 1], [44 + x - 3.0 * cos(u * 1.2) - 0.6, y + 1]], o["baan"], {"op": true})
	if o.has("brei"):                                            # gebreid: rijen kleine v'tjes
		for j in 6:
			for i in 11:
				var x := 44 + (i - 5) * 5 + (2 if j % 2 else 0)
				var yy := y - hoog + 4 + j * 5
				for q in [[-1, 0], [0, 1], [1, 0]]: if absf(x + q[0] - 44) < w * sqrt(maxf(0.0, 1.0 - pow((yy - y) / hoog, 2))) - 2.0: d.px(x + q[0], int(yy + q[1] + d.dy), o["brei"])
	for s: float in [-1.0, 1.0]:
		var x := 44 + s * (w + uit)
		# het koordje komt onder de flap vandaan
		d.lijn(x - 0.5, y + lang - 2, x - 0.5 + s, y + lang + 5, kl.darkened(0.22), 1, false)
		d.lijn(x + 0.5, y + lang - 2, x + 0.5 + s, y + lang + 5, kl, 1, false)
		d.bol(x + s, y + lang + 7.5, 2.9, 3.8, kl, {"e": 2.3, "rand": 0.8})
		d.bol(x, y + lang * 0.48, b + 1.2, lang * 0.55 + 1.2, BONT_D, {"e": 2.6, "val": 1, "hoek": -s * 4.0})
		d.bol(x, y + lang * 0.48, b, lang * 0.55, BONT, {"e": 2.6, "hoek": -s * 4.0})
		for q in [[-3, 0.34], [2, 0.44], [-1, 0.60], [3, 0.70], [-3, 0.80], [1, 0.90]]: d.boog(x + q[0], y + lang * q[1], 1.8, -1.4, BONT.lerp(BONT_D, 0.42))
	# de klep: plukken bont van slaap tot slaap
	var n := 9
	for laag in 2:
		for i in n:
			var u := (i - (n - 1) * 0.5) / ((n - 1) * 0.5)
			var dik := 1.2 if laag == 0 else 0.0
			d.bol(44 + sin(u * 1.30) * w * 1.05, y - 3.6 + u * u * 2.4 + (0.9 if i % 2 else 0.0), w * 0.20 + dik, 6.4 - absf(u) * 0.6 + dik, BONT_D if laag == 0 else BONT, {"e": 2.1, "val": 3 if laag == 0 else 0, "plat": 0.1})
	for q in [[-0.92, -3], [-0.72, 0], [-0.58, -5], [-0.40, -2], [-0.20, -5], [-0.08, 0], [0.14, -3], [0.32, -6], [0.40, 0], [0.60, -4], [0.78, -1], [0.94, -4]]:
		d.boog(44 + sin(q[0] * 1.30) * w * 1.05, y + q[1] - 0.6 + q[0] * q[0] * 2.4, 2.0, -1.5, BONT.lerp(BONT_D, 0.42))

## Heel klein, met het penseel (tas/penseel.gd), op de kop van een bijfiguur: (x, y) = het midden van de rand, b = halve breedte, kap = een rij uit het palet.
static func klein(t, x: float, y: float, b: float, kap: Array) -> void:
	var bont := [Color("#E2AB55"), BONT, Color("#B98347"), Palet.GEEL[5], BONT_D]
	for s: float in [-1.0, 1.0]:
		t.ov(x + s * (b + 0.8), y + b * 1.15 + 1.0, 1.3, 1.5, kap, {"toon": 2})
		t.st([[x + s * b, y], [x + s * (b + 0.6), y + b * 0.85]], maxf(2.6, b * 0.6), bont, {"toon": 1})
	t.vh([[x - b, y], [x - b * 0.92, y - b * 0.6], [x - b * 0.5, y - b * 1.15], [x, y - b * 1.3], [x + b * 0.5, y - b * 1.15], [x + b * 0.92, y - b * 0.6], [x + b, y]], kap, {"toon": 2})
	t.bk(x - b - 1.0, y - b * 0.32, x + b + 1.0, y + b * 0.34, bont, {"toon": 1, "rond": 2})

## In voxels, op een plek. (cx, y0, cz) = het midden van de rand; r = straal van de kap; o: kl, ring, hoog (standaard r), lang = lengte van een flap, kijkt = 0: het
## gezicht wijst naar +x (rechtsonder), 1: naar +z (linksonder); los = de flappen liggen plat opzij (een muts die ergens neerligt).
static func voxels(v: Array, cx: float, y0: float, cz: float, r: float, o: Dictionary) -> void:
	var kl: Color = o["kl"]
	var hoog: float = o.get("hoog", r)
	var lang: float = o.get("lang", r * 1.1)
	var draai: bool = int(o.get("kijkt", 0)) == 1
	var zet := func(a: float, y: float, b: float, sa: float, sy: float, sb: float, k: Color, extra := {}) -> void:
		if draai: V.ell(v, cx + b, y0 + y, cz + a, sb, sy, sa, k, extra)
		else: V.ell(v, cx + a, y0 + y, cz + b, sa, sy, sb, k, extra)
	for s: float in [-1.0, 1.0]:
		if o.get("los", false):
			zet.call(0.0, 0.4, s * (r + lang * 0.5), r * 0.5, 0.9, lang * 0.6, BONT)
			zet.call(0.0, 0.4, s * (r + lang * 1.15 + 0.6), 0.8, 0.8, 0.8, kl)
			continue
		zet.call(0.0, -lang * 0.45, s * (r + 0.3), r * 0.42, lang * 0.55, 0.9, BONT)
		zet.call(0.0, -lang * 1.0, s * (r + 0.3), r * 0.36, 0.7, 0.8, BONT_D)
		zet.call(0.0, -lang * 1.0 - 1.8, s * (r + 0.4), 0.7, 1.0, 0.7, kl)
	var van := v.size()
	zet.call(0.0, 0.0, 0.0, r, hoog, r, kl, {"ymin": floori(y0)})
	if o.has("ring"):
		for i in range(van, v.size()): if absf(float(v[i]["y"]) - y0 - hoog * 0.55) < maxf(0.6, hoog * 0.10): v[i]["k"] = o["ring"]
	zet.call(0.0, 0.0, 0.0, r + 0.7, 1.0, r + 0.7, BONT)
	zet.call(r * 0.55, 0.9, 0.0, r * 0.62, maxf(1.4, hoog * 0.34), r * 0.80, BONT)
