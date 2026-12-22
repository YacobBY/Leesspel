# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De vos met gladde vormen, net als de zeven nieuwe dieren (zie kern/dier_rond.gd). Het portret is het voorbeeld: spitse snuit, grote puntoren
## met een donkere punt en een wit hart, witte wangen die in een punt uitlopen, donkere sokken en een grote volle staart met een witte punt.
## Slank: een smal lijf op hoge poten, de staart is het enige dikke.
## Maten vanaf het voetpunt: x naar voren, y omhoog, z opzij (+ = de kant die je ziet). Houdingen: POSE in gasten.gd en HOUDING in gast/_deel.gd.
## Kostuums: speler, schipper en boswachter (_kleed voor het lijf, _hoofd voor hoed en baard); in een ander kostuum loopt hij gewoon bloot.
## Van achteren (p.achter) staat de kop lager en van je af gedraaid: dan zie je zijn achterhoofd met twee oren.
const Deel := preload("res://kern/gast/_deel.gd")

const WIT := Color("#FFFBF4")
const ROOD := Color("#DB6A62")
const MARINE := Color("#4F6CA6")
const MARINE_D := Color("#3E5688")
const GOUD := Color("#F4CB58")
const LEER := Color("#A9744C")
const OLIJF := Color("#8E9A62")
const HOED := Color("#9A7A52")
const RIET := Color("#D9AE72")
const PAK_BLAUW := Color("#8DBCE4")

var pak := ""
var trek: Array = []
var _lijf := Transform3D.IDENTITY

var _achter := false
var _kassen := [[], []]            ## per kant alles wat _bouw() onthoudt: ogen en neus worden pas daarna getekend

func houding(naam: String) -> Dictionary:
	var q := Deel.houding(naam, Gasten.POSE.get(naam, Gasten.POSE_EXTRA.get(naam, Gasten.POSE["rust"])), load("res://kern/gast/vos.gd"))
	return q.merged({"achter": 1}) if _achter else q

## Van achteren is het een ander model, dus elke kant heeft zijn eigen geheugen.
func _bouw(naam: String) -> Dictionary:
	var i := 1 if _achter else 0
	if _kassen[i].is_empty() or _kassen[i][0][0] != naam:
		_kas = ["", {}]
		super(naam)
		_kassen[i] = [_kas, p, _punt]
	_kas = _kassen[i][0]
	p = _kassen[i][1]
	_punt = _kassen[i][2]
	return _kas[1]

func plaat(naam: String, rot: int) -> Art.Plaat:
	_achter = rot in [1, 2]
	return super(naam, rot)

## Losse vlekjes vacht van een paar pixels (waar twee vormen elkaar net raken) krijgen de kleur van wat eromheen zit.
func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	var b: int = z["b"]
	var kl: Array = z["kl"]
	var gr: PackedInt32Array = z["gr"]
	var gezien := {}
	for i in gr.size():
		if gr[i] < 0 or gezien.has(i): continue
		var vlek: Array[int] = [i]
		var om := {}
		gezien[i] = true
		var n := 0
		while n < vlek.size():
			for o: int in [1, -1, b, -b]:
				var j := vlek[n] + o
				if gr[j] != gr[i]: continue
				if kl[j] != kl[i]: om[kl[j]] = om.get(kl[j], 0) + 1
				elif not gezien.has(j):
					gezien[j] = true
					vlek.append(j)
			n += 1
		if vlek.size() > 5 or om.is_empty() or not kl[i] in C.values(): continue
		var k: Color = om.keys().reduce(func(a, c): return a if om[a] >= om[c] else c)
		for j in vlek: kl[j] = k
	return z

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	match p["stand"]:
		"zit": _zittend()
		"op": _rechtop()
		"lig": _opgerold()
		_: _op_vier()

## Een poot: van de heup of schouder naar de voet, met een donkere sok.
func _poot(a: Vector3, knie: Vector3, voet: Vector3, g: String, dik := 2.1) -> void:
	_T = Transform3D.IDENTITY
	_staf(a, knie, dik, 1.75, C["b"], g)
	var s := knie.lerp(voet, 0.35)
	_staf(knie, s, 1.75, 1.6, C["b"], g)
	_staf(s, voet + Vector3(0, 1.5, 0), 1.65, 1.6, C["e"], g)
	_bol(voet + Vector3(0.8, 1.25, 0), Vector3(2.5, 1.45, 1.9), C["e"], g, 0.5)

