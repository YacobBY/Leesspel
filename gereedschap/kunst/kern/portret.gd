# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Portret van een dier, recht van voren: kop en schouders, 88 x 97 pixels, onderkant afgesneden (tegen de rand van het tekstvak).
##   Portret.maak("vos", {"gevoel": "blij", "mond": 2, "dicht": false, "pak": "bakker", "vacht": "vos_pool", "trek": ["sproet"]})
## gevoel: zie GEVOEL. mond: 0 dicht, 1 half, 2 open. dicht: ogen dicht (knipperen). Alleen de mond (en de kin) verschilt tussen
## de standen 0, 1 en 2, dus wisselen geeft geen gewiebel. De ogen staan bij `neutraal` op rij 58.
## Een dier erbij: een functie zoals `_hond`, een regel in MATEN, en zijn kleuren in ArtGasten.PAL.
const Art := preload("res://kern/art.gd")
const Gasten := preload("res://kern/gasten.gd")
const Doek := preload("res://kern/portret_doek.gd")
const Kleren := preload("res://kern/portret_kleren.gd")

const OOG := Color("#4F3D37")
const GLANS := Color("#FFFFFF")
const WIT := Color("#FFFDF6")
const NEUS := Color("#6E5349")
const MOND := Color("#8C4650")
const MOND_D := Color("#6E3444")
const TONG := Color("#EE93A0")
const BLOS := Color("#F4A3AB")

const GEVOEL := ["neutraal", "blij", "sip", "schrik", "denkt", "boos", "lacht"]
## Wie er in zijn slaap praat (aflevering 4) heeft een achtste gevoel, `slaap`: de kop van `neutraal`, ogen dicht, een klein mondje.
const SLAAP := ["gans@dons", "kangoeroe@bakker", "konijn@knol", "hond@postbode", "vos@schipper", "poes@dommel", "beer", "beer@wiel", "wasbeer", "olifant", "leeuw",
	"schaap", "schaap@dot", "konijn@schatzoeker", "poes@molenaar", "uil@sterrenkijker", "mol"]
## Per gevoel: hoeveel de kop zakt, wat de oren doen.
const STAND := {
	"neutraal": {"dy": 0, "oor": "rust"}, "blij": {"dy": -1, "oor": "perk"}, "sip": {"dy": 3, "oor": "hang"},
	"schrik": {"dy": -2, "oor": "perk"}, "denkt": {"dy": 0, "oor": "scheef"}, "boos": {"dy": 2, "oor": "plat"}, "lacht": {"dy": -2, "oor": "perk"},
}
## oog = [afstand tot het midden, rij, halve breedte, halve hoogte]; mond = [rij, halve breedte];
## hoed = [rij van de rand, halve breedte van de kop daar]; hals = [rij, halve breedte]; wang = [afstand, rij].
const MATEN := {
	"hond": {"oog": [13.0, 57.5, 4.5, 5.0], "mond": [72.0, 8.0], "hoed": [41.0, 23.0], "hals": [82.0, 21.0], "wang": [19.0, 66.0]},
	"poes": {"oog": [13.0, 58.0, 5.0, 5.5], "mond": [70.0, 6.0], "hoed": [42.0, 21.0], "hals": [82.0, 19.0], "wang": [19.0, 66.0]},
	"konijn": {"oog": [12.0, 58.0, 4.5, 5.5], "mond": [71.0, 6.0], "hoed": [42.0, 19.0], "hals": [82.0, 18.0], "wang": [17.0, 66.0]},
	"gans": {"oog": [11.0, 53.0, 3.5, 4.5], "mond": [66.0, 9.0], "hoed": [40.0, 17.0], "hals": [81.0, 14.0], "wang": [15.0, 61.0]},
	"vos": {"oog": [13.0, 57.0, 4.5, 5.0], "mond": [72.0, 7.0], "hoed": [41.0, 21.0], "hals": [82.0, 19.0], "wang": [20.0, 65.0]},
	"kangoeroe": {"oog": [13.0, 56.5, 4.5, 5.3], "mond": [74.0, 7.5], "hoed": [40.0, 20.0], "hals": [83.0, 19.0], "wang": [18.5, 66.0]},
	"egel": {"oog": [11.0, 61.0, 5.0, 6.0], "mond": [73.0, 5.0], "hoed": [42.0, 21.0], "hals": [83.0, 18.0], "wang": [16.5, 69.0]},
	"muis": {"oog": [11.5, 60.0, 5.0, 6.0], "mond": [73.0, 5.0], "hoed": [43.0, 18.0], "hals": [83.0, 16.0], "wang": [17.0, 68.0]},
	"vogel": {"oog": [12.0, 57.0, 5.0, 6.0], "mond": [68.0, 5.0], "hoed": [42.0, 21.0], "hals": [82.0, 18.0], "wang": [18.0, 66.0]},
	"uil": {"oog": [12.5, 56.0, 6.5, 7.0], "mond": [66.0, 4.0], "hoed": [37.0, 22.0], "hals": [80.0, 21.0], "wang": [20.0, 67.0]},
}

var d: Doek
var kind := ""
var C := {}
var gevoel := "neutraal"
var mond := 0
var dicht := false
var trek: Array = []
var oor := "rust"
var slaapt := false
var open_ := 0.0                             ## hoeveel pixels de mond open is

static func maak(kind_: String, o := {}) -> Image:
	var p := new()
	p.kind = kind_
	p.d = Doek.new()
	var vacht := str(o.get("vacht", ""))
	p.C = Gasten.palet(kind_, vacht)
	p.gevoel = str(o.get("gevoel", "neutraal"))
	p.mond = int(o.get("mond", 0))
	p.dicht = bool(o.get("dicht", false))
	p.trek = o.get("trek", [])
	p._in_slaap()
	p.oor = STAND[p.gevoel]["oor"]
	p.open_ = [0.0, 3.5, 7.0][p.mond]
	if p.gevoel == "lacht": p.open_ = [3.0, 6.0, 8.5][p.mond]
	if p.slaapt: p.open_ = [0.0, 1.8, 3.4][p.mond]
	p._bouw(Kleren.stukken(str(o.get("pak", ""))), float(STAND[p.gevoel]["dy"]))
	return p.d.beeld()

