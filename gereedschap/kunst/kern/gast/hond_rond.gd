# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## DE HOND IN DE WERELD, in dezelfde tekenwijze als de nieuwe dieren (kern/dier_rond.gd): gladde vormen, per pixel getekend. Voorbeeld is zijn
## portret: een brede ronde kop, lange bruine flaporen opzij, een lichte snuit en een lichte punt aan zijn staart. Slank lijf, vier dunne poten.
## Kern/gast/hond.gd roept dit aan. Zijn kostuums staan in _hoed() en _kleed();
## een nieuw kostuum teken je daar, en de naam zet je in KLEREN.
##
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet). Elke houding bouwt lijf en poten zelf en geeft dan twee
## plekken door aan de kleren: `_hals` (y langs de nek, x naar voren) en `_flank` (waar een tas hangt, z naar buiten).

const KLEREN := ["", "speler", "postbode", "stationschef"]

const BAND := Color("#6BC5A4")
const DOEK := Color("#6E9BDC")
const MARINE := Color("#5674B2")
const MARINE_D := Color("#40568A")
const GOUD := Color("#F4CB58")
const ROOD := Color("#DB6A62")
const LEER := Color("#A9704A")
const LEER_D := Color("#7E5237")
const TAS := Color("#E9B65C")
const TAS_D := Color("#C98C44")
const RIET := Color("#DDB57C")
const RIET_D := Color("#BA8C56")
const BUNDEL := Color("#8DBCE4")
const NEUS_D := Color("#5A443C")

var pak := ""
var trek: Array = []
var achter := false
var _kast := {}                    ## per kant (van voren, van achteren) wat er in deze houding gebouwd is
var _hals := Transform3D.IDENTITY
var _flank := Transform3D.IDENTITY
var _mouw := []                    ## groepen van poten die een mouw krijgen, met de hoogte waar hij ophoudt

static var _alle := {}

func _init() -> void: groot = 0.89

## De hond in dit kostuum en deze vacht; een keer gemaakt.
static func van(pak_: String, kleuren: Dictionary, trek_: Array) -> RefCounted:
	var sl := "%s/%s/%s" % [pak_, str(kleuren), ",".join(trek_)]
	if not _alle.has(sl):
		if not pak_ in KLEREN: push_error("hond_rond.gd: het kostuum '%s' is nog niet getekend, zie _kleed()" % pak_)
		var h = load("res://kern/gast/hond_rond.gd").new()
		h.id = "hond"
		h.pak = pak_
		h.trek = trek_
		h.C = kleuren
		h.geg = {"kleuren": kleuren}
		_alle[sl] = h
	return _alle[sl]

## Van achteren kijkt hij van ons weg, van voren draait hij zijn kop een beetje naar ons toe: dat zijn twee bouwsels.
func plaat(naam: String, rot: int) -> Art.Plaat:
	achter = rot in [1, 2]
	if _kast.get("naam", "") != naam: _kast = {"naam": naam}
	var was: Array = _kast.get(achter, [["", {}], {}])
	_kas = was[0]
	_punt = was[1]                 # ogen en neus horen bij dit bouwsel, niet bij dat van de andere kant
	var uit := super(naam, rot)
	_kast[achter] = [_kas, _punt]
	return uit

func ankerpunten(naam: String) -> Dictionary:
	var l := []
	for a: bool in [false, true]:
		achter = a
		_kas = ["", {}]
		l.append(super(naam))
	_kast = {}
	for k: String in l[0]:
		for rot in [1, 2]: l[0][k][rot] = l[1][k][rot]
	return l[0]

func houding(naam: String) -> Dictionary: return Gasten.pose_van(naam)

# ------------------------------------------------------------------------------ houdingen

func model() -> void:
	_mouw = []
	if p["lig"]: _lig()
	elif p.get("steiger", 0) and p.get("poot", 0): _op()
	elif p["zit"] or p.get("poot", 0): _zit()
	else: _vier()

