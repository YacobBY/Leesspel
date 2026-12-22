# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## DE GANS: een ei op twee oranje pootjes, een lange hals, een breed snaveltje en een kuifje van twee veren, net als op het portret.
## Hij tekent zichzelf uit gladde vormen (kern/dier_rond.gd), dus niet met voxels; ogen, neusgaatjes, wimpers en brillen zijn pixels.
## Zijn vleugels zijn zijn armen. Alles wat een houding anders maakt staat in DOE. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij
## (+ = de kant die je ziet); 1 maat = 1,5 kunstpixel. Kleding: kleed(); de kleuren daarvan komen uit gasten_kostuum.gd.
const Rond := preload("res://kern/dier_rond.gd")
const Art := preload("res://kern/art.gd")
const Kostuum := preload("res://kern/gasten_kostuum.gd")

const PAL := {"b": Color("#FDF8EA"), "d": Color("#E0D8C2"), "e": Color("#F6A957"), "l": Color("#FFFCF4")}
const SJAAL := {}
const BLOS := Color("#F8B9B4")
const KEEL := Color("#7A3340")
const TONG := Color("#EE93A0")
const GOUD := Color("#F2C04A")
const PAREL := Color("#FFFBF0")
const INKT := Color("#4F3D37")
const GLAS := Color("#DDF1F4")

static var _wie := {}              ## een gans per kostuum

static func plaat(houding: String, rot := 0, pak := "", vacht := "", trek: Array = [], _acc := "") -> Art.Plaat:
	return _gans(pak, vacht, trek).beeld(houding, rot)

static func _gans(pak: String, vacht: String, trek: Array) -> Gans:
	var sl := "%s/%s/%s" % [pak, vacht, trek]
	if not _wie.has(sl):
		var g := Gans.new()
		g.C = load("res://kern/gasten.gd").palet("gans", vacht)
		g.geg = {"kleuren": g.C}
		g.trek = trek
		g.groot = 0.93                              # zijn hals is lang; zo blijft hij even hoog als de anderen
		for s in Kostuum.stukken("gans", pak): g.kleren[s[0]] = s[1]
		_wie[sl] = g
	return _wie[sl]

## {bek, rug}: per richting [x, y] in kunstpixels vanaf het voetpunt.
static func ankerpunten(houding: String) -> Dictionary: return _gans("", "", []).punten(houding)

## Per houding wat anders is dan in STIL. Hoeken in radialen.
## op: van de vloer; laag: het lijf zakt; helt: voorover; rol: opzij; kop: [vooruit, omhoog] vanaf rust; knik (voorover), draai (naar de kijker) en
## scheef van de kop; dicht en ver: [] = vleugel dicht, anders waar hij heen wijst [vooruit, omhoog, opzij]; til: een dichte vleugel iets los van het lijf;
## voetd en voetv: [vooruit, omhoog, tenen omhoog]; staart: [omhoog, opzij]; stand: "zit" = op de grond; kuif: 1 rust, 2 recht overeind, 0 plat.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.46, "scheef": 0.0, "dicht": [], "ver": [], "til": 0.0,
	"voetd": [0.0, 0.0, 0.0], "voetv": [0.0, 0.0, 0.0], "staart": [0.50, 0.0], "stand": "op", "kuif": 1, "bol": 0.0, "vracht": ""}
