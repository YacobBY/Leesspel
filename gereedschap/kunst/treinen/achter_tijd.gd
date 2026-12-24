# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://treinen/achter.gd"
## Hetzelfde perron van opzij, maar dan dat van aflevering 6 (plekken/station_tijd): een paars dak met een gouden nok, lichte tegels, rijp koren achter het spoor en de
## heuvel met de tunnel en het hart. Alles staat op dezelfde hoogte als in achter.gd.

func bouw() -> void:
	maat(270, 330, Vector2i(135, 246))
	lucht("dag", 250, {"zon": Vector2i(226, 26)})
	wolk(66, 46, 42, 3)
	wolk(196, 74, 30, 5)
	wolk(48, 160, 34, 7)
	wolk(150, 176, 26, 9)
	verte("heuvels/ver", 238, 40, {"nevel": 0.3, "zaad": 6})
	verte("heuvels/velden", 246, 26, {"zaad": 3, "schuif": 30, "nevel": 0.12})
	verte("bos", 250, 12, {"zaad": 5, "schuif": 60})
	grond("gras", 248, {"golf": 1.0})

func _hek(t: Penseel) -> void:
	_heuvel(t)
	_koren(t)
	for q: Array in [[34, 236], [92, 240]]:                    # twee vlaggetjes van Kluit
		t.bk(q[0], q[1], q[0] + 2, q[1] + 26, Palet.HOUT, {"toon": 2})
		t.vh([[q[0] + 2, q[1]], [q[0] + 14, q[1] + 4], [q[0] + 2, q[1] + 9]], Palet.ROOD, {"toon": 1})

## De heuvel met de oude tunnel, en het hart erboven.
func _heuvel(t: Penseel) -> void:
	t.ov(214, 262, 70, 74, Palet.GRAS, {"toon": 1})
	t.verf(Rect2i(144, 186, 126, 80), func(x: int, y: int, k: Color) -> Color:
		if not k in Palet.GRAS: return k
		var n := posmod(x * 31 + y * 17 + (x * y) % 13, 23)
		return Palet.GRAS[2] if n < 3 else Palet.GRAS[0] if n == 5 else k)
	t.verf(Rect2i(144, 186, 126, 80), func(x: int, y: int, k: Color) -> Color: return Palet.GRAS[3] if k in Palet.GRAS and x - 214 > 34 - (y - 188) * 0.12 and posmod(x + y, 2) == 0 else k)
	t.bk(184, 214, 238, 268, Palet.WITHOUT, {"toon": 1, "rond": 4})
	for y in range(218, 266, 8):
		for x in range(184 + (4 if (y / 8) % 2 else 0), 238, 11): t.bk(x, y, x + 1, y + 7, Palet.WITHOUT, {"toon": 3, "glad": true, "lijn": false})
		t.bk(185, y + 7, 237, y + 8, Palet.WITHOUT, {"toon": 3, "glad": true, "lijn": false})
	t.ov(211, 246, 19, 23, Palet.LILA, {"toon": 4})
	t.bk(192, 246, 230, 270, Palet.LILA, {"toon": 4, "lijn": false})
	t.ov(211, 248, 15, 19, [Color("#3d3658"), Color("#3d3658"), Color("#3d3658"), Color("#332c4c"), Color("#332c4c")], {"toon": 2, "glad": true})
	t.bk(196, 248, 226, 270, [Color("#3d3658"), Color("#3d3658"), Color("#3d3658"), Color("#332c4c"), Color("#332c4c")], {"toon": 2, "glad": true, "lijn": false})
	t.bk(203, 211, 219, 226, Palet.WITHOUT, {"toon": 0})
	t.zet(206, 214, ["rr...rr..", "rrr.rrr..", "rrrrrrr..", ".rrrrr...", "..rrr....", "...r....."], {"r": Palet.ROZE[2]})

## Rijp koren, in rijen: donker aan de voet, licht in de aren.
func _koren(t: Penseel) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 61
	t.bk(-2, 251, 272, 291, [Palet.GEEL[4], Palet.GEEL[4], Palet.GEEL[4], Palet.GEEL[4], Palet.GEEL[4]], {"glad": true, "lijn": false})
	for rij in 5:
		var y := 252.0 + rij * 8.5
		for x in range(-2, 273, 2):
			var h := 9.0 + rij * 1.6 + r.randf_range(-2.0, 2.0)
			var k: Color = [Palet.GEEL[3], Palet.GEEL[2], Palet.GEEL[4], Palet.GEEL[2]][r.randi() % 4]
			t.st([[x, y + 8.0], [x + r.randf_range(-1.0, 1.0), y + 8.0 - h]], 1.6, [k, k, k, k, k], {"glad": true, "lijn": false})
			if r.randf() < 0.75: t.bk(x - 1, y + 6.0 - h, x + 1, y + 9.0 - h, Palet.GEEL, {"toon": 1, "glad": true, "lijn": false})
		t.bk(-2, y + 7.0, 272, y + 9.0, [Palet.GEEL[4], Palet.GEEL[4], Palet.GEEL[4], Palet.GEEL[4], Palet.GEEL[4]], {"glad": true, "lijn": false})

## Lichte tegels, met een randje paars.
func _stoep(t: Penseel) -> void:
	t.bk(-2, 308, 272, 332, Palet.LILA, {"toon": 0, "glad": true})
	t.bk(-2, 308, 272, 311, Palet.WITHOUT, {"toon": 0, "glad": true})
	t.bk(-2, 311, 272, 312, Palet.LILA, {"toon": 3, "glad": true, "lijn": false})
	for q: Array in [[319, 0], [330, 14]]:
		t.bk(-2, q[0], 272, q[0] + 1, Palet.LILA, {"toon": 1, "glad": true, "lijn": false})
		for x in range(int(q[1]) - 4, 272, 28): t.bk(x, 312 if q[0] == 319 else 320, x + 1, q[0], Palet.LILA, {"toon": 1, "glad": true, "lijn": false})

func _kap(t: Penseel) -> void:
	for x: int in [3, 262]:
		t.bk(x, 98, x + 5, 322, Palet.WITHOUT, {"toon": 1})
		t.bk(x - 2, 316, x + 7, 324, Palet.LILA, {"toon": 3, "rond": 1})
		t.bk(x - 1, 150, x + 6, 154, Palet.GEEL, {"toon": 2})
		var s := 1 if x < 100 else -1
		t.st([[x + 2.5 + s * 2, 128], [x + 2.5 + s * 12, 118], [x + 2.5 + s * 20, 104]], 3.0, Palet.LILA, {"toon": 3})
	t.vh([[-4, 98], [274, 98], [258, 72], [12, 72]], Palet.LILA, {"toon": 3})
	t.verf(Rect2i(0, 73, 270, 24), func(x: int, y: int, k: Color) -> Color:
		if not k in Palet.LILA: return k
		var rij := (y - 73) / 6
		return Palet.LILA[4] if (y - 73) % 6 == 5 or posmod(x + (rij % 2) * 5, 10) == 0 and (y - 73) % 6 > 1 else Palet.LILA[2] if (y - 73) % 6 == 0 else k)
	t.bk(10, 69, 260, 73, Palet.GEEL, {"toon": 2})
	for x in range(-6, 276, 12): t.ov(x + 6, 104, 6.4, 6.4, Palet.WITHOUT if (x + 6) / 12 % 2 == 0 else Palet.LILA, {"toon": 1})
	t.bk(-2, 96, 272, 104, Palet.WITHOUT, {"toon": 0})
