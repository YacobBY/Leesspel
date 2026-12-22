# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld van het kikkerkoor, de speelvorm van aflevering 5 (spel/schermen/koor): spel/beeld/koor.png + .json. De kikkers zelf staan in de atlas
## `kikkers` (onderdelen/kikkers.gd). Wat er in zit staat boven in koor/beeld.gd.   bak.sh koor
const Teken := preload("res://kern/teken.gd")

static func bak(uit: String) -> void:
	var at := Teken.atlas(load("res://koor/beeld.gd").platen(), 512)
	Teken.bewaar(at[0], uit + "/koor.png")
	load("res://kern/bak.gd")._schrijf(uit + "/koor.json", {"platen": at[1]})