## Op vier poten: staan, lopen, happen, sluipen, strekken en schrikken.
func _vier() -> void:
	var hop := float(p.get("hop", 0))
	var schrik: bool = int(p["oog"]) == 4
	var buk := float(p.get("buk", 0))
	var sip: bool = p["oor"] == "hang"
	var laag: bool = hy <= -4
	var knik := 0.0
	var y := 9.6 + hop + (0.6 if p.get("zweef", 0) else 0.0)
	if schrik: knik = -0.26; y += 0.6
	if buk > 3.0: knik = 0.36; y -= 0.8
	elif buk > 0.0: y -= 1.4
	if sip: knik = 0.06; y -= 0.4
	if laag: knik = 0.10
	var LIJF := _stelsel(Vector3(-2.0, y, 0), knik)
	_T = LIJF
	_bol(Vector3(5.0, 0.6, 0), Vector3(4.9, 5.2, 4.6), C["b"], "lijf")
	_bol(Vector3(-0.5, 0.3, 0), Vector3(6.4, 4.2, 4.1), C["b"], "lijf", 4.0)
	_bol(Vector3(-5.2, 0.4, 0), Vector3(4.4, 4.6, 4.5), C["b"], "lijf", 4.0)
	_kleur(Vector3(9.6, -2.0, 0), Vector3(4.2, 6.0, 3.4), C["l"], "lijf")
	_wijs("rug", Vector3(-1.0, 4.6, 0))
	# de kop
	var k := Vector3(10.6 + hx * 0.8, 8.8 + hy * 0.75, 0)
	var kn := -knik - (0.10 if not achter else 0.0)
	if laag: k = Vector3(12.0 + hx * 0.6, 7.6 + hy * 1.05, 0); kn = 0.16 - hy * 0.02
	if sip: k += Vector3(0.4, -0.9, 0); kn += 0.20
	if schrik: k += Vector3(-1.4, 0.6, 0); kn -= 0.10
	if buk > 3.0: k = Vector3(10.6, 8.6, 0); kn = -0.36
	_staf(Vector3(6.0, 2.4, 0), k + Vector3(-1.2, -2.6, 0), 4.0, 3.9, C["b"], "lijf", 3.0)
	_hals = LIJF * _stelsel(Vector3(6.4, 2.6, 0).lerp(k + Vector3(-1.2, -2.6, 0), 0.42), 0.62 if not laag else 1.1)
	_flank = LIJF * _stelsel(Vector3(-2.8, 0.7, 4.2))
	# de staart
	var tz: float = {"l": -2.8, "r": 2.8}.get(p["staart"], 0.0)
	var s: Array = [Vector3(-8.4, 2.0, 0), Vector3(-11.6, 4.4, tz * 0.4), Vector3(-12.0, 8.0, tz * 0.9), Vector3(-10.4, 10.9, tz * 1.3)]
	if p["staart"] == "laag": s = [Vector3(-9.2, 1.6, 0), Vector3(-12.6, -0.4, 0.4), Vector3(-13.8, -3.8, 0.8), Vector3(-15.0, -6.0, 1.0)]
	if schrik: s = [Vector3(-9.0, 2.0, 0), Vector3(-12.0, 5.6, 0), Vector3(-12.8, 10.4, tz * 0.2), Vector3(-12.6, 15.0, tz * 0.3)]
	_staart(LIJF, s, 0.5 if schrik else 0.0)
	# de poten
	var duw := Gasten.duwen(int(p["stap"]))
	for i in 4:
		var voor := i >= 2
		var kant := -1.0 if i % 2 == 0 else 1.0
		var heup: Vector3 = LIJF * Vector3(5.2 if voor else -5.4, -1.4, kant * 2.5)
		var voet := Vector3((3.8 if voor else -8.0) + int(duw[i]) * 2.8, 0.0, kant * 3.1)
		if int(duw[i]) > 0: voet.y = 1.4
		elif p.get("zweef", 0) and i in [0, 3]: voet = Vector3(voet.x + 0.6, 1.4, voet.z)
		if schrik:
			voet = Vector3(heup.x + (5.2 if voor else -2.2), hop * 0.9, kant * 4.6)
			if voor: voet.y += 3.0 if hop > 0.0 else 0.0
		if buk > 3.0 and voor: voet = Vector3(10.0, 0, kant * 3.6)
		_poot(heup, voet, i, voor)
	_kop(LIJF * _stelsel(k, kn, -0.06 if achter else 0.38, 0.10 if p["staart"] == "l" and p["oor"] == "perk" and p["mond"] == 0 else 0.0))
	_kleed()
	_vracht(LIJF)

