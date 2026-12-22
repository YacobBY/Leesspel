# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bakkerij in aflevering 4: de broodmand is het bed van Bol. Slaapt hij erin, dan is de mand twee lagen (achter en voor) met de stokbroden om hem heen; anders staat ze er zoals altijd.
const M := preload("res://erbij/_modellen.gd")
const N := preload("res://erbij4/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const LEVEND := N.LEVEND
static func tabel() -> Dictionary: return N.tabel().merged({"mandbed": mandbed})

static func bouw(e) -> void:
	e.bij("broden", [["mand_voor", "mandbed", {"kant": 1}]])
	e.ding("mand_achter", [["leeg4", "leeg4", {}], ["mand_achter", "mandbed", {"kant": 0}]], 53, 9, {"d": -20, "schaduw": false})
	N.vries(e, 48, 188, 60, "kast")

static func gegevens() -> Dictionary:
	return {"staan": {"mand": [53 - 5, 9 - 5, 0], "bij_mand": [66, 26, 1], "vensterbank": [39, 14, 1], "gast2": [36, 16, 0], "kijk": [77, 77, 1], "kijk_maatje": [101, 78, 3]}, "eigen_zit": ["mand"], "wissel": ["bij_mand", "vensterbank", "gast2", "kijk", "kijk_maatje"],
		"samen": [["speler", "maatje", "bij_mand"], ["speler", "maatje", "vensterbank"], ["speler", "maatje", "gast", "gast2"]],
		"grapjes": [N.vriesgrap("kast"), {"id": "klok", "ding": "klok", "geluid": "tiktak", "zin": "Koek.", "doet": [{"beeld": "klok#2", "ms": 500}, {"beeld": "klok#3", "ms": 1000}, {"beeld": "klok#2", "ms": 400}, {"beeld": "klok#0", "ms": 100}],
			"derde_zin": "Sst. De bakker slaapt. Koek.", "derde": [{"beeld": "klok#2", "ms": 700}, {"beeld": "klok#3", "ms": 1500}, {"beeld": "klok#2", "ms": 600}, {"beeld": "klok#0", "ms": 100}]}]}

const STANDEN := [
	{"naam": "Bol komt thuis, Vries slaapt in de kast", "met": ["sneeuwplek", "sneeuwwolk", "vries"], "lamp": ["speler", "bij_mand"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "bij_mand"]]},
	{"naam": "hij slaapt in de mand", "beeld": {"broden": "mand_voor", "mand_achter": "mand_achter"}, "lamp": ["speler", "mand"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "mand", "slaaptA"]]},
	{"naam": "hij staat te koop", "lamp": ["speler", "vensterbank"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "vensterbank"]]},
	{"naam": "de zon is op", "licht": "dag", "beeld": {"broden": "mand_voor", "mand_achter": "mand_achter"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "mand", "juichA"]]},
	{"naam": "de draak warmt het brood", "licht": "dag", "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"], ["draak", "gast2", "blaastA"]]}]

## De mand als bed. kant 0 = de achterste rand, de bodem met een kussen van brood en drie stokbroden; 1 = de voorste rand met een geruite doek erover.
static func mandbed(p := {}) -> Array:
	var v: Array = []
	var voor: bool = p.get("kant", 0) == 1
	var riet := [Palet.HERFST[1], Palet.HOUT[2], Palet.HOUT[3]]
	for x in range(-13, 14):
		for z in range(-13, 14):
			var d := Vector2(x, z).length()
			if d > 12.4: continue
			if d < 10.6:
				if not voor: v.append({"x": x, "y": 3, "z": z, "k": WIT(x, z)})
				continue
			if (x + z > 1) != voor: continue
			for y in range(0, 13):
				if d < 11.6 and y > 0 and y < 11 and not voor: pass
				var a := roundi(atan2(z, x) * 9.0)
				var k: Color = riet[0] if y >= 11 else (riet[1] if (a + y / 2) % 2 else riet[2])
				if y == 0 or y == 5: k = Palet.HOUT[4]
				v.append({"x": x, "y": y, "z": z, "k": k})
	if voor:                                                                       # de doek hangt over de rand
		for a in range(8, 64, 2):
			var h := deg_to_rad(a + 12)
			for r in [11, 12, 13]:
				for y in (range(9 + (a / 6) % 2, 14) if r == 13 else [13]):
					Vorm.bx(v, cos(h) * r, y, sin(h) * r, 1, 1, 1, Palet.ROOD[1] if (a / 6 + y / 2) % 2 else Palet.WITHOUT[0])
	else:
		for q: Array in [[-9, -3, 24, -2.0], [-7, -8, 27, -1.0], [-2, -10, 22, 1.0]]:               # stokbroden, rechtop tegen de rand
			var n: int = q[2]                                          # taps, rond van boven, met schuine sneden
			for y in range(4, n):
				var t: float = float(y) / float(n)
				var r: float = 2.7 * sqrt(clampf((n + 0.6 - y) / 4.0, 0.12, 1.0))
				var m := v.size()
				Vorm.cil(v, q[0] + q[3] * t * 1.6, y, q[1] - t * 1.5, r, 1, Palet.HERFST[2])
				for i in range(m, v.size()):
					var s := posmod(y + int(v[i]["x"]) - int(v[i]["z"]), 7)
					if s == 0: v[i]["k"] = Palet.PLEISTER[0]
					elif s == 6: v[i]["k"] = Palet.HERFST[3]
					elif s < 3: v[i]["k"] = Palet.HERFST[1]
		Vorm.ell(v, -4, 6, 5, 4.4, 2.6, 4.6, Palet.HERFST[2], {"e": 2.4})
		Vorm.ell(v, -4, 7, 5, 3.4, 2.4, 3.6, Palet.HERFST[1], {"e": 2.4})
	return v

static func WIT(x: int, z: int) -> Color: return Palet.ROOD[1] if (floori(x / 3.0) + floori(z / 3.0)) % 2 == 0 else Palet.WITHOUT[0]