func _op_vier() -> void:
	var hop := float(p.get("hop", 0))
	var schrik := int(p["oog"]) == 4
	var stap := int(p["stap"])
	var buk := float(p.get("buk", 0))
	var wijd := float(p.get("spreid", 0))
	var laag: bool = p["staart"] == "laag"
	var y := 9.6 + hop + (0.6 if p.get("zweef", 0) else 0.0) - (0.6 if laag else 0.0)
	var knik := buk * 0.055 + (-0.20 if schrik else 0.0)
	_lijf = _stelsel(Vector3(-1.0 - float(p.get("leun", 0)) * 0.5, y - buk * 0.35, 0), knik)
	_T = _lijf
	_staf(Vector3(-5.0, 0.2, 0), Vector3(4.4, 0.6, 0), 3.9, 4.0, C["b"], "lijf")
	_bol(Vector3(5.4, 1.0, 0), Vector3(3.6, 4.5, 3.9), C["b"], "lijf", 2.0)
	_kleur(Vector3(8.4, -1.2, 0), Vector3(3.6, 5.4, 3.3), C["l"], "lijf")          # witte bef
	_wijs("rug", Vector3(-3.0, 4.0, 0))
	var duw := Deel.duwen(stap)
	for i in 4:
		var voor := i >= 2
		var kant := -1.0 if i % 2 == 0 else 1.0
		var a: Vector3 = _lijf * Vector3(5.4 if voor else -4.8, -1.0, kant * 2.5)
		var voet := Vector3((4.8 if voor else -6.0) + float(duw[i]) * 3.0, hop * 0.6, kant * (2.9 + wijd * 0.5))
		if wijd > 0.0: voet.x += wijd * (1.4 if voor else -0.6)
		if buk > 4.0 and voor: voet.x += 3.2
		if int(duw[i]) > 0: voet.y += 1.0
		elif p.get("zweef", 0) and i in [0, 3]: voet.y += 1.3
		if schrik and voor: voet.y += 1.6 if i == 2 else 0.6
		var knie := a.lerp(voet, 0.5) + Vector3(0.5 if voor else -0.7, 0, 0)
		_poot(a, knie, voet, "poot%d" % i, 2.1 if voor else 2.7)
	_staart_vier(schrik, laag)
	# de kop op een korte hals
	var hy_ := float(hy)
	var kop := Vector3(7.8 + hx * 0.8, 6.0 + hy_ * (0.75 if hy_ < 0.0 else 0.6), 0)
	if hy_ < -3.0: kop.x += 1.6
	if p.get("mand", 0): kop.y += 0.6
	if p.has("achter"): kop += Vector3(-1.4, -1.8, 0)
	_nek(Vector3(5.0, 2.0, 0), kop + Vector3(-1.0, -1.6, 0))
	_kop(_lijf * _stelsel(kop, -knik + maxf(0.0, -hy_ - 1.0) * 0.07 + (0.10 if p["mond"] == 2 else 0.0), _draai()))
	_kleed(_lijf, Vector3(6.4, 2.6, 0), 0.62)
	if p.get("last", 0): _bundel(_lijf * Vector3(-2.6, 6.8, 0))

func _draai() -> float: return -0.30 if p.has("achter") else 0.46

func _nek(a: Vector3, b: Vector3) -> void:
	_T = _lijf
	_staf(a, b, 3.3, 3.2, C["b"], "lijf", 1.6)

func _staart_vier(schrik: bool, laag: bool) -> void:
	var tz: float = {"l": -3.0, "r": 3.0}.get(p["staart"], 0.0)
	var a: Vector3 = _lijf * Vector3(-7.6, 1.4, 0)
	var l: Array
	if laag: l = [a, a + Vector3(-3.0, -1.6, 1.0), a + Vector3(-4.4, -5.0, 3.6), a + Vector3(-3.0, -7.0, 8.4)]
	elif schrik: l = [a, a + Vector3(-2.2, 4.0, 0), a + Vector3(-3.0, 9.0, 0), a + Vector3(-2.4, 14.2, 0)]
	else: l = [a, a + Vector3(-3.4, 0.2, tz * 0.2), a + Vector3(-6.4, 3.8, tz * 0.7), a + Vector3(-7.4, 9.8, tz * 1.3)]
	_pluim(l, 1.18 if schrik else 1.0)

