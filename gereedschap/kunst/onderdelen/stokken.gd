# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld van de stokken van Flap (spel/schermen/stokken): stokken_lucht (270 x 341), stokken_ver (480 x 120), stokken_berg (de berg van 30 deuren breed, en
## daarnaast de twee uiteinden met de beek, 230 hoog) en stokken.png + .json (alles wat los is). Een deel: STOKKEN=lagen of STOKKEN=los  ./bak.sh stokken
const Teken := preload("res://kern/teken.gd")

static func bak(uit: String) -> void:
	var wat := OS.get_environment("STOKKEN")
	if wat in ["", "lagen"]:
		var l = load("res://stokken/lagen.gd")
		Teken.bewaar(l.lucht(), uit + "/stokken_lucht.png")
		Teken.bewaar(l.ver(), uit + "/stokken_ver.png")
		Teken.bewaar(l.berg(), uit + "/stokken_berg.png")
	if wat in ["", "los"]:
		var at := Teken.atlas(load("res://stokken/spullen.gd").platen(), 400)
		Teken.bewaar(at[0], uit + "/stokken.png")
		load("res://kern/bak.gd")._schrijf(uit + "/stokken.json", {"platen": at[1]})
