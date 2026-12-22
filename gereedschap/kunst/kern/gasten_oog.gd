# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Tekent de ogen van een dier in de wereld, na het bakken, in losse pixels. X = donker, o = glans, w = oogwit, h = huid, d = huid
## donker, i = kleur van het oog (uil), r = rand daarvan, l = lichte schijf. Het linkerplaatje is het oog dichtbij, het rechter het verre.
const OOG := Color("#4F3D37")
const GLANS := Color("#FFFFFF")

## Getekend voor Maat.MAAT rond 0,75: een oog is 5 x 5 pixels.
const GEWOON := {
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", ".XX."]],
	-1: [["hhhhh", ".XXX.", "XXooX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXooX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [[".XXX.", "XwwwX", "XwXwX", "XwXwX", "XwwwX", ".XXX."], [".XX.", "XwwX", "XwXX", "XwXX", "XwwX", ".XX."]],
}
const GANS := {                                        # een smalle kop
	0: [[".XX.", "XXoX", "XXXX", ".XX."], ["XX", "oX", "XX", "XX"]],
	-1: [["hhhh", "XXXX", "XXoX", ".XX."], ["hh", "XX", "oX", "XX"]],
	1: [["....", ".XX.", "X..X", "...."], ["..", "XX", ".X", ".."]],
	2: [["dddd", "XXXX", "XXoX", ".XX."], ["dd", "XX", "oX", "XX"]],
	3: [["....", "....", "X..X", ".XX."], ["..", "..", ".X", "XX"]],
	4: [[".XXX.", "XwwwX", "XwXwX", "XwwwX", ".XXX."], ["XXX", "wwX", "XwX", "wwX", "XXX"]],
}
const GROOT := {                                       # de maatjes: grotere kijkers
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [[".hhh.", ".XXX.", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], ["....", ".XX.", "XXXX", "X..X", "....", "...."]],
	2: [[".....", "ddddd", "XXooX", "XXXXX", "XoXXX", ".XXX."], ["....", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "....", "X..X", "XXXX", ".XX."]],
	4: [[".XXXX.", "XwwwwX", "XwXXwX", "XwXXwX", "XwwwwX", ".XXXX."], [".XXX.", "XwwwX", "XwXXX", "XwXXX", "XwwwX", ".XXX."]],
}
const UIL := {
	0: [["..iiii..", ".iXXXXi.", "iXXXooXi", "iXXXooXi", "iXXXXXXi", "iXoXXXXi", ".iXXXXi.", "..iiii.."],
		[".iiii.", "iXXXXi", "iXXoXi", "iXXoXi", "iXXXXi", "iXXXXi", "iXXXXi", ".iiii."]],
	1: [["........", "..XXXX..", ".XX..XX.", "XX....XX", "X......X", "........", "........", "........"],
		["......", ".XXXX.", "XX..XX", "X....X", "......", "......", "......", "......"]],
	2: [["..dddd..", ".dddddd.", "dddddddd", "iXXXooXi", "iXXXXXXi", "iXoXXXXi", ".iXXXXi.", "..iiii.."],
		[".dddd.", "dddddd", "dddddd", "iXXoXi", "iXXXXi", "iXXXXi", "iXXXXi", ".iiii."]],
	3: [["........", "........", "........", "X......X", "XX....XX", ".XX..XX.", "..XXXX..", "........"],
		["......", "......", "......", "X....X", "XX..XX", ".XXXX.", "......", "......"]],
	4: [["..rrrr..", ".riiiir.", "riiiiiir", "riiXoiir", "riiXXiir", "riiiiiir", ".riiiir.", "..rrrr.."],
		[".rrrr.", "riiiir", "riiiir", "riXoir", "riXXir", "riiiir", "riiiir", ".rrrr."]],
}

static func teken(img: Image, kind: String, p: Dictionary, C: Dictionary, plek: Array, bril := [], eigen := {}) -> void:
	var tab: Dictionary = UIL if kind == "uil" else (GANS if kind == "gans" else GROOT if kind in ["egel", "muis", "vogel"] else GEWOON)
	if not eigen.is_empty(): tab = tab.merged(eigen, true)
	var o: int = p["oog"]
	if not tab.has(o): o = 0
	var huid: Color = C["l"] if kind == "egel" else C["b"]
	var let := {"X": OOG, "o": GLANS, "w": GLANS, "h": huid, "d": huid.darkened(0.1), "i": C.get("i", GLANS), "r": (C.get("i", GLANS) as Color).darkened(0.25), "l": C["l"]}
	for kant in 2:                                     # eerst het verre oog
		var rij: Array = tab[o][1 - kant]
		var q: Array = plek[kant]
		var b: int = rij[0].length()
		var x0: int = q[0] - b / 2
		var y0: int = q[1] - rij.size() / 2
		if o == 4 and not eigen.is_empty() and kant == 0:      # het verre schrikoog schuift op tot het in zijn geheel op de kop past
			var naar := signi(int(plek[1][0]) - int(q[0]))
			for _i in 4:
				var rand: int = (x0 if naar > 0 else x0 + b - 1) - naar
				if rand > 0 and rand < img.get_width() - 1 and img.get_pixel(rand, clampi(q[1], 0, img.get_height() - 1)).a > 0.0: break
				x0 += naar
		for y in rij.size():
			for x in b:
				var t: String = rij[y][x]
				if t == ".": continue
				var px: int = x0 + x
				var py: int = y0 + y
				if px < 1 or py < 1 or px >= img.get_width() - 1 or py >= img.get_height() - 1 or img.get_pixel(px, py).a == 0.0: continue
				# niet over de omlijning heen
				if img.get_pixel(px + 1, py).a == 0.0 or img.get_pixel(px - 1, py).a == 0.0: continue
				img.set_pixel(px, py, let[t])
	if bril.is_empty(): return
	# een ronde bril om de ogen, met een bruggetje; omhoog geschoven zit hij op het voorhoofd en zijn er glazen te zien
	var op: bool = bril[1]
	for kant in 2:
		var q: Array = plek[kant]
		var rij: Array = (BRIL_OP if op else BRIL)[1 - kant]
		var x0: int = q[0] - (rij[0] as String).length() / 2 - (2 if op else 0)
		var y0: int = q[1] - rij.size() / 2 - (5 if op else 0)
		for y in rij.size():
			for x in (rij[y] as String).length():
				var t: String = rij[y][x]
				if t == ".": continue
				_zet(img, x0 + x, y0 + y, bril[0] if t == "#" else (GLANS if t == "o" else Color("#CFEAF0")))
	var a: Array = plek[1]
	var b: Array = plek[0]
	for i in range(1, 12):
		var t := i / 12.0
		var px := roundi(lerpf(a[0], b[0], t))
		if absi(px - int(a[0])) < 4 or absi(px - int(b[0])) < 3: continue
		_zet(img, px - (2 if op else 0), roundi(lerpf(a[1], b[1], t)) - (5 if op else 0), bril[0])

static func _zet(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height() and img.get_pixel(x, y).a > 0.0: img.set_pixel(x, y, c)

const BRIL := [[".######.", "#......#", "#......#", "#......#", "#......#", "#......#", ".######."],
	[".#####.", "#.....#", "#.....#", "#.....#", "#.....#", "#.....#", ".#####."]]
const BRIL_OP := [[".###.", "#ogg#", "#ggg#", ".###."], [".##.", "#og#", "#gg#", ".##."]]
