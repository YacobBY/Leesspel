# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Tekenvel voor de portretten: ronde vormen van achteren naar voren, in de drie tinten van de pixelstijl (boven licht,
## van voren gewoon, links en onder lila schaduw), met een omlijning van een pixel. Elke pixel onthoudt zijn eigen kleur en zijn
## tint; een vlek of trui verandert alleen de kleur, zodat het licht blijft kloppen. Midden = x 44 (tussen pixel 43 en 44).
const Art := preload("res://kern/art.gd")
const B := 88
const H := 97
const LICHT := 0
const GEWOON := 1
const SCHADUW := 2
const VLAK := 3                              ## geen tint: ogen, mond, tekening

var kl := PackedInt32Array()
var toon := PackedByteArray()
var dy := 0.0                                ## alles hierna zoveel lager (de kop beweegt mee met het gevoel)

func _init() -> void:
	kl.resize(B * H)
	kl.fill(-1)
	toon.resize(B * H)

func leeg(x: int, y: int) -> bool:
	return x < 0 or y < 0 or x >= B or y >= H or kl[y * B + x] < 0

## Bolle vorm (superellips). `o`: e = hoekigheid (2 = ovaal, 3.5 = kussen), hoek = graden gedraaid (rechtsom),
## rand = 0..1 donker lijntje binnen de vorm, zodat hij loskomt van wat erachter zit, val = schaduw die hij naar beneden gooit,
## op = alleen waar al iets staat, toon = vaste tint, plat = minder licht en schaduw, yvan / ytot = afgesneden.
func bol(cx: float, cy: float, rx: float, ry: float, kleur: Color, o := {}) -> void:
	cy += dy
	var e: float = o.get("e", 2.3)
	var a := deg_to_rad(float(o.get("hoek", 0.0)))
	var ca := cos(a)
	var sa := sin(a)
	var m := maxf(rx, ry) * (1.0 if a == 0.0 else 1.05) + 1.0
	var mx := rx + 1.0 if a == 0.0 else m
	var my := ry + 1.0 if a == 0.0 else m
	var plat: float = o.get("plat", 0.0)
	_vul(floori(cx - mx), ceili(cx + mx), floori(cy - my), ceili(cy + my), kleur, o, func(px: float, py: float):
		var ux := px - cx
		var uy := py - cy
		var u := (ux * ca + uy * sa) / rx
		var v := (-ux * sa + uy * ca) / ry
		var d := pow(absf(u), e) + pow(absf(v), e)
		if d > 1.0: return -1
		var nx := signf(u) * pow(absf(u), e - 1.0) / rx
		var ny := signf(v) * pow(absf(v), e - 1.0) / ry
		var gx := nx * ca - ny * sa
		var gy := nx * sa + ny * ca
		var l := sqrt(gx * gx + gy * gy)
		var s := pow(d, 1.0 - 1.0 / e)       # 0 in het midden, 1 aan de rand
		return tint(gx / maxf(l, 1e-6) * s, gy / maxf(l, 1e-6) * s, plat))

## Licht van rechtsboven.
static func tint(nx: float, ny: float, plat := 0.0) -> int:
	var l := nx * 0.42 - ny * 0.9
	if l > 0.5 + plat: return LICHT
	if l < -0.62 - plat or nx < -0.8 - plat: return SCHADUW
	return GEWOON

## Veelhoek met gladde hoeken: punten [[x, y], ...]. Zelfde opties; de tint komt van de afstand tot de randen (rond = hoe breed).
func hoeken(punten: Array, kleur: Color, o := {}) -> void:
	var p := PackedVector2Array()
	for q in punten: p.append(Vector2(q[0], q[1] + dy))
	for _i in int(o.get("glad", 0)): p = _slijp(p)
	var x0 := 999.0
	var x1 := -999.0
	var y0 := 999.0
	var y1 := -999.0
	for q in p:
		x0 = minf(x0, q.x); x1 = maxf(x1, q.x); y0 = minf(y0, q.y); y1 = maxf(y1, q.y)
	var rond: float = o.get("rond", 4.0)
	var plat: float = o.get("plat", 0.0)
	_vul(floori(x0), ceili(x1), floori(y0), ceili(y1), kleur, o, func(px: float, py: float):
		var w := Vector2(px, py)
		if not Geometry2D.is_point_in_polygon(w, p): return -1
		var n := Vector2.ZERO
		for i in p.size():
			var a := p[i]
			var b := p[(i + 1) % p.size()]
			var af := w.distance_to(Geometry2D.get_closest_point_to_segment(w, a, b))
			if af < rond:
				var r := (w - Geometry2D.get_closest_point_to_segment(w, a, b)) * -1.0
				if r.length() > 0.01: n += r.normalized() * (1.0 - af / rond)
		if n.length() > 1.0: n = n.normalized()
		return tint(n.x, n.y, plat))

func _slijp(p: PackedVector2Array) -> PackedVector2Array:
	var uit := PackedVector2Array()
	for i in p.size():
		var a := p[i]
		var b := p[(i + 1) % p.size()]
		uit.append(a.lerp(b, 0.25))
		uit.append(a.lerp(b, 0.75))
	return uit

