# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klein spul dat even opspringt: de deeltjes uit de afspraken (ster blad druppel stof hart noot kruimel sneeuw), elk met een paar
## beeldjes (deeltje/<naam>#k), en glans#0..5: een flonkering om op een vondst te leggen. Voetpunt in het midden.
const Teken := preload("res://kern/teken.gd")
const Palet := preload("res://kern/palet.gd")

const VELLEN := {
	"ster": [["...Y...", "..YyY..", "YYylyYY", ".YyyyY.", "..YyY..", ".YY.YY.", "......."], ["...Y...", "..YlY..", "YYlylYY", "..YyY..", ".YY.YY."], ["..Y..", ".YlY.", "..Y.."]],
	"blad": [[".....GG", "...GggG", "..GghG.", ".GghG..", ".GgG...", ".GG....", "G......"], [".......", "GGGG...", "GgghGG.", ".GhgggG", "..GGGG."], ["GG...", "GgG..", "GghG.", ".GgG.", "..GG.", "....G"]],
	"druppel": [["..B..", "..B..", ".BbB.", "BbcbB", "BbbbB", ".BBB."], [".B.", "BcB", "BbB", ".B."], ["B...B", ".....", "b.B.b"]],
	"stof": [[".www..", "wwWww.", "wWwwWw", ".wwww."], ["..ww..", ".wWWw.", "wW..Ww", ".w..w."], [".w..w.", "......", "w....w", "..w..."]],
	"hart": [[".PP.PP.", "PppPppP", "PpwpppP", "PpppppP", ".PpppP.", "..PpP..", "...P..."], [".P.P.", "PpPpP", "PpppP", ".PpP.", "..P.."], ["P.P", "PPP", ".P."]],
	"noot": [["..VVVV", "..V..V", "..V..V", ".VV.VV", "VVV.VV", "VV...."], ["..V..", "..VV.", "..V.V", "..V..", "VVV..", "VV..."], [".VV", ".V.", "VV."]],
	"kruimel": [["EEE.", "EeeE", "EzeE", ".EE."], [".EE", "EzE", ".E."], ["Ee", "eE"]],
	"sneeuw": [["..C..", "C.w.C", ".www.", "C.w.C", "..C.."], [".C.", "CwC", ".C."], ["ww", "wC"]],
}
const GLANS := [["w"], [".w.", "wlw", ".w."], ["..w..", "..l..", "wlwlw", "..l..", "..w.."], ["...w...", "...w...", "..lwl..", "wwwwwww", "..lwl..", "...w...", "...w..."], ["w...w", ".l.l.", "..w..", ".l.l.", "w...w"], ["w.w", "...", "w.w"]]

static func alle() -> Dictionary:
	var uit := {}
	for n in VELLEN:
		for i in VELLEN[n].size(): uit["deeltje/%s#%d" % [n, i]] = _midden(VELLEN[n][i])
	for i in GLANS.size(): uit["glans#%d" % i] = _midden(GLANS[i])
	return uit

static func _midden(r: Array):
	return Teken.vel(r, {}, -(r[0].length() / 2), -(r.size() / 2))
