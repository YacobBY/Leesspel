# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De hond. Hij wordt getekend met gladde vormen, in hond_rond.gd; hier staat alleen wat gasten.gd van hem wil weten: zijn kleuren, zijn plaat
## en waar iets in zijn bek of op zijn rug komt.
const D := preload("res://kern/gast/_deel.gd")

const PAL := {"b": Color("#EEC194"), "d": Color("#D3996A"), "e": Color("#B4744A"), "l": Color("#FCE8D3")}
const SJAAL := {}

static func _dier(pak: String, vacht: String, trek: Array) -> Object:
	return load("res://kern/gast/hond_rond.gd").van(pak, load("res://kern/gasten.gd").palet("hond", vacht), trek)

static func plaat(houding: String, rot := 0, pak := "", vacht := "", trek: Array = [], _acc := "") -> Object: return _dier(pak, vacht, trek).plaat(houding, rot)

static func ankerpunten(houding: String) -> Dictionary: return _dier("", "", []).ankerpunten(houding)

# Hieronder de maten van zijn lijf op het raster van voxels: kern/dier.gd en gasten.gd nemen die van de hond voor een dier dat er zelf geen geeft.

static func ankers(p: Dictionary) -> Dictionary:
	var hx := D.hx(p)
	var hy := D.hy(p)
	var h: Array = p.get("hals", [16, 12])
	return {"kop": [22 + hx, 22 + hy, 4.4, 5.6],
		"hals": [h[0], h[1], 20 + hx, 15 + hy, 2.8, 3.6, 0.45, 1.1], "romp": p.get("romp", [])}

static func kop_vrij(p: Dictionary) -> int: return 20 + D.hy(p)

static func ogen_van(p: Dictionary) -> Array: return [25 + D.hx(p), 18 + D.hy(p), 2, 2, 4, 11]

static func bek(p: Dictionary) -> Vector3i: return Vector3i(29 + D.hx(p), 14 + D.hy(p), 7)