func _poot(heup: Vector3, voet: Vector3, i: int, voor: bool) -> void:
	_T = Transform3D.IDENTITY
	var g := "been%d" % i
	if voor: _mouw.append([g, heup])
	else: _bol(heup + Vector3(0.4, 0.6, 0), Vector3(3.6, 4.0, 2.4), C["b"], g)
	_staf(heup, voet + Vector3(0, 2.2, 0), 2.4, 1.9, C["b"], g, 0.0 if voor else 1.6)
	_voet(voet, g)

func _voet(voet: Vector3, g: String) -> void:
	_bol(voet + Vector3(0.9, 1.5, 0), Vector3(2.9, 1.7, 2.3), C["l"], g, 0.5)

## Rechtop op zijn billen; met `poot` wijst of zwaait hij.
func _zit() -> void:
	var arm := int(p.get("poot", 0))
	var sip: bool = p["oor"] == "hang"
	_T = Transform3D.IDENTITY
	_bol(Vector3(-4.6, 4.7, 0), Vector3(5.2, 4.7, 5.0), C["b"], "lijf")
	_bol(Vector3(-0.6, 9.4, 0), Vector3(4.2, 5.6, 4.4), C["b"], "lijf", 4.5)
	_kleur(Vector3(4.4, 8.0, 0), Vector3(3.8, 6.6, 3.3), C["l"], "lijf")
	_wijs("rug", Vector3(-6.6, 9.0, 0))
	var k := Vector3(3.6 + hx * 0.5, 18.4 + hy * 0.5 - (1.6 if sip else 0.0), 0)
	_staf(Vector3(0.2, 11.4, 0), k + Vector3(-1.0, -2.6, 0), 3.9, 3.8, C["b"], "lijf", 3.0)
	_hals = _stelsel(Vector3(1.2, 13.0, 0), 0.24)
	_flank = _stelsel(Vector3(-4.4, 6.8, 4.8), -0.5)
	var tz: float = {"l": -2.0, "r": 2.4}.get(p["staart"], 0.0)
	if sip: _staart(Transform3D.IDENTITY, [Vector3(-8.4, 2.4, 1.0), Vector3(-10.6, 1.9, 4.4), Vector3(-8.4, 1.8, 8.4), Vector3(-3.8, 1.8, 9.8)])
	else: _staart(Transform3D.IDENTITY, [Vector3(-8.4, 3.0, 0), Vector3(-11.6, 2.7, tz * 0.5), Vector3(-13.8, 5.0, tz), Vector3(-13.8, 8.6, tz * 1.4)])
	for kant: float in [-1.0, 1.0]:
		var g := "dij%d" % kant
		_T = Transform3D.IDENTITY
		_bol(Vector3(-2.6, 3.9, kant * 3.8), Vector3(4.2, 3.9, 2.4), C["b"], g)
		_voet(Vector3(1.4, 0, kant * 5.0), g)
		if arm > 0 and kant < 0.0: continue
		_mouw.append(["arm%d" % kant, Vector3(1.6, 8.6, kant * 2.4)])
		_staf(Vector3(1.6, 8.6, kant * 2.4), Vector3(3.8, 2.2, kant * 2.7), 2.4, 1.9, C["b"], "arm%d" % kant)
		_voet(Vector3(3.8, 0, kant * 2.7), "arm%d" % kant)
	if arm > 0:
		var h: Vector3 = {1: Vector3(15.6, 14.4, -5.2), 2: Vector3(5.0, 20.4, -14.4), 3: Vector3(8.0, 15.4, -15.2)}[arm]
		var e: Vector3 = {1: Vector3(8.4, 10.6, -4.8), 2: Vector3(2.4, 12.8, -9.8), 3: Vector3(3.6, 11.4, -9.4)}[arm]
		_arm(Vector3(0.8, 10.6, -3.0), e, h, "arm-1")
	_kop(_stelsel(k, 0.12 if sip else -0.08, -0.06 if achter else 0.38, 0.07 if arm > 1 else 0.0))
	_kleed()

