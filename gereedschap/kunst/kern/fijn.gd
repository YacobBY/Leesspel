# SPDX-License-Identifier: GPL-3.0-or-later
# Herkomst: kunstverkenning bij art/vorm.gd van het rekenspel (Dierenhotel Kwispelsteeg, zelfde eigenaar). Zelfde bouwstenen op een fijner raster.
# Hier onder GPL-3.0-or-later, zie LICENSE in de projectwortel.
extends RefCounted
const JsGetal := preload("res://kern/jsgetal.gd")
## Dezelfde bouwstenen als ArtVorm, maar in F x F x F kleinere voxels: `bx`, `ell`, `hals` en `punt` rekenen
## de vorm opnieuw uit op het fijne raster (geen opgeblazen blokjes), `verf` kleurt hele grove cellen.
## Zo levert de ongewijzigde code van gasten.gd een kop op waar een mond en ogen in passen.
static var F := 4

static func grof(i: int) -> float:             ## fijne index -> grove coordinaat van het midden
	return (i + 0.5) / F - 0.5
static func cel(i: int) -> int:                ## fijne index -> grove cel
	return floori(float(i) / F)

static func bx(v: Array, x, y, z, w: int, h: int, d: int, c: Color) -> void:
	var ix := JsGetal.rond(float(x)) * F; var iy := JsGetal.rond(float(y)) * F; var iz := JsGetal.rond(float(z)) * F
	for i in w * F:
		for j in h * F:
			for k in d * F:
				v.append({"x": ix + i, "y": iy + j, "z": iz + k, "k": c})

static func ell(v: Array, cx: float, cy: float, cz: float, rx: float, ry: float, rz: float, c: Color, o: Dictionary = {}) -> void:
	var e: float = o.get("e", 2.2)
	var ymin: int = JsGetal.plafond(o.get("ymin", -1e6)) * F
	# een halve grove voxel erbij: de buitenkant van de grove voxel hoort bij de vorm
	rx += 0.35; ry += 0.35; rz += 0.35
	for X in range(floori((cx - rx + 0.5) * F), ceili((cx + rx + 0.5) * F) + 1):
		var ax := pow(absf((grof(X) - cx) / rx), e)
		if ax > 1.0: continue
		for Y in range(maxi(ymin, floori((cy - ry + 0.5) * F)), ceili((cy + ry + 0.5) * F) + 1):
			var ay := pow(absf((grof(Y) - cy) / ry), e)
			if ax + ay > 1.0: continue
			for Z in range(floori((cz - rz + 0.5) * F), ceili((cz + rz + 0.5) * F) + 1):
				if ax + ay + pow(absf((grof(Z) - cz) / rz), e) <= 1.0:
					v.append({"x": X, "y": Y, "z": Z, "k": c})

static func hals(v: Array, x0: float, y0: float, x1: float, y1: float, cz: float, r: float, rz: float, c: Color) -> void:
	r += 0.35; rz += 0.35
	var dx := x1 - x0; var dy := y1 - y0
	var l2 := dx * dx + dy * dy
	for X in range(floori((minf(x0, x1) - r) * F), ceili((maxf(x0, x1) + r + 1) * F)):
		var x := grof(X)
		for Y in range(floori((minf(y0, y1) - r) * F), ceili((maxf(y0, y1) + r + 1) * F)):
			var y := grof(Y)
			var t := clampf(((x - x0) * dx + (y - y0) * dy) / l2 if l2 != 0.0 else 0.0, 0.0, 1.0)
			var qx := x0 + dx * t; var qy := y0 + dy * t
			var d2 := (x - qx) * (x - qx) + (y - qy) * (y - qy)
			if d2 > r * r: continue
			var zr := rz * (0.55 + 0.45 * sqrt(1.0 - d2 / (r * r)))
			for Z in range(floori((cz - zr + 0.5) * F), ceili((cz + zr + 0.5) * F)):
				v.append({"x": X, "y": Y, "z": Z, "k": c})

## Een oor: van voren een driehoekje, dus smal naar boven in x EN in z.
static var oren := true
static func punt(v: Array, x, y, z, w: int, h: int, d: int, c: Color) -> void:
	if not oren: return
	for J in h * F:
		var t := float(J) / (h * F)
		var ww := maxi(F, roundi(w * F * (1.0 - t)))
		var dd := maxi(F / 2 + 1, roundi(d * F * (1.0 - 0.75 * t)))
		var z0 := int(z) * F + (d * F - dd) / 2
		for i in ww:
			for k in dd:
				v.append({"x": int(x) * F + i, "y": int(y) * F + J, "z": z0 + k, "k": c})

static func verf(v: Array, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, c: Color) -> void:
	for p in v:
		var x := cel(p["x"]); var y := cel(p["y"]); var z := cel(p["z"])
		if x >= x0 and x <= x1 and y >= y0 and y <= y1 and z >= z0 and z <= z1:
			p["k"] = c
