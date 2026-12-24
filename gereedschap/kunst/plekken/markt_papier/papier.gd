# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles van papier: een losse brief (als plat velletje in de ruimte, met twee halve assen in pixels), een duin van brieven, en natte pap.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const WIT: Array = Palet.WITHOUT
const LIJN := Color("#8E7F8B")
const INKT := Color("#8593B8")
const DIEP := Color("#8D83B4")                           ## schaduw op papier: lila, geen grijs
## soort: [klep, vlak, vouw]
const SOORT := {
	"wit": [Color("#FFFDF6"), Color("#F5EFE4"), Color("#CBC2C2")], "room": [Color("#FFF6E6"), Color("#F9EAD2"), Color("#DEC5A6")],
	"bruin": [Color("#E2C094"), Color("#D0A87A"), Color("#B98F62")], "blauw": [Color("#D9ECFA"), Color("#B5D8F2"), Color("#6A9CCF")],
	"roze": [Color("#FFE6EA"), Color("#FBCBD5"), Color("#E0879E")], "geel": [Color("#FFF6CC"), Color("#FFE9A0"), Color("#EDB952")],
	"mint": [Color("#E2F6EA"), Color("#C2E8D6"), Color("#7ABCA6")], "lucht": [Color("#FFFDF6"), Color("#FFFDF6"), Color("#CBC2C2")],
	"zegel": [Color("#FFFDF6"), Color("#F5EFE4"), Color("#CBC2C2")], "kaart": [Color("#FFFDF6"), Color("#FFFDF6"), Color("#CBC2C2")], "adres": [Color("#FFFDF6"), Color("#FFF9EE"), Color("#CBC2C2")]}
const MENGSEL := ["wit", "wit", "zegel", "room", "wit", "wit", "bruin", "room", "wit", "zegel", "blauw", "wit", "adres", "room", "wit", "roze", "zegel", "wit", "lucht", "room", "wit", "geel"]

static func leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
static func stip(img: Image, x: int, y: int, k: Color) -> void: if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)
static func soort(i: int, zaad := 1) -> String: return MENGSEL[Ruis.heel(i, 17, zaad) % MENGSEL.size()]

## Een velletje met midden c; u = van het midden naar het korte eind, v = van het midden naar de voorste lange kant (pixels). licht: -1 donker .. 1 licht.
static func vel(img: Image, c: Vector2, u: Vector2, v: Vector2, wat := "wit", licht := 0.0) -> void:
	var det := u.x * v.y - u.y * v.x
	if absf(det) < 2.0: return
	var s: Array = SOORT[wat]
	var bx := absf(u.x) + absf(v.x)
	var by := absf(u.y) + absf(v.y)
	var lu := u.length()
	var lv := absf(det) / lu
	var in_ := func(x: int, y: int) -> Vector2:
		var d := Vector2(x + 0.5, y + 0.5) - c
		return Vector2((d.x * v.y - d.y * v.x) / det, (u.x * d.y - u.y * d.x) / det)
	for y in range(floori(c.y - by), ceili(c.y + by) + 1):
		for x in range(floori(c.x - bx), ceili(c.x + bx) + 1):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
			var q: Vector2 = in_.call(x, y)
			if absf(q.x) > 1.0 or absf(q.y) > 1.0: continue
			var k: Color = s[1]
			var a := absf(q.x)
			match wat:
				"lucht":
					if 1.0 - a < 1.7 / lu or 1.0 - absf(q.y) < 1.5 / lv:
						var n := posmod(int((q.x * lu + q.y * lv + 90.0) / 2.0), 4)
						k = [Palet.ROOD[2], WIT[0], Palet.BLAUW[3], WIT[0]][n]
					elif q.y > 0.0 and a < 0.55 and int(q.y * lv) % 3 == 1: k = INKT
				"adres":
					if q.x > 0.42 and q.x < 0.86 and q.y < -0.15 and q.y > -0.8: k = Palet.ROOD[1] if q.x < 0.66 else Palet.ROOD[2]
					elif q.y > -0.35 and q.x < 0.4 and q.x > -0.75 and posmod(int(q.y * lv + 40.0), 3) == 1: k = INKT
				"kaart":
					if 1.0 - a > 1.4 / lu and 1.0 - absf(q.y) > 1.2 / lv:
						k = Palet.BLAUW[1] if q.y < 0.1 + 0.25 * sin(q.x * 4.0) else Palet.GRAS[2]
						if Vector2((q.x - 0.4) * lu, (q.y + 0.4) * lv).length() < 1.8: k = Palet.GEEL[2]
				_:
					var f := 0.22 - a * 1.22
					if q.y < f: k = s[0]
					if absf(q.y - f) * lv < 0.62: k = s[2]
					if wat == "zegel" and Vector2(q.x * lu, (q.y - 0.2) * lv).length() < 2.0: k = Palet.ROOD[2] if q.x < 0.0 else Palet.ROOD[1]
			if licht < 0.0: k = k.lerp(DIEP, minf(0.62, -licht * 0.62))
			elif licht > 0.0: k = k.lerp(Color("#FFFEFA"), minf(0.5, licht * 0.5))
			var onder: Vector2 = in_.call(x, y + 1)
			var links: Vector2 = in_.call(x - 1, y)
			if absf(onder.x) > 1.0 or absf(onder.y) > 1.0: k = LIJN.lerp(k, 0.12)
			elif absf(links.x) > 1.0 or absf(links.y) > 1.0: k = LIJN.lerp(k, 0.42)
			img.set_pixel(x, y, k)

