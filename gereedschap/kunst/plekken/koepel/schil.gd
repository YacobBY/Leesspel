# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De schil van de koepel: de ronde wand, het tandwiel eromheen waar het dak op draait, de ribben die boven bij elkaar komen, de spleet, en de ronde vloer. Per pixel een kijklijn
## (1, 1, 1) langs een cilinder en een halve ellipsoide; de dichtste helft is weggelaten. Alles staat om het midden van de vloer (M, in pixels), in voxels.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := Vector2(135, 250)
const R := 62.0                  ## straal van de vloer
const H := 30.0                  ## zo hoog is de wand
const RY := 82.0                 ## en zoveel hoger het dak
const RIB := 15.0                ## graden tussen twee ribben
const SPLEET := 28.0             ## de richting van de spleet: graden rechts van recht achter
const WIJD := 11.0                ## halve breedte van de spleet
const DEUR := -38.5
const HONING := [Color("#F8DFA8"), Color("#EDC88A"), Color("#DBAC6E"), Color("#C38F59"), Color("#A4734C"), Color("#845A47"), Color("#674847"), Color("#503A46"), Color("#3E3046"), Color("#312942")]
const KOPER := [Color("#FFEDB8"), Color("#FBD07E"), Color("#E9AE58"), Color("#C98A44"), Color("#9C6638"), Color("#74492F")]
## [plek om het midden, bereik, kracht]: de hanglamp boven de vloer, de lamp op tafel, de lantaarn bij de deur, een beetje van achter de kijker
const LAMPEN := [[Vector3(16, 34, 22), 34.0, 1.05], [Vector3(24, 26, -34), 26.0, 0.62], [Vector3(-46, 28, -4), 24.0, 0.72], [Vector3(-22, 20, -34), 24.0, 0.42], [Vector3(49, 7, 1), 15.0, 0.75]]
## zachte schaduw op de vloer: [x, y, rx, ry, hoeveel] in pixels
const SCHADUW := [[132, 220, 50, 20, 0.34], [82, 236, 30, 12, 0.24], [58, 190, 24, 9, 0.22], [34, 282, 26, 10, 0.24], [248, 248, 28, 12, 0.26], [238, 196, 30, 10, 0.22]]

enum {BUITEN, VLOER, WAND, DAK, VOOR}

## Wat je op pixel (px, py) ziet: [soort, plek (Vector3), normaal naar binnen, hoe dicht bij de rand 0..1]
static func kijk(px: float, py: float) -> Array:
	var s := py + 0.5 - M.y
	var d := (px + 0.5 - M.x) / 2.0
	var x := (s + d) / 2.0
	var z := (s - d) / 2.0
	var rr := x * x + z * z
	var rand := Vector2((px - M.x) / 175.4, (py - (M.y - 2.0 * H)) / 186.0).length()
	if rr <= R * R: return [VLOER, Vector3(x, 0, z), Vector3.UP, rand]
	var bb := x + z
	var q := bb * bb - 2.0 * (rr - R * R)
	if q > 0.0:
		var t := (-bb - sqrt(q)) / 2.0
		if bb > 0.0: return [VOOR, Vector3(x + t, t, z + t), Vector3.ZERO, rand]
		if t <= H: return [WAND, Vector3(x + t, t, z + t), Vector3(-(x + t), 0, -(z + t)).normalized(), rand]
	elif bb > 0.0: return [VOOR, Vector3(x, 0, z), Vector3.ZERO, rand]
	var a := 2.0 / (R * R) + 1.0 / (RY * RY)
	var b := bb / (R * R) - H / (RY * RY)
	var c := rr / (R * R) + H * H / (RY * RY) - 1.0
	var w := b * b - a * c
	if w < 0.0 or rand > 0.995: return [BUITEN, Vector3.ZERO, Vector3.ZERO, rand]
	var t := (-b - sqrt(w)) / a
	var p := Vector3(x + t, t, z + t)
	return [DAK, p, -Vector3(p.x / (R * R), (p.y - H) / (RY * RY), p.z / (R * R)).normalized(), rand]

static func hoek(p: Vector3) -> float: return rad_to_deg(atan2((p.x - p.z), -(p.x + p.z)))       ## 0 = recht achter, rechts is plus

static func pix(p: Vector3) -> Vector2i: return Vector2i(roundi(M.x + (p.x - p.z) * 2.0), roundi(M.y + p.x + p.z - 2.0 * p.y))

