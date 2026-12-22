# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## De kleine bewoners met een lijf: vogeltje, kikker, eend, kuiken, krab, slak en eekhoorn. Een functie per beest; `doet` is de houding (zie SOORTEN
## in gasten_beestjes.gd). Eerst het silhouet, dan drie of vier kleurvlakken, dan ogen en bek; verder niets.
const Palet := preload("res://kern/palet.gd")
const GEEL := Color("#F6B248")
const ORANJE := Color("#F09A48")

func houding(_h: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0}

func vorm() -> void:
	C = {"l": Color("#FFF6EA")}
	call(naam)

func _paar(f: Callable) -> void:
	for s: float in [-1.0, 1.0]: f.call(s)

# ------------------------------------------------------------------------- vogeltje

func vogeltje() -> void:
	var mees := kleur == "mees"
	var rug := Color("#7FB0DC") if mees else Color("#B08A66")
	var borst := Color("#FBDD6E") if mees else Color("#F2874E")
	var vl := Color("#5A86BE") if mees else Color("#80604A")
	var buik := Color("#FFF1C4") if mees else Color("#FFF4E4")
	var poot := Color("#7A5B45")
	var vliegt := doet.begins_with("vlieg")
	var pikt := doet == "pik"
	var los := vliegt or doet == "hup"
	_lijf(0.12, 1.4 if doet == "hup" else (-0.6 if vliegt else 0.0))
	if not vliegt: _paar(func(s: float):
		_staf(Vector3(0.0, 2.2, s * 1.5), Vector3(0.3 if not los else -1.2, 0.45, s * 1.5), 0.42, 0.42, poot, "poot")
		_staf(Vector3(-0.5 if not los else -1.4, 0.3, s * 1.5), Vector3(1.7 if not los else -0.4, 0.3, s * 1.7), 0.42, 0.42, poot, "poot"))
	var helt := -0.38 if pikt else (0.1 if vliegt else 0.38)
	_bol(Vector3(-0.8, 5.0, 0), Vector3(4.7, 3.6, 3.6), rug, "kop", 1.6, Vector3(0, 0, helt))
	_kleur(Vector3(2.4, 4.2, 0.3) if not pikt else Vector3(3.0, 3.0, 0.2), Vector3(3.0, 3.4, 3.8), borst, "kop")
	_kleur(Vector3(0.0, 1.9, 0), Vector3(3.8, 1.7, 3.4), buik, "kop")
	# staart
	var st := Vector3(-1, 0.75 if pikt else (0.25 if vliegt else 0.12), 0)
	_blad(Vector3(-4.6, 4.7 if not pikt else 6.6, 0) + st.normalized() * 2.6, st, Vector3(0, 0, 1), Vector3(3.3, 1.3, 0.6), vl, "staart")
	# kop
	var km := Vector3(4.6, 4.9, 0.4) if pikt else Vector3(2.0, 8.6 + (0.8 if doet in ["zingt", "kijk"] else 0.0), 0)
	_deel(km, 0.30 if pikt else (-0.40 if doet == "zingt" else 0.0), {"kijk": 0.15, "zingt": 0.32, "pik": 0.75}.get(doet, 0.62), 0.0 if doet != "kijk" else -0.22)
	_bol(Vector3.ZERO, Vector3(3.4, 3.2, 3.4), rug, "kop", 1.4)
	if mees:
		_kleur(Vector3(1.6, -0.6, 0), Vector3(2.9, 1.9, 4.0), Color("#FFFDF6"), "kop")
		_kleur(Vector3(0.6, 3.0, 0), Vector3(3.6, 1.7, 3.1), Color("#5E8CC4"), "kop")
	else: _kleur(Vector3(2.6, -1.0, 0), Vector3(2.5, 2.8, 3.1), borst, "kop")
	var sn := Color("#F9CC62") if not mees else Color("#5B5262")
	if doet == "zingt":
		_staf(Vector3(3.0, 0.2, 0), Vector3(5.4, 1.2, 0), 0.7, 0.35, sn, "snavel")
		_staf(Vector3(2.9, -0.9, 0), Vector3(4.7, -2.1, 0), 0.6, 0.35, sn, "snavel")
		_bol(Vector3(3.0, -0.4, 0), Vector3(1.1, 0.9, 0.8), Color("#8C4650"), "keel")
	else: _staf(Vector3(3.0, -0.5, 0), Vector3(4.8, -0.7, 0), 0.85, 0.3, sn, "snavel")
	_kijkers(Vector3(2.5, 0.7, 2.2), "blij" if doet == "zingt" else "open")
	_terug()
	_paar(func(s: float):
		if doet == "vliegA": _blad(Vector3(-1.2, 9.2, s * 4.2), Vector3(-0.35, 1.0, s * 0.45), Vector3(1, 0, 0), Vector3(4.2, 2.3, 0.6), vl, "vleugel")
		elif doet == "vliegB": _blad(Vector3(-1.2, 4.0, s * 6.0), Vector3(-0.35, -0.4, s), Vector3(1, 0, 0), Vector3(4.0, 2.3, 0.6), vl, "vleugel")
		elif doet == "hup": _blad(Vector3(-1.8, 5.8, s * 4.4), Vector3(-0.8, -0.1, s * 0.6), Vector3(0.3, 1, 0), Vector3(3.6, 1.9, 0.7), vl, "vleugel")
		else: _bol(Vector3(-1.8, 5.0 + (0.8 if pikt else 0.0), s * 3.2), Vector3(3.5, 2.0, 1.0), vl, "vleugel", 0.0, Vector3(0, s * 0.12, helt)))

