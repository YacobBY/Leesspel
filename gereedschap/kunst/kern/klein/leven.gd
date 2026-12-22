# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/beestjes.gd"
## Klein leven met een lijf, naast de beestjes uit beestjes.gd: vogels, mol, egeltje, sneeuwhoen, en een paar vreemde snuiters (een sok met iemand
## erin, een slak met een echt huis, een kikker aan een paraplu). Zelfde vormen, zelfde maat en licht. onderdelen/leven.gd maakt er het vel van; wat
## te klein is voor een lijf staat in leven_plat.gd. Een nieuw beest: een functie met zijn naam, en een regel in SOORTEN.

const SOORTEN := {
	"mus": ["rust", "kijk", "pik", "hup", "vliegA", "vliegB", "badA", "badB"],
	"merel": ["rust", "kijk", "pik", "trek", "slok", "hup", "vliegA", "vliegB"],
	"kwikstaart": ["rust", "wip", "pik", "loopA", "loopB", "vliegA", "vliegB"],
	"mol": ["hoop", "piep", "op", "kijk", "wuif"],
	"egeltje": ["rust", "loopA", "loopB", "snuffel", "bol"],
	"egeltje@blad": ["rust", "loopA", "loopB", "snuffel", "bol"],
	"sneeuwhoen": ["rust", "kijk", "loopA", "loopB", "duik"],
	"sok": ["rust", "hurk", "hup", "kiek"],
	"huisslak": ["rust", "kruipA", "kruipB", "weg"],
	"parakikker": ["A", "B"],
}

func vorm() -> void:
	C = {"l": Color("#FFF6EA")}
	match naam:
		"mus": _vogel({"rug": Color("#B98C62"), "vl": Color("#7E5D45"), "borst": Color("#EADBC6"), "buik": Color("#F6EBDB"), "kruin": Color("#A9A3A8"), "wang": Color("#F3E8DA"), "bef": Color("#8A7068"), "sn": Color("#8A6A50"), "streep": Color("#F3E8DA")})
		"merel": _vogel({"rug": Color("#5D566B"), "vl": Color("#49435A"), "borst": Color("#645D73"), "buik": Color("#6C657B"), "sn": Color("#F6AE45"), "ring": Color("#D39A4E"), "lang": 0.8})
		"kwikstaart": _vogel({"rug": Color("#A9B1C2"), "vl": Color("#6C7488"), "borst": Color("#5A5868"), "buik": Color("#FBF7F0"), "kruin": Color("#5A5868"), "wang": Color("#FFFDF6"), "sn": Color("#4E4A58"), "lang": 3.2, "slank": 0.86})
		_: call(naam)

# ------------------------------------------------------------------------- vogels

