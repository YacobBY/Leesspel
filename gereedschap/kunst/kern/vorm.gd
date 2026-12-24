# SPDX-License-Identifier: GPL-3.0-or-later
# Herkomst: art/vorm.gd van het rekenspel (Dierenhotel Kwispelsteeg, zelfde eigenaar).
# Hier onder GPL-3.0-or-later, zie LICENSE in de projectwortel.
extends RefCounted
const JsGetal := preload("res://kern/jsgetal.gd")
## The build primitives of `demos/dierenhotel/art.js` (art-sound-rules.md §4.1),
## ported one to one.  Every model — a guest, a bowl, a chest, a game's own
## clock — is made of these five shapes and nothing else, so one light model
## and one bake path serve the whole world.
##
## A voxel is `{x: int, y: int, z: int, k: Color}` plus an optional
## `voor: 1` flag (the front wall of the feeding bowl, drawn after the guest).
## Coordinates are voxels: x = length, y = height above the floor, z = depth.

## Isometry: one voxel is 2S wide and S tall on top, HG deep (art.js).
const S := 2
const HG := 2

## A box of w x h x d voxels with its low corner at (x, y, z).
static func bx(v: Array, x, y, z, w: int, h: int, d: int, c: Color) -> void:
	var ix := JsGetal.rond(float(x))
	var iy := JsGetal.rond(float(y))
	var iz := JsGetal.rond(float(z))
	for i in w:
		for j in h:
			for k in d:
				v.append({"x": ix + i, "y": iy + j, "z": iz + k, "k": c})

## Aan tijdens het bouwen van een dier: `ell` en `hals` zeggen dan bij elke voxel aan de rand welke van zijn 3 x 3 x 3 fijne blokjes binnen
## de vorm vallen (`m`, 27 bits, x * 9 + y * 3 + z). Alleen gasten_maat.gd kijkt daarnaar; zo wordt een kleiner dier even rond.
static var fijn := false
const _RAND := 0.35                      ## de buitenkant van een voxel hoort nog bij de vorm

static func _hoekjes(v: Array, binnen: Callable, van: int) -> void:
	for i in range(van, v.size()):
		var p: Dictionary = v[i]
		var x: int = p["x"]
		var y: int = p["y"]
		var z: int = p["z"]
		var vol := true                   # bolle vormen: zijn de acht hoeken binnen, dan alles
		for b in [0, 2, 6, 8, 18, 20, 24, 26]:
			if not binnen.call(x + (b / 9 - 1) / 3.0, y + (b / 3 % 3 - 1) / 3.0, z + (b % 3 - 1) / 3.0):
				vol = false
				break
		if vol: continue
		var m := 0
		for b in 27:
			if binnen.call(x + (b / 9 - 1) / 3.0, y + (b / 3 % 3 - 1) / 3.0, z + (b % 3 - 1) / 3.0): m |= 1 << b
		if m != 0: p["m"] = m

## Hetzelfde voor `ell`, waar de assen los van elkaar zijn: per as een keer de macht.
static func _machten(a: int, b: int, c: float, r: float, e: float) -> PackedFloat32Array:
	var uit := PackedFloat32Array()
	for i in range(a, b + 1):
		for j in 3: uit.append(pow(absf((i + (j - 1) / 3.0 - c) / (r + _RAND)), e))
	return uit

## Superellipsoid — round bodies and heads without hard steps.
## `o.e` = roundness (2 = egg, 3.4 = rounded cube), `o.lim` = 1.02,
## `o.ymin` = flat bottom.
static func ell(v: Array, cx: float, cy: float, cz: float,
		rx: float, ry: float, rz: float, c: Color, o: Dictionary = {}) -> void:
	var e: float = o.get("e", 2.2)
	var lim: float = o.get("lim", 1.02)
	var ymin: int = JsGetal.plafond(o.get("ymin", -1e9))
	var x0 := JsGetal.plafond(cx - rx)
	var x1 := JsGetal.vloer(cx + rx)
	var y0 := maxi(JsGetal.plafond(cy - ry), ymin)
	var y1 := JsGetal.vloer(cy + ry)
	var z0 := JsGetal.plafond(cz - rz)
	var z1 := JsGetal.vloer(cz + rz)
	var van := v.size()
	for x in range(x0, x1 + 1):
		var ax := pow(absf((x - cx) / rx), e)
		if ax > lim:
			continue
		for y in range(y0, y1 + 1):
			var ay := pow(absf((y - cy) / ry), e)
			if ax + ay > lim:
				continue
			for z in range(z0, z1 + 1):
				var az := pow(absf((z - cz) / rz), e)
				if ax + ay + az <= lim:
					v.append({"x": x, "y": y, "z": z, "k": c})
	if fijn and x1 >= x0 and y1 >= y0 and z1 >= z0:
		var px := _machten(x0, x1, cx, rx, e)
		var py := _machten(y0, y1, cy, ry, e)
		var pz := _machten(z0, z1, cz, rz, e)
		for i in range(van, v.size()):
			var q: Dictionary = v[i]
			var a: int = (int(q["x"]) - x0) * 3
			var b: int = (int(q["y"]) - y0) * 3
			var d: int = (int(q["z"]) - z0) * 3
			if maxf(px[a], px[a + 2]) + maxf(py[b], py[b + 2]) + maxf(pz[d], pz[d + 2]) <= 1.0: continue
			var m := 0
			for f in 27:
				if px[a + f / 9] + py[b + f / 3 % 3] + pz[d + f % 3] <= 1.0: m |= 1 << f
			if m != 0: q["m"] = m