func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	_T = Transform3D.IDENTITY
	_mouw.append([g, s])
	_staf(s, e, 2.3, 1.9, C["b"], g)
	_staf(e, h, 1.9, 1.8, C["b"], g, 0.6)
	_bol(h, Vector3(2.4, 2.4, 2.4), C["l"], g, 0.4)

## Juichen: op zijn achterpoten, voorpoten in de lucht.
func _op() -> void:
	var hop := float(p.get("hop", 0))
	var los := hop > 0.0
	_T = _stelsel(Vector3(-1.0, hop, 0))
	_bol(Vector3(-0.4, 8.6, 0), Vector3(4.2, 4.6, 4.5), C["b"], "lijf")
	_bol(Vector3(0.6, 13.6, 0), Vector3(4.0, 5.0, 4.3), C["b"], "lijf", 4.5)
	_kleur(Vector3(5.0, 11.4, 0), Vector3(3.8, 7.6, 3.3), C["l"], "lijf")
	_wijs("rug", Vector3(-4.6, 12.0, 0))
	var k := Vector3(2.6, 22.0 if los else 21.2, 0)
	_staf(Vector3(0.8, 15.6, 0), k + Vector3(-0.8, -2.6, 0), 3.9, 3.8, C["b"], "lijf", 3.0)
	var B := _T
	_hals = B * _stelsel(Vector3(1.0, 16.8, 0), 0.16)
	_flank = B * _stelsel(Vector3(-1.6, 9.0, 4.6), -0.9)
	var tz: float = {"l": -2.4, "r": 2.4}.get(p["staart"], 0.0) - (0.0 if achter else 7.0)       # van voren achter hem, vrij van de poot
	_staart(B, [Vector3(-3.8, 7.2, 0), Vector3(-7.6, 5.4, tz * 0.4), Vector3(-10.8, 5.6, tz * 0.8), Vector3(-12.2, 8.8, tz * 1.1)])
	for kant: float in [-1.0, 1.0]:
		_T = Transform3D.IDENTITY
		var g := "been%d" % kant
		var voet := Vector3(-0.8, 0.0, kant * 3.4)
		if los: voet = Vector3(-2.6 if kant > 0.0 else 2.2, hop * (0.5 if kant > 0.0 else 0.9), kant * 4.6)
		_staf(B * Vector3(-0.4, 7.4, kant * 2.4), voet + Vector3(0, 2.2, 0), 3.0, 2.1, C["b"], g)
		_voet(voet, g)
		var h := Vector3(4.0, 17.4, kant * 14.4) if los else Vector3(3.0, 22.4, kant * 13.0)
		_arm(B * Vector3(0.8, 15.4, kant * 3.0), B * Vector3(1.8, 15.6, kant * 8.4), B * h, "arm%d" % kant)
	_kop(B * _stelsel(k, -0.08, -0.06 if achter else 0.38, 0.06 if los else -0.06))
	_kleed()

## Opgerold: kin op de poten, oren op de vloer, staart om hem heen.
func _lig() -> void:
	var adem := 0.7 if p.get("adem", 0) else 0.0
	_T = Transform3D.IDENTITY
	_bol(Vector3(-6.0, 4.3 + adem * 0.4, 0), Vector3(5.8, 4.6 + adem, 5.4), C["b"], "lijf")
	_bol(Vector3(0.6, 3.9 + adem * 0.3, 0), Vector3(5.6, 4.2 + adem * 0.6, 4.8), C["b"], "lijf", 4.5)
	_wijs("rug", Vector3(-3.0, 8.0, 0))
	_hals = _stelsel(Vector3(3.6, 5.0, 0.2), 1.05, 0.1)
	_flank = _stelsel(Vector3(-2.6, 4.6 + adem * 0.4, 4.7), 0.0)
	_staart(Transform3D.IDENTITY, [Vector3(-10.4, 3.0, 1.6), Vector3(-11.4, 2.0, 6.0), Vector3(-7.4, 1.8, 9.0), Vector3(-2.8, 1.8, 9.6)])
	_bol(Vector3(-5.0, 3.4, 4.0), Vector3(4.2, 3.4, 2.2), C["b"], "dij")
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(4.0, 2.2, kant * 3.6), Vector3(11.4, 1.8, kant * 4.6), 2.0, 1.8, C["b"], "arm%d" % kant)
		_voet(Vector3(12.6, 0, kant * 4.6), "arm%d" % kant)
	_kop(_stelsel(Vector3(8.4, 5.9 + adem * 0.3, 0.6), 0.06, 0.0 if achter else 0.42, 0.05))
	_kleed()

