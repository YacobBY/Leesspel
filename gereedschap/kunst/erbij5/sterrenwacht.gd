# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De sterrenwacht in aflevering 5: de raket gaat echt, met de post voor de maan. Zijn plank blijft leeg achter, met een zwarte veeg.
const M := preload("res://erbij5/_modellen.gd")
const Wacht := preload("res://plekken/sterrenwacht/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const WEG := []
const LEVEND := ["raket_weg"]
static func tabel() -> Dictionary: return M.tabel().merged({"raket_weg": raket_weg})

static func bouw(e) -> void:
	e.los("raket", [["raket_weg", "raket_weg", {}], ["raket_rookt", "raket_weg", {"rook": 1}], ["raket_rookt#1", "raket_weg", {"rook": 2}]])
	e.teken("raket_vliegt", [["leeg5", e.vel()], ["raket_vliegt#0", _vlucht(e, 0)], ["raket_vliegt#1", _vlucht(e, 1)], ["raket_vliegt#2", _vlucht(e, 2)], ["raket_vliegt#3", _vlucht(e, 3)], ["raket_vliegt#4", _vlucht(e, 4)]], {"x": 120.0, "z": 120.0, "d": 400, "vlak": [200, 60, 50, 50]})
	e.dingen[-1].lus = false
	e.dingen[-1].beeld = ["leeg5"]

static func gegevens() -> Dictionary:
	return {"toestanden": {"raket": [{"als": "maan_klaar", "beeld": "raket_weg"}]}, "niet_samen": ["raket_vliegt"]}

const STANDEN := [
	{"naam": "Schildje is op tijd", "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["schildpad", "gast"]]},
	{"naam": "daar gaat hij", "beeld": {"raket": "raket_rookt", "raket_vliegt": "raket_vliegt#2"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["schildpad", "gast", "blijA"]]},
	{"naam": "de lege plank", "beeld": {"raket": "raket_weg", "raket_vliegt": "raket_vliegt#4"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["schildpad", "gast"]]}]

## Alleen de veeg op de plank, met een kaartje dat bleef liggen; rook 1, 2: er hangt nog een wolk.
static func raket_weg(p := {}) -> Art.Plaat:
	var v: Array = []
	for x in range(-9, 10):
		for z in range(-9, 10):
			var d := Vector2(x, z).length() + (Ruis.punt(x, z, 5) - 0.5) * 3.4
			var straal := absf(sin(atan2(z, x) * 5.0)) * 2.6
			if d > 5.2 + straal: continue
			v.append({"x": x, "y": 0, "z": z, "k": Palet.GROT[5] if d < 3.4 else (Palet.GROT[4] if d < 5.6 else Palet.HOUT[6])})
	Vorm.bx(v, 6, 0, 3, 3, 1, 2, Palet.WITHOUT[0])
	var k: int = p.get("rook", 0)
	if k > 0:
		for i in 7:
			var a := i * 0.9 + k
			Vorm.ell(v, cos(a) * (6.0 + k), 2.6 + i % 3, sin(a) * (6.0 + k), 3.0 - k * 0.3, 2.8 - k * 0.3, 3.0 - k * 0.3, Palet.WITHOUT[i % 2], {"e": 2.0, "ymin": 0})
	return Art.bak(v, k > 0)

## Van de plank naar de maan: een klein raketje met een staart van licht. 3 tik, hij is er; 4 een klein lichtje op de maan dat blijft.
static func _vlucht(e, k: int) -> Image:
	var img: Image = e.vel()
	var a := Vector2(236, 268)
	var b := Vector2(232, 52)
	var baan := func(t: float) -> Vector2: return a.lerp(b, t) + Vector2(-26.0 * sin(t * PI), 0)
	if k == 4:
		for q in [[0, 0], [1, 0], [0, 1], [1, 1]]: img.set_pixel(222 + q[0], 34 + q[1], Palet.ROOD[1])
		img.set_pixel(222, 33, Palet.ROOD[0])
		return img
	var tot: float = [0.18, 0.52, 0.86, 1.0][k]
	var van: float = [0.0, 0.10, 0.36, 0.74][k]
	for i in 220:
		var t := lerpf(van, tot, i / 219.0)
		var q: Vector2 = baan.call(t)
		var d := (tot - t) / (tot - van)
		var w := roundi(lerpf(2.4, 0.4, d))
		for x in range(-w, w + 1):
			if d > 0.5 and (roundi(q.y) + x) % 3 == 0: continue
			img.set_pixel(clampi(roundi(q.x) + x, 0, 269), clampi(roundi(q.y), 0, 359), Palet.LICHT if absi(x) < w else (Palet.LICHT_D if d < 0.6 else Palet.VUUR))
	for i in 12:                                                            # vonkjes
		var t := lerpf(van, tot, Ruis.punt(i, k, 3))
		var q: Vector2 = baan.call(t) + Vector2((Ruis.punt(i, k, 4) - 0.5) * 14.0, 0)
		img.set_pixel(clampi(roundi(q.x), 0, 269), clampi(roundi(q.y), 0, 359), Palet.LICHT)
	var top: Vector2 = baan.call(tot)
	if k == 3:
		for i in 9: for s in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: if i < 7 or s.x == 0: img.set_pixelv(Vector2i(roundi(top.x), roundi(top.y)) + s * i, Palet.LICHT if i < 5 else Palet.LICHT_D)
		return img
	var g: float = [1.0, 0.8, 0.6][k]
	for y in range(-14, 5):
		for x in range(-6, 7):
			var u := x / g
			var w := y / g
			var half := 3.6 if w > -7.0 else 3.6 * (1.0 - pow((-7.0 - w) / 7.0, 1.6))
			if w < -14.0 or w > 3.0 or absf(u) > maxf(half, 5.4 if w > -1.0 else 0.0): continue
			var c: Color = Palet.ROOD[2] if w < -7.0 or absf(u) > 3.6 or w > 1.6 else Palet.WITHOUT[0 if u > -1.6 else 2]
			if Vector2(u, w + 4.0).length() < 1.8: c = Palet.BLAUW[3]
			img.set_pixel(clampi(roundi(top.x) + x, 0, 269), clampi(roundi(top.y) + y, 0, 359), c)
	return img
