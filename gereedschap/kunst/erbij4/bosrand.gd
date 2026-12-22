# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bosrand in aflevering 4: op de dikke tak van de reuzenboom slapen vijf Vliegers op een rij, van groot naar klein, elk met een papieren hoed. De eekhoorn zit ertussen en is klaarwakker.
## Onder de tak hangen een bordje en een lampje. De grote poten van Brom lopen het bos in.
const M := preload("res://erbij/_modellen.gd")
const N := preload("res://erbij4/_modellen.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const LEVEND := N.LEVEND + ["takrij"]
const REGELS := {"alle": {"laat": ["vlieg4"]}}
static func tabel() -> Dictionary: return N.tabel().merged({"takrij": takrij})

static func bouw(e) -> void:
	e.sporen("sporen", [["beer", [[176, 358], [168, 326], [152, 300], [146, 270], [152, 240], [158, 212], [160, 188], [158, 170]]]], {"wanneer": ["niet", "zon_op"], "vlak": [130, 200, 50, 80]})
	e.plat_los("tak", [["tak_slaap#0", "takrij", {"beeld": 0}], ["tak_slaap#1", "takrij", {"beeld": 1}], ["tak_leeg", "takrij", {"leeg": true}]], {"lus": 2, "ms": 900, "d": -12, "vlak": [112, 50, 98, 56], "avond": {"nacht": true}, "lichtje": [166, 84, 74]})
	var q: Vector2 = e.p.voxel(139, 190)
	e.ding("vuurvlieg", range(6).map(func(k): return ["vlieg4#%d" % k, "vlieg4", {"beeld": k}]), q.x, q.y, {"lus": 6, "ms": 170, "d": 30, "schaduw": false, "als": ["en", ["lot", "vos", "bosrand"], ["niet", "brom_in_bed"]]})

static func gegevens() -> Dictionary:
	return {"grapjes": [{"id": "tak", "ding": "tak", "geluid": "snurk", "zin": "Zzz. Wij sliepen het eerst. Ja ja.", "doet": [{"beeld": "tak_slaap#1", "ms": 700}, {"hop": 1}, {"beeld": "tak_slaap#0", "ms": 500}, {"geluid": "tjilp"}, {"beeld": "tak_slaap#1", "ms": 500}, {"beeld": "tak_slaap#0", "ms": 100}]}]}

const STANDEN := [
	{"naam": "nacht, de bende slaapt", "lamp": ["speler"], "met": ["vuurvlieg"], "beeld": {"ladder": "ladder_neer"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "de ochtend", "licht": "dag", "weg": ["sporen"], "beeld": {"tak": "tak_leeg", "ladder": "ladder_neer"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"]]}]

## Vijf mussen op de tak, op vaste pixels van het beeld; 2 beeldjes (ze ademen, de belletjes stijgen). leeg: alleen het bordje.
static func takrij(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var bord := Teken.vel(["d.............d", "d.............d", "hhhhhhhhhhhhhhh", "hnsssnssnsssnnH", "hnnnnnnnnnnnnnH", "hnssnsssnssnnnH", "hnnnnnnnnnnnnnH", "HHHHHHHHHHHHHHH"], {"d": Palet.HOUT[5], "h": Palet.HOUT[4], "H": Palet.HOUT[5], "n": Palet.HOUT[1], "s": Palet.HOUT[5]})
	var lijst: Array = [[bord, 138, 98]]
	if p.get("leeg", false): return M.samen(lijst)
	if p.get("nacht", false): lijst.append([N.halo(24, 19), 172, 97])
	lijst.append([Art.bak([{"x": 0, "y": 0, "z": 0, "k": Palet.HOUT[5]}, {"x": 0, "y": 1, "z": 0, "k": Palet.HOUT[5]}, {"x": 0, "y": 2, "z": 0, "k": Palet.HOUT[5]}], false), 172, 91])        # een lampje aan een touwtje, voor wie in het donker valt
	lijst.append([Teken.vel(["..h..", ".hrh.", "drrrd", "dyyyd", "dyoyd", "dyyyd", "ddddd"], {"h": Palet.HOUT[5], "r": Palet.ROOD[2], "d": Color("#5F587A"), "y": Palet.LICHT, "o": Palet.VUUR}), 172, 98])
	for q: Array in [[125, 68, {"kleur": "bruin", "klein": 0, "papier": Palet.GEEL}], [137, 69, {"kleur": "rood", "klein": 0, "papier": Palet.BLAUW}], [149, 71, {"kleur": "grijs", "klein": 1, "papier": Palet.ROZE}], [186, 80, {"kleur": "grijs", "klein": 1, "papier": Palet.MINT}], [198, 84, {"kleur": "bruin", "klein": 2, "papier": Palet.GEEL}]]:
		var inst: Dictionary = q[2].merged({"hoed": true})
		if (int(q[0]) + k) % 2 == 0: inst["bel"] = 1 + k
		lijst.append([N.mus(inst), q[0], q[1] + (1 if (int(q[0]) / 2 + k) % 2 else 0)])
	return M.samen(lijst)
