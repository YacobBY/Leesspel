# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## NAALD EN DRAAD: hoe een kledingstuk op een dier komt en er als losse laag weer af.
##
## Elk aankleedbaar dier (kleren/dieren/<dier>.gd) erft van zijn gewone tekening in kern/gast/ en roept `trek_aan` op twee momenten: als zijn lijf er
## staat en als zijn kop er staat. Daar bouwt kleren/stukken.gd het stuk uit dezelfde gladde vormen als het dier zelf. Oren, poten en staart zitten
## er dus vanzelf voor of achter. Het verschil met het blote dier is de laag:
##   pixels van de stof                     dekkend
##   vacht die er schaduw van krijgt        doorzichtig paars, zodat die ook goed valt op een ander stuk dat er al ligt
## Een andere kleur is dezelfde laag met andere verf: `verf` geeft de lijst van kleur naar kleur, het spel verft bij het laden.
const Art := preload("res://kern/art.gd")
const Stukken := preload("res://kleren/stukken.gd")
const Lijst := preload("res://kleren/lijst.gd")

const SCHADUW := Vector3(66, 48, 82)       ## kleur van een schaduw op de vacht
const BIJ := 3                             ## zover van de stof kijken we naar schaduw

## Zet dit stuk klaar; "" = bloot.
static func kies(d, stuk: String, kleur := 0) -> void:
	d.aan = stuk
	d.stofkl = Lijst.verf(stuk, kleur, d.id) if stuk != "" else []
	d.stof = {}
	d.streep = {}
	d.stempels = {}

## `deel`: "lijf" of "kop". `m`: de maten van dit dier in deze houding, zie stukken.gd.
static func trek_aan(d, deel: String, m: Dictionary) -> void:
	if d.aan == "" or (deel == "kop") != (Lijst.STUKKEN[d.aan]["soort"] in ["hoofd", "gezicht"]): return
	var n: int = d._vorm.size()
	var v: int = d._vlek.size()
	var was: Transform3D = d._T
	Stukken.bouw(d, d.aan, d.stofkl, m)
	d._T = was
	for i in range(n, d._vorm.size()): d.stof[d._vorm[i]["g"]] = true
	for i in range(v, d._vlek.size()):
		if not d.stof.has(d._vlek[i][3]): d.streep[d._vlek[i][2]] = true          # verf op de vacht: een riem, een band
	d.verfd = [n, v]

## Onthoudt bij wat er per pixel te zien is of het stof is.
static func kijk(d, z: Dictionary) -> Dictionary:
	var nr := {}
	for q: Dictionary in d._vorm: if not nr.has(q["g"]): nr[q["g"]] = nr.size()
	var ja := {}
	for g in d.stof: ja[nr[g]] = true
	var eigen := PackedByteArray()
	eigen.resize(z["gr"].size())
	for i in eigen.size():
		if z["gr"][i] >= 0 and (ja.has(z["gr"][i]) or d.streep.has(z["kl"][i])): eigen[i] = 1
	z["eigen"] = eigen
	return z

## Een pixel van een stuk dat los getekend wordt (bril, sproet), in de coordinaten van _gezicht().
static func stempel(d, img: Image, z: Dictionary, o: Vector2i, spiegel: bool, punt: Vector3, rijen: Array, kl: Dictionary, vrij := false, schuif := Vector2i.ZERO) -> void:
	var p: Vector3 = d._naar(punt, 0)
	var m := Vector2i(floori(-p.x if spiegel else p.x), floori(p.y)) - o
	for j in rijen.size():
		var b := (rijen[j] as String).length()
		for i in b:
			if rijen[j][i] == ".": continue
			var u := i - b / 2 + schuif.x
			var q := m + Vector2i(-u if spiegel else u, j - rijen.size() / 2 + schuif.y)
			if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
			var zx := q.x - 2
			if spiegel: zx = z["b"] - 1 - zx
			var binnen: bool = zx >= 0 and zx < z["b"] and q.y >= 2 and q.y - 2 < z["h"]
			var zi: int = (q.y - 2) * z["b"] + zx
			if binnen and z["gr"][zi] >= 0:
				if z["t"][zi] > p.z + 1.6: continue
			elif not vrij: continue
			var c: Color = kl[rijen[j][i]]
			if c.a < 1.0:                            # glas: wat eronder zit blijft te zien, en donkere ogen blijven donker
				var was := img.get_pixelv(q)
				c = was.lerp(Color(c, 1.0), c.a if was.get_luminance() > 0.45 else c.a * 0.15)
			img.set_pixelv(q, c)
			d.stempels[q + o] = true

