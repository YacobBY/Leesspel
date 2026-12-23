# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De markt met de lange tafel speelt alleen in de herfst van aflevering 2; de plaat is al herfst. Winter en lente zijn er niet.
const REGELS := {
	"alle": {"grond": {"eigen/keien": "zand", "eigen/stoep": "steen", "eigen/blad": "", "eigen/plas": "", "eigen/nat": ""}, "bomen": ["paalvorm"]},
	"herfst": {"blad": 0.7, "gelijk": true},
	"winter": {"gelijk": true},
	"lente": {"gelijk": true},
}