# ------------------------------------------------------------------------- kikker

func kikker() -> void:
	var g := Color("#8FCB6E")
	var gd := Color("#6FAE5C")
	var li := Color("#F1F5BE")
	var lucht := doet == "sprong"
	var laag := -0.9 if doet == "hurkt" else 0.0
	_lijf(0.32, 2.6 if lucht else laag, -0.42 if lucht else 0.0)
	_bol(Vector3(-1.4, 3.6, 0), Vector3(4.6, 3.1, 4.1), g, "kop", 1.6)
	_bol(Vector3(2.0, 4.6, 0), Vector3(3.9, 2.9, 4.4), g, "kop", 1.6)
	_paar(func(s: float): _bol(Vector3(2.2, 7.9, s * 2.8), Vector3(2.2, 2.2, 2.1), g, "oog"))
	_kleur(Vector3(4.6, 2.0, 0), Vector3(3.2, 2.9, 4.2), li, "kop")
	for q in [[-3.4, 6.2, 1.4, 1.3], [-1.6, 6.8, -1.6, 1.1], [-4.6, 4.6, -1.8, 1.2]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], gd, "kop")
	if doet == "kwaak": _bol(Vector3(5.0, 3.0, 0), Vector3(2.7, 2.9, 3.4), Color("#FBFBD8"), "keel")
	# de mond: breed, met omhoog lopende hoeken
	var md := Color("#4F8450")
	if doet == "hap":
		_kleur(Vector3(5.0, 4.0, 0), Vector3(2.0, 1.0, 2.6), Color("#8C4650"), "kop")
		_staf(Vector3(5.0, 4.0, 0), Vector3(10.6, 4.8, 0.6), 0.7, 0.7, Color("#EE8C9C"), "tong")
		_bol(Vector3(11.0, 5.0, 0.6), Vector3(1.3, 1.2, 1.3), Color("#EE8C9C"), "tong", 0.8)
	else:
		for i in 13:
			var a := (i - 6) / 6.0 * 1.15
			_kleur(Vector3(2.0 + cos(a) * 3.8, 4.7 + a * a * 0.7, sin(a) * 4.3), Vector3.ONE * 0.62, md, "kop")
	_kijkers(Vector3(3.7, 8.4, 3.1), "dicht" if doet in ["knipper", "hurkt"] else "groot")
	if not achter: _paar(func(s: float): _stip(Vector3(4.6, 5.9, s * 3.4), ["pp"], {"p": Color("#F4A3AB")}))
	_paar(func(s: float):
		if lucht:
			_staf(Vector3(-4.0, 3.0, s * 3.2), Vector3(-7.0, 1.4, s * 4.2), 1.7, 1.1, gd, "dij")
			_staf(Vector3(-7.0, 1.4, s * 4.2), Vector3(-10.0, 1.2, s * 4.4), 1.0, 0.8, gd, "dij")
			_blad(Vector3(-11.4, 0.6, s * 4.6), Vector3(-1, -0.5, 0), Vector3(0, 0, 1), Vector3(1.8, 1.5, 0.6), g, "dij")
			_staf(Vector3(3.4, 2.4, s * 3.2), Vector3(6.4, 0.6, s * 4.4), 0.9, 0.7, gd, "arm")
			_bol(Vector3(6.8, 0.4, s * 4.5), Vector3(1.1, 0.7, 1.2), g, "arm")
		else:
			_bol(Vector3(-2.8, 2.6 - laag * 0.4, s * 4.0), Vector3(3.0, 2.6, 1.7), gd, "dij", 0.0, Vector3(0, 0, 0.3))
			_bol(Vector3(0.0, 0.6 - laag, s * 5.2), Vector3(2.8, 0.7, 1.3), g, "voet")
			_staf(Vector3(2.6, 2.4, s * 3.5), Vector3(3.8, 0.7 - laag, s * 4.3), 0.9, 0.7, gd, "arm")
			_bol(Vector3(4.4, 0.5 - laag, s * 4.6), Vector3(1.4, 0.6, 1.3), g, "arm", 0.5))

