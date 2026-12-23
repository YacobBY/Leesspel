# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het perron van opzij, 270 x 330: lucht, heuvels en gras zoals overal in het dal, en daaroverheen in gewone pixels het spoor, de stoep en de kap.
## Alles staat vast aan de onderrand: de rails op 304, de stoep vanaf 308, de balk van de kap tot 104.
const Penseel := preload("res://tas/penseel.gd")

func bouw() -> void:
	maat(270, 330, Vector2i(135, 246))
	lucht("dag", 250, {"zon": Vector2i(226, 26)})
	wolk(66, 46, 42, 3)
	wolk(196, 74, 30, 5)
	wolk(48, 160, 34, 7)
	wolk(214, 180, 26, 9)
	verte("heuvels/ver", 238, 44, {"nevel": 0.25, "zaad": 9})
	verte("heuvels/velden", 246, 28, {"zaad": 4, "schuif": 60, "nevel": 0.1})
	verte("bos", 252, 16, {"zaad": 8, "schuif": 20})
	grond("gras", 248, {"golf": 2.0})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 200, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein", "boterbloem", "klaproos"], overal(), 50, {"op": ["gras"], "groep": 4})

func af() -> Image:
	bouw()
	var t := Penseel.new(270, 330)
	t.plak(maak_af(), 0, 0)
	_hek(t)
	_spoor(t)
	_stoep(t)
	_kap(t)
	return t.klaar(false)

func _hek(t: Penseel) -> void:
	for x in range(-6, 280, 22): t.bk(x, 262, x + 4, 284, Palet.WITHOUT, {"toon": 1})
	for y: int in [266, 274]: t.bk(-2, y, 272, y + 3, Palet.WITHOUT, {"toon": 1})
	for x in range(5, 270, 22): t.ov(x - 9, 261, 2.6, 2.2, Palet.WITHOUT, {"toon": 0})

func _spoor(t: Penseel) -> void:
	t.bk(-2, 291, 272, 312, Palet.ROTS, {"toon": 2, "glad": true})
	t.verf(Rect2i(0, 291, 270, 21), func(x: int, y: int, k: Color) -> Color: return [k, Palet.ROTS[1], Palet.ROTS[3], Palet.STEEN[2]][posmod(x * 7 + y * 13 + (x * y) % 5, 9) % 4 if posmod(x * 3 + y * 5, 4) == 0 else 0])
	for x in range(-4, 272, 15): t.bk(x, 303, x + 8, 308, Palet.HOUT, {"toon": 4})
	t.bk(-2, 303, 272, 305, Palet.STEEN, {"toon": 0, "glad": true})
	t.bk(-2, 305, 272, 306, Palet.STEEN, {"toon": 4, "glad": true, "lijn": false})

func _stoep(t: Penseel) -> void:
	t.bk(-2, 308, 272, 332, Palet.ZAND, {"toon": 2, "glad": true})
	t.bk(-2, 308, 272, 311, Palet.WITHOUT, {"toon": 0, "glad": true})
	t.bk(-2, 311, 272, 312, Palet.ZAND, {"toon": 4, "glad": true, "lijn": false})
	for q: Array in [[319, 0], [330, 14]]:
		t.bk(-2, q[0], 272, q[0] + 1, Palet.ZAND, {"toon": 3, "glad": true, "lijn": false})
		for x in range(int(q[1]) - 4, 272, 28): t.bk(x, 312 if q[0] == 319 else 320, x + 1, q[0], Palet.ZAND, {"toon": 3, "glad": true, "lijn": false})

## De kap boven het perron: rood dak, een witte rand met boogjes en twee groene palen met een krul.
func _kap(t: Penseel) -> void:
	for x: int in [3, 262]:
		t.bk(x, 98, x + 5, 322, Palet.MINT, {"toon": 4})
		t.bk(x - 2, 316, x + 7, 324, Palet.MINT, {"toon": 4, "rond": 1})
		t.bk(x - 1, 150, x + 6, 154, Palet.GEEL, {"toon": 2})
		var s := 1 if x < 100 else -1
		t.st([[x + 2.5 + s * 2, 128], [x + 2.5 + s * 12, 118], [x + 2.5 + s * 20, 104]], 3.0, Palet.MINT, {"toon": 3})
	t.vh([[-4, 98], [274, 98], [258, 72], [12, 72]], Palet.DAKPAN, {"toon": 2})
	t.verf(Rect2i(0, 73, 270, 24), func(x: int, y: int, k: Color) -> Color:
		if not k in Palet.DAKPAN: return k
		var rij := (y - 73) / 6
		return Palet.DAKPAN[3] if (y - 73) % 6 == 5 or posmod(x + (rij % 2) * 5, 10) == 0 and (y - 73) % 6 > 1 else Palet.DAKPAN[1] if (y - 73) % 6 == 0 else k)
	t.bk(10, 69, 260, 73, Palet.GEEL, {"toon": 2})
	for x in range(-6, 276, 12): t.ov(x + 6, 104, 6.4, 6.4, Palet.WITHOUT if (x + 6) / 12 % 2 == 0 else Palet.MINT, {"toon": 1})
	t.bk(-2, 96, 272, 104, Palet.WITHOUT, {"toon": 0})
