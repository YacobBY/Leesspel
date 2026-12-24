# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat op het vliegerfeest bij de molen staat: de molen met lampions aan zijn wieken, de tafels, de soep, de teil, de hooiwagen als bank, de slaapsteen, het snoer lampjes,
## de slingers, de maan met zijn twee regels, en jouw bed aan vijf vliegers. `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Maat := preload("res://kern/gasten_maat.gd")
const Penseel := preload("res://tas/penseel.gd")
const Molen := preload("res://plekken/molen/modellen.gd")
const Wagon := preload("res://plekken/wagon/modellen.gd")
const Kras := preload("res://plekken/kristalgang/modellen.gd")
const Fig5 := preload("res://kern/figuren5.gd")
const Tex := preload("res://plekken/molen_feest/texturen.gd")

const OOG := Color("#4A3F47")
const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const NAAF := 72
const DAMP := Color(0.07, 0.07, 0.47, 0.22)
## Lampions: [licht, kleur, donker].
const LAMPION := [[Color("#F9B9A8"), Color("#DE6F62"), Color("#BE5555")], [Color("#FFEFB4"), Color("#F6CF66"), Color("#D9A648")], [Color("#C2E8D6"), Color("#7ABCA6"), Color("#5D9E8D")],
	[Color("#B5D8F2"), Color("#6A9CCF"), Color("#527EB2")], [Color("#FBCBD5"), Color("#E0879E"), Color("#C06A86")]]
const LEVEND := ["wieken", "pan", "koor", "maan", "bed_lucht"]

static func tabel() -> Dictionary:
	return {"molen": molen, "wieken": wieken, "deurlampion": deurlampion, "maan": maan, "tafel": tafel, "eten": eten, "tafel_rond": tafel_rond, "eten_rond": eten_rond, "pan": pan, "vuurtje": vuurtje, "teil": teil, "koor": koor,
		"hooiwagen": hooiwagen, "slaapsteen": Molen.slaapsteen, "steen_heel": steen_heel, "molshoop": Molen.molshoop, "kleedje": kleedje, "stoel": stoel, "sok": sok, "koelte": koelte, "ladder": ladder, "paal": paal,
		"snoer": snoer, "slinger": slinger, "vliegers_koren": vliegers_koren, "bed_lucht": bed_lucht, "bed_lijn": bed_lijn, "stoklamp": stoklamp, "bed_koren": bed_koren, "halmen": halmen, "koren_voor": koren_voor, "beestje": beestje, "leeg": leeg}