# ------------------------------------------------------------------------- eend

func eend() -> void:
	var lijf := Color("#EFE4D4")
	var bruin := Color("#B07A5A")
	var vl := Color("#C9AE92")
	var groen := Color("#4FA184")
	if doet == "duikt":
		# kopje onder: het staartje omhoog, twee pootjes trappelen
		_lijf(0.5)
		_bol(Vector3(0, 0.8, 0), Vector3(3.9, 5.0, 3.7), lijf, "kop", 1.0)
		_staf(Vector3(-0.6, 4.0, 0), Vector3(-1.8, 8.2, 0), 2.4, 0.7, lijf, "kop", 1.4)
		_kleur(Vector3(-1.8, 7.9, 0), Vector3(2.4, 1.6, 2.4), bruin, "kop")
		_paar(func(s: float):
			_staf(Vector3(1.6, 4.0, s * 2.0), Vector3(2.6, 5.8, s * 3.2), 0.6, 0.6, ORANJE, "poot")
			_blad(Vector3(3.0, 7.6, s * 3.9), Vector3(0.0, 1.0, s * 0.35), Vector3(0, 0, 1), Vector3(2.0, 1.7, 0.6), ORANJE, "poot"))
		_nat = [5.4, 7.6]
		return
	var zwemt := doet.begins_with("zwem")
	var stap := 1.0 if doet == "loopA" else (-1.0 if doet == "loopB" else 0.0)
	var vol := 0.5 if doet == "zwemB" else 0.0
	_lijf(-0.15, -2.3 + vol * 0.6 if zwemt else 0.0)
	if not zwemt: _paar(func(s: float):
		var x := s * stap * 2.0
		_staf(Vector3(0.2, 2.6, s * 1.9), Vector3(x, 0.7, s * 1.9), 0.55, 0.55, ORANJE, "poot")
		_bol(Vector3(x + 1.0, 0.5, s * 2.0), Vector3(1.9, 0.6, 1.5), ORANJE, "poot", 0.4))
	_bol(Vector3(-1.4, 4.6, 0), Vector3(6.0, 3.2, 4.0), lijf, "kop", 1.8, Vector3(0, 0, -0.06))
	_bol(Vector3(3.0, 4.8, 0), Vector3(3.2, 3.2, 3.4), bruin, "kop", 1.8)
	_kleur(Vector3(4.4, 4.4, 0), Vector3(3.0, 3.6, 4.2), bruin, "kop")
	_staf(Vector3(-6.0, 5.6, 0), Vector3(-8.6, 7.6, 0), 1.8, 0.5, lijf, "kop", 1.6)
	_kleur(Vector3(-8.6, 7.6, 0), Vector3(1.7, 1.7, 1.7), Color("#6E5A56"), "kop")
	_paar(func(s: float):
		_bol(Vector3(-2.2, 5.6, s * 3.2), Vector3(4.6, 2.3, 1.3), vl, "vleugel", 0.0, Vector3(0, s * 0.1, -0.12))
		_kleur(Vector3(-4.4, 5.2, s * 4.4), Vector3(1.5, 1.0, 1.6), Color("#6C9FD6"), "vleugel"))
	# hals en kop
	var kx := 4.6 + vol
	_staf(Vector3(3.4, 6.2, 0), Vector3(kx, 9.8, 0), 2.1, 2.0, groen, "kop", 1.0)
	_kleur(Vector3(3.8, 7.9, 0), Vector3(3.2, 0.75, 3.2), Color("#FFFDF6"), "kop")
	_deel(Vector3(kx + 0.3, 11.2 + (0.5 if doet == "kwaak" else 0.0), 0), -0.12 if doet == "kwaak" else 0.0, 0.62)
	_bol(Vector3.ZERO, Vector3(3.1, 2.9, 2.9), groen, "kop", 1.0)
	if doet == "kwaak":
		_bol(Vector3(3.9, 0.3, 0), Vector3(2.1, 0.7, 1.6), GEEL, "snavel", 0.3, Vector3(0, 0, 0.25))
		_bol(Vector3(3.4, -1.8, 0), Vector3(1.7, 0.6, 1.4), GEEL, "snavel", 0.3, Vector3(0, 0, -0.35))
		_bol(Vector3(2.7, -0.8, 0), Vector3(1.4, 1.2, 1.3), Color("#8C4650"), "keel")
	else: _bol(Vector3(3.8, -0.7, 0), Vector3(2.2, 0.85, 1.7), GEEL, "snavel")
	_kijkers(Vector3(2.0, 0.8, 1.9), "blij" if doet == "kwaak" else "open")
	if zwemt: _nat = [6.6, 8.8] if doet == "zwemA" else [7.2, 9.8]

