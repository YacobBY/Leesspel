# SPDX-License-Identifier: GPL-3.0-or-later
# Herkomst: autoload/art.gd van het rekenspel (Dierenhotel Kwispelsteeg, zelfde eigenaar), ingekort tot de pixelstijl.
# Hier onder GPL-3.0-or-later, zie LICENSE in de projectwortel.
extends RefCounted
const Jaar := preload("res://kern/jaargetijde.gd")
const Palet := preload("res://kern/palet.gd")
## De voxelbakker: een lijst voxels {x, y, z, k: Color} wordt een plaatje met een pixel per voxel-px (g = 1).
## Alles op de processor, dus ook zonder scherm, en elke keer precies hetzelfde.
##
##   var p := Art.bak(Art.model("taart"))      # Plaat: .img en de verschuiving .dx .dy
##   teken p.img op  Art.scherm(x, z, y) + (dx, dy)
##
## x loopt naar rechtsonder, z naar linksonder, y omhoog. Een voxel is 4 breed en 4 hoog, waarvan 2 zijkant.

const S := 2
const HG := 2
const P_TOP := 0.10                          ## bovenkant: zoveel naar wit
const P_RECHTS := 0.97                       ## de kant van +x vangt licht
const P_LINKS := Vector3(0.82, 0.80, 0.88)   ## de kant van +z: koele, wat paarse schaduw
const P_RAND := 0.18                         ## lichtrandje: een bovenpixel vlak boven een zijkant
const P_OMLIJN := 0.58                       ## de omlijning is de pixel erbinnen, zo donker
const DIER_ANKER := Vector2(13, 7.5)         ## midden van de vier poten, op het raster van gasten.gd

enum Vlak {TOP, RECHTS, LINKS}

class Plaat extends RefCounted:
	var img: Image
	var dx: int
	var dy: int
	func _init(i: Image, x: int, y: int) -> void:
		img = i; dx = x; dy = y

static var _modellen: Dictionary = {}
static var _tint_cache: Dictionary = {}

## Alle gedeelde modellen: naam -> Callable(params) die een voxellijst (of een Plaat) teruggeeft.
## Elk bestand voorwerpen/<groep>.gd doet vanzelf mee; het heeft een `static func tabel() -> Dictionary`.
static func modellen() -> Dictionary:
	if _modellen.is_empty():
		for groep in groepen():
			var t: Dictionary = load("res://voorwerpen/%s.gd" % groep).tabel()
			for naam in t:
				if _modellen.has(naam): push_error("Art: model '%s' bestaat al (groep %s)" % [naam, groep])
				else: _modellen[naam] = t[naam]
		_modellen["kom"] = func(p := {}): return load("res://kern/gasten.gd").kom_vox(int(p.get("niveau", 0)), true)
	return _modellen

## Voor quit(): anders struikelt Godot 4.7.2 bij het afsluiten over de bewaarde functies.
static func sluit() -> void:
	_modellen.clear()

static func groepen() -> Array:
	var uit: Array = []
	for f in DirAccess.get_files_at("res://voorwerpen"):
		if f.ends_with(".gd"): uit.append(f.get_basename())
	uit.sort()
	return uit

static func model(naam: String, params: Dictionary = {}) -> Array:
	if not modellen().has(naam):
		push_error("Art: onbekend model '%s'" % naam)
		return []
	return (modellen()[naam] as Callable).call(params)

## Een dier op de maat van de wereld, aangekleed en `rot` kwartslagen gedraaid: 0 rechtsonder, 1 rechtsboven, 2 linksboven, 3 linksonder.
## De verschuiving van de plaat is ten opzichte van het voetpunt, midden tussen de poten. Zie Gasten.plaat.
static func dier(kind: String, houding: String, rot := 0, pak := "", vacht := "", acc := "") -> Plaat:
	var ArtGasten = load("res://kern/gasten.gd")
	return ArtGasten.plaat(kind, houding, rot, pak, vacht, [], ArtGasten.acc_sleutel(acc))

## Een kwartslag om de hoogte-as: [x, y, z] -> [z, y, -x].
static func kwartslag(v: Array) -> Array:
	var uit: Array = []
	for q in v: uit.append({"x": q["z"], "y": q["y"], "z": -int(q["x"]), "k": q["k"]})
	return uit

## Voxel -> kunstpixel, ten opzichte van voxel (0, 0, 0).
static func scherm(x: float, z: float, y := 0.0) -> Vector2:
	return Vector2((x - z) * S, x + z - y * HG)

