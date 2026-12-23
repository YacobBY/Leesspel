# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Draait alles wat er al staat om het voetpunt; negatief = verder van opzij.
static func om(d: Object, draai: float) -> void:
	var t := Transform3D(Basis(Vector3.UP, -draai), Vector3.ZERO)
	var terug := t.affine_inverse()
	for w: Dictionary in d._vorm:
		w["m"] = t * (w["m"] as Vector3)
		for s: String in ["a", "b"]: if w.has(s): w[s] = t * (w[s] as Vector3)
		for s: String in ["inv", "bus"]: if w.has(s): w[s] = (w[s] as Transform3D) * terug
	for q: Array in d._vlek: q[0] = (q[0] as Transform3D) * terug
	for n: String in d._punt: d._punt[n] = t * (d._punt[n] as Vector3)
