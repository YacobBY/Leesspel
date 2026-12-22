# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het dal van de titel in herfst, winter en lente. Bakken: ../bak.sh jaar titel
const Model := preload("res://kern/jaarmodel.gd")
const REGELS := {
	"alle": {"bomen": ["mini_boom"], "grond": {"eigen/tulpen": "velden", "eigen/koren": "velden", "eigen/lavendel": "velden"}, "extra": 0.5},
	"herfst": {"blad": 0.35},
	"winter": {"kaal": ["mini_boot", "mini_schaap", "mini_eend", "mini_rook", "mini_wolk", "mini_wieken"], "wak": [[61, 79, 3.4], [69, 78, 3.4]], "dak": {"mini_huis": 0.22,
		"mini_kerk": 0.3, "mini_kraam": 0.4}},
}
static func erbij(plek, jaar: String) -> void:
	if plek.get_script().resource_path.ends_with("heuvel.gd"): _heuvel(plek, jaar)
	elif jaar == "winter":
		for q in [[158, 78, 13], [230, 112, 14], [156, 124, 15]]:
			var g: Array = plek.gp(q[0], q[1])
			Model.rook(plek, g[0] - 2, g[1], q[2], 22, int(q[0]) % 7)

## Op de heuvel vooraan (rij 460 van het scherm is hier 0) ligt het blad in hoopjes langs de rand en het pad; in de lente staan er bossen tulpen.
static func _heuvel(plek, jaar: String) -> void:
	if jaar == "herfst":
		for q in [[26, 74, 0.8], [226, 66, 1.0], [40, 214, 0.9], [240, 176, 0.7]]: Model.neer(plek, "bladerhoop", q[0], q[1], {"maat": q[2], "zaad": int(q[0])})
		Model.neer(plek, "paddengroep", 250, 88, {"maat": 0.8})
		Model.neer(plek, "pompoenhoop", 24, 236, {"maat": 0.9})
		for q in [[60, 70], [190, 60], [70, 190], [215, 190]]: Model.bed(plek, ["blad_groot", "blad_goud", "blad_rood", "blad_oranje"], q[0], q[1], 15, 12, 16, 700 + q[0])
	elif jaar == "lente":
		for q in [[30, 80], [150, 64], [232, 84], [36, 190], [226, 170], [200, 250]]: Model.bed(plek, ["tulp_rood", "tulp_geel", "tulp_roze", "narcis"], q[0], q[1], 13, 11, 18, 700 + q[0])
		for q in [[16, 84, "tulpen"], [248, 76, "narcissen"], [22, 222, "narcissen"], [246, 200, "tulpen"]]: Model.neer(plek, q[2], q[0], q[1], {"zaad": int(q[0]), "n": 12})
