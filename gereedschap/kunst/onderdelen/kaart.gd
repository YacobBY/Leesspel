# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/kaart.png + .json: de kaart van het dal.   bak.sh kaart
##   dal                 het blad, 270 x 465 kunstpixels, alle plekken er al op getekend (voetpunt = linkerbovenhoek)
##   wolk/0..2           wolkjes over een plek waar het kind nog niet was; groot genoeg om het plaatje helemaal te bedekken
##   wolk/weg#0..2       zo lost een wolkje op (80 ms per beeldje)
##   hier#0..1           een speld: hier ben je (voetpunt = de punt)
##   gloed               een lichte rand om een plek die net open is
##   plek/<id>           het plaatje van een plek los (46 x 46), om te laten wippen of ergens anders te tonen
## In "plekken" staat per id: x, y = het midden in kunstpixels van het blad, wolk = welk wolkje, vlak = het tikvlak [x, y, b, h]
## (nergens over elkaar, elk minstens 33 x 33 kunstpixels = 44 css-px), top = waar de speld hoort.
## Een verhaal met eigen plekken heeft zijn eigen kaart, op hetzelfde land: zie kaarten.gd.
const Penseel := preload("res://tas/penseel.gd")
const Plekjes := preload("res://tas/plekjes.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Jaar := preload("res://kern/jaargetijde.gd")

const B := 270
const H := 465
## Midden van elke plek, in honderdsten van het blad.
const PLEKKEN := {
	"sneeuwtop": [15, 11], "sterrenwacht": [40, 12], "ruine": [25, 25], "moeras": [64, 15], "holleboom": [87, 21], "openplek": [70, 28],
	"molenbinnen": [9, 34], "molen": [24, 42], "moestuin": [45, 43], "bijenwei": [61, 51], "bosrand": [76, 41], "boomhut": [91, 34],
	"bakkerij": [12, 55], "zolder": [31, 52], "post": [44, 56], "markt": [27, 64], "vijver": [57, 63], "haven": [80, 59],
	"strand": [66, 75], "vuurtoren": [90, 70], "grot": [84, 88], "tunnel": [53, 90], "station": [19, 90], "kermis": [28, 77],
}
## Plekken die er pas later bij komen: ze staan NIET op het blad (`dal`), het spel zet hun plaatje er zelf bij als de aflevering ze kent.
const LATER := {"wagon": [10, 80], "hol": [43, 73]}
## Bij zo'n plek hoort haar weg in het plaatje zelf: pootjes van de tunnel naar het hol, in pixels vanaf het midden.
const LATER_WEG := {"hol": [[7, 23], [10, 29], [16, 34], [17, 41], [23, 45], [24, 52]]}
## De paden: van, naar en tussenpunten in pixels.
const WEGEN := [
	["markt", "bakkerij", []], ["markt", "post", [[104, 288]]], ["markt", "vijver", [[112, 304]]], ["markt", "molen", [[58, 270], [56, 236]]],
	["markt", "kermis", []], ["post", "zolder", []], ["vijver", "bosrand", [[192, 262], [198, 228]]], ["vijver", "haven", [[184, 292]]],
	["haven", "strand", [[190, 312]]], ["strand", "vuurtoren", [[208, 350], [226, 342]]], ["strand", "grot", [[182, 384], [204, 404]]],
	["bosrand", "openplek", []], ["bosrand", "boomhut", []], ["bosrand", "bijenwei", [[186, 214]]], ["openplek", "holleboom", [[214, 124]]],
	["openplek", "moeras", [[176, 104]]], ["molen", "molenbinnen", [[40, 178]]], ["molen", "moestuin", [[92, 206]]], ["molen", "ruine", [[72, 156]]],
	["moestuin", "bijenwei", [[142, 224]]], ["ruine", "sneeuwtop", [[46, 92]]], ["ruine", "sterrenwacht", [[92, 92]]],
	["kermis", "station", [[60, 392]]],
]
const SPOOR := [[51, 434], [84, 440], [116, 436], [143, 432], [178, 438], [226, 424]]
const ZEE := [[290, 262], [236, 268], [204, 282], [192, 300], [198, 322], [194, 350], [200, 376], [214, 388], [250, 392], [290, 386]]

## Wat er nu getekend wordt: de plekken en wegen van het hele dal, of die van een verhaal (kaarten.gd). Dan staat er niets op het blad zelf: elk plaatje is los,
## dus het spel zet het neer en laat het weg als de plek er niet (meer) is.
static var plekken: Dictionary = PLEKKEN      ## {plek: [x, y]}
static var wegen: Array = WEGEN
static var stippel: Array = []                ## ["van-naar", ...]: die weg is alleen een rij stippen (hij gaat pas later open)
static var los := false
static var ruim := false                      ## ook de kruin van een boom blijft van de paden af
static var koren: Array = []                  ## [[x, y, rx, ry], ...] in pixels: hier staat rijp koren op het blad
static var spoor: Array = []                  ## een eigen spoor, in pixels; leeg = dat van het gewone perron, als dat op de kaart staat
static var thuis := ""                        ## die plek heet op de kaart "Thuis", met een bordje eronder
static var onder := {}                        ## {plek: plaatje uit tas/plekjes.gd}: wat er op het blad te zien is als die plek er niet meer staat

static func midden(id: String) -> Vector2:
	return Vector2(roundf(plekken[id][0] * B / 100.0), roundf(plekken[id][1] * H / 100.0))

static func bak(uit: String) -> void:
	var platen := vel()
	var plek := {}
	var vlakken := tikvlakken()
	for id: String in plekken:
		platen["plek/" + id] = Art.Plaat.new(Plekjes.teken(id), -23, -23)
		plek[id] = gegevens(id, plek.size(), vlakken[id])
	for id: String in LATER:
		platen["plek/" + id] = _later(id)
		var m := Vector2i(roundi(LATER[id][0] * B / 100.0), roundi(LATER[id][1] * H / 100.0))
		plek[id] = {"x": m.x, "y": m.y, "wolk": "wolk/0", "vlak": [m.x - 17, m.y - 17, 34, 34], "top": [m.x, m.y - 16], "later": true}
	bewaar(uit + "/kaart", platen, plek)

## Het blad en alles wat er los bij hoort, zonder de plekken.
static func vel() -> Dictionary:
	var platen := {"dal": Art.Plaat.new(dal(), 0, 0)}
	for i in 3: platen["wolk/%d" % i] = Art.Plaat.new(wolk(i), -31, -28)
	for i in 3: platen["wolk/weg#%d" % i] = Art.Plaat.new(wolk_weg(i), -28, -26)
	for i in 2: platen["hier#%d" % i] = Art.Plaat.new(speld(i), -10, -27 - i)
	platen["gloed"] = Art.Plaat.new(gloed(), -26, -26)
	return platen

static func gegevens(id: String, i: int, v: Rect2i) -> Dictionary:
	var m := Vector2i(midden(id))
	return {"x": m.x, "y": m.y, "wolk": "wolk/%d" % (i % 3), "vlak": [v.position.x, v.position.y, v.size.x, v.size.y], "top": [m.x, m.y - 16]}

static func bewaar(pad: String, platen: Dictionary, plek: Dictionary, erbij := {}) -> void:
	var at := Teken.atlas(platen, 512)
	Teken.bewaar(at[0], pad + ".png")
	load("res://kern/bak.gd")._schrijf(pad + ".json", {"platen": at[1], "maat": [B, H], "plekken": plek}.merged(erbij))

## Een los plaatje met de zachte schaduw die een plek anders op het blad zelf krijgt.
static func met_schaduw(kern: Image) -> Art.Plaat:
	var img := Image.create_empty(46, 48, false, Image.FORMAT_RGBA8)
	for y in range(-5, 5):
		for x in range(-23, 21):
			if Vector2((x + 1) / 22.0, y / 4.6).length() <= 1.0 and 42 + y < 48: img.set_pixel(23 + x, 42 + y, Color(0, 0, 0, 0.13))
	img.blend_rect(kern, Rect2i(Vector2i.ZERO, kern.get_size()), Vector2i.ZERO)
	return Art.Plaat.new(img, -23, -23)

static func _later(id: String) -> Art.Plaat:
	var kern := Plekjes.teken(id)
	if not LATER_WEG.has(id): return Art.Plaat.new(kern, -23, -23)
	var img := Image.create_empty(54, 80, false, Image.FORMAT_RGBA8)
	img.blit_rect(kern, Rect2i(0, 0, 46, 46), Vector2i.ZERO)
	for q: Array in LATER_WEG[id]:
		var pas := Teken.vel(["d.d.", ".ddd", "dddd", ".dd."], {"d": Palet.AARDE[3]}).img
		img.blend_rect(pas, Rect2i(0, 0, 4, 4), Vector2i(23 + q[0] - 2, 23 + q[1] - 2))
	return Art.Plaat.new(img, -23, -23)

## Een draad van een plek naar een ander punt (de vliegerlijn van je bed), in het plaatje van die plek zelf: is de plek van de kaart, dan is de draad dat ook. `naar` in pixels van het blad.
static func met_lijn(pl: Art.Plaat, id: String, van: Array, naar: Array) -> Art.Plaat:
	var m := midden(id)
	var a := Vector2(van[0], van[1])
	var b := Vector2(naar[0], naar[1]) - m
	var r := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height()).expand(Vector2i(b)).grow(2)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	var n := int(a.distance_to(b) * 1.6)
	for i in n + 1:
		var f := float(i) / n
		var q := Vector2i((a.lerp(b, f) + Vector2(0, sin(PI * f) * 5.0)).floor()) - r.position
		for o: Vector2i in [Vector2i(0, 1), Vector2i(1, 1)]: img.set_pixelv(q + o, Color(Palet.HOUT[5], 0.55))
		for o: Vector2i in [Vector2i.ZERO, Vector2i(1, 0)]: img.set_pixelv(q + o, Palet.WITHOUT[0] if i / 6 % 2 else Palet.ROOD[2])
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Vlakken van 33 tot 46 breed en hoog die elkaar niet raken. Past het niet, dan is dat een fout: schuif de plekken uit elkaar.
static func tikvlakken() -> Dictionary:
	var uit := {}
	for id: String in plekken:
		var m := midden(id)
		var bb := 46.0
		var hh := 46.0
		for a: String in plekken:
			if a == id: continue
			var d := (midden(a) - m).abs()
			if d.x >= 46.0 or d.y >= 46.0: continue
			if d.x > d.y: bb = minf(bb, d.x)
			else: hh = minf(hh, d.y)
		bb = floorf(bb)
		hh = floorf(hh)
		if bb < 33 or hh < 33: push_error("kaart: %s staat te dicht op een ander (%d x %d)" % [id, bb, hh])
		var r := Rect2i(int(m.x - floorf(bb / 2)), int(m.y - floorf(hh / 2)), int(bb), int(hh))
		if r.position.x < 0: r.position.x = 0
		if r.end.x > B: r.position.x = B - r.size.x
		uit[id] = r
	return uit

