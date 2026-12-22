# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## DE KANGOEROE: rechtop en slank, op twee heel lange voeten, met een dikke staart die op de grond steunt, korte voorpootjes voor zijn borst,
## een buidel op zijn buik en grote bladoren die opzij staan. Kop, oren en kleuren zijn die van zijn portret (kern/portret.gd, _kangoeroe).
## Gladde vormen, zie kern/dier_rond.gd. Een houding is een pose uit gasten.gd plus wat hieronder in DOE staat; model() bouwt daaruit het lijf.
## Eigen houdingen: buidelA (pootje in de buidel) buidelM (halverwege) buidelB (koekje omhoog).
## Kleding: kleed(); een nieuw kostuumstuk teken je daar.
const KOEK := Color("#E9BE7E")
const KOEK_D := Color("#8A5C3A")
const HOUT := Color("#E6BF85")
const HOUT_D := Color("#B87E48")
const STEEL := Color("#6F9BDC")

## heup [vooruit, omhoog]; schuin = voorover; kop [vooruit, omhoog] erbij; knik, scheef = de kop; been, arm, staart: zie _benen(), _armen(), _staart().
const STIL := {"heup": [-1.5, 9.0], "schuin": 0.08, "kop": [0.0, 0.0], "knik": 0.0, "scheef": 0.0, "been": "staat", "arm": "rust", "staart": "grond", "op": 0.0, "zij": 0.0}
const DOE := {
	"loopA": {"been": "zet_af", "schuin": 0.40, "heup": [-1.8, 11.4], "kop": [0.6, -0.4], "knik": -0.22, "staart": "los"},
	"loopM": {"been": "land", "schuin": 0.16, "heup": [-2.0, 9.6], "staart": "recht", "op": 0.8},
	"loopB": {"been": "zet_af", "schuin": 0.34, "heup": [-1.8, 10.6], "kop": [0.4, -0.6], "knik": -0.18, "staart": "los"},
	"sjokA": {"been": "schuif1", "schuin": 0.26, "kop": [0.6, -1.6], "knik": 0.30, "arm": "hangt"},
	"sjokB": {"been": "schuif2", "schuin": 0.26, "kop": [0.6, -1.9], "knik": 0.30, "arm": "hangt"},
	"sluipA": {"been": "schuif1", "schuin": 0.62, "kop": [2.0, -2.0], "knik": -0.35, "staart": "recht"},
	"sluipB": {"been": "schuif2", "schuin": 0.62, "kop": [2.0, -1.6], "knik": -0.35, "staart": "recht"},
	"strek": {"been": "tenen", "schuin": -0.06, "heup": [-1.0, 11.2], "arm": "hoog", "knik": -0.25},
	"kijk": {"kop": [-0.2, 0.8], "scheef": 0.16, "knik": -0.06},
	"praatA": {"kop": [0.4, 0.5], "knik": -0.10, "arm": "praat"},
	"praatB": {"kop": [0.1, -0.5], "knik": 0.06},
	"wijs": {"arm": "wijst", "schuin": 0.12},
	"wuifA": {"arm": "wuif1", "scheef": 0.10},
	"wuifB": {"arm": "wuif2", "scheef": 0.10},
	"blijA": {"knik": -0.10, "arm": "blij", "zij": 0.03},
	"blijB": {"knik": -0.14, "arm": "blij", "been": "tenen", "heup": [-1.0, 10.8], "zij": -0.03},
	"juichA": {"been": "sprong", "op": 4.0, "arm": "hoog", "knik": -0.16, "staart": "los", "schuin": -0.02},
	"juichB": {"arm": "hoog2", "knik": -0.10, "schuin": -0.02},
	"schrikA": {"been": "sprong", "op": 3.2, "arm": "schrik", "schuin": -0.10, "staart": "los", "kop": [-0.4, 0.8]},
	"schrikB": {"arm": "schrik", "schuin": -0.12, "kop": [-0.4, 0.4]},
	"sip": {"schuin": 0.20, "kop": [0.6, -1.8], "knik": 0.26, "arm": "hangt"},
	"zit": {"been": "zit", "heup": [-3.4, 6.2], "schuin": 0.0, "staart": "recht"},
	"zitsip": {"been": "zit", "heup": [-3.4, 6.2], "schuin": 0.14, "kop": [0.4, -1.6], "knik": 0.26, "staart": "recht", "arm": "hangt"},
	"snuif": {"schuin": 0.86, "heup": [-3.0, 9.4], "kop": [2.4, -2.6], "knik": 0.10, "staart": "recht", "arm": "laag"},
	"hap1": {"schuin": 0.72, "heup": [-3.0, 9.4], "kop": [2.0, -2.2], "knik": 0.14, "staart": "recht", "arm": "laag"},
	"hap2": {"schuin": 0.92, "heup": [-3.0, 9.4], "kop": [2.6, -3.0], "knik": 0.22, "staart": "recht", "arm": "laag"},
	"draagt": {"arm": "draagt"},
	"sjouw": {"schuin": 0.24},
	"buidelA": {"arm": "buidel0", "schuin": 0.14, "kop": [0.6, -1.0], "knik": 0.22},
	"buidelM": {"arm": "buidel1", "schuin": 0.12, "kop": [0.5, -0.5], "knik": 0.16},
	"buidelB": {"arm": "buidel2", "knik": -0.10},
}

