# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De haven in aflevering 2: een paal van de lijn op de kade, en een sleeptouw om de boot als Roest hem vanavond meeneemt (de boot zelf houdt zijn zeil).
const M := preload("res://erbij/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const REGELS := {"alle": {"bomen": M.BOMEN}}
static func tabel() -> Dictionary: return M.tabel().merged({"sleeptouw": sleeptouw, "sleepvorm": tros})

static func bouw(e) -> void:
	var p := {"links": [-34, -4], "rechts": [40, -20], "zak": 5.0}
	e.ding("paal", [["paal_haven", "paal", p], ["paal_haven_blad", "paal", p.merged({"blad": true})]], 79, 27, {"schaduw": ["paalvorm"]})
	e.ding("sleeptouw", [["boot_touw", "sleeptouw", {}]], 53, 56, {"als": "gelezen_roest", "schaduw": ["sleepvorm"]})

static func gegevens() -> Dictionary: return {"blok_ook": ["paal"]}

const STANDEN := [
	{"naam": "Roest praat door", "kleur": "dof", "beeld": {"paal": "paal_haven_blad", "boot": "boot_bol"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"]]},
	{"naam": "hij neemt de boot mee", "kleur": "roze", "beeld": {"boot": "boot_bol"}, "met": ["sleeptouw"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["vos@schipper", "gast"]]},
	{"naam": "avond, hij is al weg", "kleur": "roze", "avond": true, "beeld": {"boot": "boot_bol"}, "met": ["sleeptouw"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]}]

## Een tros dik touw op de kade.
static func tros(_p := {}) -> Array:
	var v: Array = []
	for j in 3:
		for a in 40:
			var h := TAU * a / 40.0
			var r := 5.4 - j * 0.6
			Vorm.bx(v, roundi(cos(h) * r), j * 2, roundi(sin(h) * r), 1, 2, 1, Palet.GEEL[2] if (a + j) % 5 else Palet.GEEL[4])
	return v

## De tros, en het touw dat met een bocht naar de boeg loopt en daar met een strik vastzit.
static func sleeptouw(_p := {}) -> Art.Plaat:
	var lijst: Array = [[Art.bak(tros()), 0, 0]]
	for d in [0, 1, 2]: lijst.append([M.draad(-8, -6 + d, -62, -14 + d, 16.0, [Palet.GEEL[4], Palet.GEEL[2], Palet.GEEL[4]][d]), 0, 0])
	lijst.append([preload("res://kern/teken.gd").vel(["dd...dd", "dydddyd", "ddyyydd", "dydddyd", ".d...d."], {"d": Palet.GEEL[4], "y": Palet.GEEL[1]}, -3, -2), -62, -13])
	return M.samen(lijst)
