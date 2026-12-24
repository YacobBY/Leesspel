# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Vries, hoort bij pinguin.gd: een wit hartgezicht, ijsmuts met pompon, en een das die maar doorgaat.
const Vries := preload("res://kern/dieren/pinguin.gd")
const WIT_ := Color("#FDFAF1")

func maten() -> Dictionary:
	return {"oog": [11.5, 57.0, 4.8, 5.4], "mond": [68.0, 9.0], "hoed": [38.0, 25.0], "hals": [84.0, 24.0], "wang": [19.5, 66.5], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 122, 34, 44, C["b"], {"e": 2.4})
	d.bol(44, 122, 22, 38, WIT_, {"e": 2.4, "plat": 0.3})
	# vleugels
	var uit: float = {"blij": 4.0, "lacht": 5.0, "schrik": 6.0, "sip": -2.0}.get(gevoel, 0.0)
	for s: float in [-1.0, 1.0]: d.bol(44 + s * (33 + uit * 0.4), 101 - uit * 0.4, 7, 17, C["d"], {"rand": 0.5, "hoek": s * (-12.0 - uit * 3.0)})
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	_das()

func _das() -> void:
	var kl: Color = C["m"]
	var st := Vries.DAS
	# het hangende eind
	d.hoeken([[53, 84], [66, 83], [68, 99], [55, 99]], kl, {"rand": 0.4, "rond": 2.5})
	d.hoeken([[54, 91], [67, 90], [67.6, 94], [54.6, 95]], st, {"op": true, "rond": 1.0})
	d.bol(44, 83, 28, 6.8, kl, {"e": 2.7, "rand": 0.4, "val": 2})
	for x: float in [-21.0, -7.5, 7.5, 21.0]:
		d.hoeken([[44 + x - 2.6, 75], [44 + x + 2.6, 75], [44 + x * 1.06 + 2.6, 91], [44 + x * 1.06 - 2.6, 91]], st, {"op": true, "ytot": 88.6 - absf(x) * 0.10, "yvan": 77.4 + absf(x) * 0.10})

func kop(m: Dictionary) -> void:
	d.bol(44, 56, 28.5, 25, C["b"], {"e": 2.15, "val": 4})
	d.bol(44, 64, 29.5, 17.5, C["b"], {"e": 2.15, "plat": 0.4})                                        # bolle wangen
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 10.8, 56, 11.2, 13.0, WIT_, {"op": true, "e": 2.0})     # het witte hart
	d.bol(44, 67.5, 23.5, 12.0, WIT_, {"op": true, "e": 2.0})
	var blauw: Color = C["b"]            # oogleden horen bij het witte gezicht
	C = C.duplicate()
	C["b"] = WIT_
	_ogen(m)
	C["b"] = blauw
	_mond(m)
	_muts()

func _muts() -> void:
	var kl: Color = C["m"]
	var st: Color = C["c"]
	d.bol(44, 33, 24.5, 20, kl, {"e": 2.15, "ytot": 39.0})
	for i in 7:
		var x := (i - 3) * 7.4
		d.lijn(44 + x * 0.5, 16 + absf(i - 3) * 1.6, 44 + x, 36, kl.darkened(0.13))
	d.bol(44, 37.0, 27, 5.6, st, {"e": 3.0, "val": 3, "rand": 0.3})
	for i in 13:
		var x := (i - 6) * 4.2
		d.lijn(44 + x, 34, 44 + x, 40, st.darkened(0.13))
	d.bol(44, 11.5, 8, 7.5, st, {"rand": 0.3})
	for q in [[40, 9], [46, 7], [43, 13], [48, 12], [39, 14], [45, 16]]: d.px(q[0], q[1] + int(d.dy), st.darkened(0.16))

## De snavel van voren: een ronde ruit die open kan.
func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var e: Color = C["e"]
	var o: Color = C["o"]
	var zak := open_
	if gevoel == "schrik": zak = 3.0 + mond * 2.5
	if zak > 1.0:
		var b := 7.5 if gevoel != "schrik" else 5.5
		d.bol(44, y + zak * 0.62, b, 2.6 + zak * 0.62, o, {"e": 2.2, "val": 1})
		d.stip(44, y + zak * 0.52, b - 1.6, 1.0 + zak * 0.58, MOND_D)
		if zak > 3.0: d.stip(44, y + zak * 0.86, b - 3.2, 0.8 + zak * 0.18, TONG)
	else: d.bol(44, y + 1.8, 6.6, 3.0, o, {"e": 2.2, "val": 1})
	d.hoeken([[44, y - 8], [50, y - 5], [54.5, y - 0.5], [49, y + 1.6], [44, y + 2.4], [39, y + 1.6], [33.5, y - 0.5], [38, y - 5]], e, {"glad": 2, "rond": 3.5, "val": 1})
	for s: float in [-1.0, 1.0]: d.px(int(43.5 + s * 2.5), int(y - 4.5 + d.dy), e.darkened(0.35))
	if zak <= 1.0:                       # de lijn van de snavel lacht of pruilt
		var k := e.darkened(0.42)
		match gevoel:
			"sip": d.boog(44, y + 2.0, 6.6, 2.6, k)
			"boos": d.boog(44, y + 1.4, 7.5, 1.2, k)
			"denkt": d.lijn(37, y + 2, 51, y - 0.5, k)
			"blij": d.boog(44, y - 1.0, 8.6, -3.2, k)
			_: d.boog(44, y - 0.2, 7.8, -1.8, k)

## Nadenken: een vleugel tegen de kin.
func _poot() -> void:
	d.dy = 0.0
	d.bol(62, 87, 6.4, 15, (C["b"] as Color).lightened(0.06), {"hoek": -32.0, "rand": 0.9, "val": 1})

## Kleine plechtige wenkbrauwen, altijd: [hoogte, scheef], scheef > 0 = binnenkant hoog.
func _wenkbrauwen(q: Array) -> void:
	var kleur := (C["d"] as Color).darkened(0.12)
	for s: float in [-1.0, 1.0]:
		var st: Array = {"sip": [-5.0, 3.0], "schrik": [-6.0, 1.5], "boos": [-2.5, -3.0], "blij": [-6.0, 1.0], "lacht": [-5.0, 1.0]}.get(gevoel, [-4.5, 1.0])
		if gevoel == "denkt": st = [-6.5, 0.5] if s > 0 else [-3.5, 0.5]
		var x: float = 44 + s * (q[0] - 0.5)
		var y: float = q[1] - q[3] + st[0]
		d.lijn(x - s * 3.2, y - st[1] * 0.5, x + s * 3.2, y + st[1] * 0.5, kleur, 2)