## Een vogeltje in de kleuren van `K`; `lang` maakt de staart langer, `slank` het lijf smaller.
func _vogel(K: Dictionary) -> void:
	var vliegt := doet.begins_with("vlieg")
	var badt := doet.begins_with("bad")
	var trekt := doet == "trek"
	var pikt := doet == "pik" or trekt
	var los := vliegt or doet == "hup"
	var s1: float = K.get("slank", 1.0)
	var stap := 1.0 if doet == "loopA" else (-1.0 if doet == "loopB" else 0.0)
	_lijf(0.12, 1.4 if doet == "hup" else (-0.6 if vliegt else (-1.5 if badt else 0.0)))
	if not vliegt and not badt: _paar(func(s: float):
		var x := s * stap * 1.7
		_staf(Vector3(0.0, 2.2, s * 1.4), Vector3((0.3 if not los else -1.2) + x, 0.45, s * 1.4), 0.4, 0.4, Color("#9A6B52"), "poot")
		_staf(Vector3((-0.5 if not los else -1.4) + x, 0.3, s * 1.4), Vector3((1.6 if not los else -0.4) + x, 0.3, s * 1.6), 0.4, 0.4, Color("#9A6B52"), "poot"))
	var helt := -0.38 if pikt else (0.1 if vliegt or badt else 0.30)
	if trekt: helt = -0.05
	_bol(Vector3(-0.8, 4.7, 0), Vector3(4.3, 3.2 * s1, 3.2 * s1), K.rug, "kop", 1.6, Vector3(0, 0, helt))
	_kleur(Vector3(2.4, 3.8, 0.3) if not pikt else Vector3(3.0, 2.8, 0.2), Vector3(2.9, 3.2, 3.6), K.borst, "kop")
	_kleur(Vector3(0.0, 1.8, 0), Vector3(3.8, 1.8, 3.4), K.buik, "kop")
	var lang: float = K.get("lang", 0.0)
	var st := Vector3(-1, 0.75 if pikt and not trekt else (0.95 if doet == "wip" else (0.25 if vliegt or badt else 0.05)), 0)
	_blad(Vector3(-4.2, 4.4 if not pikt or trekt else 6.2, 0) + st.normalized() * (2.4 + lang * 0.7), st, Vector3(0, 0, 1), Vector3(3.0 + lang * 0.7, 1.15, 0.6), K.vl, "staart")
	# kop
	var km := Vector3(4.4, 4.6, 0.4) if doet == "pik" else Vector3(2.0, 8.0 + (0.8 if doet == "kijk" else 0.0), 0)
	if trekt: km = Vector3(3.6, 5.6, 0.3)
	if doet == "slok": km = Vector3(1.6, 8.3, 0)
	_deel(km, {"pik": 0.30, "trek": 0.62, "slok": -0.55}.get(doet, 0.0), {"kijk": 0.10, "pik": 0.75, "trek": 0.7}.get(doet, 0.62), 0.0 if doet != "kijk" else -0.22)
	_bol(Vector3.ZERO, Vector3(3.15, 2.95, 3.15), K.rug, "kop", 1.4)
	if K.has("kruin"): _kleur(Vector3(-0.9, 2.9, 0), Vector3(3.3, 1.7, 2.5), K.kruin, "kop")
	if K.has("wang"): _kleur(Vector3(1.5, -0.3, 0), Vector3(2.9, 2.1, 4.0), K.wang, "kop")
	if K.has("bef"): _kleur(Vector3(2.4, -2.5, 0), Vector3(1.5, 1.0, 1.3), K.bef, "kop")
	_staf(Vector3(2.7, -0.4, 0), Vector3(4.5, -0.6, 0), 0.85, 0.3, K.sn, "snavel")
	if trekt: _staf(Vector3(4.4, -0.7, 0), Vector3(6.9, -2.6, 0), 0.5, 0.5, Color("#EE9AA4"), "worm")
	if doet == "slok": _staf(Vector3(4.2, -0.4, 0), Vector3(4.9, -2.4, 0.4), 0.5, 0.45, Color("#EE9AA4"), "worm")
	if K.has("ring") and not badt and doet != "slok" and not achter:
		for q: float in [-2.05, 2.05]: _stip(Vector3(2.3, 0.6, q), [".rr..", "rrrr.", "rrrr.", "rrrr.", ".rr.."] if q > 0.0 else [".r.", "rrr", "rrr", ".r."], {"r": K.ring})
	_kijkers(Vector3(2.3, 0.6, 2.05), "blij" if badt or doet == "slok" else "open")
	_terug()
	_paar(func(s: float):
		if doet == "vliegA": _blad(Vector3(-1.2, 8.8, s * 4.0), Vector3(-0.35, 1.0, s * 0.45), Vector3(1, 0, 0), Vector3(4.0, 2.1, 0.6), K.vl, "vleugel")
		elif doet == "vliegB": _blad(Vector3(-1.2, 3.8, s * 5.6), Vector3(-0.35, -0.4, s), Vector3(1, 0, 0), Vector3(3.8, 2.1, 0.6), K.vl, "vleugel")
		elif doet == "hup" or doet == "badA": _blad(Vector3(-1.8, 5.6, s * 4.2), Vector3(-0.8, -0.1, s * 0.6), Vector3(0.3, 1, 0), Vector3(3.4, 1.7, 0.7), K.vl, "vleugel")
		elif doet == "badB": _blad(Vector3(-1.0, 6.6, s * 4.4), Vector3(-0.3, 0.7, s), Vector3(1, 0, 0), Vector3(3.2, 1.7, 0.7), K.vl, "vleugel")
		else:
			_bol(Vector3(-1.8, 4.7 + (0.8 if doet == "pik" else 0.0), s * 2.75 * s1), Vector3(3.3, 1.75, 1.0), K.vl, "vleugel", 0.0, Vector3(0, s * 0.12, helt))
			if K.has("streep"): _kleur(Vector3(-0.6, 5.1, s * 3.7), Vector3(0.7, 1.4, 1.4), K.streep, "vleugel"))

# ------------------------------------------------------------------------- mol

