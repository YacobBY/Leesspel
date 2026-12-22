# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bakkerij in aflevering 5: postkoek op de toonbank, met een zegel van suiker en jouw sterren erop.
const M := preload("res://erbij5/_modellen.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const WEG := []
const LEVEND := ["postkoek"]
static func tabel() -> Dictionary: return M.tabel().merged({"postkoek": postkoek})

static func bouw(e) -> void:
	var l: Array = []
	for s: String in ["sok", "pan", "oma"]: for k in 3: l.append(["postkoek_" + s + ("" if k == 0 else "#%d" % k), "postkoek", {"ster": s, "beeld": k}])
	e.ding("postkoek", l, 113, 52, {"vul": "postkoek_{ster#}", "y": 11, "d": 16, "schaduw": false, "vlak": [212, 262, 36, 36]})

static func gegevens() -> Dictionary:
	return {"grapjes": [
		# de zegel plakt: hij komt los, zakt en klimt weer terug
		{"id": "postkoek", "ding": "postkoek", "geluid": "slurp", "zin": "Niet likken. Ik plak.", "doet": [{"schud": 1}, {"beeld": "postkoek_{ster#}#1", "ms": 700}, {"beeld": "postkoek_{ster#}#2", "ms": 900}, {"beeld": "postkoek_{ster#}#1", "ms": 300}, {"beeld": "postkoek_{ster#}", "ms": 100}]}]}

const STANDEN := [
	{"naam": "postkoek met de sok", "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"]]},
	{"naam": "de draak blaast lauw", "beeld": {"postkoek": "postkoek_pan"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"], ["draak", "gast2"]]},
	{"naam": "avond, Vries in de kast", "avond": true, "beeld": {"postkoek": "postkoek_oma"}, "met": ["sneeuwplek", "sneeuwwolk"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["kangoeroe@bakker", "gast"], ["pinguin", "gast2"]]}]

## Dezelfde sterrenbeelden als spel/ui/sterrenbeeld.gd, op 50 x 34.
const STER := {
	"sok": [[11, 2], [26, 2], [26, 16], [41, 20], [44, 27], [37, 32], [16, 31], [10, 23], [11, 2]],
	"pan": [[47, 7], [30, 12], [28, 26], [21, 32], [11, 32], [5, 26], [3, 12], [30, 12]],
	"oma": [[2, 11], [9, 9], [12, 3], [18, 5], [17, 17], [33, 18], [47, 9], [41, 27], [26, 32], [14, 26], [10, 14], [2, 11]]}

## Een ronde koek van 29 pixels, rechtop in een standaardje. 1 de zegel zakt, 2 hij trekt een sliert.
static func postkoek(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(36, 40, false, Image.FORMAT_RGBA8)
	var o := Vector2(18, 18)
	const R := 14.4
	for y in 40:
		for x in 36:
			var d := (Vector2(x + 0.5, y + 0.5) - o).length() + (Ruis.punt(int(rad_to_deg(atan2(y - o.y, x - o.x)) / 14.0), 1, 5) - 0.5) * 1.1
			var d2 := (Vector2(x + 2.5, y + 0.5) - o).length()
			if d > R:
				if d2 < R: img.set_pixel(x, y, Palet.HOUT[4])                  # de dikte van de koek, links
				continue
			var c: Color = Palet.HERFST[2]
			if d > R - 1.2: c = Palet.HOUT[5]
			elif d > R - 3.0: c = Palet.HERFST[3]
			elif x + y < 25: c = Palet.HERFST[1]
			if d < R - 3.0 and Ruis.punt(x, y, 8) > 0.93: c = Palet.HERFST[3]
			img.set_pixel(x, y, c)
	var l: Array = STER[p.get("ster", "sok")]
	var q := func(i: int) -> Vector2: return o + (Vector2(l[i][0], l[i][1]) - Vector2(28, 21)) * 0.43
	for i in l.size() - 1:                                                  # dunne glazuurlijn, met witte stippen
		var a: Vector2 = q.call(i)
		var b: Vector2 = q.call(i + 1)
		for t in 24: img.set_pixelv(Vector2i(a.lerp(b, t / 23.0)), Palet.PLEISTER[1])
	for i in l.size():
		var a := Vector2i(q.call(i))
		for s in [[0, 0], [1, 0], [0, 1], [1, 1]]: M._zet(img, a.x + s[0], a.y + s[1], Color.WHITE)
	var zy: int = [27, 30, 33][k]                                           # de zegel van suiker, onderaan
	if k == 2: for y in range(26, zy): for x in 2: M._zet(img, 23 + x, y, Palet.ROOD[1])
	for y in range(-4, 5):
		for x in range(-4, 5):
			var d := Vector2(x, y).length()
			if d > 4.3 + (0.6 if (x + y) % 2 else 0.0): continue
			M._zet(img, 24 + x, zy + y, Palet.ROOD[4] if d > 3.7 else (Palet.ROOD[1] if x + y < -2 else Palet.ROOD[2]))
	for s in [[-1, -1], [1, -1], [-1, 0], [0, 0], [1, 0], [0, 1]]: M._zet(img, 24 + s[0], zy + s[1], Palet.ROOD[0])
	for x in range(8, 29): for y in 3: M._zet(img, x, 34 + y, Palet.HOUT[1 if y == 0 else 3])       # het standaardje
	return Art.Plaat.new(img, -18, -36)
