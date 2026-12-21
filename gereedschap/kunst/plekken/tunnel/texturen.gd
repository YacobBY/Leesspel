# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De grond van de tunnel: aangestampte aarde in lamplicht, met het spoor dat zich splitst. Alles per pixel; px telt vanaf voxel (0, 0, 0).
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["vloer"]

## Van lamplicht naar schemer.
const VLOER := [Color("#F1D9BB"), Color("#E3C3A9"), Color("#D2AD9C"), Color("#BE9891"), Color("#A78388"), Color("#8E6E7D"), Color("#745A70"), Color("#5B4762")]
const GRIND := [Color("#EBDACB"), Color("#DBC4BA"), Color("#C8AEAC"), Color("#B1979D"), Color("#967E8D"), Color("#7A657B"), Color("#5E4D67")]
const BIELS := [Color("#D9AE80"), Color("#C1946C"), Color("#A47A5F"), Color("#866253"), Color("#6B4E4D"), Color("#523D47")]
const STAAL := [Color("#FFF6E4"), Color("#D9D2DC"), Color("#A79EB2"), Color("#74698A")]

# --- het spoor, in voxels
const HOOFD_Z := 44.0            ## het grote spoor loopt langs x, uit de gemetselde boog
const HOOFD_EIND := 97.0
const TAK_X := 28.0              ## het zijspoor komt uit de houten poort en buigt mee
const TAK_R := 30.0
const TAK_M := Vector2(58, 14)
const WIJD := 6.0

## Lampen en gaten waar licht vandaan komt: pixel vanaf voxel 0, straal, hoeveel trappen lichter.
const LICHTPLEK := [[Vector2(-28, 138), 118.0, 3.1], [Vector2(70, 178), 74.0, 2.0], [Vector2(-88, 48), 46.0, 2.4], [Vector2(56, 34), 34.0, 1.2]]

static func _vox(px: Vector2, y := 0.0) -> Vector2:
	var s := px.y + y * 2.0
	return Vector2((s + px.x / 2.0) / 2.0, (s - px.x / 2.0) / 2.0)

## [opzij van het midden, hoe ver langs het spoor] voor het zijspoor; 99 = hier ligt het niet.
static func tak(q: Vector2) -> Vector2:
	if q.y < TAK_M.y: return Vector2(q.x - TAK_X, q.y)
	if q.x > TAK_M.x: return Vector2(99, 0)
	var d := q - TAK_M
	return Vector2(TAK_R - d.length(), TAK_M.y + TAK_R * atan2(d.y, -d.x))

static func hoofd(q: Vector2) -> Vector2:
	return Vector2(q.y - HOOFD_Z, q.x) if q.x < HOOFD_EIND else Vector2(99, 0)

static func _rail(q: Vector2) -> bool:
	return absf(absf(hoofd(q).x) - WIJD) < 0.62 or absf(absf(tak(q).x) - WIJD) < 0.62

static func _biels(q: Vector2) -> int:
	var h := hoofd(q)
	var t := tak(q)
	if absf(h.x) < 9.6 and fposmod(h.y + 2.0, 8.0) < 3.5: return 100 + floori((h.y + 2.0) / 8.0)
	if absf(t.x) < 9.2 and fposmod(t.y + 3.0, 7.8) < 3.3 and absf(h.x) > 9.0: return 200 + floori((t.y + 3.0) / 7.8)
	return 0

static func licht(px: Vector2) -> float:
	var t := 0.0
	for l in LICHTPLEK:
		var d: float = Vector2(px.x - l[0].x, (px.y - l[0].y) * 1.45).length() / l[1]
		t = maxf(t, (1.0 - d) * l[2])
	return t

static func kleur(_p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	var f := Vector2(px)
	var om := 0.24 if (px.x + px.y) % 2 else 0.0                                  # om en om: zachte overgangen
	var t := 5.0 - licht(f) * 1.35 + om
	var q := _vox(f)
	t = maxf(t, 1.75 + om)                                                        # het midden blijft een rustige plas licht
	# langs de muren is het donkerder, en naar voren ook
	t += clampf(1.0 - minf(q.x, q.y) / 6.0, 0.0, 1.0) * 1.3
	t += maxf(0.0, (px.y - 212) / 34.0)
	# --- rails: een voxel hoog, met een blinkende bovenkant
	if _rail(_vox(f, 1.0)): return _trap(STAAL, (t - 1.6) * 0.42)
	if _rail(_vox(f, 0.5)) or _rail(q): return _trap(BIELS, t * 0.6 + 2.6)
	var b := _biels(_vox(f, 0.5))
	if b > 0:
		var r := Ruis.punt(px.x >> 2, px.y, b)
		return _trap(BIELS, t * 0.72 - 0.9 + (0.8 if r < 0.2 else 0.0) + Ruis.punt(b, 2, 3) * 0.7)
	if _biels(q) > 0: return _trap(BIELS, t * 0.6 + 1.7)
	# --- grind tussen en naast de bielzen
	var rand := minf(absf(hoofd(q).x), absf(tak(q).x)) - 11.0 + (Ruis.wolk(px.x, px.y * 2.0, 13.0, 8) - 0.5) * 6.0
	if rand < 0.0: return _grind(px, t, zaad)
	# --- aangestampte aarde: grote rustige vlekken, hier en daar een steentje
	var v := Ruis.vlek(px.x, px.y * 2.1, 40.0, zaad + 2) - 0.5
	t += v * 1.1
	if rand < 1.6: t += 0.6
	if minf(q.x, q.y) > 8.0: t = minf(t, 5.9)
	var g := Ruis.heel(px.x >> 1, px.y, zaad + 3) % 330
	if g == 0: t -= 1.0
	elif g == 1: t += 1.1
	return _trap(VLOER, t)

static func _trap(rij: Array, t: float) -> Color:
	return rij[clampi(int(t), 0, rij.size() - 1)]

static func _grind(px: Vector2i, t: float, zaad: int) -> Color:
	# losse kiezels: ronde vlekjes van 3 tot 5 breed, elk met een licht kopje en een schaduwrandje
	var beste := 9.0
	var wie := 0
	var bij := Vector2.ZERO
	var kx := floori(px.x / 6.0)
	var ky := floori(px.y / 4.0)
	for i in range(-1, 2):
		for j in range(-1, 2):
			var h := Ruis.heel(kx + i, ky + j, zaad + 21)
			var d := Vector2(px.x - (kx + i) * 6 - 1 - h % 5, (px.y - (ky + j) * 4 - (h >> 5) % 4) * 1.5)
			if d.length() < beste:
				beste = d.length()
				wie = h
				bij = d
	var k := t * 0.78 - 0.1
	if beste > 3.1: k += 0.9
	else: k += ((wie >> 9) % 3) * 0.3 - (0.7 if bij.y < -0.5 and bij.x > -1.5 else 0.0)
	return _trap(GRIND, k)
