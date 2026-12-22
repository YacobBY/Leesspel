# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Een maatje met gladde vormen (muis_rond.gd en vogel_rond.gd). Anders dan bij de grote ronde dieren staat hij van achteren gezien iets
## anders (`achter`): zijn kop draait dan van ons af, zodat je ook daar zijn hele achterhoofd en beide oren ziet.
var achter := false                ## we kijken tegen zijn rug
var doet := {}                     ## de stand van deze houding, uit _begin()
var pak := ""                      ## het kostuum; vast voor dit exemplaar
var _kassen := {}

func _init(pak_ := "") -> void:
	pak = pak_
	geg = gegevens()
	C = geg["kleuren"]

## De stand van een houding (STIL en DOE in het bestand van het dier).
func _begin(_naam: String) -> Dictionary: return {}

func _bouw(naam: String) -> Dictionary:
	if _kas[0] != naam: doet = _begin(naam)
	return super(naam)

func plaat(naam: String, rot: int) -> Art.Plaat:
	achter = rot in [1, 2]
	var sl := [naam, achter]
	_kas = _kassen.get(sl, ["", {}])
	if _kas[0] == naam: _punt = _kas[1]["punt"]
	p = houding(naam)
	var pl := super(naam, rot)
	_kas[1]["punt"] = _punt
	if _kassen.size() > 3: _kassen.clear()
	_kassen[sl] = _kas
	return pl

## {bek: [[x, y] per richting], rug: ...}, zie ankerpunten() in gasten.gd.
func punten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		var q := ankerpunten(naam)
		for k in uit: uit[k].append(q[k][rot])
	_kas = ["", {}]
	return uit

## Een sliert door een paar punten, met een dikker puntje aan het eind.
func _slang(l: Array, dik := 0.5, punt := 0.95, groep := "staart") -> void:
	_T = Transform3D.IDENTITY
	var n := l.size() - 1
	var vorig: Vector3 = l[0]
	for i in 12:
		var t := (i + 1) / 12.0 * n
		var a := mini(int(t), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], t - a)
		_staf(vorig, w, dik, dik, C["e"], groep, 0.2)
		vorig = w
	_bol(vorig, Vector3.ONE * punt, C["e"], groep, 0.3)

## Een pak met stippen en een strik, op de rug.
func _bundel(m: Vector3, kl := PAK, stip := PAK_L) -> void:
	_bol(m, Vector3(3.6, 3.6, 3.9), kl, "last")
	for q: Vector3 in [Vector3(-2.6, 1.6, 1.6), Vector3(-2.8, -0.8, -1.4), Vector3(0.4, 2.6, 2.4), Vector3(0.2, -0.4, 3.6), Vector3(-2.2, -1.6, 2.6), Vector3(-1.6, 3.0, -1.4)]: _kleur(m + q, Vector3(0.8, 0.8, 0.8), stip, "last")
	for kant: float in [-1.0, 1.0]: _blad(m + Vector3(0, 4.2, kant * 1.5), Vector3(0, 0.6, kant), Vector3(1, 0, 0), Vector3(1.7, 1.0, 0.6), kl, "last", 0.4)

## Een mandje met een witte doek met stippen.
func _mandje(m: Vector3) -> void:
	_bus(m + Vector3(0, -0.6, 0), 1.7, 2.1, 2.7, RIET, "mand", 0.5)
	_kleur(m + Vector3(0, 0.7, 0), Vector3(9, 0.55, 9), RIET_D, "mand")
	_bol(m + Vector3(0, 1.2, 0), Vector3(2.2, 1.2, 2.2), Color("#FFF6E4"), "doek")
	for q: Vector3 in [Vector3(1.4, 1.9, 0.6), Vector3(0.2, 2.2, 1.6), Vector3(0.6, 2.2, -1.0)]: _kleur(m + q, Vector3(0.6, 0.6, 0.6), Color("#E8877C"), "doek")

const RIET := Color("#D9AE72")
const RIET_D := Color("#B98A54")
const PAK := Color("#8DBCE4")
const PAK_L := Color("#C9E1F6")
