# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Rem de das, machinist; hoort bij das.gd. Een smal, wit gezicht met een donkere streep door elk oog, kleine ronde oren met in elk
## een pluk witte watten, een blauwe pet met een gouden biesje en een blauw jasje met twee knopen. Hij kijkt rustig: nooit verbaasd.
const BLAUW := Color("#6C97CC")
const BLAUW_D := Color("#4E72A6")
const GOUD := Color("#F4CB58")
const GOUD_D := Color("#C08A3E")
const WATTEN := Color("#FFFFFF")

func maten() -> Dictionary:
	return {"oog": [11.5, 59.0, 4.4, 5.0], "mond": [76.0, 6.0], "hoed": [40.0, 18.0], "hals": [84.0, 17.0], "wang": [17.5, 70.0], "lip": 71.5, "trek": []}

func lijf() -> void:
	d.bol(44, 117, 28, 36, C["b"], {"e": 2.4})
	d.bol(44, 117, 28, 36, BLAUW, {"op": true})
	d.hoeken([[36, 80], [52, 80], [44, 95]], C["l"], {"op": true, "rond": 2.0})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 17, 80], [44 + s * 9, 80], [44 + s * 1, 94], [44 + s * 9, 95], [44 + s * 20, 86]], BLAUW_D, {"op": true, "rand": 0.4, "rond": 2.0})
	d.lijn(43.5, 93, 43.5, 97, BLAUW_D)

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]: _oortje(s)
	# de kop: boven smal, beneden bij de wangen het breedst, met een plukje
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 14, 54], [44 + s * 24, 58], [44 + s * 29, 68], [44 + s * 25, 70], [44 + s * 27, 76], [44 + s * 19, 78], [44 + s * 8, 80]], C["e"], {"glad": 1, "val": 2, "rond": 3.0})
	d.bol(44, 58, 24, 22, C["l"], {"e": 2.25, "val": 3})
	d.bol(44, 69, 19, 13, C["l"], {"e": 2.3, "op": true})
	# de strepen, van naast de neus door het oog naar het oor
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 5, 68], [44 + s * 4.2, 62], [44 + s * 5, 53], [44 + s * 7, 44], [44 + s * 9, 36], [44 + s * 18, 38], [44 + s * 20, 50], [44 + s * 19.5, 60], [44 + s * 14, 67.0], [44 + s * 9, 69]], C["d"], {"op": true, "glad": 2})
	_ogen(m)
	_snuit(44, 73.0, 9.5, 7.0, C["l"])
	_neus(44, 68.0, 5.0, 3.6, Color("#4A3B3F"))
	_mond(m)
	_pet(m["hoed"][0], m["hoed"][1])

func _oortje(s: float) -> void:
	var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
	var q: Array = {"perk": [23, 38], "hang": [27, 49], "plat": [26, 45]}.get(st, [24.5, 41])
	var x: float = 44 + s * q[0]
	var y: float = q[1]
	d.bol(x, y, 8.6, 8.8, C["l"], {"rand": 0.5, "e": 2.15})
	d.bol(x, y + 1.4, 7.2, 7.4, C["d"], {"op": true})
	# de watten: een pluk die er aan de zijkant uitpuilt
	d.bol(x + s * 1.4, y + 2.6, 4.4, 4.0, WATTEN, {"rand": 0.6, "e": 2.0})
	d.bol(x + s * 5.4, y + 1.4, 3.0, 2.8, WATTEN, {"rand": 0.6})
	d.bol(x + s * 4.8, y + 5.4, 2.8, 2.6, WATTEN, {"rand": 0.6})
	d.bol(x + s * 3.0, y + 2.8, 3.0, 2.6, WATTEN)

func _pet(y0: float, w: float) -> void:
	d.bol(44, y0 - 9, w + 3.5, 8.6, BLAUW, {"e": 2.5})
	d.bol(44, y0 - 14.5, w - 1, 5.0, BLAUW.lightened(0.10), {"e": 2.3})
	d.bol(44, y0 - 2, w, 5.2, BLAUW_D, {"e": 4.2, "rand": 0.2})
	d.lijn(44 - w + 1, y0 - 6, 44 + w - 2, y0 - 6, GOUD, 2)
	d.bol(44, y0 + 3.0, w * 0.82, 4.4, BLAUW_D.darkened(0.12), {"e": 2.4, "val": 3})
	d.lijn(44 - w * 0.6, y0 + 5, 44 + w * 0.6, y0 + 5, GOUD_D)
	# een klein gouden wieltje
	d.stip(44, y0 - 10.5, 3.8, 3.8, GOUD)
	d.stip(44, y0 - 10.5, 1.4, 1.4, BLAUW_D)

func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	for q in [[49.5, 91.0]]:
		d.bol(q[0], q[1], 2.6, 2.6, GOUD, {"rand": 0.9})

# ------------------------------------------------------------- ogen op de donkere streep

func _onder() -> Color: return (C["d"] as Color).lightened(0.18)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if gevoel == "lacht":
		d.boog(x, y + 2, rx * 1.15, 4.4, C["l"], 2)
		return
	if dicht:
		d.boog(x, y + 1, rx * 1.05, -2.0, C["l"], 2)
		return
	if gevoel != "schrik": d.stip(x, y, rx + 1.2, ry + 1.2, Color("#BDB6C4"))
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	var zwart := Art.rgb(Color("#2F2327"))
	for iy in range(floori(y + d.dy - ry - 3), ceili(y + d.dy + ry + 3)):
		for ix in range(floori(x - rx - 3), ceili(x + rx + 3)):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = zwart

func _ooglid(x: float, y: float, rx: float, ry: float, s: float, af: float, scheef: float, _kleur: Color) -> void:
	super(x, y, rx + 1.2, ry + 1.2, s, af, scheef, C["d"])

## Nadenken: een pootje tegen de kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[36, 91], [24, 88], [19, 97], [34, 97]], BLAUW, {"rand": 0.5, "rond": 3.0})
	d.bol(32, 86, 6.8, 5.6, C["t"], {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(30 + i * 4, 82, 30 + i * 4, 84, (C["t"] as Color).darkened(0.28))
