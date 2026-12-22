# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const REGELS := {
	"alle": {"grond": {"eigen/poort": "kruin", "eigen/poort_ver": "kruin"}, "bomen": ["oudeboom", "holleboom"]},
	"herfst": {"blad": 1.2},
	"lente": {"extra": 2.2},
	"winter": {"laat": ["notendop", "ogen"], "dak": {"kring": 0.5}, "kaal": ["tinteling"], "dun": {"aardbei": 0.5}},
}