const HOOG := [-0.48, 1.0, 0.22]       ## omhoog over de rug, boven de staart uit
const WIJD := [-0.25, 0.22, 1.0]
const DOE := {
	"loopA": {"rol": 0.10, "kop": [1.2, -0.3], "voetv": [3.0, 0.9, 0.35], "voetd": [-1.6, 0.0, -0.15], "staart": [0.55, -0.35]},
	"loopM": {"op": 0.6, "kop": [0.2, 0.5], "voetd": [0.6, 1.0, -0.2]},
	"loopB": {"rol": -0.10, "kop": [1.2, -0.3], "voetd": [1.4, 0.8, 0.35], "voetv": [-1.6, 0.0, -0.15], "staart": [0.55, 0.35]},
	"kwispelA": {"staart": [0.95, -0.75], "scheef": 0.10, "rol": 0.05},
	"kwispelB": {"staart": [0.95, 0.75], "scheef": -0.10, "rol": -0.05, "kop": [0.0, 0.6]},
	"kijk": {"kop": [-0.6, 1.8], "draai": 0.86, "scheef": -0.14, "kuif": 2},
	"tril": {"kop": [-0.6, 0.8], "til": 0.5, "kuif": 2, "staart": [1.0, 0.4]},
	"praatA": {"kop": [0.8, 0.9], "knik": -0.12, "til": 0.8, "staart": [0.9, 0.0]},
	"praatB": {"kop": [0.3, -0.7], "knik": 0.08},
	"wijs": {"helt": 0.06, "kop": [-0.2, 0.8], "wijst": true},
	"wuifA": {"zwaait": [0.30, 0.95, 0.95], "rol": 0.06, "scheef": 0.10, "kop": [-0.4, 0.2]},
	"wuifB": {"zwaait": [0.72, 0.78, 0.85], "rol": 0.03, "scheef": 0.04, "kop": [-0.4, 0.2]},
	"blijA": {"dicht": [-0.4, -0.05, 1.0], "ver": [0.3, 0.2, 1.0], "scheef": 0.10, "staart": [1.0, -0.4]},
	"blijB": {"op": 1.4, "dicht": [-0.4, 0.32, 1.0], "ver": [0.3, 0.7, 1.0], "scheef": -0.10, "kop": [0.0, 0.8], "staart": [1.0, 0.4], "voetd": [0.0, 0.0, -0.3], "voetv": [0.0, 0.0, -0.3]},
	"juichA": {"op": 4.4, "dicht": HOOG, "ver": [0.22, 1.0, 0.90], "kop": [-0.4, 0.8], "knik": -0.22, "voetd": [-0.6, 0.0, -0.5], "voetv": [0.8, 0.4, -0.5], "staart": [0.3, 0.0], "kuif": 2},
	"juichB": {"dicht": WIJD, "ver": [0.0, 0.55, 1.0], "knik": -0.10, "scheef": 0.10, "kop": [0.0, 0.4]},
	"schrikA": {"op": 3.4, "helt": -0.22, "kop": [-2.4, 2.6], "dicht": [-0.55, 1.0, 0.65], "ver": [0.25, 0.75, 1.0], "knik": -0.05, "draai": 0.62, "voetd": [1.6, 0.0, 0.5], "voetv": [0.4, 0.8, 0.5],
		"staart": [1.5, 0.0], "kuif": 2},
	"schrikB": {"helt": -0.16, "kop": [-2.2, 1.6], "dicht": [-0.5, -0.02, 1.0], "ver": [0.2, 0.1, 1.0], "draai": 0.62, "staart": [1.4, 0.0], "kuif": 2, "voetd": [0.6, 0.0, 0.0]},
	"sip": {"laag": 0.8, "helt": 0.04, "kop": [2.2, 0.0], "knik": 0.46, "hangt": true, "staart": [-0.35, 0.0], "kuif": 0},
	"sjokA": {"laag": 0.8, "helt": 0.06, "rol": 0.07, "kop": [2.6, -0.6], "knik": 0.46, "hangt": true, "staart": [-0.35, -0.2], "kuif": 0, "voetv": [2.2, 0.3, 0.1], "voetd": [-1.8, 0.0, 0.0]},
	"sjokB": {"laag": 0.8, "helt": 0.06, "rol": -0.07, "kop": [2.6, -0.2], "knik": 0.46, "hangt": true, "staart": [-0.35, 0.2], "kuif": 0, "voetd": [2.2, 0.3, 0.1], "voetv": [-1.8, 0.0, 0.0]},
	"zit": {"stand": "zit", "kop": [-0.6, 0.4]},
	"zitsip": {"stand": "zit", "kop": [2.0, -2.0], "knik": 0.42, "hangt": true, "staart": [-0.1, 0.0], "kuif": 0},
	"slaaptA": {"stand": "zit", "kop": [0.6, -1.6], "knik": 0.44, "draai": 0.72, "staart": [0.2, 0.0], "kuif": 0},
	"slaaptB": {"stand": "zit", "kop": [0.6, -1.2], "knik": 0.41, "draai": 0.72, "staart": [0.3, 0.0], "kuif": 0, "bol": 0.55},
	"snuif": {"helt": 0.50, "kop": [5.6, -14.2], "knik": 0.34, "staart": [0.6, 0.0]},
	"hap1": {"helt": 0.46, "kop": [5.6, -12.0], "knik": 0.22, "staart": [0.6, -0.3]},
	"hap2": {"helt": 0.58, "kop": [5.8, -16.2], "knik": 0.50, "staart": [0.6, 0.3]},
	"sluipA": {"laag": 1.2, "helt": 0.06, "kop": [6.0, -7.4], "voetv": [2.6, 0.6, 0.2], "voetd": [-2.0, 0.0, 0.0], "staart": [0.0, 0.0], "til": 0.5},
	"sluipB": {"laag": 1.2, "helt": 0.06, "kop": [6.6, -7.0], "voetd": [2.6, 0.6, 0.2], "voetv": [-2.0, 0.0, 0.0], "staart": [0.0, 0.0], "til": 0.5},
	"strek": {"helt": 0.34, "laag": 0.6, "kop": [6.8, -9.0], "knik": -0.10, "dicht": [-0.9, 0.12, 0.8], "ver": [-0.9, 0.12, 0.8], "staart": [0.8, 0.0]},
	"draagt": {"kop": [-0.4, 1.0], "vracht": "mand"},
	"sjouw": {"vracht": "pak", "laag": 0.5},
	"fladderA": {"als": "loopA", "dicht": HOOG, "ver": [0.22, 1.0, 0.90], "rol": 0.0},
	"fladderB": {"als": "loopB", "dicht": WIJD, "ver": [0.0, 0.4, 1.0], "rol": 0.0},
}

