# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## TJILP, DE VOGEL: klein, blauw en rond, met een licht gezicht en een lichte buik, een oranje snavel, drie kuifveertjes en een hoed van
## krantenpapier. Dezelfde vogel als op zijn portret (kern/portret.gd, _vogel). Gladde vormen, zie kern/dier_rond.gd.
## De snavel van voren: h licht, e oranje, E donkerder, O rand, m keel, t tong. Het midden van het plaatje ligt op het merk "snavel".
const SNAVEL := ["....h....", "...hee...", "..heeee..", ".eeeeeee.", "OEEeeeEEO", "..OEEEO..", "....O...."]
const OPEN := ["....h....", "...hee...", "..heeee..", ".eeeeeee.", "OEEEEEEEO", "..OmmmO..", "..OtttO..", "...OOO...", "........."]
const WIJD := ["....h....", "...hee...", "..heeee..", ".eeeeeee.", "OEEEEEEEO", ".OmmmmmO.", ".OmmmmmO.", "..OtttO..", "...OOO...", ".........", "........."]
const PAPIER := Color("#FFFBF4")
const PAPIER_D := Color("#E6E0E4")
const DRAAI := 0.36                 ## van voren draait zijn lijf een stukje mee, dan zie je zijn buik
const KEEL := Color("#8C4650")

## op: van de vloer; heup: het lijf [vooruit, omhoog]; schuin voorover; zij opzij; kop [vooruit, omhoog], knik, draai (erbij), scheef;
## ver en dicht: waar de vleugel heen wijst [vooruit, omhoog, naar buiten]; voetv, voetd [vooruit, omhoog]; staart: hoe hoog hij staat;
## hoed: hoe scheef zijn hoed staat.
const STIL := {"op": 0.0, "heup": [0.0, 6.4], "schuin": 0.0, "zij": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0,
	"ver": [-0.45, -1.0, 0.30], "dicht": [-0.45, -1.0, 0.30], "voetv": [0.0, 0.0], "voetd": [0.0, 0.0], "staart": 0.35, "hoed": 0.0}
