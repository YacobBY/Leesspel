# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/kaart_afl2.png + .json: de kaart van aflevering 2 (`"kaart": "kaart_afl2"` in haar `wereld`). Hetzelfde dal, met alleen haar acht plekken, in de herfst.
##   bak.sh kaart_afl2 && gereedschap/spel/kaartblad.py kaart_afl2      het tweede maakt beeld/kaart_afl2.blad.png: waar blad zit, voor de kleur van de herfst
const Kaart := preload("res://onderdelen/kaart.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const PLEKKEN := {
	"boomhut_lijn": [91, 34], "markt_tafel": [27, 63], "haven_kade": [79, 59], "tent": [28, 78], "heg": [54, 88], "station": [15, 91], "loc": [33, 94], "wagon": [9, 77],
}
## De bestaande paden waar ze er al lagen, en een nieuw paadje van de heg langs de akkers naar de grote tent; dat naar de markt loopt daar eerst overheen.
const WEGEN := [
	["markt_tafel", "tent", []], ["markt_tafel", "haven_kade", [[112, 306], [160, 309], [190, 311], [206, 300]]],
	["markt_tafel", "boomhut_lijn", [[112, 306], [150, 306], [178, 274], [196, 228], [222, 190]]],
	["tent", "station", [[60, 392]]], ["heg", "tent", [[122, 400], [100, 384]]], ["heg", "markt_tafel", [[132, 398], [128, 366], [104, 334]]],
]

static func bak(uit: String) -> void:
	Jaar.zet("herfst", "res://", false)
	Kaart.plekken = PLEKKEN
	Kaart.wegen = WEGEN
	Kaart.los = true
	Kaart.onder = {"heg": "heg_kaal"}               # is de heg weg, dan lopen de paden niet dood in het gras
	Kaart.bak_als(uit, "kaart_afl2", {})