var trek: Array = []
var kleren := {}
var LIJF := Transform3D.IDENTITY

func _init(pak_ := "", vacht := "", trek_: Array = []) -> void:
	groot = 0.94
	trek = trek_
	for s in Kostuum.stukken("kangoeroe", pak_): kleren[s[0]] = s[1]
	_vacht = vacht
	super(pak_)

var _vacht := ""

func gegevens() -> Dictionary: return {"kleuren": Gasten.palet("kangoeroe", _vacht), "staat": "twee"}

func _begin(naam: String) -> Dictionary:
	for q in ["draagt", "sjouw"]:
		if naam.begins_with(q) and naam != q:
			var s := STIL.merged(DOE[naam.replace(q, "loop")], true)
			if q == "draagt": s["arm"] = "draagt"
			return s
	return STIL.merged(DOE.get(naam, {}), true)

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	var s := doet
	if p["lig"]: s = s.merged({"heup": [-4.6, 5.4], "schuin": 1.36, "been": "lig", "arm": "lig", "staart": "krul"}, true)
	var op: float = s["op"]
	var heup := Vector3(s["heup"][0], s["heup"][1] + op, 0)
	var adem := 0.5 if p.get("adem", 0) else 0.0
	LIJF = _stelsel(heup, s["schuin"], 0.0, s["zij"])
	_staart(heup, s["staart"], op)
	for kant: float in [-1.0, 1.0]: _been(heup, kant, s["been"], op)
	# een slanke peer: heupen, buik, smalle borst, hals
	_T = LIJF
	_bol(Vector3(0, 0, 0), Vector3(5.2, 5.4 + adem * 0.4, 4.9), C["b"], "lijf")
	_bol(Vector3(0.9, 4.6, 0), Vector3(4.0, 5.0, 4.0 + adem * 0.5), C["b"], "lijf", 3.0)
	_bol(Vector3(0.7, 10.8, 0), Vector3(3.2, 4.0, 3.6), C["b"], "lijf", 3.0)
	_staf(Vector3(0.9, 12.6, 0), Vector3(1.9, 17.6, 0), 2.7, 2.6, C["b"], "lijf", 2.0)
	_kleur(Vector3(4.6, 8.0, 0), Vector3(3.0, 7.4, 2.7), C["l"], "lijf")
	if not p["lig"]: _buidel()
	_wijs("rug", Vector3(-3.4, 11.0, 0))
	for kant: float in [-1.0, 1.0]: _arm(kant, s["arm"])
	var kop := LIJF * _stelsel(Vector3(2.4 + s["kop"][0], 19.2 + s["kop"][1], 0), s["knik"] - s["schuin"] * 0.9, _draai(), s["scheef"])
	if p["lig"]: kop = _stelsel(Vector3(11.8, 5.6 + adem * 0.3, 1.0), 0.10, 0.46, 0.10); _T = Transform3D.IDENTITY; _staf(LIJF * Vector3(0.6, 9.0, 0), Vector3(11.0, 4.4, 0.6), 3.6, 3.0, C["b"], "lijf", 2.0)
	_kop(kop)
	_kleed()
	_T = LIJF
	if p.get("last", 0): _bundel(Vector3(-5.6, 10.6, 0))
	if p.get("mand", 0): _mand()

