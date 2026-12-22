# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/leven.gd"
## Los beeld van aflevering 5: het kikkerkoor (een kikker in drie maten en kleuren) en de bloempot met de helm. Voor een plek:
## `const Fig := preload("res://kern/figuren5.gd")` en in tabel() `.merged(Fig.tabel())`. Een kikker neemt {"doet": <stand>, "r": 3 of 0}:
## r = 3 kijkt naar links, 0 naar rechts. De standen staan in STANDEN; onderdelen/kikkers.gd bakt ze alle voor het spel (atlas `kikkers`).
##   voetpunt   zit, spring, lik, buig, knop: midden onder zijn lijf op het blad of de rand      kop: midden van de rand waar hij overheen kijkt
##              hangt, zakt: het punt waar haar poot het knopje van het koord vasthoudt           bloempot: midden onder de pot
const Helm := preload("res://kern/mol_helm.gd")
const Teken5 := preload("res://kern/teken.gd")

const KOOR: Dictionary = preload("res://kern/kikker_kleur.gd").KOOR
const STANDEN := {
	"boem": ["zit#0", "zit#1", "spring#0", "spring#1", "lik#0", "lik#1", "buig", "kop#0", "kop#1"],
	"hik": ["zit#0", "zit#1", "spring#0", "spring#1", "hoed#0", "hoed#1", "hik", "kop#0", "kop#1", "kop_sop#0", "kop_sop#1"],
	"piep": ["zit#0", "zit#1", "spring#0", "spring#1", "knop#0", "knop#1", "hangt#0", "hangt#1", "hangt#2", "zakt#0", "zakt#1"],
}
const KNOP := Color("#DE5E54")

static func tabel() -> Dictionary:
	return {"boem": func(p := {}): return kikker5("boem", p), "hik": func(p := {}): return kikker5("hik", p), "piep": func(p := {}): return kikker5("piep", p),
		"mol_bloempot": bloempot}

static func kikker5(wie: String, p := {}) -> Art.Plaat:
	var ik = load("res://kern/figuren5.gd").new()           # niet bewaren in een static var: dan lekt Godot bij het afsluiten
	ik.naam = "zanger"
	ik.kleur = wie
	ik.groot = KOOR[wie]["maat"]
	var h := str(p.get("doet", "zit#0"))
	var pl: Art.Plaat = ik.plaat(h, int(p.get("r", 3)))
	if h.begins_with("hangt") or h.begins_with("zakt"): return Art.Plaat.new(pl.img, pl.dx, pl.dy + roundi(TOUW5 * 2.0 * ik.SY))
	return pl

const TOUW5 := 34.0                ## wat hangt wordt zoveel hoger gebouwd: onder de vloer tekent de bakker niets

var K := {}

func zanger() -> void:
	K = KOOR[kleur]
	C = {"l": K.l}
	var w := doet.get_slice("#", 0)
	var n := int(doet.get_slice("#", 1)) if "#" in doet else 0
	match w:
		"zit", "hoed", "lik", "knop": _zit5(w, n)
		"buig": _buigt()
		"spring", "hik": _springt(n if w == "spring" else 2)
		"kop", "kop_sop": _kijkt_uit(n, w == "kop_sop")
		"hangt", "zakt": _ballon(w, n)

