# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De heg is er alleen in de herfst van aflevering 2; winter en lente zijn de gewone plek. De heg en alles wat erin hangt houdt zijn eigen kleur
## (modellen.gd: EIGEN), alleen het herfstblad kleurt mee met de keuze van het kind.
const Mijn := preload("res://plekken/heg/modellen.gd")
const REGELS := {
	"alle": {"laat": Mijn.EIGEN + ["gras_voor"], "grond": {"gras/wei": "", "gras/kort": ""}},
	"herfst": {"blad": 1.0, "gelijk": true},
	"winter": {"gelijk": true}, "lente": {"gelijk": true},
}
