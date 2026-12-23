# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De markt na de storm. De modellen staan in gevels.gd (huizen en wat waait), tafel.gd (de lange tafel) en spullen.gd (stoelen en losse dingen).
const G := preload("res://plekken/markt_tafel/gevels.gd")
const T := preload("res://plekken/markt_tafel/tafel.gd")
const S := preload("res://plekken/markt_tafel/spullen.gd")
const M := preload("res://erbij/_modellen.gd")

const LEVEND := ["stoom", "gordijn", "sliert", "waaiblad", "snoertje"]

static func tabel() -> Dictionary:
	return {"gevel": G.gevel, "haan": G.haan, "molentje": G.molentje, "rook": G.rook, "gordijn": G.gordijn, "sliert": G.sliert, "waaiblad": G.waaiblad,
		"pan": T.pan, "kleed": T.kleed, "kraam_om": T.kraam_om, "planken": T.planken, "dis": T.dis, "wiel": T.wiel, "kaartje": T.kaartje,
		"kazen": S.kazen, "bus_om": S.bus_om, "stoeltje": S.stoeltje, "brilbord": S.brilbord, "stok": S.stok, "stoel_ebbe": S.stoel_ebbe, "stoel_roest": S.stoel_roest,
		"stoel_soes": S.stoel_soes, "boot": S.boot, "kruk": S.kruk, "hoed": S.hoed, "brood": S.brood, "snoertje": S.snoertje, "das": S.das, "paal_t": S.paal, "stoom": S.stoom,
		"hoopje": M.hoopje, "niets": M.niets, "paalvorm": M.paalvorm}