## Kop met midden op `m`: breed en plat, twee ronde ogen erbovenop. bek: dicht zing open lach; oog: kijk dicht blij groot
func _kikkerkop(m: Vector3, bek: String, oog: String, knik := 0.0, draai := 0.42, scheef := 0.0) -> void:
	_deel(m, knik, draai, scheef)
	_bol(Vector3(0, 0, 0), Vector3(5.0, 3.3, 5.9), K.b, "kop", 1.2)
	_kleur(Vector3(2.4, -2.6, 0), Vector3(5.0, 2.5, 6.4), K.l, "kop")
	_paar(func(s: float):
		_bol(Vector3(0.9, 3.5, s * 3.1), Vector3(2.35, 2.35, 2.3), K.b, "kop", 0.6))
	# de mond: een brede lijn met de hoeken omhoog
	if not achter:
		if bek == "open" or bek == "zing":
			_stip(Vector3(5.0, -0.9, 0), [".mmmmmm.", "mrrrrrrm", ".mtttrm.", "..mmmm.."] if groot > 0.8 else [".mmmm.", "mrttrm", ".mmmm."], {"m": K.m, "r": Color("#8C4650"), "t": Color("#EE8C9C")})
		else:
			for i in 15:
				var a := (i - 7) / 7.0 * 1.22
				_kleur(Vector3(cos(a) * 5.0, -0.5 + a * a * (0.95 if bek == "lach" else 0.62), sin(a) * 5.9), Vector3.ONE * (0.5 / groot), K.m, "kop")
		_paar(func(s: float): _stip(Vector3(4.0, 0.9, s * 4.3), ["pp"], {"p": Color("#F2A0A6")}))
		var kl := {"b": K.d}
		var groep := "groot" if groot > 0.8 else "klein"
		_stip(Vector3(2.7, 4.0, -3.5), OOG5[groep][oog][1], kl)
		_stip(Vector3(2.7, 4.0, 3.5), OOG5[groep][oog][0], kl)

## [dichtbij, ver]; b = het ooglid
const OOG5 := {
	"groot": {
		"kijk": [[".wwww.", "wwXXww", "wXXoXw", "wXXXXw", "wwXXww", ".wwww."], [".www.", "wwXXw", "wXoXw", "wXXXw", "wwXXw", ".www."]],
		"loom": [[".bbbb.", "bbbbbb", "wXXoXw", "wXXXXw", "wwXXww", ".wwww."], [".bbb.", "bbbbb", "wXoXw", "wXXXw", "wwXXw", ".www."]],
		"dicht": [["X....X", ".XXXX."], ["X...X", ".XXX."]],
		"blij": [[".XXXX.", "X....X"], [".XXX.", "X...X"]],
		"groot": [[".wwww.", "wwwwww", "wwXXww", "wwXXww", "wwwwww", ".wwww."], [".www.", "wwwww", "wwXXw", "wwXXw", "wwwww", ".www."]],
	},
	"klein": {
		"kijk": [[".www.", "wXXow", "wXXXw", "wXXXw", ".www."], [".ww.", "wXow", "wXXw", "wXXw", ".ww."]],
		"loom": [[".bbb.", "bbbbb", "wXXow", "wXXXw", ".www."], [".bb.", "bbbb", "wXow", "wXXw", ".ww."]],
		"dicht": [["X...X", ".XXX."], ["X..X", ".XX."]],
		"blij": [[".XXX.", "X...X"], [".XX.", "X..X"]],
		"groot": [[".www.", "wwwww", "wwXww", "wwwww", ".www."], [".ww.", "wwww", "wXww", "wwww", ".ww."]],
	},
}

func _rugstippen(l: Array) -> void:
	for q in l: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], K.d, "lijf")

func _keel(m: Vector3, r: float) -> void: _bol(m, Vector3(r * 0.95, r, r * 1.12), (K.l as Color).lerp(Color.WHITE, 0.45), "keel", 0.0)

## Een lange achterpoot: dij van de heup naar de knie, scheen terug, en een lange voet met tenen.
func _achterpoot(s: float, heup: Vector3, knie: Vector3, enkel: Vector3, teen: Vector3) -> void:
	var g := "been%d" % s
	_staf(heup, knie, 2.1, 1.55, K.b, g, 0.6)
	_staf(knie, enkel, 1.25, 0.85, K.b, g, 0.4)
	_staf(enkel, enkel.lerp(teen, 0.7), 0.8, 0.75, K.d, g, 0.3)
	for z: float in [-1.0, 0.0, 1.0]: _bol(teen + Vector3(-absf(z) * 0.5, 0, z * 1.25), Vector3(1.05, 0.6, 0.72), K.d, g, 0.5)