## Alleen de bult, een neus, of hij komt er helemaal uit tot zijn buik.
func mol() -> void:
	var a := Color("#A47C61")
	var ad := Color("#8A6552")
	var vel := Color("#77708C")
	var r := Color("#F2A5AF")
	_lijf(0.785)
	_bol(Vector3(0, 0.4, 0), Vector3(6.6, 3.0, 6.4), a, "kop", 0.8)
	for q in [[4.6, 1.0, 3.6, 1.7], [-3.8, 1.2, 4.2, 1.6], [5.4, 0.8, -2.6, 1.5], [2.2, 1.2, 5.6, 1.3], [-5.6, 0.8, 0.2, 1.7]]: _bol(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], ad if int(q[3] * 10) % 2 else a, "kluit", 0.4)
	if doet == "hoop":
		_bol(Vector3(0, 2.6, 0), Vector3(3.4, 1.9, 3.3), a, "kop", 1.2)
		return
	var y := 3.2 if doet == "piep" else 6.6
	if doet != "piep":
		_staf(Vector3(-0.3, 1.0, 0), Vector3(0, y - 1.0, 0), 3.5, 3.1, vel, "lijf", 1.0)
	_deel(Vector3(0.2, y, 0), -0.10, {"kijk": -0.75, "wuif": 0.15}.get(doet, 0.0))
	_bol(Vector3.ZERO, Vector3(3.5, 3.2, 3.3), vel, "lijf", 1.0)
	_staf(Vector3(1.8, -0.2, 0), Vector3(4.2, 0.2, 0), 2.1, 1.2, vel, "lijf", 1.2)
	_bol(Vector3(5.2, 0.4, 0), Vector3(1.25, 1.15, 1.3), r, "neus")
	_kijkers(Vector3(3.1, 0.8, 1.9), "dicht" if doet != "wuif" else "blij")
	_helm()
	_terug()
	if doet == "piep":
		_paar(func(s: float): _bol(Vector3(2.6, 2.9, s * 3.6), Vector3(1.3, 0.9, 1.3), r, "hand"))
		return
	_paar(func(s: float):
		if doet == "wuif" and s > 0.0:
			_staf(Vector3(0.6, 4.2, 2.8), Vector3(1.4, 6.9, 5.6), 1.2, 1.1, vel, "arm")
			_bol(Vector3(1.5, 8.2, 6.4), Vector3(1.3, 1.9, 1.7), r, "hand")
		else:
			_staf(Vector3(0.6, 4.2, s * 2.7), Vector3(2.2, 3.3, s * 4.0), 1.2, 1.0, vel, "arm")
			_bol(Vector3(2.9, 2.9, s * 4.4), Vector3(1.4, 0.9, 1.5), r, "hand"))

## Zijn blauwe helm met een deuk, zonder lamp (zie ook kern/mol_helm.gd).
func _helm() -> void:
	var b: Array = preload("res://kern/palet.gd").BLAUW
	_bol(Vector3(-0.8, 3.4, 0), Vector3(3.2, 3.0, 3.2), b[3], "helm")
	_bus(Vector3(-0.8, 3.0, 0), 0.4, 3.8, 3.8, b[4], "helm", 0.35)
	_kleur(Vector3(1.0, 5.2, 1.7), Vector3(1.0, 0.9, 1.2), b[5], "helm")

# ------------------------------------------------------------------------- egeltje

