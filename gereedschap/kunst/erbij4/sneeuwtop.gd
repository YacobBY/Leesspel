# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De sneeuwtop in aflevering 4 (uitstapje): Dot en Wolle breien in hun slaap aan dezelfde rode draad; er ligt al een lap tussen hen in.
const N := preload("res://erbij4/_modellen.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const M := preload("res://erbij/_modellen.gd")
const LEVEND := N.LEVEND + ["breidraad"]
static func tabel() -> Dictionary: return N.tabel().merged({"breidraad": breidraad})
static func bouw(e) -> void:
	e.ding("breidraad", [["breidraad#0", "breidraad", {"beeld": 0}], ["breidraad#1", "breidraad", {"beeld": 1}]], 101, 66, {"lus": 2, "ms": 800, "ver": true, "schaduw": false, "wanneer": ["niet", "zon_op"]})
static func gegevens() -> Dictionary: return {"staan": {"gast": [90, 74, 3], "gast2": [112, 58, 3]}, "blok": [], "wissel": ["gast2", "gast"], "samen": [["speler", "maatje", "gast", "gast2"]]}
const STANDEN := [
	{"naam": "zij breien in hun slaap", "lamp": ["speler", "gast", "gast2"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["schaap@dot", "gast", "zit"], ["schaap", "gast2", "zit"]]}]

## De rode draad van de een naar de ander, met de lap in het midden; hij trekt heen en weer. 2 beeldjes.
static func breidraad(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var lap := Teken.vel(["rwrwrwrwrwrwr", "rRrRrRrRrRrRr", "wrwrwrwrwrwrw", "RrRrRrRrRrRrR", "rwrwrwrwrwrwr", ".r.r.r.r.r.r."], {"r": Palet.ROOD[2], "R": Palet.ROOD[3], "w": Palet.ROZE[0]})
	var s := 2 if k else -2
	return M.samen([[M.draad(s - 6, 0, -26, -2, 5.0 - s, Palet.ROOD[3]), 0, 0], [M.draad(s + 6, -2, 26, 2, 5.0 + s, Palet.ROOD[3]), 0, 0], [lap, s, 3]])
