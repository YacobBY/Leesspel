# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Op de top ligt altijd sneeuw. De winter is dus gelijk aan de gewone plek; in de lente dooit het, in de herfst is het de eerste sneeuw.
const REGELS := {
	"alle": {"grond": {"eigen/sneeuw": "dooi", "eigen/pad": "", "eigen/ijs": "", "eigen/berg": "", "eigen/ruine": "", "eigen/wolkenzee": "", "bergen/hoog": ""}},
	"winter": {"laat": ["*"], "grond": {"eigen/sneeuw": ""}, "gelijk": true},
	"lente": {"laat": ["hut*", "sneeuwpop*", "topbord*", "muts", "was*", "raam", "sleetje", "wak", "wolmand*", "berg", "vlokken*", "sneeuwden*"], "uit": ["vlok0", "vlok1", "vlok2", "vlok3"]},
	"herfst": {"laat": ["sneeuwden*"]},
}
