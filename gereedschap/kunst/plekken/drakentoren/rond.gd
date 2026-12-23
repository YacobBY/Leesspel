# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Gladde vormen voor een ding in plaats van een dier: kussens, een lappendeken, een draakje, een kachel. De vormen (_bol, _staf, _blad, _bus, _kleur)
## en de kijklijnen zijn die van kern/dier_rond.gd, op de maat van het decor (een maat = een voxel). Het voetpunt is (0, 0, 0).
## `stof[groep]` = func(q: Vector3, k: Color) -> Color kleurt een groep op de plek q (lapjes, streepjes). `toon` = alleen die groepen tekenen;
## de rest staat er wel voor of achter, maar blijft doorzichtig. Precies een groep moet "kop" heten.
var stof := {}
var toon: Array = []
var dof := {}                      ## groep -> true: geen glans (stof, steen)

func _init() -> void:
	groot = 4.0 / 3.0
	_T = Transform3D.IDENTITY

## De pixel (vanaf het voetpunt) van een punt.
func pix(q: Vector3) -> Vector2i:
	return Vector2i(roundi((q.x - q.z) * SX), roundi((q.x + q.z - 2.0 * q.y) * SY))

func beeld() -> Art.Plaat:
	var z := _kijk(0)
	var b: int = z["b"]
	var h: int = z["h"]
	var gr: PackedInt32Array = z["gr"]
	var t: PackedFloat32Array = z["t"]
	var groepen: Array = []
	for q in _vorm: if not q["g"] in groepen: groepen.append(q["g"])
	var lijn := {}
	for y in range(1, h - 1):
		for x in range(1, b - 1):
			var i := y * b + x
			if gr[i] < 0: continue
			for o: int in [1, -1, b, -b]:
				if gr[i + o] >= 0 and gr[i + o] != gr[i] and t[i + o] - t[i] > 0.5: lijn[Vector2i(x, y)] = true
	_zeef(lijn, 5)
	var bw := b + 4
	var kl := PackedInt32Array()
	kl.resize(bw * (h + 4))
	kl.fill(-1)
	var soort := PackedByteArray()
	soort.resize(kl.size())
	for y in h:
		for x in b:
			var i := y * b + x
			if gr[i] < 0: continue
			var g: String = groepen[gr[i]]
			if not toon.is_empty() and not g in toon: continue
			var n: Vector3 = z["n"][i]
			var k: Color = z["kl"][i]
			if stof.has(g):
				var u: float = (x + int(z["x0"]) + 0.5) / SX
				var r: float = (y + int(z["y0"]) + 0.5) / SY
				var yy := t[i] - r / 3.0
				k = stof[g].call(Vector3((r + 2.0 * yy + u) / 2.0, yy, (r + 2.0 * yy - u) / 2.0), k)
			var l := n.y * 0.72 + n.x * 0.52 - n.z * 0.58 - maxf(z["plooi"][i] - 0.35, 0.0) * 0.8
			if dof.has(g): l = l * 0.6
			var c := _toon(k, l) if not lijn.has(Vector2i(x, y)) else k * Color(0.70, 0.66, 0.74)
			c.a = 1.0
			kl[(y + 2) * bw + x + 2] = Art.rgb(c)
	var img := Art.naar_beeld(kl, soort, bw, h + 4, toon.is_empty())
	return Art.Plaat.new(img, int(z["x0"]) - 2, int(z["y0"]) - 2)