## Een staart langs vier punten, dikker naar het eind, met een lichte punt.
func _staart(t: Transform3D, l: Array, dik := 0.0) -> void:
	_T = t
	var n := l.size() - 1
	var vorig: Vector3 = l[0]
	for i in 9:
		var s := (i + 1) / 9.0 * n
		var a := mini(int(s), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], s - a)
		var r := func(j: int) -> float: return 1.5 + dik + 0.9 * sin(j / 9.0 * PI * 0.72)
		_staf(vorig, w, r.call(i), r.call(i + 1), C["l"] if i > 5 else C["b"], "staart", 0.4)
		vorig = w

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0, 0.2, 0), Vector3(5.9, 5.7, 6.9), C["b"], "kop")
	_bol(Vector3(1.6, -2.0, 0), Vector3(5.2, 3.8, 6.2), C["b"], "kop", 2.0)
	_bol(Vector3(5.3, -1.8, 0), Vector3(3.7, 2.9, 4.1), C["l"], "kop", 1.0)
	if p["mond"] == 3: _bol(Vector3(4.8, -3.8, 0), Vector3(2.9, 2.0, 3.0), C["l"], "kop", 0.8)
	_kleur(Vector3(7.6, -2.1, 0), Vector3(4.2, 3.3, 4.6), C["l"], "kop")
	if "bles" in trek: _kleur(Vector3(5.4, 3.0, 0), Vector3(3.6, 5.6, 1.5), C["l"], "kop")
	if "vlek" in trek: _kleur(Vector3(5.2, 2.0, 3.5), Vector3(4.2, 3.7, 2.7), C["e"], "kop")
	_wijs("neus", Vector3(8.6, 0.1, 0))
	_wijs("bek", Vector3(8.4, -2.5, 0))
	_wijs("oog_ver", Vector3(5.1, 1.6, -3.5))
	_wijs("oog", Vector3(5.1, 1.6, 3.5))
	_wijs("wang", Vector3(4.8, -1.4, 5.0))
	if "snor" in trek:
		for kant: float in [-1.0, 1.0]: _staf(Vector3(7.0, -1.8, kant * 1.6), Vector3(6.0, -2.8, kant * 3.4), 1.7, 1.1, Color("#FFFBF4"), "kop", 0.6)
	_oren()
	_hoed(t)