func _voorpoot(s: float, schouder: Vector3, hand: Vector3) -> void:
	var g := "arm%d" % s
	_staf(schouder, schouder.lerp(hand, 0.5) + Vector3(-0.3, 0, s * 0.7), 1.15, 0.9, K.b, g, 0.4)
	_staf(schouder.lerp(hand, 0.5) + Vector3(-0.3, 0, s * 0.7), hand, 0.9, 0.75, K.b, g, 0.4)
	for z: float in [-1.0, 0.0, 1.0]: _bol(hand + Vector3(0.7 - absf(z) * 0.3, -0.1, z * 0.85), Vector3(0.95, 0.6, 0.6), K.d, g, 0.4)

func _zit5(w: String, n: int) -> void:
	var zingt: bool = n == 1 and w != "lik"
	var dk: float = K.dik
	_lijf(0.34)
	# het lijf staat schuin: smal, van de heupen naar de borst
	_staf(Vector3(-3.4, 4.0, 0), Vector3(0.8, 9.2, 0), 4.0 * dk, 3.4 * dk, K.b, "lijf", 1.0)
	_kleur(Vector3(3.6, 6.4, 0), Vector3(3.4, 5.6, 3.0), K.l, "lijf")
	_rugstippen([[-6.2, 7.4, 1.4, 1.35], [-4.4, 9.8, -1.6, 1.15], [-6.8, 4.8, -1.4, 1.2], [-3.4, 9.0, 2.8, 1.0]])
	_paar(func(s: float):
		_achterpoot(s, Vector3(-4.0, 3.0, s * 3.0), Vector3(0.6, 5.6, s * 6.0), Vector3(-3.6, 1.0, s * 6.4), Vector3(1.4, 0.6, s * 7.2))
		if not (w == "knop" and s > 0.0): _voorpoot(s, Vector3(1.8, 7.6, s * 2.9), Vector3(3.6, 0.7, s * 2.9)))
	if w == "knop":                                  # het rode knopje van het koord zit nog in haar poot, als een lolly
		_voorpoot(1.0, Vector3(1.8, 7.6, 2.9), Vector3(4.6, 6.0, 5.6))
		_bol(Vector3(5.6, 7.6, 6.0), Vector3(1.7, 1.7, 1.7), KNOP, "knop")
	var kop := Vector3(2.6, 13.4 + (0.6 if zingt else 0.0), 0)
	if w == "lik": _kikkerkop(kop, "open" if n == 0 else "lach", "kijk" if n == 0 else "blij")
	else: _kikkerkop(kop, "open" if zingt else "dicht", ("dicht" if kleur != "hik" else "kijk") if zingt else ("loom" if kleur == "boem" else "kijk"), -0.10 if zingt else 0.0)
	if w == "lik": _tong(n)
	if w == "hoed": _steek()
	_terug()
	if zingt: _keel(Vector3(5.6, 8.6, 0.6), 3.7 if kleur != "piep" else 3.4)

## Een lange tong: eerst ver uit, dan langs de bek omhoog.
func _tong(n: int) -> void:
	var t := Color("#EE8C9C")
	var p: Array = [Vector3(4.8, -1.0, 1.4), Vector3(6.6, -2.0, 5.0), Vector3(6.4, -1.4, 8.6), Vector3(5.0, 1.2, 10.6)] if n == 0 else [Vector3(4.6, -0.9, 3.2), Vector3(5.6, 0.4, 5.4), Vector3(4.2, 3.0, 6.6)]
	for i in p.size() - 1: _staf(p[i], p[i + 1], 0.8, 0.8 if i < p.size() - 2 else 1.15, t, "tong", 0.3)