## De staart: smal aan het begin, dan vol, met een witte punt.
func _pluim(l: Array, vol := 1.0) -> void:
	_T = Transform3D.IDENTITY
	var n := l.size() - 1
	var vorig: Vector3 = l[0]
	for i in 12:
		var t := (i + 1) / 12.0 * n
		var a := mini(int(t), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], t - a)
		w.y = maxf(w.y, _dik((i + 1) / 12.0) * vol * 0.8)
		_staf(vorig, w, _dik(i / 12.0) * vol, _dik((i + 1) / 12.0) * vol, C["l"] if i >= 8 else C["b"], "staart", 0.3)
		vorig = w

static func _dik(t: float) -> float: return lerpf(1.5, 3.9, smoothstep(0.0, 0.5, t)) - 3.4 * pow(smoothstep(0.62, 1.0, t), 1.5)

func _zittend() -> void:
	var sip := int(p["mond"]) == 2
	_lijf = _stelsel(Vector3(-3.4, 4.2, 0), -0.98 if not sip else -0.80)
	_T = _lijf
	_staf(Vector3(0, 0, 0), Vector3(9.0, 0.4, 0), 4.3, 3.6, C["b"], "lijf")
	_kleur(Vector3(8.6, -3.2, 0), Vector3(5.6, 3.6, 2.9), C["l"], "lijf")
	_wijs("rug", Vector3(3.0, 4.0, 0))
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:              # dijen en achtervoeten
		var g := "bil%d" % kant
		_bol(Vector3(-2.0, 4.0, kant * 3.6), Vector3(4.2, 4.0, 2.4), C["b"], g)
		_bol(Vector3(2.4, 1.25, kant * 4.6), Vector3(2.7, 1.35, 1.7), C["e"], g)
	var s: Vector3 = _lijf * Vector3(8.0, -0.6, 0)
	var arm := int(p.get("poot", 0))
	_poot(s + Vector3(0.6, -0.6, 2.4), Vector3(s.x + 1.6, 4.4, 2.4), Vector3(s.x + 1.6, 0, 2.4), "poot3", 1.9)
	if arm == 0: _poot(s + Vector3(0.6, -0.6, -2.4), Vector3(s.x + 1.6, 4.4, -2.4), Vector3(s.x + 1.6, 0, -2.4), "poot2", 1.9)
	else: _arm(s + Vector3(0.6, -0.2, -2.6), arm, -1.0, "poot2")          # de verre poot: die steekt naast de snuit uit
	# de staart ligt om hem heen, met de punt naar voren
	var tz: float = {"l": -1.2, "r": 1.2}.get(p["staart"], 0.0)
	_pluim([Vector3(-6.6, 2.6, 1.0), Vector3(-9.8, 3.0, 4.6), Vector3(-7.6, 3.2, 9.4), Vector3(-1.0, 3.0 + absf(tz), 11.2 + tz * 0.4)], 0.94)
	var kop := s + Vector3(0.8 + hx * 0.6, 6.4 + hy * 0.5, 0) + (Vector3(-1.2, -1.6, 0) if p.has("achter") else Vector3.ZERO)
	_T = Transform3D.IDENTITY
	_staf(s + Vector3(-0.8, 0.8, 0), kop + Vector3(-0.8, -1.4, 0), 3.4, 3.2, C["b"], "lijf", 1.6)
	_kop(_stelsel(kop, 0.14 if sip else 0.0, _draai()))
	_kleed(_stelsel(s + Vector3(-1.4, -1.4, 0), -0.98), Vector3(3.0, 0.2, 0), 0.25)

