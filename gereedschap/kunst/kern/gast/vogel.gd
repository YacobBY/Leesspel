# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vogel: Tjilp, een maatje. Hij wordt getekend met gladde vormen, in vogel_rond.gd; hier staat alleen wat gasten.gd van hem wil weten: zijn plaat
## en waar iets in zijn snavel of op zijn rug komt.

static var _laatst := ["-", null]         ## een kostuum tegelijk; alle houdingen komen achter elkaar

static func _dier(pak: String) -> Object:
	if _laatst[0] != pak: _laatst = [pak, load("res://kern/gast/vogel_rond.gd").new(pak)]
	return _laatst[1]

static func plaat(houding: String, rot := 0, pak := "", _vacht := "", _trek: Array = [], _acc := "") -> Object: return _dier(pak).plaat(houding, rot)

static func ankerpunten(houding: String) -> Dictionary: return _dier("").punten(houding)