# ------------------------------------------------------------------------- kuiken

func kuiken() -> void:
	var g := Color("#FFE07A")
	var gd := Color("#F2C355")
	var zwemt := doet.begins_with("zwem")
	var stap := 1.0 if doet == "loopA" else (-1.0 if doet == "loopB" else 0.0)
	_lijf(0.2, -1.7 if zwemt else 0.0)
	if not zwemt: _paar(func(s: float):
		_staf(Vector3(0, 1.8, s * 1.2), Vector3(s * stap * 1.3, 0.5, s * 1.2), 0.45, 0.45, ORANJE, "poot")
		_staf(Vector3(s * stap * 1.3 - 0.2, 0.35, s * 1.2), Vector3(s * stap * 1.3 + 1.5, 0.35, s * 1.3), 0.5, 0.5, ORANJE, "poot"))
	_bol(Vector3(-0.5, 3.3, 0), Vector3(3.3, 2.5, 2.9), g, "kop", 1.0)
	_staf(Vector3(-3.0, 3.9, 0), Vector3(-4.3, 5.2, 0), 1.2, 0.5, g, "kop", 1.0)
	var piept := doet == "piep"
	_deel(Vector3(1.2, 7.0 + (0.5 if piept else 0.0), 0), -0.3 if piept else 0.0, 0.5)
	_bol(Vector3.ZERO, Vector3(3.1, 2.9, 3.1), g, "kop", 0.8)
	_staf(Vector3(-0.2, 2.6, 0), Vector3(-0.9, 4.3, 0), 0.7, 0.35, gd, "kop", 0.3)
	if piept:
		_staf(Vector3(2.7, 0.0, 0), Vector3(4.2, 0.6, 0), 0.8, 0.35, ORANJE, "snavel")
		_staf(Vector3(2.6, -1.0, 0), Vector3(3.7, -1.7, 0), 0.65, 0.35, ORANJE, "snavel")
	else: _staf(Vector3(2.8, -0.5, 0), Vector3(4.2, -0.7, 0), 0.95, 0.4, ORANJE, "snavel")
	_kijkers(Vector3(2.3, 0.6, 2.0), "blij" if piept else "open")
	_terug()
	_paar(func(s: float):
		if piept: _blad(Vector3(-0.9, 4.4, s * 3.9), Vector3(-0.3, 0.6, s), Vector3(1, 0, 0), Vector3(1.9, 1.3, 0.6), gd, "vleugel")
		else: _bol(Vector3(-0.9, 3.5, s * 2.6), Vector3(2.0, 1.4, 0.8), gd, "vleugel"))
	if zwemt: _nat = [4.4] if doet == "zwemA" else [5.0]

