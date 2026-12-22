# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het strand in aflevering 5: er waait post aan, en soms zit er een zanger in de poel van de krab.
const M := preload("res://erbij5/_modellen.gd")
const WEG := []
static func tabel() -> Dictionary: return M.tabel()

static func bouw(e) -> void:
	var q: Vector2 = e.v(318, 272)
	e.van("kikkers", "hik", ["hik/kop#0"], q.x, q.y, {"y": 0, "d": 8, "vlak": [300, 246, 36, 34], "als": ["en", ["lot", "water_hik", "strand"], ["niet", "hik_mee"]]})
	q = e.v(254, 284)
	e.ding("brievenhoop", M.hoop(), q.x, q.y, {"schaduw": false, "als": ["niet", "dag_klaar"]})
	e.los_op(q.x, q.y, 0, [["brievenpap", "brievenpap"]])

static func gegevens() -> Dictionary:
	return {"niet_samen": ["hik"], "toestanden": M.hooptoestand(), "grapjes": [M.hoopgrap()]}

const STANDEN := [
	{"naam": "Soes ligt, Hik zit in de poel", "met": ["brievenhoop", "hik"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["poes@dommel", "gast", "slaaptA"]]},
	{"naam": "avond, regen", "avond": true, "nat": true, "met": ["brievenhoop"], "beeld": {"brievenhoop": "brievenpap"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["poes@dommel", "gast"]]}]
