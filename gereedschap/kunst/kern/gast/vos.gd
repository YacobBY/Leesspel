# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vos. Hij wordt getekend met gladde vormen, in vos_glad.gd; hier staat alleen wat gasten.gd van hem wil weten: zijn kleuren, zijn plaat
## en waar iets in zijn bek of op zijn rug komt.
const PAL := {"b": Color("#EC8752"), "d": Color("#CF6D3E"), "e": Color("#7E4D3C"), "l": Color("#FFF4E8")}
const SJAAL := {}

static var _laatst := ["", null]          ## een dier met zijn kostuum; alle houdingen komen achter elkaar

static func _dier(pak: String, vacht: String, trek: Array) -> Object:
	var sl := "%s/%s/%s" % [pak, vacht, ",".join(trek)]
	if _laatst[0] != sl:
		var d = load("res://kern/gast/vos_glad.gd").new()
		d.C = load("res://kern/gasten.gd").palet("vos", vacht)
		d.pak = pak
		d.trek = trek
		_laatst = [sl, d]
	return _laatst[1]

static func plaat(houding: String, rot := 0, pak := "", vacht := "", trek: Array = [], _acc := "") -> Object: return _dier(pak, vacht, trek).plaat(houding, rot)

static func ankerpunten(houding: String) -> Dictionary: return _dier("", "", []).ankerpunten(houding)
