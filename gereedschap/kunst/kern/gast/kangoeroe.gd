# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kangoeroe (Bol). Hij wordt getekend met gladde vormen, in kangoeroe_rond.gd; hier staat alleen wat gasten.gd van hem wil weten: zijn plaat en
## waar iets in zijn voorpootjes of op zijn rug komt. Zijn kleuren staan bij PAL in gasten.gd (en `kangoeroe_grijs` in personeel.gd).
static var _laatst := ["-", null]         ## een kostuum tegelijk; alle houdingen komen achter elkaar

static func _dier(pak: String, vacht: String, trek: Array) -> Object:
	var sl := "%s/%s/%s" % [pak, vacht, trek]
	if _laatst[0] != sl: _laatst = [sl, load("res://kern/gast/kangoeroe_rond.gd").new(pak, vacht, trek)]
	return _laatst[1]

static func plaat(houding: String, rot := 0, pak := "", vacht := "", trek: Array = [], _acc := "") -> Object: return _dier(pak, vacht, trek).plaat(houding, rot)

static func ankerpunten(houding: String) -> Dictionary: return _dier("", "", []).punten(houding)