## Lange flaporen, zoals op het portret: in rust plat langs de kop, blij en geschrokken vliegen ze op, sip hangen ze lang.
func _oren() -> void:
	var stand := str(p["oor"])
	if int(p["oog"]) == 4: stand = "schrik"
	elif p.get("steiger", 0) and not p.get("hop", 0): stand = "half"         # geland: poten hoog, oren zakken weer
	elif stand == "perk" and int(p["oog"]) == 0 and (int(p["mond"]) in [0, 3]): stand = "half"       # praten en opkijken: ze komen een beetje los
	for kant: float in [-1.0, 1.0]:
		var hier := stand
		if kant < 0.0 and int(p.get("poot", 0)) > 1 and not p.get("steiger", 0): hier = "rust"        # daar is de poot die zwaait
		var m := Vector3(-0.4, 3.4, kant * 6.3)
		var langs := Vector3(0.0, -1.0, kant * 0.26)
		var r := Vector3(5.4, 3.0, 1.5)
		var breed := false                     # met de platte kant naar ons toe
		match hier:
			"perk": m = Vector3(-0.4, 3.0, kant * 5.6); langs = Vector3(0.0, 0.62, kant * 0.80); r = Vector3(5.2, 3.3, 1.5); breed = true
			"schrik": m = Vector3(-0.4, 3.4, kant * 5.2); langs = Vector3(-0.1, 1.0, kant * 0.55); r = Vector3(5.4, 3.2, 1.5); breed = true
			"half": m = Vector3(-0.4, 3.4, kant * 6.0); langs = Vector3(0.0, -0.80, kant * 0.64); r = Vector3(5.2, 3.1, 1.5)
			"vooruit": langs = Vector3(0.34, -0.9, kant * 0.36)
			"hang": m = Vector3(0.0, 2.4, kant * 6.2); langs = Vector3(0.10, -1.0, kant * 0.10); r = Vector3(5.8, 3.0, 1.5)
		if p["lig"]: m = Vector3(-0.8, 2.6, kant * 6.0); langs = Vector3(-0.22, -0.85, kant * 0.5); r.x = 5.0
		langs = langs.normalized()
		var dwars := langs.cross(_T.basis.inverse() * Vector3(-1.0 if achter else 1.0, 1.0, 1.0)) if breed else Vector3(1, 0, 0)
		var g := "oor%d" % kant
		_blad(m + langs * (r.x - 1.0), langs, dwars, r, C["e"], g)
		_staf(m - langs * 0.4, m + langs * 2.0, 1.5, 1.8, C["e"], g, 1.2)

# ------------------------------------------------------------------------------ kleren

func _hoed(t: Transform3D) -> void:
	if pak == "postbode":
		_T = t * _stelsel(Vector3(-0.4, 5.5, 0), -0.06)
		_bus(Vector3(0, 0, 0), 1.1, 5.0, 5.1, MARINE_D, "band", 0.3)
		_bus(Vector3(0, 2.4, 0), 1.7, 5.4, 6.5, MARINE, "pet", 1.1)
		_bol(Vector3(4.4, -0.6, 0), Vector3(3.2, 0.8, 4.4), MARINE_D, "klep")
		_wijs("brief", Vector3(5.6, 1.7, 0))
	elif pak == "stationschef":
		_T = t * _stelsel(Vector3(-0.2, 5.4, 0), -0.04)
		_bus(Vector3.ZERO, 1.0, 4.6, 4.5, GOUD, "pet", 0.3)
		_bus(Vector3(0, 3.0, 0), 2.3, 4.3, 4.7, ROOD, "pet", 0.8)
		_bol(Vector3(3.9, -0.7, 0), Vector3(3.1, 0.8, 4.1), MARINE_D, "klep")
		_wijs("knoop", Vector3(4.6, 2.8, 0))

func _kleed() -> void:
	match pak:
		"": 
			_T = _hals
			_kleur(Vector3.ZERO, Vector3(9, 1.0, 9), BAND, "lijf")
		"speler":
			_halsdoek()
			_tas(TAS, TAS_D, false)
		"postbode":
			_jas(MARINE, GOUD)
			_tas(LEER, LEER_D, true)
		"stationschef":
			_jas(MARINE_D.lerp(MARINE, 0.35), ROOD)
			_T = _hals
			_bol(Vector3(5.0, -1.8, 1.6), Vector3(1.0, 1.0, 1.0), GOUD, "fluit")

## Een knalblauwe doek met stippen: een band om de hals en een punt op zijn borst, een beetje naar ons toe.
func _halsdoek() -> void:
	_T = _hals * _stelsel(Vector3.ZERO, 0.0, 0.0 if achter else 0.5)
	_bol(Vector3(0, 0, 0), Vector3(5.0, 1.8, 5.1), DOEK, "doek")
	var punt := Vector3(5.0, -6.0, 0)
	for z: float in [-3.0, 0.0, 3.0]: _staf(Vector3(3.6 - absf(z) * 0.3, -0.6, z), punt, 1.6, 0.9, DOEK, "doek", 1.6)
	if achter:
		for z: float in [-1.0, 1.0]: _staf(Vector3(-4.4, 0, 0), Vector3(-6.6, -2.6, z * 2.0), 1.2, 1.0, DOEK, "knoop")
	for q in [Vector3(4.6, 0.6, 0), Vector3(3.6, 0.4, 3.2), Vector3(3.6, 0.4, -3.2), Vector3(5.2, -1.8, 2.2), Vector3(5.6, -2.2, -0.9), Vector3(5.8, -4.6, 0.6), Vector3(0.6, 0.4, 5.0), Vector3(-2.6, 0.4, 4.2)]:
		_kleur(q, Vector3.ONE * 0.65, Color.WHITE, "doek")

