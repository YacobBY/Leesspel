# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/beer_portret.gd"
## Brom met het tandwiel in zijn arm in plaats van Vos; hoort bij beer@wiel.gd.
const Wiel := preload("res://kern/dieren/beer@wiel.gd")

func voor(_m: Dictionary) -> void:
	var was := d.dy
	d.dy = 0.0
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		d.bol(21 + cos(a) * 11.4, 89 + sin(a) * 11.4, 3.2, 3.2, Wiel.KOPER[1], {"rand": 0.4, "e": 3.0})
	d.bol(21, 89, 11.0, 11.0, Wiel.KOPER[0], {"rand": 0.35, "val": 1})
	d.bol(21, 89, 5.4, 5.4, Wiel.KOPER[1], {"rand": 0.5})
	d.stip(21, 89, 2.4, 2.4, Color("#7A4F3E"))
	d.lijn(25, 81, 28, 84, Color("#FFF3C4"))
	d.bol(32, 97, 8, 5.5, C["t"], {"rand": 0.5, "val": 1})
	for i in 2: d.lijn(30 + i * 4, 93, 30 + i * 4, 95, (C["t"] as Color).darkened(0.28))
	d.dy = was
