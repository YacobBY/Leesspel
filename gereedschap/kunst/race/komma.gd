# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/muis_rond.gd"
## Komma als ruiter: klein, want hij past op een slakkenhuis. `nu` = de houding van de race.
const Draai := preload("res://race/draai.gd")
var nu := ""

func _init(p_ := "") -> void:
	super(p_)
	groot = 0.60

func _begin(naam: String) -> Dictionary:
	var s := super(naam)
	if nu.begins_with("houd"):                    # hij hangt achterover, met zijn handen vast
		var e := 0.4 * int(nu.right(1))
		s.merge({"schuin": -0.42 - e * 0.2, "op": 0.0, "knik": 0.18, "voetd": [3.4, 0.6, 0.9], "voetv": [3.4, 0.6, 0.9], "ver": [2.4, -1.2, 0.4, 5.2, -2.6, -0.6], "dicht": [2.4, -1.2, 0.4, 5.2, -2.6, -0.6]}, true)
	elif nu != "zit": s["op"] = float(s["op"]) * 0.7
	return s

func model() -> void:
	super()
	Draai.om(self, -0.34)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#4F3D37"), "o": Color.WHITE, "n": ROZE_D, "m": MOND, "p": Color("#F6AEB0")}
	var oog: Array = {1: ["...", ".X.", "X.X"], 4: ["ooo", "oXo", "ooo"]}.get(int(p["oog"]), ["XX", "Xo", "XX"] if nu != "x" else [])
	_erop(img, z, "oog", oog if int(p["oog"]) in [1, 4] else ["XoX", "XXX", ".X."], K, o, spiegel)
	_erop(img, z, "oog_ver", oog if int(p["oog"]) in [1, 4] else ["oX", "XX", "XX"], K, o, spiegel)
	_erop(img, z, "neus", ["nn"], K, o, spiegel)
	_erop(img, z, "blos", ["pp"], K, o, spiegel)
	if int(p["mond"]) in [1, 3] or int(p["oog"]) == 4: _erop(img, z, "mond", ["mm", "mm"], K, o, spiegel)
