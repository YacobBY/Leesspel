# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Modellen die in aflevering 3 op meer dan een plek komen: borden en kaartjes met glinsterende streepjes, sneeuw op maat, het hoopje dat sneeuw puft.
const M := preload("res://erbij/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const S: Array = Palet.SNEEUW
const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const OOG := Color("#4A3F47")

static func leeg_beeld(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func bol(img: Image, cx: float, cy: float, rx: float, ry: float, rij: Array) -> void:
	for y in range(floori(cy - ry), ceili(cy + ry) + 1):
		for x in range(floori(cx - rx), ceili(cx + rx) + 1):
			var q := Vector2((x - cx) / rx, (y - cy) / ry)
			if q.length() > 1.0: continue
			var l := q.x * 0.5 - q.y
			stip(img, x, y, rij[0] if l > -0.15 else (rij[1] if l > -0.75 else rij[2]))

## Een donker randje van een pixel om alles wat er staat, zoals om alles in het spel.
static func omlijn(img: Image, k: Color) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height() and img.get_pixelv(q).a > 0.5:
					uit.set_pixel(x, y, k)
					break
	return uit

## Streepjes (woorden) op een vlak dat naar +x kijkt (`kant` "x": rechts in beeld loopt het omhoog) of naar +z ("z": rechts loopt het omlaag).
## rijen: [[x px, y px vanaf het midden, lengte], ...]; elk derde stukje glinstert. Geeft een Plaat met hetzelfde voetpunt; (mx, my) = het midden.
static func woorden(kant: String, mx: int, my: int, rijen: Array, k: Color, dik := 2, glans := 0) -> Art.Plaat:
	var img := leeg_beeld(90, 90)
	for r: Array in rijen:
		for i in int(r[2]):
			var x: int = r[0] + i
			var y: int = r[1] + (-floori(x / 2.0) if kant == "x" else floori(x / 2.0))
			var licht := posmod(i * 5 + int(r[1]) * 3 + glans * 4, 13)
			for d in dik: stip(img, 45 + x, 45 + y + d, Palet.GEEL[0] if licht == 0 and d == 0 else (Palet.GEEL[3] if licht in [1, 12] else k))
	return Art.Plaat.new(img, mx - 45, my - 45)

## Een kaartje dat ergens aan hangt, plat in beeld en een tikje scheef (naar links of rechts), met een punaise en twee regels.
static func kaartje(p := {}) -> Art.Plaat:
	var b: int = p.get("b", 13)
	var h: int = p.get("h", 10)
	var kant: int = 1 if p.get("kant", "x") == "z" else -1
	var img := leeg_beeld(b + 2, h + b / 2 + 4)
	for x in b:
		var o := (x / 2 if kant > 0 else (b - 1 - x) / 2) + 2
		for y in h:
			var k: Color = WIT[0]
			if y == h - 1 or (x == b - 1 and kant < 0) or (x == 0 and kant > 0): k = WIT[2]
			if y in [3, 6] and x > 1 and x < b - (2 if y == 3 else 4): k = Palet.GEEL[3] if (x * 3 + y) % 7 == 0 else Palet.LILA[4]
			img.set_pixel(x + 1, y + o, k)
	img = omlijn(img, HOUT[5])
	var m := 1 + b / 2
	for q in [[0, 0], [1, 0], [0, 1], [1, 1]]: stip(img, m + q[0], 1 + b / 4 + q[1], Palet.ROOD[2] if q[1] == 0 else Palet.ROOD[3])
	return Art.Plaat.new(img, -b / 2 - 1, -h - b / 4)

## Een kiezel van een krasje: een poot en een hart.
static func krasje(k: Color) -> Art.Plaat:
	return Teken.vel(["a.a.a", ".aaa.", ".aaa.", ".....", ".a.a.", ".aaa.", "..a.."], {"a": k}, -2, -7)

## Een bult sneeuw om op iets te leggen (voxels): rx, rz, hoog, zaad.
static func bult(v: Array, cx: float, y0: int, cz: float, rx: float, rz: float, hoog: float, zaad := 1) -> void:
	for x in range(floori(cx - rx), ceili(cx + rx) + 1):
		for z in range(floori(cz - rz), ceili(cz + rz) + 1):
			var d := Vector2((x - cx) / rx, (z - cz) / rz).length() + (Ruis.vlek(x, z, 4.0, zaad) - 0.5) * 0.3
			if d > 1.0: continue
			var h := maxi(1, roundi((1.0 - d * d) * hoog))
			for y in range(maxi(0, h - 3), h): v.append({"x": x, "y": y0 + y, "z": z, "k": S[0 if y == h - 1 else 1]})

## Het hoopje dat een wolkje sneeuw puft: beeld 0 tot 2, als los plaatje over het hoopje heen (zelfde voetpunt). met: Plaat of voxels van het hoopje zelf.
static func pufwolk(k: int) -> Art.Plaat:
	return Teken.vel([["...ss...", "..swws..", ".swwwws.", "..wwww..", "...ww..."], ["...ssss...", ".sswwwwss.", "swwwwwwwws", "swwwswwwws", ".wwwwwwww.", "...s..s...", "..w....w.."],
		["w...ss...w", "..s....s..", ".w..ww..s.", "s........w", "..w....s..", "w...s....s"]][k], {"w": S[0], "s": S[4]}, -5, [-20, -27, -32][k])

## Het wolkje van Vries: hangt boven de plek waar het altijd sneeuwt, met vlokken eronder. beeld 0 tot 2 (een lus), b breed, val = zoveel px vallen ze, zaad.
static func sneeuwwolk(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var b: int = p.get("b", 34)
	var val: int = p.get("val", 40)
	var img := leeg_beeld(b + 8, 20 + val)
	for q: Array in [[0.18, 11, 0.16, 5], [0.38, 8, 0.20, 7], [0.62, 9, 0.20, 6], [0.82, 12, 0.15, 4.4]]:
		bol(img, 4 + b * q[0], q[1] + (1 if k == 1 else 0), b * q[2], q[3], [Color("#FFFFFF"), Color("#EEF3FA"), Color("#CFDAEC")])
	for x in range(6, b + 2): for y in range(12, 15): if img.get_pixel(x, y).a > 0.5 or y < 14: stip(img, x, y, Color("#DCE5F2") if y > 12 else Color("#EEF3FA"))
	img = omlijn(img, Color("#8FA3C8"))
	for i in val / 3:
		var x := 6 + Ruis.heel(i, 1, 5) % (b - 4)
		var y := 17 + posmod(Ruis.heel(i, 2, 5) % val + k * val / 3, val)
		stip(img, x, y, S[0])
		if i % 3 == 0: for d in [[1, 0], [0, 1], [1, 1]]: stip(img, x + d[0], y + d[1], S[1] if d[0] else S[2])
	return Art.Plaat.new(img, -b / 2 - 4, 0)

## Alleen wat er in `nieuw` anders is dan in `oud` (zelfde voetpunt): een laag die over het oude heen past.
static func verschil(oud: Art.Plaat, nieuw: Art.Plaat) -> Art.Plaat:
	var img: Image = nieuw.img.duplicate()
	img.convert(Image.FORMAT_RGBA8)
	var r := Rect2i(Vector2i.ZERO, oud.img.get_size())
	for y in img.get_height():
		for x in img.get_width():
			var q := Vector2i(x + nieuw.dx - oud.dx, y + nieuw.dy - oud.dy)
			if r.has_point(q) and oud.img.get_pixelv(q) == img.get_pixel(x, y): img.set_pixel(x, y, Color(0, 0, 0, 0))
	return snij(Art.Plaat.new(img, nieuw.dx, nieuw.dy))

static func snij(p: Art.Plaat) -> Art.Plaat:
	var r := p.img.get_used_rect()
	return Art.Plaat.new(p.img.get_region(r), p.dx + r.position.x, p.dy + r.position.y)
