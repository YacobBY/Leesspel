# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Brom de beer, hoort bij beer.gd: brede wangen, een grote lichte snuit, ronde oren, de gestreepte nachtmuts, een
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
		var q: Array = {"perk": [23.5, 33], "hang": [28, 45], "plat": [27, 40]}.get(st, [24.5, 36])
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

## De muts valt opzij; van de schrik schiet hij recht omhoog.
func _muts() -> void:
	var pad: Array = [[44, 35, 17.0], [43, 26, 14.6], [39, 18, 11.3], [32, 12, 8.6], [23, 11, 6.2], [16, 16, 4.4], [12, 23, 3.0]]
	var pom := Vector2(11, 28)
	if gevoel == "schrik":
		pad = [[44, 35, 17.0], [44, 29, 14.4], [43.5, 24, 11.4], [42.5, 20, 8.4], [41, 16, 5.8], [39, 13, 4.0], [37, 12, 3.0]]
		pom = Vector2(34, 10.0)
	elif gevoel == "sip":
		pad = [[44, 35, 17.0], [42, 28, 15.0], [36, 21, 11.0], [27, 18, 8.0], [18, 20, 5.8], [12, 27, 4.2], [10, 35, 3.0]]
		pom = Vector2(10, 41)
	var fijn: Array = []                    # een vloeiende lijn door de punten
	for i in pad.size() - 1:
		for j in 4:
			var a: Array = pad[maxi(i - 1, 0)]
			var e: Array = pad[mini(i + 2, pad.size() - 1)]
			fijn.append(Vector3(pad[i][0], pad[i][1], pad[i][2]).cubic_interpolate(Vector3(pad[i + 1][0], pad[i + 1][1], pad[i + 1][2]), Vector3(a[0], a[1], a[2]), Vector3(e[0], e[1], e[2]), j / 4.0))
	fijn.append(Vector3(pad[-1][0], pad[-1][1], pad[-1][2]))
	var links: Array = []
	var rechts: Array = []
	for i in fijn.size():
		var v: Vector3 = fijn[mini(i + 1, fijn.size() - 1)] - fijn[maxi(i - 1, 0)]
		var dw: Vector2 = Vector2(-v.y, v.x).normalized() * float(fijn[i].z)
		links.append([fijn[i].x - dw.x, fijn[i].y - dw.y])
		rechts.append([fijn[i].x + dw.x, fijn[i].y + dw.y])
	var om := rechts.duplicate()
	om.reverse()
	d.hoeken(links + om, Beer.MUTS, {"rond": 7.0, "rand": 0.2, "val": 1})
	for i in range(4, fijn.size() - 4, 8):    # de lichte banen
		var baan: Array = []
		for j in 5: baan.append(links[i + j])
		for j in 5: baan.append(rechts[i + 4 - j])
		d.hoeken(baan, Beer.MUTS_L, {"op": true})
	d.bol(pom.x, pom.y, 6.0, 6.0, Beer.POMPON, {"rand": 0.25, "val": 1})
	d.bol(44, 35.0, 19.5, 4.4, Beer.MUTS_L, {"e": 2.6, "rand": 0.25, "val": 3})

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