# ------------------------------------------------------------------------- krab

## Een boos ooglid: scheef, naar binnen toe lager.
func _lid(m: Vector3, s: float, k: Color) -> void: _bol(m + Vector3(0.35, 0.95, 0), Vector3(1.95, 1.15, 2.1), k, "lid", 0.0, Vector3(-s * 0.45, 0, 0))

## De krab kijkt je recht aan en loopt opzij.
func krab() -> void:
	var r := Color("#F0846C")
	var rd := Color("#D9655A")
	var li := Color("#FBC4A2")
	var w := 1.0 if doet == "loopA" else (-1.0 if doet == "loopB" else 0.0)
	_lijf(0.62, 0.5 if w else 0.0)
	_bol(Vector3(0, 4.3, 0), Vector3(3.7, 3.0, 5.3), r, "kop", 0.8)
	_kleur(Vector3(2.6, 1.6, 0), Vector3(3.2, 1.9, 4.6), li, "kop")
	for q in [[-0.6, 7.2, -2.0], [-1.6, 6.6, 1.4], [0.4, 7.1, 0.4]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * 0.8, li, "kop")
	_paar(func(s: float):
		for i in 3:
			var op := maxf(0.0, w * (1.0 if (i + (0 if s > 0 else 1)) % 2 == 0 else -1.0))
			var x := 1.8 - i * 2.2
			_staf(Vector3(x * 0.6, 3.4, s * 4.2), Vector3(x, 3.6 + op * 0.8, s * 6.9), 0.75, 0.65, rd, "poot")
			_staf(Vector3(x, 3.6 + op * 0.8, s * 6.9), Vector3(x + 0.2, 0.5 + op * 1.2, s * (8.4 - op * 0.6)), 0.65, 0.45, rd, "poot")
		# de scharen: groot en omhoog, dat is waaraan je hem kent
		var hoog := doet == "boos" or doet == "knipA" or (doet == "knipB" and s > 0.0)
		var open_ := 0.55 if doet in ["boos", "knipA"] else (0.12 if doet == "knipB" else 0.34)
		var m := Vector3(3.6, 9.4 if hoog else 6.6, s * (7.2 if hoog else 7.4))
		_staf(Vector3(1.8, 4.6, s * 4.4), m - Vector3(0.4, 2.0, 0), 0.95, 0.95, rd, "arm")
		_bol(m, Vector3(1.6, 1.9, 1.9), r, "schaar", 0.6)
		for t: float in [-1.0, 1.0]:
			var ri := Vector3(0, cos(open_), t * sin(open_))
			_staf(m + Vector3(0, 0.6, t * 0.9), m + Vector3(0, 0.6, t * 0.9) + ri * 2.9, 1.15, 0.35, r, "schaar", 0.3)
		_staf(Vector3(1.4, 6.2, s * 1.9), Vector3(1.9, 8.6, s * 2.2), 0.55, 0.55, rd, "kop", 0.3)
		_bol(Vector3(2.0, 9.6, s * 2.2), Vector3.ONE * 1.75, Color("#FFFDF6") if not achter else r, "oog")
		if doet == "boos": _lid(Vector3(2.0, 9.6, s * 2.2), s, r))
	if achter: return
	_kijkers(Vector3(3.2, 9.8, 2.2), "groot")
	_stip(Vector3(3.8, 4.4, 0), ["m....m", ".mmmm."] if doet != "boos" else [".mmmm.", "m....m"], {"m": Color("#8C3B42")})

# ------------------------------------------------------------------------- slak

