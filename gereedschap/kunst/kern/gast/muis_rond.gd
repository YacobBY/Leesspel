# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## KOMMA, DE MUIS, het maatje van de speler. Rechtop op twee roze voetjes: een grote kop met twee ronde oren, een geel sjaaltje, een
## knapzakje op zijn rug, een potlood achter zijn oor en een staartje dat krult als een komma. Dezelfde muis als op zijn portret
## (kern/portret.gd, _muis). Getekend met gladde vormen, zie kern/dier_rond.gd; ogen, neus, mond, blos en snorharen zijn losse pixels.
##
## Van voren draait hij zijn kop naar de kijker toe en van achteren van hem af (`achter`): zo zijn zijn oren van alle kanten twee schijven.
## Zijn eigen houdingen staan in DOE; wat daar niet staat volgt uit de houding zelf (POSE in gasten.gd).

const GEEL := Color("#F4CB58")
const GEEL_D := Color("#D9AC48")
const LEER := Color("#A8714A")
const LEER_L := Color("#C98A5C")
const ROZE_D := Color("#D98E9F")
const OOR_A := Color("#AFA1B2")

## heup [vooruit, omhoog]; schuin: het lijf voorover; kop [vooruit, omhoog], knik, draai (erbij), scheef: van de kop; ver en dicht: de armen,
## elk [elleboog x y z, hand x y z] vanaf de schouder, z = naar buiten; voetv en voetd [vooruit, omhoog, tenen omhoog]; op: van de vloer.
const STIL := {"heup": [0.0, 3.9], "schuin": 0.02, "zij": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "op": 0.0,
	"ver": [0.6, -2.2, 1.5, 2.2, -3.6, 0.6], "dicht": [-0.6, -1.6, 3.4, 1.2, -3.3, 1.5], "staart": 99.0, "neig": 0.30, "voetv": [0.0, 0.0, 0.0], "voetd": [0.0, 0.0, 0.0]}
