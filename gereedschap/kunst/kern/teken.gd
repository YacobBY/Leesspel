# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klein tekenwerk: plaatjes uit letters, en een PNG-schrijver met een vast palet (klein en elke keer gelijk).
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")

## Een plaatje uit regels letters (zie Palet.LETTERS; `eigen` voegt letters toe).
##   Teken.vel([".ww.", "wyyw", ".ww."])        het voetpunt ligt middenonder, tenzij je dx en dy geeft
static func vel(rijen: Array, eigen := {}, dx := 9999, dy := 9999) -> Art.Plaat:
	var b := 0
	for r: String in rijen: b = maxi(b, r.length())
	var img := Image.create_empty(b, rijen.size(), false, Image.FORMAT_RGBA8)
	for y in rijen.size():
		var r: String = rijen[y]
		for x in r.length():
			var c := r[x]
			if c == "." or c == " ": continue
			var k = eigen.get(c, Palet.LETTERS.get(c))
			if k == null: push_error("Teken: onbekende letter '%s'" % c)
			else: img.set_pixel(x, y, k)
	return Art.Plaat.new(img, -b / 2 if dx == 9999 else dx, -rijen.size() + 1 if dy == 9999 else dy)

static var _crc := PackedInt64Array()

static func _crc32(d: PackedByteArray) -> int:
	if _crc.is_empty():
		_crc.resize(256)
		for i in 256:
			var c := i
			for _k in 8: c = (0xEDB88320 ^ (c >> 1)) if c & 1 else c >> 1
			_crc[i] = c
	var r := 0xFFFFFFFF
	for b in d: r = _crc[(r ^ b) & 255] ^ (r >> 8)
	return r ^ 0xFFFFFFFF

static func _groot(v: int) -> PackedByteArray:
	return PackedByteArray([v >> 24 & 255, v >> 16 & 255, v >> 8 & 255, v & 255])

static func _stuk(soort: String, d: PackedByteArray) -> PackedByteArray:
	var kern := soort.to_ascii_buffer() + d
	return _groot(d.size()) + kern + _groot(_crc32(kern))

## Schrijft een PNG met hoogstens 256 kleuren. Zijn het er meer, dan gaan de zeldzaamste naar de dichtstbijzijnde kleur.
static func bewaar(img: Image, pad: String) -> int:
	img.convert(Image.FORMAT_RGBA8)
	var data := img.get_data()
	var px := data.to_int32_array()
	var tel := {}
	for i in px.size():
		var c := px[i]
		if (c >> 24 & 255) == 0:
			c = 0
			px[i] = 0
		tel[c] = tel.get(c, 0) + 1
	var kleuren: Array = tel.keys()
	kleuren.sort_custom(func(a, b): return tel[a] > tel[b] if tel[a] != tel[b] else a < b)
	if tel.has(0):
		kleuren.erase(0)
		kleuren.push_front(0)
	# samenvoegen: een kleur die vlak bij een vaker gebruikte ligt gaat daarin op; net zo ruim tot er 256 over zijn.
	# Zo blijven zeldzame maar duidelijk andere kleuren (een oogje, een visje) bestaan.
	var nr := {}
	var grens := 0
	while true:
		nr = {}
		var over: Array = []
		for c: int in kleuren:
			var wie := -1
			if c != 0 and grens > 0:
				for j in over.size():
					var k: int = over[j]
					if k == 0: continue
					var dr := (c & 255) - (k & 255)
					var dg := (c >> 8 & 255) - (k >> 8 & 255)
					var db := (c >> 16 & 255) - (k >> 16 & 255)
					var da := (c >> 24 & 255) - (k >> 24 & 255)
					if 2 * dr * dr + 3 * dg * dg + db * db + 4 * da * da <= grens:
						wie = j
						break
			if wie < 0:
				if over.size() == 256: break
				over.append(c)
				wie = over.size() - 1
			nr[c] = wie
		if nr.size() == kleuren.size():
			# en dan naar de dichtstbijzijnde van wat over is
			if grens > 0:
				for c: int in kleuren:
					if c == 0: continue
					var beste := 1 << 30
					for j in over.size():
						var k: int = over[j]
						if k == 0: continue
						var dr := (c & 255) - (k & 255)
						var dg := (c >> 8 & 255) - (k >> 8 & 255)
						var db := (c >> 16 & 255) - (k >> 16 & 255)
						var da := (c >> 24 & 255) - (k >> 24 & 255)
						var d := 2 * dr * dr + 3 * dg * dg + db * db + 4 * da * da
						if d < beste:
							beste = d
							nr[c] = j
			if OS.has_environment("BAK_PRAAT"): print("kleuren ", pad.get_file(), " ", kleuren.size(), " -> ", over.size(), " grens ", grens)
			kleuren = over
			break
		grens = 24 if grens == 0 else int(grens * 1.5)
	var b := img.get_width()
	var h := img.get_height()
	var ruw := PackedByteArray()
	ruw.resize((b + 1) * h)
	var o := 0
	var q := 0
	for y in h:
		ruw[o] = 0
		o += 1
		for x in b:
			ruw[o] = nr[px[q]]
			o += 1
			q += 1
	var pal := PackedByteArray()
	var alfa := PackedByteArray()
	for i in mini(256, kleuren.size()):
		var c: int = kleuren[i]
		pal.append_array([c & 255, c >> 8 & 255, c >> 16 & 255])
		alfa.append(c >> 24 & 255)
	var uit := PackedByteArray([137, 80, 78, 71, 13, 10, 26, 10])
	uit += _stuk("IHDR", _groot(b) + _groot(h) + PackedByteArray([8, 3, 0, 0, 0]))
	uit += _stuk("PLTE", pal)
	if tel.has(0) or alfa.count(255) < alfa.size(): uit += _stuk("tRNS", alfa)
	uit += _stuk("IDAT", ruw.compress(FileAccess.COMPRESSION_DEFLATE))
	uit += _stuk("IEND", PackedByteArray())
	var f := FileAccess.open(pad, FileAccess.WRITE)
	if f == null:
		push_error("Teken: kan %s niet schrijven" % pad)
		return 0
	f.store_buffer(uit)
	f.close()
	return uit.size()