## De plek op de wand: `g` graden, `y` hoog.
static func wand(g: float, y: float, r := R) -> Vector3:
	var a := deg_to_rad(g)
	var rechts := Vector3(1, 0, -1) / sqrt(2.0)
	var achter := Vector3(-1, 0, -1) / sqrt(2.0)
	return (rechts * sin(a) + achter * cos(a)) * r + Vector3(0, y, 0)

static func licht(p: Vector3, n: Vector3) -> float:
	var l := 0.10
	for q: Array in LAMPEN:
		var v: Vector3 = q[0] - p
		var a := v.length()
		l += q[2] * maxf(0.12, n.dot(v / a) * 0.75 + 0.25) / (1.0 + pow(a / q[1], 2.0))
	return l

## De lampjes onder het tandwiel: elk een vlek licht op het hout erachter.
const BOLLEN := [-15.5, 0.0, 15.0, 30.0]
const BOLHOOG := H - 9.0
static func _bij_lampje(p: Vector3) -> float:
	var l := 0.0
	for g: float in BOLLEN: l += 0.36 * exp(-pow(p.distance_to(wand(g, BOLHOOG)) / 8.0, 2.0))
	return l

static func tint(rij: Array, l: float, x: int, y: int) -> Color:
	var f: float = (1.0 - clampf(l, 0.0, 0.999)) * rij.size()
	var k := int(f)
	if f - k > (0.76 if (x + y) % 2 else 0.48): k += 1
	return rij[clampi(k, 0, rij.size() - 1)]

## Langs de spleet: x = dwars, y = hoe ver van de as (onder nul: voorbij de top)
static func _langs(p: Vector3) -> Vector2:
	var rho := Vector2(p.x, p.z).length()
	var a := deg_to_rad(hoek(p) - SPLEET)
	return Vector2(rho * sin(a), rho * cos(a))

static func teken(e) -> void:
	for y in e.h:
		for x in e.b:
			var q := kijk(x, y)
			e.punt(x, y, _kleur(q, x, y))
			e._laag[y * e.b + x] = 3 if q[0] == VLOER else 4
	_deur(e)
	_wandkastjes(e)

static func _kleur(q: Array, x: int, y: int) -> Color:
	var p: Vector3 = q[1]
	match int(q[0]):
		VLOER: return _vloer(p, x, y)
		WAND: return _wand(p, q[2], x, y)
		DAK: return _dak(p, q[2], q[3], x, y)
		VOOR: return _voor(x, y)
	return _buiten(q[3], x, y)

static func _buiten(rand: float, x: int, y: int) -> Color:
	if rand < 1.022: return tint(HONING, 0.44 - absf(rand - 1.008) * 12.0, x, y)
	if rand < 1.03: return KOPER[3] if rand < 1.026 else KOPER[4]
	if rand < 1.036: return Color("#241F3A")
	# de dichte helft van het dak, in het donker: alleen de ribben
	var a := atan2(x - 135.0, 190.0 - y)
	return Color("#3A3150") if absf(sin(a * 11.0)) < 0.10 else (Color("#2C2544") if (y + x / 9) % 9 else Color("#262039"))

static func _dak(p: Vector3, n: Vector3, rand: float, x: int, y: int) -> Color:
	if rand > 0.965: return tint(HONING, 0.52 - (rand - 0.965) * 6.0, x, y) if rand < 0.985 else KOPER[2 if rand < 0.99 else 4]
	var rho := Vector2(p.x, p.z).length()
	var g := hoek(p)
	var l := licht(p, n) + _bij_lampje(p)
	if rho < 9.0:                                                        # de ring waar alle ribben op uitkomen
		if rho > 6.6: return KOPER[2] if n.x > -0.05 else KOPER[3]
		return KOPER[4] if rho > 5.6 else tint(HONING, 0.26, x, y)
	var ribnr := roundf(g / RIB - 0.5) + 0.5
	var af := absf(sin(deg_to_rad(g - ribnr * RIB))) * rho
	var dik := 1.7 if rho > 24.0 else 1.1
	if af < dik:
		var zij := signf(g - ribnr * RIB)
		return tint(HONING, l + (0.20 if zij > 0 else 0.10), x, y)
	if af < dik + 0.9 and g < ribnr * RIB: return tint(HONING, l - 0.18, x, y)
	# latten: rijen die naar boven toe smaller worden
	var e := asin(clampf((p.y - H) / RY, 0.0, 1.0)) * 15.0
	var lat := e - floorf(e)
	var nr := int(e)
	var vak := int(floorf(g / RIB))
	l += (Ruis.punt(nr, vak, 5) - 0.5) * 0.07
	if lat < 0.13: l -= 0.13
	if nr in [5, 10] : l += 0.13 if lat > 0.16 else 0.0                    # twee hoepels rondom
	return tint(HONING, l, x, y)

