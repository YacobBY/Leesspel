# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## AFGESPROKEN: dit onderdeel en de map kunst/lijn/ maakt de bouwer van de SPEELVORM, helemaal (ook Rem, Tjilp, de loc en de boom). Niet overschrijven;
## Rem komt uit kern/dieren/das.gd, met een sleutel "arm" in de houding.
## Het beeld van de praatlijn, de speelvorm van aflevering 2 (spel/schermen/praatlijn). Drie bestanden in spel/beeld/:
##   lijn.perron.png, lijn.boomhut.png   de twee achtergronden, 405 x 452: het midden van 270 breed is wat een telefoon ziet. Met een punt: alles van
##                                       `beeld/lijn.*` gaat in het pakket van aflevering 2 (spel/pakketten.json) en niet in het eerste
##   lijn.png + .json                    alles wat los is (kunst/lijn/spullen.gd, kunst/lijn/rem.gd)
const Jaar := preload("res://kern/jaargetijde.gd")
const Teken := preload("res://kern/teken.gd")

static func achter(naam: String, plek: String) -> Image:
	Jaar.zet("herfst", "res://plekken/" + plek)
	var p = load("res://plekken/boomhut_lijn/praatlijn.gd" if naam == "boomhut" else "res://lijn/%s.gd" % naam).new()
	p.id = plek
	p.map = "res://plekken/" + plek
	p.bouw()
	var img: Image = p.maak_af()
	Jaar.zet("", "")
	return img

static func bak(uit: String) -> void:
	var eerst := _alles()
	for n: String in eerst: if n != "json": Teken.bewaar(eerst[n], uit + "/lijn%s.png" % n)
	load("res://kern/bak.gd")._schrijf(uit + "/lijn.json", {"platen": eerst["json"]})
	# waar zit blad? nog een keer, met een andere kleur blad (zoals erbij/bak.gd): lijn.blad.png, lijn.perron.blad.png en lijn.boomhut.blad.png
	var Bak = load("res://erbij/bak.gd")
	Bak._andere_kleur(true)
	load("res://kern/plekbouw.gd").sluit()
	var tweede := _alles()
	Bak._andere_kleur(false)
	for n: String in eerst:
		if n == "json": continue
		var m: Image = Bak._verschil(eerst[n], tweede[n])
		if n == "": for b: String in eerst["json"]:           # wat er valt en waait is helemaal blad
			if b.begins_with("blaadje/"): _dek(m, eerst[n], eerst["json"][b])
		Teken.bewaar(m, uit + "/lijn%s.blad.png" % n)

static func _dek(m: Image, bron: Image, q: Dictionary) -> void:
	for y in range(int(q["y"]), int(q["y"] + q["h"])): for x in range(int(q["x"]), int(q["x"] + q["b"])): if bron.get_pixel(x, y).a > 0.5: m.set_pixel(x, y, Color.WHITE)

static func _alles() -> Dictionary:
	var uit := {".perron": achter("perron", "station"), ".boomhut": achter("boomhut", "boomhut")}
	var at := Teken.atlas(load("res://lijn/spullen.gd").platen(), 1024)
	uit[""] = at[0]
	uit["json"] = at[1]
	return uit
