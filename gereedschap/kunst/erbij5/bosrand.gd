# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De rand van het bos in aflevering 5: post langs het pad, en een streep wol als Flap met de draad langs is gerend.
const M := preload("res://erbij5/_modellen.gd")
const WEG := []
static func tabel() -> Dictionary: return M.tabel()

static func bouw(e) -> void:
	var q: Vector2 = e.v(97, 254)
	e.ding("brievenhoop", M.hoop(), q.x, q.y, {"schaduw": false, "als": ["niet", "dag_klaar"]})
	e.los_op(q.x, q.y, 0, [["brievenpap", "brievenpap"]])
	M.plas(e, 152, 262)
	var img: Image = e.vel()
	M.wol(img, [[168, 158], [172, 178], [164, 200], [172, 224], [170, 256], [182, 290], [192, 320], [186, 362]], 2.6, 3)
	e.teken("woldraad", [["woldraad_bosrand", img]], {"als": ["en", "muts_af", ["lot", "muts", "draad"]]})

static func gegevens() -> Dictionary: return {"niet_samen": ["plas"], "toestanden": M.hooptoestand(), "grapjes": [M.hoopgrap(), M.plasgrap()]}

const STANDEN := [
	{"naam": "Kluit vindt een kaart", "met": ["brievenhoop"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["konijn@schatzoeker", "gast"]]},
	{"naam": "de draad van de muts", "kleur": "goud", "met": ["brievenhoop", "woldraad"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["konijn@schatzoeker", "gast"]]},
	{"naam": "avond, regen", "avond": true, "nat": true, "met": ["brievenhoop", "plas"], "beeld": {"brievenhoop": "brievenpap"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["konijn@schatzoeker", "gast"]]}]
