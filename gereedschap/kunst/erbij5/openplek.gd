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
	e.teken("woldraad", [["woldraad_openplek", img]], {"als": "flap_rent"})
	var f: Vector2 = e.v(FLAP[0], FLAP[1])
	e.teken("wolpak", [["wolpak", _wolpak(e, 8)], ["wolpak#1", _wolpak(e, 4)], ["wolpak#2", _wolpak(e, 0)]], {"x": f.x, "z": f.y, "d": 9, "ver": false, "vlak": [140, 240, 54, 36], "als": ["en", "flap_rent", ["niet", "muts_af"]]})

## Flap rende om de stam tot hij niet verder kon: zoveel lussen wol om zijn buik (0: ze liggen in het gras).
const FLAP := [167, 272]
static func _wolpak(e, lussen: int) -> Image:
	var img: Image = e.vel()
	var x: float = FLAP[0]
	var y: float = FLAP[1]
	if lussen == 0:
		M.wol(img, [[x - 30, y + 3], [x - 14, y + 8], [x + 6, y + 4], [x + 24, y + 9], [x + 16, y + 13], [x - 6, y + 11], [x - 26, y + 9]], 1.0, 2)
		return img
	M.wol(img, [[x - 20, y - 10], [x - 34, y + 2], [x - 52, y + 6], [x - 70, y - 4]], 1.6, 2)      # de draad loopt weg, naar de stam
	for k in lussen:
		var h: float = y - 17.0 + k * 2.3 if lussen > 5 else y - 14.0 + k * 3.0
		var b: float = 22.0 + sin(k * 1.9) * 1.6 + (4.0 if lussen < 6 else 0.0)
		var scheef: float = [2.0, -2.5, 0.5, 3.0, -1.0, -3.0, 1.5, -0.5][k % 8]
		M.wol(img, [[x - b, h - 4 + scheef], [x - b * 0.62, h + 1 + scheef * 0.6], [x, h + 3.4], [x + b * 0.62, h + 1 - scheef * 0.6], [x + b, h - 4 - scheef]], 0.35, 2)
	return img

static func gegevens() -> Dictionary: return {"niet_samen": ["plas", "wolpak"], "toestanden": M.hooptoestand(), "grapjes": [M.hoopgrap(), M.plasgrap(), {"id": "wolpak", "ding": "wolpak", "geluid": "piep", "zin": "Hier! Hier ben ik! In de wol!", "doet": [{"schud": 2}, {"hop": 2}, {"schud": 2}]}]}

const STANDEN := [
	{"naam": "op weg naar het moeras", "met": ["brievenhoop"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "de draad van de muts", "kleur": "rood", "met": ["brievenhoop", "woldraad"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "Flap zit vast", "met": ["brievenhoop", "woldraad", "wolpak"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast"]]},
	{"naam": "Flap, losser", "met": ["brievenhoop", "woldraad", "wolpak"], "beeld": {"wolpak": "wolpak#1"}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast"]]},
	{"naam": "avond, regen", "avond": true, "nat": true, "met": ["brievenhoop", "plas"], "beeld": {"brievenhoop": "brievenpap"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]}]
