# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/plakboek.png + .json: het tabje "Mijn jaar" in het boekje van Komma (seizoen, hoofdstuk 6).   bak.sh plakboek
##   tab/<naam>#0 en #1     vijf tabjes van 48 x 40 (lied sporen doelen lintjes jaar); 0 dicht, 1 open, zoals tab/... in boekje
##   kopje/<naam>           tekeningetje van Komma van 90 x 34 onder aan een bladzij: jaar regels stenen letters beestjes
##   fotolijst              216 x 166 met papieren hoekjes; de foto van 200 x 150 komt eronder op `vlak.foto`. fotolijst_leeg: nog niets geplakt
##   krabbel                124 x 70, voor een overgeslagen aflevering: Komma tekende zelf iets
##   vak                    60 x 24, het vakje voor een woord dat er nog niet is (een woord dat goed zit: woordsteen#1 uit leesding)
##   letter/S r t o e       28 x 32, losse houten letters om te schuiven; letter/leeg = de plek waar er nog een komt
## spel/beeld/plakboek_beestjes.png + .json
##   <plek>#0, <plek>#1     40 x 36, een beestje per plek: 0 in potlood, 1 ingekleurd (het spel laat 1 van onder af verschijnen)
## spel/beeld/plakboek_platen.png + .json
##   <aflevering>           200 x 150, de vaste foto voor wie een aflevering oversloeg (eigen onderdeel: bak.sh plakboek_platen)
## In "vlak", in kunstpixels van het blad van het boekje (270 x 465): tab_<naam>, fotolijst, foto (binnen de lijst).
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Knoppen := preload("res://tas/knoppen.gd")
const Leven := preload("res://onderdelen/leven.gd")
const Tas := preload("res://tas/tas.gd")
const Afl2 := preload("res://tas/afl2.gd")

const PAPIER := [Color("#FFFDF6"), Color("#FFF8E8"), Color("#F9EAD2"), Color("#E6D3B8"), Color("#CDB599")]
const TABS := {"lied": Palet.LILA, "sporen": Palet.HERFST, "doelen": Palet.MINT, "lintjes": Palet.ROZE, "jaar": Palet.BLAUW}
const POT := Color("#8F889C")

## plek -> [[plaat uit onderdelen/leven.gd, dx, dy], ...]
const BEESTJES := {
	"bakkerij": [["mus/pik/0", 0, 0]], "bijenwei": [["bij/vliegA/0", -6, 4], ["bij/vliegB/3", 8, -9]], "boomhut": [["vogeltje@mees/zingt/0", 0, 0]],
	"bosrand": [["eekhoorn/eetA/0", 0, 0]], "grot": [["vleermuis/vliegA/0", 0, 0]], "haven": [["vis/boog/0", -5, 3], ["vis/op/3", 8, -6]],
	"holleboom": [["egeltje@blad/rust/0", 0, 0]], "kermis": [["kuiken/piep/0", 0, 0]], "markt": [["merel/kijk/3", 0, 0]], "moeras": [["kikker/kwaak/0", 0, 0]],
	"moestuin": [["slak/rust/0", 0, 0]], "molen": [["kwikstaart/wip/0", 0, 0]], "molenbinnen": [["mot/rust/0", -9, 6], ["mot/vliegA/3", 7, 1], ["mot/vliegB/0", -2, -8], ["mot/rust/3", 4, 10]], "openplek": [["vlinder/rust/0", -7, 5], ["vlinder/vliegA/3", 7, -6]],
	"post": [["vogeltje/rust/0", 0, 0]], "ruine": [["huisslak/rust/0", 0, 0]], "sneeuwtop": [["sneeuwhoen/rust/0", 0, 0]], "station": [["zwaluw/vliegA/0", -8, 7], ["zwaluw/zeil/3", 7, 0], ["zwaluw/vliegB/0", -4, -9]],
	"sterrenwacht": [["vuurvlieg/aan/0", -6, 5], ["vuurvlieg/half/3", 8, -7]], "strand": [["krab/rust/0", 0, 0]], "tunnel": [["spin/rust/0", 0, 8], ["spin/dicht/0", 9, -3], ["spin/trap/3", -9, -6]], "vijver": [["eend/rust/0", 0, 0]],
	"vuurtoren": [["walvis#6", 0, 0]], "zolder": [["sok/kiek/0", 0, 0]]}

