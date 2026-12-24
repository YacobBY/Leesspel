# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Brom de beer, hoort bij beer.gd: brede wangen, een grote lichte snuit, ronde oren, de bontmuts, een
## tikje zware oogleden, en het vosje dat onder zijn kin uitkijkt.

const Beer := preload("res://kern/dieren/beer.gd")

func maten() -> Dictionary:
	return {"oog": [13.2, 54.5, 4.9, 5.6], "mond": [72.5, 8.0], "hoed": [36.0, 18.0], "hals": [83.0, 24.0], "wang": [21.5, 64.5], "lip": 67.0, "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 120, 38, 42, C["b"], {"e": 2.5})
	d.bol(44, 116, 18, 32, C["l"], {"e": 2.4, "plat": 0.3})

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [28.5, 23], "hang": [31.5, 31], "plat": [30.5, 28]}.get(st, [30.0, 26])
		d.bol(44 + s * q[0], q[1], 9.5, 9.5, C["b"], {"rand": 0.35})
		d.bol(44 + s * q[0], q[1] + 1, 5.4, 5.4, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 54, 26, 21.5, C["b"], {"e": 2.3, "val": 4})
	d.bol(44, 64, 28.5, 15.5, C["b"], {"e": 2.3, "plat": 1.2, "val": 3})
	_ogen(m)
	_snuit(44, 69, 16, 11.5, C["l"])
	_neus(44, 62.5, 6.6, 4.4, NEUS)
	_mond(m)
	_muts()

## Een beetje slaap in de ogen als er niets aan de hand is.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if gevoel == "neutraal" and not dicht: _ooglid(x, y, rx, ry, s, -ry * 0.62, 0.7, (C["b"] as Color).darkened(0.12))

## De bontmuts zit tussen zijn oren; van de schrik wipt hij een eindje omhoog.
func _muts() -> void:
	Beer.Bontmuts.portret(d, {"kl": Beer.MUTS, "ring": Beer.MUTS_L, "y": 37.0 - (4.0 if gevoel == "schrik" else 0.0), "w": 24.0, "hoog": 30.0, "lang": 33.0, "uit": 4.5})

## Het vosje, stil in zijn arm: het beweegt niet mee met de kop.
func voor(_m: Dictionary) -> void:
	var was := d.dy
	d.dy = 0.0
	d.bol(21, 101, 9, 10, Beer.VOS, {"rand": 0.3})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[21 + s * 2, 82], [21 + s * 9, 74], [21 + s * 10.5, 86]], Beer.VOS, {"rand": 0.4, "rond": 2.0})
		d.hoeken([[21 + s * 7, 77], [21 + s * 9, 74], [21 + s * 9.6, 79]], Beer.VOS_D, {"op": true})
	d.bol(21, 87, 11, 8, Beer.VOS, {"rand": 0.35, "val": 1})
	for s: float in [-1.0, 1.0]: d.bol(21 + s * 6, 91, 5.5, 4.0, Beer.VOS_L, {"op": true})
	d.bol(21, 90, 4.0, 3.6, Beer.VOS_L, {"op": true})
	d.stip(21, 88.5, 1.6, 1.2, NEUS)
	for s: float in [-1.0, 1.0]: d.stip(21 + s * 5, 86, 1.2, 1.6, OOG)
	d.bol(32, 97, 8, 5.5, C["t"], {"rand": 0.5, "val": 1})
	for i in 2: d.lijn(30 + i * 4, 93, 30 + i * 4, 95, (C["t"] as Color).darkened(0.28))
	d.dy = was