static func _wand(p: Vector3, n: Vector3, x: int, y: int) -> Color:
	var g := hoek(p)
	var l := licht(p, n) + _bij_lampje(p)
	var boog := deg_to_rad(g) * R
	if p.y > H - 4.5:                                                     # het grote tandwiel rondom: daar draait het dak op
		var u := p.y - (H - 4.5)
		if u < 1.8 and fposmod(boog, 4.0) > 2.2: return tint(HONING, l - 0.30, x, y)
		if u > 4.0: return KOPER[4]
		return tint(KOPER, 0.35 + l * 0.55 + (0.12 if u > 3.0 else 0.0), x, y)
	if p.y > H - 6.0: l -= 0.22
	if p.y < 2.6: return tint(HONING, l - (0.10 if p.y < 1.9 else -0.12), x, y)          # de plint
	var ribnr := roundf(g / RIB - 0.5) + 0.5
	var af := (g - ribnr * RIB) * PI / 180.0 * R
	if absf(af) < 1.7: return tint(HONING, l + (0.18 if af > -0.6 else 0.06), x, y)
	if af > -2.6 and af < 0.0: l -= 0.16
	var plank := fposmod(boog, 5.4)
	if p.y < 11.6 and p.y > 10.2: return tint(HONING, l + 0.14, x, y)                      # een lijst op borsthoogte
	if p.y <= 10.2: l -= 0.10                                                              # lambrisering, iets donkerder
	if plank < 0.7: l -= 0.13
	l += (Ruis.punt(int(floorf(boog / 5.4)), 1 if p.y > 11.0 else 2, 3) - 0.5) * 0.08
	return tint(HONING, l, x, y)

static func _vloer(p: Vector3, x: int, y: int) -> Color:
	var l := licht(p, Vector3.UP) * 0.92 + 0.10
	for q: Array in SCHADUW:
		var a := Vector2((x - q[0]) / float(q[2]), (y - q[1]) / float(q[3])).length()
		if a < 1.0: l -= q[4] * minf(1.0, (1.0 - a) * 2.2)
	var rho := Vector2(p.x, p.z).length()
	if rho > R - 1.6: return tint(KOPER, 0.30 + l * 0.5, x, y)
	if rho > R - 4.0: return tint(HONING, l - 0.20, x, y)
	# een ring van koper in de vloer, met streepjes als op een klok: zo weet Tuur hoe ver het dak gedraaid is
	var g := hoek(p)
	if absf(rho - 47.0) < 0.75: return tint(KOPER, 0.30 + l * 0.55, x, y)
	if rho < 46.3 and rho > (42.6 if absf(fposmod(g + 3.0, 30.0) - 3.0) < 1.3 else 44.4) and absf(fposmod(g + 1.0, 6.0) - 1.0) < 0.62: return tint(KOPER, 0.22 + l * 0.5, x, y)
	# planken in de lengte, met naden en af en toe een spijker
	var rij := int(floorf(p.z / 6.0))
	var naad := fposmod(p.z, 6.0)
	var kop := fposmod(p.x + Ruis.punt(rij, 1, 7) * 40.0, 34.0)
	var nr := int(floorf((p.x + Ruis.punt(rij, 1, 7) * 40.0) / 34.0))
	l += (Ruis.punt(rij, nr, 9) - 0.5) * 0.08
	if naad < 0.7 or kop < 0.6: l -= 0.15
	elif (kop < 2.4 and kop > 1.6 or kop > 32.4 and kop < 33.2) and (absf(naad - 1.8) < 0.45 or absf(naad - 5.0) < 0.45): l -= 0.17
	elif Ruis.vlek(p.x * 0.35, p.z * 2.2, 3.0, 4) > 0.72: l -= 0.05
	return tint(HONING, l, x, y)

## Onder de rand van de vloer: een tweede tandwiel, en dan het donker van de toren.
static func _voor(x: int, y: int) -> Color:
	var d := (x + 0.5 - M.x) / 2.0
	var rand := M.y + sqrt(maxf(0.0, 2.0 * R * R - d * d))
	var u := y - rand
	var a := rad_to_deg(asin(clampf(d / (R * sqrt(2.0)), -1.0, 1.0)))
	var l := 0.62 - absf(x - 150.0) / 330.0
	if u < 2.0: return tint(KOPER, l + 0.25, x, y)
	if u < 7.0: return tint(HONING, l - 0.10 - u * 0.02, x, y)
	if u < 9.0: return HONING[8]
	if u < 14.0 or u < 18.0 and fposmod(a, 5.0) < 2.9: return tint(KOPER, l - (0.0 if u < 11.0 else 0.22), x, y)
	return HONING[9].lerp(Color("#1F1A33"), clampf((u - 14.0) / 20.0, 0.0, 1.0)) if (x + y) % 2 or u > 26.0 else HONING[9]

