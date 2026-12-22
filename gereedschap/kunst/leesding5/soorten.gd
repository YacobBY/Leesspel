# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De leesdingen van aflevering 5; onderdelen/leesding.gd roept ze aan (zelfde afspraken: elke functie geeft [penseel, tekstvlak]).
##   pot         de blauwe buik van de theepot in het moeras, met tuit en oor, koperen banden en een licht schildje voor de twee regels
##   brief_nat   een nat geworden brief: gegolfd, blauwe vlekken waar de inkt uitliep, druppels, en een zegel die half losliet
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const B := 252
const PAPIER := [Color("#FFFDF6"), Color("#FFF8E8"), Color("#F9EAD2"), Color("#E6D3B8"), Color("#CDB599")]
const NAT := [Color("#FBFCF8"), Color("#F1F5F3"), Color("#DDE6E8"), Color("#C0CDD6"), Color("#98A9BA")]
const KOPER := [Color("#FFE0BC"), Color("#F9C48E"), Color("#F0AA69"), Color("#DB8A5E"), Color("#B06A50")]

## De halve breedte van de buik op hoogte u (0 = boven, 1 = onder).
static func _buik(u: float) -> float: return 80.0 + 35.0 * sqrt(1.0 - pow(absf(2.0 * clampf(u, 0.0, 1.0) - 1.0), 6.0))

static func pot(h: int, n: int) -> Array:
	var bl: Array = Palet.BLAUW
	var t := Penseel.new(B, h + 66)
	var y0 := 16.0
	var y1 := h + 62.0
	var m := (y0 + y1) / 2.0
	# het oor rechts en de tuit links, allebei half achter de buik
	t.ring(232, m - 2, 18.6, minf(34.0, (y1 - y0) * 0.36), 7.0, bl, {"toon": 2})
	t.vh([[22, m + 18], [22, m - 8], [12, m - 20], [8, m - 32], [0.6, m - 31], [2, m - 14], [8, m + 4]], bl, {"toon": 2})
	t.st([[0.8, m - 32.4], [8.6, m - 33.6]], 4.0, KOPER, {"toon": 2})
	# de deksel met zijn knop
	t.ov(126, 6.4, 8.0, 5.6, KOPER, {"toon": 2, "bol": true})
	t.vh([[62, y0 + 3], [74, y0 - 4], [98, y0 - 7], [154, y0 - 7], [178, y0 - 4], [190, y0 + 3]], bl, {"toon": 1})
	# de buik
	var links: Array = []
	var rechts: Array = []
	for i in 61:
		var u := 0.5 - cos(PI * i / 60.0) * 0.5
		links.append([126 - _buik(u), lerpf(y0, y1, u)])
		rechts.push_front([126 + _buik(u), lerpf(y0, y1, u)])
	t.vh(links + rechts, bl, {"toon": 2})
	t.verf(Rect2i(8, int(y0) + 1, 236, int(y1 - y0) - 1), func(x: int, y: int, k: Color):
		if k != bl[2]: return k
		var u: float = (x + 0.5 - 126.0) / _buik((y - y0) / (y1 - y0))
		if absf(u) > 0.99: return k
		var a := asin(clampf(u, -1.0, 1.0)) * 13.0 + 40.0                      # de banen glazuur lopen om de pot heen
		var c: Color = bl[2].lerp(bl[1], 0.75 if floori(a) % 2 else 0.35)
		if fposmod(a, 1.0) < 0.10: c = bl[2].lerp(bl[3], 0.35)
		return c.lerp(bl[0], 0.45) if u > 0.80 and u < 0.90 else (c.lerp(bl[3], 0.35) if u < -0.88 else c))
	for q in [[y0 + 7.0, 5.0], [y1 - 6.4, 5.0]]:
		var half := _buik((q[0] - y0) / (y1 - y0)) - 0.6
		t.st([[126 - half + 2, q[0]], [126 + half - 2, q[0]]], q[1], KOPER, {"toon": 2, "lijn": false})
		t.st([[126 - half + 1, q[0] + 2.6], [126 + half - 1, q[0] + 2.6]], 1.2, [KOPER[4]], {"lijn": false})
	# het schildje: wit glazuur met een blauw geschilderd randje
	var x0 := 23.0
	var x1 := 229.0
	t.bk(x0 - 3, y0 + 14, x1 + 3, y1 - 13, Palet.WITHOUT, {"rond": 13, "toon": 1})
	t.bk(x0 - 0.6, y0 + 16.4, x1 + 0.6, y1 - 15.4, [bl[3]], {"rond": 11.4, "lijn": false})
	t.bk(x0 + 0.8, y0 + 17.8, x1 - 0.8, y1 - 16.8, [PAPIER[1]], {"rond": 10.4, "lijn": false})
	t.verf(Rect2i(int(x0), int(y0) + 17, int(x1 - x0), 9), func(x: int, y: int, k: Color): return PAPIER[2] if k == PAPIER[1] and y < y0 + 19 else k)
	t.st([[232, y0 + 26], [233, y0 + 40]], 1.8, [bl[0]], {"lijn": false, "op": true})
	# geschilderde citroenen: een schijf en een bloesem in twee hoeken
	_citroen(t, 22, y0 + 15.4, 10.6)
	_bloesem(t, 37, y0 + 11.4)
	_blad(t, 14.4, y0 + 29.6, 112.0)
	_citroen(t, 226, y1 - 18, 9.6)
	_bloesem(t, 211, y1 - 13.4)
	_blad(t, 233.6, y1 - 31, -64.0)
	# thee die langs de buik liep
	for q in [[66, 9.0], [71, 5.0], [186, 7.0]]:
		t.st([[q[0], y1 - 12], [q[0], y1 - 12 + q[1]]], 2.4, [Color("#C6D681")], {"lijn": false, "op": true})
		t.ov(q[0], y1 - 11.4 + q[1], 1.9, 2.2, [Color("#B7C96E")], {"lijn": false, "op": true})
	return [t, [25, int(y0) + 20, 202, h]]

