# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld van "De letter is weg" (spel/schermen/letterbord): spel/beeld/letterbord.png + .json. Wat er in zit staat boven in letterbord/dingen.gd.   bak.sh letterbord
const Teken := preload("res://kern/teken.gd")

static func bak(uit: String) -> void:
	var at := Teken.atlas(load("res://letterbord/dingen.gd").platen(), 512)
	Teken.bewaar(at[0], uit + "/letterbord.png")
	load("res://kern/bak.gd")._schrijf(uit + "/letterbord.json", {"platen": at[1]})
