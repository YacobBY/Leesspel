# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schaap_portret.gd"
## Het portret van Dot, hoort bij schaap@dot.gd: het gezicht van Wolle in donkergrijs, lichtgrijze krullen in nette rijen, en een paarse bontmuts met
## twee naalden naast elkaar.
const Bontmuts := preload("res://kern/bontmuts.gd")
const Dot := preload("res://kern/dieren/schaap@dot.gd")

func maten() -> Dictionary:
	return super().merged({"hoed": [36.0, 24.0], "trek": []}, true)

func _krul(x: float, y: float, r: float, haal := 0) -> void:
	d.bol(x, y, r, r * 0.94, Dot.GRIJS[1].lerp(Dot.GRIJS[0], 0.35), {"e": 2.1, "rand": 0.3})
	if haal != 0: d.boog(x + haal * r * 0.12, y + r * 0.35, r * 0.42, -r * 0.3, Dot.GRIJS[2].lerp(Dot.GRIJS[3], 0.4))

func lijf() -> void:
	d.bol(44, 118, 34, 38, Dot.GRIJS[1], {"e": 2.4})
	for q in [[13, 100, 10, 1], [75, 100, 10, -1], [22, 91, 9, 1], [66, 91, 9, -1], [34, 96, 9, 1], [54, 96, 9, -1], [44, 100, 9, 1]]: _krul(q[0], q[1], q[2], q[3])

func kop(m: Dictionary) -> void:
	for q in [[24, 67, 8.5], [64, 67, 8.5], [20, 56, 9.5], [68, 56, 9.5], [21, 45, 9.5], [67, 45, 9.5]]: _krul(q[0], q[1], q[2])
	for s: float in [-1.0, 1.0]:
		var st := oor
		if st == "scheef": st = "perk" if s > 0 else "hang"
		var q: Array = {"perk": [29.5, 51.0, 66.0], "hang": [27.0, 61.0, 128.0], "plat": [29.0, 57.0, 108.0]}.get(st, [29.5, 55.0, 96.0])
		d.bol(44 + s * q[0], q[1], 6.5, 12.5, C["d"], {"hoek": s * q[2], "rand": 0.5, "val": 2})
		d.bol(44 + s * (q[0] + 0.5), q[1] + 0.8, 3.4, 8.5, C["e"], {"hoek": s * q[2], "op": true, "plat": 0.4})
	d.bol(44, 58, 20.5, 19, C["b"], {"e": 2.3, "val": 3})
	d.bol(44, 69, 14.5, 12.5, C["b"], {"e": 2.3, "plat": 0.35})
	if open_ > 2.0: d.bol(44, 74 + open_ * 0.45, 9, 7, C["b"], {"e": 2.2, "plat": 0.3})
	_ogen(m)
	d.bol(44, 72, 11.0, 7.0, C["l"], {"e": 2.3, "plat": 0.3})
	if open_ > 2.0: d.bol(44, 75 + open_ * 0.45, 7.5, 5.0, C["l"], {"e": 2.2, "plat": 0.3})
	_neus(44, 67.5, 4.4, 2.8, C["e"])
	_mond(m)

func voor(_m: Dictionary) -> void:
	# twee krulletjes onder de rand uit, aan elke kant een
	for q in [[25.5, 44, 5.0, 1], [62.5, 44, 5.0, -1]]: _krul(q[0], q[1], q[2], q[3])
	# de naalden staan achter de klep
	for i in 2: _naald(57.0 + i * 8.0, 38, 63.5 + i * 8.0, 9.0 + i * 1.5)
	Bontmuts.portret(d, {"kl": Dot.MUTS[1], "y": 40.0, "w": 21.0, "hoog": 31.0, "lang": 28.0, "uit": 4.5, "flap": 6.4, "brei": Dot.MUTS[2].lerp(Dot.MUTS[1], 0.25)})
	_wenkbrauwen(maten()["oog"])

func _naald(x0: float, y0: float, x1: float, y1: float) -> void:
	d.hoeken([[x0 - 1.7, y0], [x0 + 1.7, y0], [x1 + 1.7, y1], [x1 - 1.7, y1]], S.PEN[0], {"rand": 0.9, "val": 1})
	d.bol(x1, y1, 3.6, 3.6, Dot.KNOP, {"e": 2.0, "rand": 0.5})

func _mondkleur() -> Color: return Color("#3E3B49")