## A capsule along the 2-D line (x0,y0)-(x1,y1) at depth `cz`; the z-radius
## tapers with the distance to the axis, so neck and head grow together.
static func hals(v: Array, x0: float, y0: float, x1: float, y1: float,
		cz: float, r: float, rz: float, c: Color) -> void:
	var dx := x1 - x0
	var dy := y1 - y0
	var l2 := dx * dx + dy * dy
	var van := v.size()
	for x in range(JsGetal.vloer(minf(x0, x1) - r), JsGetal.plafond(maxf(x0, x1) + r) + 1):
		for y in range(JsGetal.vloer(minf(y0, y1) - r), JsGetal.plafond(maxf(y0, y1) + r) + 1):
			var t := ((x - x0) * dx + (y - y0) * dy) / l2 if l2 != 0.0 else 0.0
			t = clampf(t, 0.0, 1.0)
			var qx := x0 + dx * t
			var qy := y0 + dy * t
			var d2 := (x - qx) * (x - qx) + (y - qy) * (y - qy)
			if d2 > r * r:
				continue
			var zr := rz * (0.55 + 0.45 * sqrt(1.0 - d2 / (r * r)))
			for z in range(JsGetal.plafond(cz - zr), JsGetal.vloer(cz + zr) + 1):
				v.append({"x": x, "y": y, "z": z, "k": c})
	if fijn:
		var q := r + _RAND
		_hoekjes(v, func(x: float, y: float, z: float) -> bool:
			var t := clampf(((x - x0) * dx + (y - y0) * dy) / l2 if l2 != 0.0 else 0.0, 0.0, 1.0)
			var d2 := (x - x0 - dx * t) * (x - x0 - dx * t) + (y - y0 - dy * t) * (y - y0 - dy * t)
			return d2 <= q * q and absf(z - cz) <= (rz + _RAND) * (0.55 + 0.45 * sqrt(1.0 - d2 / (q * q))), van)

## A tapering spike (ear, tail): each layer is narrower than the one below.
static func punt(v: Array, x, y, z, w: int, h: int, d: int, c: Color) -> void:
	for j in h:
		var ww := maxi(1, w - JsGetal.vloer(float(j * w) / float(h)))
		bx(v, x, float(y) + j, z, ww, 1, d, c)

## Repaint EXISTING voxels only — eyes, nose, socks, collar, bib.  Never adds
## a voxel, so a detail always lands on the outermost face.
## The bounds are floats on purpose: `art.js` compares integer voxel
## coordinates against whatever the caller passed, so a half-voxel bound
## (the goose's feather line at y = 10.5) matches nothing at all.  Rounding
## them to int here would repaint a stripe the original never had.
static func verf(v: Array, x0: float, x1: float, y0: float, y1: float,
		z0: float, z1: float, c: Color) -> void:
	for p in v:
		if p["x"] >= x0 and p["x"] <= x1 and p["y"] >= y0 and p["y"] <= y1 \
				and p["z"] >= z0 and p["z"] <= z1:
			p["k"] = c

## Mirror a model over the diagonal by swapping x and z (`baliez`, `bedz`, ...).
static func draai(v: Array) -> Array:
	var uit: Array = []
	uit.resize(v.size())
	for i in v.size():
		var p: Dictionary = v[i]
		var q := {"x": p["z"], "y": p["y"], "z": p["x"], "k": p["k"]}
		if p.has("voor"):
			q["voor"] = p["voor"]
		uit[i] = q
	return uit

# ------------------------------------------------------------------ van het leesspel erbij

const Ruis := preload("res://kern/ruis.gd")