static func leeg(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
static func _nieuw(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func _stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _snij(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	return leeg() if r.size.x == 0 else Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)

## Platen over elkaar: [[plaat, dx, dy], ...].
static func samen(l: Array) -> Art.Plaat:
	var r := Rect2i()
	for i in l.size():
		var q := Rect2i(l[i][0].dx + l[i][1], l[i][0].dy + l[i][2], l[i][0].img.get_width(), l[i][0].img.get_height())
		r = q if i == 0 else r.merge(q)
	var img := _nieuw(r.size.x, r.size.y)
	for q in l: img.blend_rect(q[0].img, Rect2i(Vector2i.ZERO, q[0].img.get_size()), Vector2i(q[0].dx + q[1], q[0].dy + q[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

static func _lijn(img: Image, a: Vector2, b: Vector2, k: Color) -> void:
	var n := ceili(maxf(absf(b.x - a.x), absf(b.y - a.y)))
	for i in n + 1:
		var q := Vector2i(a.lerp(b, float(i) / maxi(1, n)).round())
		_stip(img, q.x, q.y, k)

# ------------------------------------------------------------------ lampions

## Een ronde lampion in pixels; (x, y) is het haakje. aan: hij brandt, met een zachte gloed eromheen.
static func _lampion(img: Image, x: int, y: int, i: int, aan: bool, groot := false, flink := true) -> void:
	var c: Array = LAMPION[posmod(i, 5)]
	var vorm := ["..hh..", ".dccd.", "dcaccd", "dcaccd", "dccccd", ".dccd.", "..hh.."] if groot else [".hh.", "dccd", "dacd", "dccd", ".hh."]
	var m := Vector2(x + 0.5, y + (3.5 if groot else 2.5))
	if aan:
		var r := (8.6 if groot else 6.2) - (0.0 if flink else 1.4)
		for dy in range(-12, 13): for dx in range(-12, 13):
			var d := Vector2(dx, dy).length() / r
			var q := Vector2i(m) + Vector2i(dx, dy)
			if d > 1.0 or q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height() or img.get_pixelv(q).a > 0.4: continue
			img.set_pixelv(q, Color((c[1] as Color).lerp(Palet.LICHT, 0.6), 0.30))
	var kl := {"h": HOUT[5], "a": c[0], "c": c[1], "d": c[2]}
	if aan: kl = {"h": HOUT[4], "a": Palet.LICHT, "c": (c[0] as Color).lerp(Palet.LICHT, 0.35), "d": c[1]}
	var b: int = vorm[0].length()
	for j in vorm.size(): for k in b:
		if vorm[j][k] != ".": _stip(img, x - b / 2 + 1 + k, y + j, kl[vorm[j][k]])

# ------------------------------------------------------------------ de molen

## De molen van altijd, met een krans van koren op de deur en vlaggetjes om het hek van de omloop.
static func molen(p := {}) -> Array:
	var v: Array = Molen.molen(p)
	for i in 26:                                                 # vlaggetjes langs de twee kanten van het hek die je ziet
		var a := 19 - i
		if posmod(i, 3) == 2: continue
		var k: Color = [Palet.ROOD[1], WIT[0], Palet.BLAUW[2], Palet.GEEL[1], Palet.MINT[2]][posmod(i / 3, 5)]
		for kant in 2:
			if absi(a) > 8: continue
			for h in (3 if posmod(i, 3) == 0 else 2):
				var q := [20, 31 - h, a] if kant == 0 else [a, 31 - h, 20]
				Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, k)
	return v

## De wieken van de molen, en langs elke wiek een snoer van vijf lampions. Alle vier gelijk: na een kwartslag (acht beeldjes) klopt het weer.
## aan: ze branden. een: alleen de lampion aan de punt van de bovenste wiek.
static func wieken(p := {}) -> Art.Plaat:
	var pl := Art.bak(Molen.wieken(p))
	var hoek := deg_to_rad(float(p.get("stand", 8.0 + 11.25 * int(p.get("beeld", 0)))))
	var ruim := 16
	var img := _nieuw(pl.img.get_width() + ruim * 2, pl.img.get_height() + ruim * 2)
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(ruim, ruim))
	var nul := Vector2(ruim - pl.dx, ruim - pl.dy)
	for w in 4:
		var h := hoek + w * PI / 2.0
		var u := Vector2(-cos(h), sin(h))                          # (z, y)
		var m := Vector2(sin(h), cos(h))
		var vorig := Vector2.ZERO
		for i in 5:
			var q := u * (11.0 + i * 6.2) + m * 2.6
			var px := (nul + Vector2(-2.0 * q.x + 2.0, q.x - 2.0 * q.y)).round()
			if i > 0:
				for s in 9:                                          # het snoer, met een boogje
					var t := s / 8.0
					var r := vorig.lerp(px, t) + Vector2(0, sin(PI * t) * 2.0)
					_stip(img, roundi(r.x), roundi(r.y), HOUT[6])
			vorig = px
		for i in 5:
			var q := u * (11.0 + i * 6.2) + m * 2.6
			var px := (nul + Vector2(-2.0 * q.x + 2.0, q.x - 2.0 * q.y)).round()
			_lampion(img, int(px.x), int(px.y), i, p.get("aan", false) or (p.get("een", -1) == 5 * w + i), i == 4, posmod(i + int(p.get("beeld", 0)) / 3, 2) == 0)
	return _snij(img, -int(nul.x), -int(nul.y))

## Een lampion aan een kromme stok, in de grond gestoken.
static func stoklamp(p := {}) -> Art.Plaat:
	var img := _nieuw(40, 60)
	var om: int = p.get("kant", 1)
	for y in range(8, 54): for x in 2: _stip(img, 20 + x - (om * 2 if y < 14 else 0), y, HOUT[3 if x else 5])
	_lijn(img, Vector2(20 - om * 2, 8), Vector2(20 + om * 8, 6), HOUT[4])
	_lijn(img, Vector2(20 - om * 2, 9), Vector2(20 + om * 8, 7), HOUT[5])
	_lampion(img, 20 + om * 8, 8, p.get("kleur", 0), p.get("aan", false), true)
	return _snij(img, -20, -53)

static func deurlampion(p := {}) -> Art.Plaat:
	var img := _nieuw(30, 34)
	_lijn(img, Vector2(15, 6), Vector2(15, 12), HOUT[5])
	_lampion(img, 14, 12, 0, p.get("aan", false), true)
	return _snij(img, -15, -6)

# ------------------------------------------------------------------ de maan, met twee regels

static func maan(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("nacht", false)
	const R := 23.0
	var img := _nieuw(76, 76)
	var kl: Array = [Color("#FFFDF4"), Color("#F8F1DE"), Color("#EBE2D3"), Color("#D9D3D6")] if not nacht else [Color("#FFF3CF"), Color("#FFF3CF"), Color("#EFE0C4"), Color("#EFE0C4")]
	var inkt := Color("#8C97BE") if not nacht else Color("#8A7F9E")
	for y in 76: for x in 76:
		var q := Vector2(x - 37.5, y - 37.5)
		var d := q.length()
		if d <= R:
			var i := 0 if (q - Vector2(5, -5)).length() < R * 0.74 else (1 if (q - Vector2(2, -2)).length() < R * 0.90 else 2)
			for k: Array in [[-13, -9, 4.5], [12, 12, 5.0], [-5, 16, 3.2], [15, -8, 2.8], [-1, -17, 2.4]]:
				var e := (q - Vector2(k[0], k[1])).length()
				if e < k[2]: i = mini(3, i + (2 if q.x - k[0] + k[1] - q.y > k[2] * 0.7 else 1))
			img.set_pixel(x, y, kl[i])
		elif nacht and d < R + 10.0 and (d < R + 4.5 or (x + y) % 2 == 0): img.set_pixel(x, y, Color(0.80, 0.83, 0.98, 0.34 if d < R + 4.5 else 0.22))
		elif not nacht and d < R + 1.0: img.set_pixel(x, y, Color(0.75, 0.80, 0.90, 0.5))
	for r: Array in [[-5, "xxx.xx.xxxx.xx"], [1, ".xxxx.xx.xxx.."]]:       # wat erop staat
		for i in r[1].length():
			if r[1][i] != "x": continue
			var x: int = 24 + i * 2
			var y: int = 37 + r[0]
			for q in [[0, 0], [1, 0], [0, 1]] if (i * 7 + r[0]) % 3 else [[0, 0], [1, 0], [1, -1]]: _stip(img, x + q[0], y + q[1], inkt)
	return _snij(img, -38, -38)

# ------------------------------------------------------------------ de tafels

const DOEK := [Color("#FFFDF6"), Color("#F5EFE8"), Color("#E3DCE4")]

## Een wit kleed over een tafel van x0 tot x1 en z0 tot z1, met een gekleurde rand en een zoom in bogen.
static func _kleed(v: Array, x0: int, x1: int, z0: int, z1: int, y: int, rand: Color) -> void:
	for x in range(x0, x1 + 1): for z in range(z0, z1 + 1):
		var kant := x == x1 or z == z1 or x == x0 or z == z0
		Vorm.bx(v, x, y, z, 1, 1, 1, DOEK[0] if not kant else DOEK[1])
		if x == x1 or z == z1:
			var a := z if x == x1 else x
			var lang: int = 7 + [0, 1, 2, 2, 1][posmod(a, 5)]
			for h in lang: Vorm.bx(v, x, y - 1 - h, z, 1, 1, 1, rand if h >= lang - 2 and h < lang - 1 else (DOEK[1] if posmod(a, 5) in [2, 3] else DOEK[2]))

static func _bord(v: Array, x: float, y: int, z: float, r := 2.4, k := WIT[0]) -> void:
	Vorm.cil(v, x, y, z, r, 1, k)
	if r > 1.5: for q in [[0, 0], [1, 0], [0, 1], [-1, 0], [0, -1]]: Vorm.verf(v, x + q[0], x + q[0], y, y, z + q[1], z + q[1], Palet.BLAUW[0])

static func _stapel(v: Array, x: float, y: int, z: float, n: int, r := 2.4) -> void:
	for i in n: Vorm.cil(v, x, y + i, z, r, 1, WIT[0] if i % 2 else Palet.BLAUW[1])

const TX := 14                                                 ## de lange tafel is twee keer TX lang (langs x) en twee keer TZ diep
const TZ := 5
const TH := 12

## De lange tafel, gedekt en leeg: een rij borden, twee stapels en een heel klein bordje op de hoek voor de muis.
## beeld 1, 2: een mus op de rand kijkt, en pikt.
static func tafel(p := {}) -> Art.Plaat:
	var v: Array = []
	for x in [-TX + 1, TX - 2]: for z in [-TZ + 1, TZ - 2]: Vorm.bx(v, x, 0, z, 2, TH, 2, HOUT[4])
	_kleed(v, -TX, TX, -TZ, TZ, TH, Palet.ROOD[2])
	for i in 5: _bord(v, -11 + i * 5, TH + 1, 2.4)
	_bord(v, 12.6, TH + 1, -1, 1.2, Palet.GEEL[1])                         # voor de muis
	_stapel(v, -11, TH + 1, -2.6, 6)
	_stapel(v, -5.6, TH + 1, -2.8, 4)
	for i in 3: Vorm.bx(v, i * 3, TH + 1, -3, 2, 3, 2, [Palet.MINT[2], Palet.ROZE[2], Palet.BLAUW[2]][i])
	for i in 3: Vorm.bx(v, i * 3, TH + 3, -3, 2, 1, 2, WIT[2])
	var pl := Art.bak(v)
	var k := int(p.get("beeld", 0))
	if k == 0: return pl
	return samen([[pl, 0, 0], [_mus(k == 2), 14, -12]])

static func _mus(pikt: bool) -> Art.Plaat: return _uit_atlas("leven", "mus/pik/3" if pikt else "mus/rust/3")

## Wat er op het feest op de lange tafel staat; hoort precies op de plaats van de tafel.
static func eten(_p := {}) -> Array:
	var v: Array = []
	var y := TH + 1
	for i in 5:                                                   # op elk bord iets anders
		var x := -11 + i * 5
		match i % 3:
			0: Vorm.ell(v, x, y + 1.4, 2.4, 1.8, 1.4, 1.8, Palet.HERFST[1], {"ymin": y + 1})
			1:
				Vorm.bx(v, x - 1, y + 1, 1, 3, 2, 3, Palet.HERFST[2])
				Vorm.bx(v, x - 1, y + 3, 1, 3, 1, 3, Palet.ROZE[1])
			2: for q in [[-1, 1], [0, 3], [1, 1]]: Vorm.bx(v, x + q[0], y + 1, q[1], 1, 2, 1, Palet.ROOD[1])
	for i in 3: Vorm.ell(v, 8.0 + i * 2.0, y + 1.4 + (i % 2), -2.6, 2.0, 1.8, 1.8, Palet.HERFST[[2, 1, 3][i]], {"ymin": y})      # broodjes
	for h in 7: Vorm.cil(v, 2.6, y + h, -3.0, 3.6 - h / 2 * 0.7, 1, [WIT[0], Palet.ROZE[1]][h % 2])                  # een taart in lagen
	Vorm.bx(v, 2, y + 7, -3, 1, 2, 1, Palet.ROOD[2])
	return v

const RR := 8.0

## De ronde tafel: het kleed hangt in plooien, met een stapel kommen en lepels in een pot.
static func tafel_rond(_p := {}) -> Array:
	var v: Array = []
	for y in range(1, 12):
		var r := RR + (0.5 if y < 4 else 0.0)
		for x in range(-11, 12): for z in range(-11, 12):
			var d := Vector2(x, z).length()
			if d > r or (d < r - 1.8 and y < 11): continue
			var a := posmod(roundi(atan2(z, x) * 9.0), 4)
			Vorm.bx(v, x, y, z, 1, 1, 1, DOEK[0] if y == 11 and d < r - 1.0 else (Palet.BLAUW[2] if y in [2, 3] and a != 0 else DOEK[1 if a else 2]))
	for i in 3: _stapel(v, [-4.0, 1.5, -1.0][i], 12, [2.0, -4.0, -2.6][i], [5, 3, 7][i], 2.2)
	Vorm.cil(v, 4.4, 12, 2.4, 1.6, 4, Palet.MINT[2])
	for q in [[4, 1], [5, 3], [3, 3]]: Vorm.bx(v, q[0], 16, q[1], 1, 3, 1, Palet.STEEN[2])
	return v

static func eten_rond(_p := {}) -> Array:
	var v: Array = []
	for h in 4: Vorm.cil(v, 2.2, 12 + h, 4.6, 3.2, 1, [Palet.HERFST[2], WIT[0], Palet.HERFST[1], Palet.ROZE[1]][h])
	for q in [[0, 4], [2, 6], [4, 4], [2, 3]]: Vorm.bx(v, q[0], 16, q[1], 1, 1, 1, Palet.ROOD[2])
	return v

# ------------------------------------------------------------------ de soep

static func vuurtje(p := {}) -> Array:
	var v: Array = []
	for i in 9:
		var a := i * TAU / 9.0
		Vorm.ell(v, cos(a) * 6.6, 0.8, sin(a) * 6.6, 1.8, 1.6, 1.8, Palet.STEEN[2 + i % 2], {"ymin": 0})
	for q in [[-3, 2], [2, -3], [0, 0]]: Vorm.tak(v, Vector3(q[0] - 3, 1, q[1]), Vector3(q[0] + 3, 1, q[1] + 1), 0.6, HOUT[5])
	for q in [[4, 4, 3], [5, 0, 4], [0, 5, 4], [3, 2, 2]]: Vorm.bx(v, q[0], 1, q[1], 1, q[2], 1, Palet.VUUR if p.get("aan", true) else Palet.HERFST[2])
	return v

## De grote pan. beeld 0 tot 2: de damp gaat omhoog. deksel 1: hij wipt; 2: er kijkt een kikker uit; 3: hij proeft.
static func pan(p := {}) -> Art.Plaat:
	var v: Array = []
	var bl: Array = Palet.BLAUW
	var k := int(p.get("deksel", 0))
	Vorm.cil(v, 0, 4, 0, 6.4, 1, bl[4])
	for y in range(5, 15): Vorm.cil(v, 0, y, 0, 7.2 if y < 13 else 7.6, 1, bl[3] if y < 13 else bl[1])
	for q in v: if q["y"] in [8, 9] and posmod(int(q["x"]) - int(q["z"]), 6) in [0, 1]: q["k"] = WIT[0]
	for z in [-9, 8]: Vorm.bx(v, -1, 11, z, 3, 2, 2, bl[4])
	if k == 0: 
		Vorm.cil(v, 0, 15, 0, 7.0, 1, bl[2])
		Vorm.cil(v, 0, 16, 0, 5.0, 1, bl[1])
		Vorm.bx(v, -1, 17, -1, 2, 2, 2, Palet.ROOD[2])
	else:
		Vorm.cil(v, 0, 15, 0, 6.4, 1, Palet.HERFST[2])
		for q in [[3, 2], [-2, 4], [4, -3]]: Vorm.bx(v, q[0], 16, q[1], 2, 1, 1, Palet.LOOF[2])
		if k == 1:
			Vorm.cil(v, 0, 17, 0, 7.0, 1, bl[2])
			Vorm.cil(v, 0, 18, 0, 5.0, 1, bl[1])
			Vorm.bx(v, -1, 19, -1, 2, 2, 2, Palet.ROOD[2])
	var pl := Art.bak(v)
	var img := _nieuw(40, 34)                                       # de damp
	var b := int(p.get("beeld", 0))
	for i in 3:
		var t := fposmod(i / 3.0 + b / 9.0, 1.0)
		var m := Vector2(20 + sin(t * 5.0 + i) * 4.0 + (i - 1) * 4, 32 - t * 26.0)
		var r := 2.4 + t * 3.4
		for y in range(-7, 8): for x in range(-7, 8):
			if Vector2(x, y * 1.2).length() < r: _stip(img, int(m.x) + x, int(m.y) + y, Color(1, 1, 1, 0.62 * (1.0 - t) + 0.10))
	if k > 1:                                                        # de kikker, met het deksel als hoed
		var hoed: Array = []
		Vorm.cil(hoed, 0, 0, 0, 7.0, 1, bl[2])
		Vorm.cil(hoed, 0, 1, 0, 5.0, 1, bl[1])
		Vorm.bx(hoed, -1, 2, -1, 2, 2, 2, Palet.ROOD[2])
		return samen([[pl, 0, 0], [Fig5.kikker5("hik", {"doet": "kop#%d" % (k - 2), "r": 0}), 4, -26], [Art.bak(hoed), 0, -46 - (k - 2)]])
	return samen([[pl, 0, 0], [Art.Plaat.new(img, -20, -34), 0, -32]])

# ------------------------------------------------------------------ de teil

## Een houten teil vol sop. bel 1 tot 4: er komt een bel uit, hij stijgt, en hij knapt.
static func teil(p := {}) -> Art.Plaat:
	var v: Array = []
	for y in 9:
		var r := 9.4 + y * 0.16
		for x in range(-12, 13): for z in range(-12, 13):
			var d := Vector2(x, z).length()
			if d > r or (d < r - 1.7 and y > 0): continue
			var a := posmod(roundi(atan2(z, x) * 7.0), 3)
			Vorm.bx(v, x, y, z, 1, 1, 1, Palet.STEEN[3] if y in [2, 6] else (HOUT[1] if y == 8 else HOUT[2 if a else 3]))
	for x in range(-8, 9): for z in range(-8, 9):
		if Vector2(x, z).length() > 8.4: continue
		var h := 1 + int(Ruis.vlek(x + 30, z + 30, 5.0, 3) * 3.0)
		Vorm.bx(v, x, 6, z, 1, h, 1, [WIT[0], Color("#EAF4FB"), Palet.BLAUW[0]][Ruis.heel(x >> 1, z >> 1, 4) % 3])
	for q in [[3, 8, 3, 3.6], [-4, 8, 3, 3.2], [3, 8, -4, 3.4], [-2, 9, -1, 3.0]]: Vorm.loof(v, q[0], q[1], q[2], q[3], q[3], q[3], [WIT[0], WIT[0], Palet.BLAUW[0]], {"ruw": 0.2})
	for z in [-11, 10]: Vorm.bx(v, -1, 8, z, 3, 3, 1, HOUT[3])
	var pl := Art.bak(v)
	var k := int(p.get("bel", 0))
	if k == 0: return pl
	var img := _nieuw(30, 60)
	var m := Vector2(15, [46, 32, 16, 14][k - 1])
	var r: float = [3.0, 5.0, 6.4, 8.0][k - 1]
	for y in 60: for x in 30:
		var q := Vector2(x + 0.5, y + 0.5) - m
		var d := q.length()
		if k == 4:
			if d < r and d > r - 2.4 and posmod(roundi(q.angle() * 5.0), 4) == 0: img.set_pixel(x, y, Palet.BLAUW[1])
		elif d < r: img.set_pixel(x, y, WIT[0] if d < r and (q - Vector2(r * 0.35, -r * 0.4)).length() < 1.4 else (Color(0.62, 0.80, 0.94, 0.95) if d > r - 1.2 else Color(0.86, 0.94, 1.0, 0.45)))
	return samen([[pl, 0, 0], [Art.Plaat.new(img, -15, -60), 2, -16]])

## Het koor op het feest: Boem in het midden, Hik met sop op zijn kop en Piep. Hoort op de plaats van de teil.
static func koor(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var uit: Array = []
	for q in [["hik", "kop_sop", 14, -18, 1], ["boem", "kop", -2, -12, 0]]:
		uit.append([Fig5.kikker5(q[0], {"doet": "%s#%d" % [q[1], (k + q[4]) % 2], "r": 0}), q[2], q[3]])
	return samen(uit)

# ------------------------------------------------------------------ de hooiwagen

## Vandaag een bank: laag hooi met een gestreept kleed erover. beeld 1: een muis kijkt uit het hooi; 2: drie muizen.
static func hooiwagen(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, -14, 6, -7, 28, 2, 14, HOUT[3])
	for z in [-8, 7]:
		if z == 7: continue                                          # de voorkant ligt open: zo zit je erop
		for x in 28: Vorm.bx(v, x - 14, 8, z, 1, 8, 1, HOUT[3] if x % 9 in [0, 1] else (HOUT[1] if x % 2 else HOUT[2]))
		Vorm.bx(v, -14, 16, z, 28, 1, 1, HOUT[0])
	Vorm.bx(v, -14, 7, 7, 28, 1, 1, HOUT[2])
	for z in [-10, 7]: for x in [-9, 8]: Molen._wiel(v, x, 5, z)
	for x in [-9, 8]: Vorm.bx(v, x, 4, -9, 1, 2, 18, HOUT[5])
	var n := v.size()
	Vorm.ell(v, 0, 9, 0, 14.4, 4.6, 7.4, Palet.GEEL[2], {"e": 3.4, "ymin": 8})
	Vorm.ell(v, -8, 12, -4, 6.0, 5.6, 4.4, Palet.GEEL[2], {"e": 2.4, "ymin": 8})
	Vorm.ell(v, 9, 11, -4, 5.6, 4.6, 4.0, Palet.GEEL[2], {"e": 2.4, "ymin": 8})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		var r := Ruis.punt((int(q["x"]) - int(q["z"])) >> 1, int(q["y"]) + int(q["z"]) / 3, 2)
		q["k"] = Tex.KOREN[0] if r < 0.28 else (Tex.KOREN[2] if r > 0.76 else Tex.KOREN[1])
	for x in range(-13, 14):                                       # het kleed over de zitting
		for z in range(0, 9):
			var y := 13 - (1 if absi(x) > 11 else 0)
			var kl: Color = [Palet.ROOD[1], WIT[0], Palet.MINT[2], WIT[0]][posmod(x + 40, 12) / 3]
			if z < 8: Vorm.bx(v, x, y, z, 1, 1, 1, kl)
			else: Vorm.bx(v, x, y - 5, z, 1, 6, 1, kl)
	for i in 9: Vorm.bx(v, -12 + i * 3, 8 - i % 2, 8, 1, 2, 1, Tex.KOREN[1 + i % 2])
	if k == 0: return v
	for q in ([[1, 15, -3]] if k == 1 else [[-9, 18, -2], [1, 15, -3], [10, 16, -2]]):
		var grijs: Array = [Palet.STEEN[2], Palet.STEEN[3]] if q[0] != 1 else [WIT[0], WIT[2]]
		Vorm.ell(v, q[0], q[1], q[2], 2.6, 2.4, 2.4, grijs[0], {"e": 2.4})
		for a in [-2, 2]: Vorm.ell(v, q[0] - a, q[1] + 2.6, q[2] + a * 0.4, 1.3, 1.6, 1.0, grijs[1])
		Vorm.bx(v, q[0] + 2, q[1] + 1, q[2], 1, 1, 1, OOG)
		Vorm.bx(v, q[0], q[1] + 1, q[2] + 2, 1, 1, 1, OOG)
		Vorm.bx(v, q[0] + 2, q[1] - 1, q[2] + 2, 1, 1, 1, Palet.ROZE[3])
	return v

# ------------------------------------------------------------------ de slaapsteen

## De slaapsteen met het stuk erin (uit aflevering 6, eerste versie). Het stuk is iets lichter, met een dunne donkere naad (de witte breukrand is weg: hij is heel);
## er staat weer een heel woord, en de blauwe krul loopt in één lijn van de steen over het stuk door.
## poot 1: het stuk zit er nog niet helemaal in, een brede poot houdt het vast; 2: hij drukt het erin.
static func steen_heel(p := {}) -> Array:
	var v: Array = Molen.slaapsteen()
	var st: Array = Palet.STEEN
	var poot: int = p.get("poot", 0)
	var uit := 4 if poot == 1 else 0
	if uit == 0:                                                     # de breukrand wordt gewone steen
		for q in v: if q["k"] == Palet.PLEISTER[1]: q["k"] = st[1] if Ruis.punt(q["z"] >> 1, q["y"] / 3, 6) < 0.55 else st[2]
	for y in 12:
		var half := 8.6 - 0.06 * y
		for z in range(-9, 0):
			var af := absf(z + 0.6 * sin(y * 0.45 + 1.0))
			if af > half: continue
			var diep := 3.4 if af < half - 1.2 else 2.4
			for x in range(-3, 4):
				if absf(x) > diep: continue
				var hap := -2.4 - absf(y - 7.5) * 0.9 - x * 0.35
				if z >= hap: continue
				var k: Color = st[0] if Ruis.punt(z >> 1, y / 3, 9) < 0.7 else st[1]
				if z >= hap - 1.0: k = st[3]
				v.append({"x": x, "y": y, "z": z - uit, "k": k})
	if uit == 0:
		for q in KRUL_HEEL: Molen._kras(v, q[0], q[1], Palet.BLAUW[4])
	else: for q in [[7, -6], [8, -6], [9, -5], [9, -6]]: Molen._kras(v, q[0], q[1] - uit, Palet.BLAUW[4])      # op het losse stuk staat het eind van de krul al
	if poot > 0:
		var z := -10 if poot == 2 else -16                   # hij houdt het bij de buitenrand vast: het stuk zelf blijft te zien
		Vorm.tak(v, Vector3(-2, 8, z - 11), Vector3(3, 7, z - 3), 1.2, Color("#77708E"))
		Vorm.ell(v, 4, 6, z, 2.4, 3.2, 2.6, Color("#F2A5AF"), {"e": 2.4})
		for y in [4, 6, 8]: Vorm.bx(v, 4, y, z + 2, 2, 1, 2, Color("#FFE6EA"))
	return v

## De krul onderop, [y, z] van links naar rechts: een lange lijn over de naad heen, met een oog aan het eind.
const KRUL_HEEL := [[6, 5], [6, 4], [6, 3], [6, 2], [6, 1], [6, 0], [6, -1], [6, -2], [6, -3], [6, -4], [6, -5], [7, -6], [8, -6], [9, -5], [9, -4], [8, -3]]

# ------------------------------------------------------------------ het kleedje, het stoeltje en de sok

static func kleedje(_p := {}) -> Art.Plaat:
	const B := 74
	const H := 38
	var img := _nieuw(B, H)
	var ringen := [Palet.ROOD[1], WIT[0], Palet.BLAUW[1], WIT[0], Palet.MINT[1], WIT[0], Palet.ROZE[1]]
	for y in H: for x in B:
		var q := Vector2((x - B / 2 + 0.5) / 35.0, (y - H / 2 + 0.5) / 17.4)
		var d := q.length()
		var hoek := roundi(q.angle() * 14.0)
		if d > 1.0 or (d > 0.94 and posmod(hoek, 2) == 0): continue
		var i := clampi(int((0.94 - d) / 0.145), 0, 6)
		var k: Color = ringen[i]
		if posmod(hoek + i, 3) == 0: k = k.darkened(0.06)                # gehaakt
		if d > 0.90 and q.y > 0.3: k = k.darkened(0.12)
		img.set_pixel(x, y, k)
	return Art.Plaat.new(img, -B / 2, -H / 2)

static func stoel(_p := {}) -> Art.Plaat: return load("res://erbij6/_modellen.gd").stoeltje_s()

## Een gebreide sok met een kaartje eraan, over de buitenkant van de leuning; de teen wijst van Stoer af. Hoort op de plaats van het stoeltje.
static func sok(_p := {}) -> Art.Plaat:
	var t := Penseel.new(30, 34)
	var r: Array = Palet.MINT.slice(1)
	t.vh([[8, 4], [17, 3], [17, 17], [25, 21], [25, 27], [12, 27], [8, 20]], r, {"toon": 1})
	for y in [7, 12]: t.st([[8, y + 1], [17, y]], 2.4, [WIT[0]], {"op": true, "lijn": false, "glad": true})
	t.ov(22.5, 24, 3.4, 3.2, [Palet.ROZE[2], Palet.ROZE[3]], {"toon": 0, "op": true, "lijn": false, "glad": true})
	for i in 4: t.stip([[9 + i * 2, 5]], r[3])
	t.st([[9, 9], [4, 14]], 1, [HOUT[5]], {"lijn": false})
	t.bk(0.6, 14, 8, 20, WIT, {"toon": 0})
	t.stip([[2, 16], [3, 16], [5, 16], [6, 16], [2, 18], [3, 18], [4, 18]], HOUT[5])
	var img := t.klaar()
	img.flip_x()
	return Art.Plaat.new(img, -40, -46)

# ------------------------------------------------------------------ de koelte van Vries

static func koelte(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	for x in range(-6, 7): for z in range(-5, 6):
		if absi(x) == 6 or absi(z) == 5: for y in 6: v.append({"x": x, "y": y, "z": z, "k": HOUT[2 if y % 3 else 4]})
		else: Vorm.bx(v, x, 5 + int(1.6 * maxf(0.0, 1.0 - Vector2(x / 6.0, z / 5.0).length())), z, 1, 2, 1, Palet.SNEEUW[0 if (x + z) % 3 else 2])
	Vorm.tak(v, Vector3(-3, 7, -2), Vector3(-6, 13, -4), 0.0, HOUT[3])
	Vorm.bx(v, -3, 6, -3, 3, 2, 3, Palet.STEEN[3])
	for q in [[2, 8, 2], [3, 8, -2]]: Vorm.ell(v, q[0], q[1], q[2], 1.6, 1.6, 1.6, Palet.SNEEUW[0])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	var kl := {"o": Palet.HERFST[3], "O": Palet.HERFST[4], "k": OOG, "w": WIT[0], "g": Palet.LOOF[3], "G": Palet.LOOF[5], "y": Color("#F6CF66"), "Y": Palet.GEEL[4], "s": Palet.STEEN[2], "S": Palet.STEEN[4], "p": Palet.ROZE[2], "z": Palet.SNEEUW[0], "Z": Palet.SNEEUW[4]}
	var rij := [["...y....", "..yyyy..", ".ykyyky.", ".yyoOyy.", "yyyyyyyy", "yyyyyyyY", ".yyyyyY.", "..O..O.."], [".ww..ww.", ".wk..wk.", "gggggggg", "gGGGGGGg", "gwwwwwwg", ".gwwwwg.", "gg.gg.gg"], ["ss...ss.", "sps.sps.", ".sssss..", "skssskSp", ".sspss..", ".sssssS.", "..s..s.S"]]
	for i in 3: lijst.append([Teken.vel(rij[(i + k) % 3], kl, -4, -7), 14 - i * 12, 16 + (i % 2) * 2 - (2 if k == 1 and i == 0 else 0)])
	if k == 1: lijst.append([Teken.vel([".zz.", "zzzZ", "zzZZ", ".ZZ."], kl, -2, -2), 22, 3])
	return samen(lijst)

# ------------------------------------------------------------------ de ladder, de palen en de lampjes

const LH := 27

## Een trapladder, in pixels: twee bomen met zes treden, en twee poten erachter.
static func ladder(_p := {}) -> Art.Plaat:
	var img := _nieuw(50, 76)
	var o := Vector2(25, 62)
	var hoek := {"lv": Vector2(-13, -3), "lt": Vector2(-7, -57), "rv": Vector2(9, 8), "rt": Vector2(7, -50)}
	for q in [[Vector2(-5, -57), Vector2(0, -12)], [Vector2(9, -50), Vector2(18, -2)]]:      # achterpoten
		for x in 2: _lijn(img, o + q[0] + Vector2(x, 0), o + q[1] + Vector2(x, 0), HOUT[4 if x else 5])
	for i in 6:
		var t := 0.10 + i * 0.15
		var a: Vector2 = o + (hoek.lv as Vector2).lerp(hoek.lt, t)
		var c: Vector2 = o + (hoek.rv as Vector2).lerp(hoek.rt, t)
		for y in 4: _lijn(img, a + Vector2(1, y), c + Vector2(0, y), [HOUT[0], HOUT[1], HOUT[3], HOUT[5]][y])
	for q in [["lv", "lt"], ["rv", "rt"]]:
		for x in 4: _lijn(img, o + hoek[q[0]] + Vector2(x - 1, 0), o + hoek[q[1]] + Vector2(x - 1, 0), [HOUT[5], HOUT[2], HOUT[1], HOUT[5]][x])
	for y in 7: _lijn(img, o + Vector2(-9, -61 + y), o + Vector2(11, -51 + y), [HOUT[5], HOUT[0], HOUT[0], HOUT[1], HOUT[1], HOUT[3], HOUT[5]][y])
	return _snij(img, -25, -62)

const PH := 28

static func paal(_p := {}) -> Array:
	var v: Array = []
	for y in PH: Vorm.bx(v, 0, y, 0, 2, 1, 2, WIT[0] if y / 4 % 2 else Palet.ROOD[1])
	Vorm.ell(v, 0.5, PH + 1, 0.5, 1.7, 1.7, 1.7, Color("#F6CF66"))
	return v

const LAMPJE := [Color("#FBD673"), Color("#F3A9BA"), Color("#9DD5BF"), Color("#8DBCE4"), Color("#F0AA69")]

## Het snoer met de gekleurde lampjes. punten: [[x, y], ...] in px vanaf het voetpunt. half: alleen het eerste stuk hangt; de rest (`los`) ligt in lussen over de grond. aan: het brandt.
static func snoer(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var half: bool = p.get("half", false)
	var k := int(p.get("beeld", 0))
	var punten: Array = p.punten
	var r := Rect2i(punten[0][0], punten[0][1], 1, 1)
	for q in punten + p.get("los", []): r = r.expand(Vector2i(q[0], q[1]))
	r = r.grow(24)
	var img := _nieuw(r.size.x, r.size.y)
	var hoek := Vector2(r.position)
	var nr := 0
	var lampen: Array = []
	for i in (1 if half else punten.size() - 1):
		var a := Vector2(punten[i][0], punten[i][1]) - hoek
		var c := Vector2(punten[i + 1][0], punten[i + 1][1]) - hoek
		var n := int(absf(c.x - a.x))
		for x in n + 1:
			var t := float(x) / n
			var q := Vector2i(roundi(a.x + x), roundi(lerpf(a.y, c.y, t) + sin(PI * t) * n * 0.22))
			_stip(img, q.x, q.y, HOUT[6])
			if x % 13 == 7:
				lampen.append([q.x, q.y + 1, nr])
				nr += 1
	if half:
		var c := Curve2D.new()
		var l: Array = p.los
		for i in l.size():
			var q := Vector2(l[i][0], l[i][1]) - hoek
			var raak := (Vector2(l[mini(i + 1, l.size() - 1)][0], l[mini(i + 1, l.size() - 1)][1]) - Vector2(l[maxi(i - 1, 0)][0], l[maxi(i - 1, 0)][1])) * 0.2
			c.add_point(q, -raak, raak)
		var lang := int(c.get_baked_length())
		for s in lang:
			var q := Vector2i(c.sample_baked(s).round())
			_stip(img, q.x, q.y, HOUT[6])
			if s % 13 == 9 and s < lang - 6:
				lampen.append([q.x, q.y + 1, nr])
				nr += 1
	for l in lampen: _lampje(img, l[0], l[1], l[2], aan, (int(l[2]) + k) % 3 != 0)
	return _snij(img, r.position.x, r.position.y)

static func _lampje(img: Image, x: int, y: int, i: int, brandt: bool, flink: bool) -> void:
	var c: Color = LAMPJE[i % 5]
	if brandt:
		var r := 8.0 if flink else 6.0
		for dy in range(-8, 9): for dx in range(-8, 9):
			var d := Vector2(dx, dy).length() / r
			var q := Vector2i(x + dx, y + 3 + dy)
			if d > 1.0 or q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height() or img.get_pixelv(q).a > 0.4: continue
			img.set_pixelv(q, Color(c.lerp(Palet.LICHT, 0.5), 0.34 if d < 0.6 else 0.16))
	var kl := {"h": HOUT[5], "a": Palet.LICHT if brandt else c.lightened(0.45), "c": c, "d": c.darkened(0.22)}
	var vorm := [".hh.", ".cc.", "cacd", "caad" if brandt else "cccd", "cccd", ".dd."]
	for j in 6: for b in 4: if vorm[j][b] != ".": _stip(img, x - 2 + b, y + j, kl[vorm[j][b]])

## Een slinger van vlaggetjes in jouw kleur (goud, rood of roze).
static func slinger(p := {}) -> Art.Plaat: return load("res://erbij6/_modellen.gd").slinger(p)

# ------------------------------------------------------------------ vliegers

const VLIEGER := [["ROOD", "GEEL"], ["BLAUW", "WIT"], ["MINT", "ROZE"], ["GEEL", "BLAUW"], ["LILA", "MINT"]]

static func _rij(n: String) -> Array: return [WIT[0], WIT[0], WIT[1], WIT[2]] if n == "WIT" else {"ROOD": Palet.ROOD, "GEEL": [Color("#FFF0B8"), Color("#F9DC86"), Color("#F1C660"), Color("#D9A648")], "BLAUW": Palet.BLAUW, "MINT": Palet.MINT, "ROZE": Palet.ROZE, "LILA": Palet.LILA}[n]

const INKT := Color("#4A3F47")
## De vijf vliegers waar je bed aan hangt: dezelfde als boven het dal (plekken/vliegers), maar verder weg. Plek vanaf het voetpunt van het bed.
const VIJF := [["ruit", -18, -51], ["vis", -31, -39], ["vogel", 1, -57], ["doos", 18, -51], ["ster", 30, -38]]
const STOK := [Vector2(-16, -34), Vector2(17, -26)]

static func _b(m: Vector2, l: Array) -> Array: return l.map(func(q): return [m.x + q[0], m.y + q[1]])

static func _luchtvlieger(t: Penseel, wat: String, m: Vector2, w: int) -> void:
	var f := [0, -1, 0, 1][posmod(w, 4)] as int
	var vlak := {"lijn": false, "glad": true}
	match wat:
		"ruit":
			t.vh(_b(m, [[2, -12], [8, -3], [-1, 11], [-8, -5]]), Palet.ROOD, vlak.merged({"toon": 1}))
			t.vh(_b(m, [[2, -12], [8, -3], [0, -4]]), Palet.GEEL, vlak.merged({"toon": 1}))
			t.vh(_b(m, [[-8, -5], [0, -4], [-1, 11]]), Palet.GEEL, vlak.merged({"toon": 2}))
			t.vh(_b(m, [[8, -3], [0, -4], [-1, 11]]), Palet.ROOD, vlak.merged({"toon": 2}))
		"vis":
			t.vh(_b(m, [[6, 0], [12, -5 + f], [11, 0], [12, 5 + f]]), Palet.HERFST, vlak.merged({"toon": 2}))
			t.vh(_b(m, [[-2, -4], [2, -8], [5, -3]]), Palet.HERFST, vlak.merged({"toon": 2}))
			t.ov(m.x, m.y, 8.4, 5.2, Palet.BLAUW, {"toon": 2, "lijn": false})
			t.ov(m.x - 5, m.y - 1, 2.2, 2.2, WIT, vlak.merged({"toon": 0}))
			t.stip([[m.x - 6, m.y - 1]], INKT)
			t.stip([[m.x + 1, m.y - 2], [m.x + 4, m.y], [m.x + 1, m.y + 2]], Palet.BLAUW[4])
		"vogel":
			for z in [-1, 1]:
				t.vh(_b(m, [[0, -3], [z * 6, -5 + f], [z * 12, -1 + f], [z * 5, 3], [0, 4]]), Palet.LILA, vlak.merged({"toon": 2}))
				t.vh(_b(m, [[z * 7, -5 + f], [z * 12, -1 + f], [z * 8, 1 + f]]), Palet.ROZE, vlak.merged({"toon": 2}))
			t.ov(m.x, m.y - 1, 2.6, 5.6, Palet.LILA, {"toon": 1, "lijn": false})
			t.vh(_b(m, [[-1, 4], [-4, 8], [4, 8], [1, 4]]), Palet.LILA, vlak.merged({"toon": 3}))
			t.stip([[m.x - 2, m.y - 5], [m.x + 1, m.y - 5]], INKT)
			t.stip([[m.x, m.y - 3]], Palet.GEEL[3])
		"doos":
			for q in [-6, 5]: t.st(_b(m, [[q, -8], [q, 8]]), 1.0, [HOUT[4]], vlak)
			for y in [-7, 2]:
				t.bk(m.x - 6, m.y + y, m.x + 4, m.y + y + 5, Palet.MINT, vlak.merged({"toon": 2}))
				t.vh(_b(m, [[4, y], [8, y - 2], [8, y + 3], [4, y + 5]]), Palet.MINT, vlak.merged({"toon": 1}))
				for x in [-4, 0]: t.stip([[m.x + x, m.y + y + 2], [m.x + x + 1, m.y + y + 2]], WIT[0])
		"ster":
			var p: Array = []
			for i in 10:
				var q := m + Vector2.from_angle(-PI / 2 + i * PI / 5.0 + 0.1) * (8.8 if i % 2 == 0 else 4.4)
				p.append([q.x, q.y])
			t.vh(p, [Color("#FFF0B8"), Color("#F9DC86"), Color("#F1C660"), Color("#D9A648")], {"toon": 1, "lijn": false})
			t.stip([[m.x - 2, m.y - 1], [m.x + 2, m.y - 1], [m.x - 1, m.y + 1], [m.x, m.y + 1], [m.x + 1, m.y + 1]], INKT)
			for z in [-1, 1]: t.st(_b(m, [[z * 4, 7], [z * 5 + f, 12]]), 1.4, Palet.BLAUW if z < 0 else Palet.ROZE, vlak.merged({"toon": 2}))

## Jouw eigen bed, wat kleiner: hetzelfde als in de wagon, met de trui met de zes mouwen als deken.
static func _bedje() -> Art.Plaat: return Art.bak(Maat.bouw(Wagon.bed(), Maat.om_nul()))

## Het bed hangt aan een stok, en de stok aan vijf vliegers. (0, 0) = midden onder het bed. beeld: de vliegers deinen. zak: 0 tot 3, ze zakken naast het bed.
static func bed_lucht(p := {}) -> Art.Plaat:
	const B := 110
	const H := 130
	var o := Vector2(56, 100)
	var w := int(p.get("beeld", 0))
	var zak := int(p.get("zak", -1))
	var af: float = 0.0 if zak < 0 else [4.0, 12.0, 22.0, 34.0][zak]
	var img := _nieuw(B, H)
	var t := Penseel.new(B, H)
	for i in 5:
		var q := o + Vector2(VIJF[i][1] * (1.0 + af * 0.006), VIJF[i][2] + af) + Vector2([0, 1, 0, -1][posmod(w + i, 4)], [0, 0, 1, 1][posmod(w + i * 2, 4)])
		_lijn(img, q + Vector2(0, 3), o + STOK[0].lerp(STOK[1], [0.3, 0.1, 0.5, 0.7, 0.9][i]) + Vector2(0, af * 0.4), Color("#8C86A8"))
		_luchtvlieger(t, VIJF[i][0], q, w + i)
	var st := Vector2(0, af * 0.4)
	if zak < 2:
		for q in [[0, -20, -20], [0, -12, -12], [1, 13, -13], [1, 20, -8]]: _lijn(img, o + STOK[q[0]] + st, o + Vector2(q[1], q[2]), Color("#D8BE96"))
		t.st([[o.x + STOK[0].x, o.y + STOK[0].y + st.y], [o.x + STOK[1].x, o.y + STOK[1].y + st.y]], 2.4, HOUT, {"toon": 2, "lijn": false})
		for q: Vector2 in STOK: t.ov(o.x + q.x, o.y + q.y + st.y, 2.0, 2.0, Palet.ROOD, {"toon": 2, "lijn": false})
	var v := t.klaar()
	var bed := _bedje()
	img.blend_rect(bed.img, Rect2i(Vector2i.ZERO, bed.img.get_size()), Vector2i(o) + Vector2i(bed.dx, bed.dy))
	img.blend_rect(v, Rect2i(Vector2i.ZERO, v.get_size()), Vector2i.ZERO)
	if zak < 2: for i in 2: _lampion(img, int(o.x + STOK[i].x * 0.55), int(o.y + STOK[i].y + st.y) + (4 if i == 0 else 0), 1 + i * 3, true, false, (w + i) % 2 == 0)
	return _snij(_schemer(img), -int(o.x), -int(o.y))

## Het bed is er alleen in de avond en geeft in het spel zelf licht (`avond` = zijn eerste beeldje); dan blijft het helder, ook in de nacht. Hier zakt het een beetje weg in de schemer.
static func _schemer(img: Image) -> Image:
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.5: img.set_pixel(x, y, Color(c.r * 0.86 + 0.02, c.g * 0.84 + 0.02, c.b * 0.92 + 0.05, c.a))
	return img

## De lijn van het bed naar beneden. van en naar: px vanaf het voetpunt; buik: hoe hij onderaan binnenkomt (px): zo hangt hij slap of trekt hij.
static func bed_lijn(p := {}) -> Art.Plaat:
	var a := Vector2(p.van[0], p.van[1])
	var e := Vector2(p.naar[0], p.naar[1])
	var r := Rect2(a, Vector2.ONE).expand(e).grow(30)
	var img := _nieuw(int(r.size.x), int(r.size.y))
	var c := Curve2D.new()
	c.add_point(a - r.position, Vector2.ZERO, Vector2(-2.0, (e.y - a.y) * 0.45))
	c.add_point(e - r.position, p.buik, Vector2.ZERO)
	for s in int(c.get_baked_length() * 2.0):
		var q := Vector2i(c.sample_baked(s * 0.5).round())
		if img.get_pixelv(q).a < 0.9: img.set_pixelv(q, Color("#FFFDF6"))
		if img.get_pixelv(q + Vector2i(1, 0)).a < 0.1: img.set_pixelv(q + Vector2i(1, 0), Color(0.35, 0.33, 0.50, 0.40))
	return _snij(img, int(r.position.x), int(r.position.y))

## Geland in het koren: het bed staat er tot zijn matras in, en de vijf vliegers liggen om hem heen.
static func bed_koren(_p := {}) -> Art.Plaat:
	const B := 150
	const H := 110
	var o := Vector2(75, 74)
	var t := Penseel.new(B, H)
	for q in [["ruit", -34, -8], ["vogel", -22, -26], ["doos", 34, -20]]: _luchtvlieger(t, q[0], o + Vector2(q[1], q[2]), 0)
	var img := t.klaar()
	var bed := _bedje()
	img.blend_rect(bed.img, Rect2i(Vector2i.ZERO, bed.img.get_size()), Vector2i(o) + Vector2i(bed.dx, bed.dy))
	for i in 34:                                                  # de halmen ervoor
		var x := int(o.x) - 30 + i * 60 / 33
		var y := int(o.y) + 12 - absi(i - 17) / 3 + Ruis.heel(i, 4, 2) % 3
		_halm(img, x, y, 11 + Ruis.heel(i, 1, 3) % 4, i, 1.0)
	t = Penseel.new(B, H)
	for q in [["vis", -24, 7], ["ster", 30, 5]]: _luchtvlieger(t, q[0], o + Vector2(q[1], q[2]), 0)
	var v := t.klaar()
	img.blend_rect(v, Rect2i(Vector2i.ZERO, v.get_size()), Vector2i.ZERO)
	return _snij(_schemer(img), -int(o.x), -int(o.y))

## Een vlieger die plat ligt: een ruit in het vlak van de grond, de punt naar rechtsboven, met zijn staart achter zich aan. til: de voorste punt komt omhoog.
static func _plat(t: Penseel, x: float, y: float, i: int, til := 0.0) -> void:
	var a := _rij(VLIEGER[i][0])
	var b := _rij(VLIEGER[i][1])
	var om := -1.0 if i % 2 else 1.0
	var neus := Vector2(x + 14 * om, y - 7 - til)
	var staart := Vector2(x - 12 * om, y + 6)
	var l := Vector2(x - 4 * om, y - 7 - til * 0.4)
	var r := Vector2(x + 9 * om, y + 4 - til * 0.4)
	var m := Vector2(x + 2 * om, y - 1 - til * 0.5)
	var vorig := staart
	for j in 3:
		var q := staart + Vector2(-om * (5.0 + j * 5.0), 1.0 + sin(j * 2.0 + i) * 2.4)
		t.st([[vorig.x, vorig.y], [q.x, q.y]], 1.0, [WIT[1]], {"lijn": false, "glad": true})
		t.bk(q.x - 1.8, q.y - 1.0, q.x + 1.8, q.y + 1.0, a if j % 2 == 0 else b, {"toon": 2, "glad": true, "lijn": false})
		vorig = q
	for d in [[neus, l, b, 1], [neus, r, a, 1], [staart, l, a, 1], [staart, r, b, 2]]: t.vh([[d[0].x, d[0].y], [d[1].x, d[1].y], [m.x, m.y]], d[2], {"toon": d[3], "glad": true})
	t.st([[neus.x, neus.y], [staart.x, staart.y]], 1.0, [HOUT[2]], {"lijn": false, "glad": true, "op": true})

## De vliegers van de bende, plat in het graan. lijst: [[x, y, soort], ...]; beeld 1, 2: de eerste klappert.
static func vliegers_koren(p := {}) -> Art.Plaat:
	var t := Penseel.new(110, 100)
	var k := int(p.get("beeld", 0))
	for i in p.lijst.size():
		var q: Array = p.lijst[i]
		_plat(t, 55 + q[0], 50 + q[1], q[2], [0.0, 5.0, 10.0][k] if i == 0 else 0.0)
	return _snij(t.klaar(), -55, -50)

# ------------------------------------------------------------------ koren

## Een halm met een aar: voet op (x, y), `hoog` px, `s` = 0 ver weg tot 1 dichtbij, `buig` px opzij aan de top.
static func _halm(img: Image, x: int, y: int, hoog: int, zaad: int, s := 1.0, buig := 0.0) -> void:
	var k: Array = Tex.KOREN
	var licht := Ruis.heel(zaad, 5, 1) % 3
	var aar := 6 if s > 0.7 else (4 if s > 0.35 else 3)
	var scheef := (Ruis.heel(zaad, 6, 1) % 3 - 1) * 1.5 * s + buig
	for j in hoog:
		var t := float(j) / hoog
		var px := x + roundi(scheef * t * t)
		if j < hoog - aar: _stip(img, px, y - j, k[4 if t < 0.35 else 3])
		else:
			var i := j - (hoog - aar)
			var c: Color = k[(0 if licht == 0 else 1) if i % 2 else 1 + (1 if licht == 2 else 0)]
			_stip(img, px, y - j, c)
			if s > 0.35 and i < aar - 1: _stip(img, px + 1, y - j, k[1 if i % 2 else 0])
			if s > 0.7 and i < aar - 1: _stip(img, px - 1, y - j, k[2 if i % 2 else 3])
	if s > 0.7: _stip(img, x + roundi(scheef), y - hoog, k[1])

## Een pol koren die wiegt (4 beeldjes); b breed.
static func halmen(p := {}) -> Art.Plaat:
	var b: int = p.get("b", 34)
	var h: int = p.get("h", 34)
	var img := _nieuw(b + 20, h + 10)
	var w: float = [0.0, 1.6, 2.6, 1.4][int(p.get("beeld", 0))]
	for i in b * 2 / 3:
		var t := float(i) / (b * 2 / 3)
		var x := 10 + int(Ruis.punt(i, 2, p.get("zaad", 1)) * b)
		var y := h + 9 - int((1.0 - t) * 7.0)
		_halm(img, x, y, int(h * (0.62 + 0.36 * Ruis.punt(i, 3, 4)) * (0.55 + 0.45 * sin(PI * clampf(float(x - 10) / b, 0.08, 0.92)))), i * 7 + int(p.get("zaad", 1)), 1.0, w)
	return _snij(img, -b / 2 - 10, -h - 9)

## Het koren vooraan, in de hoek: over alles heen. kant -1: hoog aan de linkerkant.
static func koren_voor(p := {}) -> Art.Plaat:
	var b: int = p.get("b", 70)
	var img := _nieuw(b, 60)
	var kant: int = p.get("kant", -1)
	for rij in 5:
		for i in range(0, b, 3):
			var t := float(i) / b if kant < 0 else 1.0 - float(i) / b
			var hoog := (1.0 - t) * 26.0 + 12.0 - rij * 1.5
			if t > 0.94: continue
			_halm(img, i + Ruis.heel(i, rij, 3) % 3, 50 + rij * 5 + int(t * 14.0), int(hoog * (0.85 + 0.3 * Ruis.punt(i, rij, 6))), i * 5 + rij * 31, 1.0)
	return _snij(img, 0, -60)

# ------------------------------------------------------------------ de beestjes van het plakboek

## Een van de vierentwintig vaste beestjes, precies zoals in het plakboek.
static func beestje(p := {}) -> Art.Plaat: return _uit_atlas("plakboek_beestjes", p.naam + "#1")

## Een plaatje uit een vel van het spel: een beestje dat overal hetzelfde moet zijn.
static func _uit_atlas(vel: String, naam: String) -> Art.Plaat:
	var pad := "res://../../spel/beeld/" + vel
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json"))["platen"][naam]
	var i := Image.new()
	i.load_png_from_buffer(FileAccess.get_file_as_bytes(pad + ".png"))
	i.convert(Image.FORMAT_RGBA8)
	return _snij(i.get_region(Rect2i(j.x, j.y, j.b, j.h)), j.dx, j.dy)
