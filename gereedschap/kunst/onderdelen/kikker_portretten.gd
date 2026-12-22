# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/portretten/<boem|hik|piep>.png + .json: het kikkerkoor in alle gevoelens, <wie>/<gevoel>/<mond 0|1|2|dicht>, elk 88 x 97, net als
## onderdelen/portretten.gd. Een kikker is geen dier dat loopt (kern/figuren5.gd), daarom staan ze niet in kern/dieren.   bak.sh kikker_portretten
const Kikker := preload("res://kern/kikker_portret.gd")
const Atlas := preload("res://kern/gasten_atlas.gd")

static func bak(uit: String) -> void:
	DirAccess.make_dir_recursive_absolute(uit + "/portretten")
	for wie: String in Kikker.BOUW:
		var at := Atlas.new()
		for g: String in Kikker.GEVOEL:
			for m in ["0", "1", "2", "dicht"]:
				at.zet("%s/%s/%s" % [wie, g, m], Kikker.maak_kikker(wie, {"gevoel": g, "mond": int(m) if m != "dicht" else 0, "dicht": m == "dicht"}), -44, -96)
		at.bewaar(uit + "/portretten", wie, 88 * 7 + 8)