func _rechtop() -> void:
	var hop := float(p.get("hop", 0))
	_lijf = _stelsel(Vector3(-1.6, 7.0 + hop, 0), -1.40)
	_T = _lijf
	_staf(Vector3(0, 0, 0), Vector3(8.6, 0.2, 0), 4.1, 3.6, C["b"], "lijf")
	_kleur(Vector3(5.6, -3.4, 0), Vector3(8.0, 3.2, 2.9), C["l"], "lijf")
	_wijs("rug", Vector3(4.0, 4.0, 0))
	for kant: float in [-1.0, 1.0]:
		var voet := Vector3((1.4 if kant < 0.0 else -1.8) if hop > 0.0 else -0.2, hop * (0.9 if kant < 0.0 else 0.6), kant * 3.4)
		_poot(_lijf * Vector3(0.0, -0.4, kant * 2.2), voet + Vector3(0.8, 4.2, 0), voet, "poot%d" % kant, 2.7)
	var s: Vector3 = _lijf * Vector3(8.2, 0, 0)
	for kant: float in [-1.0, 1.0]: _arm(s + Vector3(0.4, 0.2, kant * 2.8), int(p.get("poot", 4)), kant, "arm%d" % kant)
	var tz: float = {"l": -1.6, "r": 1.6}.get(p["staart"], 0.0)
	var a: Vector3 = _lijf * Vector3(-1.6, 2.4, 0)
	_pluim([a, a + Vector3(-4.4, 0.4, tz * 0.3), a + Vector3(-7.6, 4.4, tz), a + Vector3(-7.8, 10.4, tz * 1.6)])
	var kop := s + Vector3(0.6, 6.0 + hy * 0.5, 0) + (Vector3(-1.0, -1.0, 0) if p.has("achter") else Vector3.ZERO)
	_T = Transform3D.IDENTITY
	_staf(s, kop + Vector3(-0.6, -1.4, 0), 3.4, 3.2, C["b"], "lijf", 1.6)
	_kop(_stelsel(kop, -0.10, _draai()))
	_kleed(_stelsel(s + Vector3(-0.8, -1.4, 0), -1.40), Vector3(3.0, 0.2, 0), 0.12)

## Een voorpoot die iets doet: 1 wijst, 2 en 3 zwaait, 4 en 5 juicht.
func _arm(s: Vector3, wat: int, kant: float, g: String) -> void:
	var w: Array = {1: [[4.6, -0.4, 2.6], [9.4, 2.0, 4.6]], 2: [[1.4, -0.4, 4.4], [2.0, 6.4, 7.8]], 3: [[1.6, -0.4, 4.2], [4.6, 6.2, 6.0]],
		4: [[0.6, 1.4, 4.4], [-0.6, 8.8, 9.6]], 5: [[1.0, -0.2, 4.4], [0.4, 5.0, 9.8]]}[wat]
	if wat >= 4 and kant < 0.0: w = [[1.8, -0.6, 4.4], [4.4, 4.6 if wat == 4 else 2.4, 9.4]]      # naar opzij: naast zijn kop lijkt hij een derde oor
	elif wat == 4: w = [[0.8, 0.0, 4.6], [1.0, 5.4, 10.4]]                 # en deze blijft vrij van zijn wang
	var e := s + Vector3(w[0][0], w[0][1], w[0][2] * kant)
	var h := s + Vector3(w[1][0], w[1][1], w[1][2] * kant)
	_T = Transform3D.IDENTITY
	_staf(s, e, 1.9, 1.7, C["b"], g)
	var m := e.lerp(h, 0.35)
	_staf(e, m, 1.7, 1.6, C["b"], g)
	_staf(m, h, 1.65, 1.7, C["e"], g)
	_bol(h, Vector3(2.0, 2.0, 2.0), C["e"], g, 0.4)