static func bak(uit: String) -> void:
	var ik = load("res://onderdelen/plakboek.gd")
	var kn: Dictionary = Knoppen.alle()
	var platen := {}
	var vlak := {"fotolijst": [28, 56, 216, 166], "foto": [8, 8, 200, 150]}
	var i := 0
	for n: String in TABS:
		for k in 2: platen["tab/%s#%d" % [n, k]] = Art.Plaat.new(tab(TABS[n], kn["knop/" + n] if n != "jaar" else icoon(), k == 1), 0, 0)
		vlak["tab_" + n] = [15 + i * 48, 4, 48, 40]
		i += 1
	for n in ["jaar", "regels", "stenen", "letters", "beestjes"]:
		var t := Penseel.new(90, 34)
		ik.call("kopje_" + n, t)
		platen["kopje/" + n] = Art.Plaat.new(t.klaar(), 0, 0)
	platen["fotolijst"] = Art.Plaat.new(lijst(true), 0, 0)
	platen["fotolijst_leeg"] = Art.Plaat.new(lijst(false), 0, 0)
	platen["krabbel"] = Art.Plaat.new(krabbel(), -62, -35)
	platen["vak"] = Art.Plaat.new(vak(), -30, -12)
	for l in ["S", "r", "t", "o", "e", ""]: platen["letter/" + (l if l != "" else "leeg")] = Art.Plaat.new(letter(l), -14, -16)
	_schrijf(platen, 640, uit + "/plakboek", {"vlak": vlak})
	platen = {}
	var leven := Leven.platen()
	for p: String in BEESTJES:
		var b := beestje(leven, BEESTJES[p], p)
		platen["%s#0" % p] = Art.Plaat.new(_potlood(b), -20, -18)
		platen["%s#1" % p] = Art.Plaat.new(b, -20, -18)
	_schrijf(platen, 410, uit + "/plakboek_beestjes", {})

static func _schrijf(platen: Dictionary, breed: int, pad: String, erbij: Dictionary) -> void:
	var at := Teken.atlas(platen, breed)
	Teken.bewaar(at[0], pad + ".png")
	load("res://kern/bak.gd")._schrijf(pad + ".json", {"platen": at[1]}.merged(erbij))

static func tab(r: Array, icoon_: Image, open: bool) -> Image:
	var t := Penseel.new(48, 40)
	var y := 1.0 if open else 5.0
	t.bk(1, y, 47, 52, PAPIER if open else r, {"rond": 6, "toon": 1})
	if open: t.bk(5, y + 2.4, 43, y + 5.4, [r[2]], {"rond": 1, "lijn": false})
	t.plak(icoon_, 12, int(y) + (9 if open else 3))
	return t.klaar()

## Vier vakjes: blad, vlok, bloem en zon. Een jaar in een pictogram.
static func icoon() -> Image:
	var t := Penseel.new(24, 24)
	t.bk(1.4, 1.4, 22.6, 22.6, PAPIER, {"rond": 3, "toon": 1})
	t.bk(3, 3, 11.4, 11.4, [Palet.GEEL[1]], {"rond": 1.4, "lijn": false})
	t.bk(12.6, 3, 21, 11.4, [Palet.BLAUW[1]], {"rond": 1.4, "lijn": false})
	t.bk(3, 12.6, 11.4, 21, [Palet.LOOF[1]], {"rond": 1.4, "lijn": false})
	t.bk(12.6, 12.6, 21, 21, [Palet.ROZE[1]], {"rond": 1.4, "lijn": false})
	t.vh([[4.4, 9.4], [5, 5.6], [8, 4.2], [10.2, 5], [9.4, 8], [6.4, 9.6]], [Palet.HERFST[3]], {"lijn": false})
	t.st([[4, 10.4], [8, 6.4]], 1.0, [Palet.HERFST[5]], {"lijn": false})
	for q in [[[16.8, 4], [16.8, 10.4]], [[13.8, 5.4], [19.8, 9]], [[19.8, 5.4], [13.8, 9]]]: t.st(q, 1.2, [Palet.WITHOUT[0]], {"lijn": false})
	for q in [[7.2, 14.6], [9.2, 16.6], [7.2, 18.6], [5.2, 16.6]]: t.ov(q[0], q[1], 1.6, 1.6, [Palet.ROZE[2]], {"lijn": false})
	t.ov(7.2, 16.6, 1.2, 1.2, [Palet.GEEL[2]], {"lijn": false})
	t.ov(16.8, 16.8, 2.6, 2.6, [Palet.GEEL[2]], {"lijn": false})
	for a in 8: t.stip([[int(16.8 + cos(a * PI / 4) * 3.9), int(16.8 + sin(a * PI / 4) * 3.9)]], Palet.GEEL[3])
	return t.klaar()

