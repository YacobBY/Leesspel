# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De open plek in aflevering 5: het pad naar het moeras is open. Post in het gras, en een streep wol van het moeras naar het dorp.
const M := preload("res://erbij5/_modellen.gd")
const WEG := []
static func tabel() -> Dictionary: return M.tabel()

static func bouw(e) -> void:
	var q: Vector2 = e.v(126, 236)
	e.ding("brievenhoop", M.hoop(), q.x, q.y, {"schaduw": false, "als": ["niet", "dag_klaar"]})
	e.los_op(q.x, q.y, 0, [["brievenpap", "brievenpap"]])
	M.plas(e, 158, 302)
	var img: Image = e.vel()
	M.wol(img, [[200, 112], [196, 132], [188, 150], [194, 176], [200, 206], [190, 234], [166, 256], [152, 286], [144, 320], [140, 362]], 2.6, 3)
	e.teken("woldraad", [["woldraad_openplek", img]], {"als": ["en", "muts_af", ["lot", "muts", "draad"]]})

static func gegevens() -> Dictionary: return {"niet_samen": ["plas"], "toestanden": M.hooptoestand(), "grapjes": [M.hoopgrap(), M.plasgrap()]}

const STANDEN := [
	{"naam": "op weg naar het moeras", "met": ["brievenhoop"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "de draad van de muts", "kleur": "rood", "met": ["brievenhoop", "woldraad"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "avond, regen", "avond": true, "nat": true, "met": ["brievenhoop", "plas"], "beeld": {"brievenhoop": "brievenpap"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]}]
