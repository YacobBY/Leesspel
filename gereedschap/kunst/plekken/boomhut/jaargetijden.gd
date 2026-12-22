# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const REGELS := {
	"alle": {"bomen": ["kruin", "blad_boven", "buurboom"], "groen": ["kruin"]},
	"winter": {"uit": ["vlinder", "dwarrel"], "dak": {"huis_boot": 0.5}, "bedekt": {"hout": 0.42}, "model": {"bloembak": ["bloembak", {"plant": "hulst"}]}, "dun": {"bloembak": 0.4}},
	"herfst": {"model": {"bloembak": ["bloembak", {"plant": "aster"}]}},
	"lente": {"uit": ["dwarrel"]},
}
