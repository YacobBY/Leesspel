# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de gang: jouw bed op een mijnkar, wie er bij je logeert, het stootblok met een kussen, het deurtje met de kier, lampjes van kristal,
## glimwormen, een wortel met een teen, en wat je door de spleet ziet.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Wagon := preload("res://plekken/wagon/modellen.gd")
const Wand := preload("res://plekken/kristalgang/wand.gd")
const N := preload("res://erbij4/_modellen.gd")
const M := preload("res://erbij/_modellen.gd")

const H: Array = Palet.HOUT
const OOG := Color("#4A3F47")
const RANDJE := Color("#4B4270")
const IJZER := [Color("#B9BBD6"), Color("#8F90B4"), Color("#6B6A92"), Color("#504D78")]
const AARDE := [Color("#D9A77E"), Color("#BE8A68"), Color("#9C6D58"), Color("#7A524C"), Color("#573A42")]
const ROOK := Color(0.12, 0.09, 0.30, 0.42)        ## schaduw die met de kar meegaat

static func tabel() -> Dictionary:
	return {"leeg": leeg, "uitzicht": uitzicht, "baan": baan, "gat": gat, "echo": echo, "bordje": bordje, "glimworm": glimworm, "deur": deur, "kar": kar, "bed": bed, "krasje": krasje, "landt": landt,
		"bezoek": bezoek, "stootblok": stootblok, "kristal": kristal, "plasje": plasje, "druppel": druppel, "wortel": wortel, "molspoor": molspoor, "poten": poten, "vuurvlieg": vuurvlieg,
		"rots_voor": rots_voor, "dakwortels": dakwortels}