# ---------------------------------------------------------------------------------------------------------------------------------- het dier

class Gans extends "res://kern/dier_rond.gd":
	var kleren := {}               ## naam -> opties
	var trek: Array = []
	var s := {}                    ## de stand, zie DOE
	var achter := false            ## van achteren is de hals korter, anders wordt hij een lama
	var _klaar := {}
	var _nu := ""

	func beeld(naam: String, rot: int) -> Art.Plaat:
		achter = rot in [1, 2]
		return plaat(naam, rot)

	func punten(naam: String) -> Dictionary:
		var uit := {"bek": [], "rug": []}
		for rot in 4:
			achter = rot in [1, 2]
			_bouw(naam)
			for m: String in uit:
				var q := _naar(_punt[m], 1 if achter else 0)
				uit[m].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
		return uit

	func _bouw(naam: String) -> Dictionary:
		if naam != _nu:
			_nu = naam
			_klaar = {}
		if not _klaar.has(achter):
			_kas = ["", {}]
			_klaar[achter] = [super._bouw(naam), _punt]
		_punt = _klaar[achter][1]
		return _klaar[achter][0]

	static func stand(naam: String) -> Dictionary:
		var s: Dictionary = DOE.get(naam, {})
		if s.has("als"): return STIL.merged(DOE[s["als"]], true).merged(s, true)
		for v in ["draagt", "sjouw"]:               # dezelfde pas, met iets erbij
			if naam.begins_with(v) and naam != v: return STIL.merged(DOE[naam.replace(v, "loop")], true).merged(DOE[v], true)
		return STIL.merged(s, true)

	func model() -> void:
		s = stand(_nu)
		var zit: bool = s["stand"] == "zit"
		var op: float = s["op"]
		var lijf := _stelsel(Vector3(-1.4, (4.9 if zit else 8.7 - s["laag"]) + op, -signf(s["rol"]) * 0.5), s["helt"] - (0.10 if zit else 0.17), 0.0, s["rol"])
		_poten(lijf, zit, op)
		_romp(lijf)
		var kop: Vector3 = Vector3(4.6, (18.0 if zit else 22.0) + op, 0) + Vector3(s["kop"][0], s["kop"][1], 0)
		kop.y += 8.0 * clampf((float(s["kop"][1]) + 8.0) / 8.0, 0.0, 1.0)                    # een lange ganzenhals; bij snuffelen en slapen telt dat niet
		if achter: kop += Vector3(-0.8, -2.0 if s["kop"][1] > -3.0 else 0.0, 0)
		if s["kop"][1] < -10.0: kop.y = maxf(kop.y, 5.2)
		_hals(lijf, kop)
		_kop(_stelsel(kop, s["knik"], s["draai"], s["scheef"]))
		for kant: float in [-1.0, 1.0]:
			var w: Array = s["dicht"] if kant > 0.0 else s["ver"]
			if s.has("wijst") and (kant > 0.0) == achter: w = [1.0, 0.36, 0.42] if achter else [1.0, 0.46, 0.50]        # altijd de vleugel die naast het lijf uitkomt
			if s.has("zwaait") and kant < 0.0: w = s["zwaait"] if not achter else [s["zwaait"][0] - 0.75, 1.0, 0.75]
			if achter and kant > 0.0 and not w.is_empty(): w = [1.0, 0.32 + maxf(w[1], 0.0) * 0.12, 0.60]        # anders zit hij voor de snavel of de poten
			if w.is_empty(): _vleugel_dicht(lijf, kant)
			else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
		_T = lijf
		_wijs("rug", Vector3(-1.0, 5.6, 0))
		_kleed(lijf)
		_vracht(lijf)

	# ------------------------------------------------------------------------------ lijf, poten, hals

	func _romp(t: Transform3D) -> void:
		_T = t
		var b: float = s["bol"]
		_bol(Vector3(0, 0.2, 0), Vector3(7.2, 4.9 + b, 5.2 + b * 0.6), C["b"], "lijf")
		_bol(Vector3(4.2, 1.0, 0), Vector3(4.4, 4.7 + b * 0.5, 4.6 + b * 0.5), C["b"], "lijf", 3.0)
		_bol(Vector3(-5.4, 1.2, 0), Vector3(3.6, 2.9, 3.4), C["b"], "lijf", 3.0)
		var omhoog: float = s["staart"][0]
		var zij: float = s["staart"][1]
		for i in [0, -1, 1]:                      # drie staartveren met een donkere punt
			var w := Vector3(-1.0, omhoog - absf(i) * 0.22, zij + i * 0.42).normalized()
			var m := Vector3(-7.2, 1.9, i * 1.3)
			_blad(m + w * 2.0, w, Vector3(0, 0, 1), Vector3(2.9, 1.5, 0.9), C["b"], "staart", 0.4)
			_kleur(m + w * 5.0, Vector3(2.6, 2.6, 2.6), C["d"], "staart")

	func _poten(t: Transform3D, zit: bool, op: float) -> void:
		for kant: float in [-1.0, 1.0]:
			var g := "poot%d" % kant
			var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
			var m := Vector3(0.0 + q[0], 0.9 + q[1] + op * 0.8, kant * 2.9)
			if zit: m = Vector3(5.4 if s["knik"] < 0.4 or s.has("hangt") else 0.6, 0.9, kant * 3.4)          # slaapt hij, dan zitten ze onder zijn lijf
			_T = Transform3D.IDENTITY
			if not zit: _staf(t * Vector3(-0.4, -3.0, kant * 2.6), m, 1.35, 1.2, C["e"], g)
			_T = _stelsel(m, -q[2], -0.16 * kant)
			_bol(Vector3(1.2, 0, 0), Vector3(2.8, 0.95, 2.1), C["e"], g, 0.5)
			for i in [-1, 0, 1]: _staf(Vector3(1.0, 0, i * 0.8), Vector3(3.7 - absf(i) * 0.5, -0.1, i * 2.0), 0.9, 0.85, C["e"], g, 0.5)

	## Een bocht van de borst naar de kop.
	func _hals(t: Transform3D, kop: Vector3) -> void:
		var a := t * Vector3(3.8, 2.6, 0)
		var laag := kop.y < a.y + 3.0
		var r1 := t.basis * (Vector3(1.0, 0.25, 0) if laag else Vector3(0.55, 1.0, 0))
		var d := a.distance_to(kop)
		var b := a + r1.normalized() * d * 0.4
		var c := kop + (Vector3(-1.0, 0.35, 0) if laag else Vector3(-0.35, -1.0, 0)).normalized() * d * 0.35
		_T = Transform3D.IDENTITY
		var was := a
		_halsbocht = []
		for i in 6:
			var u := (i + 1) / 6.0
			var q := a.bezier_interpolate(b, c, kop, u)
			_staf(was, q, lerpf(3.7, 2.0, minf(i / 3.0, 1.0)), lerpf(3.7, 2.0, minf((i + 1) / 3.0, 1.0)), C["b"], "lijf", 1.6)
			_halsbocht.append([q, (q - was).normalized()])
			was = q

	var _halsbocht: Array = []

	# ------------------------------------------------------------------------------------- vleugels

	## Dicht langs het lijf: een schouder en daaronder twee rijen slagpennen die naar achteren uitsteken.
	func _vleugel_dicht(t: Transform3D, kant: float) -> void:
		var g := "vleugel%d" % kant
		var hangt: bool = s.has("hangt")
		var til: float = s["til"]
		var doek := 1.0 if kleren.has("omslagdoek") else 0.0      # onder de doek zit hij wat lager en dichter tegen het lijf
		_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.35) * Basis(Vector3.BACK, 0.28 if hangt else -0.10), Vector3(3.2 - doek * 0.8, 2.2 - (0.8 if hangt else 0.0) - doek * 1.7, kant * (4.4 + til * 0.5 - doek * 0.3)))
		_blad(Vector3(-4.6, -2.9, kant * 0.5), Vector3(-1, 0.02, -kant * 0.10), Vector3(0, 1, 0), Vector3(4.0, 1.5, 0.8), C["d"], g + "c")
		_blad(Vector3(-6.0, -0.7, 0.0), Vector3(-1, 0.02, -kant * 0.10), Vector3(0, 1, 0), Vector3(4.2, 1.6, 0.9), C["d"], g + "b")
		_blad(Vector3(-3.6, -0.6, kant * 0.5), Vector3(-1, 0.02, 0), Vector3(0, 1, kant * 0.12), Vector3(5.2, 3.1, 1.5), C["b"], g)

	## Open: de arm langs `w`, en vier slagpennen in een waaier aan het eind.
	func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
		var g := "vleugel%d" % kant
		_T = t
		w = w.normalized()
		var naar := Vector3(-1.0, -0.35 if achter or w.y > 0.7 else 0.40, 0.0)          # de kant waar de veren heen hangen
		if w.x < -0.8 or w.x > 0.6: naar = Vector3(0, -1, 0)
		naar = (naar - w * naar.dot(w)).normalized()
		var m := Vector3(2.4, 2.6, kant * 4.0)
		for i in [3, 2, 1, 0]:
			var h: float = [0.0, 0.42, 0.86, 1.30][i]
			var v := w * cos(h) + naar * sin(h)
			var l: float = [3.9, 4.0, 3.8, 3.4][i]
			_blad(m + w * (8.0 - i * 1.7) + v * l * 0.8, v, naar * cos(h) - w * sin(h), Vector3(l, 1.55, 0.8), C["d"], g + "veer", 0.3)
		_blad(m + w * 4.6 + naar * 0.8, w, naar, Vector3(5.8, 2.9, 1.3), C["b"], g)

	# ------------------------------------------------------------------------------------------- kop

	func _kop(t: Transform3D) -> void:
		_T = t
		_bol(Vector3(0, 0, 0), Vector3(4.0, 3.9, 3.8), C["b"], "kop")
		_bol(Vector3(0.8, -1.4, 0), Vector3(3.6, 2.5, 3.5), C["b"], "kop", 1.5)
		var hoed: bool = kleren.has("plattepet")
		if not hoed:
			var k: Array = [[Vector3(-1.0, 0.5, 0.5), Vector3(-1.0, 0.7, -0.6)], [Vector3(-0.35, 1.0, 0.45), Vector3(0.1, 1.0, -0.55)], [Vector3(-0.1, 1.0, 0.35), Vector3(0.2, 1.0, -0.35)]][s["kuif"]]
			if achter: k = [Vector3(-0.6, 1.0, 0.1), Vector3(0.45, 1.0, 0.45)] if s["kuif"] > 0 else [Vector3(-1.0, 0.45, 0.0), Vector3(-0.4, 0.7, 0.8)]
			for i in 2: _blad(Vector3(-0.6, 4.2, 0) + (k[i] as Vector3).normalized() * 1.5, k[i], Vector3(0, 0, 1), Vector3(1.6 + 0.3 * s["kuif"], 0.9, 0.8), C["b"], "kop", 0.3)
		# de snavel: breed en plat, met een bult tussen de ogen
		var open_: float = {1: 0.9, 3: 2.2}.get(int(p["mond"]), 0.0)
		var onder: Color = (C["e"] as Color).darkened(0.14)
		if open_ > 0.0: _bol(Vector3(4.6, -2.7 - open_ * 0.25, 0), Vector3(2.6, 0.7 + open_ * 0.45, 2.2), KEEL, "keel")
		if open_ > 2.0: _kleur(Vector3(6.6, -4.1, 0), Vector3(2.4, 0.75, 1.6), TONG, "keel")
		var ot := _T
		_T = t * _stelsel(Vector3(3.6, -2.6 - open_ * 0.35, 0), open_ * 0.20)
		_bol(Vector3(1.1, -1.0 - open_ * 0.3, 0), Vector3(3.0, 0.9, 1.9), onder, "onder")
		_T = ot * _stelsel(Vector3(3.2, -1.2, 0), 0.16 - open_ * 0.08)
		_bol(Vector3(1.9, -0.3, 0), Vector3(3.7, 1.15, 2.1), C["e"], "snavel")
		_bol(Vector3(0.7, 0.8, 0), Vector3(2.1, 1.5, 1.5), C["e"], "snavel", 1.2)
		_wijs("gaatjes", Vector3(2.9, 1.0, 0.1))
		_wijs("bek", Vector3(5.0, -0.8, 0))
		_T = t
		_wijs("oog_ver", Vector3(3.4, 0.7, -2.3))
		_wijs("oog", Vector3(3.0, 0.7, 2.8))
		_wijs("blos", Vector3(2.6, -1.7, 3.6))
		_wijs("blos_ver", Vector3(3.0, -1.7, -3.5))
		_wijs("bril", Vector3(2.0, 4.7, 2.5))
		_wijs("bril_ver", Vector3(2.4, 4.7, -2.3))

	# --------------------------------------------------------------------------------------- kleding

	func _kleed(t: Transform3D) -> void:
		for naam: String in kleren:
			var o: Dictionary = kleren[naam]
			match naam:
				"omslagdoek": _doek(t, o)
				"parels": _parels(t)
				"trui": _trui(t, o)
				"sjaal": _sjaal(o)
				"plattepet": _pet(o)
				"bril", "bril_op": pass            # in pixels, zie _gezicht
				_: push_error("de gans heeft nog geen '%s': maak het in _kleed() in kern/gast/gans.gd" % naam)

	## Een omslagdoek over rug en schouders, met stippen langs de rand en twee punten die op de borst bij elkaar komen.
	func _doek(t: Transform3D, o: Dictionary) -> void:
		_T = t
		var kl: Color = o["kl"]
		_bol(Vector3(0.6, 2.0, 0), Vector3(7.0, 4.6, 7.4), kl, "doek")
		for kant: float in [-1.0, 1.0]:
			_staf(Vector3(3.4, 2.6, kant * 4.2), Vector3(7.6, -0.2, kant * 1.4), 2.6, 2.0, kl, "doek", 2.0)
		for i in 22:                              # twee rijen stippen
			var h := TAU * i / 22.0
			var y := 0.12 if i % 2 else 0.60
			var r := cos(y)
			_kleur(Vector3(0.6 + cos(h) * r * 7.0, 2.0 + sin(y) * 4.6, sin(h) * r * 7.4), Vector3(0.75, 0.75, 0.75), o["franje"], "doek")
		_bol(Vector3(9.4, 0.0, 0), Vector3(1.1, 1.2, 1.2), GOUD, "speld")

	func _om_hals(i: int, straal: float, zak: float) -> Array:
		var q: Vector3 = _halsbocht[i][0]
		var as_: Vector3 = (_halsbocht[i][1] as Vector3).lerp(Vector3(0.35, 1.0, 0).normalized(), 0.4).normalized()
		var voor := (Vector3(1, 0, 0) - as_ * as_.x).normalized()
		return [q - as_ * 0.4, voor * straal, Vector3(0, 0, straal), as_ * zak]

	## Een ketting die op de borst hangt: om en om een parel en een gouden kraal.
	func _parels(t: Transform3D) -> void:
		_T = t
		for i in 14:
			var h := TAU * i / 14.0
			_bol(Vector3(4.4, 5.0, 0) + Vector3(4.2, -2.4, 0) * cos(h) + Vector3(0, 0, 3.7) * sin(h), Vector3(1.05, 1.05, 1.05), PAREL if i % 2 else GOUD, "parel")

	func _trui(t: Transform3D, o: Dictionary) -> void:
		_T = t
		var g := ["lijf", "vleugel1", "vleugel-1"]
		for q in g:
			_kleur(Vector3(3.0, 0.4, 0), Vector3(9.4, 7.0, 14.0), o["kl"], q)
			for i in 4: _kleur(Vector3(3.0, -3.4 + i * 2.2, 0), Vector3(9.4, 0.55, 14.0), o["streep"], q)

	func _sjaal(o: Dictionary) -> void:
		_T = Transform3D.IDENTITY
		var r := _om_hals(0, 3.5, 0.6)
		for i in 12:
			var h := TAU * i / 12.0
			var h2 := TAU * (i + 1) / 12.0
			_staf(r[0] + r[1] * cos(h) + r[2] * sin(h) - r[3] * cos(h), r[0] + r[1] * cos(h2) + r[2] * sin(h2) - r[3] * cos(h2), 1.5, 1.5, o["kl"] if i % 2 else o["streep"], "sjaal")
		var a: Vector3 = r[0] + r[1] * 0.75 + r[2] * 0.85
		for i in 3: _staf(a + Vector3(0.35, -1.7, 0.25) * (i + 0.2), a + Vector3(0.35, -1.7, 0.25) * (i + 1), 1.4, 1.5, o["streep"] if i % 2 else o["kl"], "slip")

	func _pet(o: Dictionary) -> void:
		var t := _T
		_T = _stelsel(_kopmidden(), s["knik"], s["draai"], s["scheef"]) * _stelsel(Vector3(-0.8, 4.7, 0), -0.08)
		_bol(Vector3(4.0, -0.4, 0), Vector3(2.8, 0.8, 3.7), o["ruit"], "klep")
		_bol(Vector3(0.0, 0.7, 0), Vector3(5.3, 2.5, 5.2), o["kl"], "pet")
		for i in [-1, 1]:
			_kleur(Vector3(0, 1.4, i * 2.2), Vector3(5.0, 3.0, 0.4), o["ruit"], "pet")
			_kleur(Vector3(i * 2.0, 1.4, 0), Vector3(0.4, 3.0, 5.0), o["ruit"], "pet")
		_T = t

	func _kopmidden() -> Vector3: return _halsbocht[-1][0]

	func _vracht(t: Transform3D) -> void:
		if s["vracht"] == "mand":
			var b: Vector3 = _punt["bek"]
			_T = Transform3D(Basis.IDENTITY, b + Vector3(0.6, -6.6, 0))
			var riet := Color("#D9AE72")
			for kant: float in [-1.0, 1.0]: _staf(Vector3(0, 6.2, kant * 0.6), Vector3(0, 1.8, kant * 3.0), 0.6, 0.6, riet.darkened(0.16), "beugel", 0.4)
			_bol(Vector3(0, 2.0, 0), Vector3(3.2, 1.5, 3.2), Color("#F3A9BA"), "goed")
			_bus(Vector3(0, 0, 0), 2.0, 2.9, 3.5, riet, "mand", 0.6)
			_kleur(Vector3(0, 1.7, 0), Vector3(9, 0.7, 9), riet.darkened(0.16), "mand")
			_kleur(Vector3(0, -0.5, 0), Vector3(9, 0.45, 9), riet.darkened(0.10), "mand")
		elif s["vracht"] == "pak":
			_T = t
			var kl := Color("#8DBCE4")
			_bol(Vector3(-1.6, 7.6, 0), Vector3(4.4, 3.9, 4.4), kl, "pak")
			for q in [[2.2, 1.6, 2.6], [-1.6, 3.2, 1.6], [0.4, -0.6, 4.2], [-3.4, 0.4, 2.8], [2.0, 1.4, -2.2], [-3.0, 1.8, -2.2]]: _kleur(Vector3(-1.6, 7.6, 0) + Vector3(q[0], q[1], q[2]), Vector3(0.8, 0.8, 0.8), Color("#D5E8F8"), "pak")
			for kant: float in [-1.0, 1.0]: _blad(Vector3(-1.6, 12.2, kant * 1.3), Vector3(0, 0.8, kant), Vector3(1, 0, 0), Vector3(1.8, 1.1, 0.8), kl.darkened(0.08), "knoop")
			_wijs("rug", Vector3(-1.6, 5.4, 0))

	# --------------------------------------------------------------------------------------- pixels

	const OOG := {                               ## [dichtbij, ver]
		0: [[".XXX.", "XXXoX", "XXXoX", "XXXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", ".XX."]],
		-1: [["hhhhh", ".XXX.", "XXXoX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", ".XX."]],
		1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "X..X", "X..X", "...."]],
		2: [["ddddd", "ddddd", "XXXoX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", ".XX."]],
		3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
		4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
	}
	const BRIL := [[".#####.", "#lllll#", "#lllll#", "#lllll#", "#lllll#", "#lllll#", ".#####."], [".####.", "#llll#", "#llll#", "#llll#", "#llll#", "#llll#", ".####."]]
	const BRIL_OP := [["..####.", ".#gggg#", "##gggg#", ".#gggg#", "..####."], [".####.", "#gggg#", "#gggg#", "#gggg#", ".####."]]

	## Als _erop, maar het plaatje zelf spiegelt niet mee: de glans blijft rechtsboven.
	func _zet(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
		if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
		_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

	func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
		var oog := int(p["oog"])
		var huid: Color = C["b"]
		var kl := {"X": INKT, "o": Color.WHITE, "w": Color.WHITE, "h": huid, "d": huid.darkened(0.14), "r": BLOS, "n": (C["e"] as Color).darkened(0.38), "g": GLAS, "l": (C["l"] as Color).lerp(C["b"], 0.35)}
		var kijk: Array = OOG[oog]
		if kleren.has("bril") and oog in [0, -1, 2]: kijk = [[".XX.", "XXoX", "XXXX", ".XX."], [".X.", "XXo", "XXX", ".X."]]      # achter glas een maatje kleiner
		for naam: String in ["bril", "bril_op"]:
			if not kleren.has(naam): continue
			kl["#"] = (kleren[naam]["kl"] as Color).darkened(0.12)
			var op := naam == "bril_op"
			if op:                                # het bruggetje
				var a := _pix("bril_ver", z, o, spiegel)
				var b := _pix("bril", z, o, spiegel)
				for i in range(1, 12): img.set_pixelv(Vector2i(roundi(lerpf(a.x, b.x, i / 12.0)), roundi(lerpf(a.y, b.y, i / 12.0)) - (2 if oog in [2, 3] else 0)), kl["#"])
			else: kl["#"] = (kleren[naam]["kl"] as Color).lightened(0.15)
			_zet(img, z, "bril_ver" if op else "oog_ver", (BRIL_OP if op else BRIL)[1], kl, o, spiegel, Vector2i(0, -2 if op and oog in [2, 3] else 0), true)
			_zet(img, z, "bril" if op else "oog", (BRIL_OP if op else BRIL)[0], kl, o, spiegel, Vector2i(0, -2 if op and oog in [2, 3] else 0), true)
		if oog == 1 or "blos" in trek:
			_erop(img, z, "blos", [".rrr", "rrrr", ".rr."], kl, o, spiegel)
			_erop(img, z, "blos_ver", ["rr", "rr"], kl, o, spiegel)
		_zet(img, z, "oog_ver", kijk[1], kl, o, spiegel)
		_zet(img, z, "oog", kijk[0], kl, o, spiegel)
		if oog == 2:                                  # sip: wenkbrauwen die naar buiten afhangen, anders kijkt hij boos
			kl["b"] = huid.darkened(0.42)
			_erop(img, z, "oog", ["...bb", ".bb..", "b...."], kl, o, spiegel, Vector2i(0, -3))
			_erop(img, z, "oog_ver", ["bb..", "..b."], kl, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "gaatjes", ["n..n"], kl, o, spiegel)
		if "wimper" in trek and oog != 4:
			_erop(img, z, "oog", ["X......", ".X.....", "X......"], kl, o, spiegel, Vector2i(-1, -1 if oog != 3 else 1))