const DOE := {
	"kijk": {"knik": -0.10, "draai": -0.12, "scheef": 0.16, "kop": [0.4, 0.5], "ver": [1.8, 0.4, 2.2, 4.6, 2.2, 0.6]},
	"kwispelA": {"zij": 0.04, "scheef": 0.08},
	"kwispelB": {"zij": -0.04, "scheef": -0.08, "op": 0.5},
	"praatA": {"knik": -0.10, "kop": [0.3, 0.4], "ver": [1.6, -0.6, 2.4, 4.4, 1.6, 2.4]},
	"praatB": {"knik": 0.04, "ver": [1.8, -1.6, 2.0, 4.8, -1.2, 2.2]},
	"wijs": {"schuin": 0.10, "knik": -0.04, "ver": [3.2, 0.2, 1.6, 8.6, 1.8, 2.0]},
	"wuifA": {"zij": 0.05, "scheef": 0.12, "knik": -0.05, "dicht": [0.6, 0.4, 4.0, 1.0, 5.0, 7.0], "staart": -3.6},
	"wuifB": {"zij": 0.05, "scheef": 0.12, "knik": -0.05, "dicht": [0.6, 0.0, 4.0, 1.4, 2.8, 8.2], "staart": -3.6},
	"blijA": {"knik": -0.12, "ver": [1.8, -1.4, 2.0, 3.0, 1.6, 2.6], "dicht": [1.8, -1.4, 2.0, 3.0, 1.6, 2.6]},
	"blijB": {"knik": -0.16, "op": 1.2, "ver": [1.0, -0.8, 3.0, 1.8, 1.6, 5.0], "dicht": [1.0, -0.8, 3.0, 1.8, 1.6, 5.0], "voetd": [0.0, 0.0, -0.5], "voetv": [0.0, 0.0, -0.5]},
	"juichA": {"knik": -0.20, "op": 4.2, "ver": [0.6, 0.8, 4.0, 0.8, 5.4, 7.2], "dicht": [0.6, 0.8, 4.0, 0.8, 5.4, 7.2], "voetd": [-1.6, 0.6, -0.7], "voetv": [1.2, 0.2, 0.3], "staart": -3.0},
	"juichB": {"knik": -0.12, "zij": -0.05, "ver": [0.6, 0.0, 3.8, 1.4, 2.6, 7.2], "dicht": [0.6, 0.0, 3.8, 1.4, 2.6, 7.2], "staart": -3.0},
	"schrikA": {"schuin": -0.16, "knik": -0.06, "op": 3.4, "ver": [0.8, -0.2, 3.8, 1.8, 2.2, 6.4], "dicht": [0.8, -0.2, 3.8, 1.8, 2.2, 6.4], "voetd": [1.6, 0.6, 0.5], "voetv": [-1.2, 0.0, 0.5]},
	"schrikB": {"schuin": -0.20, "knik": 0.0, "ver": [2.4, -1.0, 1.6, 4.0, 1.6, 0.4], "dicht": [2.4, -1.0, 1.6, 4.0, 1.6, 0.4], "voetd": [0.8, 0.0, 0.0], "voetv": [-0.8, 0.0, 0.0]},
	"sip": {"schuin": 0.12, "knik": 0.26, "kop": [0.5, -1.2], "ver": [0.8, -2.4, 0.5, 1.4, -4.8, 0.4], "dicht": [0.8, -2.4, 0.5, 1.4, -4.8, 0.4]},
	"loopA": {"schuin": 0.12, "zij": 0.05, "voetv": [2.6, 0.8, 0.5], "voetd": [-2.2, 0.0, -0.3], "ver": [-1.4, -2.0, 1.6, -2.0, -3.8, 1.6], "dicht": [1.6, -1.8, 1.8, 3.8, -2.0, 1.0]},
	"loopM": {"schuin": 0.10, "op": 0.7, "voetv": [0.2, 0.8, 0.0], "voetd": [0.0, -0.7, 0.0]},
	"loopB": {"schuin": 0.12, "zij": -0.05, "voetv": [-2.2, 0.0, -0.3], "voetd": [2.6, 0.8, 0.5], "ver": [1.6, -1.8, 1.8, 3.8, -2.0, 1.0], "dicht": [-1.4, -2.0, 1.6, -2.0, -3.8, 1.6]},
	"sjokA": {"schuin": 0.18, "knik": 0.26, "kop": [0.7, -1.4], "voetv": [1.6, 0.0, 0.0], "voetd": [-1.4, 0.0, 0.0], "ver": [0.8, -2.4, 0.5, 1.6, -4.8, 0.4], "dicht": [0.8, -2.4, 0.5, 1.6, -4.8, 0.4]},
	"sjokB": {"schuin": 0.18, "knik": 0.26, "kop": [0.7, -1.8], "voetv": [-1.4, 0.0, 0.0], "voetd": [1.6, 0.0, 0.0], "ver": [0.8, -2.4, 0.5, 1.6, -4.8, 0.4], "dicht": [0.8, -2.4, 0.5, 1.6, -4.8, 0.4]},
	"zit": {"heup": [-1.2, 3.2], "schuin": -0.05, "ver": [1.6, -2.0, 1.4, 3.6, -3.4, 0.8], "dicht": [1.6, -2.0, 1.4, 3.6, -3.4, 0.8]},
	"snuif": {"heup": [-4.6, 4.2], "schuin": 0.95, "knik": -0.62, "kop": [2.9, -0.9], "ver": [1.2, -1.6, 1.6, 4.0, -2.6, 1.4], "dicht": [1.2, -1.6, 1.6, 4.0, -2.6, 1.4]},
}
const MAND := [1.4, -2.2, 1.8, 4.2, -3.2, 0.7]       ## twee handen om het hengsel

func gegevens() -> Dictionary: return {"kleuren": Gasten.palet("muis"), "ogen": "groot", "staat": "twee"}

