# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De muis: Komma, het maatje van de speler. Hij wordt getekend met gladde vormen, in muis_rond.gd; hier staat alleen wat gasten.gd van hem wil weten: zijn kleuren, zijn plaat
## en waar iets in zijn pootjes of op zijn rug komt.
const PAL := {"b": Color("#C4B7C4"), "d": Color("#A294A6"), "e": Color("#F6B9C4"), "l": Color("#FFF5EC")}
const SJAAL := {}

static var _laatst := ["-", null]         ## een kostuum tegelijk; alle houdingen komen achter elkaar

static func _dier(pak: String) -> Object:
	if _laatst[0] != pak: _laatst = [pak, load("res://kern/gast/muis_rond.gd").new(pak)]
	return _laatst[1]

static func plaat(houding: String, rot := 0, pak := "", _vacht := "", _trek: Array = [], _acc := "") -> Object: return _dier(pak).plaat(houding, rot)

static func ankerpunten(houding: String) -> Dictionary: return _dier("").punten(houding)
