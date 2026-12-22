# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Schildje van voren: een brede oude kop met een rond brilletje en witte wenkbrauwen, een rimpelnek, en het schild als een heuvel achter hem.
## Hij heeft geen oren; de wenkbrauwen en de nek doen het werk. Schrikt hij, dan zakt zijn kop in het schild.

const LENS := Color("#DCEAC8")
const WENK := Color("#FBF7F0")

func maten() -> Dictionary:
	return {"oog": [12.0, 51.0, 4.8, 5.3], "mond": [68.0, 8.0], "hoed": [34.0, 18.0], "hals": [85.5, 15.0], "wang": [20.5, 63.5], "trek": ["blos"]}

## De harten van de vakken op het schild; een pixel hoort bij het dichtstbijzijnde.
const VAKKEN := [[44, 48], [21, 56], [67, 56], [12, 76], [76, 76], [30, 76], [58, 76], [3, 94], [85, 94]]

func lijf() -> void:
	d.bol(44, 98, 42.5, 50, C["s"], {"e": 2.15})
	_vakken()
	# de rand om de opening, met de schouders erin
	d.bol(44, 113, 43.5, 26, C["r"], {"e": 2.3, "rand": 0.4, "val": 1})
	for s: float in [-1.0, 1.0]:
		for q in [[14, 87, 13, 91], [27, 90, 24, 95], [37, 95, 35, 97]]: d.lijn(44 + s * q[0] - 0.5, q[1], 44 + s * q[2] - 0.5, q[3], C["r1"])
	d.bol(44, 118, 32, 25, C["b"], {"e": 2.3, "rand": 0.5})
	# de rimpelnek
	d.hoeken([[34, 60], [54, 60], [55, 80], [60, 97], [28, 97], [33, 80]], C["b"], {"glad": 2, "rond": 6.0, "rand": 0.4})
	for i in 4: d.boog(44, 80.5 + i * 4.6, 9.5 + i * 0.9, -2.2, C["d"])

func _vakken() -> void:
	var wie := PackedInt32Array()
	wie.resize(Doek.B * Doek.H)
	for y in Doek.H:
		for x in Doek.B:
			if d.leeg(x, y): continue
			var i := y * Doek.B + x
			var af := 999.0
			for n in VAKKEN.size():
				var a := Vector2(x + 0.5 - VAKKEN[n][0], y + 0.5 - VAKKEN[n][1]).length()
				if a < af: af = a; wie[i] = n + 1
			d.kl[i] = Art.rgb(C["s2"] if af < 3.2 else (C["s1"] if af < 6.6 else C["s"]))
	for y in Doek.H - 1:
		for x in Doek.B - 1:
			var i := y * Doek.B + x
			if wie[i] > 0 and (wie[i + 1] > 0 and wie[i + 1] != wie[i] or wie[i + Doek.B] > 0 and wie[i + Doek.B] != wie[i]): d.kl[i] = Art.rgb(C["s3"])

func kop(m: Dictionary) -> void:
	if gevoel == "schrik": d.dy += 8.0
	var oog: Array = m["oog"]
	# een ronde kop met zachte wangen
	d.bol(44, 60.5, 25.0, 15.0, C["b"], {"e": 2.05, "val": 4})
	d.bol(44, 49, 22.5, 21, C["b"], {"e": 2.1})
	d.bol(44, 61, 24.0, 13.5, C["b"], {"e": 2.05, "op": true, "plat": 0.6})
	# rimpels: op zijn voorhoofd en naast zijn mond
	d.boog(44, 33.5, 7, 1.6, C["d"])
	d.boog(44, 37.0, 4.5, 1.2, C["d"])
	for s: float in [-1.0, 1.0]: d.lijn(43.5 + s * 18.5, 68, 43.5 + s * 16.5, 71, C["d"])
	for s: float in [-1.0, 1.0]: d.stip(44 + s * oog[0], oog[1] + 1.0, 7.6, 7.6, LENS if not (dicht or gevoel == "lacht") else LENS.lerp(C["b"], 0.75))
	_ogen(m)
	# de snuit: rond, met een stompe snavel
	if open_ > 2.0: d.bol(44, 69.5 + open_ * 0.45, 9.5, 6.0, C["l"], {"e": 2.0, "plat": 0.1})
	d.bol(44, 65.5, 14.5, 9.0, C["l"], {"e": 2.0, "plat": 0.05})
	d.bol(44, 60.0, 5.5, 4.0, C["l"], {"e": 2.0, "toon": Doek.GEWOON})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 2.5, 60.5, 1.0, 1.1, (C["d"] as Color).darkened(0.35))
	_mond(m)

## Nadenken: een pootje met drie nagels tegen de kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[54, 82], [65, 80], [73, 97], [57, 97]], C["b"], {"rand": 0.5, "rond": 3.0, "glad": 1})
	d.bol(57.5, 78.5, 7.0, 6.0, C["b"], {"e": 2.0, "rand": 0.6, "val": 1})
	for i in 3: d.bol(53.5 + i * 3.6, 74.5 - (0.8 if i == 1 else 0.0), 1.5, 1.7, C["t"], {"rand": 0.3})

## Witte borstels boven de bril.
func voor(m: Dictionary) -> void:
	var st: Array = {"sip": [1.0, -20.0], "schrik": [-3.0, -8.0], "boos": [1.0, 24.0], "denkt": [0.0, 0.0], "lacht": [-2.0, -4.0], "blij": [-1.5, -6.0]}.get(gevoel, [0.0, -2.0])
	for s: float in [-1.0, 1.0]:
		var y: float = m["oog"][1] - 9.5 + st[0]
		if gevoel == "denkt": y += -3.0 if s > 0 else 1.5
		d.bol(44 + s * (m["oog"][0] + 0.5), y, 7.0, 2.7, WENK, {"hoek": s * -float(st[1]), "rand": 0.5, "e": 2.0})
		d.bol(44 + s * (m["oog"][0] + 5.5), y + 0.2 - signf(st[1]) * 0.8, 2.6, 2.2, WENK, {"rand": 0.3})

func _wenkbrauwen(_q: Array) -> void: pass
