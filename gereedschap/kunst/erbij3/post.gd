# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De post in aflevering 3: de trap is een gladde helling van sneeuw, en de slee met Komma en Wolle schiet eraf, door de lucht, in de brievenkar.
const N := preload("res://erbij3/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const S: Array = Palet.SNEEUW
const HOUT: Array = Palet.HOUT
const JAAR := "binnensneeuw"
const WEG := ["vast_8"]                    # Flap nam alle stokken mee: de lege bak is het losse ding `stok` (stok_leeg, dal.json); hier ligt grond over de volle
const LAPJE := "afl3"
const LEVEND := ["helling", "sleerit"]

static func tabel() -> Dictionary: return {"helling": helling, "sleerit": sleerit, "niets": N.M.niets}

static func bouw(e) -> void:
	e.ding("helling", [["helling", "helling", {}], ["helling_spoor", "helling", {"spoor": true}]], 0, 0, {"d": 61, "schaduw": false, "wanneer": ["niet", "sneeuw_buiten"]})
	var l: Array = [["leeg", "niets", {}]]
	for i in 4: l.append(["slee_trap#%d" % i, "sleerit", {"beeld": i}])
	e.ding("slee_trap", l, 0, 0, {"d": 240, "schaduw": false})

static func gegevens() -> Dictionary: return {"grapjes": [
	{"id": "helling", "ding": "helling", "geluid": "zoef", "zin": "Glad! Hier bleef geen trede over.", "doet": [{"schud": 1}, {"deeltjes": "sneeuw"}, {"beeld": "helling_spoor", "ms": 900}, {"beeld": "helling", "ms": 100}]}]}

const STANDEN := [
	{"naam": "de trap is een helling", "jaar": "binnensneeuw", "beeld": {"stok": "stok_leeg"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast"]]},
	{"naam": "zij glijdt", "jaar": "binnensneeuw", "beeld": {"slee_trap": "slee_trap#0"}, "dieren": [["poes@speler", "speler"], ["hond@postbode", "gast"]]},
	{"naam": "zij vliegt", "jaar": "binnensneeuw", "beeld": {"slee_trap": "slee_trap#1", "helling": "helling_spoor"}, "dieren": [["poes@speler", "speler"], ["hond@postbode", "gast", "schrikA"]]},
	{"naam": "plof", "jaar": "binnensneeuw", "beeld": {"slee_trap": "slee_trap#2", "helling": "helling_spoor"}, "dieren": [["poes@speler", "speler"], ["hond@postbode", "gast"]]},
	{"naam": "beneden", "jaar": "binnensneeuw", "beeld": {"slee_trap": "slee_trap#3", "helling": "helling_spoor"}, "dieren": [["poes@speler", "speler"], ["hond@postbode", "gast"]]},
	{"naam": "na het slot", "jaar": "winter", "weg": ["helling"], "beeld": {"stok": "stok_leeg"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast"]]}]

## Een dik pak sneeuw over de hele trap, van de zolderdeur tot op de vloer. De knoppen van de leuning steken er net uit. spoor: het spoor van een slee.
static func helling(p := {}) -> Array:
	var v: Array = []
	for z in range(0, 64):
		var t := clampf((z - 13) / 48.0, 0.0, 1.0)
		var h := 42.6 * (1.0 - t * t * (3.0 - 2.0 * t) * 0.18 - t * 0.82) + (Ruis.vlek(z, 3, 9.0, 4) - 0.5) * 1.6
		var breed := 14 + roundi(Ruis.vlek(z, 7, 7.0, 5) * 1.6) + (2 if z > 52 else 0)
		for x in range(0, breed):
			var rand := minf(1.0, (breed - x) / 3.0)
			var y1 := maxi(1, roundi(h - (1.0 - rand) * 2.4 + sin(x * 0.45) * 0.5))
			if z > 58: y1 = maxi(1, y1 - (z - 58))
			var k: Color = S[0] if Ruis.wolk(x * 2.0, z, 9.0, 3) > 0.36 else S[1]
			if p.get("spoor", false) and x in [4, 5, 9, 10] and z > 9: k = S[4] if x in [4, 9] else S[3]
			for y in range(maxi(0, y1 - (7 if x > breed - 3 else 3)), y1): v.append({"x": x, "y": y, "z": z, "k": k if y == y1 - 1 else S[1 if y > y1 - 4 else 2]})
	for z in [17, 28, 39, 50]:
		var h := roundi(42.6 * (1.0 - clampf((z - 13) / 48.0, 0.0, 1.0)))
		Vorm.bx(v, 12, h - 2, z, 2, 6, 2, HOUT[3])
		Vorm.bx(v, 12, h + 4, z, 2, 1, 2, S[0])
	return v

const _KOMMA := "muis@komma"

## Een dier uit de gebakken vellen, zodat Wolle en Komma precies zijn zoals overal.
static func _dier(wie: String, houding: String, r: int) -> Art.Plaat:
	var pad := "res://../../spel/beeld/dieren/" + wie
	var pl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json")).platen
	var n := "%s/%s/%d" % [wie, houding, r]
	if not pl.has(n): n = "%s/rust/%d" % [wie, r]
	var img := Image.new()
	img.load_png_from_buffer(FileAccess.get_file_as_bytes(pad + ".png"))
	img.convert(Image.FORMAT_RGBA8)
	var q: Dictionary = pl[n]
	return Art.Plaat.new(img.get_region(Rect2i(q.x, q.y, q.b, q.h)), q.dx, q.dy)

## De slee met Komma voorop en Wolle achterop, van de trapdeur naar de brievenkar: 0 glijdt, 1 vliegt, 2 plof, 3 Wolle zwaait. Voetpunt = voxel (0, 0), pixel (118, 140).
static func sleerit(p := {}) -> Art.Plaat:
	var k: int = p.beeld
	var m: Vector2i = [Vector2i(72, 128), Vector2i(50, 232), Vector2i(34, 314), Vector2i(34, 314)][k] - Vector2i(118, 140)
	var wolle := _dier("schaap", ["schrikA", "schrikB", "schrikA", "wuifA"][k], 3)
	var komma := _dier(_KOMMA, ["juichA", "schrikA", "juichA", "blijA"][k], 3)
	var lijst: Array = []
	var slee: Array = []
	var bak: Array = load("res://voorwerpen/afl3.gd").tabel()["slee_klein"].call({})
	for q in bak: slee.append({"x": -int(q["z"]), "y": q["y"], "z": q["x"], "k": q["k"]})
	if k < 2:
		lijst.append([Art.bak(slee), m.x, m.y])
		lijst.append([wolle, m.x + 11, m.y - 13])
		lijst.append([komma, m.x - 15, m.y - 2])
		for i in 16 if k == 0 else 26:                                             # opstuivende sneeuw achter de slee aan
			var a := Ruis.punt(i, 1, 3 + k)
			var g := [["ww", "ws"], [".w.", "wws", ".s."], ["w"]][i % 3] as Array
			var q := Vector2(22 + a * 40.0, -10.0 - a * (26.0 if k == 0 else 70.0) + (Ruis.punt(i, 2, 4) - 0.5) * 24.0)
			lijst.push_front([Teken.vel(g, {"w": S[0], "s": S[3]}, 0, 0), m.x + roundi(q.x), m.y + roundi(q.y)])
	else:
		# in de kar: wat onder de rand zit zie je niet
		var img := N.leeg_beeld(130, 130)
		var o := Vector2i(118 - 10, 140 - 230)                                   # beeldhoek (10 links van het beeld, rij 230)
		for q: Array in [[wolle, m.x + 14, m.y - 9 - (3 if k == 3 else 0)], [komma, m.x - 18, m.y - 3]]:
			var pl: Art.Plaat = q[0]
			img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(q[1] + pl.dx, q[2] + pl.dy) + Vector2i(128, -90))
		for y in 130:
			for x in 130:
				var bx := x - 10
				if y + 230 > 320 - absi(bx - 32) / 2: img.set_pixel(x, y, Color(0, 0, 0, 0))
		lijst.append([Art.Plaat.new(img, -128, 90), 0, 0])
		for i in 8:                                                                   # het pak sneeuw in de kar, tegen hen aan
			var x := -4 + i * 8
			var b := N.leeg_beeld(16, 12)
			N.bol(b, 7.5, 6, 6.5, 4.6, [S[0], S[1], S[3]])
			lijst.append([Art.Plaat.new(b, 0, 0), x - 118 + 2, 310 - absi(x - 26) / 2 - 140])
		for i in (44 if k == 2 else 6):
			var h := -PI * Ruis.punt(i, 1, 9)
			var r := 16.0 + Ruis.punt(i, 2, 9) * 40.0
			lijst.append([Teken.vel([["ww", "ws"], [".ww.", "wwws", "wwss", ".ss."], ["w"]][i % 3], {"w": S[0], "s": S[3]}, 0, 0), m.x + roundi(cos(h) * r), m.y - 14 + roundi(sin(h) * r)])
	return N.snij(N.M.samen(lijst))