## Slapen is neutraal met de ogen dicht.
func _in_slaap() -> void:
	slaapt = gevoel == "slaap"
	if slaapt: gevoel = "neutraal"; dicht = true

static func gevoelens(wie: String) -> Array: return GEVOEL + ["slaap"] if wie in SLAAP else GEVOEL

func _bouw(kleren: Array, zak: float) -> void:
	var m: Dictionary = MATEN[kind]
	call("_lijf_" + kind if has_method("_lijf_" + kind) else "_lijf")
	Kleren.teken(d, self, m, kleren, "lijf")
	d.dy = roundf(zak * 0.35)
	Kleren.teken(d, self, m, kleren, "hals")
	d.dy = zak
	Kleren.teken(d, self, m, kleren, "achter")
	call("_" + kind, m)
	Kleren.teken(d, self, m, kleren, "hoed")
	if has_method("_na_" + kind): call("_na_" + kind, m)
	Kleren.teken(d, self, m, kleren, "voor")
	if gevoel == "denkt": _poot()

## Nadenken: een poot (of vleugel) tegen de kin.
func _poot() -> void:
	var kleur: Color = {"gans": C["b"], "uil": C["d"], "vogel": C["d"], "vos": C["e"], "egel": C["l"], "hond": C["l"], "kangoeroe": C.get("t", C["d"]), "muis": C["e"]}.get(kind, C["l"])
	d.dy = 0.0
	if kind in ["gans", "uil", "vogel"]:
		d.hoeken([[52, 82], [57, 80], [70, 97], [56, 97]], kleur, {"glad": 1, "rand": 0.6, "val": 1})
		for i in 2: d.lijn(56 + i * 4, 87 + i * 3, 59 + i * 4, 91 + i * 3, kleur.darkened(0.2))
		return
	d.hoeken([[53, 90], [66, 88], [70, 97], [55, 97]], C["b"] if kind != "egel" else C["l"], {"rand": 0.5, "rond": 3.0})
	d.bol(57, 86, 7.5, 6.0, kleur, {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(55 + i * 4, 82, 55 + i * 4, 84, kleur.darkened(0.28))

func heeft(t: String) -> bool: return t in trek

# ------------------------------------------------------------------- het lijf

func _lijf() -> void:
	d.bol(44, 118, 33, 42, C["b"], {"e": 2.5})
	d.bol(44, 114, 16, 32, C["l"], {"e": 2.4, "plat": 0.3})

func _lijf_gans() -> void:
	d.bol(44, 116, 34, 38, C["b"], {"e": 2.7})
	for s: float in [-1.0, 1.0]:
		d.lijn(44 + s * 25, 97, 44 + s * 27, 88, C["d"])
		d.lijn(44 + s * 30, 95, 44 + s * 32, 92, C["d"])
	d.hoeken([[34, 60], [54, 60], [55, 74], [61, 86], [58, 97], [30, 97], [27, 86], [33, 74]], C["b"], {"glad": 2, "rond": 5.0})

func _lijf_uil() -> void:
	d.bol(44, 108, 27, 36, C["b"], {"e": 2.4})
	d.bol(44, 110, 18, 32, C["l"], {"e": 2.4, "plat": 0.3})
	for r in 3:
		for i in 5:
			var x := 44 + (i - 2) * 8 + (4 if r % 2 else 0)
			d.boog(x, 85 + r * 5, 2.5, -2.0, (C["l"] as Color).lerp(C["d"], 0.55))
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 25, 102, 7, 22, C["d"], {"rand": 0.5})

func _lijf_vogel() -> void:
	d.bol(44, 114, 29, 38, C["b"], {"e": 2.4})
	d.bol(44, 112, 17, 31, C["l"], {"e": 2.4, "plat": 0.3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 26, 104, 7, 20, C["d"], {"rand": 0.5})

func _lijf_egel() -> void:
	_stekels(44, 104, 33, 30, 15, 0.0)
	d.bol(44, 112, 22, 30, C["l"], {"e": 2.4, "plat": 0.2})

func _lijf_muis() -> void:
	d.bol(44, 112, 22, 31, C["b"], {"e": 2.4})
	d.bol(44, 112, 13, 26, C["l"], {"e": 2.4, "plat": 0.3})

# ----------------------------------------------------------------- de koppen

func _hond(m: Dictionary) -> void:
	d.bol(44, 57, 27, 23, C["b"], {"e": 2.7, "val": 4})
	if heeft("vlek"): d.bol(57, 55, 10, 12, C["e"], {"op": true})
	if heeft("bles"): d.bol(44, 46, 5, 20, C["l"], {"op": true})
	_ogen(m)
	_snuit(44, 69, 15, 10, C["l"])
	_neus(44, 63.5, 5.5, 3.8, NEUS if not heeft("roze") else C["e"].lerp(BLOS, 0.6))
	_mond(m)

func _na_hond(_m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var o := {"e": 2.4, "rand": 0.6, "val": 1}
		var st := oor
		if st == "scheef": st = "perk" if s > 0 else "rust"
		match st:
			"perk": o["hoek"] = s * 24.0; d.bol(44 + s * 31, 43, 8, 15, C["e"], o)
			"hang": o["hoek"] = s * -4.0; d.bol(44 + s * 28, 65, 8, 18, C["e"], o)
			"plat": o["hoek"] = s * -38.0; d.bol(44 + s * 32, 50, 8, 15, C["e"], o)
			_: o["hoek"] = s * -9.0; d.bol(44 + s * 29, 55, 8.5, 17, C["e"], o)

func _poes(m: Dictionary) -> void:
	_puntoren(17, 40, 11, 21, C["b"], C["e"], C["b"])
	d.bol(44, 58, 27, 21, C["b"], {"e": 2.5, "val": 4})
	if heeft("vlek"): d.bol(57, 55, 11, 13, C["d"], {"op": true})
	if not heeft("effen"):
		d.hoeken([[42, 36], [46, 36], [45, 47], [43, 47]], C["d"], {"op": true})
		for s: float in [-1.0, 1.0]:
			d.hoeken([[44 + s * 6, 36], [44 + s * 10, 37], [44 + s * 7, 45]], C["d"], {"op": true})
			d.hoeken([[44 + s * 28, 60], [44 + s * 28, 63], [44 + s * 21, 62]], C["d"], {"op": true})
			d.hoeken([[44 + s * 28, 66], [44 + s * 28, 69], [44 + s * 21, 67]], C["d"], {"op": true})
	_ogen(m)
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 5.5, 69, 7.5, 6.5, C["l"], {"plat": 0.1})
	d.bol(44, 73, 8, 5, C["l"], {"plat": 0.1})
	_neus(44, 64.5, 3.5, 2.2, (C["e"] as Color).darkened(0.16))
	_mond(m)
	_snorharen(m)

func _konijn(m: Dictionary) -> void:
	_lange_oren()
	d.bol(44, 58, 24, 22, C["b"], {"e": 2.4, "val": 4})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 14, 68, 12, 9, C["b"], {"e": 2.3, "plat": 0.4})
	if heeft("vlek"): d.bol(56, 56, 9, 12, C["d"], {"op": true})
	if heeft("bles"): d.bol(44, 48, 5, 18, C["l"], {"op": true})
	_ogen(m)
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 5, 70, 7, 6, C["l"], {"plat": 0.1})
	_neus(44, 65.0, 3.2, 2.2, (C["e"] as Color).darkened(0.12))
	_mond(m)
	_snorharen(m)