func _begin(naam: String) -> Dictionary:
	for q in [["draagtA", "loopA"], ["draagtB", "loopB"], ["draagtM", "loopM"], ["sjouwA", "loopA"], ["sjouwB", "loopB"], ["sjouwM", "loopM"]]:
		if q[0] == naam: return STIL.merged(DOE[q[1]], true)
	var s := STIL.merged(DOE.get(naam, {}), true)
	if achter and naam in ["wijs", "kijk", "praatA", "praatB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)      # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	if p["lig"]: _ligt()
	else: _staat()

static func _v(l: Array, van := 0, kant := 1.0) -> Vector3: return Vector3(l[van], l[van + 1], l[van + 2] * kant)

func _staat() -> void:
	var s := doet
	var last: bool = p.get("last", 0) > 0
	var mand: bool = p.get("mand", 0) > 0
	var heup := Vector3(s["heup"][0], s["heup"][1] + s["op"], 0)
	_benen(heup, s)
	_staart(heup)
	var LIJF := _stelsel(heup, float(s["schuin"]) + (0.16 if last else 0.0), 0.0, s["zij"])
	_T = LIJF
	_romp()
	_sjaal(Vector3(0.3, 5.3, 0))
	if last: _bundel(Vector3(-4.6, 4.4, 0))
	else: _knapzak(Vector3(-3.0, 2.6, 0))
	for kant: float in [-1.0, 1.0]:
		var a: Array = MAND if mand else (s["ver"] if kant < 0.0 else s["dicht"])
		if last: a = [1.4, -1.2, 1.4, 1.6, 0.8, 0.2]
		_arm(Vector3(0.4, 3.9, kant * 2.3), _v(a, 0, kant), _v(a, 3, kant), "arm%d" % kant)
	if mand: _mandje(Vector3(5.2, 0.2, 0))
	_wijs("rug", Vector3(-4.0, 6.0, 0))
	var kop := Vector3(0.5 + s["kop"][0], 9.8 + s["kop"][1], 0)
	_kop(LIJF * _stelsel(kop, s["knik"], (0.52 if not achter else -0.52) + s["draai"] * (1.0 if not achter else -1.0), float(s["scheef"]) - s["zij"]))
	_T = LIJF
	_wijs("bek", Vector3(5.6, 1.0, 0))       # wat hij draagt houdt hij in zijn pootjes

func _romp() -> void:
	_bol(Vector3(0, 0, 0), Vector3(3.4, 3.5, 3.6), C["b"], "lijf")
	_bol(Vector3(0.2, 3.4, 0), Vector3(2.6, 2.8, 2.8), C["b"], "lijf", 2.0)
	_kleur(Vector3(2.8, 0.4, 0), Vector3(2.4, 4.0, 2.4), C["l"], "lijf")

func _benen(heup: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		var q: Array = s["voetv"] if kant < 0.0 else s["voetd"]
		var m := Vector3(1.2 + q[0], 0.9 + q[1] + s["op"], kant * 2.1)
		var teen := float(q[2])
		if p["zit"]:
			m = Vector3(heup.x + 4.8, 1.7, kant * 2.7)
			teen = 1.05
		_staf(Vector3(heup.x + 0.2, heup.y - 1.6, kant * 1.9), Vector3(m.x - 0.8, m.y + 0.5, m.z), 1.6, 1.2, C["b"], g)
		_T = _stelsel(m, -teen, 0.12 * kant)
		_bol(Vector3(0.6, 0, 0), Vector3(2.5, 0.95, 1.35), C["e"], g)
		_T = Transform3D.IDENTITY

## Dun, roze, en aan het eind een dikker puntje: een komma.
func _staart(heup: Vector3) -> void:
	var z: float = {"l": -1.8, "r": 1.8}.get(p["staart"], 0.4) if doet["staart"] > 50.0 else doet["staart"]
	var l: Array = [Vector3(-2.8, -1.8, 0), Vector3(-6.2, -2.8, z * 0.3), Vector3(-9.6, -1.4, z * 0.8), Vector3(-10.8, 2.0, z), Vector3(-9.2, 4.0, z)]
	if int(p["oog"]) == 4: l = [Vector3(-2.8, -1.8, 0), Vector3(-5.4, -1.0, 0), Vector3(-6.6, 2.4, 0.2), Vector3(-7.4, 5.4, 0.0), Vector3(-8.2, 8.2, 0.2)]
	elif p["zit"]: l = [Vector3(-2.6, -1.8, 1.0), Vector3(-5.4, -2.4, 3.0), Vector3(-5.6, -2.4, 6.6), Vector3(-2.6, -2.4, 8.4), Vector3(-0.8, -2.2, 7.0)]
	elif p["staart"] == "laag": l = [Vector3(-2.8, -2.0, 0), Vector3(-5.4, -3.1, -0.6), Vector3(-8.2, -3.1, -0.8), Vector3(-10.4, -3.1, 0.4), Vector3(-10.0, -3.0, 2.4)]
	_slang(l.map(func(q: Vector3) -> Vector3: return Vector3(q.x + heup.x, maxf(q.y + heup.y, 0.8), q.z)))

func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	e += s
	h += s
	_staf(s, e, 1.2, 1.05, C["b"], g)
	_staf(e, h, 1.05, 0.95, C["b"], g, 0.5)
	_bol(h, Vector3(1.25, 1.25, 1.25), C["e"], g)

func _sjaal(m: Vector3) -> void:
	_bol(m, Vector3(3.8, 1.5, 4.0), GEEL, "sjaal", 0.0, Vector3(0, 0, -0.12))
	_blad(m + Vector3(2.7, -1.5, 0), Vector3(0.12, -1, 0), Vector3(0, 0, 1), Vector3(2.8, 2.7, 0.7), GEEL, "sjaal", 0.8)
	if achter:
		for kant: float in [-1.0, 1.0]: _blad(m + Vector3(-3.5, -1.0, kant * 1.1), Vector3(-0.3, -1, kant * 0.5), Vector3(0, 0, 1), Vector3(1.7, 0.9, 0.5), GEEL, "sjaal", 0.4)

## Een rolletje op zijn rug.
func _knapzak(m: Vector3) -> void:
	_bol(m, Vector3(1.7, 1.8, 3.0), LEER_L, "knapzak")
	for z: float in [-1.5, 1.5]: _kleur(m + Vector3(0, 0, z), Vector3(3, 3, 0.45), LEER, "knapzak")

# -------------------------------------------------------------------------------- de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0, 0, 0), Vector3(4.9, 4.5, 5.4), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.4, -1.6, kant * 2.6), Vector3(3.2, 2.5, 3.0), C["b"], "kop", 1.2)
	_bol(Vector3(4.0, -1.9, 0), Vector3(1.9, 1.5, 2.2), C["l"], "kop", 0.6)
	if p["mond"] == 3: _bol(Vector3(3.6, -3.0, 0), Vector3(1.7, 1.2, 1.7), C["l"], "kop", 0.6)
	for q in [[0.9, 0.9, 0.35], [0.1, -0.7, -0.5]]: _blad(Vector3(q[0], 5.2, q[1]), Vector3(-0.35, 1, q[2]), Vector3(0, 0, 1), Vector3(1.9, 0.9, 0.7), C["b"], "kuif")
	_oren()
	if pak == "komma": _potlood()
	_wijs("neus", Vector3(5.8, -1.0, 0))
	_wijs("mond", Vector3(5.5, -2.5, 0))
	_wijs("oog_ver", Vector3(4.3, 0.9, -2.7 if int(p["oog"]) != 4 else -2.2))
	_wijs("oog", Vector3(4.3, 0.9, 2.7))
	_wijs("blos_ver", Vector3(3.6, -1.5, -4.0))
	_wijs("blos", Vector3(3.6, -1.5, 4.0))

## Achter zijn oor, met de punt naar zijn voorhoofd; van achteren steekt het gummetje uit.
func _potlood() -> void:
	var a := Vector3(2.8, 3.5, -3.9) if not achter else Vector3(1.0, 1.6, -4.4)
	var b := Vector3(1.9, -0.8, -8.2) if not achter else Vector3(-1.8, -0.8, -8.6)
	var as_ := (b - a).normalized()
	_staf(a, b, 0.62, 0.62, GEEL, "potlood")
	_staf(b - as_ * 0.3, b, 0.85, 0.85, Color("#DB6A62"), "potlood")
	_staf(a - as_ * 1.1, a - as_ * 0.3, 0.35, 0.62, Color("#FBEBCF"), "potlood")
	_bol(a - as_ * 1.7, Vector3(0.45, 0.45, 0.45), Color("#5A463F"), "potlood")

func _oren() -> void:
	for kant: float in [-1.0, 1.0]:
		var m := Vector3(-0.8, 4.4, kant * 5.2)
		var r := 3.8
		var neig := float(doet["neig"])                       # achterover, naar de kijker
		var buiten := 0.0
		match p["oor"]:
			"perk": m += Vector3(0.2, 0.9, kant * -0.2)
			"vooruit": m += Vector3(1.0, 0.2, 0); neig = 0.1
			"hang": m = Vector3(-1.0, 1.4, kant * 6.4); r = 3.4; buiten = 0.35
		if int(p["oog"]) == 4: m += Vector3(0, 0.4, kant * 0.6)
		if achter: neig = -0.30
		var g := "oor%d" % kant
		var hoek := Vector3(kant * buiten, 0, neig)
		var naar := Basis.from_euler(hoek)
		_bol(m, Vector3(0.95, r, r), C["b"], g, 0.0, hoek)
		_kleur(m + naar * Vector3(-1.0, 0, 0), Vector3(1.0, r, r), OOR_A, g, hoek)      # de achterkant iets donkerder, anders valt hij weg tegen zijn kop
		_kleur(m + naar * Vector3(1.0, -0.2, 0), Vector3(1.0, r - 1.2, r - 1.2), C["e"], g, hoek)

func _ligt() -> void:
	var adem := 0.5 if p.get("adem", 0) else 0.0
	_T = _stelsel(Vector3(-2.4, 0, 0))
	_bol(Vector3(-1.4, 3.8 + adem * 0.5, 0), Vector3(4.7, 4.2 + adem, 4.6), C["b"], "lijf")
	_knapzak(Vector3(-6.0, 2.6 + adem * 0.3, 0))
	_wijs("rug", Vector3(-1, 6, 0))
	_wijs("bek", Vector3(8, 2, 0))
	_bol(Vector3(1.4, 3.0, 0), Vector3(1.5, 3.6, 5.0), GEEL, "sjaal")
	_slang([Vector3(-6.0, 1.0, 2.0), Vector3(-6.0, 0.9, 6.0), Vector3(-1.6, 0.9, 8.0), Vector3(3.0, 0.9, 7.6), Vector3(5.0, 0.9, 6.0)])
	_kop(_stelsel(Vector3(2.6, 4.6 + adem * 0.3, 0), 0.24, 0.52 if not achter else -0.52, 0.10))

# ------------------------------------------------------------- het gezicht, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"n": ROZE_D, "N": (C["e"] as Color).darkened(0.24), "m": MOND, "t": TONG, "w": Color("#FFFDF6"), "l": Color("#8E7A80"), "p": Color("#F6AEB0")}
	_ogen_erop(img, z, o, spiegel)
	_erop(img, z, "blos", ["ppp", "ppp"], K, o, spiegel)
	_erop(img, z, "blos_ver", ["pp", "pp"], K, o, spiegel)
	_erop(img, z, "neus", ["nnn", ".N."], K, o, spiegel)
	_erop(img, z, "mond", {1: ["mwwm", ".tt."], 2: [".ll.", "l..l"], 3: ["mwwm", "mttm", ".tt."], 4: [".mm.", "mmmm", "mttm", ".tt."]}.get(int(p["mond"]) if int(p["oog"]) != 4 else 4, ["l..l", ".ll."]), K, o, spiegel)
