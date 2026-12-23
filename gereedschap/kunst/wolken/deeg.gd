# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een ding als vector, en twee manieren om er kunstpixels van te maken: van wolk (rond, met pluizen) of van papier (rechte randen, vouwen).
##   var d := Deeg.new(128, 88)
##   d.deel()                                   een nieuw deel, voor wat er al is: er komt een schaduwlijntje omheen; d.deel(1) = een tint donkerder
##   d.rol([[20, 40, 8], [60, 44, 12]])         een worst door de punten, met hun straal
##   d.wiel(34, 60, 18, 3)                      een ring
##   d.veld([[46, 30], [82, 30], [80, 62]], 8)  een veelhoek met een ronde rand eromheen
##   d.hap([[60, 40], [90, 10], [98, 30]])      een stuk eruit, in dit deel
##   d.inkt([[84, 40, 3]])                      een oog, een mond, een streep; d.licht(...) = een glimlicht; d.geel(...); d.goud(x, y, r) = een ster
##   d.maak("wolk" of "papier", 1.0)            het plaatje; tweede = de maat
const Ruis := preload("res://kern/ruis.gd")

const VERF := {
	"wolk": {"tint": [Color("#FFFFFF"), Color("#EDE9FA"), Color("#CFC6EA"), Color("#A99DD2")], "rand": Color("#8B80BF"), "inkt": Color("#4C4585"), "licht": Color("#FFFFFF"), "geel": Color("#FFD767")},
	"papier": {"tint": [Color("#FFFDF4"), Color("#F5ECDC"), Color("#E3D5C6"), Color("#C9B7B1")], "rand": Color("#8D7C8E"), "inkt": Color("#5B4A66"), "licht": Color("#FFFDF4"), "geel": Color("#C9823A")},
}
const GOUD := [Color("#C9823A"), Color("#FFD767"), Color("#FFF6CC")]
const ZON := Vector3(0.46, -0.62, 0.64)
const DIK := 13.0                       ## zo ver van de rand is het ding op zijn dikst

var b := 0
var h := 0
var _delen: Array = []                  ## per deel {"rol": [[a, ra, b, rb]], "wiel": [], "hap": [], "veld": [], "toon"}
var _merk: Array = []                   ## [soort, [a, ra, b, rb]] of ["goud", m, r]

func _init(breed: int, hoog: int) -> void:
	b = breed
	h = hoog
	deel()

func deel(toon := 0) -> void: _delen.append({"rol": [], "wiel": [], "hap": [], "veld": [], "toon": toon})

static func _stukken(p: Array) -> Array:
	var uit := []
	for i in maxi(1, p.size() - 1):
		var q: Array = p[mini(i + 1, p.size() - 1)]
		uit.append([Vector2(p[i][0], p[i][1]), float(p[i][2]), Vector2(q[0], q[1]), float(q[2])])
	return uit

