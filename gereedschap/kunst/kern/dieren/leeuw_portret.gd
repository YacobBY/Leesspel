# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Leo de leeuw van dichtbij; hoort bij leeuw.gd.

const DOEK := Color("#FFFBF2")
const NEUSJE := Color("#8A5247")

func maten() -> Dictionary:
	return {"oog": [11.0, 53.5, 4.6, 5.4], "mond": [69.5, 7.5], "hoed": [38.0, 20.0], "hals": [82.0, 21.0], "wang": [17.0, 62.5], "lip": 65.0, "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 118, 33, 40, C["b"], {"e": 2.5})
	# het schort
	d.hoeken([[30, 84], [58, 84], [62, 97], [26, 97]], C["s"], {"op": true})
	d.hoeken([[30, 86], [58, 86], [58, 89], [30, 89]], C["s3"], {"op": true})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 13, 76], [44 + s * 17, 76], [44 + s * 14, 90], [44 + s * 10, 90]], C["s2"], {"op": true})

## Een slakkenhuisje in een krul.
func _krul(x: float, y: float, kant: float, k: Color) -> void:
	for q in [[-3, 0], [-3, -1], [-2, -2], [-1, -3], [0, -3], [1, -2], [2, -1], [2, 0], [1, 1], [0, 1], [-1, 0]]: d.px(floori(x + q[0] * kant), floori(y + q[1] + d.dy), k)

## Een krulspeld: midden, halve lengte, halve dikte, hoek in graden.
func speld(x: float, y: float, lang: float, dik: float, hoek: float, soort: String) -> void:
	var a := deg_to_rad(hoek)
	var l := Vector2(cos(a), sin(a))
	var w := Vector2(-l.y, l.x)
	var vak := func(van: float, tot: float, br: float) -> Array:
		var uit := []
		for q in [[van, -br], [tot, -br], [tot, br], [van, br]]:
			var r: Vector2 = Vector2(x, y) + l * q[0] + w * q[1]
			uit.append([r.x, r.y])
		return uit
	d.hoeken(vak.call(-lang, lang, dik), C[soort], {"rond": 4.0, "rand": 0.35, "val": 2})
	for k: float in [-1.0, 1.0]:
		d.hoeken(vak.call(k * lang * 0.72 - 1.2, k * lang * 0.72 + 1.2, dik), (C[soort] as Color).lightened(0.45), {"op": true})
	for i in 3:
		for j in 2:
			var r := Vector2(x, y) + l * ((i - 1) * lang * 0.40) + w * ((j - 0.5) * dik * 0.9)
			d.px(floori(r.x), floori(r.y + d.dy), C[soort + "2"])
			d.px(floori(r.x) + 1, floori(r.y + d.dy), C[soort + "2"])

func kop(m: Dictionary) -> void:
	var f: float = {"schrik": 1.07, "sip": 0.96, "lacht": 1.03}.get(gevoel, 1.0)
	var zak: float = 2.0 if gevoel == "sip" else 0.0
	d.bol(44, 46 + zak, 31 * f, 31 * f, C["m2"], {"e": 2.1})
	for krans in [[31.0, 29.5, 9.5, 13, 0.0, "m"], [23.5, 22.0, 8.0, 11, 0.5, "m3"]]:
		for q in krans[3]:
			var i: int = q
			var a: float = TAU * (i + krans[4]) / krans[3]
			d.bol(44 + sin(a) * krans[0] * f, 47 + zak - cos(a) * krans[1] * f, krans[2], krans[2], C[krans[5]], {"rand": 0.5})
	# een paar krullen draaien echt
	for q in [[13, 71, 1], [28, 78, 1], [75, 71, -1], [60, 78, -1], [8, 57, 1], [80, 57, -1]]:
		_krul(44 + (q[0] - 44) * f, q[1] + zak, q[2], (C["m"] as Color).darkened(0.24))
	speld(44, 15 + zak - (f - 1.0) * 30, 12, 6.0, 0, "r")
	for s: float in [-1.0, 1.0]: speld(44 + s * 33 * f, 38 + zak, 9.5, 5.5, s * 72, "g")
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [21, 28], "hang": [26, 38], "plat": [25, 34]}.get(st, [22, 30])
		d.bol(44 + s * q[0], q[1], 8, 8, C["b"], {"rand": 0.4, "val": 1})
		d.bol(44 + s * q[0], q[1] + 1, 4.6, 4.6, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 55, 22.5, 20, C["b"], {"e": 2.4, "val": 3})
	_ogen(m)
	d.hoeken([[40, 46], [48, 46], [50, 60], [44, 64], [38, 60]], C["b"], {"op": true, "glad": 1})
	_snuit(44, 68, 12.5, 8.5, C["l"])
	for s: float in [-1.0, 1.0]:
		for q in [[6, 66], [9, 68], [6, 70]]: d.px(floori(43.5 + s * q[0]), int(q[1] + d.dy), C["d"])
	d.hoeken([[38, 59.5], [50, 59.5], [47, 64], [44, 66], [41, 64]], NEUSJE, {"glad": 1, "plat": 0.4})
	d.lijn(41, 60, 45, 60, NEUSJE.lightened(0.38))
	_mond(m)
	# hoektandjes in een open bek
	if open_ > 4.0 and not gevoel in ["schrik", "sip", "denkt"]:
		var ty := {"lacht": -1.0, "blij": 0.0, "boos": 2.0}.get(gevoel, 1.0) as float
		for s: float in [-1.0, 1.0]:
			for q in [[4, 0], [3, 0], [4, 1]]:
				if d.kl[int(m["mond"][0] + d.dy + ty + q[1]) * 88 + floori(43.5 + s * q[0])] == Art.rgb(MOND_D): d.px(floori(43.5 + s * q[0]), int(m["mond"][0] + d.dy + ty + q[1]), WIT)
	# wenkbrauwen die altijd net iets te mooi staan
	if gevoel in ["neutraal", "blij", "lacht"]:
		for s: float in [-1.0, 1.0]: d.boog(44 + s * 11, 45.5 - (1.0 if s > 0 else 0.0), 5.0, 1.8, C["m2"], 2)
	# een lokje over zijn voorhoofd, precies goed gelegd
	d.bol(41, 34, 8, 5, C["m3"], {"hoek": 14.0, "rand": 0.35})
	d.bol(45, 39, 5, 5, C["m3"], {"rand": 0.35, "val": 1})
	for q in [[-2, 0], [-2, 1], [-1, 2], [0, 2], [1, 1], [1, 0], [0, -1]]: d.px(45 + q[0], floori(39 + q[1] + d.dy), (C["m"] as Color).darkened(0.1))

## De theedoek over zijn schouder.
func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	d.hoeken([[62, 80], [76, 82], [79, 97], [61, 97]], DOEK, {"rand": 0.4, "rond": 4.0, "val": 1})
	d.hoeken([[61, 88], [78, 89], [78, 91], [61, 90]], C["r"], {"op": true})
