# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kleren/stukken.gd"
## De kleren van aflevering 6; zie stukken.gd. De rode zegel is `medaille` in rood.

## Een gouden komma aan een blauw lint: een dikke punt met een staartje dat opzij krult. Zo groot als zijn snoet, want hij is van het hele dal.
static func komma(d, k: Array, m: Dictionary) -> void:
	var klein: bool = m.get("kort", 1.0) < 1.0
	var q := _borst(m, 0.0)
	_ring(d, k[0], "lint", 4.8, 0.75)
	if _achter(d): return
	var h: Vector3 = m["hang"]
	var p := q + h * (1.8 if not klein else -0.5)
	for s: float in [-1.0, 1.0]: d._staf(Vector3(4.0, 0, s * 2.8 + 0.6), p, 0.8, 0.8, k[0], "lint", 0.2)
	var f := 1.0 if not klein else 0.62
	var u := p + Vector3(1.6, 0, 0)
	var t := func(o: float, z: float) -> Vector3: return u + h * o * f + Vector3(0, 0, z * f)
	d._bol(t.call(0.8, 0.5), Vector3(1.2, 2.1, 2.1) * f, k[1], "komma")
	var l := [[1.4, -1.0, 1.15], [3.0, -1.7, 1.1], [4.6, -1.1, 0.95], [6.0, 0.7, 0.6]]
	for i in 3: d._staf(t.call(l[i][0], l[i][1]), t.call(l[i + 1][0], l[i + 1][1]), l[i][2] * f, l[i + 1][2] * f, k[1], "komma")
	d._kleur(t.call(0.2, 0.0) + Vector3(1.0, 0, 0), Vector3.ONE * 0.9 * f, k[2], "komma")
	d._kleur(t.call(6.0, 0.7), Vector3.ONE * 1.1 * f, k[3], "komma")
