# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld van de treinen van Rem (spel/schermen/treinen): treinen_perron.png, de achtergrond van 270 x 330 (treinen/achter.gd), treinen_tijd.png, hetzelfde perron zoals het in aflevering 6 is (treinen/achter_tijd.gd), en treinen.png + .json, alles wat
## los is (treinen/beeld.gd).   bak.sh treinen
const Teken := preload("res://kern/teken.gd")

static func bak(uit: String) -> void:
	Teken.bewaar(load("res://treinen/achter.gd").new().af(), uit + "/treinen_perron.png")
	Teken.bewaar(load("res://treinen/achter_tijd.gd").new().af(), uit + "/treinen_tijd.png")
	var at := Teken.atlas(load("res://treinen/beeld.gd").platen(), 512)
	Teken.bewaar(at[0], uit + "/treinen.png")
	load("res://kern/bak.gd")._schrijf(uit + "/treinen.json", {"platen": at[1]})
