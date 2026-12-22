# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De poes. Ze wordt getekend met gladde vormen, in poes_rond.gd; hier staat alleen wat gasten.gd van haar wil weten: haar kleuren, haar plaat
## en waar iets in haar bek of op haar rug komt.
const PAL := {"b": Color("#C9CCDC"), "d": Color("#A0A6C0"), "e": Color("#F4C8D5"), "l": Color("#EDEFF6")}
const SJAAL := {}

static var _laatst := ["", null]          ## een poes met haar kostuum; alle houdingen komen achter elkaar

static func _dier(pak: String, vacht: String, trek: Array) -> Object:
	var sl := "%s/%s/%s" % [pak, vacht, ",".join(trek)]
	if _laatst[0] != sl:
		var d = load("res://kern/gast/poes_rond.gd").new()
		d.C = load("res://kern/gasten.gd").palet("poes", vacht)
		d.pak = pak
		d.trek = trek
		_laatst = [sl, d]
	return _laatst[1]

static func plaat(houding: String, rot := 0, pak := "", vacht := "", trek: Array = [], _acc := "") -> Object: return _dier(pak, vacht, trek).plaat(houding, rot)

static func ankerpunten(houding: String) -> Dictionary: return _dier("", "", []).ankerpunten(houding)