static func leeg(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

static func _nieuw(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func _stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _snij(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	if r.size.x == 0: return leeg()
	return Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)

## Een zachte gloed in drie ringen, om en om gestippeld aan de rand.
static func _gloed(img: Image, m: Vector2, rx: float, ry: float, k: Color, sterk := 0.5) -> void:
	for y in range(maxi(0, floori(m.y - ry)), mini(img.get_height(), ceili(m.y + ry) + 1)):
		for x in range(maxi(0, floori(m.x - rx)), mini(img.get_width(), ceili(m.x + rx) + 1)):
			var t := 1.0 - Vector2((x - m.x) / rx, (y - m.y) / ry).length()
			if t <= 0.0: continue
			var a := ceilf(t * 3.0 + (0.3 if (x + y) % 2 else 0.0) - 0.15) / 3.0 * sterk
			if a <= 0.0: continue
			var was := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(k, a) if was.a == 0.0 else (Color(was.lerp(k, a), maxf(was.a, a))))

# ------------------------------------------------------------------ wat je door de spleet ziet

const NACHT := [Color("#1D2658"), Color("#243069"), Color("#2D3C7B"), Color("#394B8E"), Color("#4A5FA3"), Color("#6078B6"), Color("#7E95CA")]
const OCHTEND := [Color("#9CC3EE"), Color("#B9D3F2"), Color("#D8DDF2"), Color("#F6DCE0"), Color("#FDDDC4"), Color("#FFE9B4"), Color("#FFF4CE")]
const LAMP := Vector2(173, 113)                     ## de lantaarn op het veld
const STERREN := [[152, 82, 0], [159, 70, 2], [170, 60, 1], [177, 47, 0], [182, 64, 3], [166, 80, 3], [180, 82, 1], [156, 94, 2], [189, 90, 0], [173, 72, 9], [161, 89, 9], [184, 74, 9], [147, 100, 9], [176, 90, 9], [179, 38, 9], [168, 49, 9], [186, 98, 9]]

## Een donkerblauw veld met sneeuw, een lantaarn en sterren. 0 tot 3: de sterren knipperen en er valt een vlok. dag: de zon is er weer.
static func uitzicht(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var dag: bool = p.get("dag", false)
	var x0 := 128
	var y0 := 24
	var img := _nieuw(80, 136)
	for y in range(y0, y0 + 136):
		for x in range(x0, x0 + 80):
			if not Wand.open(x, y): continue
			var om := 0.35 if (x + y) % 2 else 0.0
			var rij: Array = OCHTEND if dag else NACHT
			var c: Color = rij[clampi(int((y - 30) / 14.0 + om), 0, 6)]
			var heuvel := 113.0 - sin((x - 120) * 0.055) * 5.0
			var veld := 122.0 + sin((x - 140) * 0.05) * 2.5
			if y > heuvel: c = (Color("#C9D3F0") if y < heuvel + 1.6 else Color("#AEBCE4")) if dag else (Color("#8CA4DA") if y < heuvel + 1.6 else Color("#6C84C2"))
			if y > veld:
				var d := y - veld + (Ruis.vlek(x, y * 2.4, 11.0, 4) - 0.5) * 6.0 + om * 3.0
				c = (Color("#FFF6DC") if d < 9 else (Color("#FBE6D2") if d < 19 else Color("#EAD9E4"))) if dag else (Color("#C9DAF6") if d < 5 else (Color("#B2C7EE") if d < 15 else Color("#9AB2E2")))
			img.set_pixel(x - x0, y - y0, c)
	# een rijtje dennen ver weg
	for q in [[150, 115, 9], [156, 114, 7], [187, 112, 10], [182, 113, 7]]:
		for d in q[2]:
			for u in range(-(d % 3 + d / 4), d % 3 + d / 4 + 1): _in(img, q[0] + u - x0, q[1] - q[2] + d + 2 - y0, (Color("#93A9CF") if dag else Color("#3F5293")) if u < 1 or d % 3 else (Color("#F4F8FC") if dag else Color("#8FA6DA")))
	if not dag:
		for s: Array in STERREN:
			var fel: bool = s[2] == k
			_in(img, s[0] - x0, s[1] - y0, Color("#FFF8DC") if s[2] < 4 else Color("#B9C8F2"))
			if fel: for e in [[1, 0], [-1, 0], [0, 1], [0, -1]]: _in(img, s[0] + e[0] - x0, s[1] + e[1] - y0, Color("#F2E3B0"))
		_schijn_in(img, LAMP - Vector2(x0, y0) + Vector2(0, 14), 26.0, 9.0, Color("#FFD890"), 0.75)
		_schijn_in(img, LAMP - Vector2(x0, y0), 17.0 + (k % 2), 16.0 + (k % 2), Color("#FFCF7A"), 0.72)
	var l := Vector2i(int(LAMP.x) - x0, int(LAMP.y) - y0)
	for y in range(3, 17): for u in 2: _in(img, l.x + u, l.y + y, H[5] if u else H[4])
	for r in [["..kk..", 0], [".kkkk.", 1], ["kGYYGk", 2], ["kYWWYk", 3], ["kYWWYk", 4], ["kGYYGk", 5], [".kkkk.", 6]]:
		for i in 6:
			var ch: String = r[0][i]
			if ch != ".": _in(img, l.x - 2 + i, l.y - 4 + int(r[1]), {"k": H[6], "G": Palet.GEEL[3], "Y": Palet.LICHT_D, "W": Palet.LICHT}[ch] if not dag or ch == "k" else Color("#EAF1F6"))
	for i in 7:
		var vx := 142 + (i * 29) % 52
		var vy := 42 + (i * 37 + k * 5) % 84
		if not dag: _in(img, vx + (k + i) % 2 - x0, vy - y0, Color("#EAF1FF"))
	return Art.Plaat.new(img, x0 - 164, y0 - 160)

## Alleen waar al iets getekend is.
static func _in(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height() and img.get_pixel(x, y).a > 0.0: img.set_pixel(x, y, k)

static func _schijn_in(img: Image, m: Vector2, rx: float, ry: float, k: Color, sterk: float) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var t := 1.0 - Vector2((x - m.x) / rx, (y - m.y) / ry).length()
			var c := img.get_pixel(x, y)
			if t <= 0.0 or c.a == 0.0: continue
			img.set_pixel(x, y, c.lerp(k, clampf(ceilf(t * 4.0 + (0.3 if (x + y) % 2 else 0.0) - 0.15) / 4.0, 0.0, 1.0) * sterk))

## Het licht dat door de spleet op de vloer valt, met glinsters erin. Nacht: smal en blauw. dag: een brede gouden baan over de rails.
static func baan(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var dag: bool = p.get("dag", false)
	var img := _nieuw(200, 150)
	for y in range(156, 300):
		for x in range(10, 210):
			var t := (y - 156.0) / (118.0 if dag else 84.0)
			if t > 1.0: continue
			var links := lerpf(136.0, 38.0 if dag else 78.0, t)
			var rechts := lerpf(193.0, 142.0 if dag else 166.0, t)
			var u := (x - links) / (rechts - links)
			var r := (Ruis.vlek(x * 0.7 + y * 0.9, 0.0, 9.0, 8) - 0.5) * 0.12
			if u < r or u > 1.0 + r: continue
			var rand := minf(u - r, 1.0 + r - u) * 6.0
			var a := minf(1.0, rand) * (1.0 - pow(t, 2.2)) * (0.75 + 0.25 * sin(u * 13.0 + 1.0))
			a = ceilf(a * 4.0 + (0.4 if (x + y) % 2 else 0.0) - 0.2) / 4.0
			if a <= 0.0: continue
			img.set_pixel(x - 10, y - 156, Color(Color("#FFDF92"), minf(0.62, a * 0.62)) if dag else Color(Color("#BFE0FF"), minf(0.36, a * 0.36)))
	for i in 11:
		var t := 0.10 + 0.72 * Ruis.punt(i, 1, 5)
		var u := 0.15 + 0.7 * Ruis.punt(i, 2, 5)
		if (i + k) % 4 == 0: _stip(img, int(lerpf(lerpf(136.0, 78.0, t), lerpf(193.0, 166.0, t), u)) - 10, int(t * 84.0), Color("#FFFFFF"))
	return Art.Plaat.new(img, 10 - 164, 156 - 160)

# ------------------------------------------------------------------ de wand: het gat, de echo, het bordje, de glimwormen

## Het ronde gat, zo vers dat de aarde nog los ligt. 1 tot 5: er rolt een kruimel naar beneden. Voetpunt = midden onder aan de wand.
static func gat(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(50, 58)
	var m := Vector2(25, 23)
	for y in 58:
		for x in 50:
			var q := Vector2(x + 0.5, y + 0.5) - m
			var h := atan2(q.y, q.x)
			var r := q.length() + (Ruis.vlek(h * 9.0 + 40.0, 0.0, 3.0, 6) - 0.5) * 1.1
			var om := 0.3 if (x + y) % 2 else 0.0
			if r > 17.4: continue
			var c: Color
			if r > 16.4: c = RANDJE
			elif r > 12.6:                                      # de rand van verse aarde
				var l := q.normalized().dot(Vector2(0.5, -0.85))
				c = AARDE[clampi(int(1.5 - l * 1.3 + om + (Ruis.punt(x / 2, y / 2, 3) - 0.5) * 1.2), 0, 3)]
			else:
				var e := (q - Vector2(2.5, -2.0)).length()
				c = [Color("#251F48"), Color("#2E2654"), Color("#3E3160"), Color("#5B4061"), Color("#7A5460")][clampi(int(e / 3.3 + om), 0, 4)]
			img.set_pixel(x, y, c)
	# het hoopje eronder
	for y in range(36, 58):
		for x in 50:
			var u := (x - 24.0) / 21.0
			var top := 57.0 - 15.0 * maxf(0.0, 1.0 - pow(absf(u), 1.7)) - (Ruis.vlek(x, 0.0, 4.0, 9) - 0.5) * 4.0
			if absf(u) >= 1.0 or y < top: continue
			var n := Ruis.punt(x / 3, y / 2, 11)
			var i := 1.4 + (y - top) * 0.12 - u * 0.8 + (n - 0.5) * 1.7 + (0.3 if (x + y) % 2 else 0.0)
			img.set_pixel(x, y, AARDE[4] if y < top + 1.0 else AARDE[clampi(int(i), 0, 3)])
	for q in [[4, 55], [45, 56], [9, 52]]: _brok(img, q[0], q[1])
	if k > 0:
		var pad := [[25, 34], [29, 38], [34, 44], [39, 50], [43, 54]]
		_brok(img, pad[k - 1][0], pad[k - 1][1])
		if k > 2: _brok(img, pad[k - 3][0] - 5, pad[k - 3][1] + 6)
	return Art.Plaat.new(img, -25, -56)

static func _brok(img: Image, x: int, y: int) -> void:
	for q in [[0, 0, 0], [1, 0, 1], [0, 1, 1], [1, 1, 2], [-1, 0, 4], [2, 0, 4], [-1, 1, 4], [2, 1, 4], [0, -1, 4], [1, -1, 4], [0, 2, 4], [1, 2, 4]]: _stip(img, x + q[0], y + q[1], AARDE[q[2]])

## De roep die de oude tunnel in gaat: drie boogjes, steeds kleiner. 0 = stil (dan zie je alleen het donker), 1 tot 3.
static func echo(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(42, 60)
	img.set_pixel(0, 0, Color(1, 1, 1, 0.01))
	for i in mini(k, 3):                                     # boogjes die van je af de tunnel in lopen
		var m := Vector2(40.0, 52.0)
		var r: float = [16.0, 25.0, 33.0][i]
		for y in 60:
			for x in 42:
				var q := Vector2(x, y) - m
				if absf(q.length() - r) < 1.0 and absf(q.angle_to(Vector2(-0.8, -0.62))) < [0.52, 0.40, 0.30][i]: img.set_pixel(x, y, [Color("#F1F7FF"), Color("#C3D3F6"), Color("#98A6DA")][i])
	return Art.Plaat.new(img, -21, -56)

## Het bordje aan een spijker naast de boog: twee planken met streepjes en een slapend maantje.
static func bordje(_p := {}) -> Art.Plaat:
	return Teken.vel([
		"...........dd...........",
		"..........dssd..........",
		"........dd.dd.dd........",
		".ddddddd........ddddddd.",
		"dllllllldddddddddllllllmd",
		"dlhhhhhhhhhhhhhhhhhhhhhmd",
		"dlhkkkkkkhkkkkhhhhyyhhhmd",
		"dlhhhhhhhhhhhhhhyyhhhhhmd",
		"dlhkkkkhkkkkkhhhyyhhhhhmd",
		"dlhhhhhhhhhhhhhhyyyhhyhmd",
		"dlhkkkkkkkhkkkhhhyyyyhhmd",
		"dmhhhhhhhhhhhhhhhhhhhhhmd",
		"dmmmmmmmmmmmmmmmmmmmmmmmd",
		".ddddddddddddddddddddddd."],
		{"d": Color("#5A4560"), "s": IJZER[0], "l": H[0], "h": H[1], "m": H[3], "k": H[5], "y": Palet.GEEL[3]})

const WORMEN := [[0, 10], [9, 1], [17, 13], [27, 4], [34, 16]]
const PIJL := [[6, 20], [6, -4], [18, 14], [18, 2], [31, 8]]
## Vijf glimwormen. 0 tot 3 gloeien rustig, 4 en 5 wiebelen met hun bil, 6 en 7 onderweg, 8 en 9 een pijl naar de spleet.
static func glimworm(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(66, 50)
	var plek: Array = []
	for i in 5:
		var a := Vector2(WORMEN[i][0], WORMEN[i][1])
		var b := Vector2(PIJL[i][0], PIJL[i][1])
		var t: float = [0, 0, 0, 0, 0, 0, 0.35, 0.7, 1, 1][k]
		var q := a.lerp(b, t) + Vector2(13, 13)
		if k in [4, 5]: q += Vector2(2, -1) * (1 if (i + k) % 2 else -1)
		plek.append(q.round())
	if k >= 8:                                                   # stipjes licht maken de pijl af
		for lijn in [[0, 2], [2, 4], [1, 3], [3, 4]]:
			for s in [0.4, 0.7]: _gloed(img, (plek[lijn[0]] as Vector2).lerp(plek[lijn[1]], s) + Vector2(4, 1), 5.0, 5.0, Palet.LICHT, 0.8)
	for i in 5:
		var r := 11.0 if k == 9 or k in [4, 5] or (k < 4 and (i + k) % 4 == 0) else 9.0
		_gloed(img, plek[i] + Vector2(4.5, 1.5), r, r, Palet.LICHT_D, 0.58)
	for i in 5:
		var q: Vector2i = Vector2i(plek[i])
		for r in [["..ddd...", -1], [".dgGhdyy", 0], ["dkgGHyYW", 1], [".dddddyy", 2], ["..d.d...", 3]]:
			for c in 8:
				var ch: String = r[0][c]
				if ch != ".": _stip(img, q.x - 2 + c, q.y + int(r[1]), {"d": Color("#5B4A66"), "g": Palet.MOS[2], "G": Palet.MOS[3], "h": Palet.MOS[2], "H": Palet.MOS[4], "k": OOG, "y": Palet.LICHT_D, "Y": Palet.LICHT, "W": Palet.LICHT}[ch])
	return _snij(img, -30, -44)

# ------------------------------------------------------------------ het deurtje

## Een laag houten deurtje in de rechter wand. Het zit dicht, maar door de kier komt blauw licht. Voetpunt = links onder, x loopt langs de wand.
static func deur(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for x in range(-3, 18):
		for y in range(0, 31):
			var u := (x - 7.0) / 7.6
			var hoog := 19.0 + 7.0 * sqrt(maxf(0.0, 1.0 - u * u))
			if x >= 0 and x < 15 and y < hoog: Vorm.bx(v, x, y, 0, 1, 1, 1, [H[2], H[1], H[2], H[3]][(x / 4) % 4] if x % 4 else H[4])
			elif Vector2((x - 7.0) / 10.6, maxf(0.0, y - 19.0) / 10.4).length() <= 1.0: Vorm.bx(v, x, y, 0, 1, 1, 3, H[5] if (y / 5 + (x / 6)) % 2 else H[4])
	for y in [5, 16]:
		Vorm.bx(v, 4, y, 1, 11, 2, 1, IJZER[1])
		Vorm.verf(v, 4, 4, y, y + 1, 1, 1, IJZER[0])
	Vorm.bx(v, 3, 11, 1, 2, 2, 2, Palet.GEEL[2])
	var pl := Art.bak(v)
	# de kier: links een streep licht en onderaan een dunne lijn
	for y in range(0, 41):
		var py := 2 - y - pl.dy
		for x in 3:
			var c: Color = [Color("#E9FBFF"), Color("#A9E6FF"), Color("#6DB9EE")][x] if k == 0 else [Color("#FFFFFF"), Color("#D3F4FF"), Color("#8FD0FA")][x]
			_stip(pl.img, 1 + x - pl.dx, py + x / 2, c)
	for x in range(3, 29): _stip(pl.img, 1 + x - pl.dx, 2 + x / 2 - pl.dy, Color("#A9E6FF") if x % 2 else Color("#7CC8F4"))
	return pl

# ------------------------------------------------------------------ de kar met jouw bed

## Tekent letters op een kant van een model, schuin mee. kant "x": de rechter kant (naar rechts loopt hij omhoog), "z": de linker kant (naar rechts omlaag).
static func _op_kant(pl: Art.Plaat, rijen: Array, px: int, py: int, kant: String, kl: Dictionary, groot := 1) -> void:
	for r in rijen.size() * groot:
		for c in rijen[0].length() * groot:
			var ch: String = rijen[r / groot][c / groot]
			if ch != ".": _stip(pl.img, px + c - pl.dx, py + r + (-(c / 2) if kant == "x" else c / 2) - pl.dy, kl[ch])

## De mijnkar: een plat houten dek op vier ijzeren wielen, met de dissel naar de tunnel. De twee wielen vooraan zijn zijn ogen, de kast ertussen zijn mond.
## 0 slaapt, 1 kijkt, 2 zegt piep (de wielen draaien), 3 gaapt.
static func kar(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for x in range(-16, 17):
		for z in range(-8, 10): Vorm.bx(v, x, 6, z, 1, 2, 1, H[1] if posmod(x, 5) else H[4])
		Vorm.verf(v, x, x, 6, 7, 9, 9, H[2] if absi(x) < 15 else H[3])
	Vorm.bx(v, -14, 4, 7, 29, 2, 1, H[4])
	Vorm.bx(v, -5, 0, 5, 11, 6, 4, H[3])                                   # de kast tussen de wielen
	Vorm.verf(v, -5, 5, 5, 5, 8, 8, H[2])
	for x in [-16, 14]: for z in [-8, 7]: Vorm.bx(v, x, 6, z, 3, 3, 3, IJZER[2])
	Vorm.tak(v, Vector3(-17, 6, 0), Vector3(-24, 2, 0), 0.7, IJZER[1])       # de dissel
	Vorm.bx(v, -25, 1, -3, 2, 2, 7, H[2])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	for wx in [-10, 10]: lijst.append([_wiel(k), wx * 2 - 20, wx + 10])
	var pl := M.samen(lijst)
	var mond: Array = [["...........", "..k.....k..", "...kkkkk...", "...........", "..........."], ["...kkkkk...", "...krrrk...", "....kkk....", "...........", "..........."], ["....kkk....", "...krrrk...", "...krrrk...", "....kkk....", "..........."], ["...kkkkk...", "..krrrrrk..", "..krrRrrk..", "..krRRRrk..", "...kkkkk..."]][k]
	_op_kant(pl, mond, -23, -2, "z", {"k": OOG, "r": Color("#A8505E"), "R": Palet.ROZE[2]})
	return _met_schaduw(pl, -18, 15, -7, 12)

## Een wiel, plat tegen de kant van de kar (vlak z): een ijzeren band met een oog erin. Voetpunt = het midden onder.
static func _wiel(k: int) -> Art.Plaat:
	var img := _nieuw(32, 44)
	for y in 44:
		for x in 32:
			var a := (x - 15.5) / 2.0
			var h := (a - (y - 32)) / 2.0 - 5.2                # boven of onder de as, in voxels
			var r := Vector2(a, h).length()
			if r > 5.7: continue
			var c: Color
			if r > 5.2: c = Color("#3C3A60")
			elif r > 3.9: c = IJZER[0] if a * 0.6 + h > 2.6 else (IJZER[1] if a * 0.6 + h > -1.5 else IJZER[2])
			elif r > 3.45: c = Color("#3C3A60")
			else:
				c = Color("#F6F4FF")
				if k in [0, 3]:                                     # het ooglid
					c = IJZER[1] if h > 0.2 else IJZER[0]
					if absf(h + 0.8 - absf(a) * 0.28) < 0.42 and absf(a) < 2.9: c = OOG
				else:
					var o := Vector2(a, h) - (Vector2(0.5, -0.3) if k == 1 else Vector2(-0.9, 0.6))
					if o.length() < 1.75: c = OOG
					if (o - Vector2(0.6, 0.8)).length() < 0.6: c = Color("#FFFFFF")
			img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -16, -32)

## De schaduw zit in de plaat, zodat ze meegaat als de kar weg is.
static func _met_schaduw(pl: Art.Plaat, x0: int, x1: int, z0: int, z1: int) -> Art.Plaat:
	var img := _nieuw(160, 110)
	for y in 110:
		for x in 160:
			var px := x - 80.0
			var py := y - 60.0
			var a := (py + px / 2.0) / 2.0
			var b := (py - px / 2.0) / 2.0
			if a >= x0 and a <= x1 and b >= z0 and b <= z1: img.set_pixel(x, y, ROOK)
	return M.samen([[_snij(img, -80, -60), 0, 0], [pl, 0, 0]])

static func bed(_p := {}) -> Array: return Wagon.bed({})

## Het krasje in het voeteneind van het bed: een poot en een hart, op het vlak naar rechts (x = 11). Zelfde voetpunt als het bed.
static func krasje(_p := {}) -> Art.Plaat:
	var img := _nieuw(30, 30)
	var pl := Art.Plaat.new(img, 10, -8)
	_op_kant(pl, [".a.a...aa.aa..", "aa.aa.aaaaaaa.", "aa.aa.aaaaaaa.", "......aaaaaaa.", ".aaa...aaaaa..", "aaaaa...aaa...", "aaaaa....a...."], 13, 4, "x", {"a": Color("#6A3B3E")})
	return _snij(img, 10, -8)

# ------------------------------------------------------------------ wie er bij je logeert

const KLEUR := {
	"schaap": [Color("#FFFDF6"), Color("#EDE6E6"), Color("#D3CAD6"), Color("#F4C8D5")],
	"dommel": [Color("#EDEFF6"), Color("#C9CCDC"), Color("#A0A6C0"), Color("#F4C8D5")],
	"wasbeer": [Color("#F6EEE4"), Color("#B3A8A4"), Color("#6E5F66"), Color("#8E7E83")],
	"kluit": [Color("#F4EFEA"), Color("#CBC4CA"), Color("#A79FB0"), Color("#F4C8D5")]}
const KRUIN := {
	"schaap": ["....ddddddddd....", "..ddwwwwwwwwwdd..", ".dwwWwwwwwWwwwwd.", ".dwwwwWwwwwwwWwd.", "ddwwwwwwWwwwwwwdd", "dppdwwwwwwwwwdppd", "dpppdffffffffpppd", ".dddfffffffffddd.", "...dfkkkffkkkfd..", "...dffffffffffd..", "...dffffffffffd..", "...dffffffffffd.."],
	"dommel": ["..d..........d...", ".dgd........dgd..", ".dgpd......dpgd..", "dggppd....dppggd.", "dgggpgddddgpgggd.", "dggggGggggGggggd.", "dgggGggGGggGgggd.", "dggggggggggggggd.", "dggkkkggggkkkggd.", "dggggggggggggggd.", "dwwggggggggggwwd.", "dwwwggggggggwwwd."],
	"wasbeer": ["..ddd......ddd...", ".dmmmd....dmmmd..", ".dmllmddddmllmd..", ".dmlggggggggmld..", "dggggggmmggggggd.", "dgggwwgmmgwwgggd.", "dwwwmmmggmmmwwwd.", "dwmmmmmggmmmmmwd.", "dmmkkkmwwmkkkmmd.", "dmmmmmmwwmmmmmmd.", "dwwmmmwwwwmmmwwd.", ".dwwwwwwwwwwwwd.."],
	"kluit": ["...dd.......dd...", "..dggd.....dggd..", "..dgpgd...dgpgd..", "..dgppd...dppgd..", "...dppgdddgppd...", "...ddhhhhhhhdd...", "..dhhhhhhhhhhHd..", ".dbbbbbbbbbbbbbd.", "dhhhhhhhhhhhhhHHd", ".dddddddddddddHd.", "..dggggwwwggggGd.", "..dkkkgwwwgkkkGd.", "..dggggwwwggggGd."]}
const KRUINKL := {
	"schaap": {"d": Color("#75698C"), "w": Color("#FFFDF6"), "W": Color("#E2DAE4"), "p": Color("#F4C8D5"), "f": Color("#E3C0B4"), "k": Color("#4A3F47")},
	"dommel": {"d": Color("#5F628A"), "g": Color("#C9CCDC"), "G": Color("#A0A6C0"), "p": Color("#F4C8D5"), "w": Color("#EDEFF6"), "k": Color("#4A3F47")},
	"wasbeer": {"d": Color("#57494F"), "g": Color("#B3A8A4"), "m": Color("#6E5F66"), "l": Color("#D8CCC3"), "w": Color("#F6EEE4"), "k": Color("#2F262B")},
	"kluit": {"d": Color("#5F587A"), "g": Color("#B0A9B6"), "G": Color("#938CA0"), "p": Color("#F3A9BA"), "h": Color("#F8E4BD"), "H": Color("#E2C290"), "b": Color("#9A7450"), "w": Color("#FFFDF6"), "k": Color("#4A3F47")}}
## Een bult onder de deken; alleen de kruin met de oren (of de helm) steekt eruit. wie: schaap dommel wasbeer kluit (een konijn met een helm).
## beeld 0 tot 3: hij ademt en er stijgen belletjes op. Voetpunt = midden op het bed, op de deken.
static func bezoek(p := {}) -> Art.Plaat:
	var wie: String = p.get("wie", "schaap")
	var k: int = p.get("beeld", 0)
	var c: Array = KLEUR[wie]
	var op := 0.5 if k in [1, 2] else 0.0
	var v: Array = []
	Vorm.ell(v, -1.2, 0.0, 0.0, 4.6, 5.4 + op, 6.2, Palet.WITHOUT[0], {"e": 2.4, "ymin": 0})
	for q in v: q["k"] = Wagon.TRUI[posmod(q["x"] + 8, 6)] if q["x"] > -5 else Palet.ROOD[2]
	if wie in ["dommel", "wasbeer"]:                                     # een staart die over de rand hangt
		var dik := 1.3 if wie == "dommel" else 2.0
		for i in 13:
			var t := i / 12.0
			Vorm.ell(v, 0.6 + t * 1.5, 1.8 - t * t * 7.0, 5.4 + 2.6 * sin(t * PI * 0.6), dik, dik, dik, c[2] if (i / 2) % 2 or i == 12 else c[0 if wie == "wasbeer" else 1], {"e": 2.2})
	var lijst: Array = [[Teken.vel(KRUIN[wie], KRUINKL[wie], -8, -12), 5, (-19 if wie == "kluit" else -16) - int(op * 2.0)], [Art.bak(v), 0, 0]]
	var bel := {"c": Color("#DDEFFF"), "o": Color("#FFFFFF"), "v": Color(0.62, 0.78, 1.0, 0.55)}
	var groot := Teken.vel(["..ccc..", ".cvvvc.", "cvovvvc", "cvovvvc", "cvvvvvc", ".cvvvc.", "..ccc.."], bel, -3, -6)
	var klein := Teken.vel([".cc.", "covc", "cvvc", ".cc."], bel, -2, -3)
	var stip := Teken.vel(["cc", "cc"], bel, -1, -1)
	var m := Vector2i(17, -29)
	lijst.append([stip if k < 2 else klein, m.x + [0, 1, 1, 2][k], m.y - k])
	lijst.append([klein if k < 2 else groot, m.x + [4, 5, 5, 6][k], m.y - 6 - k])
	if k < 2: lijst.append([groot, m.x + 9 + k, m.y - 13 - k])
	return M.samen(lijst)

# ------------------------------------------------------------------ het stootblok

## Balken met een dik kussen ervoor gebonden, tussen de kar en de muur in. 0 stil, 1 ingedeukt, 2 bol.
static func stootblok(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	for z in [-8, 6]:
		Vorm.bx(v, 0, 0, z, 3, 12, 3, H[3])
		Vorm.bx(v, 0, 11, z, 3, 1, 3, H[1])
		for i in 6: Vorm.bx(v, 3 + i, 0, z, 1, 7 - i, 3, H[4])
	for z in range(-10, 11): Vorm.bx(v, -1, 6, z, 2, 5, 1, Palet.ROOD[2] if posmod(z, 7) < 4 else Palet.WITHOUT[0])
	var rx: float = [3.4, 1.9, 4.4][k]
	var ry: float = [5.4, 6.0, 5.6][k]
	var n := v.size()
	Vorm.ell(v, -0.6 - rx, 9.4, 0.0, rx, ry, [8.4, 8.8, 8.6][k], Palet.ROZE[1], {"e": 2.7})
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		if absi(q["z"]) == 4: q["k"] = H[1]
		elif posmod(q["z"] + q["y"], 6) == 0 and posmod(q["z"] - q["y"], 6) == 0: q["k"] = Palet.ROZE[3]
	return v

# ------------------------------------------------------------------ de kristallen

const TINT := {
	"m": [Color("#FBFFFA"), Color("#E2F9EC"), Color("#B8F0DA"), Color("#86DFC6"), Color("#5CC0B0"), Color("#45999A"), Color("#3C6F80")],
	"b": [Color("#F6FCFF"), Color("#DCF1FB"), Color("#B2DFFA"), Color("#84C2F2"), Color("#619EE0"), Color("#4E7CC2"), Color("#445F9C")],
	"r": [Color("#FFF8F8"), Color("#FFE4E9"), Color("#FFC6D8"), Color("#F79FBE"), Color("#E07BA8"), Color("#B8619A"), Color("#8B5088")],
	"g": [Color("#FFFDF0"), Color("#FFF3C4"), Color("#FFE08C"), Color("#FBC565"), Color("#E8A150"), Color("#C07A50"), Color("#8E5656")]}
## [voet x, y, top x, y, halve breedte, soort]: vijf lampjes op een rij, elk met een kleintje ernaast.
const RIJ := [
	[[0, 0, -2, -25, 4.6, "g"], [-6, 2, -10, -9, 3.0, "g"]], [[15, -6, 17, -22, 3.6, "m"], [20, -4, 24, -13, 2.6, "m"]], [[31, -12, 30, -36, 5.0, "r"], [38, -11, 42, -22, 3.0, "r"]],
	[[47, -20, 47, -37, 3.6, "b"], [53, -21, 56, -30, 2.4, "b"]], [[62, -28, 64, -53, 4.6, "m"], [69, -28, 74, -38, 2.8, "m"]]]
## aan: hoeveel er branden (vanaf links), glans: in welk lampje een glinster zit.
static func kristal(p := {}) -> Art.Plaat:
	var aan: int = p.get("aan", 5)
	var glans: int = p.get("beeld", p.get("glans", -1))
	var img := _nieuw(130, 100)
	var o := Vector2(26, 78)
	for i in 5:
		if i >= aan: continue
		var q: Array = RIJ[i][0]
		var fel: bool = i == aan - 1 and p.get("fel", false) or p.get("alles", false)
		_gloed(img, o + Vector2(q[0], q[1] + 1), 25.0 if fel else 21.0, 11.0, TINT[q[5]][2], 0.55)
		_gloed(img, o + Vector2((q[0] + q[2]) / 2.0, (q[1] + q[3]) / 2.0), 18.0 if fel else 14.0, 22.0 if fel else 18.0, TINT[q[5]][2], 0.62 if fel else 0.42)
	for i in range(4, -1, -1):
		for q: Array in RIJ[i]: _zuil(img, q, o, 1 if i >= aan else (-1 if p.get("alles", false) or (p.get("fel", false) and i == aan - 1) else 0))
		if i == glans and i < aan:
			var t: Array = RIJ[i][0]
			var g := Vector2i(int(o.x + t[2]) + 1, int(o.y + t[3]) + 8)
			for e in [[0, 0], [1, 0], [-1, 0], [2, 0], [-2, 0], [0, 1], [0, -1], [0, 2], [0, -2]]: _stip(img, g.x + e[0], g.y + e[1], Color("#FFFFFF"))
	return _snij(img, -int(o.x), -int(o.y))

static func _zuil(img: Image, q: Array, o: Vector2, donker: int) -> void:
	var a := Vector2(q[0], q[1])
	var b := Vector2(q[2], q[3])
	var lang := a.distance_to(b)
	var as_ := (b - a) / lang
	var n := Vector2(-as_.y, as_.x)
	var w: float = q[4]
	var rij: Array = TINT[q[5]]
	for y in img.get_height():
		for x in img.get_width():
			var r := Vector2(x, y) - o - a
			var s := r.dot(as_)
			var t := r.dot(n)
			if s < -2.0 or s > lang + 1.0: continue
			var punt := w * 1.6
			var hw := w if s < lang - punt else w * (lang - s) / punt
			if absf(t) > hw + 1.0: continue
			var u := t / maxf(hw, 0.5)
			var k: Color = rij[6]
			if absf(t) <= hw and s >= -1.0 and s <= lang:
				var i := 4 if u < -0.36 else (2 if u < 0.4 else 3)
				if s > lang - punt * 1.05 - absf(u) * w * 0.5: i -= 2
				elif s < lang * 0.25: i += 1
				if absf(u + 0.36) * hw < 0.6: i = 1
				if donker > 0: k = rij[clampi(i + 2, 3, 6)].lerp(Color("#5A5698"), 0.52)
				else: k = rij[clampi(i + donker, 0, 5)]
			_stip(img, x, y, k)

# ------------------------------------------------------------------ de druppel

## Het plasje, 12 beeldjes: stil, en dan kringen als de druppel valt.
static func plasje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _nieuw(48, 26)
	var m := Vector2(24, 13)
	for y in 26:
		for x in 48:
			var q := Vector2(x + 0.5, y + 0.5) - m
			var r := Vector2(q.x / 22.0, q.y / 10.5).length() + (Ruis.vlek(x, y * 2.0, 9.0, 3) - 0.5) * 0.24
			if r > 1.0: continue
			var c := Color("#3F5CA0") if r > 0.9 else (Color("#5D86CC") if q.y + q.x * 0.2 > -1.0 else Color("#7FB0E6"))
			if r < 0.9 and Ruis.vlek(x, y * 4.0, 10.0, 7) > 0.66: c = Color("#A9D4F6")
			var kring := k - 7
			if kring >= 0:
				var e := Vector2(q.x, q.y * 2.0).length()
				if absf(e - (3.0 + kring * 4.2)) < 1.0 and r < 0.9: c = Color("#E9F7FF") if kring < 3 else Color("#A9D4F6")
			img.set_pixel(x, y, c)
	if k == 7: for q in [[24, 5], [21, 7], [27, 7], [24, 6]]: _stip(img, q[0], q[1], Color("#E9F7FF"))
	return Art.Plaat.new(img, -24, -13)

const VAL := [0, 0, 0, 14, 62, 128, 190]
## De druppel op weg van het dak naar het plasje: hangt, wordt zwaar en valt. Voetpunt = het plasje; hoog = hoeveel pixels.
static func druppel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k >= 7: return leeg()
	var hoog: int = p.get("hoog", 200)
	var bol: Array = [["b"], ["bw", "BB"], [".b.", "bwb", "BbB", ".B."], [".b.", ".b.", "bwb", "BbB", ".B."]][mini(k, 3)]
	return Teken.vel(bol, {"b": Color("#A9D4F6"), "w": Color("#FFFFFF"), "B": Color("#6E9FDC")}, -1, -hoog + int(VAL[k] * hoog / 200.0))

# ------------------------------------------------------------------ de wortel

## Een dikke wortel van het dak tot op de vloer, helemaal rechts; onderaan krult hij om in een grote teen. Voetpunt = waar hij de vloer raakt.
## 0 stil, 1 en 2 de teen wiebelt, 3 tot 6 valt er een vlok langs die op zijn teen landt.
static func wortel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var hoog := 266
	var img := _nieuw(70, hoog + 24)
	var c := Curve2D.new()
	c.add_point(Vector2(62, -6))
	c.add_point(Vector2(50, 90), Vector2(8, -40), Vector2(-7, 26))
	c.add_point(Vector2(56, 190), Vector2(-5, -40), Vector2(4, 24))
	c.add_point(Vector2(46, hoog - 6), Vector2(8, -20), Vector2(-5, 10))
	c.add_point(Vector2(24, hoog + 6 + [0, -3, 2, 0, 0, 0, -2][k]), Vector2(9, 3), Vector2(-4, 0))
	_koord(img, c, 8.6, 5.0, 3)
	var zij := Curve2D.new()
	zij.add_point(Vector2(54, 70))
	zij.add_point(Vector2(36, 92), Vector2(8, -10), Vector2(-6, 8))
	zij.add_point(Vector2(33, 112), Vector2(2, -8))
	_koord(img, zij, 3.4, 0.8, 5)
	zij = Curve2D.new()
	zij.add_point(Vector2(52, hoog - 14))
	zij.add_point(Vector2(74, hoog + 16), Vector2(-8, -12))
	_koord(img, zij, 5.4, 3.4, 7)
	# de teen: een nagel van schors
	var t := Vector2i(21, hoog + 5 + [0, -3, 2, 0, 0, 0, -2][k])
	for q in [[-1, -2], [0, -2], [-2, -1], [-1, -1], [0, -1], [-2, 0], [-1, 0], [-2, 1]]: _stip(img, t.x + q[0], t.y + q[1], H[0] if q[1] < 0 else H[1])
	if k >= 3:
		var vy: int = [hoog - 92, hoog - 58, hoog - 26, hoog - 5 - 2][k - 3]
		var vx: int = [27, 22, 26, 23][k - 3]
		for q in [[0, 0], [1, 0], [-1, 0], [2, 0], [-2, 0], [0, 1], [0, -1], [0, 2], [0, -2], [1, 1], [-1, -1], [1, -1], [-1, 1]]: _stip(img, vx + q[0], vy + q[1], Color("#FFFFFF") if q[0] * q[1] == 0 else Color("#CBE4FF"))
	return _snij(img, -40, -hoog)

static func _koord(img: Image, c: Curve2D, r0: float, r1: float, zaad: int) -> void:
	var lang := c.get_baked_length()
	for i in int(lang * 2.0):
		var f := i / (lang * 2.0)
		var m := c.sample_baked(f * lang)
		var ri := (c.sample_baked(minf(lang, f * lang + 1.0)) - m).orthogonal().normalized()
		if ri.length() < 0.5: continue
		if ri.x < 0.0 or (absf(ri.x) < 0.2 and ri.y > 0.0): ri = -ri
		var r := lerpf(r0, r1, f) * (0.92 + 0.16 * sin(f * lang * 0.13 + zaad))
		for e2 in range(-ceili(r) * 2, ceili(r) * 2 + 1):
			var e := e2 / 2.0
			if absf(e) > r + 0.8: continue
			var q := (m + ri * e).round()
			var l := e / r + (Ruis.vlek(e * 2.2 + zaad * 9.0, f * lang * 0.2, 2.3, 6) - 0.5) * 0.95
			var k: Color = WORTEL[0 if l > 0.72 else (1 if l > 0.25 else (2 if l > -0.3 else 3))]
			if absf(e) > r - 0.2: k = WORTEL[4]
			_stip(img, int(q.x), int(q.y), k)
const WORTEL := [Color("#D9B49A"), Color("#BC937F"), Color("#9A756E"), Color("#7A5B66"), Color("#4E3D5C")]

# ------------------------------------------------------------------ sporen op de vloer (getekend op pixels van het beeld; voetpunt = (164, 160))

## Van het bed naar de spleet: twee rijtjes kleine pootjes, met een dun streepje van een staart ertussen.
static func molspoor(_p := {}) -> Art.Plaat:
	var img := _nieuw(90, 80)
	var c := Curve2D.new()
	c.add_point(Vector2(133, 222) - Vector2(100, 155))
	c.add_point(Vector2(150, 196) - Vector2(100, 155), Vector2(-10, 10), Vector2(8, -10))
	c.add_point(Vector2(154, 160) - Vector2(100, 155), Vector2(4, 14))
	var lang := c.get_baked_length()
	for i in int(lang):
		var m := c.sample_baked(i)
		if i % 5 < 3: _stip(img, int(m.x), int(m.y), Color("#8A5F5E"))
	for i in int(lang / 8.0):
		var m := c.sample_baked(i * 8.0 + 3.0)
		var ri := (c.sample_baked(minf(lang, i * 8.0 + 5.0)) - m).orthogonal().normalized()
		var kant := 1.0 if i % 2 else -1.0
		var q := (m + ri * 4.6 * kant).round()
		for e in [[0, 0, 0], [1, 0, 0], [0, 1, 1], [1, 1, 1], [-1, -1, 0], [1, -1, 0], [2, 0, 1], [-1, 1, 1]]: _stip(img, int(q.x) + e[0], int(q.y) + e[1], [AARDE[3], AARDE[2]][e[2]])
	return _snij(img, 100 - 164, 155 - 160)

## Grote poten van sneeuw: van de drempel naar de kristallen.
static func poten(_p := {}) -> Art.Plaat:
	var img := _nieuw(80, 150)
	var c := Curve2D.new()
	c.add_point(Vector2(176, 166) - Vector2(140, 155))
	c.add_point(Vector2(182, 220) - Vector2(140, 155), Vector2(-4, -20), Vector2(4, 20))
	c.add_point(Vector2(196, 288) - Vector2(140, 155), Vector2(-4, -24))
	var lang := c.get_baked_length()
	var n := int(lang / 17.0)
	for i in n + 1:
		var m := c.sample_baked(minf(lang, i * 17.0 + 2.0))
		var q := Vector2i((m + Vector2(8.0 if i % 2 else -8.0, 0)).round())
		var rijen := ["...oo..oo...", "...oo..oo...", "oo........oo", "oO..oooo..Oo", "...oooooo...", "..oooooooo..", "..oooooooO..", "...OOOOOO..."]
		for y in 8:
			for x in 12:
				var ch: String = rijen[y][x]
				if ch != ".": _stip(img, q.x - 6 + x, q.y - 4 + y, Palet.SNEEUW[0] if ch == "o" else Palet.SNEEUW[4])
	return _snij(img, 140 - 164, 155 - 160)

## De vuurvlieg van dit verhaal, met een grotere gloed: hij is hier niet het enige lichtje.
static func vuurvlieg(p := {}) -> Art.Plaat:
	var a := TAU * int(p.get("beeld", 0)) / 6.0
	var img := _nieuw(60, 50)
	_gloed(img, Vector2(30 + cos(a) * 9.0, 25 + sin(a) * 5.0), 17.0, 14.0, Palet.LICHT, 0.7)
	return M.samen([[Art.Plaat.new(img, -30, -46), 0, 0], [N.vuurvlieg(p), 0, 0]])

# ------------------------------------------------------------------ Tuur die landt

## Een uil met een slaapmuts daalt uit de lucht, met een lantaarn aan een stok. Voetpunt = staplek gast2, in de spleet. 0 en 1 een lichtje tussen de sterren, 2 en 3
## halverwege en klein, 7 en 8 dichterbij, 4 en 5 vlak boven de drempel met zijn vleugels wijd (om en om: vleugels op en neer), 6 hij staat, zijn vleugels gaan dicht.
static func landt(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var om := k % 2
	var kl := {"d": Color("#2F3568"), "b": Color("#46509A"), "B": Color("#6470B8"), "w": Color("#F6F1F0"), "g": Palet.GEEL[2], "k": OOG, "o": Palet.HERFST[2], "p": Color("#A88CC0"), "h": H[3], "Y": Palet.LICHT, "y": Palet.LICHT_D, "r": H[5]}
	if k < 2:
		var img := _nieuw(40, 40)
		_gloed(img, Vector2(24, 25), 15.0, 15.0, Palet.LICHT_D, 0.7)
		var klein := Teken.vel([["b...dddg...b", "bb.dBBBdg.bb", ".bbbBBBBbbb.", "...dwwwwd...", "...dkookd...", "....dwwd....", "....o..o...."], ["....dddg....", "...dBBBdg...", ".bbbBBBBbbb.", "bb.dwwwwd.bb", "b..dkookd..b", "....dwwd....", "....o..o...."]][om], kl, -6, -5)
		return M.samen([[Art.Plaat.new(img, -20, -20), 0, -92 + om * 3], [klein, 0, -92 + om * 3], [Teken.vel(["r", "Y", "y"], kl, 0, 0), 4, -90 + om * 3]])
	if k > 6:                                                                # 7 en 8: tussen halverwege en vlak boven de drempel, op bijna driekwart
		var heel: Art.Plaat = landt({"beeld": k - 3})
		return M.samen([[_kleiner(heel, 0.68), 0, -24 + om * -3]])
	if k in [2, 3]: return M.samen([[_kleiner(landt({"beeld": k + 2}), 0.42), 0, -44 + om * 3]])          # halverwege, nog klein
	var uil := Art.dier("uil", "rust", 3, "sterrenkijker")
	if k == 6: return M.samen([[_gloedplek(30, -12, 22.0), 0, 0], [uil, 0, 0], [_lantaarnstok(kl, 0), 0, 0]])
	var hoog := -9 + om * 3
	return M.samen([[_gloedplek(32, -12, 22.0), 0, hoog], [_vleugel(-1, om), 0, hoog], [_vleugel(1, om), 0, hoog], [uil, 0, hoog], [_lantaarnstok(kl, 1), 0, hoog]])

## Een plaat kleiner, om zijn voetpunt: elke pixel krijgt de kleur die in zijn vakje het meest voorkomt, zodat de lijnen scherp blijven.
static func _kleiner(pl: Art.Plaat, f: float) -> Art.Plaat:
	var x0 := floori(pl.dx * f)
	var y0 := floori(pl.dy * f)
	var img := _nieuw(ceili(pl.img.get_width() * f) + 1, ceili(pl.img.get_height() * f) + 1)
	for y in img.get_height():
		for x in img.get_width():
			var stem := {}
			for j in 3: for i in 3:
				var q := Vector2i(floori((x0 + x + (i + 0.5) / 3.0) / f) - pl.dx, floori((y0 + y + (j + 0.5) / 3.0) / f) - pl.dy)
				if q.x < 0 or q.y < 0 or q.x >= pl.img.get_width() or q.y >= pl.img.get_height(): continue
				var c := pl.img.get_pixelv(q)
				if c.a > 0.02: stem[c] = stem.get(c, 0) + (2 if c.a > 0.9 and c.get_luminance() < 0.25 else 1)      # een donker lijntje wint
			var beste := Color(0, 0, 0, 0)
			var n := 1
			for c: Color in stem: if stem[c] > n:
				n = stem[c]
				beste = c
			img.set_pixel(x, y, beste)
	return Art.Plaat.new(img, x0, y0)

## Een wijde vleugel achter het lijf: vier lange veren. kant -1 links, 1 rechts; neer: 1 = omlaag.
static func _vleugel(kant: int, neer: int) -> Art.Plaat:
	var img := _nieuw(80, 70)
	for i in range(3, -1, -1):
		var h := (-0.75 if neer == 0 else 0.05) + i * 0.34
		var lang := 29.0 - i * 4.0
		var van := Vector2(40 + kant * 8, 40)
		var naar := van + Vector2(kant * cos(h), sin(h)) * lang
		for y in 70:
			for x in 80:
				var q := Vector2(x, y)
				var t := clampf((q - van).dot(naar - van) / (naar - van).length_squared(), 0.0, 1.0)
				var af := (q - van - (naar - van) * t).length()
				var r := 3.6 + 1.6 * sin(t * PI)
				if af > r: continue
				img.set_pixel(x, y, Color("#2F3568") if af > r - 1.1 else (Color("#6470B8") if (q - van).cross(naar - van) * kant > 0.0 else Color("#46509A")))
	return _snij(img, -40, -62)

static func _lantaarnstok(kl: Dictionary, zwaai: int) -> Art.Plaat:
	var img := _nieuw(40, 40)
	for i in 24: for d in 2: _stip(img, i, 14 - i / 3 + d, H[2] if d == 0 else H[5])
	var l := Teken.vel(["...r...", "...r...", "..rrr..", ".rrrrr.", ".yYYYy.", ".yYWYy.", ".yYWYy.", ".yYYYy.", ".rrrrr."], kl.merged({"W": Color("#FFFFFF")}), 0, 0)
	img.blend_rect(l.img, Rect2i(Vector2i.ZERO, l.img.get_size()), Vector2i(19 + zwaai * 2, 8))
	return Art.Plaat.new(img, 7, -26)

static func _gloedplek(px: int, py: int, r: float) -> Art.Plaat:
	var img := _nieuw(60, 60)
	_gloed(img, Vector2(30, 30), r, r, Palet.LICHT_D, 0.6)
	return Art.Plaat.new(img, px - 30, py - 30)

# ------------------------------------------------------------------ vooraan

## Ronde stenen in de hoeken onderaan, in de schemer. kant 0 links, 1 rechts. Voetpunt = de hoek van het beeld.
static func rots_voor(p := {}) -> Art.Plaat:
	var kant: int = p.get("kant", 0)
	var img := _nieuw(74, 52)
	var bollen: Array = [[4, 44, 20, 17], [27, 50, 15, 11], [44, 55, 12, 9]] if kant == 0 else [[70, 46, 18, 13], [50, 54, 15, 10]]
	for b: Array in bollen:
		for y in 52:
			for x in 74:
				var q := Vector2((x + 0.5 - b[0]) / b[2], (y + 0.5 - b[1]) / b[3])
				var r := q.length()
				if r > 1.0: continue
				var l := q.dot(Vector2(0.5, -0.8))
				img.set_pixel(x, y, Wand.STEEN[8] if r > 1.0 - 1.3 / b[3] else Wand.STEEN[clampi(int(6.0 - l * 2.6 + (0.3 if (x + y) % 2 else 0.0)), 3, 7)].lerp(Color("#8A5FA8"), 0.14))
	return _snij(img, 0 if kant == 0 else -74, -52)

## Dunne worteltjes die uit het dak hangen.
static func dakwortels(p := {}) -> Art.Plaat:
	var img := _nieuw(40, 70)
	for i: int in int(p.get("n", 3)):
		var c := Curve2D.new()
		var x := 6.0 + i * 10.0
		var l: float = [38.0, 58.0, 28.0, 46.0][(i + int(p.get("zaad", 0))) % 4]
		c.add_point(Vector2(x, -2))
		c.add_point(Vector2(x + [4, -3, 5][i % 3], l * 0.6), Vector2(0, -8), Vector2(-3, 8))
		c.add_point(Vector2(x + [0, 2, 1][i % 3], l), Vector2(3, -5))
		_koord(img, c, 2.2, 0.6, 3 + i)
	return _snij(img, 0, 0)
