# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de draak uit de toren; hoort bij draak.gd. Een ronde mintgroene kop met donkere stippen, een brede ronde snuit, gele stekels en een
## lappendeken om, die een poot dichthoudt. Hij kijkt van onderen op: de oogleden hangen een beetje, ook als hij blij is.
const Palet := preload("res://kern/palet.gd")
const Lijf := preload("res://kern/dieren/draak.gd")
const STEKEL := Color("#FBD673")
const VLIES := Color("#FBCBD5")
const NAAD := Color("#A88FC8")

func maten() -> Dictionary:
	return {"oog": [13.0, 55.0, 4.6, 5.4], "mond": [75.0, 9.0], "hoed": [38.0, 21.0], "hals": [84.0, 20.0], "wang": [21.0, 65.0], "trek": ["blos"]}

func lijf() -> void:
	for s: float in [-1.0, 1.0]:                # een vleugeltje piept achter de deken uit: een vlies met een geschulpte rand aan een groene rib
		d.hoeken([[44 + s * 24, 90], [44 + s * 35, 72], [44 + s * 42, 76], [44 + s * 38, 80], [44 + s * 41, 85], [44 + s * 36, 87], [44 + s * 37, 93], [44 + s * 28, 96]], VLIES, {"rand": 0.3, "rond": 2.0})
		d.lijn(44 + s * 26, 90, 44 + s * 35, 73, C["d"], 2)
		d.lijn(44 + s * 29, 90, 44 + s * 37, 80, Color("#EE9FB4"))
		d.lijn(44 + s * 29, 93, 44 + s * 35, 88, Color("#EE9FB4"))
	d.bol(44, 118, 32, 37, Lijf.LAP, {"e": 2.4})
	for y in range(78, 97):
		for x in 88:
			var i := y * Doek.B + x
			if d.kl[i] != Art.rgb(Lijf.LAP): continue
			var a := (x - 44) / (15.0 - (97 - y) * 0.22) + 10.5
			var h := (y + 0.012 * pow(x - 44, 2) * -1.0) / 9.5 + 20.0
			d.kl[i] = Art.rgb(NAAD if fposmod(a, 1.0) < 0.07 or fposmod(h, 1.0) < 0.10 else Lijf.LAPJES[(int(a) * 3 + int(h) * 5) % 7])
	d.hoeken([[38, 81], [50, 81], [47, 90], [44, 93], [41, 90]], C["l"], {"rond": 2.0, "val": 1, "rand": 0.4})

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]: _vin(s)
	for i in 5:                                  # de kam, van voren gezien
		var x: float = [-18.5, 18.5, -10.0, 10.0, 0.0][i]
		var top: float = [30.0, 30.0, 25.0, 25.0, 21.0][i]
		d.hoeken([[44 + x * 0.94 - 6.6, 41], [44 + x * 1.12 - 1.6, top], [44 + x * 1.12 + 1.6, top], [44 + x * 0.94 + 6.6, 41]], STEKEL, {"glad": 1, "rond": 3.0, "rand": 0.5})
	d.bol(44, 54, 27, 22, C["b"], {"e": 2.4, "val": 4})
	for q in [[-17, 41, 3.0, 2.4], [-9.5, 37.5, 2.0, 1.6], [14, 38.5, 2.8, 2.2], [21, 45, 2.2, 1.8], [-24, 52, 2.0, 2.4], [24.5, 56, 1.8, 2.2], [-11, 45, 1.6, 1.4]]: d.stip(44 + q[0], q[1], q[2], q[3], C["d"])
	for q in [[37.0, 4.6, 5.4], [46.5, 3.2, 4.0]]: d.hoeken([[44 - q[1], q[0] + 1.6], [44, q[0] - q[2]], [44 + q[1], q[0] + 1.6], [44, q[0] + 4.0]], STEKEL, {"rond": 2.5, "rand": 0.5})
	_ogen(m)
	# de snuit: breed en rond, met twee neusgaten bovenop
	var zak := open_
	if zak > 1.0 or gevoel == "schrik": d.bol(44, 78 + zak * 0.55, 13.0, 5.6 + zak * 0.35, C["t"], {"e": 2.4, "plat": 0.1})
	d.bol(44, 70.5, 21.0, 10.6, C["t"], {"e": 2.5, "plat": 0.05, "val": 2})
	for s: float in [-1.0, 1.0]:
		d.stip(44 + s * 6.0, 65.5, 2.2, 1.6, C["d"])
		d.px(int(43.5 + s * 6.0), int(64 + d.dy), (C["t"] as Color).lightened(0.3))
	_mond(m)

## Een oor als een vinnetje, met een roze hart.
func _vin(s: float) -> void:
	var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
	# de drie punten van de vin, dan de kieren ertussen
	var h: float = {"perk": -0.62, "hang": 0.55, "plat": 0.12}.get(st, -0.28)
	var q := [[21.0, 46.0]]
	for w in [[-0.34, 21.0], [-0.17, 16.6], [0.02, 19.0], [0.22, 14.6], [0.44, 15.0]]: q.append([23.0 + cos(h + w[0]) * w[1], 51.0 + sin(h + w[0]) * w[1]])
	q.append([22.0, 59.0])
	var p: Array = q.map(func(w): return [44 + s * w[0], w[1]])
	d.hoeken(p, C["d"], {"rond": 3.0})
	var m := Vector2.ZERO
	for w in p: m += Vector2(w[0], w[1]) / float(p.size())
	d.hoeken(p.map(func(w): return [lerpf(m.x, w[0], 0.55), lerpf(m.y, w[1], 0.55)]), C["e"], {"glad": 1, "op": true, "rond": 2.0})

func _mondkleur() -> Color: return (C["d"] as Color).darkened(0.35)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if not dicht and gevoel in ["neutraal", "blij"]: _ooglid(x, y, rx, ry, s, -ry * (0.50 if gevoel == "neutraal" else 0.72), 1.6, (C["b"] as Color).darkened(0.16))

## Een tandje in de hoek, en de poot die de deken dichthoudt; bij `denkt` gaat hij naar zijn kin.
func voor(_m: Dictionary) -> void:
	if gevoel in ["blij", "neutraal"] and not slaapt: d.hoeken([[51.0, 75.4 if gevoel == "neutraal" else 75.0], [54.4, 74.6], [53.0, 78.4]], WIT, {"rond": 1.0})
	d.dy = 0.0
	if gevoel == "denkt": return
	d.bol(38, 92, 8.0, 5.4, C["t"], {"e": 2.4, "rand": 0.7, "val": 1, "hoek": -8.0})
	for i in 3: d.stip(35.0 + i * 4.0, 89.0, 1.1, 1.5, STEKEL)

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[54, 91], [66, 89], [70, 97], [55, 97]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.bol(57, 87, 7.4, 5.8, C["t"], {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 3: d.stip(53.0 + i * 4.0, 83.4, 1.1, 1.5, STEKEL)