func _na_konijn(_m: Dictionary) -> void:
	if oor in ["hang"]:
		for s: float in [-1.0, 1.0]:
			d.bol(44 + s * 25, 62, 7, 22, C["d"], {"hoek": s * -8.0, "rand": 0.5, "val": 1})
			d.bol(44 + s * 25.5, 64, 3.5, 16, C["e"], {"hoek": s * -8.0, "op": true, "plat": 0.4})

func _gans(m: Dictionary) -> void:
	d.bol(44, 53, 19, 18, C["b"], {"e": 2.3, "plat": 0.1})
	if heeft("vlek"): d.bol(44, 41, 15, 9, C["d"], {"op": true})
	if heeft("kuif") == false:
		for q in [[-3, 6, -20.0], [2, 7, 10.0]]: d.bol(44 + q[0], 34 - q[1] * 0.4, 2.2, 4.5, C["b"], {"hoek": q[2]})
	_ogen(m)
	_snavel(66.0, 14.0)

func _vos(m: Dictionary) -> void:
	_puntoren(17, 40, 12, 25, C["b"], C["l"], C["e"])
	# wangen met punten
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 18, 52], [44 + s * 31, 60], [44 + s * 27, 65], [44 + s * 29, 70], [44 + s * 20, 75], [44 + s * 8, 76]], C["l"], {"glad": 1, "val": 3, "rond": 3.0})
	d.bol(44, 57, 26, 21, C["b"], {"e": 2.5, "val": 3})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 3, 64], [44 + s * 12, 65.5], [44 + s * 28, 60], [44 + s * 30, 68], [44 + s * 20, 80], [44, 80]], C["l"], {"op": true, "glad": 1})
	if heeft("bles"): d.bol(44, 46, 4.5, 18, C["l"], {"op": true})
	_ogen(m)
	_snuit(44, 69, 12, 9, C["l"])
	_neus(44, 63.5, 4.6, 3.3, NEUS)
	_mond(m)

func _kangoeroe(m: Dictionary) -> void:
	if oor != "hang": _bladoren()
	d.bol(44, 55, 24, 21, C["b"], {"e": 2.4, "val": 4})
	# het lange gezicht: wangen die naar de snuit toe lopen
	d.bol(44, 67, 19, 14, C["b"], {"e": 2.3, "plat": 0.35, "val": 2})
	if heeft("vlek"): d.bol(56, 54, 9, 12, C["d"], {"op": true})
	if heeft("bles"): d.bol(44, 46, 4.5, 18, C["l"], {"op": true})
	_ogen(m)
	_snuit(44, 70.5, 14, 10, C["l"])
	d.hoeken([[39, 54], [49, 54], [51, 64], [44, 67], [37, 64]], C["b"], {"op": true, "glad": 1})      # de neusrug
	_neus(44, 65.0, 6.0, 4.0, NEUS)
	_mond(m)

func _na_kangoeroe(_m: Dictionary) -> void:
	if oor == "hang": _bladoren()

