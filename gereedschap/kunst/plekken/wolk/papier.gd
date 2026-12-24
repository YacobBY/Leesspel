# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een wolk van brieven. Elke bol krijgt eerst een zachte schaduw op wat erachter ligt, dan een ronde vorm in lichte trappen, en dan schubben: honderden
## enveloppen, velletjes en adreskanten, elk in één tint, zodat je van ver een wolk ziet en van dichtbij de post.
##   schilder(maat, bollen, opties) -> Image      bollen: [x, y, straal], van achter naar voor; opties: gat [x, y, straal], zaad, rand (true)
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")

## Van licht naar schaduw: wit, en crème voor het papier dat ouder is.
const WIT := [Color("#FFFFFF"), Color("#FAFCFF"), Color("#F0F5FD"), Color("#E2EBF9"), Color("#D0DDF3"), Color("#BBCBE9"), Color("#A4B5DB")]
const CREME := [Color("#FFFEF8"), Color("#FFFAEC"), Color("#F9F1E2"), Color("#EDE5E0"), Color("#DAD6E3"), Color("#C2C4DF"), Color("#A9B2D6")]
const LIJN := Color("#8298CC")
const ZEGEL := [Color("#DE6F62"), Color("#DE6F62"), Color("#EDB952"), Color("#6A9CCF")]

static func _tint(rij: Array, t: float, x: int, y: int) -> Color:
	t += 0.12 if (x + y) & 1 else -0.12
	return rij[clampi(roundi(t), 0, rij.size() - 1)]

## Licht op een bol, 0 = wit, 6 = diep in de schaduw. Het licht komt van rechtsboven.
static func _licht(nx: float, ny: float) -> float:
	var d := clampf(0.62 * nx - 0.78 * ny, -1.0, 1.0)
	return 1.9 - 2.4 * d if d > 0.0 else 1.9 - 3.1 * d

static func schilder(maat: Vector2i, bollen: Array, o := {}) -> Image:
	var img := Image.create_empty(maat.x, maat.y, false, Image.FORMAT_RGBA8)
	var zaad: int = o.get("zaad", 1)
	var laag := 9999.0
	var hoog := -9999.0
	for q: Array in bollen:
		laag = minf(laag, q[1] - q[2])
		hoog = maxf(hoog, q[1] + q[2])
	for i in bollen.size():
		var q: Array = bollen[i]
		var r: float = q[2]
		var plat: float = q[3] if q.size() > 3 else 0.88
		var diep := lerpf(-0.3, 1.0, clampf((q[1] - laag) / maxf(1.0, hoog - laag), 0.0, 1.0))        # onderin blauwer
		_schaduw(img, q[0], q[1], r, plat)
		for y in range(maxi(0, floori(q[1] - r * plat)), mini(maat.y, ceili(q[1] + r * plat) + 1)):
			for x in range(maxi(0, floori(q[0] - r)), mini(maat.x, ceili(q[0] + r) + 1)):
				var n := Vector2((x + 0.5 - q[0]) / r, (y + 0.5 - q[1]) / (r * plat))
				if n.length_squared() > 1.0: continue
				img.set_pixel(x, y, _tint(WIT, _licht(n.x, n.y) + diep, x, y))
		_schubben(img, q, plat, diep, zaad + i * 37, float(o.get("maat", 1.0)))
	if o.has("gat") and o["gat"][2] > 1.0: _gat(img, o["gat"])
	if o.get("rand", true): _rand(img)
	return img

## De bol werpt een zachte schaduw op de bollen erachter: links en onder langs zijn rand het meest.
static func _schaduw(img: Image, cx: float, cy: float, r: float, plat: float) -> void:
	for y in range(maxi(0, floori(cy - r * plat - 6)), mini(img.get_height(), ceili(cy + r * plat + 3))):
		for x in range(maxi(0, floori(cx - r - 7)), mini(img.get_width(), ceili(cx + r + 5))):
			var k := img.get_pixel(x, y)
			if k.a < 1.0: continue
			var af := Vector2(x + 1.5 - cx, (y + 0.5 - cy) / plat).length() - r
			if af < -1.0 or af > 6.0: continue
			if af > 2.5 and (x + y) & 1: continue
			img.set_pixel(x, y, k * Color(0.86, 0.90, 0.965) if af < 3.0 else k * Color(0.93, 0.95, 0.985))

static func _schubben(img: Image, q: Array, plat: float, diep: float, zaad: int, maat: float) -> void:
	var r: float = q[2]
	var n := int(r * r / 44.0 / (maat * maat))
	var rij: Array = []
	for i in n:
		var a := i * 2.39996 + zaad
		var s := sqrt((i + 0.5) / n) * 1.0
		rij.append([s * cos(a), s * sin(a), i])
	rij.sort_custom(func(a, b): return a[1] < b[1])
	for w: Array in rij:
		var h := Ruis.heel(w[2], zaad, 5)
		var s: float = Vector2(w[0], w[1]).length()
		var smal := lerpf(1.0, 0.62, s * s)
		var draai: float = (w[0] * 0.55 + (Ruis.punt(w[2], zaad, 6) - 0.5) * 0.75)
		var soort := h % 11
		if soort == 9 and h % 3 == 0: soort = 2
		var licht: float = _licht(w[0], w[1]) + diep + (Ruis.punt(w[2], zaad, 7) - 0.5) * 0.9
		var m := Vector2(q[0] + w[0] * r, q[1] + w[1] * r * plat)
		_stuk(img, m, Vector2(8.2, 5.6) * maat * Vector2(1.0, smal), draai, soort, licht, h >> 5, Vector4(q[0], q[1], r, r * plat))