# ------------------------------------------------------------------ de deur, en wat er aan de wand hangt

static func _elk(e, g0: float, half: float, y0: float, y1: float, f: Callable) -> void:
	var a := pix(wand(g0, y1))
	var c := pix(wand(g0, y0))
	for y in range(a.y - 40, c.y + 40):
		for x in range(a.x - 60, a.x + 60):
			if x < 0 or y < 0 or x >= e.b or y >= e.h: continue
			var q := kijk(x, y)
			if q[0] != WAND: continue
			var u := deg_to_rad(hoek(q[1]) - g0) * R
			if absf(u) > half or q[1].y < y0 or q[1].y > y1: continue
			var k = f.call(u, q[1].y, x, y)
			if k != null: e.punt(x, y, k)

static func _deur(e) -> void:
	_elk(e, DEUR, 12.0, 0.0, 29.5, func(u: float, v: float, x: int, y: int):
		var boog := func(w: float, t: float) -> float: return maxf(absf(u) / w, Vector2(u / w, maxf(0.0, v - (t - w)) / w).length())
		var buiten: float = boog.call(10.6, 28.0)
		var binnen: float = boog.call(8.4, 25.6)
		if buiten > 1.0: return null
		if binnen > 1.0: return tint(HONING, 0.80 - (0.16 if u < 0 else 0.0) - (0.2 if buiten > 0.95 else 0.0), x, y)
		if binnen > 0.93: return HONING[7]
		if u > 5.4: return [Color("#2C3568"), Color("#374379"), Color("#465489")][clampi(int((24.0 - v) / 8.0), 0, 2)] if v > 2.2 else HONING[5]      # op een kier: buiten is het nacht
		if u > 4.6: return Palet.BLAUW[0]
		if Vector2(u + 1.4, v - 18.0).length() < 3.1: return Color("#FFF6D8") if Vector2(u + 2.2, v - 18.8).length() < 0.8 else Color("#2C3568")
		if Vector2(u + 1.4, v - 18.0).length() < 4.2: return KOPER[2]
		if absf(v - 5.0) < 0.9 or absf(v - 12.0) < 0.9: return KOPER[3]
		if Vector2(u - 3.0, v - 10.0).length() < 1.1: return KOPER[1]
		return Palet.BLAUW[4] if fposmod(u + 8.4, 3.4) < 0.7 else Palet.BLAUW[3])

static func _wandkastjes(e) -> void:
	# rollen sterrenkaart in een rek, en een kaart met een sterrenbeeld (tussen de spook en de kijker)
	_elk(e, 40.0, 9.0, 13.0, 24.0, func(u: float, v: float, x: int, y: int):
		if absf(u) > 8.2 or v < 13.6 or v > 23.6: return HONING[3] if v > 23.0 or absf(u) > 8.2 else HONING[5]
		return null)

# ------------------------------------------------------------------ de spleet

const NACHT := [Color("#1F2652"), Color("#262E60"), Color("#2F3A70"), Color("#3D4A84"), Color("#50609A")]
const WARM := [Color("#4A4684"), Color("#7C659F"), Color("#B884AE"), Color("#E9A095"), Color("#F9BE86"), Color("#FFDC9A")]
const DAG := [Color("#8CC6EE"), Color("#9FD1F1"), Color("#B4DDF4"), Color("#CAE8F4"), Color("#F1F3E2")]
const STERREN := [[150, 30, 1], [168, 44, 0], [160, 26, 0], [181, 38, 1], [190, 56, 0], [176, 58, 0], [201, 50, 2], [196, 72, 1], [208, 66, 0], [214, 82, 1], [220, 72, 0], [206, 92, 0], [226, 96, 2], [216, 106, 0], [234, 108, 0], [224, 116, 1], [138, 22, 0], [186, 48, 0], [203, 80, 0], [231, 86, 0]]

