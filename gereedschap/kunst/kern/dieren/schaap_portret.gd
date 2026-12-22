# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Wolle het schaap, hoort bij schaap.gd: een donker snoetje in een grote wolk van krullen, twee breipennen als haarspelden, en
## een bol wol op haar schouder.
const S := preload("res://kern/dieren/schaap.gd")

func maten() -> Dictionary:
	return {"oog": [10.5, 57.0, 5.0, 6.0], "mond": [73.5, 6.5], "hoed": [41.0, 22.0], "hals": [84.0, 21.0], "wang": [14.5, 67.0], "lip": 70.0, "trek": ["blos"]}

## Een krul wol: een bol met een rand, en een klein haaltje erin.
func _krul(x: float, y: float, r: float, haal := 0) -> void:
	d.bol(x, y, r, r * 0.94, S.WOL[0], {"e": 2.1, "rand": 0.3})
	if haal != 0:
		d.boog(x + haal * r * 0.12, y + r * 0.35, r * 0.42, -r * 0.3, S.WOL[2].lerp(S.WOL[3], 0.4))

func lijf() -> void:
	d.bol(44, 118, 34, 38, S.WOL[0], {"e": 2.4})
	for q in [[12, 100, 10, 0], [76, 100, 10, 0], [20, 90, 9, 1], [68, 90, 9, -1], [33, 95, 9, -1], [56, 95, 9, 1], [44, 99, 9, 1]]: _krul(q[0], q[1], q[2], q[3])
	# de bol wol op haar schouder
	d.bol(74, 90, 11, 10.5, S.GAREN[1], {"e": 2.0, "rand": 0.5, "val": 2})
	for i in 3:
		d.boog(72 - i, 86 + i * 4.0, 8.0 - i, 2.6, S.GAREN[2])
	for i in 2: d.lijn(76 + i * 4, 84 + i, 80 + i * 3, 92 + i, S.GAREN[0])

func kop(m: Dictionary) -> void:
	# de wolk achter het gezicht
	for q in [[23, 66, 8.5], [65, 66, 8.5], [19, 54, 9.5], [69, 54, 9.5], [22, 41, 10], [66, 41, 10], [32, 31, 10], [56, 31, 10], [44, 28, 11]]: _krul(q[0], q[1], q[2])
	# de draad, van de pennen in een lus langs haar oor naar de bol
	var vorig := Vector2(56, 14)
	for i in range(1, 41):
		var t := i / 40.0
		var w := Vector2(56, 14) * (1 - t) * (1 - t) * (1 - t) + Vector2(76, 30) * 3 * t * (1 - t) * (1 - t) + Vector2(84, 22) * 3 * t * t * (1 - t) + Vector2(79, 84 - d.dy) * t * t * t
		w.x += sin(t * TAU * 1.5) * 2.6 * t
		d.lijn(vorig.x, vorig.y, w.x, w.y, S.GAREN[1], 1, false)
		vorig = w
	# oren opzij, onder de krullen uit
	for s: float in [-1.0, 1.0]:
		var st := oor
		if st == "scheef": st = "perk" if s > 0 else "hang"
		var q: Array = {"perk": [29.0, 48.0, 62.0], "hang": [27.0, 61.0, 128.0], "plat": [29.0, 56.0, 108.0]}.get(st, [29.5, 53.0, 92.0])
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

## Helder: onder het donkere oog een licht randje.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if not dicht and gevoel in ["neutraal", "blij", "sip", "boos"]: d.stip(x, y + 0.9, rx + 0.6, ry + 0.8, Color("#E6D5D8"))
	super(x, y, rx, ry, s)

## De kuif valt over het voorhoofd; de breipennen steken er kriskras doorheen.
func voor(_m: Dictionary) -> void:
	for q in [[29, 43, 8.0, 1], [59, 43, 8.0, -1], [37, 38, 9.0, 1], [51, 39, 8.5, -1]]: _krul(q[0], q[1], q[2], q[3])
	_pen(66, 41, 25, 10, Color("#6DBBA6"))
	_pen(21, 38, 67, 7, S.GAREN[1])
	for q in [[44, 44, 7.0, 1], [45, 29, 7.5, -1]]: _krul(q[0], q[1], q[2], q[3])
	_wenkbrauwen(maten()["oog"])

## Van de punt (x0, y0) naar het knopje (x1, y1).
func _pen(x0: float, y0: float, x1: float, y1: float, kl: Color) -> void:
	var a := Vector2(x0, y0)
	var b := Vector2(x1, y1)
	var n := (b - a).normalized().orthogonal() * 1.5
	d.hoeken([[a.x, a.y], [a.x + n.x + (b.x - a.x) * 0.12, a.y + n.y + (b.y - a.y) * 0.12], [b.x + n.x, b.y + n.y], [b.x - n.x, b.y - n.y], [a.x - n.x + (b.x - a.x) * 0.12, a.y - n.y + (b.y - a.y) * 0.12]],
		S.PEN[0], {"rand": 0.9, "val": 1})
	d.bol(x1, y1, 4.4, 4.4, kl, {"e": 2.0, "rand": 0.5})

func _mondkleur() -> Color: return Color("#4C3843")