## Een brief als een steek dwars op zijn kop: twee vellen tegen elkaar, met de rode zegel voorop.
func _steek() -> void:
	var pap := Color("#FFF8E8")
	_T = _T * _stelsel(Vector3(-0.4, 5.6, 0), 0.0, 0.0, 0.10)
	for i in 5:                                      # een bootje: twee punten omhoog, het midden hoog
		for q: float in [-1.0, 1.0]: _staf(Vector3(0, i * 1.45, 0), Vector3(0, 2.6 + i * 0.12, q * 7.4), 1.0, 0.7, pap, "steek", 0.5)
	for q: float in [-1.0, 1.0]: _staf(Vector3(1.0, 0.1, 0), Vector3(1.0, 2.5, q * 7.2), 0.85, 0.6, Color("#EBDABD"), "omslag", 0.3)
	for q in [[4.0, 2.4], [2.6, 3.4]]: _kleur(Vector3(1.0, q[0], -0.6), Vector3(1.6, 0.42, q[1]), Color("#8FA6D8"), "steek")
	_bol(Vector3(1.7, 1.2, 2.0), Vector3(0.7, 1.2, 1.2), KNOP, "zegel")

## Boem buigt voor het publiek: kop omlaag, een poot voor zijn buik.
func _buigt() -> void:
	_lijf(0.34)
	_staf(Vector3(-3.4, 4.2, 0), Vector3(1.8, 6.8, 0), 4.0 * K.dik, 3.5 * K.dik, K.b, "lijf", 1.0)
	_rugstippen([[-6.0, 7.2, 1.4, 1.35], [-3.0, 9.4, -1.0, 1.25], [-6.8, 4.8, -1.4, 1.2], [-1.4, 9.4, 2.0, 1.0]])
	_paar(func(s: float):
		_achterpoot(s, Vector3(-4.0, 3.0, s * 3.0), Vector3(0.6, 5.4, s * 6.0), Vector3(-3.6, 1.0, s * 6.4), Vector3(1.4, 0.6, s * 7.2)))
	_voorpoot(-1.0, Vector3(3.0, 5.0, -2.9), Vector3(4.6, 0.7, -3.4))
	_kikkerkop(Vector3(5.4, 7.6, 0), "lach", "dicht", 0.30)
	_terug()
	_voorpoot(1.0, Vector3(1.6, 6.6, 3.2), Vector3(-1.6, 10.6, 9.4))

## 0 zet af, 1 hangt hoog in de lucht, 2 (hik) schiet recht omhoog van zijn eigen hik.
func _springt(n: int) -> void:
	_lijf(0.34, [3.0, 5.6, 7.0][n])
	if n == 0:                                       # lang gestrekt
		_staf(Vector3(-3.0, 4.4, 0), Vector3(1.6, 8.6, 0), 3.5 * K.dik, 3.2 * K.dik, K.b, "lijf", 1.0)
		_paar(func(s: float):
			_achterpoot(s, Vector3(-4.4, 3.4, s * 2.6), Vector3(-7.6, 1.6, s * 4.6), Vector3(-10.6, -0.8, s * 4.6), Vector3(-13.2, -3.2, s * 5.0))
			_voorpoot(s, Vector3(2.6, 7.6, s * 2.9), Vector3(6.6, 5.6, s * 4.6)))
	elif n == 1:                                     # poten wijd, als een ster
		_staf(Vector3(-2.2, 3.6, 0), Vector3(0.8, 8.6, 0), 3.7 * K.dik, 3.3 * K.dik, K.b, "lijf", 1.0)
		_paar(func(s: float):
			_achterpoot(s, Vector3(-2.6, 2.6, s * 2.8), Vector3(0.2, 2.0, s * 7.0), Vector3(-2.8, -1.8, s * 8.6), Vector3(0.6, -3.4, s * 10.0))
			_voorpoot(s, Vector3(1.4, 8.0, s * 3.0), Vector3(2.0, 11.0, s * 8.4)))
	else:                                            # recht omhoog, alles hangt eronder
		_staf(Vector3(-1.0, 3.2, 0), Vector3(0.6, 9.4, 0), 3.1, 3.0, K.b, "lijf", 1.0)
		_paar(func(s: float):
			_achterpoot(s, Vector3(-1.4, 2.0, s * 2.2), Vector3(-0.6, -2.6, s * 3.2), Vector3(-1.4, -6.6, s * 3.0), Vector3(1.6, -8.6, s * 3.6))
			_voorpoot(s, Vector3(1.0, 8.4, s * 2.8), Vector3(1.8, 4.6, s * 6.4)))
	_kleur(Vector3(3.4, 5.6, 0), Vector3(3.4, 5.4, 3.0), K.l, "lijf")
	_rugstippen([[-5.0, 7.0, 1.4, 1.35], [-3.4, 9.4, -1.6, 1.15]])
	_kikkerkop(Vector3([4.2, 2.0, 1.6][n], [11.8, 12.8, 14.0][n], 0), ["dicht", "lach", "open"][n], ["kijk", "blij", "groot"][n], [-0.15, -0.1, -0.2][n])
	_terug()
	if n == 2: _ruim = [_T * Vector3(0, 18, 0)]

