# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/hond_rond.gd"
## Flap die meerent, van opzij. `nu` = de houding van de race.
const Draai := preload("res://race/draai.gd")
var nu := ""
## Rennen: wijd, vallen, onder zijn buik, afzetten. Per tel [achterpoten, voorpoten] vooruit, en hoe hoog hij is.
const REN := [[-6.0, 6.0, 2.2, 0.10], [-1.0, 2.0, 0.6, 0.12], [5.0, -5.0, 1.8, -0.06], [0.5, 1.0, 0.4, -0.10]]

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	if nu.begins_with("ren"): q = q.merged({"hop": REN[int(nu.right(1))][2], "oor": ["vooruit", "perk", "perk", "vooruit"][int(nu.right(1))], "mond": 1}, true)
	return q

func model() -> void:
	super()
	Draai.om(self, -0.42)

func _poot(heup: Vector3, voet: Vector3, i: int, voor: bool) -> void:
	if nu.begins_with("ren"):
		var r: Array = REN[int(nu.right(1))]
		voet.x = heup.x + float(r[1 if voor else 0]) + (0.9 if i % 2 else -0.9)
		voet.y = 1.2 + r[2] * 0.6 if absf(voet.x - heup.x) > 3.0 else 0.2
	super(heup, voet, i, voor)
