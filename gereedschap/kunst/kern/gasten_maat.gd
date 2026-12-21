# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## DE MAAT VAN DE DIEREN IN DE WERELD: hier, en nergens anders. Dieren, bijfiguren en maatjes worden getekend op het raster van
## gasten.gd (hond 66 x 62 kunstpixels) en daarna opnieuw opgebouwd op deze maat. Het plaatje wordt niet verkleind: een pixel blijft
## even groot als die van het decor. Ook de kleine beestjes met een lijf (gasten_beestjes.gd) gaan
## mee; wat in pixels getekend is (vlinder, bij, vis) en de portretten niet.
## Na een andere maat: `bak.sh dieren`, en kijk ook naar de ogen (gasten_oog.gd), want die zijn in pixels getekend.
const MAAT := 0.75

## Zo werkt het: elke voxel van gasten.gd is 3 x 3 x 3 fijne blokjes; ronde vormen (ell, hals) laten daarvan de hoekjes weg (`m`, zie
## Vorm.fijn). Een nieuwe voxel kijkt op 4 x 4 x 4 plekken wat er staat: genoeg gevuld = vol, en de kleur is die van het meeste oppervlak
## dat je kunt zien. Wat dunner is dan een nieuwe voxel (snorhaar, staartje, steel) blijft altijd een voxel dik.
const F := 3
const N := 4
const VOL := 27                    ## vanaf zoveel van de 64 plekken is een voxel vol
const ZICHT := 6                   ## een blokje aan de buitenkant telt zoveel keer mee voor de kleur

const HOEK := [21, 42, 0, 3, 12, 15, 48, 51, 60, 63, 22, 25, 26, 37, 38, 41]
const HELE_CEL := (1 << 27) - 1

## Het nulpunt: bij 0,75 vallen poten (x 5..8 en 13..16) precies op het nieuwe raster, en de middenlijn (z 7.5) valt altijd op een
## halve of een hele voxel, zodat links en rechts gelijk blijven.
static func schuif() -> Vector3:
	return Vector3(1.0 / 3.0, 0.0, roundf(16.0 * MAAT) / 2.0 / MAAT - 8.0)

## Voor een model om (0, 0) heen, zoals de beestjes en de voorwerpen: voxel 0 blijft voxel 0.
static func om_nul() -> Vector3:
	return Vector3(0.5 / MAAT - 0.5, 0.0, 0.5 / MAAT - 0.5)

## Oude coordinaat (midden van een voxel) naar de nieuwe.
static func punt(q: Vector3, s := schuif()) -> Vector3:
	return (q + Vector3(0.5, 0.5, 0.5) + s) * MAAT - Vector3(0.5, 0.5, 0.5)

## [snelheid, stap, wip] uit gasten_rollen.gd op deze maat. Een kleiner dier zet kleinere pasjes en loopt iets langzamer (de wortel van
## de maat), net als in het echt.
static func loop(l: Array) -> Array:
	return [snappedf(l[0] * sqrt(MAAT), 0.01), snappedf(l[1] * MAAT, 0.01), snappedf(l[2] * MAAT, 0.1)]

## Waar de ogen komen (merktekens `oog`, zie Klein.merk): [ver, dichtbij] op het nieuwe raster, of [null, null].
static func ogen(oud: Array, nieuw: Array) -> Array:
	var uit := [null, null]
	for q in oud:
		if not q.has("oog"): continue
		uit[q["oog"]] = huid(nieuw, punt(Vector3(q["x"], q["y"], q["z"])))
	return uit

## Hetzelfde punt, maar op de voorste voxel (grootste x) die daar staat.
static func huid(nieuw: Array, p: Vector3) -> Vector3:
	var x := -99
	for w in nieuw:
		if w["y"] == roundi(p.y) and w["z"] == roundi(p.z) and w["x"] <= p.x + 1.3: x = maxi(x, w["x"])
	return Vector3(x if x > -99 else roundi(p.x), p.y, p.z)

static func _as(laag: int, hoog: int, s: float, fijn0: int) -> Array:
	# per nieuwe index de fijne indexen (binnen het raster) waar hij kijkt
	var a := floori((laag + s) * MAAT)
	var b := ceili((hoog + 1 + s) * MAAT) - 1
	var kijk := PackedInt32Array()
	for X in range(a, b + 1):
		for i in N: kijk.append(clampi(floori(((X + (i + 0.5) / N) / MAAT - s) * F) - fijn0, 0, (hoog - laag + 3) * F - 1))
	return [a, b - a + 1, kijk]