const DOE := {
	"kijk": {"knik": -0.12, "draai": -0.10, "scheef": 0.18, "kop": [0.3, 0.5]},
	"kwispelA": {"zij": 0.05, "staart": 0.8, "scheef": 0.06},
	"kwispelB": {"zij": -0.05, "staart": 0.1, "scheef": -0.06, "op": 0.4},
	"praatA": {"knik": -0.12, "kop": [0.2, 0.4], "ver": [0.9, 0.35, 0.6]},
	"praatB": {"knik": 0.04, "ver": [0.8, -0.35, 0.9]},
	"wijs": {"schuin": 0.10, "knik": -0.05, "ver": [1.0, 0.25, 0.30], "staart": 0.7},
	"wuifA": {"zij": 0.05, "scheef": 0.10, "dicht": [0.0, 0.75, 1.0]},
	"wuifB": {"zij": 0.05, "scheef": 0.10, "dicht": [0.1, 0.05, 1.0]},
	"blijA": {"knik": -0.10, "ver": [0.0, -0.35, 1.0], "dicht": [0.0, -0.35, 1.0], "zij": 0.04},
	"blijB": {"knik": -0.14, "op": 1.2, "ver": [0.0, 0.25, 1.0], "dicht": [0.0, 0.25, 1.0], "zij": -0.04, "staart": 0.8},
	"juichA": {"knik": -0.18, "op": 4.4, "ver": [0.0, 1.0, 0.85], "dicht": [0.0, 1.0, 0.85], "voetv": [0.8, 0.0], "voetd": [-0.8, 0.0], "staart": 0.0},
	"juichB": {"knik": -0.10, "ver": [0.0, 0.3, 1.0], "dicht": [0.0, 0.3, 1.0], "staart": 0.7},
	"schrikA": {"schuin": -0.14, "op": 3.4, "ver": [-0.1, 0.7, 1.0], "dicht": [-0.1, 0.7, 1.0], "voetv": [1.0, 0.4], "voetd": [-0.6, 0.0], "staart": 1.2, "hoed": -0.24},
	"schrikB": {"schuin": -0.18, "ver": [0.3, -0.2, 1.0], "dicht": [0.3, -0.2, 1.0], "staart": 1.0, "hoed": -0.12},
	"sip": {"schuin": 0.10, "knik": 0.22, "kop": [0.2, -0.4], "ver": [0.0, -1.0, 0.05], "dicht": [0.0, -1.0, 0.05], "staart": -0.5, "hoed": 0.16},
	"loopA": {"zij": 0.09, "schuin": 0.06, "voetv": [2.2, 0.9], "voetd": [-1.6, 0.0], "staart": 0.7},
	"loopM": {"schuin": 0.05, "op": 0.7, "voetd": [0.0, -0.7], "voetv": [0.2, 0.6]},
	"loopB": {"zij": -0.09, "schuin": 0.06, "voetv": [-1.6, 0.0], "voetd": [2.2, 0.9], "staart": 0.3},
	"sjokA": {"schuin": 0.14, "knik": 0.22, "kop": [0.5, -1.3], "zij": 0.06, "voetv": [1.4, 0.0], "voetd": [-1.2, 0.0], "ver": [0.0, -1.0, 0.05], "dicht": [0.0, -1.0, 0.05], "staart": -0.5, "hoed": 0.16},
	"sjokB": {"schuin": 0.14, "knik": 0.22, "kop": [0.5, -1.6], "zij": -0.06, "voetv": [-1.2, 0.0], "voetd": [1.4, 0.0], "ver": [0.0, -1.0, 0.05], "dicht": [0.0, -1.0, 0.05], "staart": -0.5, "hoed": 0.16},
	"zit": {"heup": [-0.6, 3.9], "staart": 0.0, "voetv": [2.6, 0.0], "voetd": [2.6, 0.0]},
	"snuif": {"heup": [-3.0, 5.0], "schuin": 0.85, "knik": -0.50, "kop": [1.6, -1.2], "staart": 0.5, "ver": [-0.8, -0.6, 0.4], "dicht": [-0.8, -0.6, 0.4]},
	"fladderA": {"schuin": 0.06, "op": 1.0, "ver": [0.0, 1.0, 0.85], "dicht": [0.0, 1.0, 0.85], "voetv": [1.6, 0.0], "voetd": [-1.2, 0.0]},
	"fladderB": {"schuin": 0.06, "ver": [0.0, -0.1, 1.0], "dicht": [0.0, -0.1, 1.0], "voetv": [-1.2, 0.0], "voetd": [1.6, 0.0]},
	"vliegA": {"schuin": 0.42, "knik": -0.34, "op": 7.0, "ver": [-0.1, 0.9, 0.9], "dicht": [-0.1, 0.9, 0.9], "staart": 0.0},
	"vliegB": {"schuin": 0.42, "knik": -0.34, "op": 9.0, "ver": [-0.1, -0.35, 1.0], "dicht": [-0.1, -0.35, 1.0], "staart": 0.2},
}

func gegevens() -> Dictionary: return {"kleuren": Gasten.palet("vogel"), "ogen": "groot", "staat": "twee"}