func _egel(m: Dictionary) -> void:
	_stekels(44, 54, 33, 31, 19, 0.0)
	_stekels(44, 53, 27, 25, 15, 0.21, 0.16)
	for s: float in [-1.0, 1.0]:
		var zy := {"perk": -3, "hang": 4, "plat": 3}.get(oor, 0) as int
		d.bol(44 + s * 20, 47 + zy, 6, 6, C["b"], {"rand": 0.4})
		d.bol(44 + s * 20, 47.5 + zy, 3.4, 3.6, C["e"], {"op": true, "plat": 0.5})
	# het gezicht: een lichte hartvorm onder een kuifje van stekels
	d.bol(44, 63, 22, 18, C["l"], {"e": 2.4, "val": 3})
	d.hoeken([[24, 57], [27, 47], [34, 43], [44, 41], [54, 43], [61, 47], [64, 57], [58, 51], [54, 55], [49, 49], [44, 54], [39, 49], [34, 55], [30, 51]], C["d"], {"rond": 3.0, "plat": 0.2})
	_ogen(m)
	d.bol(44, 70, 8, 5.5, C["l"], {"plat": 0.35, "e": 2.2})
	_neus(44, 66.0, 4.2, 3.4, NEUS)
	_mond(m)

func _muis(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var p: Array = {"perk": [22, 34, 15], "hang": [25, 47, 13], "plat": [25, 42, 13]}.get(oor, [23, 37, 15])
		if oor == "scheef" and s > 0: p = [22, 33, 15]
		d.bol(44 + s * p[0], p[1], p[2], p[2], C["b"], {"rand": 0.4})
		d.bol(44 + s * p[0], p[1] + 1, p[2] - 5, p[2] - 5, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 60, 23, 20, C["b"], {"e": 2.3, "val": 3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 13, 69, 11, 8, C["b"], {"e": 2.3, "plat": 0.5})
	_kuif(44, 41, C["b"])
	_ogen(m)
	d.bol(44, 71.5, 9, 6.5, C["l"], {"plat": 0.2})
	_neus(44, 67.0, 3.6, 2.8, (C["e"] as Color).darkened(0.14))
	_mond(m)
	_snorharen(m)

func _vogel(m: Dictionary) -> void:
	# het kuifje
	var op: Array = {"perk": [-14.0, 0.0, 12.0], "hang": [-60.0, -40.0, -18.0], "plat": [-46.0, -30.0, -12.0]}.get(oor, [-24.0, -6.0, 10.0])
	for i in 3: d.bol(44 + (i - 1) * 5 + sin(deg_to_rad(op[i])) * 7, 34 - cos(deg_to_rad(op[i])) * 7, 3.6, 9.5 - absf(i - 1) * 1.5, C["d"], {"hoek": op[i], "rand": 0.3})
	d.bol(44, 57, 26, 23, C["b"], {"e": 2.4, "val": 4})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 11, 69, 14, 11, C["l"], {"op": true, "e": 2.1})
	_ogen(m)
	var e: Color = C["e"]
	var y: float = m["mond"][0]
	var zak := open_ * 1.05 if gevoel != "schrik" else 2.5 + mond * 3.0
	if zak > 1.0:
		d.hoeken([[36, y], [52, y], [48, y + 3 + zak], [44, y + 4.5 + zak], [40, y + 3 + zak]], e.darkened(0.14), {"glad": 1, "rond": 2.0, "val": 1})
		d.stip(44, y + 0.5 + zak * 0.5, 5.0, 1.0 + zak * 0.5, MOND_D)
		if zak > 3.0: d.stip(44, y + 1.0 + zak * 0.85, 3.0, 1.0 + zak * 0.12, TONG)
	else: d.hoeken([[37, y + 1], [51, y + 1], [44, y + 5.5]], e.darkened(0.14), {"glad": 1, "rond": 2.0, "val": 1})
	d.hoeken([[44, y - 8], [50, y - 4], [54, y + 0.5], [48, y + 2.5], [44, y + 3], [40, y + 2.5], [34, y + 0.5], [38, y - 4]], e, {"glad": 1, "rond": 3.5, "val": 1})
	for s: float in [-1.0, 1.0]: d.px(int(43.5 + s * 2.5), int(y - 4 + d.dy), e.darkened(0.4))

func _uil(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var top: Array = {"perk": [30, 17], "hang": [33, 36], "plat": [36, 32]}.get(oor, [30, 21])
		if oor == "scheef" and s > 0: top = [28, 15]
		d.hoeken([[44 + s * 10, 36], [44 + s * top[0], top[1]], [44 + s * 28, 46]], C["d"], {"rond": 3.0, "glad": 1})
	d.bol(44, 56, 28, 24, C["b"], {"e": 2.5, "val": 4})
	# verenkroon: lichte streepjes op het voorhoofd
	for i in 3:
		for s: float in ([-1.0, 1.0] if i > 0 else [1.0]): d.boog(44 + s * i * 6, 37 + i * 1.5, 2.0, -2.0, C["d"])
	# het gezicht: twee lichte schijven
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 12, 57, 14, 15, C["l"], {"e": 2.1, "plat": 0.25, "rand": 0.35})
	d.hoeken([[38, 39], [50, 39], [44, 53]], C["b"], {"op": true, "glad": 1})
	_ogen(m)
	_uilsnavel(m)

# ------------------------------------------------------------ oren en aanhang

func _puntoren(x: float, y: float, half_: float, hoog: float, kleur: Color, hart: Color, top: Color) -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor
		if st == "scheef": st = "perk" if s > 0 else "rust"
		var p: Array
		match st:
			"perk": p = [[x - half_, y + 8], [x + 1, y - hoog - 2], [x + half_, y + 14]]
			"hang": p = [[x - half_, y + 3], [x + 19, y + 3], [x + half_ - 2, y + 20]]
			"plat": p = [[x - half_, y + 5], [x + 14, y - hoog * 0.35], [x + half_, y + 17]]
			_: p = [[x - half_, y + 8], [x + 3, y - hoog], [x + half_, y + 14]]
		var q: Array = []
		for r in p: q.append([44 + s * r[0], r[1]])
		d.hoeken([q[0], q[1], q[1], q[2]], kleur, {"glad": 1, "rond": 3.0})
		var mid := Vector2((q[0][0] + q[1][0] + q[2][0]) / 3.0, (q[0][1] + q[1][1] + q[2][1]) / 3.0)
		var bin: Array = []
		for r in q: bin.append([lerpf(mid.x, r[0], 0.62), lerpf(mid.y + 2, r[1], 0.62)])
		d.hoeken(bin, hart, {"glad": 1, "op": true, "rond": 3.0})
		if top != kleur:
			var t: Array = []
			for r in [q[0], q[2]]: t.append([lerpf(q[1][0], r[0], 0.42), lerpf(q[1][1], r[1], 0.42)])
			d.hoeken([q[1], t[0], t[1]], top, {"op": true})

func _lange_oren() -> void:
	if oor == "hang": return
	for s: float in [-1.0, 1.0]:
		var st := oor
		if st == "scheef": st = "rust" if s < 0 else "knak"
		match st:
			"plat":
				d.bol(44 + s * 25, 38, 7, 20, C["d"], {"hoek": s * 52.0, "rand": 0.4})
				d.bol(44 + s * 25, 38, 3.4, 15, C["e"], {"hoek": s * 52.0, "op": true, "plat": 0.4})
			"knak":
				d.bol(44 + s * 11, 28, 7, 16, C["d"], {"hoek": s * 6.0})
				d.bol(44 + s * 11, 28, 3.6, 13, C["e"], {"hoek": s * 6.0, "op": true, "plat": 0.4})
				d.bol(44 + s * 19, 17, 6, 12, C["d"], {"hoek": s * 112.0, "rand": 0.6, "val": 2})
			_:
				var r := 7.0 if st == "rust" else 3.0
				var yy := 25.0 if st == "rust" else 26.0
				d.bol(44 + s * (12 + r * 0.2), yy, 7, 22 if st == "rust" else 21, C["d"], {"hoek": s * r})
				d.bol(44 + s * (12 + r * 0.2), yy + 1, 3.6, 17, C["e"], {"hoek": s * r, "op": true, "plat": 0.4})

## De oren van de kangoeroe: grote bladen die schuin opzij staan (die van het konijn staan rechtop en zijn smal).
func _bladoren() -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor
		if st == "scheef": st = "perk" if s > 0 else "plat"
		var q: Array = {"perk": [19.0, 27.0, 24.0, 19.5], "hang": [29.0, 47.0, 116.0, 17.5], "plat": [27.0, 38.0, 66.0, 18.0]}.get(st, [21.0, 29.0, 34.0, 19.5])
		var h := deg_to_rad(q[2])
		var as_ := Vector2(s * sin(h), -cos(h))
		var dw := Vector2(-as_.y, as_.x)
		for laag in 2:                       # het blad, en het roze hart
			var f := 1.0 if laag == 0 else 0.66
			var p: Array = []
			for i in 16:
				var a := TAU * i / 16.0
				var t := cos(a)
				var w: Vector2 = Vector2(44 + s * q[0], q[1]) + as_ * (t * q[3] * f - laag * 1.0) + dw * (sin(a) * 9.6 * f * (1.0 - 0.30 * t))
				p.append([w.x, w.y])
			if laag == 0: d.hoeken(p, C["d"], {"rond": 4.0, "rand": 0.4, "val": 1})
			else: d.hoeken(p, C["e"], {"op": true, "rond": 3.0, "plat": 0.4})

## Een krans van stekels: puntjes rondom een ovaal.
func _stekels(cx: float, cy: float, rx: float, ry: float, n: int, draai: float, licht := 0.0) -> void:
	var p: Array = []
	for i in n * 2:
		var a := TAU * (i + 0.5) / (n * 2) + draai
		var f := 1.0 if i % 2 == 0 else 0.80
		p.append([cx + cos(a) * rx * f, cy + sin(a) * ry * f])
	d.hoeken(p, (C["b"] as Color).lightened(licht) if licht > 0.0 else C["b"], {"rond": 5.0, "rand": 0.35})

func _kuif(x: float, y: float, kleur: Color) -> void:
	for q in [[-3, 0, -24.0], [2, -1, 16.0]]: d.bol(x + q[0], y + q[1], 2.4, 5, kleur, {"hoek": q[2]})

func _snorharen(m: Dictionary) -> void:
	var k := (C["b"] as Color).darkened(0.32)
	var y: float = m["mond"][0] - 2.0
	for s: float in [-1.0, 1.0]:
		var x0 := 44 + s * 14 - (1 if s < 0 else 0)
		d.lijn(x0, y - 1, x0 + s * 9, y - 2.5, k)
		d.lijn(x0, y + 2, x0 + s * 8, y + 3.0, k)

# ------------------------------------------------------------------- gezicht

func _snuit(x: float, y: float, rx: float, ry: float, kleur: Color) -> void:
	if open_ > 2.0: d.bol(x, y + ry * 0.45 + open_ * 0.45, rx * 0.62, ry * 0.62, kleur, {"e": 2.3, "plat": 0.1})
	d.bol(x, y, rx, ry, kleur, {"e": 2.4, "plat": 0.05})

func _neus(x: float, y: float, rx: float, ry: float, kleur: Color) -> void:
	d.stip(x, y, rx, ry, kleur)
	d.lijn(x, y - ry + 1, x + rx * 0.45, y - ry + 1, kleur.lightened(0.38))

func _ogen(m: Dictionary) -> void:
	var q: Array = m["oog"]
	var w: Array = m["wang"]
	if gevoel in ["blij", "lacht", "boos"] or kind in ["egel", "muis", "uil", "vogel"] or heeft("blos"):
		for s: float in [-1.0, 1.0]:
			var bl := BLOS.lerp(C["b"], 0.12)
			d.stip(44 + s * w[0], w[1], 4.0, 2.2, bl)
	if heeft("sproet"):
		for s: float in [-1.0, 1.0]:
			for p in [[0, -1], [3, 0], [1, 2]]: d.px(int(43.5 + s * (w[0] - 3 + p[0])), int(w[1] + d.dy + p[1]), (C["d"] as Color).darkened(0.12))
	if kind == "uil":
		_uilogen(q)
	else:
		for s: float in [-1.0, 1.0]: _oog(44 + s * q[0], q[1], q[2], q[3], s)
	_wenkbrauwen(q)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if dicht and gevoel != "lacht":
		d.boog(x, y + 1, rx * 1.05, -2.0, OOG, 2)
		return
	var lid := (C["b"] as Color).darkened(0.14)
	if kind == "egel": lid = (C["l"] as Color).darkened(0.12)
	match gevoel:
		"lacht":
			d.boog(x, y + 2, rx * 1.15, 5.0, OOG, 2)
		"schrik":
			d.stip(x, y, rx + 2.0, ry + 2.0, OOG)
			d.stip(x, y, rx + 1.0, ry + 1.0, WIT)
			d.stip(x, y + 0.5, rx * 0.5, ry * 0.5, OOG)
			d.px(int(x), int(y - 1 + d.dy), GLANS)
		"sip":
			d.stip(x, y, rx, ry, OOG)
			d.stip(x + 1.5, y - 0.5, 1.4, 1.4, GLANS)
			d.stip(x - 1.0, y + ry - 2.2, rx * 0.4, 1.0, OOG.lerp(Color("#9CC4E8"), 0.45))
			_ooglid(x, y, rx, ry, s, -ry * 0.55, 2.2, lid)
		"boos":
			d.stip(x, y, rx, ry, OOG)
			d.stip(x + 1.5, y, 1.4, 1.4, GLANS)
			_ooglid(x, y, rx, ry, s, -ry * 0.5, -1.6, lid)
		"denkt":
			# het oog kijkt schuin omhoog: het wit komt links onder te zien
			d.stip(x, y, rx + 0.6, ry + 0.6, OOG)
			d.stip(x, y, rx - 0.4, ry - 0.4, WIT)
			d.stip(x + 1.0, y - 1.2, rx - 0.9, ry - 1.4, OOG)
			d.stip(x + 2.0, y - 2.6, 1.2, 1.2, GLANS)
		"blij":
			d.stip(x, y, rx + 0.5, ry + 0.5, OOG)
			d.stip(x + 1.6, y - ry * 0.36, 2.0, 2.0, GLANS)
			d.stip(x - 1.6, y + ry * 0.42, 1.1, 1.1, GLANS)
			# opgetrokken wangetje: het oog lacht mee
			d.boog(x, y + ry + 1.0, rx * 1.1, 1.6, _onder(), 1)
		_:
			d.stip(x, y, rx, ry, OOG)
			d.stip(x + 1.5, y - ry * 0.36, 1.7, 1.7, GLANS)
			d.px(int(x - rx * 0.4), int(y + ry * 0.45 + d.dy), OOG.lightened(0.35))
			if heeft("slaperig"): _ooglid(x, y, rx, ry, s, -ry * 0.12, 0.8, lid)
	if heeft("wimper") and gevoel != "lacht":
		var bx := x + s * rx
		d.lijn(bx, y - ry * 0.5, bx + s * 2.5, y - ry * 0.5 - 2.5, OOG)
		d.lijn(bx + s * 0.5, y, bx + s * 3.0, y - 1.0, OOG)

func _onder() -> Color:
	return C["l"] if kind == "egel" else C["b"]

## Een ooglid: alles boven de lijn y + af (aan de buitenkant `scheef` lager of hoger) krijgt de kleur van de vacht.
func _ooglid(x: float, y: float, rx: float, ry: float, s: float, af: float, scheef: float, kleur: Color) -> void:
	for ix in range(floori(x - rx - 0.5), ceili(x + rx + 0.5)):
		var t := (ix + 0.5 - x) / rx * s
		var grens := y + af + scheef * t * 0.8
		for iy in range(floori(y - ry - 0.5), ceili(y + ry)):
			var in_oog := pow((ix + 0.5 - x) / rx, 2) + pow((iy + 0.5 - y) / ry, 2) <= 1.05
			if not in_oog: continue
			if iy + 0.5 < grens - 1.0: d.px(ix, iy + int(d.dy), kleur)
			elif iy + 0.5 < grens: d.px(ix, iy + int(d.dy), OOG.lerp(kleur, 0.25))

func _wenkbrauwen(q: Array) -> void:
	var zwaar := heeft("wenkbrauw")
	var kleur := (C["d"] as Color).darkened(0.28)
	if kind == "egel": kleur = (C["d"] as Color).darkened(0.1)
	if heeft("grijs"): kleur = Color("#F4F1EC")
	var dik := 3 if zwaar else 2
	var b: float = float(q[2]) * (1.25 if zwaar else 1.0)
	for s: float in [-1.0, 1.0]:
		var x: float = 44 + s * q[0]
		var y: float = q[1] - q[3]
		# [hoogte, scheef]: scheef > 0 = binnenkant hoog (zielig), < 0 = binnenkant laag (boos)
		var st: Array
		match gevoel:
			"sip": st = [-5.0, 3.0]
			"schrik": st = [-6.5, 1.0]
			"boos": st = [-2.5, -3.0]
			"denkt": st = [-6.5, 0.5] if s > 0 else [-3.5, 0.5]
			"lacht": st = [-3.5, 0.5] if zwaar else []
			"blij": st = [-5.0, 0.5] if zwaar else []
			_: st = [-4.0, 0.0] if zwaar else []
		if st.is_empty(): continue
		var bx := x - (0.5 if s < 0 else 0.5)
		d.lijn(bx - s * b, y + st[0] - st[1] * 0.5, bx + s * b, y + st[0] + st[1] * 0.5, kleur, dik)

func _mondkleur() -> Color:
	return (C["l"] as Color).lerp(NEUS, 0.85)

## Baard, achter de mond: witte krullen langs de wangen en onder de kin.
func _baard(y: float) -> void:
	var wit := Color("#FBF7F0")
	var zak := open_ * 0.35
	for s: float in [-1.0, 1.0]:
		for q in [[23, -3, 5.0], [20, 5, 6.5], [13, 11 + zak, 7.0]]: d.bol(44 + s * q[0], y + q[1], q[2], q[2], wit, {"rand": 0.2})
	d.bol(44, y + 13 + zak, 9, 8, wit, {"rand": 0.2, "val": 1})
	d.bol(44, y + 3 + zak * 0.5, 19, 9, wit, {"e": 2.4})
	for s: float in [-1.0, 1.0]:
		d.lijn(44 + s * 9, y + 13, 44 + s * 11, y + 17, wit.darkened(0.14))
		d.lijn(44 + s * 17, y + 5, 44 + s * 19, y + 9, wit.darkened(0.14))

## Snor: twee lobben onder de neus, over de bovenlip heen; de mond blijft eronder te zien.
func _snor(y: float, krul: bool) -> void:
	var kl: Color = Color("#FBF7F0") if heeft("grijs") or heeft("baard") else (C["e"] as Color).darkened(0.42)
	if C["b"].get_luminance() < 0.45 and not heeft("grijs"): kl = Color("#E9E2DC")
	if kind == "kangoeroe" and not heeft("grijs"): kl = Color("#5E463E")
	for s: float in [-1.0, 1.0]:
		if krul:
			d.hoeken([[44, y - 3], [44 + s * 9, y - 3.5], [44 + s * 16, y - 1], [44 + s * 20, y - 6], [44 + s * 21, y - 2], [44 + s * 17, y + 2.5], [44 + s * 8, y + 1.5], [44, y + 0.5]], kl, {"glad": 1, "rand": 0.3, "rond": 2.0})
			d.bol(44 + s * 19, y - 6, 2.2, 2.2, kl, {"rand": 0.3})
		else: d.bol(44 + s * 6.5, y - 1.0, 8.0, 3.4, kl, {"hoek": s * 14.0, "rand": 0.3})

func _mond(m: Dictionary) -> void:
	var laag := 3.0 if heeft("snor") or heeft("krulsnor") else 0.0
	if heeft("baard"): _baard(m["mond"][0])
	_mond_zelf(m, laag)
	if laag > 0.0: _snor(m["mond"][0], heeft("krulsnor"))

func _mond_zelf(m: Dictionary, laag: float) -> void:
	var x := 44.0
	var y: float = m["mond"][0] + laag
	var b: float = m["mond"][1]
	var k := _mondkleur()
	if kind in ["hond", "vos", "poes", "konijn", "muis", "kangoeroe"] and gevoel != "schrik":
		var van: float = {"hond": 67.0, "vos": 66.5, "poes": 66.5, "konijn": 67.0, "muis": 69.5, "kangoeroe": 69.0}[kind]
		d.lijn(43.2, van, 43.2, y, k)
		d.lijn(44.2, van, 44.2, y, k)
	match gevoel if not slaapt else "slaap":
		"slaap":
			if mond == 0: d.boog(x, y + 0.5, 3.0, -1.4, k)
			else: d.stip(x, y + 1.6, 1.8 + mond * 0.6, 1.0 + mond * 0.9, MOND_D)
		"schrik":
			d.stip(x, y + 1.5 + mond * 0.8, 3.0 + mond, 2.5 + mond * 1.6, MOND_D)
			if mond > 0: d.stip(x, y + 3.0 + mond * 1.8, 1.5 + mond, 1.0 + mond * 0.4, TONG)
		"sip":
			if mond == 0: d.boog(x, y + 3, b * 0.75, 2.6, k, 2)
			else:
				d.stip(x, y + open_ * 0.5 + 0.5, b * 0.62, open_ * 0.55 + 0.6, MOND_D)
				d.stip(x, y + open_ * 0.95, b * 0.42, open_ * 0.24, TONG)
		"boos":
			if mond == 0:
				d.boog(x, y + 2, b * 0.62, 1.6, k, 2)
			else:
				d.stip(x, y + open_ * 0.45 + 0.5, b * 0.8, open_ * 0.5 + 0.4, MOND_D)
				d.stip(x, y + open_ * 0.85, b * 0.5, open_ * 0.22, TONG)
		"denkt":
			if mond == 0:
				d.lijn(x - 1, y + 2, x + b * 0.5, y + 1, k, 2)
				d.px(int(x + b * 0.5 + 1), int(y + d.dy), k)
			else: _lach(x + 1.5, y, b * 0.5, open_ * 0.8)
		"blij":
			if mond == 0:
				d.boog(x, y - 1, b, -4.2, k, 2)
			else: _lach(x, y - 1, b, open_ + 1.5)
		"lacht": _lach(x, y - 2, b * 1.15, open_ + 2.0)
		_:
			if mond == 0:
				if kind in ["poes", "konijn", "muis"]:
					for s: float in [-1.0, 1.0]: d.boog(x + s * b * 0.45, y, b * 0.45, -2.0, k)
				else: d.boog(x, y, b * 0.7, -2.5, k, 1)
			else: _lach(x, y, b * 0.75, open_)
	if (kind in ["konijn", "muis"] or heeft("tand")) and not (gevoel in ["schrik", "sip", "boos"]) and (mond > 0 or gevoel == "lacht"):
		var ty := int(y + d.dy + (-1 if gevoel == "blij" else (-2 if gevoel == "lacht" else (1 if gevoel in ["sip", "boos"] else 0))))
		for iy in 2 + mond / 2:
			for ix in 4:
				if ix != 1 or iy == 0 or kind == "muis" : d.px(42 + ix, ty + iy, WIT)
	if kind == "konijn" and heeft("tand") and gevoel != "schrik":          # Kluit: twee grote tanden, ook met zijn mond dicht
		var ty := int(y + d.dy + (1 if mond == 0 and gevoel != "lacht" else (-1 if gevoel in ["blij", "lacht"] else 0)))
		for iy in 4:
			for ix in 7:
				d.px(41 + ix, ty + iy, Color("#B9A9B4") if ix == 3 or iy == 3 else WIT)
	if kind == "hond" and heeft("tong") and mond == 0 and gevoel in ["neutraal", "blij"]:
		d.bol(44 + 2, y + 3.5, 2.6, 4.0, TONG, {"toon": Doek.VLAK})

func _lach(x: float, y: float, half_: float, hoog: float) -> void:
	d.stip(x, y, half_, hoog, MOND_D, 0.0)
	for iy in range(int(y + hoog * 0.55), int(y + hoog)):
		for ix in range(floori(x - half_ * 0.62), ceili(x + half_ * 0.62)):
			var t := (ix + 0.5 - x) / (half_ * 0.62)
			var ry := y + hoog * 0.55 + (t * t) * hoog * 0.25
			var u := (ix + 0.5 - x) / half_
			var v := (iy + 0.5 - y) / hoog
			if iy + 0.5 > ry and u * u + v * v <= 0.92: d.px(ix, iy + int(d.dy), TONG)

## De snavel van de gans: boven en onder, met een duidelijke mond ertussen.
func _snavel(y: float, half_: float) -> void:
	var e: Color = C["e"]
	var zak := open_ * 1.15
	if gevoel == "schrik": zak = 2.0 + mond * 4.0
	if zak > 1.0:
		d.bol(44, y + zak * 0.75, half_ * 0.74, 3.0 + zak * 0.55, e.darkened(0.12), {"e": 2.4, "val": 2})
		d.stip(44, y + zak * 0.55, half_ * 0.6, 1.5 + zak * 0.5, MOND_D)
		if zak > 3.0: d.stip(44, y + zak * 0.95, half_ * 0.4, 1.0 + zak * 0.16, TONG)
	else:
		d.bol(44, y + 2.5, half_ * 0.72, 3.6, e.darkened(0.12), {"e": 2.4, "val": 2})
	# de bovensnavel: breed, met een lichte rug
	d.bol(44, y - 1.5, half_, 5.6, e, {"e": 2.3, "val": 1})
	d.bol(44, y - 5.5, half_ * 0.45, 5.0, e, {"e": 2.0, "plat": 0.2})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 4.0, y - 4.0, 1.0, 1.4, e.darkened(0.4))
	var k := e.darkened(0.38)
	if zak <= 1.0:
		match gevoel:
			"sip": d.boog(44, y + 3.0, half_ * 0.8, 3.0, k)
			"boos": d.boog(44, y + 2.0, half_ * 0.7, 1.5, k, 2)
			"denkt": d.lijn(38, y + 2, 52, y, k)
			"blij": d.boog(44, y - 0.5, half_ * 0.92, -3.4, k)
			_: d.boog(44, y + 0.5, half_ * 0.85, -2.0, k)