## Eén stuk post. soort: 0 tot 5 envelop van achteren, 6 en 7 de adreskant met een postzegel, 8 een velletje, 9 een zegel erop, 10 alleen papier.
static func _stuk(img: Image, m: Vector2, half: Vector2, draai: float, soort: int, licht: float, h: int, bol := Vector4.ZERO) -> void:
	var rij: Array = CREME if h % 3 == 0 else WIT
	var cs := cos(draai)
	var sn := sin(draai)
	var r := ceili(half.length()) + 1
	for y in range(int(m.y) - r, int(m.y) + r + 1):
		for x in range(int(m.x) - r, int(m.x) + r + 1):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
			var d := Vector2(x + 0.5, y + 0.5) - m
			if bol.z > 0.0 and Vector2((x + 0.5 - bol.x) / (bol.z + 1.2), (y + 0.5 - bol.y) / (bol.w + 1.2)).length_squared() > 1.0: continue      # zo blijft hij rond
			var u := (d.x * cs + d.y * sn) / half.x
			var v := (-d.x * sn + d.y * cs) / half.y
			if absf(u) > 1.0 or absf(v) > 1.0: continue
			var t := licht
			var px := 1.0 / half.x
			var py := 1.0 / half.y
			if v > 1.0 - 1.15 * py or u < -1.0 + 1.1 * px: t += 1.7                 # onderrand en linkerrand
			elif v < -1.0 + 1.1 * py: t -= 0.7
			elif soort < 6 or soort == 9:
				if absf(v - (0.35 - absf(u) * 1.25)) < 0.75 * py: t += 1.15
				if soort == 9 and Vector2(d.x * cs + d.y * sn, -d.x * sn + d.y * cs - 1.0).length() < 1.75:
					var z: Color = ZEGEL[h % ZEGEL.size()]
					img.set_pixel(x, y, z.lerp(WIT[4], clampf((licht - 1.0) * 0.12, 0.0, 0.45)))
					continue
			elif soort < 8:
				if u > 1.0 - 4.4 * px and v < -1.0 + 4.4 * py and h % 6 == 0:
					var z: Color = [Palet.ROZE[2], Palet.BLAUW[2], Palet.MINT[2], Palet.GEEL[2]][(h >> 2) % 4]
					img.set_pixel(x, y, z.lerp(WIT[4], clampf((licht - 0.5) * 0.13, 0.1, 0.5)))
					continue
				if absf(v - 0.1) < 0.6 * py and u > -0.5 and u < 0.35: t += 0.9
			elif soort == 8 and absf(u) < 0.66 and (absf(v + 0.35) < 0.6 * py or absf(v - 0.2) < 0.6 * py): t += 0.8
			img.set_pixel(x, y, rij[clampi(roundi(t), 0, 6)])

## Een rond gat waar je doorheen kijkt: papier aan de binnenkant, boven in de schaduw.
static func _gat(img: Image, g: Array) -> void:
	for y in range(int(g[1] - g[2]) - 4, int(g[1] + g[2]) + 5):
		for x in range(int(g[0] - g[2]) - 5, int(g[0] + g[2]) + 6):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height() or img.get_pixel(x, y).a < 0.5: continue
			var a := Vector2(x + 0.5 - g[0], (y + 0.5 - g[1]) / 0.92)
			var hoek := a.angle()
			var d := a.length() + (Ruis.punt(int((hoek + PI) * 3.2), 3, 9) - 0.5) * 2.0
			var b := Vector2(a.x - 1.2, a.y - 3.2).length() + (Ruis.punt(int((hoek + PI) * 3.2), 5, 9) - 0.5) * 1.6
			if d < g[2] and b < g[2] - 1.6: img.set_pixel(x, y, Color(0, 0, 0, 0))
			elif d < g[2]: img.set_pixel(x, y, WIT[4 if a.y < -2.0 else 3] if int(hoek * 4.0) & 1 else WIT[5 if a.y < -2.0 else 4])
			elif d < g[2] + 2.2: img.set_pixel(x, y, WIT[0] if a.y > -3.0 else WIT[1])
			elif d < g[2] + 3.2: img.set_pixel(x, y, WIT[4])

static func _rand(img: Image) -> void:
	var bron := img.duplicate() as Image
	for y in img.get_height():
		for x in img.get_width():
			if bron.get_pixel(x, y).a > 0.0: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
				var p := Vector2i(x, y) + d
				if p.x < 0 or p.y < 0 or p.x >= img.get_width() or p.y >= img.get_height() or bron.get_pixelv(p).a <= 0.0: continue
				img.set_pixel(x, y, LIJN if d.y != 1 else Color("#A9BCE4"))
				break