## Van voren kijkt hij iets naar je toe; van achteren draait hij zijn kop opzij, dan zie je zijn snuit en beide oren.
func _draai() -> float: return 0.34 if not achter else 0.46

func _staart(h: Vector3, hoe: String, op: float) -> void:
	_T = Transform3D.IDENTITY
	var tz: float = {"l": -2.6, "r": 2.6}.get(p["staart"], 0.0)
	var l: Array
	match hoe:
		"los": l = [h + Vector3(-2.6, -1.4, 0), h + Vector3(-7.4, -4.2, tz * 0.3), h + Vector3(-12.6, -5.2, tz * 0.7), h + Vector3(-17.4, -3.0, tz)]
		"recht": l = [h + Vector3(-2.6, -1.8, 0), Vector3(h.x - 7.4, 3.2 + op, tz * 0.4), Vector3(h.x - 12.4, 1.8 + op, tz), Vector3(h.x - 17.4, 1.5 + op, tz * 1.6)]
		"krul": l = [h + Vector3(-2.8, -1.4, 0), Vector3(-12.6, 2.6, 1.6), Vector3(-16.0, 1.8, 6.4), Vector3(-14.6, 1.6, 12.0)]
		_: l = [h + Vector3(-2.6, -1.8, 0), Vector3(h.x - 6.6, 4.0, tz * 0.3), Vector3(h.x - 11.0, 1.8, tz), Vector3(h.x - 15.6, 1.6 + absf(tz) * 0.5, tz * 1.7)]
	var dik := [3.5, 2.9, 2.0, 1.1]
	var vorig: Vector3 = l[0]
	for i in 12:
		var t := (i + 1) / 12.0 * 3.0
		var a := mini(int(t), 2)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, 3)], t - a)
		w.y = maxf(w.y, 1.2)
		var r0 := lerpf(dik[a], dik[a + 1], maxf(t - a - 0.25, 0.0))
		var r1 := lerpf(dik[a], dik[a + 1], t - a)
		_staf(vorig, w, r0, r1, C["b"] if i < 10 else C["d"], "staart", 0.6)
		vorig = w

func _been(h: Vector3, kant: float, hoe: String, op: float) -> void:
	_T = Transform3D.IDENTITY
	var g := "been%d" % kant
	var z := kant * 4.3
	var dij := h + Vector3(1.8, -2.4, z)
	var hiel := Vector3(-1.8, 1.5 + op, z + kant * 0.4)
	var teen := Vector3(9.4, 1.25 + op, z + kant * 1.2)
	match hoe:
		"zet_af": dij = h + Vector3(1.8, -2.2, z); hiel = Vector3(-6.4, 6.0, z); teen = Vector3(2.4, 1.2, z + kant * 0.4)
		"land": dij = h + Vector3(2.6, -2.0, z); hiel = Vector3(0.4, 1.8 + op, z); teen = Vector3(11.4, 3.6 + op, z + kant * 0.8)
		"tenen": hiel = Vector3(-3.4, 4.6, z); teen = Vector3(6.4, 1.2, z + kant * 0.8)
		"sprong": dij = h + Vector3(1.4, -3.0, z); hiel = Vector3(-3.6, 3.4 + op * 0.6, z); teen = Vector3(5.2, 0.8 + op * 0.5, z + kant * 0.9)
		"zit": dij = h + Vector3(2.8, -1.0, z); hiel = Vector3(1.0, 1.4, z + kant * 0.8); teen = Vector3(12.0, 2.2, z + kant * 1.8)
		"lig": dij = h + Vector3(1.6, -1.0, z); hiel = Vector3(-6.0, 1.4, z + kant * 1.8); teen = Vector3(5.6, 1.25, z + kant * 3.0)
		"schuif1": if kant > 0: hiel.x += 2.4; teen.x += 2.4
		"schuif2": if kant < 0: hiel.x += 2.4; teen.x += 2.4
	_bol(dij, Vector3(4.6, 4.7, 2.3), C["b"], g)
	var knie := dij + Vector3(2.4, -1.6, 0)
	if hoe != "lig": _staf(knie, hiel, 2.1, 1.5, C["b"], g, 1.0)
	_staf(hiel, teen, 1.45, 1.25, C["d"], g, 0.6)
	_staf(hiel.lerp(teen, 0.62), teen + Vector3(0.6, 0, 0), 1.4, 1.5, C["t"], g, 0.3)