func _vul(x0: int, x1: int, y0: int, y1: int, kleur: Color, o: Dictionary, wat: Callable) -> void:
	var rgb := Art.rgb(kleur)
	var op: bool = o.get("op", false)
	var vast: int = o.get("toon", -1)
	var rand: float = o.get("rand", 0.0)
	var val: int = o.get("val", 0)
	var yvan: float = o.get("yvan", -999.0)
	var ytot: float = o.get("ytot", 999.0)
	x0 = maxi(x0, 0); x1 = mini(x1, B - 1)
	y0 = maxi(y0, 0); y1 = mini(y1, H - 1)
	if x1 < x0 or y1 < y0: return
	var b := x1 - x0 + 1
	var h := y1 - y0 + 1
	var t := PackedInt32Array()
	t.resize(b * h)
	t.fill(-1)
	for y in h:
		var py := y + y0 + 0.5
		if py - dy < yvan or py - dy > ytot: continue
		for x in b:
			if op and kl[(y + y0) * B + x + x0] < 0: continue
			t[y * b + x] = wat.call(x + x0 + 0.5, py)
	if val > 0:
		for y in h:
			for x in b:
				if t[y * b + x] < 0: continue
				for s in range(1, val + 1):
					var yy := y + y0 + s
					var xx := x + x0
					if yy >= H: break
					if y + s < h and t[(y + s) * b + x] >= 0: break
					var i := yy * B + xx
					if kl[i] >= 0 and toon[i] != VLAK: toon[i] = SCHADUW
	var donker := Art._donker(rgb, 1.0 - 0.3 * rand)
	for y in h:
		for x in b:
			var q := t[y * b + x]
			if q < 0: continue
			var i := (y + y0) * B + x + x0
			var c := rgb
			if rand > 0.0:
				var open_ := x == 0 or x == b - 1 or y == 0 or y == h - 1 or t[y * b + x - 1] < 0 or t[y * b + x + 1] < 0 or t[(y - 1) * b + x] < 0 or t[(y + 1) * b + x] < 0
				if open_: c = donker
			kl[i] = c
			if vast >= 0: toon[i] = vast
			elif op and o.get("houd", true): pass
			else: toon[i] = q

# ------------------------------------------------------------------ tekening in pixels

## Een pixel met een vaste kleur. `op` = alleen waar al iets staat.
func px(x: int, y: int, c: Color, op := true) -> void:
	if x < 0 or y < 0 or x >= B or y >= H: return
	var i := y * B + x
	if op and kl[i] < 0: return
	kl[i] = Art.rgb(c)
	toon[i] = VLAK

## Gevulde ovaal van vaste kleur.
func stip(cx: float, cy: float, rx: float, ry: float, c: Color, van := -99.0, tot := 99.0) -> void:
	cy += dy
	for y in range(floori(cy - ry), ceili(cy + ry)):
		if y + 0.5 - cy < van or y + 0.5 - cy > tot: continue
		for x in range(floori(cx - rx), ceili(cx + rx)):
			var ux := (x + 0.5 - cx) / rx
			var uy := (y + 0.5 - cy) / ry
			if ux * ux + uy * uy <= 1.02: px(x, y, c)

## Lijn van punt naar punt, `dik` pixels hoog.
func lijn(x0: float, y0: float, x1: float, y1: float, c: Color, dik := 1, op := true) -> void:
	var n := maxi(1, ceili(maxf(absf(x1 - x0), absf(y1 - y0))))
	for i in n + 1:
		var t := float(i) / n
		for d in dik: px(floori(lerpf(x0, x1, t)), floori(lerpf(y0, y1, t) + dy) + d, c, op)

## Boogje over 2 * half breed: `bol` > 0 is een bergje, < 0 een kommetje (lach).
func boog(cx: float, cy: float, half_: float, bol_: float, c: Color, dik := 1) -> void:
	cy += dy
	var vorig := 999
	for x in range(floori(cx - half_), ceili(cx + half_)):
		var t := (x + 0.5 - cx) / half_
		var y := roundi(cy - bol_ * (1.0 - t * t))
		for d in dik: px(x, y + d, c)
		if vorig != 999 and absi(vorig - y) > 1:
			for q in range(mini(vorig, y) + 1, maxi(vorig, y)): px(x if (y > vorig) == (t > 0.0) else x - 1, q, c)
		vorig = y

## Zet de tint van alles binnen een ovaal (schaduw onder een hoed, blos).
func maak_toon(cx: float, cy: float, rx: float, ry: float, t: int) -> void:
	cy += dy
	for y in range(maxi(0, floori(cy - ry)), mini(H, ceili(cy + ry))):
		for x in range(maxi(0, floori(cx - rx)), mini(B, ceili(cx + rx))):
			var ux := (x + 0.5 - cx) / rx
			var uy := (y + 0.5 - cy) / ry
			if ux * ux + uy * uy <= 1.0 and kl[y * B + x] >= 0 and toon[y * B + x] != VLAK: toon[y * B + x] = t

## Alles klaar: tinten, lichtrandje boven een schaduw niet nodig, en de omlijning.
func beeld() -> Image:
	var data := PackedByteArray()
	data.resize(B * H * 4)
	for y in H:
		for x in B:
			var i := y * B + x
			var c := kl[i]
			if c >= 0:
				match toon[i]:
					LICHT: c = Art._licht(c, Art.P_TOP + 0.06)
					GEWOON: c = Art._donker(c, Art.P_RECHTS)
					SCHADUW: c = Art._donker(c, Art.P_LINKS)
			else:
				var b := -1
				if y + 1 < H and kl[i + B] >= 0: b = kl[i + B]
				elif y > 0 and kl[i - B] >= 0: b = kl[i - B]
				elif x + 1 < B and kl[i + 1] >= 0: b = kl[i + 1]
				elif x > 0 and kl[i - 1] >= 0: b = kl[i - 1]
				if b < 0: continue
				c = Art._donker(b, Art.P_OMLIJN)
			var o := i * 4
			data[o] = c >> 16 & 255
			data[o + 1] = c >> 8 & 255
			data[o + 2] = c & 255
			data[o + 3] = 255
	return Image.create_from_data(B, H, false, Image.FORMAT_RGBA8, data)