## Een jas: het hele lijf een kleur, met een kraag en korte mouwen.
func _jas(kl: Color, bies: Color) -> void:
	_T = _flank
	_kleur(Vector3(6.6, 0, -4.4), Vector3(12.4, 30, 30), bies, "lijf")
	_kleur(Vector3(6.6, 0, -4.4), Vector3(11.4, 30, 30), kl, "lijf")
	_T = Transform3D.IDENTITY
	for m in _mouw: _kleur(m[1], Vector3(4.4, 4.6, 4.4), kl, m[0])
	_T = _hals
	_bol(Vector3(0.2, -0.4, 0), Vector3(4.9, 1.5, 5.0), bies, "kraag")

## Een tas op zijn flank, met de riem over zijn rug.
func _tas(kl: Color, klep: Color, post: bool) -> void:
	_T = _flank
	_kleur(Vector3(0, 0, -4), Vector3(0.8, 30, 30), klep, "lijf")
	for y: float in [-3.0, -1.6, -0.2]: _staf(Vector3(-2.5, y, 1.1), Vector3(2.5, y, 1.1), 1.5, 1.5, kl, "tas", 0.6)
	_staf(Vector3(-2.6, 0.6, 1.3), Vector3(2.6, 0.6, 1.3), 1.7, 1.7, klep, "klep", 0.6)
	_staf(Vector3(-2.4, -0.7, 1.6), Vector3(2.4, -0.7, 1.6), 1.5, 1.5, klep, "klep", 0.6)
	_wijs("gesp", Vector3(0, -2.0, 3.4))
	if post:
		for y: float in [2.0, 3.6]: _staf(Vector3(-1.4, y, 0.9), Vector3(2.0, y + 0.5, 0.9), 0.8, 0.8, Color("#FFFBF4"), "post", 0.4)

## Een mandje aan zijn bek of een bundel op zijn rug.
func _vracht(lijf: Transform3D) -> void:
	if p.get("mand", 0):
		var b: Vector3 = _punt["bek"]
		_T = Transform3D(Basis.IDENTITY, b + Vector3(1.2, -6.4, 0.6))
		_bus(Vector3(0, 0, 0), 2.3, 3.2, 4.0, RIET, "mand", 0.8)
		_kleur(Vector3(0, 2.0, 0), Vector3(9, 0.9, 9), RIET_D, "mand")
		_kleur(Vector3(0, -0.6, 0), Vector3(9, 0.5, 9), RIET_D, "mand")
		_bol(Vector3(0, 2.0, 0), Vector3(3.4, 1.8, 3.4), Color("#F3A9BA"), "lapje")
		for s: float in [-1.0, 1.0]:
			_staf(Vector3(0, 1.6, s * 3.6), Vector3(-0.4, 4.8, s * 2.6), 0.6, 0.6, RIET_D, "beugel")
			_staf(Vector3(-0.4, 4.8, s * 2.6), Vector3(-0.8, 6.0, 0), 0.6, 0.6, RIET_D, "beugel")
	if p.get("last", 0):
		_T = lijf * _stelsel(Vector3(-2.6, 7.6, 0))
		_bol(Vector3.ZERO, Vector3(5.0, 4.0, 5.2), BUNDEL, "bundel")
		for s: float in [-1.0, 1.0]: _bol(Vector3(0, 4.6, s * 1.8), Vector3(1.4, 1.3, 1.8), BUNDEL, "bundel", 0.8, Vector3(s * -0.5, 0, 0))
		for q in [Vector3(3.6, 1.4, 2.6), Vector3(0.4, 2.6, 3.8), Vector3(-2.6, 1.6, 3.8), Vector3(1.0, -1.0, 5.0), Vector3(4.6, -1.0, 0.6), Vector3(3.0, 3.0, -1.4), Vector3(-3.6, 2.6, 0)]:
			_kleur(q, Vector3.ONE * 0.9, Color("#D5E8F8"), "bundel")