func _begin(naam: String) -> Dictionary:
	for q in [["draagtA", "loopA"], ["draagtB", "loopB"], ["draagtM", "loopM"], ["sjouwA", "loopA"], ["sjouwB", "loopB"], ["sjouwM", "loopM"]]:
		if q[0] == naam: return STIL.merged(DOE[q[1]], true)
	var s := STIL.merged(DOE.get(naam, {}), true)
	if achter and naam in ["wijs", "praatA", "praatB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)              # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	var s := doet
	var ligt: bool = p["lig"] > 0
	var adem := 0.5 if p.get("adem", 0) else 0.0
	var vliegt: bool = p.get("vlieg", 0) > 0
	var last: bool = p.get("last", 0) > 0
	var heup := Vector3(s["heup"][0], s["heup"][1] + s["op"], 0)
	if ligt: heup = Vector3(-1.0, 3.6, 0)
	if not ligt:
		for kant: float in [-1.0, 1.0]: _poot(heup, s, kant, vliegt)
	var LIJF := _stelsel(heup, float(s["schuin"]) + (0.14 if last else 0.0), DRAAI if not achter else 0.0, s["zij"])
	_T = LIJF
	_bol(Vector3(0, adem * 0.4, 0), Vector3(4.3, 4.0 + adem, 4.5 + adem * 0.5), C["b"], "lijf")
	_bol(Vector3(0.2, 3.0, 0), Vector3(3.4, 2.8, 3.6), C["b"], "lijf", 1.6)
	_kleur(Vector3(3.4, -0.2, 0), Vector3(3.2, 4.4, 3.2), C["l"], "lijf")
	var st := Vector3(-1.0, 0.12 if ligt else float(s["staart"]), 0)
	_blad(Vector3(-3.6, -0.6, 0) + st.normalized() * 2.4, st, Vector3(0, 0, 1), Vector3(3.6, 1.5, 0.7), C["d"], "staart")
	for kant: float in [-1.0, 1.0]: _vleugel(s["ver"] if kant < 0.0 else s["dicht"], kant)
	if last: _bundel(Vector3(-4.4, 3.6, 0), Color("#E79A8E"), Color("#FFEBDC"))
	_wijs("rug", Vector3(-3.6, 4.4, 0))
	var kop := Vector3(0.7 + s["kop"][0], 6.8 + s["kop"][1], 0)
	if ligt: kop = Vector3(1.4, 4.9 + adem * 0.4, 0)
	var draai := (0.66 - DRAAI if not achter else 1.25) + float(s["draai"])          # van achteren kijkt hij over zijn schouder
	_kop(LIJF * _stelsel(kop, float(s["knik"]) + (0.10 if ligt else 0.0), draai, float(s["scheef"]) - s["zij"]))
	if p.get("mand", 0):
		var b := _punt["bek"] as Vector3
		_T = Transform3D.IDENTITY
		_mandje(b + Vector3(0.8, -5.0, 0))
		for kant: float in [-1.0, 1.0]: _staf(b + Vector3(0.4, 0, 0), b + Vector3(0.8, -3.6, kant * 2.2), 0.4, 0.4, RIET_D, "hengsel")

func _poot(heup: Vector3, s: Dictionary, kant: float, vliegt: bool) -> void:
	_T = Transform3D.IDENTITY
	var g := "poot%d" % kant
	var q: Array = s["voetv"] if kant < 0.0 else s["voetd"]
	var m := Vector3(0.9 + q[0], 0.55 + q[1] + s["op"] * 0.9, kant * 2.0)
	if vliegt: m = Vector3(heup.x - 3.4, heup.y - 4.0, kant * 1.8)
	_staf(Vector3(heup.x + 0.4, heup.y - 3.0, kant * 1.9), m + Vector3(-0.4, 0.2, 0), 0.6, 0.55, C["e"], g)
	_bol(m + Vector3(0.7, 0, 0), Vector3(1.8, 0.6, 1.45), C["e"], g, 0.3)

## Een vleugel van drie veren, vanaf de schouder.
func _vleugel(wijst: Array, kant: float) -> void:
	var g := "vleugel%d" % kant
	var w := Vector3(wijst[0], wijst[1], wijst[2] * kant).normalized()
	var m := Vector3(0.0, 2.4, kant * 3.7)
	var open_: bool = absf(w.z) > 0.45 or w.x > 0.45
	var plat := Vector3(1, 0, 0) if absf(w.x) < 0.7 else Vector3(0, 1, 0)
	if open_:
		_blad(m + w * 3.4, w, plat, Vector3(4.2, 1.9, 0.75), C["d"], g)
		for i in 2: _blad(m + w * (3.2 - i * 1.3) - plat * (1.1 + i * 0.9), w - plat * (0.30 + 0.25 * i), plat, Vector3(3.2 - i * 0.7, 1.2, 0.65), C["d"], g, 0.3)
	else:
		_blad(m + w * 2.3 + Vector3(-0.8, 0, kant * -0.2), w, Vector3(1, 0, 0), Vector3(3.6, 2.0, 0.9), C["d"], g)

# -------------------------------------------------------------------------------- de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3.ZERO, Vector3(4.9, 4.6, 5.3), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(3.4, -2.5, kant * 2.4), Vector3(4.6, 3.4, 3.8), C["l"], "kop")
	if achter:                                 # van opzij: een echte snavel en een oog, die in pixels zijn er alleen van voren
		_bol(Vector3(5.4, -1.8, 0), Vector3(2.6, 1.1, 1.6), C["e"], "snavel")
		if not p["lig"]:
			_kleur(Vector3(3.8, 0.2, 3.0), Vector3(1.6, 1.6, 1.3), Ogen.OOG, "kop")
			_kleur(Vector3(4.2, 0.9, 3.4), Vector3(0.6, 0.55, 0.45), Color.WHITE, "kop")
	_wijs("snavel", Vector3(5.0, -1.9, 0))
	_wijs("bek", Vector3(5.8, -2.6, 0))
	_wijs("oog_ver", Vector3(4.2, 0.4, -2.8 if int(p["oog"]) != 4 else -2.5))
	_wijs("oog", Vector3(4.2, 0.4, 2.8))
	_wijs("blos_ver", Vector3(3.4, -1.9, -4.2))
	_wijs("blos", Vector3(3.4, -1.9, 4.2))
	# drie kuifveertjes achter zijn hoed
	var op: Array = {"perk": [0.0, 1.0], "hang": [-1.6, 0.15], "schrik": [0.0, 1.0]}.get(p["oor"], [-0.45, 1.0])
	if int(p["oog"]) == 4: op = [0.1, 1.0]
	for i in 3: _blad(Vector3(-2.2 + op[0] * 1.0, 3.9 + op[1] * 1.7, (i - 1) * 1.7), Vector3(op[0], op[1], (i - 1) * 0.42), Vector3(0, 0, 1), Vector3(3.2 - absf(i - 1) * 0.4, 1.2, 0.8), C["d"], "kuif", 0.0)
	_wijs("hoed", Vector3(0.6, 2.7, 0) if not achter else Vector3(-0.6, 2.7, 0))
	_ruim.assign([t * Vector3(0, 15, -9), t * Vector3(0, 15, 9), t * Vector3(-9, 9, 0), t * Vector3(9, 9, 0)])

# ------------------------------------------------------ de hoed van krantenpapier, in pixels

## Een punt met een vouw in het midden, in een brede omgeslagen rand met letters. w papier, s schaduw, v vouw, g letters, o rand.
const HOED := [
	"........o........",
	".......owo.......",
	"......owvwo......",
	".....oswvwwo.....",
	"....osggvgwwo....",
	"...osswwvwwwwo...",
	"..ooooooooooooo..",
	".oswwwwwwwwwwwwo.",
	"osgggwggwgggwggwo",
	"osswwwwwwwwwwwwwo",
	"ossggwggggwggwwso",
	".oossswwwwwwssoo.",
	"...ooossssssoo...",
]

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	if zicht == 0: return super(z, zicht, spiegel)
	var pl := super(z, zicht, spiegel)              # van achteren is er geen _gezicht(): zet de hoed er hier op
	var img := Image.create_empty(pl.img.get_width() + 24, pl.img.get_height() + 24, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(12, 12))
	_hoed(img, z, Vector2i(pl.dx - 12, pl.dy - 12), zicht, spiegel)
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), pl.dx - 12 + uit.position.x, pl.dy - 12 + uit.position.y)