## [x0, x1, y0, y1, z0, z1] van een voxellijst.
static func omvang(v: Array) -> Array:
	var b := [1 << 30, -(1 << 30), 1 << 30, -(1 << 30), 1 << 30, -(1 << 30)]
	for q in v:
		b[0] = mini(b[0], q["x"]); b[1] = maxi(b[1], q["x"])
		b[2] = mini(b[2], q["y"]); b[3] = maxi(b[3], q["y"])
		b[4] = mini(b[4], q["z"]); b[5] = maxi(b[5], q["z"])
	return b

## Bak een voxellijst: vlakken stempelen, lichtrandjes, en een omlijning van een pixel om het silhouet.
static func bak(voxels: Array, omlijnen := true) -> Plaat:
	if not Jaar.bezig.is_empty(): voxels = load("res://kern/jaarmodel.gd").voxels(Jaar.bezig[0], Jaar.bezig[1], voxels.duplicate(true))       # een model dat zelf een plaatje bakt
	var lijst := _vlakken(voxels)
	if lijst["n"] == 0:
		return null
	var box := _doos(lijst)
	var bw: int = box[1] - box[0] + 2
	var bh: int = box[3] - box[2] + 2
	var n := bw * bh
	var kl := PackedInt32Array(); kl.resize(n); kl.fill(-1)
	var soort := PackedByteArray(); soort.resize(n)   # 1 = bovenkant, 2 = zijkant
	_pixel_lijst(lijst, kl, soort, bw, -box[0] + 1, -box[2] + 1)
	return Plaat.new(naar_beeld(kl, soort, bw, bh, omlijnen), box[0] - 1, box[2] - 1)

## Pixels (gepakte rgb, -1 = leeg) naar een Image, met lichtrandjes en omlijning.
static func naar_beeld(kl: PackedInt32Array, soort: PackedByteArray, bw: int, bh: int, omlijnen: bool) -> Image:
	var data := PackedByteArray(); data.resize(bw * bh * 4)
	for y in bh:
		for x in bw:
			var i := y * bw + x
			var c := kl[i]
			if c >= 0:
				if soort[i] == 1 and y + 1 < bh and soort[i + bw] == 2:
					c = _licht(c, P_RAND)
			elif omlijnen:
				var b := -1
				if y + 1 < bh and kl[i + bw] >= 0: b = kl[i + bw]
				elif y > 0 and kl[i - bw] >= 0: b = kl[i - bw]
				elif x + 1 < bw and kl[i + 1] >= 0: b = kl[i + 1]
				elif x > 0 and kl[i - 1] >= 0: b = kl[i - 1]
				if b < 0:
					continue
				c = _donker(b, P_OMLIJN)
			else:
				continue
			var o := i * 4
			data[o] = c >> 16 & 255
			data[o + 1] = c >> 8 & 255
			data[o + 2] = c & 255
			data[o + 3] = 255
	return Image.create_from_data(bw, bh, false, Image.FORMAT_RGBA8, data)

## Stamp a face list one pixel per voxel-px, in painter order.
static func _pixel_lijst(lijst: Dictionary, kl: PackedInt32Array, soort: PackedByteArray,
		bw: int, ox: int, oy: int) -> void:
	var px: PackedInt32Array = lijst["px"]
	var py: PackedInt32Array = lijst["py"]
	var ct: PackedInt32Array = lijst["ct"]
	var cr: PackedInt32Array = lijst["cr"]
	var cl: PackedInt32Array = lijst["cl"]
	for f in lijst["n"]:
		var i := (py[f] + oy) * bw + px[f] + ox
		var c := ct[f]
		if c >= 0:
			kl[i - 1] = c; kl[i] = c
			soort[i - 1] = 1; soort[i] = 1
			var j := i + bw
			kl[j - 2] = c; kl[j - 1] = c; kl[j] = c; kl[j + 1] = c
			soort[j - 2] = 1; soort[j - 1] = 1; soort[j] = 1; soort[j + 1] = 1
		c = cr[f]
		if c >= 0:
			var j := i + 2 * bw
			kl[j] = c; kl[j + 1] = c; kl[j + bw] = c; kl[j + bw + 1] = c
			soort[j] = 2; soort[j + 1] = 2; soort[j + bw] = 2; soort[j + bw + 1] = 2
		c = cl[f]
		if c >= 0:
			var j := i + 2 * bw
			kl[j - 2] = c; kl[j - 1] = c; kl[j + bw - 2] = c; kl[j + bw - 1] = c
			soort[j - 2] = 2; soort[j - 1] = 2; soort[j + bw - 2] = 2; soort[j + bw - 1] = 2

