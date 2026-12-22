# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het konijn. Het wordt getekend met gladde vormen, in konijn_rond.gd; hier staat alleen wat gasten.gd van hem wil weten: zijn kleuren, zijn
## plaat, en waar iets in zijn bek of op zijn rug komt.
const PAL := {"b": Color("#F5E7EC"), "d": Color("#DCC6D3"), "e": Color("#F5B0C2"), "l": Color("#FFFBF6")}
const SJAAL := {}

static var _laatst := ["", null]          ## een konijn met zijn kostuum; alle houdingen komen achter elkaar

static func _dier(pak: String, vacht: String, trek: Array) -> Object:
	var sl := "%s/%s/%s" % [pak, vacht, ",".join(trek)]
	if _laatst[0] != sl:
		var d = load("res://kern/gast/konijn_rond.gd").new()
		d.C = load("res://kern/gasten.gd").palet("konijn", vacht)
		d.trek = trek
		d.kleed(pak)
		_laatst = [sl, d]
	return _laatst[1]

static func plaat(houding: String, rot := 0, pak := "", vacht := "", trek: Array = [], _acc := "") -> Object: return _dier(pak, vacht, trek).plaat(houding, rot)

static func ankerpunten(houding: String) -> Dictionary: return _dier("", "", []).ankerpunten(houding)
