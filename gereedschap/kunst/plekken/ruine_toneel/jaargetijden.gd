# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het is hier altijd winter. De gewone plaat = de nacht: overal sneeuw, lege stoelen. "winter" = de ochtend erna: de zaal is geveegd, er hangen vlaggetjes.
## Herfst en lente zijn de gewone plaat. plek.gd zet voor de gewone plaat zelf de winter aan; wat verschilt staat daar en in modellen.gd (`dag`).
const Palet := preload("res://kern/palet.gd")
const REGELS := {
	"alle": {"bomen": ["loge", "kantelmuur"], "grond": {"eigen/plein": "", "eigen/toneel": "", "eigen/witteberg": "", "eigen/koepelberg": "", "gras/wei": "gras"},
		"dun": {"troon": 0.22, "harnas": 0.30, "zuil": 0.8}, "kaal": ["torendeur", "torenlamp", "troontrede", "troonarm"], "spaar": [Color("#E47C6C"), Palet.GEEL[3]], "blad": 0.0, "extra": 0.0},
	"herfst": {"gelijk": true}, "lente": {"gelijk": true},
}