## Plat op de grond: hoek in radialen, lang in voxels.
static func plat(img: Image, x: float, y: float, hoek: float, lang := 8.0, wat := "wit", licht := 0.0, schaduw := true) -> void:
	var u := Vector2(cos(hoek), sin(hoek)) * lang / 2.0
	var v := Vector2(-sin(hoek), cos(hoek)) * lang * 0.34
	var p := func(q: Vector2) -> Vector2: return Vector2((q.x - q.y) * 2.0, q.x + q.y)
	var a: Vector2 = p.call(u)
	var c: Vector2 = p.call(v)
	if schaduw:
		var det := a.x * c.y - a.y * c.x
		for yy in range(floori(y - lang), ceili(y + lang) + 2):
			for xx in range(floori(x - lang * 2), ceili(x + lang * 2) + 1):
				var d := Vector2(xx + 1.5, yy - 0.5) - Vector2(x, y)
				if absf((d.x * c.y - d.y * c.x) / det) <= 1.0 and absf((a.x * d.y - a.y * d.x) / det) <= 1.0:
					if xx >= 0 and yy >= 0 and xx < img.get_width() and yy < img.get_height() and img.get_pixel(xx, yy).a < 0.3: img.set_pixel(xx, yy, Color(0.28, 0.24, 0.50, 0.30))
	vel(img, Vector2(x, y), a, c if c.y > 0 else -c, wat, licht)

## Een duin: midden van de voet (mx, my), halve maten rx en ry in pixels, h hoog. o: zaad, aantal, lang (px), van/tot (-1 achter .. 1 voor), leun (opzij), plat (0..1).
static func duin(img: Image, mx: float, my: float, rx: float, ry: float, h: float, o := {}) -> void:
	var zaad: int = o.get("zaad", 1)
	var n: int = o.get("aantal", int(rx * (ry + h) / float(o.get("dun", 34.0))))
	var lang: float = o.get("lang", 11.6)
	var van: float = o.get("van", -0.9)
	var tot: float = o.get("tot", 0.98)
	var leun: float = o.get("leun", 0.0)
	var op := func(a: float, b: float) -> Vector2:
		var r := minf(1.0, a * a + b * b)
		var bobbel := 1.0 + (Ruis.vlek(a * 60.0 + zaad * 70.0, b * 60.0 + 200.0, 26.0, zaad) - 0.5) * 0.5
		return Vector2(mx + a * rx + leun * (1.0 - r) * h, my + b * ry - h * pow(1.0 - r, 0.85) * bobbel)
	var kleur := func(a: float, b: float) -> float: return clampf(a * 0.95 - b * 0.42 + 0.02, -0.95, 0.85)
	# de onderlaag, zodat er nergens een gat zit
	var nb := int(ry + h) * 2
	for j in nb + 1:
		var b := lerpf(van, tot, float(j) / nb)
		var w := sqrt(maxf(0.0, 1.0 - b * b))
		var na := int(rx * 2.4 * w)
		for i in na + 1:
			var a := lerpf(-w, w, float(i) / maxi(1, na))
			var p: Vector2 = op.call(a, b)
			var l: float = kleur.call(a, b)
			stip(img, roundi(p.x), roundi(p.y), WIT[2].lerp(DIEP, clampf(0.35 - l * 0.4, 0.05, 0.6)))
	var lijst: Array = []
	for i in n:
		var b := lerpf(van, tot * 0.97, Ruis.punt(i, 3, zaad))
		var w := sqrt(maxf(0.0, 1.0 - b * b)) * 0.93
		lijst.append([b, lerpf(-w, w, Ruis.punt(i, 11, zaad)), i])
	lijst.sort_custom(func(p, q): return p[0] < q[0] if p[0] != q[0] else p[2] < q[2])
	for q: Array in lijst:
		var b: float = q[0]
		var a: float = q[1]
		var i: int = q[2]
		var e := 0.05
		var p: Vector2 = op.call(a, b)
		var ta: Vector2 = (op.call(a + e, b) - op.call(a - e, b)) / (2.0 * e) / rx
		var tb: Vector2 = (op.call(a, b + e) - op.call(a, b - e)) / (2.0 * e) / ry * 0.5
		var hk := (Ruis.punt(i, 23, zaad) - 0.5) * 1.5
		var m := lang * (0.8 + 0.4 * Ruis.punt(i, 29, zaad))
		var u := ta * cos(hk) + tb * sin(hk) * 0.6
		var v := tb * cos(hk) - ta * sin(hk) * 0.6
		u = u.normalized() * clampf(u.length() * m, m * 0.72, m * 1.15)
		v = v.normalized() * clampf(v.length() * m * 0.7, m * 0.48, m * 0.62)
		if absf(u.normalized().cross(v.normalized())) < 0.72: v = (Vector2(-u.y, u.x).normalized() * 0.85 + v.normalized() * 0.3).normalized() * v.length()
		vel(img, p, u, v if v.y > 0 else -v, soort(i, zaad), kleur.call(a, b) + (Ruis.punt(i, 31, zaad) - 0.5) * 0.35)

static func omlijn(img: Image, sterk := 0.62) -> void:
	var bron: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if bron.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := bron.get_pixelv(q)
				if c.a < 0.6: continue
				img.set_pixel(x, y, Color(c.r * sterk, c.g * sterk, c.b * (sterk + 0.06)))
				break
