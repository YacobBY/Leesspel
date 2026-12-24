# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Stoer; hoort bij mol.gd. Een lichter gezicht, een snuit die omhoog wijst met een dikke roze neus, twee boogjes als ogen (alleen bij
## schrik zijn ze open), zijn blauwe helm met de deuk rechts voor, en zijn brede handen voor zijn borst. Het gevoel `slaap` is dat van
## aflevering 4: ogen dicht, een geel-blauw gestreepte slaapmuts over de helm en een lichtblauw nachthemd.
const Lijf := preload("res://kern/dieren/mol.gd")
const Slaap := preload("res://kern/dieren/mol@slaap.gd")
const Palet := preload("res://kern/palet.gd")
const H: Array = Palet.BLAUW
const HEMD := Color("#B5D8F2")
const CREME := Color("#FFFDF6")

## Wat hij op zijn portret over zijn helm heen draagt: <id>/op/<stuk>, dezelfde vijf hoeden als in de wereld (kern/mol_dracht.gd). Ze zijn die van de
## kleerkast, zoals op het portret van Komma, een kop hoger; het spel legt ze eroverheen en laat ze meezakken met zijn gevoel (ui/portret.gd).
static func op() -> Dictionary:
	var Plaatje = load("res://kleren/plaatje.gd")
	var hoeden: Dictionary = load("res://kern/mol_dracht.gd").HOEDEN
	var uit := {}
	for stuk: String in hoeden:
		var kl: Array = load("res://kleren/lijst.gd").STUKKEN[hoeden[stuk][0]]["kleuren"].keys()
		var d = Plaatje.pop(hoeden[stuk][0], maxi(0, kl.find(hoeden[stuk][1])))
		d.voren = true
		d.groot = 1.62 if hoeden[stuk][0] == "toverhoed" else 1.84
		d.schuif = Plaatje.OP["hoofd"]
		var q = d.los()
		var o: Vector3 = d._naar(Vector3(0, 40, 0), 0)
		uit[stuk] = [q.img, roundi(Plaatje.HART.x + q.dx - o.x) - 44, roundi(Plaatje.HART.y + q.dy - o.y) - 12 - 96]
	return uit

func maten() -> Dictionary:
	return {"oog": [14.0, 57.0, 4.8, 5.2], "mond": [77.0, 6.0], "hoed": [43.0, 24.0], "hals": [84.0, 18.0], "wang": [21.0, 67.0], "lip": 75.0, "trek": ["blos"]}

func lijf() -> void:
	if slaapt:
		d.bol(44, 117, 28, 34, HEMD, {"e": 2.4})
		for s: float in [-1.0, 1.0]: d.hoeken([[44, 84], [44 + s * 18, 81], [44 + s * 19, 87], [44 + s * 8, 92], [44, 88]], CREME, {"rand": 0.5, "rond": 2.0, "glad": 1})
		d.stip(44, 94, 2.2, 2.2, CREME)
		d.px(43, 94, H[3])
		return
	d.bol(44, 114, 23, 34, C["b"], {"e": 2.3})
	d.bol(44, 112, 14, 26, C["l"], {"e": 2.2, "plat": 0.3})

func kop(m: Dictionary) -> void:
	d.bol(44, 58, 25, 23, C["b"], {"e": 2.4, "val": 4})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 14, 68, 11, 9, C["b"], {"e": 2.3, "plat": 0.4})
	if not slaapt: d.bol(44, 65, 22, 14.5, (C["b"] as Color).lerp(C["l"], 0.62), {"e": 2.3, "plat": 0.6})
	_ogen(m)
	_molsnuit(d, C["l"], 0.0)
	_mond(m)
	_helm(d, m["hoed"][0], m["hoed"][1])
	if slaapt: _muts(m["hoed"][0])

func voor(_m: Dictionary) -> void:
	if slaapt or gevoel == "denkt": return
	_hand(d, 27, 92 if gevoel != "schrik" else 84, -1.0)
	_hand(d, 61, 92 if gevoel != "schrik" else 84, 1.0)

## Nadenken: zijn ene hand tegen zijn kin, de andere voor zijn borst.
func _poot() -> void:
	d.dy = 0.0
	_hand(d, 27, 92, -1.0)
	_hand(d, 59, 84, 1.0)

## De snuit: lang en spits, naar je toe en een beetje omhoog, met een klein rond neusje op de punt en snorharen. Nooit twee neusgaten van voren.
static func _molsnuit(t: Doek, licht: Color, y: float) -> void:
	var r := Color("#F2A5AF")
	t.bol(44, y + 71, 13.0, 8.6, licht, {"e": 2.3, "plat": 0.05, "val": 1})
	t.bol(44, y + 66, 8.6, 7.6, licht, {"e": 2.1, "plat": 0.05, "val": 1})
	for s: float in [-1.0, 1.0]:
		for q in [[13, 69, 22, 66.5], [13.4, 71.6, 23, 72], [12.6, 74, 21, 77]]: t.lijn(44 + s * q[0], y + q[1], 44 + s * q[2], y + q[3], Color("#D9D3E4"))
		t.px(int(43.5 + s * 7), int(y + 71.0 + t.dy), licht.darkened(0.25))
	t.bol(44, y + 62.6, 5.0, 4.6, r, {"e": 2.0, "rand": 0.7, "val": 2})
	t.stip(45.8, y + 60.8, 1.6, 1.2, r.lightened(0.6))
	t.lijn(44, y + 66, 44, y + 67.4, r.darkened(0.3))