func _opgerold() -> void:
	var adem := 0.6 if p.get("adem", 0) else 0.0
	_lijf = _stelsel(Vector3(-2.6, 4.2, -0.6), 0.10)
	_T = _lijf
	_bol(Vector3(-1.4, adem * 0.5, 0), Vector3(7.4, 4.6 + adem, 5.4), C["b"], "lijf")
	_bol(Vector3(4.4, -0.6, 0), Vector3(5.0, 3.8 + adem * 0.4, 4.6), C["b"], "lijf", 3.0)
	_wijs("rug", Vector3(-2.0, 4.6, 0))
	_T = Transform3D.IDENTITY
	_bol(Vector3(-4.6, 3.6, 4.0), Vector3(4.0, 3.6, 2.4), C["b"], "bil")
	if not "baard" in trek: _staf(Vector3(6.0, 1.7, -3.4), Vector3(11.4, 1.5, -2.6), 1.7, 1.6, C["e"], "poot2")
	_pluim([Vector3(-9.0, 2.6, 1.6), Vector3(-9.6, 3.0, 7.0), Vector3(-3.6, 3.2, 10.2), Vector3(4.6, 3.0, 10.4)], 0.98)
	_kop(_stelsel(Vector3(5.8 if not p.has("achter") else 4.4, 5.2 + adem * 0.3, 0.6), 0.16, _draai(), 0.06))
	_kleed(_lijf, Vector3(6.2, 0.4, 0), 0.2)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	var licht: Color = C["l"]
	_bol(Vector3(0.0, 1.6, 0), Vector3(5.0, 4.9, 5.9), C["b"], "kop")
	for kant: float in [-1.0, 1.0]:          # de witte wang loopt uit in een punt
		_staf(Vector3(1.6, -0.4, kant * 3.6), Vector3(-0.2, -2.4, kant * 7.8), 2.9, 0.5, licht, "kop", 1.0)
	# een lange spitse snuit: van boven oranje, van onder wit
	_staf(Vector3(3.0, -0.5, 0), Vector3(8.8, -1.0, 0), 3.0, 1.3, C["b"], "kop", 1.2)
	if int(p["mond"]) in [1, 3]: _staf(Vector3(3.4, -2.6, 0), Vector3(7.2, -3.6 - (0.5 if p["mond"] == 3 else 0.0), 0), 1.6, 0.9, licht, "kop", 0.4)
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(4.6, -2.6, kant * 4.4), Vector3(6.6, 3.0, 4.6), licht, "kop")
	_kleur(Vector3(8.0, -2.9, 0), Vector3(5.0, 2.5, 4.0), licht, "kop")
	if "bles" in trek: _kleur(Vector3(4.2, 4.0, 0), Vector3(4.6, 5.0, 1.1), licht, "kop")
	_oren()
	_wijs("neus", Vector3(9.4, -0.1, 0))
	_wijs("bek", Vector3(8.8, -2.4, 0))
	_wijs("wang", Vector3(4.6, -1.4, 5.4))
	_wijs("oog_ver", Vector3(4.6, 1.7, -3.1))
	_wijs("oog", Vector3(4.6, 1.7, 3.1))
	if p.get("mand", 0): _mand(t * Vector3(8.6, -2.6, 0))
	_hoofd(t)

## Grote puntoren: donkere punt, wit hart. Sip en slapend liggen ze plat opzij.
func _oren() -> void:
	var w: Array = {"perk": [Vector3(-0.8, 12.6, 5.4), 3.2], "vooruit": [Vector3(0.6, 11.8, 5.6), 3.1], "hang": [Vector3(-3.0, 2.6, 10.4), 2.7],
		"schrik": [Vector3(-0.8, 13.2, 4.8), 3.2]}.get(p["oor"], [Vector3(-1.2, 11.8, 5.8), 3.2])
	for kant: float in [-1.0, 1.0]:
		var hang: bool = p["oor"] == "hang"
		var voet := Vector3(-0.6, 4.0, kant * 3.5) if not hang else Vector3(-1.0, 3.4, kant * 4.2)
		var top := Vector3(w[0].x, w[0].y, w[0].z * kant)
		if hy < -3 and p["stand"] == "vier": top.x -= 3.0           # kop omlaag: anders wijzen ze recht naar je toe
		var g := "oor%d" % kant
		_staf(voet, top, w[1], 0.4, C["b"], g)
		var r := (top - voet).normalized()
		var as_ := _vlak(r, Vector3(0, 0, 1) if absf(r.z) < 0.75 else Vector3(0, 1, 0))
		_vlek.append([(_T * Transform3D(as_, top)).affine_inverse(), Vector3(voet.distance_to(top) * 0.42, 9, 9), C["e"], g])
		if pak != "schipper": _vlek.append([(_T * Transform3D(as_, voet.lerp(top, 0.34) + Vector3(2.6, 0, 0))).affine_inverse(), Vector3(2.9, 1.4, 1.9), C["l"], g])