## Een zakje op de buik, met een lichte rand waar je net in kijkt.
func _buidel() -> void:
	_T = LIJF
	var kl := (C["p"] as Color).lerp(C["l"], 0.4)
	_bol(Vector3(3.6, 0.6, 0), Vector3(3.1, 4.2, 3.7), kl, "buidel")
	_kleur(Vector3(4.0, 4.6, 0), Vector3(4.0, 3.0, 4.6), kl.lerp(Color.WHITE, 0.55), "buidel")
	_kleur(Vector3(3.4, 5.0, 0), Vector3(3.1, 2.5, 3.5), (C["d"] as Color).darkened(0.35), "buidel")
	if kleren.has("gerei"): _gerei()

## Uit de buidel van de bakker steken een deegroller en een houten lepel.
func _gerei() -> void:
	_staf(Vector3(3.6, 3.4, 1.0), Vector3(4.8, 7.8, 2.4), 1.2, 1.2, HOUT, "rol")
	_staf(Vector3(4.9, 8.2, 2.55), Vector3(5.3, 9.8, 3.1), 0.6, 0.8, STEEL, "rol")
	_staf(Vector3(3.8, 3.4, -1.2), Vector3(4.8, 7.2, -2.0), 0.55, 0.55, HOUT_D, "lepel")
	_bol(Vector3(5.1, 8.6, -2.3), Vector3(0.8, 1.8, 1.4), HOUT_D, "lepel")
	_kleur(Vector3(5.8, 8.7, -2.2), Vector3(0.8, 1.1, 0.8), HOUT_D.darkened(0.25), "lepel")

## De voorpootjes: kort en dun, met een donker handje dat voor zijn borst hangt.
func _arm(kant: float, hoe: String) -> void:
	_T = LIJF
	var g := "arm" if kant > 0.0 else "arm_ver"
	var dicht := (kant > 0.0) != achter          # de kant die vrij van het lijf te zien is
	var sch := Vector3(1.6, 12.0, kant * 3.3)
	var el := Vector3(2.2, 9.4 - (0.0 if kant > 0.0 else 1.2), kant * 4.9)
	var h := Vector3(5.4, 10.6 if kant > 0.0 else 8.0, kant * 3.4)         # op het scherm even hoog, tussen de kin en de buidel
	var hang := true
	if hoe == "rust" and kleren.has("gerei") and kant > 0.0: el = Vector3(1.4, 8.4, 5.6); h = Vector3(3.4, 6.6, 6.2)      # naast de buidel, zodat je ziet wat eruit steekt
	match hoe:
		"hangt": el = Vector3(2.8, 7.6, kant * 4.6); h = Vector3(5.6, 5.4, kant * 3.8)
		"praat": if dicht: el = Vector3(3.4, 9.0, kant * 5.8); h = Vector3(7.6, 11.6, kant * 6.2); hang = false
		"wijst": if dicht: el = Vector3(5.4, 10.8, kant * 5.0); h = Vector3(11.4, 12.4, kant * 5.4); hang = false
		"wuif1": if dicht: el = Vector3(2.0, 11.6, kant * 7.6); h = Vector3(1.8, 17.0, kant * 10.4); hang = false
		"wuif2": if dicht: el = Vector3(2.2, 11.2, kant * 7.8); h = Vector3(3.2, 15.4, kant * 12.2); hang = false
		"blij": el = Vector3(2.8, 8.8, kant * 6.6); h = Vector3(5.4, 8.0, kant * 9.6); hang = false
		"hoog": el = Vector3(2.0, 13.4, kant * 7.4); h = Vector3(2.2, 19.2, kant * 10.2); hang = false
		"hoog2": el = Vector3(2.4, 11.6, kant * 7.4); h = Vector3(3.2, 16.4, kant * 10.6); hang = false
		"schrik": el = Vector3(3.0, 10.2, kant * 6.8); h = Vector3(5.0, 14.4, kant * 8.0); hang = false
		"laag": el = Vector3(5.2, 10.0, kant * 4.2); h = Vector3(8.6, 8.4, kant * 4.0)
		"draagt": el = Vector3(4.2, 8.8, kant * 4.8); h = Vector3(8.4, 9.6, kant * 2.4); hang = false
		"lig":
			_T = Transform3D.IDENTITY
			sch = LIJF * Vector3(-0.6, 11.4, kant * 3.0); el = Vector3(9.6, 2.0, kant * 5.6 + 0.6); h = Vector3(15.4, 1.5, kant * 3.6 + 1.6); hang = false
		"buidel0": if kant > 0.0: el = Vector3(3.6, 8.2, 5.2); h = Vector3(5.4, 5.4, 1.8); hang = false
		"buidel1": if kant > 0.0: el = Vector3(4.2, 8.6, 5.6); h = Vector3(7.4, 8.8, 3.6); hang = false
		"buidel2": if kant > 0.0: el = Vector3(2.6, 11.4, 7.6); h = Vector3(4.4, 16.0, 9.6); hang = false
	var mouw: Color = C["b"]
	for q in ["jas", "trui"]:
		if kleren.has(q): mouw = kleren[q]["kl"]
	_staf(sch, el, 1.6, 1.3, mouw, g)
	_staf(el, h, 1.3, 1.1, mouw, g, 0.4)
	if mouw != C["b"]: _staf(el.lerp(h, 0.62), h, 1.05, 1.0, C["b"], g)
	var eind := h + ((h - el).normalized() * 0.7 if not hang else Vector3(0.7, -0.5, 0))
	_bol(eind, Vector3(1.35, 1.35, 1.25), C["t"], g, 0.3)
	if hang: _staf(eind, eind + Vector3(0.5, -1.2, 0), 1.1, 0.8, C["t"], g, 0.3)
	if kant > 0.0 and hoe in ["buidel1", "buidel2"]: _koek(eind + (Vector3(1.2, 1.8, 0.2) if hoe == "buidel1" else Vector3(0.8, 3.4, 0.6)))

