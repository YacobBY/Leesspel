# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld van de woordstenen, de speelvorm van aflevering 6 (spel/schermen/stenen). Een vel: spel/beeld/stenen.png + .json. Dit onderdeel en de map
## kunst/stenen/ zijn van de bouwer van de speelvorm. Wat op een plek ligt (spoorstenen, putstenen, lade_plank) is van de plekken.
const Teken := preload("res://kern/teken.gd")

static func bak(uit: String) -> void:
	var at := Teken.atlas(load("res://stenen/spullen.gd").platen(), 512)
	Teken.bewaar(at[0], uit + "/stenen.png")
	load("res://kern/bak.gd")._schrijf(uit + "/stenen.json", {"platen": at[1]})
