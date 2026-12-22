# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier.gd"
## SJABLOON: een klein rond dier op vier poten. Kopieer dit bestand en _sjabloon_portret.gd naar <id>.gd en <id>_portret.gd en maak er
## jouw dier van. Alle functies en maten staan uitgelegd in kern/dier.gd.
const Palet := preload("res://kern/palet.gd")

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#C9A27C"), "d": Color("#A67F5E"), "e": Color("#F2B9A6"), "l": Color("#FBE9D2")},
		"loop": [1.2, 0.42, 2.0],
		"kleding": [["sjaal", {"kl": Color("#6FC2AE"), "streep": Color("#F6EAD2")}]],
		"plek": "markt",
		# het eigen grapje: hij schudt zijn vacht uit. In het spel: doe("schud")
		"eigen": {"schudA": {"hx": -1, "oor": "l", "staart": "l", "oog": 1}, "schudB": {"hx": -1, "hy": -1, "oor": "r", "staart": "r", "oog": 1}},
	}

func model() -> void:
	poten([5, 13], [3, 9], 7, 4, C["d"], C["l"])
	# romp met een lichte borst
	ell(10.5, 9.5, 7.5, 7.0, 4.8, 6.0, C["b"], {"e": 3.0, "ymin": 5})
	verf(14, 18, 5, 9, 4, 11, C["l"])
	# staart: p.staart is l, r, mid, laag
	var tz: float = {"l": -2.0, "r": 2.0}.get(p["staart"], 0.0)
	var ty := -4.0 if p["staart"] == "laag" else 0.0
	staaf(Vector3(4, 10 + ty * 0.5, 7.5), Vector3(0.5, 13 + ty, 7.5 + tz), 1.8, 2.2, C["d"])
	# hals, kop, snuit
	hals(16, 12, 20 + hx, 15 + hy, 2.8, 3.6, C["b"])
	ell(22 + hx, 17 + hy, 7.5, 4.6, 5.0, 5.8, C["b"], {"e": 2.8})
	ell(26.4 + hx, 15 + hy, 7.5, 2.2, 2.2, 3.2, C["l"], {"e": 2.6})
	# oren: p.oor is rust, perk, hang, vooruit (en bij het grapje l en r)
	for kant: float in [-1.0, 1.0]:
		var op: Array = {"perk": [1.0, 0.5], "hang": [-0.2, 1.0], "vooruit": [0.8, 0.6], "l": [0.8, -0.9 * kant], "r": [0.8, 0.9 * kant]}.get(p["oor"], [0.9, 0.7])
		var m := Vector3(21 + hx, 21 + hy + op[0] * 1.6, 7.5 + kant * (3.4 + op[1] * 1.4))
		blad(m, Vector3(0, op[0], kant * op[1]), Vector3(0, -op[1] * kant, op[0]), 2.6, 2.4, 0.8, C["d"], 0.0)
		blad(m + Vector3(0.8, 0, 0), Vector3(0, op[0], kant * op[1]), Vector3(0, -op[1] * kant, op[0]), 1.5, 1.3, 0.6, C["e"], 0.0)
	mond(28 + hx, 14 + hy)
	ogen(19 + hy, 4, 11)
	merk("neus", 7, 16 + hy)
	merk("bek", 7, 14 + hy)
	merk("rug", 7, -1, 10)

func ankers() -> Dictionary:
	return {"kop": [22 + hx, 22 + hy, 4.4, 5.6], "hals": [16, 12, 20 + hx, 15 + hy, 2.8, 3.6, 0.45, 1.1], "hoed": 21 + hy}

func pixels() -> Array:
	return [{"op": "neus", "rijen": ["nNNN", "NNNN", ".NN."], "kl": {"N": NEUS, "n": NEUS.lightened(0.35)}}]