# ------------------------------------------------------------------------------ gezicht en knopen, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	if oog == 4: _ogen_erop(img, z, o, spiegel)
	else:
		for kant in 2:                         # elk oog in de kleur van de vacht eromheen
			var huid: Color = C["e"] if kant == 1 and "vlek" in trek else C["b"]
			var K := {"X": Ogen.OOG, "o": Color.WHITE, "h": huid, "d": huid * Color(0.88, 0.86, 0.9)}
			var donker := huid.get_luminance() < 0.45
			if donker and oog in [0, -1, 2]:       # een licht randje, anders verdwijnt het oog in de vacht
				K["r"] = huid.lerp(C["l"], 0.22)
				_erop(img, z, ["oog_ver", "oog"][kant], [[".rrrrr.", "rrrrrrr", "rrrrrrr", "rrrrrrr", "rrrrrrr", "rrrrrrr", "rrrrrrr", ".rrrrr."], [".rrrr.", "rrrrrr", "rrrrrr", "rrrrrr", "rrrrrr", "rrrrrr", "rrrrrr", ".rrrr."]][1 - kant], K, o, spiegel)
			if oog in [1, 3] and huid.get_luminance() < 0.45: K["X"] = huid.darkened(0.6)
			_erop(img, z, ["oog_ver", "oog"][kant], Ogen.GROOT[oog][1 - kant], K, o, spiegel)
	var K := {"N": NEUS_D, "n": NEUS_D.lightened(0.38), "l": NEUS_D.lerp(C["l"], 0.30), "M": MOND, "T": TONG, "p": (C["b"] as Color).lerp(Color("#F48C9C"), 0.6)}
	if int(p["mond"]) in [1, 3] and oog != 4: _erop(img, z, "wang", ["ppp", "ppp"], K, o, spiegel)
	if int(p["oog"]) == 2:                      # zielige wenkbrauwen, zoals op het portret
		K["w"] = (C["b"] as Color).lerp(NEUS_D, 0.55)
		_erop(img, z, "oog", ["...ww", "www.."], K, o, spiegel, Vector2i(0, -5))
		_erop(img, z, "oog_ver", ["ww..", "..ww"], K, o, spiegel, Vector2i(0, -5))
	if p["lig"]: _erop(img, z, "neus", [".NnnN.", "NNNNNN", ".NNNN."], K, o, spiegel); return
	_erop(img, z, "neus", [".NnnN.", "NNNNNN", ".NNNN.", "..NN.."], K, o, spiegel)
	var bek: Array = {1: ["..ll..", "MMMMMM", ".MTTM.", "..TT.."], 2: ["..ll..", ".llll.", "l....l"], 3: ["MMMMMM", "MMMMMM", "MMTTMM", ".MTTM."]}.get(int(p["mond"]), ["..ll..", "l.ll.l", ".l..l."])
	if oog == 4: bek = [".MM.", "MMMM", "MMMM", "MTTM", ".MM."]
	if "tong" in trek and p["mond"] == 0 and oog == 0: bek = ["..ll..", "l.ll.l", ".lTTl.", "..TT.."]
	_erop(img, z, "neus", bek, K, o, spiegel, Vector2i(0, 2 + (bek.size() + 1) / 2))
	if _punt.has("brief"): _erop(img, z, "brief", ["wwwwww", "wrwwrw", "wwrrww", "wwwwww"], {"w": Color("#FFFBF4"), "r": ROOD}, o, spiegel)
	if _punt.has("knoop"): _erop(img, z, "knoop", [".gg.", "g..g", "g..g", ".gg."], {"g": GOUD}, o, spiegel)
	if _punt.has("gesp"): _erop(img, z, "gesp", ["gg", "gg"], {"g": GOUD.lightened(0.35) if pak == "speler" else GOUD}, o, spiegel)