## Alleen zijn kop en twee poten boven een rand; y = 0 is de rand zelf.
func _kijkt_uit(n: int, sop: bool) -> void:
	_lijf(0.34)
	_kikkerkop(Vector3(0.2, 3.0 + (0.6 if n == 1 else 0.0), 0), "open" if n == 1 else "dicht", ("dicht" if n == 1 else "loom") if kleur == "boem" else "kijk", -0.08 if n == 1 else 0.0)
	if sop:
		for q in [[-0.4, 6.0, 0.2, 2.1], [1.2, 5.4, -1.8, 1.4], [0.8, 5.6, 1.9, 1.5], [-0.6, 7.7, 0.4, 1.3]]: _bol(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], Color("#FFFDF8"), "sop", 0.7)
	_terug()
	if n == 1: _keel(Vector3(4.4, 0.4, 0.4), 3.0)
	_paar(func(s: float):
		_bol(Vector3(4.6, 0.6, s * 5.0), Vector3(1.6, 1.0, 1.4), K.b, "hand%d" % s)
		for z: float in [-1.0, 0.0, 1.0]: _bol(Vector3(5.8, 0.2, s * 5.0 + z * 1.0), Vector3(0.7, 0.9, 0.55), K.d, "hand%d" % s, 0.3))

## Piep als ballon aan het koord. hangt 0..2 wiegt; zakt 0 laat lucht los, 1 een maat dunner. (0, 0, 0) = het knopje in haar poot.
func _ballon(w: String, n: int) -> void:
	var r: float = 6.9 if w == "hangt" else [5.9, 5.0][n]
	var zij: float = [0.0, 1.3, -1.3][n] if w == "hangt" else 0.0
	var m := Vector3(-zij * 0.7, TOUW5 - 8.2 - r, zij * 0.7)
	_basis = _stelsel(m, 0.0, -0.5 if achter else 0.5, zij * 0.09)
	_T = _basis
	_bol(Vector3.ZERO, Vector3(r, r * 0.98, r), K.b, "kop", 0.8)
	_kleur(Vector3(r * 0.62, -r * 0.42, 0), Vector3(r * 0.72, r * 0.74, r * 0.86), K.l, "kop")
	for q in [[-0.70, 0.62, 0.25, 0.20], [-0.5, 0.78, -0.35, 0.15], [-0.82, 0.2, 0.5, 0.15]]: _kleur(Vector3(q[0], q[1], q[2]) * r, Vector3.ONE * q[3] * r, K.d, "kop")
	_paar(func(s: float):
		_bol(Vector3(r * 0.46, r * 0.90, s * 3.6), Vector3(2.7, 2.8, 2.6), K.b, "kop", 0.5)
		_staf(Vector3(r * 0.1, -r * 0.82, s * r * 0.45), Vector3(r * 0.4, -r * 1.20, s * r * 0.62), 1.2, 0.9, K.b, "been%d" % s, 0.3)
		for z: float in [-1.0, 0.0, 1.0]: _bol(Vector3(r * 0.4 + 1.3 - absf(z) * 0.4, -r * 1.24, s * r * 0.62 + z * 1.15), Vector3(1.1, 0.6, 0.6), K.d, "been%d" % s, 0.4))
	_staf(Vector3(r * 0.30, r * -0.05, -r * 0.86), Vector3(r * 0.42, r * -0.10, -r * 1.24), 1.0, 0.8, K.b, "arm", 0.4)
	_bol(Vector3(r * 0.46, r * -0.12, -r * 1.34), Vector3(1.0, 0.9, 1.0), K.d, "arm", 0.4)
	if not achter:
		var kl := {"b": K.d}
		var oog: String = "kijk" if w == "hangt" else ("dicht" if n == 0 else "kijk")
		_stip(Vector3(r * 0.46 + 2.2, r * 0.90 + 0.7, -3.8), OOG5.klein[oog][1], kl)
		_stip(Vector3(r * 0.46 + 2.2, r * 0.90 + 0.7, 3.8), OOG5.klein[oog][0], kl)
		if w == "zakt" and n == 0: _stip(Vector3(r * 0.95, r * 0.22, 0), [".mm.", "mrrm", ".mm."], {"m": K.m, "r": Color("#8C4650")})
		else:
			for i in 13:
				var a := (i - 6) / 6.0 * 0.85
				_kleur(Vector3(cos(a) * r, r * 0.10 + a * a * r * 0.26, sin(a) * r), Vector3.ONE * 0.62, K.m, "kop")
		_paar(func(s: float): _stip(Vector3(r * 0.80, r * 0.40, s * r * 0.62), ["pp"], {"p": Color("#F2A0A6")}))
	_terug()
	# de arm waarmee ze zich vasthoudt gaat langs haar kop omhoog naar het knopje
	var sch := _basis * Vector3(r * 0.10, r * 0.35, r * 0.95)
	_T = Transform3D(Basis.IDENTITY, Vector3(0, TOUW5, 0))
	sch.y -= TOUW5
	var elle := Vector3(2.2, -5.2, 4.6)
	_staf(sch, elle, 1.15, 0.95, K.b, "houvast", 0.4)
	_staf(elle, Vector3(0.6, -1.4, 0.8), 0.95, 0.8, K.b, "houvast", 0.4)
	_bol(Vector3(0, -0.2, 0), Vector3(1.8, 1.8, 1.8), KNOP, "knop")
	for z: float in [-1.0, 0.2, 1.4]: _bol(Vector3(1.2 + z * 0.4, -0.9, 1.2 - z * 0.6), Vector3(0.62, 0.95, 0.62), K.d, "houvast", 0.3)

