# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/portret.gd"
## Het portret van een nieuw dier: kern/dieren/<id>_portret.gd erft hiervan. De kleuren en de kleding komen uit kern/dieren/<id>.gd.
## Tekenen gaat met d (portret_doek.gd): d.bol, d.hoeken, d.stip, d.lijn, d.boog; midden = x 44. Voorbeelden: _hond, _vos en _kangoeroe in portret.gd.
## De stand van de oren staat in `oor`: rust perk (blij) hang (sip) scheef (denkt) plat (boos).

const Dier := preload("res://kern/dier.gd")

var kleren: Array = []

## De maten van het gezicht, zie MATEN in portret.gd: oog [afstand tot het midden, rij, halve breedte, halve hoogte], mond [rij, halve breedte],
## hoed [rij van de rand, halve breedte van de kop daar], hals [rij, halve breedte], wang [afstand, rij]. Erbij: "lip" = rij waar de neus ophoudt
## (dan loopt er een streepje van neus naar mond; weglaten = geen), "trek" = [bles, sproet, wimper, wenkbrauw, blos, tand ...].
func maten() -> Dictionary: return MATEN["hond"].merged({"lip": 67.0})

## De kop, van achteren naar voren: oren, kop, _ogen(m), snuit, neus, _mond(m).
func kop(_m: Dictionary) -> void: pass

## Wat over de hoed heen valt (hangende oren).
func voor(_m: Dictionary) -> void: pass

## De schouders.
func lijf() -> void: _lijf()

static func maak_dier(id: String, o := {}) -> Image:
	var dier = Dier.laad(id)
	var p = load("res://kern/dieren/%s_portret.gd" % id).new()
	var m: Dictionary = p.maten()
	p.kind = id
	p.C = dier.C
	p.kleren = dier.geg.get("kleding", [])
	p.trek = m.get("trek", [])
	p.d = Doek.new()
	p.gevoel = str(o.get("gevoel", "neutraal"))
	p.mond = int(o.get("mond", 0))
	p.dicht = bool(o.get("dicht", false))
	p._in_slaap()
	p.oor = STAND[p.gevoel]["oor"]
	p.open_ = ([3.0, 6.0, 8.5] if p.gevoel == "lacht" else [0.0, 3.5, 7.0])[p.mond]
	if p.slaapt: p.open_ = [0.0, 1.8, 3.4][p.mond]
	p._bouw([p.kleren], float(STAND[p.gevoel]["dy"]))
	return p.d.beeld()

func _bouw(stukken: Array, zak: float) -> void:
	var m := maten()
	lijf()
	Kleren.teken(d, self, m, stukken, "lijf")
	d.dy = roundf(zak * 0.35)
	Kleren.teken(d, self, m, stukken, "hals")
	d.dy = zak
	Kleren.teken(d, self, m, stukken, "achter")
	kop(m)
	Kleren.teken(d, self, m, stukken, "hoed")
	voor(m)
	Kleren.teken(d, self, m, stukken, "voor")
	if gevoel == "denkt": _poot()

## Nadenken: een poot tegen de kin. C.t = de kleur van de tenen, anders C.l. Een vleugel of slurf: maak deze functie zelf.
func _poot() -> void:
	var kleur: Color = C.get("t", C["l"])
	d.dy = 0.0
	d.hoeken([[53, 90], [66, 88], [70, 97], [55, 97]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.bol(57, 86, 7.5, 6.0, kleur, {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(55 + i * 4, 82, 55 + i * 4, 84, kleur.darkened(0.28))

func _mond_zelf(m: Dictionary, laag: float) -> void:
	if m.has("lip") and gevoel != "schrik":
		var k := _mondkleur()
		for x in [43.2, 44.2]: d.lijn(x, m["lip"], x, m["mond"][0] + laag, k)
	super(m, laag)