func egeltje() -> void:
	var st := Color("#A5806A")
	var sd := Color("#7F6057")
	var g := Color("#F4DFC2")
	_lijf(0.18, 0.0 if doet != "bol" else -0.4)
	var wip := 0.4 if doet == "loopB" else 0.0
	var bol := doet == "bol"
	var m := Vector3(-0.9, 4.3 + wip, 0) if not bol else Vector3(0, 4.6, 0)
	var r := Vector3(5.4, 4.1, 4.4) if not bol else Vector3(4.9, 4.6, 4.7)
	_bol(m, r, st, "kop", 0.4)
	# stekels: korte staafjes over de rug, om en om licht en donker
	for i in 58:
		var h := i * 2.399963
		var v := 1.0 - (i + 0.5) / 58.0 * (1.45 if not bol else 1.8)
		var w := sqrt(maxf(0.0, 1.0 - v * v))
		var n := Vector3(cos(h) * w, v, sin(h) * w)
		if not bol and n.x > 0.62 - maxf(0.0, n.y) * 0.25: continue
		var q := m + n * r * 0.93
		var ri := (n * Vector3(1, 1.0, 1) + Vector3(-0.55 if not bol else 0.0, 0.25, 0)).normalized()
		_staf(q, q + ri * 1.75, 0.62, 0.22, sd if i % 3 else Color("#C6A186"), "stekel%d" % (i % 2), 0.2)
	if bol:
		_bol(Vector3(3.6, 3.4, 1.6), Vector3(1.6, 1.3, 1.5), g, "snuit")
		_stip(Vector3(5.0, 3.5, 1.7), [".nn", ".nn"], {"n": Color("#5B454B")})
		return
	var laag := -1.4 if doet == "snuffel" else 0.0
	var stap := 1.0 if doet == "loopA" else (-1.0 if doet == "loopB" else 0.0)
	_paar(func(s: float):
		_bol(Vector3(2.4 + s * stap * 1.2, 0.6, s * 2.3), Vector3(1.3, 0.7, 1.0), Color("#C99B80"), "poot")
		_bol(Vector3(-2.8 - s * stap * 1.2, 0.6, s * 2.5), Vector3(1.4, 0.7, 1.0), Color("#C99B80"), "poot"))
	_deel(Vector3(3.6, 3.7 + laag * 0.6 + wip, 0.2), 0.12 - laag * 0.14, 0.42)
	_bol(Vector3.ZERO, Vector3(2.9, 2.7, 2.9), g, "snuit", 1.2)
	_staf(Vector3(1.4, -0.5, 0), Vector3(4.0, -0.7, 0), 1.7, 0.8, g, "snuit", 1.2)
	_paar(func(s: float): _bol(Vector3(-0.8, 2.2, s * 2.3), Vector3(0.9, 1.1, 1.0), Color("#D9AE94"), "oor"))
	_kijkers(Vector3(2.0, 0.7, 1.8), "open" if doet != "snuffel" else "dicht")
	_stip(Vector3(4.9, -0.4, 0), ["nn", "nn"], {"n": Color("#5B454B")})
	_terug()
	if kleur == "blad":
		_blad(Vector3(-1.4, 9.9 + wip, 0.8), Vector3(1, 0.45, -0.5), Vector3(0.5, -0.5, 1), Vector3(3.3, 2.2, 0.5), Color("#F0A05A"), "blad")
		_staf(Vector3(-4.0, 9.0 + wip, 2.0), Vector3(-5.6, 9.2 + wip, 2.8), 0.4, 0.3, Color("#B8704E"), "blad")
		_kleur(Vector3(-1.4, 9.9 + wip, 0.8), Vector3(3.4, 1.8, 0.4), Color("#DB7F4C"), "blad", Vector3(0, 0.46, 0.35))

# ------------------------------------------------------------------------- sneeuwhoen

func sneeuwhoen() -> void:
	var w := Color("#F7F9FF")
	var wd := Color("#D3DEEF")
	var stap := 1.0 if doet == "loopA" else (-1.0 if doet == "loopB" else 0.0)
	if doet == "duik":                # alleen zijn ogen en kruin steken nog uit de sneeuw
		_lijf(0.3, -1.4)
		_bol(Vector3(-0.5, 1.2, 0), Vector3(6.0, 1.5, 5.4), Color("#EDF3FB"), "sneeuw", 0.6)
		_deel(Vector3(0.6, 3.0, 0), -0.1, 0.55)
		_bol(Vector3.ZERO, Vector3(3.1, 2.8, 3.0), w, "kop", 0.8)
	else:
		_lijf(0.2)
		_paar(func(s: float):
			_bol(Vector3(s * stap * 1.7 + 0.5, 0.7, s * 1.8), Vector3(1.9, 0.8, 1.2), wd, "poot"))
		_bol(Vector3(-1.2, 4.6, 0), Vector3(5.4, 3.8, 4.1), w, "kop", 1.8, Vector3(0, 0, 0.16))
		_blad(Vector3(-7.0, 4.6, 0), Vector3(-1, 0.3, 0), Vector3(0, 0, 1), Vector3(2.4, 1.6, 0.8), Color("#8E8AA0"), "staart")
		_paar(func(s: float): _bol(Vector3(-2.0, 4.8, s * 3.3), Vector3(3.7, 2.2, 1.1), wd, "vleugel", 0.0, Vector3(0, s * 0.12, 0.05)))
		for q in [[-3.6, 8.2, 1.0], [-1.6, 8.6, -0.8], [-0.4, 8.2, 1.4], [-5.0, 7.0, -0.6]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(0.75, 1.0, 0.75), Color("#B9A79C"), "kop")
		_staf(Vector3(1.6, 5.8, 0), Vector3(3.4, 9.6, 0), 2.5, 1.9, w, "kop", 1.6)
		_deel(Vector3(3.7, 10.4 + (0.9 if doet == "kijk" else 0.0), 0), 0.0, 0.5 if doet != "kijk" else 0.0)
		_bol(Vector3.ZERO, Vector3(2.6, 2.4, 2.5), w, "kop", 1.0)
	_staf(Vector3(2.0, -0.4, 0), Vector3(3.7, -0.9, 0), 0.85, 0.35, Color("#7E768C"), "snavel")
	_kijkers(Vector3(1.8, 0.4, 1.6), "open")
	_paar(func(s: float): _stip(Vector3(1.6, 1.9, s * 1.4), ["rrr"] if s > 0 else ["rr"], {"r": Color("#EC7468")}))