static func _citroen(t: Penseel, x: float, y: float, r: float) -> void:
	t.ov(x, y, r, r, Palet.GEEL, {"toon": 2})
	t.ov(x, y, r - 1.8, r - 1.8, [Palet.WITHOUT[0]], {"lijn": false})
	for i in 7:
		var a := TAU * i / 7.0 + 0.2
		var b := a + TAU / 7.0
		var q := Vector2(cos((a + b) / 2.0), sin((a + b) / 2.0)) * 1.3
		t.vh([[x + q.x, y + q.y], [x + q.x + cos(a + 0.12) * (r - 4.0), y + q.y + sin(a + 0.12) * (r - 4.0)], [x + q.x * 1.3 + cos((a + b) / 2.0) * (r - 3.6), y + q.y * 1.3 + sin((a + b) / 2.0) * (r - 3.6)], [x + q.x + cos(b - 0.12) * (r - 4.0), y + q.y + sin(b - 0.12) * (r - 4.0)]], [Palet.GEEL[2]], {"lijn": false})

static func _bloesem(t: Penseel, x: float, y: float) -> void:
	for i in 5:
		var a := TAU * i / 5.0 - PI / 2.0
		t.ov(x + cos(a) * 3.8, y + sin(a) * 3.8, 2.9, 2.9, Palet.WITHOUT, {"toon": 0})
	t.ov(x, y, 2.1, 2.1, [Palet.GEEL[2]], {"lijn": false})

static func _blad(t: Penseel, x: float, y: float, hoek: float) -> void:
	t.ov(x, y, 7.0, 3.0, Palet.LOOF, {"toon": 3, "hoek": hoek})
	var a := deg_to_rad(hoek)
	t.st([[x - cos(a) * 5, y - sin(a) * 5], [x + cos(a) * 5, y + sin(a) * 5]], 1.0, [Palet.LOOF[1]], {"op": true, "lijn": false})