## Een brede hand met vier lichte nagels, de vingers omhoog.
static func _hand(t: Doek, x: float, y: float, s: float) -> void:
	var r := Color("#F2A5AF")
	t.bol(x, y + 5, 10.5, 8.0, r, {"e": 2.5, "rand": 0.6, "val": 1, "hoek": s * 8.0})
	for i in 4:
		var u := (i - 1.5) * 4.8
		t.bol(x + u, y - 1.6 + absf(i - 1.5) * 1.1, 2.6, 3.6, r, {"rand": 0.5})
		t.stip(x + u, y - 4.0 + absf(i - 1.5) * 1.1, 1.5, 1.4, Color("#FFEDE8"))

## Zijn helm, ook voor de lamp: (y, w) = de rij van de rand en de halve breedte daar.
static func _helm(t: Doek, y: float, w: float, h := 24.0) -> void:
	t.bol(44, y, w + 0.5, h, H[3], {"e": 2.2, "ytot": y + 1})
	t.hoeken([[40.5, y - h + 0.6], [47.5, y - h + 0.6], [48.6, y - 2], [39.4, y - 2]], H[2], {"op": true, "rond": 1.0})
	t.hoeken(_schaal([[-19.5, 13], [-16, 16.6], [-11.5, 16], [-8.4, 12.4], [-12, 9.6], [-17, 9.4]], y, w / 24.0), H[5], {"op": true, "glad": 1, "toon": 3})
	t.hoeken(_schaal([[-19, 9.4], [-13, 9.0], [-9, 11.4], [-8.4, 8.6], [-14, 6.4], [-18.6, 7.0]], y, w / 24.0), H[1], {"op": true, "glad": 1, "toon": 3})
	t.bol(44, y + 1.0, w + 4.5, 3.8, H[4], {"e": 3.0, "rand": 0.4, "val": 3})
	t.lijn(44 - w * 0.7, y - 1.4, 44 + w * 0.9, y - 1.4, H[2])

static func _schaal(l: Array, y: float, f: float) -> Array: return l.map(func(q): return [44 + q[0] * f, y - q[1] * f])

## De slaapmuts (van aflevering 4): strepen om en om, de punt valt over zijn schouder.
func _muts(y: float) -> void:
	y += 3.0
	var pad := [Vector3(44, y - 8, 21.0), Vector3(45, y - 17, 18.0), Vector3(50, y - 25, 14.0), Vector3(59, y - 29.5, 10.4), Vector3(68, y - 26, 7.6), Vector3(74, y - 17, 5.2), Vector3(77.5, y - 4, 3.4)]
	var fijn: Array = []
	for i in 6: for j in 4: fijn.append((pad[i] as Vector3).cubic_interpolate(pad[i + 1], pad[maxi(i - 1, 0)], pad[mini(i + 2, 6)], j / 4.0))
	fijn.append(pad[6])
	var links: Array = []
	var rechts: Array = []
	for i in fijn.size():
		var v: Vector3 = fijn[mini(i + 1, fijn.size() - 1)] - fijn[maxi(i - 1, 0)]
		var dw := Vector2(-v.y, v.x).normalized() * float(fijn[i].z)
		links.append([fijn[i].x - dw.x, fijn[i].y - dw.y])
		rechts.append([fijn[i].x + dw.x, fijn[i].y + dw.y])
	var om := rechts.duplicate()
	om.reverse()
	d.hoeken(links + om, Slaap.BLAUW, {"rond": 7.0, "rand": 0.2, "val": 1})
	for i in range(4, fijn.size() - 3, 7):
		var baan: Array = []
		for j in 4: baan.append(links[i + j])
		for j in 4: baan.append(rechts[i + 3 - j])
		d.hoeken(baan, Slaap.GEEL, {"op": true})
	d.bol(78, y + 2.0, 6.2, 6.0, Slaap.BOL, {"rand": 0.5, "val": 1})
	d.bol(44, y - 8.0, 22.5, 4.6, Slaap.GEEL, {"e": 3.2, "rand": 0.5, "val": 2})

func _mondkleur() -> Color: return C["d"]

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	const INKT := Color("#2A2438")
	if slaapt or (dicht and not gevoel in ["lacht", "blij"]):
		d.boog(x, y + 1, rx * 1.05, -2.6, INKT, 2)
		return
	match gevoel:
		"schrik":
			d.stip(x, y, rx + 1.4, ry + 1.4, INKT)
			d.stip(x, y, rx + 0.4, ry + 0.4, CREME)
			d.stip(x, y + 0.6, 2.6, 2.8, INKT)
			d.px(int(x), int(y - 1 + d.dy), CREME)
		"lacht": d.boog(x, y + 2, rx * 1.2, 5.2, INKT, 2)
		"blij":
			d.boog(x, y + 2, rx * 1.1, 4.0, INKT, 2 if not dicht else 1)
		"denkt":
			if s < 0: d.boog(x, y + 1, rx, -1.6, INKT, 2)
			else: _kier(x, y - 1.0, rx, ry, INKT, 1.4)
		"sip":
			_kier(x, y + 1.0, rx, ry * 0.8, INKT, 0.0)
			d.lijn(x - rx - 1, y - 2.4 + s * -1.4, x + rx + 1, y - 2.4 + s * 1.4, INKT, 1)
		"boos": _kier(x, y + 0.6, rx, ry * 0.7, INKT, 0.0)
		_: _kier(x, y, rx, ry, INKT, 0.0)

## Een oog dat bijna dicht is: een half rondje met een lichtje erin.
func _kier(x: float, y: float, rx: float, ry: float, k: Color, op: float) -> void:
	d.stip(x, y + 2.4, rx, ry, k, -99.0, 0.6)
	d.stip(x + 1.6, y + 0.6 - op * 0.6, 1.3, 1.3, CREME)