# ------------------------------------------------------------------------- de sok

## Een gestreepte sok die uit zichzelf rondhupt. Wie goed kijkt ziet twee pootjes; wie hem aantikt ziet een neus.
func sok() -> void:
	var a := Color("#F6EBDB")
	var b := Color("#E58C94")
	var h := -1.6 if doet == "hurk" else 0.0
	_lijf(0.35, 2.0 if doet == "hup" else 0.0)
	_paar(func(s: float):
		_bol(Vector3(1.6 + s * 0.6, 0.6, s * 1.6), Vector3(1.5, 0.7, 1.0), Color("#F3A9BA"), "poot"))
	_staf(Vector3(-0.6, 2.9, 0), Vector3(3.6, 2.8, 0), 2.5, 2.3, a, "kop", 0.8)
	_staf(Vector3(-0.9, 3.0, 0), Vector3(-1.6, 11.6 + h, 0), 2.5, 2.7, a, "kop", 1.2)
	_kleur(Vector3(5.4, 2.6, 0), Vector3(1.9, 3.2, 3.2), b, "kop")
	_kleur(Vector3(-3.0, 1.4, 0), Vector3(1.7, 2.0, 3.0), b, "kop")
	for i in 3: _kleur(Vector3(-1.3, 6.0 + i * 2.3 + h * (0.3 + i * 0.3), 0), Vector3(4.0, 0.62, 4.0), b, "kop")
	_bus(Vector3(-1.6, 12.4 + h, 0), 1.2, 3.1, 3.3, b, "boord", 0.6)
	if doet == "kiek":
		_deel(Vector3(-1.3, 14.6, 0.2), -0.1, 0.6)
		_bol(Vector3.ZERO, Vector3(2.6, 2.3, 2.5), Color("#CDBDB4"), "muis")
		_staf(Vector3(1.2, -0.4, 0), Vector3(3.1, -0.5, 0), 1.3, 0.7, Color("#EDE2D6"), "muis", 0.8)
		_paar(func(s: float): _bol(Vector3(-0.6, 2.4, s * 2.2), Vector3(0.8, 1.9, 1.8), Color("#F2B4BE"), "oor"))
		_kijkers(Vector3(1.7, 0.5, 1.4), "open")
		_stip(Vector3(3.8, -0.3, 0), ["pp"], {"p": Color("#E0879E")})

# ------------------------------------------------------------------------- een slak met een echt huis