static func brief_nat(h: int, n: int) -> Array:
	var t := Penseel.new(B, h + 44)
	var y1 := h + 31.0
	var golf := func(x: float, z: float) -> float: return sin(x / 252.0 * TAU * 2.2 + z) * 2.2 + sin(x / 252.0 * TAU * 5.0 + z * 2.0) * 0.8
	for laag in [[5.0, 3.0, 4], [3.0, 0.0, 1]]:                # het vel is krom getrokken
		var p: Array = []
		for i in 31: p.append([laag[0] + 1 + i * 8.13, 5.0 + laag[1] + golf.call(i * 8.13, 0.6)])
		for i in 31: p.append([laag[0] + 1 + (30 - i) * 8.13, y1 + laag[1] - 2.0 + golf.call((30 - i) * 8.13, 2.4)])
		t.vh(p, NAT, {"toon": laag[2]})
	t.verf(Rect2i(0, 0, B, h + 40), func(x: int, y: int, k: Color):
		if k != NAT[1]: return k
		var rand := minf(minf(x - 4.0, 247.0 - x), minf(y - 6.0, y1 - 3.0 - y)) + (Ruis.wolk(x, y, 18.0, 5) - 0.5) * 12.0
		if rand < 5.0: return NAT[2]                          # de kanten zijn door en door nat
		if rand < 6.4: return NAT[2].lerp(NAT[3], 0.35)
		if x == 84 or x == 168: return NAT[2]
		if x == 85 or x == 169: return NAT[0]
		return NAT[1])
	# uitgelopen inkt: licht waar de tekst overheen gaat, donker langs de onderkant
	var inkt: Array = Palet.BLAUW
	for q in [[150, 0.50, 58, 15], [196, 0.60, 34, 12], [112, 0.70, 26, 9]]: t.ov(q[0], 12 + h * q[1], q[2], q[3], [inkt[0]], {"op": true, "lijn": false, "hoek": -3})
	for q in [[178, 0.46, 22, 6], [136, 0.62, 16, 5]]: t.ov(q[0], 12 + h * q[1], q[2], q[3], [inkt[0].lerp(inkt[1], 0.35)], {"op": true, "lijn": false})
	for q in [[120, 7.0], [128, 12.0], [173, 9.0], [181, 5.0]]:
		t.st([[q[0], h + 12], [q[0], h + 12 + q[1]]], 2.6, [inkt[1]], {"op": true, "lijn": false})
		t.ov(q[0], h + 12.6 + q[1], 2.4, 2.8, [inkt[2]], {"op": true, "lijn": false})
	# de zegel liet half los
	t.ov(224, y1 - 3, 11.0, 6.4, [Color("#F4C9C0")], {"op": true, "lijn": false})
	t.ov(221, y1 - 6, 9.6, 8.6, Palet.ROOD, {"toon": 2, "bol": true, "hoek": 18})
	t.ring(221, y1 - 6, 6.6, 5.8, 1.2, [Palet.ROOD[3]], {"lijn": false})
	t.slinger([[218, y1 - 7], [220, y1 - 9], [223, y1 - 8], [222, y1 - 5], [219, y1 - 4]], 1.4, [Palet.ROOD[0]], {"lijn": false})
	# druppels op het vel en eronder
	for q in [[13, 16, 2.6], [20, 24, 1.8], [238, 30, 2.8], [232, 17, 1.8], [12, h + 8, 2.2]]:
		t.ov(q[0], q[1], q[2], q[2] * 1.1, Palet.WATER, {"toon": 2})
		t.stip([[int(q[0]), int(q[1] - 1)]], Color.WHITE)
	for q in [[40, 6.0], [96, 8.6], [160, 7.0]]: t.ov(q[0], y1 + q[1], 2.0, 3.0, Palet.WATER, {"toon": 2})
	return [t, [18, 13, 212, h]]
