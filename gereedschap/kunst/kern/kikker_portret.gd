# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het kikkerkoor op portret: een tekening in drie maten en kleuren, dezelfde als kern/figuren5.gd (KOOR). Boem: breed, zware oogleden, een dikke keel.
## Hik: smaller, ogen wijd open, een plukje sproeten. Piep: klein en rond, haar ogen groter dan de rest. onderdelen/kikker_portretten.gd bakt ze.
const Kleur := preload("res://kern/kikker_kleur.gd")

## breed = halve breedte van de kop, hoog = halve hoogte, y = midden van de kop, oog = [afstand, rij, straal van de bobbel, halve breedte, halve hoogte]
const BOUW := {
	"boem": {"breed": 32.0, "hoog": 18.5, "y": 59.0, "oog": [17.5, 37.5, 11.2, 5.0, 5.6], "mond": 17.0, "schouder": 31.0},
	"hik": {"breed": 27.0, "hoog": 17.0, "y": 60.0, "oog": [15.0, 38.0, 10.6, 5.0, 6.0], "mond": 14.5, "schouder": 25.0},
	"piep": {"breed": 23.5, "hoog": 15.5, "y": 64.0, "oog": [13.0, 45.0, 10.2, 5.0, 6.2], "mond": 11.5, "schouder": 20.0},
}
var wie := ""
var B := {}

static func maak_kikker(wie_: String, o := {}) -> Image:
	var p = load("res://kern/kikker_portret.gd").new()
	p.wie = wie_
	p.B = BOUW[wie_]
	var k: Dictionary = Kleur.KOOR[wie_]
	p.C = {"b": k.b, "d": k.d, "e": k.d, "l": k.l, "t": k.d, "m": k.m}
	p.kind = "kikker"
	p.d = Doek.new()
	p.gevoel = str(o.get("gevoel", "neutraal"))
	p.mond = int(o.get("mond", 0))
	p.dicht = bool(o.get("dicht", false))
	p.oor = STAND[p.gevoel]["oor"]
	p.open_ = ([3.0, 6.0, 8.5] if p.gevoel == "lacht" else [0.0, 3.5, 7.0])[p.mond]
	p.trek = ["blos"]
	p._bouw([[]], float(STAND[p.gevoel]["dy"]))
	return p.d.beeld()

func maten() -> Dictionary:
	return {"oog": [B.oog[0], B.oog[1], B.oog[3], B.oog[4]], "mond": [B.y + 5.0, B.mond], "hoed": [B.oog[1] - 9.0, 18.0], "hals": [86.0, B.schouder * 0.7], "wang": [B.breed - 7.0, B.y + 1.0]}

func lijf() -> void:
	var s: float = B.schouder
	d.bol(44, 122, s, 44, C["b"], {"e": 2.4})
	for q in [[-0.72, 95, 3.4], [0.80, 92, 2.6], [0.62, 86, 1.8]]: d.stip(44 + q[0] * s, q[1], q[2], q[2] * 0.8, C["d"])
	d.bol(44, 118, s * 0.62, 38, C["l"], {"e": 2.4, "plat": 0.3})