## A packed rgb, `t` of the way toward white.
static func _licht(rgb: int, t: float) -> int:
	var r := rgb >> 16 & 255
	var gr := rgb >> 8 & 255
	var b := rgb & 255
	return (int(r + (255 - r) * t + 0.5) << 16) | (int(gr + (255 - gr) * t + 0.5) << 8) \
		| int(b + (255 - b) * t + 0.5)

## A packed rgb times `f` (per channel when `f` is a Vector3).
static func _donker(rgb: int, f) -> int:
	var m := Vector3(f, f, f) if typeof(f) != TYPE_VECTOR3 else (f as Vector3)
	return (int(float(rgb >> 16 & 255) * m.x + 0.5) << 16) \
		| (int(float(rgb >> 8 & 255) * m.y + 0.5) << 8) | int(float(rgb & 255) * m.z + 0.5)

static func rgb(k: Color) -> int:
	return (int(k.r * 255.0 + 0.5) << 16) | (int(k.g * 255.0 + 0.5) << 8) | int(k.b * 255.0 + 0.5)

## Voxels -> a culled face list in painter order.  The result is a bundle of
## parallel packed arrays, which is what keeps a bake inside its budget:
## a Dictionary of 11 000 voxels costs more in hashing than the whole raster.
##
##   px, py : voxel-px position of the face origin
##   ct, cr, cl : the shaded colour of the top / right / left face, -1 = culled
static func _vlakken(voxels: Array) -> Dictionary:
	var leeg := {"n": 0, "px": PackedInt32Array(), "py": PackedInt32Array(),
		"ct": PackedInt32Array(), "cr": PackedInt32Array(), "cl": PackedInt32Array()}
	var n := voxels.size()
	if n == 0:
		return leeg
	var x0 := 1 << 30; var x1 := -(1 << 30)
	var y0 := 1 << 30; var y1 := -(1 << 30)
	var z0 := 1 << 30; var z1 := -(1 << 30)
	# One pass over the dictionaries, into packed arrays: every later pass then
	# reads integers instead of hashing a key.  On an 11 000-voxel model that is
	# the difference between a comfortable bake and a stutter.
	var vx := PackedInt32Array(); vx.resize(n)
	var vy := PackedInt32Array(); vy.resize(n)
	var vz := PackedInt32Array(); vz.resize(n)
	var vk := PackedInt32Array(); vk.resize(n)
	var i0 := 0
	for v in voxels:
		var x: int = v["x"]; var y: int = v["y"]; var z: int = v["z"]
		if x < x0: x0 = x
		if x > x1: x1 = x
		if y < y0: y0 = y
		if y > y1: y1 = y
		if z < z0: z0 = z
		if z > z1: z1 = z
		var kl: Color = v["k"]
		vx[i0] = x; vy[i0] = y; vz[i0] = z
		# `int(c * 255 + 0.5)` is Math.round for a value in 0..1, without the
		# static call: this line runs once per voxel.
		vk[i0] = (int(kl.r * 255.0 + 0.5) << 16) | (int(kl.g * 255.0 + 0.5) << 8) \
			| int(kl.b * 255.0 + 0.5)
		i0 += 1
	var bd := z1 - z0 + 3
	var bh := y1 - y0 + 3
	var bw := x1 - x0 + 3
	var groot := bw * bh * bd
	if groot <= 0 or groot > 16000000:
		push_error("bak: model te groot voor het raster (%d cellen)" % groot)
		return leeg
	var sy := bd
	var sx := bh * bd
	var bezet := PackedByteArray(); bezet.resize(groot)
	var kleur := PackedInt32Array(); kleur.resize(groot)
	var volg := PackedInt32Array(); volg.resize(n)
	var xyz := PackedInt32Array(); xyz.resize(n)
	var m := 0
	for j in n:
		var x := vx[j]; var y := vy[j]; var z := vz[j]
		var i := (x - x0 + 1) * sx + (y - y0 + 1) * sy + (z - z0 + 1)
		# a later voxel on the same spot overwrites the colour but not the place
		# in the paint order — exactly what a JS object keyed by position does
		kleur[i] = vk[j]
		if bezet[i] == 0:
			bezet[i] = 1
			volg[m] = i
			xyz[m] = ((x + 512) << 20) | ((y + 512) << 10) | (z + 512)
			m += 1
	# emit the visible faces in insertion order, then counting-sort on
	# d = x + y + z (a stable bucket sort: Array.prototype.sort is stable too)
	var px := PackedInt32Array(); px.resize(m)
	var py := PackedInt32Array(); py.resize(m)
	var ct := PackedInt32Array(); ct.resize(m)
	var cr := PackedInt32Array(); cr.resize(m)
	var cl := PackedInt32Array(); cl.resize(m)
	var fd := PackedInt32Array(); fd.resize(m)
	var dmin := x0 + y0 + z0
	var dspan := (x1 - x0) + (y1 - y0) + (z1 - z0) + 1
	var telling := PackedInt32Array(); telling.resize(dspan + 1)
	var nf := 0
	for j in m:
		var i := volg[j]
		var t := bezet[i + sy] == 0
		var r := bezet[i + sx] == 0
		var l := bezet[i + 1] == 0
		if not t and not r and not l:
			continue
		var p := xyz[j]
		var x := (p >> 20) - 512
		var y := ((p >> 10) & 1023) - 512
		var z := (p & 1023) - 512
		var rgb := kleur[i]
		px[nf] = (x - z) * S
		py[nf] = (x + z) - (y + 1) * HG
		ct[nf] = -1
		cr[nf] = -1
		cl[nf] = -1
		if t:
			ct[nf] = _tint(rgb, Vlak.TOP)
		if r:
			cr[nf] = _tint(rgb, Vlak.RECHTS)
		if l:
			cl[nf] = _tint(rgb, Vlak.LINKS)
		fd[nf] = x + y + z - dmin
		telling[fd[nf]] += 1
		nf += 1
	var start := PackedInt32Array(); start.resize(dspan + 1)
	var loop := 0
	for b in dspan + 1:
		start[b] = loop
		loop += telling[b]
	var uit := {"n": nf,
		"px": PackedInt32Array(), "py": PackedInt32Array(), "ct": PackedInt32Array(),
		"cr": PackedInt32Array(), "cl": PackedInt32Array()}
	var opx: PackedInt32Array = uit["px"]; opx.resize(nf)
	var opy: PackedInt32Array = uit["py"]; opy.resize(nf)
	var oct: PackedInt32Array = uit["ct"]; oct.resize(nf)
	var ocr: PackedInt32Array = uit["cr"]; ocr.resize(nf)
	var ocl: PackedInt32Array = uit["cl"]; ocl.resize(nf)
	for k in nf:
		var b := fd[k]
		var q := start[b]
		start[b] = q + 1
		opx[q] = px[k]; opy[q] = py[k]
		oct[q] = ct[k]; ocr[q] = cr[k]; ocl[q] = cl[k]
	uit["px"] = opx; uit["py"] = opy
	uit["ct"] = oct; uit["cr"] = ocr; uit["cl"] = ocl
	return uit