func rol(p: Array) -> void: _delen[-1]["rol"].append_array(_stukken(p))
func wiel(x: float, y: float, r: float, dik: float) -> void: _delen[-1]["wiel"].append([Vector2(x, y), r, dik])
static func _hoeken(p: Array) -> PackedVector2Array: return PackedVector2Array(p.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
func hap(p: Array) -> void: _delen[-1]["hap"].append(_hoeken(p))
func veld(p: Array, r: float) -> void: _delen[-1]["veld"].append([_hoeken(p), r])
func inkt(p: Array) -> void: for s: Array in _stukken(p): _merk.append(["inkt", s])
func licht(p: Array) -> void: for s: Array in _stukken(p): _merk.append(["licht", s])
func geel(p: Array) -> void: for s: Array in _stukken(p): _merk.append(["geel", s])
func goud(x: float, y: float, r: float) -> void: _merk.append(["goud", Vector2(x, y), r])
## Twee ogen met een glimlicht, of een boogje als ze dicht zijn.
func oog(x: float, y: float, r := 3.0, dicht := false) -> void:
	if dicht: inkt([[x - r, y, 0.8], [x, y + 1.6, 0.8], [x + r, y, 0.8]])
	else:
		inkt([[x, y - 0.6, r], [x, y + 0.6, r]])
		licht([[x + r * 0.35, y - r * 0.45, r * 0.34]])

static func _af(q: Vector2, s: Array, hoekig: bool) -> float:
	var ab: Vector2 = s[2] - s[0]
	var t := clampf((q - s[0]).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	var v: Vector2 = q - s[0] - ab * t
	return (_kant(v) if hoekig else v.length()) - lerpf(s[1], s[3], t)

## Afstand in een achthoek: zo krijgt papier rechte randen.
static func _kant(v: Vector2) -> float:
	return maxf(maxf(absf(v.x), absf(v.y)), (absf(v.x) + absf(v.y)) * 0.7654) * 0.98

static func _buiten(q: Vector2, d: Dictionary, hoekig: bool) -> float:
	var m := 99.0
	for s: Array in d["rol"]: m = minf(m, _af(q, s, hoekig))
	for w: Array in d["wiel"]: m = minf(m, absf((_kant(q - w[0]) if hoekig else (q - w[0]).length()) - w[1]) - w[2])
	for f: Array in d["veld"]: m = minf(m, _tot(q, f[0]) - f[1])
	for p: PackedVector2Array in d["hap"]: m = maxf(m, -_tot(q, p))
	return m

## Afstand tot de rand van een veelhoek; binnen is min.
static func _tot(q: Vector2, p: PackedVector2Array) -> float:
	var m := 99.0
	for i in p.size(): m = minf(m, q.distance_to(Geometry2D.get_closest_point_to_segment(q, p[i], p[(i + 1) % p.size()])))
	return -m if Geometry2D.is_point_in_polygon(q, p) else m

## Pluizen: koepeltjes op een los raster, 0 tot 1.
static func _pluis(q: Vector2, maat: float, zaad: int) -> float:
	var c := Vector2i((q / maat).floor())
	var beste := 0.0
	for j in range(-1, 2): for i in range(-1, 2):
		var k := c + Vector2i(i, j)
		var m := (Vector2(k) + Vector2(0.2 + 0.6 * Ruis.punt(k.x, k.y, zaad), 0.2 + 0.6 * Ruis.punt(k.x, k.y, zaad + 9))) * maat
		var t := 1.0 - q.distance_squared_to(m) / (maat * maat * 0.92)
		if t > 0.0: beste = maxf(beste, sqrt(t))
	return beste

static func _bult(buiten: float) -> float:
	var t := clampf(-buiten / DIK, 0.0, 1.0)
	return DIK * sqrt(1.0 - (1.0 - t) * (1.0 - t))

func maak(stof := "wolk", maat := 1.0, zaad := 3) -> Image:
	var bw := ceili(b * maat)
	var bh := ceili(h * maat)
	var v: Dictionary = VERF[stof]
	var papier := stof == "papier"
	var rauw := 2.6 if not papier else 0.0
	var n := (bw + 1) * (bh + 1)
	var bij := PackedInt32Array()                # welk deel ligt hier boven; -1 = lucht
	bij.resize(n)
	bij.fill(-1)
	var hoog := PackedFloat32Array()
	hoog.resize(n)
	var onder := PackedByteArray()               # vlak achter de rand van een deel dat ervoor ligt
	onder.resize(n)
	for nr in _delen.size():
		var d: Dictionary = _delen[nr]
		for y in bh + 1: for x in bw + 1:
			var q := Vector2(x + 0.5, y + 0.5) / maat
			var buiten := _buiten(q, d, papier)
			if buiten > 4.0: continue
			var pl := _pluis(q, 11.0, zaad + nr) if not papier else 0.0
			var rand := buiten - rauw * (pl - 0.45)
			var i := y * (bw + 1) + x
			if rand < 0.0:
				bij[i] = nr
				hoog[i] = _bult(rand) + pl * 3.0 * clampf(1.0 + rand / 16.0, 0.12, 1.0)
				onder[i] = 0
			elif rand < 1.7 / maat and bij[i] >= 0: onder[i] = 1
	var img := Image.create_empty(bw, bh, false, Image.FORMAT_RGBA8)
	for y in bh: for x in bw:
		var i := y * (bw + 1) + x
		if bij[i] < 0:
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p := Vector2i(x, y) + o
				if p.x >= 0 and p.y >= 0 and p.x < bw and p.y < bh and bij[p.y * (bw + 1) + p.x] >= 0:
					img.set_pixel(x, y, v["rand"])
					break
			continue
		var l := 0.0
		if papier: l = _vouw(Vector2(x + 0.5, y + 0.5) / maat, bij[i], maat)
		else:
			var dx := (hoog[i + 1] - hoog[i]) * maat if bij[i + 1] == bij[i] else -1.0
			var dy := (hoog[i + bw + 1] - hoog[i]) * maat if bij[i + bw + 1] == bij[i] else -1.4
			l = Vector3(-dx, -dy, 1.0).normalized().dot(ZON) - 0.16 * ((y / maat) / h - 0.4)
		var t := 0 if l > 0.66 else 1 if l > 0.42 else 2 if l > 0.05 else 3
		img.set_pixel(x, y, v["tint"][clampi(t + onder[i] * 2 + int(_delen[bij[i]]["toon"]), 0, 3)])
	for m: Array in _merk: _zet(img, m, v, maat)
	return img

## Papier: vlakke driehoeken met een vouw ertussen. Het vlak vangt licht naar hoe het dier daar staat.
func _vouw(q: Vector2, nr: int, maat: float) -> float:
	var r := 13.0
	var hoeken := func(p: Vector2) -> Array:
		var g := Vector2(p.x / r + p.y / r * 0.5, p.y / r)
		var c := g.floor()
		var f := g - c
		return [c, c + Vector2(1, 0), c + Vector2(0, 1)] if f.x + f.y < 1.0 else [c + Vector2(1, 1), c + Vector2(0, 1), c + Vector2(1, 0)]
	var h1: Array = hoeken.call(q)
	var p := h1.map(func(c: Vector2) -> Vector2: return Vector2((c.x - c.y * 0.5) * r, c.y * r))
	var z := p.map(func(w: Vector2) -> float: return _bult(_buiten(w, _delen[nr], true)) + 5.0 * Ruis.punt(int(w.x), int(w.y), 5))
	var a := Vector3(p[1].x - p[0].x, p[1].y - p[0].y, z[1] - z[0])
	var e := Vector3(p[2].x - p[0].x, p[2].y - p[0].y, z[2] - z[0])
	var nn := a.cross(e).normalized()
	if nn.z < 0.0: nn = -nn
	var l := nn.dot(ZON)
	if hoeken.call(q + Vector2(0, 1) / maat) != h1 or hoeken.call(q + Vector2(1, 0) / maat) != h1: l -= 0.24      # de vouw
	return l

static func _zet(img: Image, m: Array, v: Dictionary, maat: float) -> void:
	for y in img.get_height(): for x in img.get_width():
		var q := Vector2(x + 0.5, y + 0.5) / maat
		if m[0] == "goud":
			var w: Vector2 = q - m[1]
			var a := absf(fposmod(w.angle() + PI * 0.5 + PI / 5.0, TAU / 5.0) - PI / 5.0)      # van een punt af: 0 tot 36 graden
			var r: float = m[2] * 0.4 * sin(PI / 5.0) / (sin(a) * (1.0 - 0.4 * cos(PI / 5.0)) + 0.4 * sin(PI / 5.0) * cos(a))
			if w.length() < r + 1.0 / maat: img.set_pixel(x, y, GOUD[0 if w.length() > r else 2 if w.length() < m[2] * 0.3 else 1])
		elif _af(q, m[1], false) < 0.25 / maat - 0.25: img.set_pixel(x, y, v[m[0]])