func slak() -> void:
	var lijf := Color("#F3D9A8")
	var huis := Color("#F0A3B4")
	var huisd := Color("#C96F8C")
	var weg := doet == "weg"
	var u := 1.0 if doet == "kruipB" else 0.0
	_lijf(-0.32)
	var hm := Vector3(-1.2, 5.6 if not weg else 4.3, 0)
	_bol(hm, Vector3(4.5, 4.5, 3.2), huis, "huis")
	# de krul op het huisje
	for s: float in [-1.0, 1.0]:
		for i in 46:
			var a := i / 45.0 * TAU * 1.75
			var r := 0.3 + a * 0.36
			if r > 4.1: break
			var x := cos(a + 0.4) * r
			var y := sin(a + 0.4) * r
			var z := 3.2 * sqrt(maxf(0.0, 1.0 - (x * x + y * y) / 20.2))
			_kleur(hm + Vector3(x, y, s * z), Vector3.ONE * 0.5, huisd, "huis")
	if weg:
		_bol(Vector3(2.4, 1.9, 0), Vector3(1.6, 1.9, 2.4), lijf, "kop")
		_kleur(Vector3(3.6, 1.7, 0), Vector3(1.6, 1.1, 1.5), Color("#8C6256"), "kop")
		return
	_staf(Vector3(-7.4 + u * 1.2, 0.5, 0), Vector3(-2.0, 1.2, 0), 0.6, 2.0, lijf, "kop", 1.2)
	_staf(Vector3(-2.0, 1.2, 0), Vector3(4.6 + u, 1.2, 0), 2.0, 1.9, lijf, "kop", 1.2)
	_staf(Vector3(4.4 + u, 1.8, 0), Vector3(6.2 + u, 4.6, 0), 1.9, 2.2, lijf, "kop", 1.4)
	_deel(Vector3(6.2 + u, 5.0, 0), 0.0, 0.8)
	_bol(Vector3.ZERO, Vector3(2.4, 2.3, 2.5), lijf, "kop", 1.0)
	_paar(func(s: float):
		_staf(Vector3(0.2, 1.4, s * 1.2), Vector3(0.6 + u * 0.3, 4.6, s * 1.9), 0.6, 0.55, lijf, "kop", 0.3)
		_bol(Vector3(0.7 + u * 0.3, 5.6, s * 2.0), Vector3.ONE * 1.35, Color("#FFFDF6") if not achter else lijf, "oog"))
	if achter: return
	_stip(Vector3(1.8 + u * 0.3, 5.7, -2.0), ["XX", "XX"])
	_stip(Vector3(1.8 + u * 0.3, 5.7, 2.0), ["XX", "XX"])
	_stip(Vector3(2.3, -0.3, 0), ["m..m", ".mm."], {"m": Color("#A06A52")})
	_paar(func(s: float): _stip(Vector3(1.9, 0.1, s * 1.9), ["pp"], {"p": Color("#F4A3AB")}))

# ------------------------------------------------------------------------- eekhoorn