# ------------------------------------------------------------------ het land

static func _ver_van(p: Vector2, veel: PackedVector2Array, dicht := true) -> float:
	var d := 1e9
	var n := veel.size()
	for i in (n if dicht else n - 1): d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, veel[i], veel[(i + 1) % n])))
	return -d if dicht and Geometry2D.is_point_in_polygon(p, veel) else d

static func _vec(l: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q in l: p.append(Vector2(q[0], q[1]))
	return p

static func _lijn(l: PackedVector2Array) -> PackedVector2Array:
	var c := Curve2D.new()
	for i in l.size():
		var voor := l[maxi(0, i - 1)]
		var na := l[mini(l.size() - 1, i + 1)]
		c.add_point(l[i], (voor - na) / 6.0, (na - voor) / 6.0)
	return c.tessellate(4, 6.0)

static func dal() -> Image:
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var zee := _vec(ZEE)
	var dam := _vec([[186, 356], [210, 351], [228, 344], [243, 340]])
	var beek := _lijn(_vec([[168, 304], [184, 312], [200, 308]]))
	var beek2 := _lijn(_vec([[152, 88], [148, 108], [136, 124], [130, 144]]))
	for y in H:
		for x in B:
			var p := Vector2(x + 0.5, y + 0.5)
			var g := Ruis.wolk(x, y, 26.0, 4)
			var w := p + Vector2(Ruis.vlek(x, y, 13.0, 21) - 0.5, Ruis.vlek(x, y, 13.0, 22) - 0.5) * 9.0
			img.set_pixel(x, y, _land(x, y, g))
			# zee, strand en beken
			if y > 250:
				var d := _ver_van(w, zee)
				var dd := _ver_van(w, dam, false) - 6.0
				if d < 9.0:
					var k: Color
					if d > 0.0 or dd < 0.0: k = Palet.ZAND[1] if d > 2.0 or dd < -2.0 else Palet.ZAND[2]
					else:
						var e := minf(-d, dd)
						k = Palet.WATER[1] if e < 2.2 else (Palet.WATER[2] if e < 8.0 else (Palet.WATER[3] if e < 24.0 else Palet.WATER[4]))
						if e > 4.0 and posmod(y, 9) == 3 and Ruis.vlek(x, y * 5.0, 9.0, 31) > 0.70: k = Palet.WATER[1] if e < 24.0 else Palet.WATER[2]
					if d <= 0.0 or d < 5.5 + g * 5.0: img.set_pixel(x, y, k)
			for bk in [[beek, 4.6], [beek2, 2.6]]:
				var d := _ver_van(w, bk[0], false)
				if bk[0] == beek2: d = minf(d, (Vector2((w.x - 124) / 15.0, (w.y - 154) / 8.0).length() - 1.0) * 9.0 + 2.6)
				if d < bk[1] + 1.2 and _ver_van(w, zee) > 0.0: img.set_pixel(x, y, Palet.ZAND[2] if d > bk[1] else (Palet.WATER[3] if d > 1.2 else Palet.WATER[2]))
	_koren(img)
	var zomer := img
	if Jaar.nu != "":
		zomer = img.duplicate()                                 # hieraan ziet _stempels() waar bos en wei is
		for y in H: for x in B: img.set_pixel(x, y, Jaar.kaartgrond(x, y, img.get_pixel(x, y)))
		_paden(zomer)
	_paden(img)
	_bruggen(img)
	_stempels(img, zomer)
	_papier(img)
	return img

## Rijpe akkers: goudgeel, in stroken schuin over elkaar, met een grillige rand en hier en daar een schoof.
static func _koren(img: Image) -> void:
	if koren.is_empty(): return
	const RIJP := [Color("#FBE3A0"), Color("#F5D383"), Color("#EBBE68"), Color("#D8A455")]
	for y in H:
		for x in B:
			var d := 9.0
			for q: Array in koren: d = minf(d, Vector2(float(x - q[0]) / q[2], float(y - q[1]) / q[3]).length())
			d += (Ruis.vlek(x, y, 17.0, 61) - 0.5) * 0.42 + (Ruis.vlek(x, y, 6.0, 62) - 0.5) * 0.12
			if d > 1.0 or not img.get_pixel(x, y) in Palet.GRAS + Palet.WEI: continue
			if d > 0.955: img.set_pixel(x, y, Palet.WEI[3])
			else:
				var akker := Ruis.heel(floori((x + y * 0.35) / 37.0), floori((y - x * 0.2) / 29.0), 5) % 3
				var rij := posmod(x + y * 2, 6) if akker == 0 else (posmod(x - y * 2, 6) if akker == 1 else posmod(y, 4) + 1)
				var t := (1 if akker < 2 else 0) + (1 if rij < 2 else 0) + (1 if Ruis.punt(x, y, 7) > 0.93 else 0)
				img.set_pixel(x, y, RIJP[mini(3, t)])

static func _land(x: int, y: int, g: float) -> Color:
	var u := g + (Ruis.punt(x, y, 5) - 0.5) * 0.06
	# hoog in het noordwesten: rots en sneeuw; noordoost: bos met een moeras; daaronder groene heuvels
	var hoog := 118.0 - y - maxf(0.0, x - 118.0) * 1.5 + (g - 0.5) * 46.0
	if hoog > 34.0: return Palet.SNEEUW[1] if u > 0.5 else Palet.SNEEUW[2]
	if hoog > 27.0: return Palet.STEEN[1]
	if hoog > 0.0: return Palet.ROTS[0] if u > 0.52 else (Palet.ROTS[1] if u > 0.3 else Palet.ROTS[2])
	if hoog > -5.0: return Palet.WEI[2]
	var nat := Vector2((x - 170) / 34.0, (y - 72) / 28.0).length() + (g - 0.5) * 0.7
	if nat < 1.0: return Palet.MOERAS[2] if u > 0.42 else Palet.MOERAS[3]
	if nat < 1.18: return Palet.MOERAS[1]
	var bos := x - 146.0 + (g - 0.5) * 50.0 - maxf(0.0, y - 190.0) * 1.7
	if bos > 0.0: return Palet.GRAS[3] if u > 0.46 else Palet.GRAS[4]
	if bos > -5.0: return Palet.GRAS[2]
	if y > 372 + g * 26: return Palet.WEI[2] if u > 0.5 else Palet.WEI[3]
	return Palet.GRAS[1] if u > 0.56 else (Palet.GRAS[2] if u > 0.3 else Palet.WEI[2])

static func _streep(img: Image, lijn: PackedVector2Array, dik: float, k: Color, over := []) -> void:
	if Jaar.nu != "": k = Jaar.kaartpad(k)
	for i in lijn.size() - 1:
		var n := maxi(1, int(lijn[i].distance_to(lijn[i + 1]) * 2.0))
		for j in n + 1:
			var p := lijn[i].lerp(lijn[i + 1], float(j) / n)
			var r := ceili(dik)
			for yy in range(-r, r + 1):
				for xx in range(-r, r + 1):
					var q := Vector2i(floori(p.x) + xx, floori(p.y) + yy)
					if q.x < 0 or q.y < 0 or q.x >= B or q.y >= H: continue
					if (Vector2(q) + Vector2(0.5, 0.5)).distance_to(p) <= dik / 2.0: img.set_pixelv(q, k)

static func paden() -> Array:
	var uit := []
	for w in wegen:
		var l := PackedVector2Array([midden(w[0]) + Vector2(0, 14)])
		for q in w[2]: l.append(Vector2(q[0], q[1]))
		l.append(midden(w[1]) + Vector2(0, 14))
		uit.append(_lijn(l))
	return uit

static func _stippen(img: Image, l: PackedVector2Array) -> void:
	var af := 0.0
	for i in l.size() - 1:
		var n := maxi(1, int(l[i].distance_to(l[i + 1]) * 2.0))
		for j in n:
			var q := l[i].lerp(l[i + 1], float(j) / n)
			if fposmod(af, 9.0) < 0.5:
				_streep(img, PackedVector2Array([q, q]), 4.8, Palet.HOUT[4])
				_streep(img, PackedVector2Array([q, q]), 2.8, Palet.GEEL[1])
			af += 0.5

static func _paden(img: Image) -> void:
	var alles := paden()
	var p: Array = []
	for i in wegen.size():
		if not "%s-%s" % [wegen[i][0], wegen[i][1]] in stippel: p.append(alles[i])
		else: _stippen(img, alles[i])
	for l in p: _streep(img, l, 6.4, Palet.ZAND[4])
	for l in p: _streep(img, l, 4.6, Palet.ZAND[1])
	for l in p:
		var af := 0.0
		for i in l.size() - 1:
			af += l[i].distance_to(l[i + 1])
			if int(af) % 3 == 0: _streep(img, PackedVector2Array([l[i], l[i]]), 1.0, Palet.ZAND[3])
	if spoor.is_empty() and not plekken.has("station"): return
	# het spoor van het station, door de tunnel, naar de grot
	var s := _lijn(_vec(spoor if not spoor.is_empty() else SPOOR))
	_streep(img, s, 6.0, Palet.ZAND[3])
	var over := 0.0
	for i in s.size() - 1:
		var stap := s[i].distance_to(s[i + 1])
		var d := (s[i + 1] - s[i]).normalized()
		var t := -over
		while t < stap:
			if t >= 0.0:
				var m := s[i] + d * t
				_streep(img, PackedVector2Array([m + d.orthogonal() * 3.4, m - d.orthogonal() * 3.4]), 1.6, Palet.HOUT[4])
			t += 5.0
		over = stap - (t - 5.0)
	for kant in [1.7, -1.7]:
		var r := PackedVector2Array()
		for i in s.size(): r.append(s[i] + (s[mini(i + 1, s.size() - 1)] - s[maxi(i - 1, 0)]).normalized().orthogonal() * kant)
		_streep(img, r, 1.0, Palet.STEEN[5])

static func _plak(img: Image, wat: Image, x: float, y: float) -> void:
	img.blend_rect(wat, Rect2i(Vector2i.ZERO, wat.get_size()), Vector2i(roundi(x), roundi(y)))

static func _bruggen(img: Image) -> void:
	# waar een pad over een beek gaat
	for q in [[190, 311]]:
		if not paden().any(func(l: PackedVector2Array) -> bool: return _ver_van(Vector2(q[0], q[1]), l, false) < 6.0): continue
		var t := Penseel.new(24, 18)
		t.bk(3, 5, 21, 13, Palet.HOUT, {"toon": 1})
		for x in [6, 9, 12, 15, 18]: t.st([[x, 6], [x, 12]], 0.9, [Palet.HOUT[3]], {"op": true})
		t.st([[2, 4.4], [22, 4.4]], 2.0, Palet.HOUT, {"toon": 4})
		t.st([[2, 13.6], [22, 13.6]], 2.0, Palet.HOUT, {"toon": 4})
		_plak(img, t.klaar(), q[0] - 12, q[1] - 9)

static func _stempels(img: Image, land: Image) -> void:
	var lijst: Array = []            # [rij van de voet, plaatje, x, y]
	var bezet: Array = []
	for id: String in plekken:
		var m := midden(id)
		bezet.append(Rect2(m - Vector2(25, 23), Vector2(50, 45)) if id != thuis else Rect2(m - Vector2(27, 24), Vector2(54, 62)))
		if not los: lijst.append([m.y + 19, Plekjes.teken(id), m.x - 23, m.y - 23, true])
		elif onder.has(id): lijst.append([m.y + 19, Plekjes.teken(onder[id]), m.x - 23, m.y - 23, false])
	for q in [[14, 304, 42, 42], [89, 330, 36, 24], [116, 370, 36, 24], [104, 142, 40, 24]]: bezet.append(Rect2(q[0], q[1], q[2], q[3]))
	var weg := paden()
	if plekken.has("station") or not spoor.is_empty(): weg.append(_lijn(_vec(spoor if not spoor.is_empty() else SPOOR)))
	var vrij := func(p: Vector2, r: float) -> bool:
		for q: Rect2 in bezet:
			if q.intersects(Rect2(p.x - r, p.y - r * 2.6, r * 2.0, r * 2.6)): return false
		for l: PackedVector2Array in weg:
			if _ver_van(p, l, false) < r + 2.0: return false
		return true
	var zee := _vec(ZEE)
	# bergen: een paar grote toppen achteraan
	for q in [[74, 40, 1], [76, 82, 2], [20, 98, 0], [142, 44, 2], [112, 100, 0], [140, 74, 1], [20, 28, 2], [106, 26, 0]]:
		var t := berg(q[2])
		var p := Vector2(q[0], q[1])
		if vrij.call(p, 9.0): lijst.append([p.y, t, p.x - 15, p.y - 27, false])
	# bos: dicht in het noordoosten, hier en daar een boom op de heuvels
	var staan: Array = []
	for i in 900:
		var p := Vector2(12 + Ruis.punt(i, 1, 40) * (B - 24), 36 + Ruis.punt(i, 2, 40) * (H - 60))
		var k := land.get_pixelv(Vector2i(p))
		var in_bos := k == Palet.GRAS[3] or k == Palet.GRAS[4]
		var hoog := k == Palet.ROTS[0] or k == Palet.ROTS[1] or k == Palet.ROTS[2] or k == Palet.SNEEUW[2]
		var wei := k == Palet.GRAS[1] or k == Palet.GRAS[2] or k == Palet.WEI[2] or k == Palet.WEI[3]
		if not (in_bos or hoog or wei): continue
		if wei and Ruis.punt(i, 3, 40) > 0.28: continue
		if hoog and Ruis.punt(i, 3, 40) > 0.4: continue
		var te := false
		for s: Vector2 in staan:
			if absf(s.x - p.x) < (9.0 if in_bos else 15.0) and absf(s.y - p.y) < (7.0 if in_bos else 13.0): te = true
		if te or not vrij.call(p, 6.0) or ruim and not (vrij.call(p - Vector2(0, 7), 6.0) and vrij.call(p - Vector2(0, 14), 6.0)): continue
		staan.append(p)
		lijst.append([p.y, boompje(i, 2 if hoog else (1 if in_bos and Ruis.punt(i, 4, 40) > 0.55 else 0)), p.x - 8, p.y - 18, false])
	# bloemenvelden, schapen, hooi, een bootje en een walvis
	for q in [[107, 342, 0], [134, 382, 1]]:
		lijst.append([q[1], veldje(q[2]), q[0] - 17, q[1] - 11, false])
	for q in [[100, 236], [84, 228], [24, 298], [132, 334], [150, 196], [96, 402]]:
		if vrij.call(Vector2(q[0], q[1]), 4.0): lijst.append([q[1], schaap(), q[0] - 7, q[1] - 9, false])
	lijst.append([372, walvis(), 232, 356, false])
	lijst.sort_custom(func(a, b): return a[0] < b[0])
	for l in lijst:
		if l[4]:                                                   # een zachte schaduw onder een plek
			for y in range(-5, 5):
				for x in range(-23, 21):
					if Vector2((x + 1) / 22.0, y / 4.6).length() > 1.0: continue
					var q := Vector2i(int(l[2]) + 23 + x, int(l[3]) + 42 + y)
					if q.x >= 0 and q.y >= 0 and q.x < B and q.y < H: img.set_pixelv(q, img.get_pixelv(q).darkened(0.13))
		_plak(img, l[1], l[2], l[3])
	_plak(img, windroos(), 6, 306)

static func berg(soort: int) -> Image:
	var t := Penseel.new(32, 30)
	var top := 4.0 + soort * 2.0
	t.vh([[1, 29], [9, 14], [15, top], [21, 13], [31, 29]], Palet.STEEN, {"toon": 3})
	t.vh([[15, top], [21, 13], [31, 29], [20, 29], [17, 16]], [Palet.STEEN[2]], {"op": true})
	t.vh([[15, top], [20.6, 12.6], [17.6, 12], [15.6, 15], [13, 12], [10, 13.4]], [Palet.SNEEUW[0]], {"op": true})
	return t.klaar()

static func boompje(zaad: int, soort: int) -> Image:
	var t := Penseel.new(17, 20)
	var r := 5.0 + Ruis.punt(zaad, 7, 3) * 1.6
	if soort == 0:
		t.bk(7.4, 13, 9.6, 19, Palet.HOUT, {"toon": 4})
		t.ov(8.5, 9.4, r, r + 0.6, Palet.LOOF, {"toon": 2 + int(Ruis.punt(zaad, 8, 3) * 2.0), "bol": true})
	else:
		t.bk(7.6, 15, 9.4, 19, Palet.HOUT, {"toon": 4})
		for i in 3: t.vh([[2.6 + i * 1.3, 16.4 - i * 4.2], [8.5, 9.6 - i * 4.0], [14.4 - i * 1.3, 16.4 - i * 4.2]], Palet.NAALD, {"toon": 2 if soort == 1 else 1})
	return t.klaar()

static func veldje(k: int) -> Image:
	var t := Penseel.new(34, 22)
	t.vh([[2, 18], [8, 3], [32, 3], [30, 18]], Palet.GRAS, {"toon": 3})
	var r: Array = [[Palet.ROZE, Palet.GEEL], [Palet.GEEL, Palet.ROOD], [Palet.LILA, Palet.ROZE]][k]
	for i in 4:
		var y := 5.4 + i * 3.6
		for x in range(4, 32, 2): t.stip([[x + i % 2, int(y)], [x + i % 2, int(y) + 1]], r[i % 2][1 + (x / 2) % 2 + 1] if t._haal(x + i % 2, int(y)) != null else Palet.GRAS[3])
	return t.klaar()

static func schaap() -> Image:
	var t := Penseel.new(15, 12)
	for x in [4, 9]: t.st([[x, 7], [x, 10.4]], 1.2, [Palet.HOUT[5]])
	t.ov(6.4, 5.4, 4.8, 3.6, Palet.WITHOUT, {"toon": 0, "bol": true})
	t.ov(11.4, 4.6, 2.1, 2.3, Palet.HOUT, {"toon": 4})
	return t.klaar()

static func walvis() -> Image:
	var t := Penseel.new(30, 24)
	t.slinger([[13, 9], [13, 4], [9, 2.4]], 1.6, [Palet.WATER[0]])
	t.slinger([[13, 9], [13, 4], [17, 2.4]], 1.6, [Palet.WATER[0]], {"lijn": false})
	t.vh([[3, 20], [3.6, 13], [9, 9.6], [16, 10], [21, 14.6], [24, 13], [23.4, 8], [26, 10], [29, 8.6], [27.6, 14], [24, 20]], Palet.BLAUW, {"toon": 3})
	t.stip([[8, 15], [8, 14]], Palet.HOUT[6])
	t.st([[2, 20.6], [28, 20.6]], 2.4, [Palet.WATER[1]], {"lijn": false})
	return t.klaar()

static func windroos() -> Image:
	var t := Penseel.new(36, 36)
	t.ring(18, 18, 13, 13, 2.0, Palet.ZAND, {"toon": 1})
	for i in 4:
		var h := TAU * i / 4.0 + PI / 4.0
		t.vh([[18 + cos(h) * 11, 18 + sin(h) * 11], [18 + cos(h + 1.2) * 4, 18 + sin(h + 1.2) * 4], [18 + cos(h - 1.2) * 4, 18 + sin(h - 1.2) * 4]], Palet.ZAND, {"toon": 2})
	for i in 4:
		var h := TAU * i / 4.0 - PI / 2.0
		var r := 16.4
		t.vh([[18 + cos(h) * r, 18 + sin(h) * r], [18 + cos(h + 0.8) * 5, 18 + sin(h + 0.8) * 5], [18, 18]], Palet.ROOD if i == 0 else Palet.BLAUW, {"toon": 2})
		t.vh([[18 + cos(h) * r, 18 + sin(h) * r], [18 + cos(h - 0.8) * 5, 18 + sin(h - 0.8) * 5], [18, 18]], Palet.ROOD if i == 0 else Palet.BLAUW, {"toon": 0, "lijn": false})
	t.ov(18, 18, 2.4, 2.4, Palet.GEEL, {"toon": 2})
	return t.klaar()

## Rafelrand van papier en twee vouwen.
static func _papier(img: Image) -> void:
	for y in H:
		for x in B:
			var rand := minf(minf(x, B - 1 - x), minf(y, H - 1 - y)) + (Ruis.vlek(x, y, 7.0, 51) - 0.5) * 2.6
			var k := img.get_pixel(x, y)
			if rand < 3.4: k = Palet.ZAND[0]
			elif rand < 4.6: k = Palet.ZAND[4]
			elif x == 90 or x == 180 or y == 155 or y == 310: k = k.darkened(0.07)
			elif x == 91 or x == 181 or y == 156 or y == 311: k = k.lightened(0.16)
			img.set_pixel(x, y, k)

# ------------------------------------------------------------------ los

static func wolk(i: int) -> Image:
	var t := Penseel.new(62, 58)
	var b: Array = [[[16, 34, 15, 15], [46, 34, 15, 15], [31, 21, 19, 18], [31, 41, 22, 15]], [[17, 25, 15, 15], [45, 28, 16, 17], [31, 40, 23, 16], [32, 19, 15, 15]],
		[[15, 36, 14, 14], [46, 31, 15, 16], [26, 22, 18, 17], [40, 19, 13, 14], [32, 41, 21, 15]]][i]
	for q in b: t.ov(q[0], q[1], q[2], q[3], [Palet.WITHOUT[0]], {"lijn": false})
	t.verf(Rect2i(0, 0, 62, 58), func(x: int, y: int, _k: Color):
		# bolle schaduw onder en links, per bol
		var beste := 9.0
		for q in b: beste = minf(beste, Vector2((x - q[0] - 2.5) / q[2], (y - q[1] + 3.5) / q[3]).length())
		var k: Color = Palet.SNEEUW[0] if beste < 0.78 else (Palet.SNEEUW[2] if beste < 1.0 else Palet.LILA[0].lerp(Palet.LILA[1], 0.35))
		return k if Jaar.nu != "winter" else k.lerp(Color("#A9B3DA"), 0.38))       # witte wolkjes zie je niet boven een wit dal
	return t.klaar()

static func wolk_weg(i: int) -> Image:
	var t := Penseel.new(56, 52)
	var r: float = [0.78, 0.52, 0.28][i]
	var uit := 1.0 + i * 0.22
	for q in [[14, 30, 12], [41, 31, 13], [28, 18, 14], [28, 38, 13]]:
		var p := Vector2(28, 28) + (Vector2(q[0], q[1]) - Vector2(28, 28)) * uit
		t.ov(p.x, p.y, q[2] * r, q[2] * r * 0.9, Palet.SNEEUW, {"toon": 1, "bol": true, "lijn": false})
	return t.klaar()

static func speld(i: int) -> Image:
	var t := Penseel.new(20, 30)
	t.vh([[3.6, 12], [16.4, 12], [10, 27.6]], Palet.ROOD, {"toon": 2})
	t.ov(10, 9.6, 7.8, 7.8, Palet.ROOD, {"bol": true, "toon": 1, "lijn": false})
	t.ov(10, 9.6, 3.6, 3.6, Palet.WITHOUT, {"toon": 0})
	return t.klaar()

static func gloed() -> Image:
	var img := Image.create_empty(52, 52, false, Image.FORMAT_RGBA8)
	for y in 52:
		for x in 52:
			var d := Vector2(x - 25.5, y - 25.5).length()
			if d < 25.5 and d > 19.0: img.set_pixel(x, y, Color(Palet.GEEL[0], 0.35 + 0.5 * (1.0 if d > 21.0 and d < 24.0 else 0.0)))
	return img
