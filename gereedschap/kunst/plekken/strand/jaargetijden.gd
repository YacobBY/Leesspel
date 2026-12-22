# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het strand. De parasol met de zonnebader blijft staan, ook in de sneeuw: dat is de grap, hij wacht gewoon op mooi weer.
const Palet := preload("res://kern/palet.gd")
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"herfst": {"extra": 0.0, "blad": 0.5},
	"winter": {"kaal": ["krab", "poel_glans", "glinster"], "dak": {"zonnebader": 0.6}, "spaar": [Palet.ZEE[0], Palet.ZEE[1], Palet.ZEE[2], Palet.ZEE[3]], "bedekt": {"zand": 0.60}},
	"lente": {"bloei": {"struik": "roze"}},
}
static func erbij(plek, jaar: String) -> void:
	if jaar == "lente":
		plek.zet("bloesemboom", 84, -14, {"p": {"maat": 0.95, "zaad": 3}, "los": false, "blok": false})
		plek.zet("bloesemboom", 108, -10, {"p": {"maat": 0.8, "zaad": 5, "kleur": "wit"}, "los": false, "blok": false})
		plek.zet("bloemkrans", plek.TOREN.x, plek.TOREN.y, {"p": {"straal": 14.0, "van": 0.0, "tot": 58.0}, "los": false, "blok": false, "d": 2})
		plek.zet("bloemkrans", plek.TOREN.x, plek.TOREN.y, {"p": {"straal": 14.0, "van": 122.0, "tot": 150.0}, "los": false, "blok": false, "d": 2})
		Model.bed(plek, ["tulp_roze", "narcis", "krokus"], 384, 84, 12, 10, 16, 620)
		plek.zet("narcissen", 122, 24, {"p": {"zaad": 3}, "los": false, "blok": false})
		plek.zet("tulpen", 146, 44, {"p": {"zaad": 5}, "los": false, "blok": false})
	if jaar == "herfst": Model.ganzen(plek, 130, 26)
