# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De drakentoren speelt in de herfst (klimop in de kleur van het dal) en, na het rijm, in de winter: een wit randje op de muur. De muur zelf
## tekent plek.gd; die kijkt naar Jaar.nu. In de lente is hij zoals hij is.
const REGELS := {
	"alle": {"bomen": ["klimop"], "grond": {"eigen/vloer": "", "eigen/sneeuwberg": "", "eigen/sterrenberg": "", "eigen/wolkenzee": ""}},
	"winter": {"kaal": ["lantaarn", "kachel"]},
	"lente": {"gelijk": true},
}
