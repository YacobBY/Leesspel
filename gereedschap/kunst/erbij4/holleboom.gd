# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De holle boom in aflevering 4: Brom loopt er te slapen, met het tandwiel in zijn armen. Heeft hij zijn knuffel terug, dan gaat hij naast zijn bed liggen: op het kleedje, met zijn sloffen ernaast.
const N := preload("res://erbij4/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const LEVEND := N.LEVEND
static func tabel() -> Dictionary: return N.tabel().merged({"bedmatje": bedmatje})

static func bouw(e) -> void:
	e.ding("bedmatje", [["bedmatje", "bedmatje", {}]], 83, 53, {"ver": true, "schaduw": false})

static func gegevens() -> Dictionary:
	return {"staan": {"bij_bed": [82, 51, 0]}, "wissel": ["bij_bed", "gast2"], "samen": [["speler", "maatje", "bij_bed"]]}

const STANDEN := [
	{"naam": "hij loopt met een wiel", "lamp": ["speler", "gast"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["beer@wiel", "gast"]]},
	{"naam": "hij ligt, met Vos", "lamp": ["speler", "bij_bed"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["beer", "bij_bed", "slaaptA"]]},
	{"naam": "na het slot", "licht": "dag", "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["beer", "gast"]]}]

## Een rond gevlochten kleedje naast het bed.
static func bedmatje(_p := {}) -> Array:
	var v: Array = []
	for x in range(-12, 13):
		for z in range(-12, 13):
			var d := Vector2(x, z).length()
			if d > 12.2: continue
			var ring := int(d / 2.0)
			v.append({"x": x, "y": 0, "z": z, "k": [Palet.GEEL[2], Palet.BLAUW[3], Palet.PLEISTER[1], Palet.ROOD[2], Palet.PLEISTER[1], Palet.BLAUW[3], Palet.BLAUW[4]][mini(ring, 6)]})
	return v
