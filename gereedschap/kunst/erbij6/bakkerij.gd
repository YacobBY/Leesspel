# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bakkerij in aflevering 6: twee woordstenen voor de toonbank, en een ventje van deeg dat voordoet wat Bol zag.
const M := preload("res://erbij6/_modellen.gd")
const Penseel := preload("res://tas/penseel.gd")
static func tabel() -> Dictionary: return M.tabel().merged({"deegje": deegje})
static func bouw(e) -> void:
	M.krasje(e, "prijsbord")
	var q: Vector2 = e.p.voxel(150, 274)
	e.ding("spoorstenen", [["spoorstenen", "stenen", {"lijst": M.TWEE}]], q.x, q.y, {"d": -8, "schaduw": false, "wanneer": M.spoorstand("bakkerij")})
	e.ding("deegje", [["deegje_weg", "niets"], ["deegje#0", "deegje", {"beeld": 0}], ["deegje#1", "deegje", {"beeld": 1}], ["deegje#2", "deegje", {"beeld": 2}]], 104, 58, {"y": 24, "d": 12, "schaduw": false})
static func gegevens() -> Dictionary: return {"toestanden": M.krasstand(["prijsbord"])}
const STANDEN := [
	{"naam": "stenen voor de toonbank", "beeld": {"prijsbord": "prijsbord_kras", "deegje": "deegje#0"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]}, {"naam": "avond", "licht": "avond", "weg": ["spoorstenen"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]}]

## Een ventje van deeg met een dop als helm en een zakje van deeg op zijn rug. 0 staat, 1 loopt, 2 er valt meel uit het zakje.
static func deegje(p := {}) -> M.Art.Plaat:
	var k := int(p.get("beeld", 0))
	var d := [Color("#FFF3DC"), Color("#F7E3C0"), Color("#EACDA2"), Color("#D2AE82"), Color("#B08C66")]
	var t := Penseel.new(40, 40)
	var stap: int = [0, 3, 0][k]
	t.ov(10, 24, 6.6, 7.4, d, {"toon": 2, "bol": true})
	t.st([[7, 17.5], [13, 17.5]], 1.4, [d[4]], {"lijn": false})
	t.ov(17 - stap, 34.6, 4.0, 2.4, d, {"toon": 3})
	t.ov(25 + stap, 34.6, 4.0, 2.4, d, {"toon": 2})
	t.ov(21, 26, 8.4, 8.6, d, {"toon": 1, "bol": true})
	t.ov(29, 25.6 - stap * 0.6, 3.0, 2.4, d, {"toon": 1})
	t.ov(23, 14.6, 7.4, 6.8, d, {"toon": 1, "bol": true})
	t.ov(30, 15.8, 2.4, 2.0, d, {"toon": 2})
	t.stip([[25, 14], [26, 14], [25, 13]], M.OOG)
	t.vh([[14.6, 11.6], [16, 7], [20, 4.4], [26, 4.4], [30, 7], [31.4, 11.6]], M.Palet.BLAUW, {"toon": 2})
	t.bk(13.4, 10.6, 32.4, 12.8, M.Palet.BLAUW, {"toon": 3, "rond": 1})
	if k == 2: t.stip([[8, 32], [6, 34], [9, 35], [5, 36], [11, 36], [7, 37], [3, 37], [12, 33], [2, 36], [9, 37], [10, 34]], M.WIT[0])
	return M.Art.Plaat.new(t.klaar(), -20, -36)