## Zet plaatjes naast elkaar in een vel. `platen` = {naam: Plaat}; geeft [Image, {naam: {x, y, b, h, dx, dy}}].
static func atlas(platen: Dictionary, breed := 512) -> Array:
	var namen: Array = platen.keys()
	namen.sort_custom(func(a, b):
		var ha: int = platen[a].img.get_height()
		var hb: int = platen[b].img.get_height()
		return ha > hb if ha != hb else str(a) < str(b))
	var plek := {}
	var x := 0
	var y := 0
	var rij := 0
	var echt := 1
	for n in namen:
		var i: Image = platen[n].img
		breed = maxi(breed, i.get_width() + 1)
	for n in namen:
		var i: Image = platen[n].img
		if x + i.get_width() + 1 > breed:
			x = 0
			y += rij
			rij = 0
		plek[n] = Vector2i(x, y)
		x += i.get_width() + 1
		echt = maxi(echt, x)
		rij = maxi(rij, i.get_height() + 1)
	var vel_ := Image.create_empty(echt, maxi(1, y + rij), false, Image.FORMAT_RGBA8)
	var uit := {}
	var gesorteerd: Array = platen.keys()
	gesorteerd.sort()
	for n in gesorteerd:
		var p: Art.Plaat = platen[n]
		vel_.blit_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), plek[n])
		uit[n] = {"x": plek[n].x, "y": plek[n].y, "b": p.img.get_width(), "h": p.img.get_height(), "dx": p.dx, "dy": p.dy}
	return [vel_, uit]

## Heel klein lettertype (3 x 5) voor kijkvellen.
const _GLYF := {
	"A": 11245, "B": 27566, "C": 14627, "D": 27502, "E": 31143, "F": 31140, "G": 14699, "H": 23533, "I": 29847, "J": 4714, "K": 23469, "L": 18727, "M": 24557, "N": 27501, "O": 11114, "P": 27556, "Q": 11131, "R": 27565, "S": 14478, "T": 29842, "U": 23407, "V": 23402, "W": 23549, "X": 23213, "Y": 23186, "Z": 29351,
	"0": 31599, "1": 11415, "2": 29671, "3": 29647, "4": 23497, "5": 31183, "6": 31215, "7": 29257, "8": 31727, "9": 31695, "-": 448, ".": 2, "_": 7, "/": 4772, ":": 1040, "#": 24445, "+": 1488, ",": 10, "=": 3640, "@": 11043, "(": 5265, ")": 17556, "?": 29058, "'": 9216}

static func schrijf(img: Image, tekst: String, x: int, y: int, k := Color("#4A3F47"), m := 1) -> void:
	for t in tekst.to_upper():
		var g: int = _GLYF.get(t, 0)
		for i in 15:
			if g >> (14 - i) & 1: img.fill_rect(Rect2i(x + (i % 3) * m, y + (i / 3) * m, m, m), k)
		x += 4 * m
