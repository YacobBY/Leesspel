# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De tweede stand van deze plek is de winter: het rijm is goed gelezen, dus sneeuwt het nu buiten. De deuren staan open en leeg, de bank is een
## sneeuwbank, het kleed is ijs, het vuur en de stoel van Dons zijn weg. Herfst en lente bestaan hier niet.
const REGELS := {
	"alle": {"grond": {"eigen/keien": "steen", "eigen/stoep": "steen", "eigen/zand": "pad"}},
	"herfst": {"gelijk": true}, "lente": {"gelijk": true},
	"winter": {"uit": ["kampvuur", "leunstoel", "leunstoel_voor"], "bedekt": {"steen": 0.62}, "strooi": {"blad_oranje": [""], "blad_geel": [""], "paddo_bruin": [""]},
		"kaal": ["haan", "bank", "mat", "lamp", "kleed", "bakdeur", "postdeur", "tent", "sneeuwtent", "tentvlag", "schilderij", "sokken", "draad", "draad_grond", "sleerit", "deurwolk", "sneeuwschaap", "dier_lijf", "dier_kop", "dier_hoed", "dier_buik", "puf", "vuur", "zetel", "niets"],
		"dun": {"kapstok": 0.4, "schouw": 0.6, "brilbord": 0.35}},
}