func _uilogen(q: Array) -> void:
	var iris: Color = C.get("i", Color("#F2B84B"))
	for s: float in [-1.0, 1.0]:
		var x: float = 44 + s * q[0]
		var y: float = q[1]
		if dicht or gevoel == "lacht":
			if gevoel == "lacht": d.boog(x, y + 2, 6.5, 6.0, OOG, 2)
			else: d.boog(x, y + 1, 6.0, -3.0, OOG, 2)
			continue
		var r := 8.0 if gevoel != "schrik" else 9.0
		d.stip(x, y, r, r, iris.darkened(0.3))
		d.stip(x, y, r - 1, r - 1, iris)
		var pr: float = {"schrik": 3.2, "blij": 6.6, "sip": 5.6, "denkt": 5.0}.get(gevoel, 5.9)
		var ox := 1.8 if gevoel == "denkt" else 0.0
		var oy := -2.2 if gevoel == "denkt" else 0.0
		d.stip(x + ox, y + oy, pr, pr, OOG)
		d.stip(x + ox + 2.0, y + oy - 2.0, 1.9, 1.9, GLANS)
		if pr > 4.0: d.stip(x + ox - 2.0, y + oy + 2.2, 1.0, 1.0, GLANS)
		var lid := (C["b"] as Color).darkened(0.08)
		match gevoel:
			"sip": _ooglid(x, y, r, r, s, -r * 0.5, 3.0, lid)
			"boos": _ooglid(x, y, r, r, s, -r * 0.35, -4.0, lid)

func _uilsnavel(m: Dictionary) -> void:
	var e: Color = C["e"]
	var y: float = m["mond"][0]
	var zak := open_ * 0.95 if gevoel != "schrik" else 2.0 + mond * 2.5
	if zak > 1.0:
		d.hoeken([[39.5, y + 1], [48.5, y + 1], [46.5, y + 4 + zak], [44, y + 5.5 + zak], [41.5, y + 4 + zak]], e.darkened(0.14), {"rond": 2.0})
		d.stip(44, y + 1.5 + zak * 0.5, 3.2, 1.0 + zak * 0.5, MOND_D)
		if zak > 3.0: d.stip(44, y + 2.0 + zak * 0.85, 2.0, 1.2, TONG)
	d.hoeken([[44, y - 6], [49.5, y - 1], [47, y + 2.5], [44, y + 5 if zak <= 1.0 else y + 3.5], [41, y + 2.5], [38.5, y - 1]], e, {"glad": 1, "rond": 3.0, "val": 1})