static func lijst(vol: bool) -> Image:
	var t := Penseel.new(216, 166)
	t.bk(1, 2, 215, 165, Palet.WITHOUT, {"toon": 0, "rond": 2})
	if not vol:
		t.bk(8, 8, 208, 158, [PAPIER[2]], {"lijn": false})
		for i in range(12, 202, 7): t.stip([[i, 12], [i + 1, 12], [i + 2, 12], [i, 153], [i + 1, 153], [i + 2, 153]], PAPIER[4])
		for i in range(14, 150, 7): t.stip([[12, i], [12, i + 1], [12, i + 2], [203, i], [203, i + 1], [203, i + 2]], PAPIER[4])
	# de hoekjes waar de foto in steekt
	var r := [Palet.BLAUW, Palet.ROZE, Palet.GEEL, Palet.MINT]
	for q in [[2, 3, 1, 1, 0], [214, 3, -1, 1, 1], [2, 164, 1, -1, 2], [214, 164, -1, -1, 3]]:
		t.vh([[q[0], q[1]], [q[0] + 24 * q[2], q[1]], [q[0], q[1] + 24 * q[3]]], r[q[4]], {"toon": 2})
		t.st([[q[0] + 18 * q[2], q[1] + 2.4 * q[3]], [q[0] + 2.4 * q[2], q[1] + 18 * q[3]]], 1.0, [r[q[4]][0]], {"lijn": false, "op": true})
	var img := t.klaar()
	if vol:                                    # een gat voor de foto; de hoekjes vallen eroverheen
		for y in range(8, 158):
			for x in range(8, 208):
				if img.get_pixel(x, y).is_equal_approx(Palet.WITHOUT[0]): img.set_pixel(x, y, Color(0, 0, 0, 0))
	return img

static func vak() -> Image:
	var t := Penseel.new(60, 24)
	t.bk(2, 2, 58, 22, [PAPIER[2]], {"rond": 4, "lijn": false})
	for i in range(6, 54, 5): t.stip([[i, 2], [i + 1, 2], [i + 2, 2], [i, 21], [i + 1, 21], [i + 2, 21]], POT)
	for y in range(6, 18, 5): t.stip([[2, y], [2, y + 1], [2, y + 2], [57, y], [57, y + 1], [57, y + 2]], POT)
	return t.klaar(false)

## De letters die van de borden verdwenen, elk in de verf van zijn bord. Een blokje hout van 28 x 32.
const LETTERS := {
	"S": [[[19.4, 10.4], [14, 8], [9.4, 10.6], [11.4, 14.6], [17.4, 17], [19, 21], [14.4, 24], [8.6, 21.6]]], "r": [[[10.6, 13], [10.6, 24]], [[10.8, 16.4], [14, 13.4], [18.4, 13.8]]],
	"t": [[[13, 8], [13, 21], [15.4, 24], [18.6, 23]], [[8.6, 13.4], [18.4, 13.4]]], "e": [[[9.4, 18.4], [18.4, 17.6], [16.6, 13.6], [12.2, 13], [9.2, 16.4], [9.8, 21.6], [14, 24], [18.2, 22.4]]]}
const VERF := {"S": Palet.BLAUW, "r": Palet.ROOD, "t": Palet.LILA, "o": Palet.MINT, "e": Palet.HERFST, "": Palet.STEEN}
static func letter(l: String) -> Image:
	var t := Penseel.new(28, 32)
	if l == "":
		t.bk(3, 3, 25, 28, [PAPIER[2]], {"rond": 3, "lijn": false})
		for i in range(6, 22, 5): t.stip([[i, 3], [i + 1, 3], [i, 27], [i + 1, 27]], POT)
		for i in range(6, 25, 5): t.stip([[3, i], [3, i + 1], [24, i], [24, i + 1]], POT)
		return t.klaar(false)
	t.bk(1.6, 3, 26.4, 31, Palet.HOUT, {"rond": 3, "toon": 4})
	t.bk(1.6, 1.4, 26.4, 28, Palet.HOUT, {"rond": 3, "toon": 1})
	t.verf(Rect2i(2, 2, 24, 26), func(x: int, y: int, k: Color): return Palet.HOUT[2] if k == Palet.HOUT[1] and Ruis.vlek(x * 6.0, y, 16.0, l.unicode_at(0)) > 0.70 else k)
	if l == "o": t.ring(14, 18.4, 6.4, 6.6, 3.0, [VERF[l][4]], {"lijn": false})
	else: for s in LETTERS[l]: t.slinger(s, 3.6, [VERF[l][4]], {"lijn": false})
	if l == "o": t.ring(14, 17.8, 5.6, 5.8, 1.6, [VERF[l][2]], {"lijn": false, "van": 180.0, "tot": 360.0})
	else: for s in LETTERS[l]: t.slinger(s.map(func(q): return [q[0], q[1] - 0.6]), 2.0, [VERF[l][2]], {"lijn": false})
	return t.klaar()