## p: licht "nacht" "warm" "dag"; fonkel 0..2
static func spleet(p := {}) -> Art.Plaat:
	var hier := Vector2i(195, 70)                                        # het voetpunt, in pixels van de plaat
	var img := Image.create_empty(270, 150, false, Image.FORMAT_RGBA8)
	var soort: String = p.get("licht", "nacht")
	var lucht: Array = {"nacht": NACHT, "warm": WARM, "dag": DAG}[soort]
	var open := {}
	for y in 150:
		for x in range(90, 270):
			var q := kijk(x, y)
			if q[0] != DAK or q[3] > 0.985: continue
			var w := _langs(q[1])
			if q[1].y < H + 2.5 or w.y < -11.0: continue
			var a := absf(w.x)
			var onder: bool = q[1].y < H + 6.0
			var top: bool = w.y < -8.0
			if a < WIJD and not onder and not top:
				if w.x > WIJD - 1.6: img.set_pixel(x, y, HONING[7] if soort == "nacht" else HONING[5])        # de dikte van het dak
				else:
					img.set_pixel(x, y, tint(lucht, 1.0 - clampf((y - 14.0) / (118.0 if soort == "nacht" else 84.0), 0.0, 0.999), x, y))
					open[Vector2i(x, y)] = true
			elif a < WIJD + 2.4: img.set_pixel(x, y, KOPER[1] if w.x < 0 and a > WIJD + 1.0 else (KOPER[2] if a > WIJD + 0.9 else KOPER[4]))
			elif a < WIJD + 6.5 and not top:                                       # de twee luiken, opengeschoven
				var e := asin(clampf((q[1].y - H) / RY, 0.0, 1.0)) * 15.0
				var l := licht(q[1], q[2]) + 0.14
				var k := tint(HONING, l + 0.14 - (0.16 if e - floorf(e) < 0.16 else 0.0), x, y)
				if a > WIJD + 5.6: k = tint(HONING, l - 0.24, x, y)
				img.set_pixel(x, y, k)
	var zet := func(x: int, y: int, k: Color) -> void: if open.has(Vector2i(x, y)): img.set_pixel(x, y, k)
	if soort != "dag":
		for q in STERREN.size():
			var s: Array = STERREN[q]
			if soort == "warm" and s[1] > 74: continue
			var f: int = (q + int(p.get("fonkel", 0))) % 3
			zet.call(s[0], s[1], Color("#FFF6D8"))
			if s[2] > 0 and f != 2: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: zet.call(s[0] + d.x, s[1] + d.y, Color("#FFE9B0") if s[2] == 2 or f == 0 else Color("#8E95C8"))
			if s[2] == 2 and f == 0: for d: Vector2i in [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]: zet.call(s[0] + d.x, s[1] + d.y, Color("#A9A8D6"))
	else:
		for q in [[196, 66, 12], [206, 62, 9], [214, 68, 10], [160, 34, 8], [168, 31, 7]]:
			for y in range(-7, 3): for x in range(-14, 15): if Vector2(x / float(q[2]), (y - 2) / (q[2] * 0.62)).length() < 1.0: zet.call(q[0] + x, q[1] + y, Color("#FFFDF6") if y < 0 else Color("#E5EEF7"))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - hier.x, r.position.y - hier.y)

## Een ster die dichterbij komt en naar binnen kijkt: 0 niets, 1 en 2 nog ver, 3 vlakbij met een snoetje, 4 hij knipoogt. Een eigen ding voor de spleet, dan kan het bij elk licht.
static func ster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(33, 33, false, Image.FORMAT_RGBA8)
	var maat: float = [0.0, 0.34, 0.66, 1.0, 1.0][k]
	for y in 33:
		for x in 33:
			var q := Vector2(x - 16.0, y - 15.0)
			var z := q.length()
			var a := atan2(q.x, -q.y)
			var straal := (10.2 + 3.6 * cos(a * 5.0)) * maat
			if z >= straal: continue
			img.set_pixel(x, y, Color("#C98A44") if z > straal - 1.1 else (Color("#FFF6CC") if q.x - q.y > 3.0 * maat else (Color("#FFE48A") if q.x - q.y > -6.0 * maat else Color("#FBD073"))))
	if k >= 3:
		var oog := Color("#4A3F47")
		for s: int in [-4, 4]:
			if k == 4 and s > 0: for i: Vector2i in [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0)]: img.set_pixel(16 + s + i.x, 15 + i.y, oog)
			else: for i in 6: img.set_pixel(16 + s - i % 2, 14 + i / 2, oog)
			for i in 2: img.set_pixel(16 + s + signi(s) * (2 + i) - (1 if s < 0 else 0), 18, Color("#F3A9BA"))
		for i: Vector2i in [Vector2i(-2, 18), Vector2i(-1, 19), Vector2i(0, 19), Vector2i(1, 18)]: img.set_pixel(16 + i.x, i.y, oog)
	return Art.Plaat.new(img, -16, -15)