func _koek(m: Vector3) -> void:
	var t := _T
	_T = _T * _stelsel(m, 0.0, 0.7)
	_bol(Vector3.ZERO, Vector3(1.1, 3.0, 3.0), KOEK, "koek")
	for q in [[1.2, -0.9], [-0.9, 0.9], [-1.0, -1.4], [1.5, 1.2], [0.2, 0.1]]: _kleur(Vector3(1.0, q[0], q[1]), Vector3(0.8, 0.55, 0.55), KOEK_D, "koek")
	_T = t

# -------------------------------------------------------------------------------- de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.2, 0.6, 0), Vector3(4.5, 4.4, 4.7), C["b"], "kop")
	_bol(Vector3(2.8, -1.2, 0), Vector3(3.8, 3.0, 3.7), C["b"], "kop", 1.6)
	_bol(Vector3(5.4, -2.2, 0), Vector3(3.2, 2.4, 3.2), C["l"], "kop", 0.9)
	_bol(Vector3(4.6, -0.3, 0), Vector3(3.4, 1.7, 1.7), C["b"], "kop", 0.8)
	if int(p["mond"]) == 3: _bol(Vector3(4.6, -3.9, 0), Vector3(2.6, 1.6, 2.3), C["l"], "kop", 0.6)
	if "bles" in trek: _kleur(Vector3(3.6, 3.0, 0), Vector3(3.0, 3.6, 0.9), C["l"], "kop")
	_wijs("neus", Vector3(8.4, -0.9, 0))
	_wijs("mond", Vector3(8.0, -3.3, 0))
	_wijs("bek", Vector3(8.6, -2.6, 0))
	_wijs("oog_ver", Vector3(4.2, 1.6, -2.7))
	_wijs("oog", Vector3(4.0, 1.6, 2.9))
	_wijs("blos_ver", Vector3(3.4, -1.0, -3.8))
	_wijs("blos", Vector3(3.2, -1.0, 4.0))
	for kant: float in [-1.0, 1.0]: _oor(kant)

