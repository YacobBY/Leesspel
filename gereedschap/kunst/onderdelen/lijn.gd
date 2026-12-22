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
	var p = load("res://lijn/%s.gd" % naam).new()
	p.id = plek
	p.map = "res://plekken/" + plek
	p.bouw()
	var img: Image = p.maak_af()
	Jaar.zet("", "")
	return img

static func bak(uit: String) -> void:
	Teken.bewaar(achter("perron", "station"), uit + "/lijn.perron.png")
	Teken.bewaar(achter("boomhut", "boomhut"), uit + "/lijn.boomhut.png")
	var at := Teken.atlas(load("res://lijn/spullen.gd").platen(), 1024)
	Teken.bewaar(at[0], uit + "/lijn.png")
	load("res://kern/bak.gd")._schrijf(uit + "/lijn.json", {"platen": at[1]})