static func beestje(leven: Dictionary, lijst_: Array, plek: String) -> Image:
	var img := Image.create_empty(40, 36, false, Image.FORMAT_RGBA8)
	for q in lijst_:
		if not leven.has(q[0]):
			push_error("plakboek: beestje '%s' voor %s bestaat niet" % [q[0], plek])
			continue
		var b: Image = leven[q[0]].img
		img.blend_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i(20 + q[1] - b.get_width() / 2, 18 + q[2] - b.get_height() / 2))
	return img

## Alleen de lijnen en een beetje grijs, zoals Komma het in potlood tekende.
static func _potlood(bron: Image) -> Image:
	var img: Image = bron.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				if c.a > 0.0: img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var rand := false
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + o
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height() or bron.get_pixelv(q).a < 0.5: rand = true
			var l := c.r * 0.30 + c.g * 0.59 + c.b * 0.11
			img.set_pixel(x, y, POT if rand or l < 0.42 else (PAPIER[3].lerp(POT, 0.25) if l < 0.62 else (PAPIER[2] if l < 0.8 else PAPIER[0])))
	return img

# ------------------------------------------------------------------ wat Komma zelf tekende, met potlood en een kleurtje

static func _pot(t: Penseel, p: Array, dik := 1.2) -> void: t.slinger(p, dik, [POT], {"lijn": false})

## Voor een aflevering die je oversloeg: Komma die op je wacht, met een kaasje, en een vraagteken in een wolkje.
static func krabbel() -> Image:
	var t := Penseel.new(124, 70)
	_pot(t, [[6, 62], [40, 64], [80, 61], [118, 63]], 1.6)
	# de muis
	for x in [30.0, 50.0]:
		t.ring(x, 22, 9, 9, 1.4, [POT], {"lijn": false})
		t.ov(x, 22.6, 5, 5, [Palet.ROZE[1]], {"lijn": false})
	t.ov(40, 34, 13.4, 12, [PAPIER[0]], {"lijn": false})
	t.ring(40, 34, 13.4, 12, 1.4, [POT], {"lijn": false})
	for x in [35, 44]: t.ov(x + 0.4, 33, 1.5, 2.2, [Color("#5B4A55")], {"lijn": false})
	t.ov(40, 38, 1.8, 1.3, [Palet.ROZE[3]], {"lijn": false})
	_pot(t, [[36, 41], [38, 43], [40, 43.6], [42, 43], [44, 41]])
	_pot(t, [[32, 45], [29, 54], [32, 62]], 1.4)
	_pot(t, [[48, 45], [51, 54], [48, 62]], 1.4)
	_pot(t, [[50, 58], [58, 60], [64, 54], [61, 48]], 1.4)
	t.vh([[31, 45], [49, 45], [40, 51]], [Palet.GEEL[2]], {"lijn": false})
	# een kaasje
	t.vh([[70, 62], [92, 52], [98, 56], [98, 62]], [Palet.GEEL[1]], {"lijn": false})
	_pot(t, [[70, 62], [92, 52], [98, 56], [98, 62], [70, 62.4]], 1.4)
	for q in [[80, 59.6, 1.6], [90, 57, 2.0]]: t.ring(q[0], q[1], q[2], q[2], 1.0, [Palet.GEEL[4]], {"lijn": false})
	# wolkje met een vraagteken
	for q in [[58, 24, 1.6], [64, 20, 2.4]]: t.ring(q[0], q[1], q[2], q[2], 1.2, [POT], {"lijn": false})
	_pot(t, [[74, 22], [70, 15], [76, 9], [84, 5], [94, 6], [102, 8], [106, 15], [102, 23], [92, 26], [82, 26], [74, 22]], 1.4)
	_pot(t, [[84, 12], [88, 9.4], [92, 12], [89, 16], [88.6, 18.4]], 2.0)
	t.ov(88.8, 22, 1.3, 1.3, [POT], {"lijn": false})
	return t.klaar(false)