## Een groot blad, breed onderaan, met een roze hart.
func _oor(kant: float) -> void:
	var hoed: bool = kleren.has("koksmuts") or kleren.has("hogehoed")
	var w := Vector3(-1.2, 3.0, kant * (3.0 if not hoed else 3.7))
	var r := Vector3(-0.10, 1.0, kant * (0.50 if not hoed else 0.74))
	var naar := Vector3(1.0, 0.0, kant * -0.15)
	if achter: naar = Vector3(-0.33, 0.0, 0.95) * kant      # plat naar je toe gedraaid, anders zie je ze op hun kant
	match p["oor"]:
		"perk": r = Vector3(-0.04, 1.0, kant * (0.34 if not hoed else 0.60))
		"vooruit": r = Vector3(0.30, 1.0, kant * (0.46 if not hoed else 0.70))
		"hang":
			r = Vector3(-0.18, -0.36, kant); w = Vector3(-1.0, 2.8, kant * 3.9)
			if not achter: r = Vector3(-0.20, -1.0, kant * 0.9); w = Vector3(-0.4, 3.4, kant * 4.0); naar = Vector3(0.9, 0.35, kant * 0.35)      # breed en slap, zoals op het portret
	if achter and p["oor"] != "hang": r = Vector3(kant * (0.36 if not hoed else 0.62), 1.0, kant * (0.36 if not hoed else 0.62)); w += Vector3(kant * (0.6 if not hoed else 1.6) + 0.6, 0, 0)
	if p["lig"]: r = Vector3(-0.42, 1.0, kant * 0.78); w = Vector3(-1.4, 2.8, kant * 3.2)
	r = r.normalized()
	var g := "oor%d" % kant
	var dwars := r.cross(naar)
	_blad(w + r * 4.2, r, dwars, Vector3(5.4, 2.5 if p["oor"] != "hang" else 3.0, 1.0), C["d"], g)
	_blad(w + r * 2.6, r, dwars, Vector3(3.4, 2.7, 1.1), C["d"], g, 0.8)
	_kleur(w + r * 4.1 + naar * 1.0, Vector3.ONE, C["e"], g)
	_vlek[-1][0] = (_T * Transform3D(_vlak(r, dwars), w + r * 3.9 + naar * 0.9)).affine_inverse()
	_vlek[-1][1] = Vector3(3.9, 1.55, 1.0)

# ------------------------------------------------------------------------------- kleding

func _kleed() -> void:
	var kop := _T
	for naam: String in kleren:
		var o: Dictionary = kleren[naam]
		match naam:
			"jas", "trui": _jas(o)
			"halsdoek", "sjaal": _doek(o)
			"strikje": _strikje(o)
			"koksmuts":
				_T = kop
				_bus(Vector3(-0.9, 5.2, 0), 1.7, 3.5, 3.5, Color("#ECE5DA"), "band", 0.5)
				_bol(Vector3(-0.9, 8.6, 0), Vector3(3.8, 2.6, 3.8), Color("#FFFBF4"), "muts")
				for i in 5: _bol(Vector3(-0.9, 8.9, 0) + Vector3(cos(TAU * i / 5.0 + 0.5), 0.0, sin(TAU * i / 5.0 + 0.5)) * 2.5, Vector3(2.2, 2.3, 2.2), Color("#FFFBF4"), "muts", 0.7)
				_bol(Vector3(-0.9, 10.4, 0), Vector3(2.8, 2.0, 2.8), Color("#FFFBF4"), "muts", 0.8)
			"hogehoed":
				_T = kop
				_bus(Vector3(-0.9, 4.3, 0), 0.5, 5.0, 5.0, o["kl"], "rand", 0.4)
				_bus(Vector3(-0.9, 7.9, 0), 3.6, 3.4, 3.7, o["kl"], "hoed", 0.5)
				_kleur(Vector3(-0.9, 5.9, 0), Vector3(9, 1.0, 9), o["band"], "hoed")
			"gerei": pass                              # zie _buidel()
			_: push_error("de kangoeroe heeft nog geen '%s': maak het in _kleed() in kern/gast/kangoeroe_rond.gd" % naam)

## Een jasje tot aan de buidel.
func _jas(o: Dictionary) -> void:
	_T = LIJF
	if o.has("bies"): _kleur(Vector3(0.6, 11.4, 0), Vector3(9.0, 6.6, 9.0), o["bies"], "lijf")
	_kleur(Vector3(0.6, 11.4, 0), Vector3(9.0, 5.7 if o.has("bies") else 6.2, 9.0), o["kl"], "lijf")
	_wijs("knoop0", Vector3(4.4, 10.6, 0))
	_wijs("knoop1", Vector3(4.6, 7.8, 0))