# ------------------------------------------------------------------------------ kleren

## Trui, jas, doek en tas. `t` = een stelsel met x langs de rug naar de nek en y naar buiten over de rug, `nek` = het midden van de hals daarin,
## `helling` = hoe ver de hals daar rechtop staat.
func _kleed(t: Transform3D, nek: Vector3, helling: float) -> void:
	match pak:
		"schipper":
			_T = t
			_trui(nek, WIT, 10.4)
			for i in 3: _kleur(Vector3(nek.x - 3.2 - i * 2.8, 0, 0), Vector3(0.62, 14, 14), MARINE, "lijf")          # drie brede strepen
			_doek(t, nek, helling, ROOD, false)
		"boswachter":
			_T = t
			_trui(nek, OLIJF.darkened(0.16), 10.4)
			_trui(nek, OLIJF, 9.4)
			_doek(t, nek, helling, Color("#F6CE62"), true)
		"speler":
			_T = t
			_kleur(Vector3(nek.x - 4.6, 0, 0), Vector3(0.6, 14, 14), LEER, "lijf")
			_doek(t, nek, helling, Color("#6E9BDC"), true)
			for q in [[-1.6, 0.2, 4.6], [1.4, -0.4, 5.6], [3.6, -2.2, 4.8]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(0.9, 0.9, 0.9), WIT, "doek")
			_tas(t, nek)

func _trui(nek: Vector3, kl: Color, lang: float) -> void: _kleur(Vector3(nek.x - lang * 0.5 + 0.8, 0, 0), Vector3(lang * 0.5, 40, 40), kl, "lijf")

## Een doek om de hals, met of zonder punt op de borst.
func _doek(t: Transform3D, nek: Vector3, helling: float, kl: Color, punt: bool) -> void:
	_T = t * Transform3D(Basis(Vector3.BACK, -helling), nek)
	_bus(Vector3(0, 0, 0), 1.3, 4.9 if punt else 5.6, 4.3, kl, "doek", 1.1)
	if punt: _staf(Vector3(1.4, -0.6, 3.0), Vector3(2.6, -5.6, 4.4), 3.0, 0.5, kl, "doek", 0.8)

## De tas van de speler, aan de kant die je ziet.
func _tas(t: Transform3D, nek: Vector3) -> void:
	_T = Transform3D(Basis.IDENTITY, t * Vector3(nek.x - 4.8, -2.4, 4.6))
	_bol(Vector3(0, -0.4, 0.4), Vector3(3.6, 3.0, 1.9), LEER, "tas")
	_kleur(Vector3(0, 2.0, 0.6), Vector3(5.0, 2.4, 4.0), LEER.darkened(0.22), "tas")
	_wijs("gesp", Vector3(0.2, -0.6, 2.3))

func _hoofd(t: Transform3D) -> void:
	var H := t * _stelsel(Vector3(-0.8, 6.1 if pak == "schipper" else 5.6, 0), -0.12)
	match pak:
		"schipper":
			_T = H
			_bus(Vector3(0.2, 0.2, 0), 1.1, 4.9, 5.0, MARINE, "pet", 0.3)
			_bus(Vector3(-0.2, 2.6, 0), 1.6, 5.2, 6.0, WIT, "bol", 1.3)
			_bol(Vector3(4.6, -0.7, 0), Vector3(3.0, 0.8, 4.4), MARINE_D, "klep")
			_wijs("teken", Vector3(5.8, 1.9, 0))
		"boswachter":
			_T = H
			_bus(Vector3(0, 0.0, 0), 0.6, 7.2, 7.4, HOED, "rand", 0.5)
			_bus(Vector3(0, 2.8, 0), 2.6, 4.4, 3.7, HOED, "hoed", 1.2)
			_kleur(Vector3(0, 0.9, 0), Vector3(9, 1.0, 9), OLIJF.darkened(0.3), "hoed")
			_staf(Vector3(-1.0, 1.4, 4.6), Vector3(-3.6, 6.8, 5.4), 0.9, 0.5, ROOD, "veer")
	if "baard" in trek:                      # een grote krullende baard, met de snuit erboven
		_T = t
		for kant: float in [-1.0, 1.0]:
			_bol(Vector3(2.4, -2.0, kant * 5.8), Vector3(2.4, 2.7, 2.2), WIT, "baard", 0.5)
			_bol(Vector3(4.6, -4.2, kant * 3.4), Vector3(2.6, 2.7, 2.5), WIT, "baard", 0.5)
			_staf(Vector3(8.0, -2.4, kant * 0.9), Vector3(6.6, -3.0, kant * 4.2), 1.2, 0.7, WIT, "snor", 0.3)
		_bol(Vector3(5.8, -5.4, 0), Vector3(2.7, 3.1, 2.7), WIT, "baard", 0.5)

