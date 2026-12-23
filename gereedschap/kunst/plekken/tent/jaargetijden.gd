# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grote tent speelt alleen in de herfst van aflevering 2; de plaat is al herfst. Winter en lente zijn er niet.
const REGELS := {
	"alle": {"grond": {"eigen/vloer": "", "eigen/zand": "", "eigen/buiten": ""}, "laat": ["*"], "kaal": ["*"]},
	"herfst": {"blad": 0.0, "gelijk": true},
	"winter": {"gelijk": true},
	"lente": {"gelijk": true},
}