## Een doekje om de hals met een punt op de borst.
func _doek(o: Dictionary) -> void:
	_T = LIJF
	var kl: Color = o["kl"]
	_bol(Vector3(1.4, 14.8, 0), Vector3(3.9, 1.8, 4.1), kl, "doek")
	for i in 5: _staf(Vector3(4.4, 13.8 - i * 0.95, -2.6 + i * 0.62), Vector3(4.4, 13.8 - i * 0.95, 2.6 - i * 0.62), 1.05, 1.05, kl, "doek", 0.4)
	if o.has("stip"):
		for q in [[4.6, 14.4, 2.2], [5.4, 13.2, 0.2], [5.4, 11.2, 0.9], [2.2, 15.0, 4.0], [-2.6, 14.9, 0.8], [-0.4, 14.9, 4.0], [-0.4, 14.9, -4.0]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(0.8, 0.55, 0.55), o["stip"], "doek")

func _strikje(o: Dictionary) -> void:
	_T = LIJF
	for kant: float in [-1.0, 1.0]: _blad(Vector3(5.0, 13.6, kant * 1.9), Vector3(0, 0.15, kant), Vector3(0, 1, 0), Vector3(1.9, 1.5, 0.7), o["kl"], "strik")
	_bol(Vector3(5.4, 13.6, 0), Vector3(0.9, 0.9, 0.8), (o["kl"] as Color).darkened(0.15), "strik")

func _mand() -> void:
	var b := LIJF * Vector3(9.4, 9.6, 0)
	_wijs("bek", Vector3(9.4, 9.6, 0))
	_T = Transform3D.IDENTITY
	_mandje(b + Vector3(0.4, -4.6, 0))
	for kant: float in [-1.0, 1.0]: _staf(b + Vector3(0.2, 0, kant * 0.4), b + Vector3(0.4, -3.4, kant * 2.2), 0.45, 0.45, RIET_D, "hengsel")

## Wat hij draagt zit in zijn voorpootjes, niet in zijn bek.
func punten(naam: String) -> Dictionary:
	_handen = true
	var uit := super(naam)
	_handen = false
	return uit

var _handen := false

func _bouw(naam: String) -> Dictionary:
	var uit := super(naam)
	if _handen: _punt["bek"] = LIJF * Vector3(8.4, 9.0, 0); uit["merken"]["bek"] = Maat.punt(Vector3(Art.DIER_ANKER.x, 0, Art.DIER_ANKER.y)) + _punt["bek"] * Maat.MAAT * groot
	return uit

# --------------------------------------------------------------------- het gezicht, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"N": NEUS_K, "n": NEUS_K.lightened(0.35), "m": NEUS_K.lerp(C["l"], 0.25), "M": Color("#8C4650"), "T": Color("#EE93A0"), "p": Color("#EFA08F"), "g": Color("#F4CB58"), "h": Color("#9CC8E8"), "s": Color("#6A5E5A")}
	if "blos" in trek or int(p["oog"]) == 1:
		_erop(img, z, "blos", ["ppp", "ppp"], K, o, spiegel)
		_erop(img, z, "blos_ver", ["pp", "pp"], K, o, spiegel)
	_ogen_erop(img, z, o, spiegel)
	if int(p["oog"]) == 2:                      # sip: wenkbrauwtjes die in het midden omhoog staan
		var w := {"b": (C["d"] as Color).darkened(0.25)}
		_erop(img, z, "oog", ["..bb", "bb.."], w, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb.", "..b"], w, o, spiegel, Vector2i(0, -4))
	var bek: Array = {1: ["m.....m", "mMMMMMm", ".MTTTM.", "..MMM.."], 2: [".mmmm.", "m....m"], 3: [".MMMM.", "MMMMMM", "MMTTMM", ".MTTM."]}.get(int(p["mond"]), ["...m...", "m..m..m", ".mm.mm."])
	_erop(img, z, "mond", bek, K, o, spiegel)
	_erop(img, z, "neus", [".NnnN.", "NNNNNN", "NNNNNN", ".NNNN."], K, o, spiegel)
	if "krulsnor" in trek: _erop(img, z, "mond", ["s.........s", ".sss.s.sss.", "..sssssss.."], K, o, spiegel, Vector2i(0, -1))
	for q in ["jas", "trui"]:
		if kleren.has(q) and kleren[q].has("knoop") and not kleren.has("gerei"):
			for i in 2: _erop(img, z, "knoop%d" % i, ["kk", "kk"], {"k": kleren[q]["knoop"]}, o, spiegel)

const NEUS_K := Color("#5E463E")