static func _doos(lijst: Dictionary) -> Array:
	var b := [1 << 30, -(1 << 30), 1 << 30, -(1 << 30)]
	var px: PackedInt32Array = lijst["px"]
	var py: PackedInt32Array = lijst["py"]
	for i in lijst["n"]:
		if px[i] - S < b[0]: b[0] = px[i] - S
		if px[i] + S > b[1]: b[1] = px[i] + S
		if py[i] < b[2]: b[2] = py[i]
		if py[i] + S + HG > b[3]: b[3] = py[i] + S + HG
	return b

static func _is_gloed(c: int) -> bool:
	return Palet.GLOEI.any(func(k): return c in [rgb(k), _licht(rgb(k), P_TOP), _donker(rgb(k), P_RECHTS), _donker(rgb(k), P_LINKS)])

## De kleur van een vlak: drie vlakke tinten.
static func _tint(kleur: int, vlak: int) -> int:
	var warm := Jaar.warm()                    # herfst: laag, warm licht op de zonkant
	var sl := (kleur << 3) | vlak | (4 if warm else 0)
	if _tint_cache.has(sl):
		return _tint_cache[sl]
	var uit := _licht(kleur, P_TOP) if vlak == Vlak.TOP \
		else (_donker(kleur, P_RECHTS) if vlak == Vlak.RECHTS else _donker(kleur, P_LINKS))
	if warm and vlak != Vlak.LINKS and not Palet.GLOEI.any(func(k): return rgb(k) == kleur):
		uit = _donker(uit, Jaar.LAAG[1 if vlak == Vlak.TOP else 2])
		if _is_gloed(uit): uit -= 0x0800        # toevallig precies de kleur van een lamp: dan zou dit blad 's avonds branden
	_tint_cache[sl] = uit
	return uit
