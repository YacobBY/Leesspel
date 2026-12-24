# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Twee standen. De gewone plaat is de lange nacht (en het ogenblik waarop de zon er net is): het is winter, dus plek.gd zet zelf de winter aan.
## "winter" is de dag erna: de bedden leeg en recht, de dekens aan de lijn, de luiken open. Wat er dan anders is vragen plek.gd en modellen.gd aan `na`.
## Herfst en lente bestaan hier niet.
const REGELS := {
	"herfst": {"gelijk": true}, "lente": {"gelijk": true},
	"winter": {"grond": {"eigen/keien": "", "eigen/stoep": ""}, "strooi": {},
		"dun": {"gevel": 0.5}, "dak": {"gevel": 0.25, "put": 0.45},
		"kaal": ["haan", "vliegers", "bed", "kussens", "ebbe", "sneeuwplek", "niets", "zetel", "karbed", "karvoor", "boot", "boord", "botbord", "mand", "mandvoor", "klok", "tentje", "sla", "waspaal", "was_kleed", "was_broek", "was_deken",
			"bank", "mus", "plas", "stoeltje", "hoopje", "brilbord", "zaalbord", "dier_lijf", "dier_kop", "dier_hoed", "dier_buik", "lantaarn", "lamppaal", "sporen", "kopje", "raamlicht", "deken_grond", "sterren"]},
}