func kop(m: Dictionary) -> void:
	var y: float = B.y
	var br: float = B.breed
	# de keel: bij het praten staat hij bol
	var bol: float = open_ * 0.55
	d.bol(44, y + B.hoog * 0.78, br * 0.66 + bol * 0.6, B.hoog * 0.62 + bol, (C["l"] as Color).lightened(0.25), {"e": 2.3, "val": 2})
	var perk: float = {"perk": -1.0, "hang": 1.6, "plat": 1.0}.get(oor, 0.0)
	for s: float in [-1.0, 1.0]: d.bol(44 + s * B.oog[0], B.oog[1] + perk + 1.0, B.oog[2], B.oog[2], C["b"], {"rand": 0.0})
	d.bol(44, y - 2.0, br * 0.93, B.hoog * 0.92, C["b"], {"e": 2.3, "val": 3})
	d.bol(44, y + 4.0, br, B.hoog * 0.78, C["b"], {"e": 2.4, "plat": 0.5})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * B.oog[0], B.oog[1] + perk + 2.0, B.oog[2] - 1.0, B.oog[2] - 1.0, C["b"], {"plat": 0.9})
	# de lichte onderkaak, tot vlak onder de mond
	d.bol(44, y + 14.0, br * 0.80, B.hoog * 0.52, C["l"], {"op": true, "plat": 0.1, "e": 2.2})
	# stippen op zijn kruin
	for q in ([[-3.0, -14.5, 2.6, 2.0], [5.5, -12.5, 1.8, 1.4], [-25.0, -5.0, 2.4, 2.8], [26.0, -3.0, 1.8, 2.2]] if wie == "boem" else ([[0.0, -13.5, 1.6, 2.6], [-4.6, -12.0, 1.3, 2.0], [4.6, -12.0, 1.3, 2.0]] if wie == "hik" else [[0.0, -12.0, 1.8, 1.5], [18.0, -4.0, 1.6, 1.8]])):
		d.stip(44 + q[0], y + q[1], q[2], q[3], C["d"])
	_ogen(m)
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 3.4, y - 3.4, 1.3, 1.0, C["m"])
	_mond(m)

## Eerst het oogwit, dan de gewone ogen van de familie.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	y += {"perk": -1.0, "hang": 1.6, "plat": 1.0}.get(oor, 0.0) as float
	if not dicht and not gevoel in ["lacht", "schrik"]:
		d.stip(x, y, rx + 2.8, ry + 2.3, (C["d"] as Color).darkened(0.12))
		d.stip(x, y, rx + 2.0, ry + 1.5, Color("#FFFDF4"))
	super(x, y, rx, ry, s)
	if dicht or gevoel in ["lacht", "schrik"]: return
	var lid := (C["b"] as Color).darkened(0.12)
	if wie == "boem" and gevoel in ["neutraal", "denkt"]: _ooglid(x, y, rx + 2.4, ry + 1.8, s, -ry * 0.55, 0.9, lid)
	if gevoel == "sip": _ooglid(x, y, rx + 2.4, ry + 1.8, s, -ry * 0.62, 3.0, lid)
	if gevoel == "boos": _ooglid(x, y, rx + 2.4, ry + 1.8, s, -ry * 0.55, -2.4, lid)

func _onder() -> Color: return (C["d"] as Color)

## Een kikker heeft geen wenkbrauwen: zijn oogleden doen het werk.
func _wenkbrauwen(_q: Array) -> void: pass

func _mondkleur() -> Color: return C["m"]

## Breed, van wang tot wang. Boem klemt hem statig dicht, Hik trekt een hoek op, Piep krult.
func _mond_zelf(m: Dictionary, laag: float) -> void:
	var y: float = m["mond"][0] + laag
	var b: float = m["mond"][1]
	if mond == 0 and gevoel in ["neutraal", "blij"]:
		var diep: float = -5.6 if gevoel == "blij" else {"boem": -2.6, "hik": -3.4, "piep": -4.2}[wie]
		d.boog(44, y - 1.0, b * (1.1 if gevoel == "blij" else 1.0), diep, C["m"], 2)
		for s: float in [-1.0, 1.0]: d.px(int(43.5 + s * b * (1.1 if gevoel == "blij" else 1.0)), int(y + d.dy - 3.0), C["m"])
		return
	if gevoel == "lacht": _lach(44, y - 4.0, b * 1.02, open_ + 4.0); return      # een brede bek moet ook hoog open, anders is het een streep
	if gevoel == "schrik":
		d.stip(44, y + 1.0 + mond * 0.8, 4.6 + mond * 1.4, 3.2 + mond * 1.7, MOND_D)
		if mond > 0: d.stip(44, y + 3.0 + mond * 1.8, 2.6 + mond, 1.0 + mond * 0.5, TONG)
		return
	super(m, laag)

## Een hand met drie ronde toppen tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[55, 90], [64, 89], [70, 97], [56, 97]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.bol(57, 88, 5.6, 4.4, C["b"], {"rand": 0.5, "val": 1})
	for i in 3: d.bol(51.5 + i * 5.6, 82.5 + absf(i - 1.0) * 1.6, 2.7, 2.9, C["d"], {"rand": 0.4})
