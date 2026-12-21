# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "verte"
const WAT := "lucht als strook, voor een klein uitzicht, een luik of een geschilderd decor (de gewone lucht van een plek maak je met lucht()): dag met wolkjes; ochtend, avond, nacht = sterren, melkweg en maan, mist, winter. Bij een plek met avond: true alleen lucht() gebruiken"
const SOORTEN := ["", "ochtend", "avond", "nacht", "mist", "winter"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var rij: Array = Palet.LUCHT["dag" if soort == "" else soort]
	var n := rij.size()
	var t := clampf(1.0 - (p.y + 0.5) / px.y, 0.0, 0.9999) * n
	var i := int(t)
	var rest := t - i
	if i + 1 < n and ((rest > 0.86 and (p.x + p.y) % 2 == 0) or (rest > 0.72 and p.y % 2 == 0 and posmod(p.x, 4) == (p.y / 2 % 2) * 2)): i += 1
	if soort == "nacht": return _nacht(p, px.y, zaad, rij, i)
	if soort in ["", "winter", "ochtend"]:
		# kleine platte wolkjes
		var k := Vector2i(floori(p.x / 83.0), floori(p.y / 24.0))
		var h := Ruis.heel(k.x, k.y, zaad + 5)
		if h % 5 < 2 and p.y > px.y * 0.25:
			var q := Vector2(p.x - k.x * 83 - 26 - (h >> 5) % 30, p.y - k.y * 24 - 5 - (h >> 10) % 8)
			var breed := 12.0 + (h >> 14) % 10
			for b in 3:
				var m := Vector2([0.0, 0.5, -0.45][b] * breed, [3.0, 1.0, 1.5][b])
				if q.y >= 0.0 and Vector2(q.x - m.x, (q.y - m.y) * 1.5).length() < breed * [0.48, 0.36, 0.40][b]: return Color("#FFFFFF") if q.y > 1.0 else Color("#E3ECF6")
	return rij[i]

static func _nacht(p: Vector2i, hoog: int, zaad: int, rij: Array, i: int) -> Color:
	# de maan staat om de 300 pixels: bol met een paar vlekken en een krans
	var m := Vector2(posmod(p.x, 300) - 206, p.y - hoog * 0.72)
	var r := clampf(hoog * 0.11, 5.0, 12.0)
	var d := m.length()
	if d < r:
		for q in [Vector3(-0.3, 0.2, 0.26), Vector3(0.28, -0.3, 0.2), Vector3(0.1, 0.45, 0.14)]:
			if (m / r - Vector2(q.x, q.y)).length() < q.z: return Color("#EFE0BE")
		return Color("#FFF5D6") if m.x + m.y > -r * 0.7 else Color("#F2E3C4")
	if d < r * 1.7 or (d < r * 2.4 and (p.x + p.y) % 2 == 0): i = mini(i + 1, rij.size() - 1)
	# de melkweg: een schuine baan met meer sterren
	var baan := 1.0 - absf(p.y - hoog * 0.62 - (posmod(p.x, 600) - 260) * 0.16 + (Ruis.vlek(p.x, p.y, 30.0, zaad) - 0.5) * 22.0) / (hoog * 0.17)
	if baan > 0.0 and Ruis.punt(p.x >> 1, p.y, zaad + 3) < baan * 0.22: return rij[mini(i + 1, rij.size() - 1)]
	var k := Vector2i(floori(p.x / 13.0), floori(p.y / 11.0))
	var h := Ruis.heel(k.x, k.y, zaad)
	if h % 100 < 34 + int(maxf(0.0, baan) * 40.0):
		var q := Vector2i(posmod(p.x, 13) - 2 - (h >> 7) % 9, posmod(p.y, 11) - 2 - (h >> 12) % 7)
		var groot := (h >> 16) % 13 == 0
		if q == Vector2i.ZERO: return Color("#FFF8E0") if groot or h % 3 else Color("#C9CCE8")
		if groot and absi(q.x) + absi(q.y) == 1: return Color("#A9B0DA")
	return rij[i]