func _mand(m: Vector3) -> void:
	_T = Transform3D.IDENTITY
	for i in 5:
		var a := PI * i / 5.0
		var b := PI * (i + 1) / 5.0
		_staf(m + Vector3(0, -2.4 + sin(a) * 2.6, cos(a) * 3.0), m + Vector3(0, -2.4 + sin(b) * 2.6, cos(b) * 3.0), 0.55, 0.55, LEER, "beugel")
	_bus(m + Vector3(0, -4.6, 0), 2.0, 2.8, 3.5, RIET, "mand", 0.4)
	_bol(m + Vector3(0, -2.6, 0), Vector3(2.9, 1.5, 2.9), Color("#F3A9BA"), "doekje")

func _bundel(m: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_bol(m, Vector3(4.2, 3.8, 4.4), PAK_BLAUW, "bundel")
	for q in [[2.4, 2.0, 2.6], [3.4, -0.6, 1.6], [0.4, 1.0, 4.0], [-3.0, 1.6, 1.0]]: _kleur(m + Vector3(q[0], q[1], q[2]), Vector3(0.8, 0.8, 0.8), Color("#C9E1F6"), "bundel")
	for kant: float in [-1.0, 1.0]: _staf(m + Vector3(0, 3.4, 0), m + Vector3(0, 5.6, kant * 2.4), 0.8, 1.2, Color("#6A9CCF"), "knoop")

# ------------------------------------------------------------------------------ gezicht, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_ogen_erop(img, z, o, spiegel)
	if "wenkbrauw" in trek and pak != "schipper":
		var w := {"w": C["l"]}
		_erop(img, z, "oog", [".ww", "www"], w, o, spiegel, Vector2i(0, -5))
		_erop(img, z, "oog_ver", ["ww"], w, o, spiegel, Vector2i(0, -5))
	if int(p["oog"]) == 2:               # sip: zorgelijke wenkbrauwen
		var b := {"b": C["d"].darkened(0.38)}
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], b, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], b, o, spiegel, Vector2i(0, -5))
	if int(p["oog"]) == 1: _erop(img, z, "wang", [".pp.", "pppp"], {"p": Color("#F6B9B0")}, o, spiegel)
	if _punt.has("teken"): _erop(img, z, "teken", [".ggg.", "ggkgg", "gkkkg", "ggkgg", ".ggg."], {"g": GOUD, "k": Color("#B98A35")}, o, spiegel)
	if _punt.has("gesp"): _erop(img, z, "gesp", ["gg", "gG"], {"g": GOUD, "G": Color("#C9973A")}, o, spiegel)
	var K := {"N": Color("#5E463E"), "n": Color("#9A7F74"), "l": Color("#8A6456"), "m": MOND, "t": TONG}
	_erop(img, z, "bek", {1: ["mmmm", "mttm"], 2: [".ll.", "l..l"], 3: ["mmmm", "mmmm", "mttm"]}.get(int(p["mond"]), ["l..l", ".ll."]), K, o, spiegel)
	_erop(img, z, "neus", [".NnN.", "NNNNN", ".NNN."], K, o, spiegel, Vector2i.ZERO)

## Waar iets in de bek of op de rug komt; van achteren zit de kop ergens anders.
func ankerpunten(naam: String) -> Dictionary:
	_achter = false
	var uit := super(naam)
	_achter = true
	var w := super(naam)
	for k: String in uit:
		for rot: int in [1, 2]: uit[k][rot] = w[k][rot]
	return uit