func huisslak() -> void:
	var lijf := Color("#F3D9A8")
	var weg := doet == "weg"
	var u := 1.0 if doet == "kruipB" else 0.0
	var y := 1.6 if not weg else 0.4
	_lijf(-0.32)
	var hx_ := -1.6
	_bus(Vector3(hx_, y + 3.4, 0), 3.4, 3.6, 3.7, Color("#FBEFDC"), "huis", 0.4)
	_bus(Vector3(hx_, y + 8.6, 0), 2.6, 4.8, 0.7, Color("#E8806F"), "dak", 0.5)
	_bus(Vector3(hx_ - 2.2, y + 9.8, -1.2), 1.6, 0.8, 0.9, Color("#C98A78"), "schoorsteen", 0.2)
	_kleur(Vector3(hx_ + 0.2, y + 3.2, 3.6), Vector3(1.75, 1.75, 1.7), Color("#C98A6A"), "huis")
	_kleur(Vector3(hx_ + 0.2, y + 3.2, 3.6), Vector3(1.25, 1.25, 1.9), Palet.LICHT, "huis")
	_kleur(Vector3(hx_ + 3.4, y + 1.8, 0.6), Vector3(1.6, 2.5, 1.2), Color("#6FB5A4"), "huis")
	if weg:
		_bol(Vector3(2.9, 1.2, 0.6), Vector3(1.5, 1.1, 1.5), lijf, "kop")
		return
	_staf(Vector3(-7.4 + u * 1.2, 0.5, 0), Vector3(-2.0, 1.2, 0), 0.6, 2.0, lijf, "kop", 1.2)
	_staf(Vector3(-2.0, 1.2, 0), Vector3(4.6 + u, 1.2, 0), 2.0, 1.9, lijf, "kop", 1.2)
	_staf(Vector3(4.4 + u, 1.8, 0), Vector3(6.2 + u, 4.6, 0), 1.9, 2.2, lijf, "kop", 1.4)
	_deel(Vector3(6.2 + u, 5.0, 0), 0.0, 0.8)
	_bol(Vector3.ZERO, Vector3(2.4, 2.3, 2.5), lijf, "kop", 1.0)
	_paar(func(s: float):
		_staf(Vector3(0.2, 1.4, s * 1.2), Vector3(0.6 + u * 0.3, 4.6, s * 1.9), 0.6, 0.55, lijf, "kop", 0.3)
		_bol(Vector3(0.7 + u * 0.3, 5.6, s * 2.0), Vector3.ONE * 1.35, Color("#FFFDF6"), "oog"))
	_stip(Vector3(1.8 + u * 0.3, 5.7, -2.0), ["XX", "XX"])
	_stip(Vector3(1.8 + u * 0.3, 5.7, 2.0), ["XX", "XX"])
	_stip(Vector3(2.3, -0.3, 0), ["m..m", ".mm."], {"m": Color("#A06A52")})

# ------------------------------------------------------------------------- een kikker aan een paraplu

func parakikker() -> void:
	var g := Color("#8FCB6E")
	var gd := Color("#6FAE5C")
	var z := 1.0 if doet == "A" else -1.0
	_lijf(0.45)
	_bol(Vector3(0.4, 4.6, 0), Vector3(2.7, 3.0, 2.7), g, "kop", 1.2)
	_bol(Vector3(0.9, 7.4, 0), Vector3(3.2, 2.4, 3.4), g, "kop", 1.2)
	_kleur(Vector3(2.4, 4.4, 0), Vector3(2.2, 3.0, 2.4), Color("#F1F5BE"), "kop")
	_paar(func(s: float):
		_bol(Vector3(1.2, 9.8, s * 2.1), Vector3.ONE * 1.6, g, "oog")
		_staf(Vector3(-0.2, 2.8, s * 1.8), Vector3(0.6 + z * s * 0.8, 0.0, s * 2.2), 0.9, 0.7, gd, "been")
		_bol(Vector3(1.2 + z * s * 0.9, -0.0, s * 2.4), Vector3(1.4, 0.6, 1.1), g, "been"))
	_kijkers(Vector3(2.4, 10.1, 2.2), "blij")
	_stip(Vector3(3.8, 6.9, 0), ["m....m", ".mmmm."], {"m": Color("#4F8450")})
	_staf(Vector3(0.4, 5.0, 2.4), Vector3(0.2, 13.4, 2.6), 0.85, 0.75, gd, "arm")
	_staf(Vector3(0.2, 11.4, 2.8), Vector3(0.0, 23.0, 1.6), 0.42, 0.42, Color("#9A7450"), "steel")
	_bus(Vector3(0.0, 22.4, 1.6), 2.6, 8.4, 1.0, Color("#F3A9BA"), "scherm", 1.0)
	for i in 4:
		var h := i * PI / 4.0 + 0.2
		_kleur(Vector3(cos(h) * 6.0, 21.4, 1.6 + sin(h) * 6.0), Vector3(2.1, 4.0, 2.1) , Color("#FFF1E2"), "scherm")
		_kleur(Vector3(-cos(h) * 6.0, 21.4, 1.6 - sin(h) * 6.0), Vector3(2.1, 4.0, 2.1), Color("#FFF1E2"), "scherm")
	_bol(Vector3(0.0, 25.4, 1.6), Vector3.ONE * 0.8, Color("#9A7450"), "steel")