## De vijf dingen van de vliegerstaart, aan een touwtje.
static func kopje_jaar(t: Penseel) -> void:
	_pot(t, [[2, 10], [22, 15], [45, 11], [68, 15], [88, 9]], 1.4)
	t.plak(Afl2.blad(Afl2.GOUD), 2, 12)
	for i in 3:
		var a := i * PI / 3.0 + PI / 6.0
		t.st([[32 - cos(a) * 6.4, 21 - sin(a) * 6.4], [32 + cos(a) * 6.4, 21 + sin(a) * 6.4]], 1.8, [Palet.BLAUW[2]], {"lijn": false})
	var p: Array = []
	for i in 10:
		var r := 7.0 if i % 2 == 0 else 3.0
		p.append([48 + cos(i * PI / 5 - PI / 2) * r, 20 + sin(i * PI / 5 - PI / 2) * r])
	t.vh(p, Palet.GEEL, {"toon": 2})
	t.vh([[63.6, 13], [68, 20.6], [67, 25], [63.6, 27], [60.2, 25], [59.2, 20.6]], Palet.BLAUW, {"toon": 2})
	t.vh([[80, 29], [73.4, 21.6], [73.6, 17.6], [76.8, 16], [80, 18.6], [83.2, 16], [86.4, 17.6], [86.6, 21.6]], Palet.ROZE, {"toon": 2})

## Het potlood van Komma en een regel met een streep eronder.
static func kopje_regels(t: Penseel) -> void:
	for q in [[6, 9, 42], [6, 17, 50], [6, 25, 34]]: _pot(t, [[q[0], q[1]], [q[0] + 10, q[1] - 1.4], [q[0] + 22, q[1] + 1], [q[2], q[1] - 0.6]], 1.8)
	_pot(t, [[5, 31], [30, 30], [56, 31.4]], 1.2)
	t.st([[60, 27], [80, 9]], 5.4, Palet.GEEL, {"toon": 2})
	t.st([[79.4, 9.6], [82.6, 6.8]], 5.4, Palet.ROZE, {"toon": 2})
	t.vh([[56, 31], [58, 24.8], [62.2, 29.2]], Palet.HOUT, {"toon": 1})
	t.stip([[56, 30], [57, 30], [57, 29]], Color("#5B4A55"))

## Vijf stenen op een rij, de laatste nog van potlood.
static func kopje_stenen(t: Penseel) -> void:
	for i in 4:
		t.vh([[3 + i * 18, 22], [6 + i * 18, 15], [13 + i * 18, 14 - i % 2], [18 + i * 18, 18], [17.4 + i * 18, 27], [10 + i * 18, 30], [4 + i * 18, 28]], Palet.STEEN, {"toon": 1 + i % 2})
		t.st([[7 + i * 18, 21], [14 + i * 18, 21]], 1.2, [Palet.STEEN[5]], {"lijn": false})
		t.st([[7 + i * 18, 24.4], [11 + i * 18, 24.4]], 1.2, [Palet.STEEN[5]], {"lijn": false})
	_pot(t, [[75, 22], [77, 15], [84, 14], [88, 19], [87, 27], [80, 30], [75, 27], [75, 22]], 1.2)

static func kopje_letters(t: Penseel) -> void:
	for i in 3:
		var img := letter(["S", "r", "t"][i])
		img.resize(28, 32, Image.INTERPOLATE_NEAREST)
		t.plak(img, 1 + i * 30, [2, 0, 2][i])

static func kopje_beestjes(t: Penseel) -> void:
	var l := Leven.platen()
	for q in [["slak/rust/0", 14, 20], ["vlinder/vliegA/0", 42, 10], ["mus/rust/3", 70, 20]]:
		var b: Image = l[q[0]].img
		t.plak(b, q[1] - b.get_width() / 2, q[2] - b.get_height() / 2)
	_pot(t, [[2, 32], [30, 31], [60, 32.4], [88, 31]], 1.4)