func eekhoorn() -> void:
	var b := Color("#DE8450")
	var d := Color("#B9653F")
	var l := Color("#FFEBD2")
	var pl := Color("#EDA06A")
	var loopt := doet.begins_with("loop")
	if loopt:
		var uit := doet == "loopA"           # gestrekt en ingetrokken
		_lijf(0.1, 0.8 if uit else 0.0)
		_bol(Vector3(-0.6, 4.4 if uit else 5.0, 0), Vector3(5.2 if uit else 4.4, 2.6 if uit else 3.2, 2.8), b, "kop", 1.6)
		_kleur(Vector3(0.6, 1.8, 0), Vector3(5.0, 1.6, 2.2), l, "kop")
		_paar(func(s: float):
			_staf(Vector3(-3.2, 3.4, s * 1.9), Vector3(-6.4 if uit else -0.8, 0.7 if not uit else 1.0, s * 2.1), 1.3, 0.8, d, "poot")
			_staf(Vector3(2.8, 3.6, s * 1.9), Vector3(6.0 if uit else 1.4, 0.7 if not uit else 1.0, s * 2.1), 1.0, 0.75, d, "poot"))
		_kopje(Vector3(5.2, 7.6, 0), b, d, l, "open")
		for i in 8:
			var t := i / 7.0
			_bol(Vector3(-4.6 - sin(t * 2.3) * (6.6 if uit else 5.0) , 5.0 + t * t * (7.0 if uit else 9.5), 0), Vector3.ONE * (1.5 + sin(t * PI * 0.85 + 0.25) * 1.4), d if t < 0.72 else pl, "staart", 1.6)
		return
	var kijkt := 0.9 if doet == "kijk" else 0.0
	_lijf(0.28)
	# de pluim: van de grond omhoog, tot boven zijn kop, met een krul naar achteren
	var pluim := [[-3.0, 1.9, 1.6], [-5.0, 3.6, 2.3], [-6.0, 6.4, 2.8], [-6.0, 9.6, 3.1], [-5.4, 12.6, 3.0], [-6.2, 15.2, 2.4], [-8.2, 16.2, 1.6]]
	for q in pluim: _bol(Vector3(q[0], q[1], 0), Vector3(q[2], q[2], q[2] * 0.95), d, "staart", 2.0)
	_kleur(Vector3(-8.6, 16.4, 0), Vector3(3.2, 3.0, 2.8), pl, "staart")
	_bol(Vector3(-0.4, 4.4, 0), Vector3(3.3, 4.2, 3.1), b, "kop", 1.4)
	_kleur(Vector3(2.6, 4.4, 0), Vector3(2.2, 3.6, 2.1), l, "kop")
	_paar(func(s: float):
		_bol(Vector3(0.6, 2.2, s * 2.5), Vector3(2.4, 2.1, 1.3), b, "dij")
		_bol(Vector3(2.4, 0.6, s * 2.6), Vector3(2.0, 0.7, 1.0), d, "poot"))
	_kopje(Vector3(1.2, 11.0 + kijkt, 0), b, d, l, "blij" if doet in ["eetB", "wuif"] else "open")
	var eet := doet.begins_with("eet")
	_paar(func(s: float):
		if doet == "wuif" and s > 0.0:
			_staf(Vector3(1.4, 6.4, 2.6), Vector3(2.4, 9.0, 5.8), 0.95, 0.9, b, "arm")
			_bol(Vector3(2.4, 10.0, 6.2), Vector3.ONE * 1.2, l, "arm")
		else:
			var h := Vector3(4.6, 6.4 + (0.9 if doet == "eetB" else 0.0), s * 1.5) if eet else Vector3(3.6, 4.9, s * 1.3)
			_staf(Vector3(1.6, 6.4, s * 2.5), h, 0.95, 0.85, b, "arm"))
	if eet:
		var y := 7.0 if doet == "eetA" else 8.0
		_bol(Vector3(5.2, y, 0), Vector3(1.6, 1.8, 1.6), Color("#D9A65E"), "eikel")
		_bol(Vector3(5.2, y + 1.3, 0), Vector3(1.9, 1.0, 1.9), Color("#7A5B45"), "dop")

func _kopje(m: Vector3, b: Color, d: Color, l: Color, oog: String) -> void:
	_deel(m, 0.0, 0.48 if doet != "kijk" else 0.2)
	_bol(Vector3.ZERO, Vector3(3.7, 3.3, 3.6), b, "kop", 1.0)
	_bol(Vector3(2.7, -1.2, 0), Vector3(1.8, 1.5, 1.8), l, "kop", 0.8)
	_kleur(Vector3(2.6, -1.8, 0), Vector3(2.4, 1.7, 3.0), l, "kop")
	_paar(func(s: float):
		_blad(Vector3(-0.8, 4.2, s * 2.3), Vector3(-0.15, 1, s * 0.25), Vector3(0, 0, 1), Vector3(2.0, 1.1, 0.8), b, "oor", 0.4)
		_staf(Vector3(-1.0, 5.2, s * 2.5), Vector3(-1.7, 7.9, s * 3.0), 0.85, 0.35, d, "oor", 0.4))
	_kijkers(Vector3(2.9, 0.6, 2.1), oog)
	if not achter: _stip(Vector3(4.5, -0.5, 0), ["nn", "nn"], {"n": Color("#6E4A42")})
	_terug()
