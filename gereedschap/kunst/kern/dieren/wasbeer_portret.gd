# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de wasbeer, stationschef; hoort bij wasbeer.gd. Een breed, zacht gezicht met wangplukken, een maskertje dat naar buiten
## afzakt, lichte wenkbrauwstrepen, een rode pet tussen ronde oren, en het zakhorloge dat hij altijd bij de hand heeft.
const ROOD := Color("#D9655D")
const MARINE := Color("#5873AB")
const MARINE_D := Color("#475A8A")
const GOUD_D := Color("#C08A3E")
const GOUD := Color("#F4CB58")

func maten() -> Dictionary:
	return {"oog": [12.5, 58.0, 4.8, 5.3], "mond": [74.0, 7.0], "hoed": [40.0, 20.0], "hals": [83.0, 21.0], "wang": [21.0, 69.0], "lip": 69.5, "trek": []}

func lijf() -> void:
	d.bol(44, 118, 34, 41, C["b"], {"e": 2.4})
	Kleren.teken(d, self, maten(), [[["jas", {"kl": MARINE, "bies": MARINE_D, "knoop": GOUD}]]], "lijf")
	d.bol(44, 84, 9, 9, C["l"], {"op": true})

func kop(m: Dictionary) -> void:
	_koord()
	for s: float in [-1.0, 1.0]: _oortje(s)
	# wangplukken
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 16, 52], [44 + s * 28, 56], [44 + s * 35, 66], [44 + s * 30, 67], [44 + s * 33, 74], [44 + s * 25, 74], [44 + s * 24, 80], [44 + s * 8, 78]], C["l"], {"glad": 1, "val": 3, "rond": 3.0})
	d.bol(44, 57, 28, 21, C["b"], {"e": 2.2, "val": 3})
	for s: float in [-1.0, 1.0]:
		# licht: wenkbrauwstreep en wang; dan het masker
		d.hoeken([[44 + s * 3, 50], [44 + s * 10, 45], [44 + s * 20, 46], [44 + s * 29, 55], [44 + s * 30, 70], [44 + s * 20, 80], [44, 80], [44, 62]], C["l"], {"op": true, "glad": 1})
		d.hoeken([[44 + s * 2, 56], [44 + s * 8, 50], [44 + s * 17, 50], [44 + s * 25, 56], [44 + s * 30, 66], [44 + s * 24, 68], [44 + s * 14, 67], [44 + s * 4, 65]], C["d"], {"op": true, "glad": 1})
	d.hoeken([[41, 38], [47, 38], [48, 56], [47.5, 66], [40.5, 66], [40, 56]], C["e"], {"op": true, "glad": 1})
	_ogen(m)
	_snuit(44, 71.5, 12.5, 8.5, C["l"])
	d.hoeken([[41, 58], [47, 58], [47.5, 66], [40.5, 66]], C["e"], {"op": true, "glad": 1})
	_neus(44, 66.0, 5.2, 3.8, Color("#4A3B3F"))
	_mond(m)
	Kleren.teken(d, self, m, [[["kepi", {"kl": ROOD, "band": GOUD, "klep": MARINE_D}]]], "hoed")

func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	_horloge(67, 90, 9.5)
	# zijn pootje houdt het vast
	var t: Color = C["d"]
	for i in 3: d.bol(75.5 - i * 0.6, 88 + i * 3.6, 3.4, 2.2, t, {"rand": 0.7, "e": 2.2})

func _oortje(s: float) -> void:
	var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
	var q: Array = {"perk": [23, 34], "hang": [30, 48], "plat": [28, 42]}.get(st, [24, 37])
	d.bol(44 + s * q[0], q[1], 9.6, 9.6, C["l"], {"rand": 0.4, "e": 2.15})
	d.bol(44 + s * q[0], q[1] + 1, 7.0, 7.2, C["b"], {"op": true})
	d.bol(44 + s * q[0], q[1] + 2, 5.0, 5.6, C["d"], {"op": true, "plat": 0.3})

## Het rode koord met het fluitje.
func _koord() -> void:
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 15, 80, 43.5, 91, ROOD, 2)
	d.bol(42.5, 92.5, 4.0, 3.2, Color("#DDE5EC"), {"rand": 0.6})
	d.hoeken([[42, 89.5], [49, 89.5], [49, 92.5], [42, 92.5]], Color("#DDE5EC"), {"rand": 0.6, "rond": 1.0})
	d.stip(42.5, 92.5, 1.4, 1.2, Color("#7E8A9A"))

func _horloge(x: float, y: float, r: float) -> void:
	d.bol(x, y - r - 2.5, 2.8, 2.6, GOUD, {"rand": 1.0})
	d.bol(x, y, r, r, GOUD, {"e": 2.0, "rand": 1.0})
	d.stip(x, y, r - 2.2, r - 2.2, GOUD_D)
	d.stip(x, y, r - 3.0, r - 3.0, Color("#FFF8E6"))
	d.lijn(x - 0.5, y - 0.5, x - 0.5, y - r + 4.5, Color("#4A3A3E"))
	d.lijn(x - 0.5, y - 0.5, x + r - 5.5, y - 0.5, ROOD)

# ------------------------------------------------------------- ogen op een donker masker

func _onder() -> Color: return (C["d"] as Color).lightened(0.18)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if gevoel == "lacht":
		d.boog(x, y + 2, rx * 1.15, 5.0, C["l"], 2)
		return
	if dicht:
		d.boog(x, y + 1, rx * 1.05, -2.0, C["l"], 2)
		return
	if gevoel != "schrik": d.stip(x, y, rx + 1.2, ry + 1.2, Color("#C6B8B6"))
	super(x, y, rx, ry, s)
	# op het donkere masker moet het oog zelf nog donkerder
	var bruin := Art.rgb(OOG)
	var zwart := Art.rgb(Color("#2F2327"))
	for iy in range(floori(y + d.dy - ry - 3), ceili(y + d.dy + ry + 3)):
		for ix in range(floori(x - rx - 3), ceili(x + rx + 3)):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = zwart
	if gevoel == "neutraal": d.stip(x - 1.6, y + ry * 0.45, 1.0, 1.0, GLANS)

func _ooglid(x: float, y: float, rx: float, ry: float, s: float, af: float, scheef: float, _kleur: Color) -> void:
	super(x, y, rx + 1.2, ry + 1.2, s, af, scheef, C["d"])

## Nadenken: het andere pootje tegen de kin, want in deze zit het horloge.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[35, 90], [22, 88], [17, 97], [33, 97]], MARINE, {"rand": 0.5, "rond": 3.0})
	d.bol(31, 86, 7.5, 6.0, C["d"], {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(29 + i * 4, 82, 29 + i * 4, 84, (C["d"] as Color).darkened(0.28))
