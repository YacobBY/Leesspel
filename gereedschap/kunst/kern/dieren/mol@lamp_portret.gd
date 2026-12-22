# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## "De lamp": Stoer onder een stoffen lampenkap met franje, zijn helm bovenop. Alleen een roze snuit en twee handen steken eronderuit. Praten: de
## kap wipt een beetje. Bij schrik springt hij op en zie je even zijn ogen. Dezelfde kap als `dracht/kap` in de wereld (kleuren: tas/afl6.gd).
const Mol := preload("res://kern/dieren/mol_portret.gd")
const Afl6 := preload("res://tas/afl6.gd")
const K: Array = Afl6.KAP
const R: Array = Afl6.KAP_RAND

func maten() -> Dictionary:
	return {"oog": [11.0, 74.0, 4.0, 4.4], "mond": [90.0, 5.0], "hoed": [30.0, 20.0], "hals": [90.0, 18.0], "wang": [20.0, 80.0], "trek": []}

func lijf() -> void: d.bol(44, 116, 21, 34, C["b"], {"e": 2.3})

func kop(_m: Dictionary) -> void:
	var schrik := gevoel == "schrik"
	d.dy = 0.0
	var op := (8.0 + mond) if schrik else mond * 1.5
	var L := C["l"] as Color
	d.bol(44, 74, 21, 17, C["b"], {"e": 2.4})
	d.bol(44, 79, 17, 11, (C["b"] as Color).lerp(L, 0.62), {"plat": 0.6})
	if schrik:
		for s: float in [-1.0, 1.0]:
			d.stip(44 + s * 12, 75.5, 4.6, 4.8, Color("#2A2438"))
			d.stip(44 + s * 12, 75.5, 3.6, 3.8, Color("#FFFDF6"))
			d.stip(44 + s * 12, 76.0, 1.8, 2.0, Color("#2A2438"))
	if schrik or mond > 0: d.stip(44, 92.5 + mond * 0.4, 2.4 + mond * 0.5, 1.2 + mond * 0.9, MOND_D)
	Mol._molsnuit(d, L, 19.0 if not schrik else 16.0)
	if schrik or mond > 0: d.stip(44, (92.0 if schrik else 94.0) + mond * 0.4, 2.4 + mond * 0.5, 1.2 + mond * 0.9, MOND_D)
	# de kap: van boven smal, van onderen wijd, met plooien en franje
	var y0 := 28.0 - op
	var y1 := 71.5 - op
	var br := func(y: float) -> float: return lerpf(17.0, 36.0, pow((y - y0) / (y1 - y0), 1.25))
	var links: Array = []
	var rechts: Array = []
	for i in 9:
		var y := lerpf(y0, y1, i / 8.0)
		links.push_front([44 - br.call(y), y])
		rechts.append([44 + br.call(y), y])
	for i in 15:                                                        # de franje
		var x := 44 - 34.5 + i * 69.0 / 14.0
		var lang := 6.6 - absf(i - 7.0) * 0.35 + (i % 2)
		d.hoeken([[x - 2.4, y1 - 1], [x + 2.4, y1 - 1], [x + 1.8, y1 + lang], [x - 1.8, y1 + lang]], R[2], {"rand": 0.6, "rond": 1.0, "val": 1})
	d.hoeken(rechts + links, K[1], {"rond": 9.0, "plat": -0.1})
	for i in [-3, -2, -1, 1, 2, 3]:
		var u: float = i / 3.7
		for j in 24:
			var a := lerpf(y0 + 3, y1 - 6, j / 24.0)
			var b := lerpf(y0 + 3, y1 - 6, (j + 1) / 24.0)
			d.lijn(44 + u * br.call(a), a, 44 + u * br.call(b), b, K[2] if i > -2 else K[3])
	d.hoeken([[44 - br.call(y1 - 5), y1 - 5], [44 + br.call(y1 - 5), y1 - 5], [45 + br.call(y1), y1 + 1], [43 - br.call(y1), y1 + 1]], R[1], {"rand": 0.4, "rond": 1.6, "val": 1})
	for i in 7: d.stip(44 + (i - 3) * 10.0, y1 - 2.0, 1.4, 1.2, K[0])
	Mol._helm(d, 28.0 - op, 18.0, 18.0)

func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	Mol._hand(d, 18, 87, -1.0)
	Mol._hand(d, 70, 87, 1.0)

func _poot() -> void: pass