## Bouwt een voxellijst opnieuw op, op MAAT.
static func bouw(v: Array, s := schuif()) -> Array:
	if v.is_empty(): return v
	var o := [1 << 30, -(1 << 30), 1 << 30, -(1 << 30), 1 << 30, -(1 << 30)]
	for q in v:
		var x: int = q["x"]
		var y: int = q["y"]
		var z: int = q["z"]
		if x < o[0]: o[0] = x
		if x > o[1]: o[1] = x
		if y < o[2]: o[2] = y
		if y > o[3]: o[3] = y
		if z < o[4]: o[4] = z
		if z > o[5]: o[5] = z
	# het fijne raster, met een lege rand
	var x0: int = o[0] - 1
	var y0: int = o[2] - 1
	var z0: int = o[4] - 1
	var nz: int = (o[5] - z0 + 2) * F
	var ny: int = (o[3] - y0 + 2) * F
	var nx: int = (o[1] - x0 + 2) * F
	var sy := nz
	var sx := ny * nz
	var kl := PackedInt32Array()
	kl.resize(nx * sx)
	kl.fill(-1)
	var plek := PackedInt32Array()
	for i in F:
		for j in F:
			for k in F: plek.append(i * sx + j * sy + k)
	for q in v:
		var c: Color = q["k"]
		var r := (int(c.r * 255.0 + 0.5) << 16) | (int(c.g * 255.0 + 0.5) << 8) | int(c.b * 255.0 + 0.5)
		if q.has("vast"): r |= 1 << 24              # telt niet mee voor de kleur: die komt er straks precies op
		var b: int = (int(q["x"]) - x0) * F * sx + (int(q["y"]) - y0) * F * sy + (int(q["z"]) - z0) * F
		var m: int = q.get("m", HELE_CEL)
		if m == HELE_CEL:
			for d in plek: kl[b + d] = r
		else:
			for i in 27:
				if m >> i & 1: kl[b + plek[i]] = r
	var ax := _as(o[0], o[1], s.x, x0 * F)
	var ay := _as(o[2], o[3], s.y, y0 * F)
	var az := _as(o[4], o[5], s.z, z0 * F)
	var uit: Array = []
	var vol := {}
	var kx: PackedInt32Array = ax[2]
	var ky: PackedInt32Array = ay[2]
	var kz: PackedInt32Array = az[2]
	for X: int in ax[1]:
		for Y: int in ay[1]:
			for Z: int in az[1]:
				# niets op de hoeken en niets in het midden: leeg
				var leeg := true
				for i in HOEK:
					if kl[kx[X * N + (i >> 4)] * sx + ky[Y * N + (i >> 2 & 3)] * sy + kz[Z * N + (i & 3)]] >= 0:
						leeg = false
						break
				if leeg: continue
				var tel := 0
				var kleuren := {}
				for i in N:
					var bx := kx[X * N + i] * sx
					for j in N:
						var by := bx + ky[Y * N + j] * sy
						for k in N:
							var p := by + kz[Z * N + k]
							var c := kl[p]
							if c < 0: continue
							tel += 1
							if c >> 24: continue
							var w := ZICHT if kl[p + 1] < 0 or kl[p + sy] < 0 or kl[p + sx] < 0 else 1
							kleuren[c] = kleuren.get(c, 0) + w
				if tel < VOL: continue
				var beste := 0
				for c in kleuren:
					if kleuren[c] > kleuren.get(beste, 0): beste = c
				var q := Vector3i(X + ax[0], Y + ay[0], Z + az[0])
				vol[q] = true
				uit.append({"x": q.x, "y": q.y, "z": q.z, "k": Color8(beste >> 16 & 255, beste >> 8 & 255, beste & 255)})
	for q in v:
		if not q.has("vast"): continue
		var p := Vector3i((punt(Vector3(q["x"], q["y"], q["z"]), s) + Vector3(0.5, 0.5, 0.5)).floor())
		for w in uit:
			if w["x"] == p.x and w["y"] == p.y and w["z"] == p.z: w["k"] = q["k"]
	# wat dun is blijft bestaan
	for q in v:
		var w := Vector3(q["x"], q["y"], q["z"])
		var la := ((w + s) * MAAT + Vector3(0.001, 0.001, 0.001)).floor()
		var ho := ((w + s + Vector3.ONE) * MAAT - Vector3(0.001, 0.001, 0.001)).floor()
		var er := false
		for X in range(int(la.x), int(ho.x) + 1):
			for Y in range(int(la.y), int(ho.y) + 1):
				for Z in range(int(la.z), int(ho.z) + 1):
					if vol.has(Vector3i(X, Y, Z)): er = true
		if not er:
			var p := Vector3i(((w + Vector3(0.5, 0.5, 0.5) + s) * MAAT).floor())
			vol[p] = true
			uit.append({"x": p.x, "y": p.y, "z": p.z, "k": q["k"]})
	return uit
