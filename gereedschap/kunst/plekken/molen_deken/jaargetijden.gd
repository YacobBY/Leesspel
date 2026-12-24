# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De molen onder de deken is er alleen in de winter van aflevering 4. Twee standen, met het licht: 's nachts (avond.png) is hij ingestopt, overdag
## (achter.png) is hij wakker en liggen de akkers er weer. plek.gd zet de winter zelf aan; elk jaargetijde is dus de gewone plek.
const Mijn := preload("res://plekken/molen_deken/modellen.gd")
const REGELS := {
	"alle": {"laat": Mijn.EIGEN, "grond": {"eigen/sneeuw": "", "eigen/pad": "", "eigen/afdruk": "", "eigen/akkers": "", "eigen/dal_nacht": "", "eigen/dal_dag": "", "eigen/dorp_nacht": "", "eigen/dorp_dag": ""},
		"dun": {"zakken": 0.45, "molshoop": 0.22, "hooiwagen": 0.5}},
	"herfst": {"gelijk": true}, "winter": {"gelijk": true}, "lente": {"gelijk": true},
}