## Een bladerbol: rafelig, licht van rechtsboven, met de tinten van `rij` (licht naar donker, bv. Palet.LOOF).
## `o`: ruw (0.35), zaad, licht (0 = gewoon, hoger = lichter), dun (0..1: zoveel blaadjes ontbreken aan de rand).
static func loof(v: Array, cx: float, cy: float, cz: float, rx: float, ry: float, rz: float, rij: Array, o: Dictionary = {}) -> void:
	var ruw: float = o.get("ruw", 0.35)
	var zaad: int = o.get("zaad", 1)
	var plus: float = o.get("licht", 0.0)
	var marge := 1.0 + ruw * 0.5
	var schil := 1.0 - 2.6 / maxf(3.0, minf(rx, minf(ry, rz)))
	for x in range(floori(cx - rx * marge), ceili(cx + rx * marge) + 1):
		var nx := (x - cx) / rx
		for z in range(floori(cz - rz * marge), ceili(cz + rz * marge) + 1):
			var nz := (z - cz) / rz
			if nx * nx + nz * nz > marge * marge: continue
			for y in range(floori(cy - ry * marge), ceili(cy + ry * marge) + 1):
				var ny := (y - cy) / ry
				var d := sqrt(nx * nx + ny * ny + nz * nz)
				if d < schil or d > marge: continue
				var r := float(Ruis.heel(x >> 1, (y >> 1) * 131 + (z >> 1), zaad) & 255) / 255.0
				if d > 1.0 + (r - 0.5) * ruw: continue
				var t := 0.46 - ny * 0.36 - nx * 0.16 + nz * 0.12 - plus + (r - 0.5) * 0.34
				v.append({"x": x, "y": y, "z": z, "k": rij[clampi(int(t * rij.size()), 0, rij.size() - 1)]})

## Een ronde schijf of zuil: straal `r`, van `y` af `h` hoog. `rt` = straal bovenaan (voor een taps lopende stam).
static func cil(v: Array, cx: float, y: int, cz: float, r: float, h: int, c: Color, rt := -1.0) -> void:
	for j in h:
		var s := r if rt < 0.0 else lerpf(r, rt, float(j) / maxi(1, h - 1))
		for x in range(floori(cx - s), ceili(cx + s) + 1):
			for z in range(floori(cz - s), ceili(cz + s) + 1):
				if Vector2(x - cx, z - cz).length() <= s + 0.15: v.append({"x": x, "y": y + j, "z": z, "k": c})

## Een tak, touw of paal van punt naar punt (Vector3 in voxels), dikte `r`.
static func tak(v: Array, a: Vector3, b: Vector3, r: float, c: Color) -> void:
	var n := maxi(1, ceili(a.distance_to(b)))
	var al := {}
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		for x in range(roundi(p.x - r), roundi(p.x + r) + 1):
			for y in range(roundi(p.y - r), roundi(p.y + r) + 1):
				for z in range(roundi(p.z - r), roundi(p.z + r) + 1):
					var q := Vector3i(x, y, z)
					if al.has(q) or (r > 0.8 and Vector3(q).distance_to(p) > r + 0.3): continue
					al[q] = true
					v.append({"x": x, "y": y, "z": z, "k": c})

## Geef bestaande voxels wat leven: een deel krijgt een andere tint van `rij` (bv. schors, steen).
static func spikkel(v: Array, van: int, rij: Array, kans := 0.3, zaad := 1) -> void:
	for i in range(van, v.size()):
		var q: Dictionary = v[i]
		var r := Ruis.punt(int(q["x"]) * 7 + int(q["z"]), int(q["y"]) >> 1, zaad)
		if r < kans: q["k"] = rij[int(r / kans * rij.size())]

## Een oogje op de voorkant (+x) van een kop: kleurt bij (y, z) de voorste voxel, `hoog` voxels hoog. Zoekt zelf de rand.
static func oog(v: Array, y: int, z: int, hoog := 2, c := Color("#4A3F47"), van := 0) -> void:
	for j in hoog:
		var wie := -1
		for i in range(van, v.size()):
			if v[i]["y"] == y + j and v[i]["z"] == z and (wie < 0 or v[i]["x"] > v[wie]["x"]): wie = i
		if wie >= 0:
			var x: int = v[wie]["x"]
			for i in range(van, v.size()):
				if v[i]["y"] == y + j and v[i]["z"] == z and v[i]["x"] == x: v[i]["k"] = c

## Kleurt voxels die ook op de kleinere maat (gasten_maat.gd) precies zo moeten blijven staan: een neus, een neusgat.
static func vast(v: Array, x0: int, x1: int, y: int, z0: int, z1: int, c: Color) -> void:
	for q in v:
		if q["y"] == y and q["x"] >= x0 and q["x"] <= x1 and q["z"] >= z0 and q["z"] <= z1:
			q["k"] = c
			q["vast"] = true
