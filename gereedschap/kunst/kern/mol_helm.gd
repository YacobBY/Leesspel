# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De helm van de mol, overal dezelfde: blauw, met een rand en een deuk aan de voorkant, zonder lamp. Wie hem in een vermomming tekent zet de
## andere hoed er bovenop, zodat de blauwe rand eronderuit piept. vox() voor modellen, px() voor een tekening in pixels.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const B: Array = Palet.BLAUW

## (x, y, z) = midden van de rand, r = straal van de kop daar. deuk = false: aan die kant zie je hem niet.
static func vox(v: Array, x: float, y: int, z: float, r: float, deuk := true) -> void:
	var w: Array = []
	Vorm.ell(w, x, y + 0.6, z, r, r * 0.92, r, B[3], {"e": 2.3, "ymin": y + 1})
	if deuk:
		var m := Vector3(x + r * 0.62, y + r * 0.62, z + r * 0.62)
		w = w.filter(func(q): return Vector3(q["x"], q["y"], q["z"]).distance_to(m) > 1.35)
		for q in w:
			var a := Vector3(q["x"], q["y"], q["z"]).distance_to(m)
			if a < 2.1: q["k"] = B[5]
			elif a < 3.0 and q["y"] > m.y + 0.6: q["k"] = B[1]
	Vorm.cil(w, x, y, z, r + 0.8, 1, B[4])
	v.append_array(w)

## Van voren: (cx, y) = midden van de onderste rij van de rand, r = halve breedte van de bol. tot: hoe hoog hij te zien is (0..1).
static func px(img: Image, cx: float, y: int, r: float, tot := 1.0) -> void:
	var h := r * 0.95
	for j in range(1, ceili(h * tot) + 1):
		for x in range(floori(cx - r), ceili(cx + r)):
			var u := (x + 0.5 - cx) / r
			var w := (j - 0.5) / h
			if u * u + w * w > 1.0: continue
			var l := u * 0.5 + w * 0.85
			_zet(img, x, y - 1 - j, B[2] if l > 0.72 and u < 0.82 else (B[4] if u < -0.62 else B[3]))
	for x in range(floori(cx - r - 1.5), ceili(cx + r + 1.5)):
		_zet(img, x, y - 1, B[3])
		_zet(img, x, y, B[5])
	if tot < 0.9: return
	# de deuk: een donkere kras met een licht randje eronder
	var dx := floori(cx - r * 0.42)
	var dy := y - 1 - roundi(h * 0.62)
	for q in [[-1, 0, 5], [0, 0, 5], [1, 0, 5], [0, 1, 5], [1, 1, 5], [2, 1, 5], [2, 0, 4], [-1, -1, 4], [1, 2, 1], [2, 2, 1], [3, 1, 1]]: _zet(img, dx + q[0], dy + q[1], B[q[2]])

static func _zet(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, c)