# ------------------------------------------------------------------------- de bloempot met de helm

static func bloempot(p := {}) -> Art.Plaat:
	var ik = load("res://kern/figuren5.gd").new()
	ik.naam = "potmol"
	return ik.plaat(["staat", "draait", "stapt", "loopt", "loopt2", "leeg"][int(p.get("beeld", 0))], int(p.get("r", 0)))

func potmol() -> void:
	C = {"l": Color("#FFF6EA")}
	var pot := Color("#D9785A")
	var potd := Color("#B95F4A")
	var vel := Color("#8A829E")
	var hand := Color("#F2A5AF")
	var op := {"stapt": 2.6, "loopt": 3.4, "loopt2": 3.4}.get(doet, 0.0) as float
	_lijf(0.0, op, 0.0)
	_T = _basis * _stelsel(Vector3.ZERO, 0.0, 0.0, {"stapt": 0.10, "loopt": 0.09, "loopt2": -0.09}.get(doet, 0.0))
	_basis = _T
	_bus(Vector3(0, 4.2, 0), 3.9, 4.7, 6.0, pot, "kop", 0.9)
	_bus(Vector3(0, 8.4, 0), 1.3, 6.9, 7.1, pot, "rand", 0.6)
	_kleur(Vector3(0, 1.2, 0), Vector3(9, 0.7, 9), potd, "kop")
	if doet == "leeg":
		_bus(Vector3(0, 9.5, 0), 0.35, 5.6, 5.6, Color("#6B4A40"), "aarde", 0.2)
		for q in [[2.0, 9.9, 1.6, 1.0], [-1.6, 9.9, 2.4, 0.8], [0.6, 9.9, -2.2, 0.9]]: _bol(Vector3(q[0], q[1], q[2]), Vector3(q[3] * 1.3, q[3] * 0.6, q[3]), Color("#8A6552"), "kluit")
		return
	# de helm steekt eruit; daaronder een streepje mol
	var h := {"staat": 0.55, "draait": -0.75}.get(doet, 0.25) as float
	_T = _basis * _stelsel(Vector3(0, 9.6 + (2.6 if doet != "staat" else 0.0), 0), 0.0, h)
	_bol(Vector3(0, 0.0, 0), Vector3(4.7, 3.6, 4.7), vel, "mol")
	var b: Array = Palet.BLAUW
	_bol(Vector3(-0.2, 3.0, 0), Vector3(5.0, 4.6, 5.0), b[3], "helm")
	_bus(Vector3(-0.2, 2.6, 0), 0.6, 5.9, 5.8, b[4], "helm", 0.4)
	_kleur(Vector3(1.8, 5.4, 3.0), Vector3(1.4, 1.1, 1.3), b[5], "helm")
	# het madeliefje, scheef op de helm geplakt
	_T = _T * _stelsel(Vector3(1.6, 7.2, 0.2), 0.62, 0.55)
	for i in 7:
		var a := TAU * i / 7.0
		_bol(Vector3(cos(a) * 2.3, 0.2, sin(a) * 2.3), Vector3(1.25, 0.6, 1.25), Color("#FFFDF6"), "blaad%d" % (i % 2), 0.0)
	_bol(Vector3(0, 0.7, 0), Vector3(1.25, 0.8, 1.25), Palet.GEEL[2], "hart")
	_T = _basis * _stelsel(Vector3(0, 9.6 + (2.6 if doet != "staat" else 0.0), 0), 0.0, h)
	if doet == "draait" or op > 0.0:
		if doet == "draait": _T = _basis * _stelsel(Vector3(0, 11.6, 0), 0.0, 0.0)
		_bol(Vector3(4.9, -0.2, 0.4), Vector3(1.3, 1.1, 1.4), hand, "neus")
		_kijkers(Vector3(4.4, 1.3, 2.4), "open")
	_terug()
	if op <= 0.0: return
	# pootjes eronder en eentje op de rand
	var st: float = {"stapt": 0.0, "loopt": 1.0, "loopt2": -1.0}[doet]
	_T = Transform3D.IDENTITY
	_paar(func(s: float):
		var x: float = s * st * 2.2
		_staf(Vector3(0, op + 0.6, s * 2.2), Vector3(x, 0.9, s * 2.4), 1.3, 1.1, vel, "been%d" % s)
		_bol(Vector3(x + 1.2, 0.7, s * 2.6), Vector3(2.0, 0.9, 1.5), hand, "been%d" % s, 0.3))
	_terug()
	if doet == "stapt": _paar(func(s: float): _bol(Vector3(4.6, 9.6, s * 4.8), Vector3(1.5, 1.0, 1.5), hand, "hand%d" % s))