func _hoed(img: Image, z: Dictionary, o: Vector2i, zicht: int, spiegel: bool) -> void:
	var q := _naar(_punt["hoed"], zicht)
	var m := Vector2i(floori(-q.x if spiegel else q.x), floori(q.y)) - o
	var K := {"w": PAPIER, "s": PAPIER_D, "v": Color("#DDD6DC"), "g": Color("#B3ACB8"), "o": Color("#8F8792")}
	var kant := (1.0 if zicht == 0 else -1.0) * (-1.0 if spiegel else 1.0)
	for j in HOED.size():
		var hoog := HOED.size() - 1 - j
		for i in 17:
			var t: String = HOED[j][i]
			if t == ".": continue
			if t == "g" and zicht == 1: t = "w"
			var x := i - 8 + roundi(float(doet["hoed"]) * kant * hoog)
			var u := m + Vector2i(x, 1 - hoog)
			if u.x < 0 or u.y < 0 or u.x >= img.get_width() or u.y >= img.get_height(): continue
			img.set_pixelv(u, K[t])

# ------------------------------------------------------------- het gezicht, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var e: Color = C["e"]
	var K := {"p": Color("#F2A9AC"), "h": e.lightened(0.25), "e": e, "E": e.darkened(0.16), "O": e.darkened(0.42), "m": KEEL, "t": TONG}
	_ogen_erop(img, z, o, spiegel)
	if int(p["oog"]) == 2:                    # sip: wenkbrauwen die naar buiten afhangen, anders kijkt hij boos
		K["b"] = (C["b"] as Color).darkened(0.45)
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	_erop(img, z, "blos", ["ppp", "ppp"], K, o, spiegel)
	_erop(img, z, "blos_ver", ["pp", "pp"], K, o, spiegel)
	_erop(img, z, "snavel", SNAVEL if not int(p["mond"]) in [1, 3] else (OPEN if int(p["mond"]) == 1 else WIJD), K, o, spiegel)
	_hoed(img, z, o, 0, spiegel)