## De laag van dit stuk: wat er anders is dan bij het blote dier. `nieuw` en `bloot` zijn platen, `z` is wat kijk() gaf. null = niets te zien.
static func laag(d, nieuw: Art.Plaat, bloot: Art.Plaat, z: Dictionary, spiegel: bool) -> Art.Plaat:
	var b := nieuw.img.get_width()
	var h := nieuw.img.get_height()
	var n := nieuw.img.get_data()
	var o := bloot.img.get_data()
	var ob := bloot.img.get_width()
	var oh := bloot.img.get_height()
	var x0: int = z["x0"] if not spiegel else -int(z["x0"]) - z["b"]
	var stof := PackedByteArray()                    # 1 = stof, 2 = vacht, 0 = rand of lucht
	stof.resize(b * h)
	for y in h:
		for x in b:
			var a := Vector2i(x + nieuw.dx, y + nieuw.dy)
			var zx := a.x - x0
			if spiegel: zx = z["b"] - 1 - zx
			var zy: int = a.y - z["y0"]
			if d.stempels.has(a): stof[y * b + x] = 1
			elif zx >= 0 and zx < z["b"] and zy >= 0 and zy < z["h"]:
				var i: int = zy * z["b"] + zx
				if z["gr"][i] >= 0: stof[y * b + x] = 1 if z["eigen"][i] else 2
	var uit := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var iets := false
	for y in h:
		for x in b:
			var i := y * b + x
			if n[i * 4 + 3] == 0: continue
			var ox := x + nieuw.dx - bloot.dx
			var oy := y + nieuw.dy - bloot.dy
			var c := Color8(n[i * 4], n[i * 4 + 1], n[i * 4 + 2])
			var was := Color(0, 0, 0, 0)
			if ox >= 0 and oy >= 0 and ox < ob and oy < oh and o[(oy * ob + ox) * 4 + 3] > 0:
				var j := (oy * ob + ox) * 4
				was = Color8(o[j], o[j + 1], o[j + 2])
			if stof[i] != 1:
				if was == c or not _bij(stof, x, y, b, h, 1 if stof[i] == 0 else BIJ): continue
				if was.a > 0.0:
					var s := _schaduw(was, c)
					if s.a <= 0.0: continue
					c = s
			uit.set_pixel(x, y, c)
			iets = true
	if not iets: return null
	var r := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(r), nieuw.dx + r.position.x, nieuw.dy + r.position.y)

static func _bij(stof: PackedByteArray, x: int, y: int, b: int, h: int, n: int) -> bool:
	for v in range(maxi(0, y - n), mini(h, y + n + 1)):
		for u in range(maxi(0, x - n), mini(b, x + n + 1)): if stof[v * b + u] == 1: return true
	return false

## Donkerder geworden vacht als doorzichtig paars; lichter geworden vacht telt niet.
static func _schaduw(was: Color, nu: Color) -> Color:
	var a := Vector3(was.r8, was.g8, was.b8)
	var v := a - SCHADUW
	var deel := (a - Vector3(nu.r8, nu.g8, nu.b8)).dot(v) / maxf(v.length_squared(), 1.0)
	deel = roundf(clampf(deel, 0.0, 0.7) * 20.0) / 20.0
	return Color(Color8(int(SCHADUW.x), int(SCHADUW.y), int(SCHADUW.z)), deel) if deel > 0.0 else Color(0, 0, 0, 0)

## {kleur: kleur} (rgb als getal) van de laag in kleur 0 naar dezelfde laag in een andere kleur. Beide lagen hebben dezelfde pixels.
static func verf(uit: Dictionary, van: Art.Plaat, naar: Art.Plaat) -> int:
	var fout := 0
	if van.img.get_size() != naar.img.get_size(): return -1
	var a := van.img.get_data()
	var b := naar.img.get_data()
	for i in range(0, a.size(), 4):
		if a[i + 3] != 255: continue
		var k := a[i] << 16 | a[i + 1] << 8 | a[i + 2]
		var w := b[i] << 16 | b[i + 1] << 8 | b[i + 2]
		if not uit.has(k): uit[k] = {}
		uit[k][w] = uit[k].get(w, 0) + 1
		if uit[k].size() > 1: fout += 1
	return fout
