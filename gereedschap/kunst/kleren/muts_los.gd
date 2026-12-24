# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## De bontmuts zonder dier, voor wie hem in de wereld op krijgt (gereedschap/spel/dracht.py vraagt erom): voor elke kijkrichting een plaatje, met waar het
## staat vanaf het midden van de rand. Een onzichtbare kop zorgt dat de verre flap erachter verdwijnt.
##   godot --headless --path gereedschap/kunst --script res://kleren/muts_los.gd -- <map>      -> <map>/<kleur>_<groot|klein>_<0..3>.png en muts_los.json
const Pop := preload("res://kleren/pop.gd")
const Lijst := preload("res://kleren/lijst.gd")
const Bontmuts := preload("res://kern/bontmuts.gd")
const OP := Vector3(0, 40, 0)                 ## boven de vloer, anders wordt de onderkant afgesneden
const MATEN := {
	"groot": {"kop": [5.0, 6.2, 5.6], "r": [4.9, 6.0, 5.1], "flap": [0.2, 6.8, 5.6, 2.4], "wijd": 14.0, "klep": 1.6, "koord": 1.6},
	"klein": {"kop": [4.0, 5.4, 4.5], "r": [4.0, 5.2, 4.2], "flap": [0.2, 5.5, 4.6, 2.1], "wijd": 14.0, "klep": 1.4, "koord": 1.4},
}

class Muts extends Pop:
	var maat := {}
	func model() -> void:
		_T = Transform3D(Basis.IDENTITY, OP)
		_bol(Vector3(0.4, -4.4, 0), Vector3(maat["kop"][0], maat["kop"][1], maat["kop"][2]), C["b"], "kop")
		for q: String in ["oog_ver", "oog", "bek", "rug"]: _wijs(q, Vector3.ZERO)
		maten = {}
		_T = _stelsel(OP, -0.10)
		Bontmuts.op(self, maat.merged({"kl": stofkl[0], "ring": stofkl[1]}))
		for i in range(1, _vorm.size()): stof[_vorm[i]["g"]] = true

func _init() -> void:
	var map: String = OS.get_cmdline_user_args()[0]
	var uit := {}
	for kleur: String in ["blauw", "paars"]:
		for m: String in MATEN:
			var d := Muts.new()
			d.aan = "wolmuts"
			d.stofkl = Lijst.verf("wolmuts", Lijst.STUKKEN["wolmuts"]["kleuren"].keys().find(kleur))
			d.maat = MATEN[m]
			for r in 4:
				var q = d.los(r)
				var o: Vector3 = d._naar(OP, 1 if r in [1, 2] else 0)
				q.img.save_png("%s/%s_%s_%d.png" % [map, kleur, m, r])
				uit["%s_%s_%d" % [kleur, m, r]] = [q.dx - roundi(o.x) * (1 if r < 2 else -1), q.dy - roundi(o.y)]
	var f := FileAccess.open(map + "/muts_los.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(uit))
	f.close()
	quit()
