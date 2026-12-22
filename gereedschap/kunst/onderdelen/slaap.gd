# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld van de slapers, de speelvorm van aflevering 4 (spel/schermen/slapers): spel/beeld/slaap.png + .json. Bron: slaap/platen.gd en slaap/harnas.gd.
## AFGESPROKEN: van de bouwer van de speelvorm; niet overschrijven. `bak.sh slaap`
##   droomwolk/0..2#0..1  droom_<wat>  belletje#0..3  belletje_pats#0..1  dracht/<stuk>[#k]  aarde#0..3  wijspoot
##   ogen/<dier>/<0|3>, en in de .json onder "ogen" waar ze horen: dichte ogen voor houdingen die er alleen met open ogen zijn (slaap/ogen.gd)
##   harnas_veegt#0..3  bezem_veegt#0..3      op het voetpunt van ruine/harnas
const Teken := preload("res://kern/teken.gd")

static func bak(uit: String) -> void:
	var p: Dictionary = load("res://slaap/platen.gd").alle()
	p.merge(load("res://slaap/harnas.gd").alle())
	var ogen := {}
	p.merge(load("res://slaap/ogen.gd").alle(ogen))
	var at := Teken.atlas(p, 384)
	Teken.bewaar(at[0], uit + "/slaap.png")
	load("res://kern/bak.gd")._schrijf(uit + "/slaap.json", {"platen": at[1], "ogen": ogen})
