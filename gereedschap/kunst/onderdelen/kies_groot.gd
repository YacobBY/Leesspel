# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## spel/beeld/kies_groot.png + .json: de foto's op de kaartjes van het beginscherm.   bak.sh kies_groot
##   aflevering1/72 /56 /48 /40 /32    elk verhaal op elke maat EIGEN getekend (niets verkleind, niets uitgesneden): op elke maat staat het ding er helemaal op
##   wolk, wolk_klein                  wit wolkje met een blauwe pijl omlaag: moet nog opgehaald worden
##   geen, geen_klein                  grijs wolkje met een streepje: geen internet
##   start                             het driehoekje op de grote knop, 13 x 13
##   kop/hond, poot/hond               de kop van je dier recht van voren (als zijn portret), met rondom een lijn; en een van zijn voorpoten. Ook poes, konijn en vos.
##                                     Over de rand van een kaartje kijkt hij tot net onder zijn neus (strook.gd: NEUS), op de knop "mijn dier" staat hij er helemaal
## Per verhaal een gezicht waar je heen wilt: 1 een vlieger zonder wind, 2 de hond van de post met een hoorn aan zijn oor, 3 een iglo die je bed in zijn mond heeft,
## 4 de zon op een bankje met zijn koffer, 5 een kikker in een regen van brieven, 6 een bord waar de woorden vanaf gevallen zijn.
## Op het kaartje valt boven in het midden een teken (strik, wolkje) over de foto, en op het grote kaartje onder in het midden het nummer (10 pixels): houd die plekken rustig.
## Tekenen gaat in eigen maten van het onderwerp; `zet(m, k)` legt het midden en de schaal vast. Een nieuw verhaal: een functie _7(s) en de lijst VERHALEN.
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Gasten := preload("res://kern/gasten.gd")

const MATEN := [72, 56, 48, 40, 32]
const VERHALEN := 6
const RAND := Color("#6B5876")
const INKT := Color("#4B3F52")
const OOG := Color("#4F3D37")
const GEEL := [Color("#FFF6CC"), Color("#FFEB9C"), Color("#FFDC70"), Color("#F8C650"), Color("#E5A344")]
const KOPER := [Color("#FFE6B0"), Color("#FBD07E"), Color("#E9AE58"), Color("#C98A44"), Color("#9C6638"), Color("#74492F")]
const VACHT := [Color("#F3CFA0"), Color("#EBBF8C"), Color("#E0AC78"), Color("#C99468"), Color("#A97A58")]
const OOR := [Color("#C98A5C"), Color("#B87850"), Color("#A46844"), Color("#8A563A"), Color("#6E4530")]
const SNUIT := [Color("#FFF6E6"), Color("#F9EAD2"), Color("#EFDBBE"), Color("#DEC5A6")]
const PET := [Color("#7E9BD0"), Color("#6585C2"), Color("#5273B2"), Color("#43609C"), Color("#364E82")]

var t: Penseel
var s := 72                            ## maat van de foto
var m := Vector2.ZERO
var k := 1.0
var a := 0.0
var img: Image

static func bak(uit: String) -> void:
	var pl := {}
	for nr in range(1, VERHALEN + 1):
		for maat: int in MATEN: pl["aflevering%d/%d" % [nr, maat]] = Art.Plaat.new(foto(nr, maat), 0, 0)
	pl["wolk"] = Art.Plaat.new(wolk(WOLK, PIJL, Color.WHITE, Color("#5B9BD8")), 0, 0)
	pl["wolk_klein"] = Art.Plaat.new(wolk(WOLK_K, PIJL_K, Color.WHITE, Color("#5B9BD8")), 0, 0)
	pl["geen"] = Art.Plaat.new(wolk(WOLK, STREEP, Color("#E9E6EC"), Color("#8F8798")), 0, 0)
	pl["geen_klein"] = Art.Plaat.new(wolk(WOLK_K, STREEP_K, Color("#E9E6EC"), Color("#8F8798")), 0, 0)
	var dr := Image.create_empty(13, 13, false, Image.FORMAT_RGBA8)
	for y in 13: for x in 2 * (6 - absi(6 - y)) + 1: dr.set_pixel(x, y, INKT)
	pl["start"] = Art.Plaat.new(dr, 0, 0)
	for d: String in JIJ:
		for q: String in ["kop", "poot"]:
			var f := _vel(44)
			f.call("_%s_%s" % [q, d] if q == "kop" else "_poot", d)
			f.klaar()
			var r: Rect2i = f.img.get_used_rect()
			pl["%s/%s" % [q, d]] = Art.Plaat.new(f.img.get_region(r), 0, 0)
	var at := Teken.atlas(pl, 440)
	Teken.bewaar(at[0], uit + "/kies_groot.png")
	load("res://kern/bak.gd")._schrijf(uit + "/kies_groot.json", {"platen": at[1]})

static func _vel(maat: int) -> RefCounted:
	var f := new()
	f.s = maat
	f.img = Image.create_empty(maat, maat, false, Image.FORMAT_RGBA8)
	f.t = Penseel.new(maat, maat)
	return f

static func foto(nr: int, maat: int) -> Image:
	var f := _vel(maat)
	f.call("_%d" % nr)
	f.klaar()
	return f.img

# ------------------------------------------------------------------ gereedschap

func zet(midden: Vector2, schaal: float, hoek := 0.0) -> void:
	m = midden
	k = schaal
	a = hoek

func p(x: float, y: float) -> Array:
	var q := m + Vector2(x, y).rotated(a) * k
	return [q.x, q.y]

func ps(punten: Array) -> Array:
	var uit: Array = []
	for q in punten: uit.append(p(q[0], q[1]))
	return uit

func ov(x: float, y: float, rx: float, ry: float, rij, o := {}) -> void:
	var q := p(x, y)
	if a != 0.0: o = o.merged({"hoek": o.get("hoek", 0.0) + rad_to_deg(a)}, true)
	t.ov(q[0], q[1], rx * k, ry * k, rij, o)

func vh(punten: Array, rij, o := {}) -> void: t.vh(ps(punten), rij, o)
func st(punten: Array, dik: float, rij, o := {}) -> void: t.st(ps(punten), maxf(1.0, dik * k), rij, o)
func sl(punten: Array, dik: float, rij, o := {}) -> void: t.slinger(ps(punten), maxf(1.0, dik * k), rij, o)
func bk(x0: float, y0: float, x1: float, y1: float, rij, o := {}) -> void:
	var o2 := o.duplicate()
	if o.has("rond"): o2["rond"] = o["rond"] * k
	var q := p(x0, y0)
	var r := p(x1, y1)
	t.bk(q[0], q[1], r[0], r[1], rij, o2)

## Alles wat tot nu toe getekend is komt met een omlijning op de foto; daarna een leeg vel.
func klaar(omlijn := true) -> void:
	img.blend_rect(t.klaar(omlijn), Rect2i(0, 0, s, s), Vector2i.ZERO)
	t = Penseel.new(s, s)

func px(x: int, y: int, kl: Color) -> void:
	if x >= 0 and y >= 0 and x < s and y < s: img.set_pixel(x, y, kl)

## Banden van boven naar onder, met een geruit randje ertussen.
func banden(van: int, tot: int, rij: Array) -> void:
	for y in range(maxi(0, van), mini(s, tot)):
		for x in s:
			var q := (y - van) / float(maxi(1, tot - van)) * rij.size() + (0.16 if (x + y) % 2 else -0.16)
			img.set_pixel(x, y, rij[clampi(int(q), 0, rij.size() - 1)])

## Gras: vlekken in twee tinten met losse sprietjes. `golf` = de rand golft.
func gras(van: int, rij: Array, golf := 2.0, zaad := 3) -> void:
	for x in s:
		var top := van + roundi(sin(x * 0.11 + zaad) * golf)
		for y in range(maxi(0, top), s):
			var d := (y - top) / float(s - van) * 1.6 + (Ruis.wolk(x, y * 1.6, 7.0, zaad) - 0.5) * 1.6
			img.set_pixel(x, y, rij[0] if y == top else rij[clampi(1 + int(d + 0.4), 1, rij.size() - 2)])
	for i in s / 3:
		var x := int(Ruis.punt(i, 5, zaad) * s)
		var y := van + 4 + int(Ruis.punt(i, 6, zaad) * (s - van - 5))
		px(x, y, rij[0]); px(x, y + 1, rij[mini(3, rij.size() - 1)])

## Een pol gras vooraan: sprieten vanaf de onderkant (x, y) in pixels.
func pol(x: float, y: float, breed: float, hoog: float, rij: Array, zaad := 1) -> void:
	var n := maxi(3, roundi(breed / 2.0))
	for i in n:
		var u := i / float(n - 1) * 2.0 - 1.0
		var h := hoog * (1.0 - 0.45 * absf(u)) * (0.75 + 0.4 * Ruis.punt(i, 1, zaad))
		var top := Vector2(x + u * breed * 0.62, y - h)
		var bas := Vector2(x + u * breed * 0.4, y)
		for j in int(h) + 1:
			var q := bas.lerp(top, pow(j / maxf(1.0, h), 1.3))
			px(roundi(q.x), roundi(y - j), rij[1] if j > h * 0.6 else (rij[2] if i % 2 else rij[3]))

func sneeuw(n: int, zaad: int, kl := Color("#FFFFFF")) -> void:
	for i in n:
		var x := int(fposmod(i * 0.7549 + zaad * 0.31, 1.0) * s)             # netjes verdeeld, nooit een kluitje
		var y := int(fposmod(i * 0.5698 + zaad * 0.17, 1.0) * s)
		px(x, y, kl)
		if i % 3 == 0: px(x + 1, y, kl); px(x, y + 1, kl); px(x + 1, y + 1, kl)

# ------------------------------------------------------------------ de kop van je dier

## Wie jij bent: zijn vacht (als in kern/gasten_rollen.gd) en de kleur van zijn poten.
const JIJ := {"hond": ["hond_bruin", "l"], "poes": ["poes_rood", "l"], "konijn": ["konijn_bruin", "l"], "vos": ["vos_pool", "e"]}

## Van licht naar donker, voor een bol met het licht van rechtsboven.
static func _tinten(kl: Color) -> Array: return [kl.lightened(0.16), kl, kl.darkened(0.10), kl.darkened(0.2)]

func _jas(d: String) -> Dictionary:
	zet(Vector2(21.5, 26.0), 0.5)                                         # maten van het portret, vanaf het midden van zijn gezicht
	return Gasten.palet(d, JIJ[d][0])

## Ogen, neus en mond. `snuit` = [breed, hoog] van het lichte stuk eromheen.
func _gezicht(c: Dictionary, uit_: float, snuit: Array, neus: Color, wijd := 5.5) -> void:
	ov(0, 12.6, snuit[0], snuit[1], _tinten(c["l"]), {"lijn": false, "op": true, "toon": 1, "glad": true})
	_ogen(uit_, 0.6, 4.6, 5.4, OOG)
	var q := p(0, 0)
	var x := int(q[0])
	var y := roundi(q[1] + 3.0)
	var w := int(wijd * k)
	for i in range(-w, w + 1): t.stip([[x + i, y]], neus)
	for i in range(-w + 1, w): t.stip([[x + i, y + 1]], neus)
	for r in [[0, 3], [0, 4], [-1, 5], [1, 5], [-2, 5], [2, 5], [-3, 4], [3, 4]]: t.stip([[x + r[0], y + r[1]]], OOG.lightened(0.2))

func _punten(half_: float, hoog: float, kl: Color, hart: Color, top: Color) -> void:
	for z: float in [-1.0, 1.0]:
		var o := [[z * 27, -8], [z * 24, -17 - hoog], [z * 21, -17 - hoog], [z * (27 - 2 * half_), -14], [z * 14, 0]]
		vh(o, _tinten(kl), {"toon": 1})
		vh([[z * 23.5, -12], [z * 22.4, -9 - hoog], [z * (30 - 2 * half_), -14], [z * 14, -6]], [hart], {"lijn": false, "op": true, "glad": true})
		if top != kl: vh([[z * 28, -12 - hoog * 0.6], [z * 24, -19 - hoog], [z * 21, -19 - hoog], [z * 11, -12 - hoog * 0.6]], [top], {"lijn": false, "op": true, "glad": true})

func _kop_hond(d: String) -> void:
	var c := _jas(d)
	ov(0, 0, 27, 22.4, _tinten(c["b"]), {"bol": true, "toon": 1})
	_gezicht(c, 11.0, [14, 9.6], Color("#6E5349"), 5.5)
	for z: float in [-1.0, 1.0]: ov(z * 25.0, 1, 6.6, 15, _tinten(c["e"]), {"hoek": z * -9.0, "toon": 1, "bol": true})

func _kop_poes(d: String) -> void:
	var c := _jas(d)
	_punten(9.0, 17.0, c["b"], c["e"], c["b"])
	ov(0, 1, 27, 21, _tinten(c["b"]), {"bol": true, "toon": 1})
	for q: Array in [[0, -20, -11], [-9, -19, -14], [9, -19, -14]]: st([[q[0], q[1]], [q[0], q[2]]], 2.4, [c["d"]], {"lijn": false, "op": true, "glad": true})
	for z: float in [-1.0, 1.0]: for y: float in [5.0, 10.0]: st([[z * 27, y], [z * 21, y]], 2.0, [c["d"]], {"lijn": false, "op": true, "glad": true})
	_gezicht(c, 12.0, [12, 8.6], (c["e"] as Color).darkened(0.22), 3.0)

func _kop_konijn(d: String) -> void:
	var c := _jas(d)
	# het ene oor staat, het andere knikt om: zo past hij boven een kaartje
	ov(-13.6, -25, 7.2, 14, _tinten(c["b"]), {"hoek": -8, "toon": 1})
	ov(-13.2, -24, 3.4, 11.4, [c["e"]], {"hoek": -8, "lijn": false, "op": true, "glad": true})
	ov(13, -22, 7.0, 12, _tinten(c["b"]), {"hoek": 10, "toon": 1})
	ov(13, -20, 3.2, 9, [c["e"]], {"hoek": 10, "lijn": false, "op": true, "glad": true})
	ov(22, -28, 10.4, 6.2, _tinten(c["b"]), {"hoek": 24, "toon": 1})
	ov(0, 1, 25, 21.4, _tinten(c["b"]), {"bol": true, "toon": 1})
	_gezicht(c, 11.0, [12, 8.6], (c["e"] as Color).darkened(0.12), 3.0)

func _kop_vos(d: String) -> void:
	var c := _jas(d)
	_punten(9.0, 19.0, c["b"], c["l"], c["e"])
	vh([[-18, -6], [-32, 4], [-27, 9], [-29, 14], [-19, 19], [19, 19], [29, 14], [27, 9], [32, 4], [18, -6]], _tinten(c["l"]), {"toon": 1})
	ov(0, 0, 26, 20.4, _tinten(c["b"]), {"bol": true, "toon": 1, "lijn": false})
	_gezicht(c, 12.0, [14, 9.0], Color("#6E5349"), 4.0)

func _poot(d: String) -> void:
	var c := _jas(d)
	ov(0, 1, 8.4, 6.4, _tinten(c[JIJ[d][1]]), {"toon": 1})

# ------------------------------------------------------------------ 1: De wind is weg

## Een vlieger ligt in het gras en wacht. Op de grote maten staat de molen stil op de heuvel.
func _1() -> void:
	var g := s >= 56
	var kim := roundi(s * (0.50 if g else 0.36))
	banden(0, kim + 4, [Color("#BFE3F0"), Color("#D3ECF0"), Color("#E9F3E6"), Color("#FBF1D8")])
	if s >= 40:
		zet(Vector2(s * 0.24, s * 0.13), s / 72.0)
		for q in [[-6, 1, 5, 3], [0, -1, 6, 4.4], [7, 1, 5, 3]]: ov(q[0], q[1], q[2], q[3], [Color("#FFFFFF"), Color("#FFFDF6"), Color("#F1F1F0")], {"lijn": false, "toon": 1})
		klaar(false)
	gras(kim - roundi(s * 0.07), [Color("#C3E3B4"), Color("#A9D3A4"), Color("#9AC99C"), Color("#9AC99C")], s * 0.035, 1)
	if g: _molen(Vector2(s * 0.765, kim + 3), s / 72.0)
	gras(kim, Palet.GRAS, s * 0.02, 4)
	var f: float = {72: 1.5, 56: 1.18, 48: 1.10, 40: 0.93, 32: 0.76}[s]
	var h := -0.40
	var mid := Vector2(s * (0.41 if g else 0.50), s * {72: 0.52, 56: 0.52, 48: 0.47, 40: 0.48, 32: 0.50}[s])
	# de staart ligt slap in het gras
	zet(mid, f)
	var pt := Vector2(0, 17).rotated(h)
	for d: Array in [[2.6, RAND], [1.0, Color("#FFFDF6")]]: sl([[pt.x - 1, pt.y - 2], [pt.x + 1.6, pt.y + 2.4], [pt.x - 5, pt.y + 4.4], [pt.x - 12, pt.y + 1.6], [pt.x - 19.4, pt.y + 2.6]], d[0], [d[1]], {"lijn": false})
	klaar(false)
	for i in 2:
		var q: Array = [[-7.0, 4.0], [-16.4, 1.8]][i]
		for z: float in [-1.0, 1.0]: vh([[pt.x + q[0], pt.y + q[1]], [pt.x + q[0] + z * 4.2, pt.y + q[1] - 3.0], [pt.x + q[0] + z * 4.2, pt.y + q[1] + 3.0]], [Palet.ROZE, Palet.LILA][i], {"toon": 2, "lijn": false})
	klaar()
	zet(mid, f, h)
	var H := [[0, -16], [12.6, -4], [0, 17], [-12.6, -4]]
	var ruit := func(erbij: float) -> Array:                                # de ruit, zoveel pixels groter of kleiner
		var n := 1.0 + erbij / (8.7 * f)
		return [[0, -4 - 12 * n], [12.6 * n, -4], [0, -4 + 21 * n], [-12.6 * n, -4]]
	vh(ruit.call(1.0), [RAND], {"glad": true})
	vh(H, [Color("#FFFDF6")], {"glad": true, "lijn": false})
	var r: Array = ruit.call(-1.2)
	for i in 4:
		var kl: Color = [Palet.ROOD[1], Palet.GEEL[1], Palet.BLAUW[2], Palet.MINT[2]][i]
		vh([[0, -4], r[(i + 3) % 4], r[i]], [kl], {"glad": true, "lijn": false})
	for q in [[r[0], r[2]], [r[3], r[1]]]: st(q, 0.7, [Color("#FFFDF6")], {"lijn": false, "op": true})
	klaar(false)
	# hij kijkt omhoog of er al iets komt
	for z: float in [-1.0, 1.0]:
		var q := p(z * 3.9, 0.9)
		var b := maxi(2, roundi(2.7 * f))
		var hh := maxi(3, roundi(3.7 * f))
		_oog(roundi(q[0] - b / 2.0), roundi(q[1] - hh / 2.0), b, hh, INKT)
		ov(z * 6.3, 3.6, 1.4, 0.9, [Color("#F08FA6")], {"lijn": false, "op": false})
	sl([[-1.9, 6.0], [0, 5.2], [1.9, 6.0]], 0.95, [INKT], {"lijn": false})
	klaar(false)
	var hoog := [Color("#A9D98C"), Color("#97C680"), Color("#7DB573"), Color("#679C6C")]
	var o := p(0, 15.0)
	pol(o[0], o[1] + 3.6 * f, 12 * f, 7.6 * f, hoog, 7)
	for q in [[0.08, 1.0, 0.18, 0.15, 1], [0.34, 1.02, 0.2, 0.11, 2], [0.94, 1.0, 0.2, 0.22, 3], [0.68, 1.02, 0.24, 0.15, 4]]: pol(s * q[0], s * q[1], s * q[2], s * q[3], hoog, q[4])
	if s >= 48: for q in [[0.08, 0.76, 0], [0.90, 0.68, 1], [0.76, 0.84, 0]]: _bloem(int(s * q[0]), int(s * q[1]), [Color("#FFFDF6"), Color("#EF937F")][q[2]])

func _bloem(x: int, y: int, kl: Color) -> void:
	for q in [[0, -1], [1, 0], [0, 1], [-1, 0]]: px(x + q[0], y + q[1], kl)
	px(x, y, Color("#FBD673"))

## Een oog van hele pixels, met een glimlichtje rechtsboven als er plaats voor is. (x0, y0) = linksboven.
func _oog(x0: int, y0: int, b: int, h: int, kl: Color, glans := true) -> void:
	for y in h: for x in b:
		if b >= 4 and (x == 0 or x == b - 1) and (y == 0 or y == h - 1): continue
		if b >= 6 and mini(x, b - 1 - x) + mini(y, h - 1 - y) < 2: continue
		t.stip([[x0 + x, y0 + y]], kl)
	if not glans or b < 3 or h < 4: return
	var g := 2 if b >= 6 else 1
	for y in g + int(b >= 5): for x in g: t.stip([[x0 + b - 1 - g - int(b >= 6) + x + int(b == 3), y0 + int(b > 3) + y]], Color("#FFFFFF"))

## Twee gelijke ogen, precies even ver van het midden: `uit` uit elkaar, `rx` en `ry` groot (maten van het onderwerp).
func _ogen(uit_: float, hoog: float, rx: float, ry: float, kl: Color, glans := true, blik := 0.0) -> void:
	var b := maxi(2, roundi(rx * 2.0 * k))
	var h := maxi(2, roundi(ry * 2.0 * k))
	var q := p(0, hoog)
	var wijd := roundi(uit_ * 2.0 * k)                                        # van midden tot midden
	var x0 := roundi(q[0] + blik * k - (wijd + b) / 2.0)
	for i in 2: _oog(x0 + i * wijd, roundi(q[1] - h / 2.0), b, h, kl, glans)

func _molen(voet: Vector2, f: float) -> void:
	zet(voet, f)
	vh([[-6.4, 0], [-4.4, -17], [4.4, -17], [6.4, 0]], Palet.PLEISTER, {"toon": 2})
	vh([[-6.4, 0], [-5.9, -5], [5.9, -5], [6.4, 0]], Palet.BAKSTEEN, {"toon": 2, "lijn": false})
	bk(-1.6, -6, 1.6, 0, Palet.MINT, {"toon": 4})
	ov(0, -17.4, 5.0, 4.4, Palet.DAKPAN, {"toon": 2, "bol": true})
	klaar()
	zet(voet + Vector2(-0.5, -17) * f, f, 0.42)
	for i in 4:                                                               # de wieken staan stil
		a = 0.42 + i * PI / 2.0
		st([[0, 0], [0, -17]], 1.0, [Color("#7A5B45")], {"lijn": false})
		vh([[0.6, -5], [4.6, -5], [4.6, -16.6], [0.6, -16.6]], [Color("#FFFDF6"), Color("#F5EFE4"), Color("#E4DCD4")], {"toon": 1, "lijn": false})
	ov(0, 0, 1.6, 1.6, [Color("#EDB952")], {"lijn": false})
	klaar()

# ------------------------------------------------------------------ 2: Wat zei je?

## De hond van de post houdt een hoorn aan zijn oor en luistert.
func _2() -> void:
	banden(0, s, [Color("#FBE3B8"), Color("#F9D5A0"), Color("#F5C48E"), Color("#EFB183")])
	var g := s >= 56
	if s >= 40:                                                               # blaadjes: het is herfst
		zet(Vector2.ZERO, s / 72.0)
		for q in [[8, 9, 20, 0], [30, 5, -30, 1], [6, 34, 60, 1], [66, 58, 30, 0], [5, 58, -20, 0]]:
			ov(q[0], q[1], 3.6, 1.9, [Palet.HERFST[2], Palet.HERFST[3], Palet.HERFST[4]] if q[3] else [Palet.ROOD[1], Palet.ROOD[2], Palet.ROOD[3]], {"hoek": q[2], "lijn": false, "toon": 1})
		klaar(false)
	var f: float = {72: 1.0, 56: 0.79, 48: 0.72, 40: 0.60, 32: 0.49}[s]
	zet(Vector2(s * {72: 0.385, 56: 0.385, 48: 0.38, 40: 0.385, 32: 0.39}[s], s * {72: 0.55, 56: 0.56, 48: 0.558, 40: 0.59, 32: 0.61}[s]), f)
	# lijf: blauw jasje met gele kraag
	vh([[-20, 40], [-17, 24], [-8, 18], [8, 18], [17, 24], [20, 40]], PET, {"toon": 2})
	vh([[-13, 19.6], [0, 27], [13, 19.6], [10, 16], [-10, 16]], Palet.GEEL, {"toon": 3})
	klaar()
	# het linkeroor hangt
	ov(-21, 1, 5.6, 13.6, OOR, {"hoek": 8, "bol": true, "toon": 2})
	klaar()
	# het rechteroor staat omhoog, naar de hoorn
	ov(20.6, -8.4, 5.4, 11.4, OOR, {"hoek": 52, "bol": true, "toon": 2})
	ov(0, 3, 20.6, 17.4, VACHT, {"bol": true, "toon": 1})
	ov(9.8, -1.6, 8.6, 9.4, OOR, {"toon": 1, "op": true, "glad": true})
	ov(0, 11.4, 11.4, 8.2, SNUIT, {"toon": 1, "lijn": false})
	klaar()
	# pet
	vh([[-19, -8.4], [-22.4, -19], [-15, -24.6], [0, -26.4], [15, -24.6], [22.4, -19], [19, -8.4], [8, -6.2], [-8, -6.2]], PET, {"toon": 1})
	vh([[-19, -8.4], [-20, -12.6], [-8, -10.6], [8, -10.6], [20, -12.6], [19, -8.4], [8, -6.2], [-8, -6.2]], [PET[3], PET[3], PET[4]], {"toon": 1, "lijn": false})
	klaar()
	var b := p(0, -17)                                                       # een briefje op de pet
	var bw := maxi(3, roundi(5.2 * f))
	var bx := roundi(b[0])
	var by := roundi(b[1])
	for y in range(-roundi(bw * 0.6), roundi(bw * 0.6) + 1): for x in range(-bw, bw + 1): px(bx + x, by + y, Color("#FFFDF6"))
	for x in range(-bw + 1, bw): px(bx + x, by - roundi(bw * 0.6) + 1 + (bw - 1 - absi(x)) * roundi(bw * 0.8) / maxi(1, bw), Color("#DE6F62"))
	# gezicht: grote ogen, een klein rond mondje
	for z: float in [-1.0, 1.0]:
		ov(z * 14.4, 8.0, 3.0, 1.9, [Color("#F4A3AB")], {"lijn": false})
	_ogen(8.6, 0.6, 3.1, 3.8, OOG)
	ov(0, 7.4, 3.8, 2.6, [Color("#8A6A5C"), Color("#6E5349")], {"lijn": false, "toon": 1})
	ov(0, 14.2, 2.2, 2.4, [Color("#8C4650")], {"lijn": false})
	klaar(false)
	# de hoorn: smal bij het oor, wijd naar boven
	var tuit := Vector2(15.5, 3.4)
	var bek := Vector2(34.0, -17.6)
	if s <= 48: bek = Vector2(33.0, -16.0)
	var r := (bek - tuit).angle()
	var dw := Vector2.from_angle(r + PI / 2.0)
	var links: Array = []
	var rechts: Array = []
	for i in 9:
		var u := i / 8.0
		var c := tuit.lerp(bek, u)
		var w := 1.9 + 10.6 * pow(u, 2.4)
		links.append([c.x + dw.x * w, c.y + dw.y * w])
		rechts.push_front([c.x - dw.x * w, c.y - dw.y * w])
	vh(links + rechts, KOPER, {"toon": 2})
	var li := tuit.lerp(bek, 0.35)
	st([[li.x - 0.8, li.y - 1.0], [tuit.lerp(bek, 0.86).x - 4.6, tuit.lerp(bek, 0.86).y - 3.0]], 1.2, [KOPER[0]], {"lijn": false, "op": true})
	ov(bek.x, bek.y, 6.4, 13.0, KOPER, {"hoek": rad_to_deg(r), "toon": 1})
	ov(bek.x + 0.6, bek.y - 0.4, 4.2, 10.4, [KOPER[4]], {"hoek": rad_to_deg(r), "lijn": false, "glad": true})
	ov(bek.x + 0.2, bek.y + 0.6, 2.2, 6.4, [KOPER[5]], {"hoek": rad_to_deg(r), "lijn": false, "glad": true})
	klaar()
	# zijn poot houdt hem vast
	sl([[17, 34], [24, 24], [23.4, 12]], 7.6, PET, {"toon": 2})
	ov(23.2, 7.4, 5.4, 5.0, SNUIT, {"toon": 1})
	klaar()

# ------------------------------------------------------------------ 3: Het sneeuwt binnen

## De oven van de bakker is een iglo geworden, met een bed in zijn mond. Het sneeuwt in de kamer.
func _3() -> void:
	var g := s >= 48
	var vloer := roundi(s * 0.74)
	# een warme kamer van planken, met een raam waar het herfst is
	for y in s:
		for x in s:
			var pl := maxi(6, s / 7)
			var kl := Color("#A8748A").lerp(Color("#8E6590"), clampf(1.0 - y / float(vloer), 0.0, 1.0))
			if (x + 3) % pl == 0: kl = kl.darkened(0.14)
			elif Ruis.punt((x + 3) / pl, 1, 3) > 0.55: kl = kl.lightened(0.05)
			img.set_pixel(x, y, kl)
	if g:
		zet(Vector2(s * 0.145, s * 0.24), s / 72.0)
		bk(-7.4, -9, 5.4, 8, [Color("#FBE0A8")], {"glad": true})
		ov(0.6, 1, 6.0, 5.6, [Palet.HERFST[1], Palet.HERFST[2], Palet.HERFST[3]], {"op": true, "toon": 1})
		ov(-6, 5, 5.0, 5.0, [Palet.ROOD[1], Palet.ROOD[2], Palet.ROOD[3]], {"op": true, "toon": 1})
		for q in [[-9.4, -11, 7.4, -8.6], [-9.4, 7.6, 7.4, 10], [-9.4, -11, -7.2, 10], [5.2, -11, 7.4, 10], [-1.8, -9, -0.4, 8], [-7.4, -1.7, 5.4, -0.3]]: bk(q[0], q[1], q[2], q[3], [Palet.HOUT[2]], {"glad": true, "lijn": false})
		klaar()
	gras(vloer, [Color("#FFFFFF"), Color("#F4F8FC"), Color("#E5EEF7"), Color("#D6E2F0"), Color("#D0DFEE")], s * 0.02, 5)
	var f: float = {72: 1.0, 56: 0.78, 48: 0.70, 40: 0.585, 32: 0.475}[s]
	zet(Vector2(s * (0.53 if g else 0.5), s * {72: 0.50, 56: 0.51, 48: 0.54, 40: 0.56, 32: 0.57}[s]), f)
	sneeuw(roundi(s * s / 90.0), 11)                                          # achter hem langs, dan blijft zijn gezicht schoon
	# de koepel
	var S: Array = [Color("#FFFFFF"), Color("#F6FAFE"), Color("#E3EDF8"), Color("#C9DAEE"), Color("#ADC4E0")]
	var omtrek: Array = []
	for i in 25:
		var h := PI + PI * i / 24.0
		omtrek.append([signf(cos(h)) * pow(absf(cos(h)), 0.82) * 31.0, 14.0 - pow(absf(sin(h)), 0.88) * 42.0])
	vh([[-31, 26]] + omtrek + [[31, 26]], S, {"bol": true, "toon": 1})
	# voegen tussen de blokken
	var voeg: Array = [Color("#A9C0DE")]
	for y: float in [16.0, 3.0, -10.0]:
		var w := 31.0 * pow(maxf(0.0, 1.0 - pow(maxf(0.0, 14.0 - y) / 42.0, 2.2)), 0.5)
		sl([[-w + 0.8, y - 2.0], [-w * 0.5, y + 0.6], [0, y + 1.4], [w * 0.5, y + 0.6], [w - 0.8, y - 2.0]], 0.9, voeg, {"lijn": false, "op": true})
	for q in [[-25, 6, 15], [25, 6, 15], [-21, -7, 2.4], [21.4, -7, 2.4], [-8, -25, -10.4], [8, -25, -10.4], [-27, 18, 26], [27, 18, 26]]: st([[q[0], q[1]], [q[0], q[2]]], 0.9, voeg, {"lijn": false, "op": true})
	klaar()
	# het gezicht: warme steen in een boog
	var boog := func(r: float, top: float) -> Array:
		var uit: Array = [[-r, 27]]
		for i in 15:
			var h := PI + PI * i / 14.0
			uit.append([cos(h) * r, 2.0 + sin(h) * top])
		return uit + [[r, 27]]
	vh(boog.call(20.4, 20.4), [S[0], S[0], S[2]], {"toon": 1})
	vh(boog.call(17.6, 17.6), Palet.BAKSTEEN, {"toon": 1})
	if s >= 56: for q in [[-13, -8, -8], [6, 13, -8], [-3, 3, -13], [-16, -13, 13], [13, 16, 13]]: st([[q[0], q[2]], [q[1], q[2]]], 0.8, [Palet.BAKSTEEN[2]], {"lijn": false, "op": true})
	for z: float in [-1.0, 1.0]: ov(z * 13.6, 6.0, 2.9, 2.0, [Color("#F08FA6")], {"lijn": false})
	klaar()
	vh([[-10.4, 27], [-10.4, 14], [-7, 9.4], [0, 8.0], [7, 9.4], [10.4, 14], [10.4, 27]], [Color("#6B4048"), Color("#5B343E")], {"toon": 1})
	for z: float in [-1.0, 1.0]: ov(z * 7.4, -3.6, 5.9, 6.6, [Color("#FFFFFF"), Color("#FFFFFF"), Color("#E3EDF8")], {"toon": 1})
	klaar(false)
	_ogen(6.6, -2.8, 2.9, 3.7, Color("#4B3A44"))
	klaar(false)
	bk(-3.6, 3.0, 3.6, 8.4, [Color("#FBE9CC"), Color("#F0D8B4"), Color("#D9B892")], {"rond": 1.2, "toon": 1})
	klaar()
	# het bed: zijn tong
	vh([[-8.6, 17.6], [8.6, 17.6], [12.6, 33], [-12.6, 33]], Palet.BLAUW, {"toon": 2})
	for z: float in [-7.8, -2.6, 2.6, 7.8]: vh([[z * 0.68 - 0.9, 20], [z * 0.68 + 0.9, 20], [z + 1.3, 33], [z - 1.3, 33]], [Color("#FFFDF6")], {"lijn": false, "op": true, "glad": true})
	bk(-7.6, 14.4, 7.6, 20.0, [Color("#FFFFFF"), Color("#FFFFFF"), Color("#DDE5F0")], {"rond": 2.4, "toon": 1})
	klaar()
	# een pegel aan zijn neus
	if s >= 40:
		vh([[-1.7, 8.4], [1.9, 8.4], [0.3, 15.4]], [Color("#E4FAFF"), Color("#A9E2F4"), Color("#6CC0E0")], {"toon": 1})
		klaar()

# ------------------------------------------------------------------ 4: De zon komt later

## De zon zit op zijn bankje, koffer naast zich, in de nacht (als in onderdelen/kijkrond.gd van aflevering 4).
func _4() -> void:
	var f: float = {72: 0.86, 56: 0.67, 48: 0.60, 40: 0.50, 32: 0.415}[s]
	var c := Vector2(s * 0.48, s * (0.44 if s > 40 else 0.47))
	var lucht := [Color("#FFF3C4"), Color("#FFDFA0"), Color("#F8BC94"), Color("#D595AE"), Color("#9A7DB4"), Color("#665FA0"), Color("#454C88"), Color("#343F76")]
	for y in s:
		for x in s:
			var q := (Vector2(x + 0.5, y + 0.5) - c).length() / f / 8.4 + (0.22 if (x + y) % 2 else 0.0) - 1.5
			img.set_pixel(x, y, lucht[clampi(int(q), 0, 7)])
	for q in [[0.07, 0.08, 1], [0.26, 0.04, 0], [0.05, 0.30, 0], [0.93, 0.09, 1], [0.76, 0.04, 0], [0.96, 0.32, 0], [0.04, 0.55, 0]]:
		var x := int(s * q[0])
		var y := int(s * q[1])
		if q[2]: for w in [[1, 0], [-1, 0], [0, 1], [0, -1]]: px(x + w[0], y + w[1], Color("#F6D68C"))
		px(x, y, Color("#FFF6D8"))
	zet(Vector2.ZERO, 1.0)
	for i in 4: ov(s * [0.1, 0.38, 0.68, 0.96][i], s * [0.99, 1.02, 1.01, 0.99][i], s * 0.22, s * 0.10, [Color("#8E84C0"), Color("#7C74B4"), Color("#6A66A6")], {"toon": 1, "lijn": false})
	klaar(false)
	zet(c, f)
	var br: Array = Palet.HOUT
	for x: float in [-26.0, 23.0]: bk(x, 25, x + 4.6, 41, br, {"toon": 4})
	var rug: Array = []
	for i in 17: rug.append([cos(PI + PI * i / 16.0) * 32.0, 24 + sin(PI + PI * i / 16.0) * 21.0])
	vh(rug, br, {"toon": 2})
	bk(-34, 22, 34, 28.4, br, {"toon": 2, "rond": 1})
	klaar()
	# koffer
	var l := [Color("#D6A27C"), Color("#BC8260"), Color("#9E6A4E"), Color("#805342"), Color("#664238")]
	zet(Vector2(s * {72: 0.86, 56: 0.86, 48: 0.86, 40: 0.86, 32: 0.86}[s], s * 0.865), f * 0.86)
	t.ring(m.x, m.y - 7.4 * k, 4.0 * k, 3.4 * k, maxf(1.0, 1.6 * k), l, {"toon": 3})
	bk(-9.4, -6.4, 9.4, 7, l, {"toon": 1, "rond": 2.0})
	if s >= 40: for z: float in [-5.4, 5.4]: bk(z - 1, -6, z + 1, 6.6, [l[3]], {"lijn": false, "op": true, "glad": true})
	bk(-1.6, -2.4, 1.6, 0.8, KOPER, {"toon": 1, "lijn": false})
	klaar()
	zet(c, f)
	for i in 12:                                                             # stralen: korte ronde puntjes
		var u := Vector2.from_angle(TAU * i / 12.0 + 0.13)
		st([[u.x * 20, u.y * 20], [u.x * 26, u.y * 26]], 5.0, GEEL, {"toon": 3})
	for z: float in [-1.0, 1.0]:
		st([[z * 8, 18], [z * 9, 34]], 5.2, GEEL, {"toon": 3})
		ov(z * 10.4, 35.6, 5.0, 3.6, GEEL, {"toon": 4})
	ov(0, 0, 21.4, 21.4, GEEL, {"toon": 2, "bol": true})
	for z: float in [-1.0, 1.0]:                                              # handen op zijn knieen
		sl([[z * 19.4, 7], [z * 19, 16], [z * 11.6, 21.4]], 4.6, GEEL, {"toon": 3})
		ov(z * 10.0, 22, 4.0, 3.5, GEEL, {"toon": 2})
	klaar()
	var inkt := Color("#7E4A30")
	for z: float in [-1.0, 1.0]:
		ov(z * 13.0, 5.4, 3.6, 2.3, [Color("#FBA98C")], {"lijn": false})
	_ogen(7.8, -1.6, 2.3, 3.3, inkt)
	sl([[-5, 6.0], [-2.6, 8.4], [2.6, 8.4], [5, 6.0]], 1.7, [inkt], {"lijn": false})
	klaar(false)

# ------------------------------------------------------------------ 5: Het regent post

## Een kikker vangt een brief; het regent er nog meer.
func _5() -> void:
	var kim := roundi(s * 0.76)
	banden(0, kim + 3, [Color("#A9D8EE"), Color("#BFE3F0"), Color("#D6EEF2")])
	gras(kim, Palet.GRAS, s * 0.02, 6)
	var u := s / 72.0
	for q in [[0.15, 0.19, -18], [0.50, 0.10, 14], [0.86, 0.22, -10], [0.09, 0.56, 20], [0.92, 0.60, 16]]:
		_brief(Vector2(s * q[0], s * q[1]), maxf(0.62, u) * (1.0 if s > 40 else 0.92), deg_to_rad(q[2]))
	var G := [Color("#B9E68C"), Color("#93D271"), Color("#74BD5E"), Color("#58A152"), Color("#437F48")]
	var f: float = {72: 1.0, 56: 0.79, 48: 0.70, 40: 0.60, 32: 0.49}[s]
	zet(Vector2(s * 0.5, s * 0.60), f)
	for z: float in [-1.0, 1.0]:
		ov(z * 17, 17, 9.4, 7.4, G, {"toon": 2})
		ov(z * 17, 24, 8.6, 3.0, G, {"toon": 2})
	ov(0, 13, 15.6, 13.4, G, {"toon": 1})
	ov(0, 14, 10.6, 10.4, [Color("#FBF6D8"), Color("#F4EDC4"), Color("#E3DBAC")], {"toon": 1, "lijn": false})
	for z: float in [-1.0, 1.0]: ov(z * 11.4, -15.4, 7.4, 7.6, G, {"toon": 1})
	ov(0, -4.4, 21.4, 14.4, G, {"toon": 1, "bol": true})
	klaar()
	for z: float in [-1.0, 1.0]:
		ov(z * 11.4, -15.6, 5.2, 5.6, [Color("#FFFFFF"), Color("#FFFFFF"), Color("#E6EEDC")], {"toon": 1, "lijn": false})
		ov(z * 15.4, -1.6, 3.4, 2.1, [Color("#F4A3AB")], {"lijn": false})
	_ogen(11.2, -15.6, 2.7, 3.5, OOG)
	sl([[-9.6, -1.8], [-5, 2.2], [0, 3.2], [5, 2.2], [9.6, -1.8]], 1.5, [Color("#3B6A42")], {"lijn": false})
	klaar(false)
	_brief(m + Vector2(0, 14.6) * f, f * 1.12, 0.0)
	zet(Vector2(s * 0.5, s * 0.60), f)
	for z: float in [-1.0, 1.0]: ov(z * 11.4, 14.4, 4.0, 3.6, G, {"toon": 1})
	klaar()

func _brief(q: Vector2, f: float, h: float) -> void:
	zet(q, f, h)
	vh([[-10, -6.6], [10, -6.6], [10, 6.6], [-10, 6.6]], [Color("#FFFFFF"), Color("#FFFDF6"), Color("#E6DED8")], {"toon": 1})
	sl([[-9.4, -6.0], [0, 1.6], [9.4, -6.0]], 1.0, [Color("#C3B8C0")], {"lijn": false, "op": true})
	klaar()
	ov(0, 1.2, 2.6, 2.3, [Color("#DE6F62")], {"lijn": false})
	klaar(false)

# ------------------------------------------------------------------ 6: De woorden zijn weg

## Een bord op het strand kijkt naar de letters die van hem af gevallen zijn.
func _6() -> void:
	var kim := roundi(s * 0.42)
	banden(0, kim, [Color("#BFE3F0"), Color("#D6EEF0"), Color("#FBF1D8")])
	for y in range(kim, roundi(s * 0.66)):
		for x in s: img.set_pixel(x, y, Palet.ZEE[2] if (x + y * 5) % 13 > 2 else Palet.ZEE[1])
	gras(roundi(s * 0.60), Palet.ZAND, s * 0.02, 2)
	var f: float = {72: 1.0, 56: 0.78, 48: 0.70, 40: 0.59, 32: 0.48}[s]
	zet(Vector2(s * 0.5, s * 0.40), f)
	for z: float in [-1.0, 1.0]: bk(z * 21 - 3, -20, z * 21 + 3, 30, Palet.HOUT, {"toon": 4})
	bk(-29, -19, 29, 13, Palet.HOUT, {"toon": 3, "rond": 2})
	klaar()
	bk(-25.6, -15.6, 25.6, 9.6, [Color("#FFFDF6"), Color("#FFF6E6"), Color("#F3E4CC")], {"toon": 1, "rond": 1})
	klaar()
	for z: float in [-1.0, 1.0]:
		ov(z * 16.4, 1.0, 3.4, 2.1, [Color("#F4A3AB")], {"lijn": false})
	_ogen(9.4, -5.0, 2.7, 3.8, OOG)
	ov(0, 2.6, 2.4, 2.4, [Color("#A8564A")], {"lijn": false})
	klaar(false)
	# de letters liggen in het zand
	var L := {"a": [".###.", "....#", ".####", "#...#", ".####"], "e": [".###.", "#...#", "#####", "#....", ".###."], "o": [".###.", "#...#", "#...#", "#...#", ".###."], "k": ["#..#.", "#.#..", "##...", "#.#..", "#..#."]}
	var i := 0
	for q in [["o", 0.09, 0.84], ["k", 0.37, 0.80], ["a", 0.60, 0.89], ["e", 0.91, 0.82]]:
		var d := 2 if s >= 56 else 1
		var kl: Color = [Color("#CB5A52"), Color("#44658F"), Color("#417A6E"), Color("#9A5E3A")][i]
		var x0 := roundi(s * q[1] - 2.5 * d)
		var y0 := roundi(s * q[2] - 2.5 * d)
		for y in 5: for x in 5: if L[q[0]][y][x] == "#":
			for yy in d: for xx in d: t.stip([[x0 + x * d + xx, y0 + y * d + yy]], kl)
		i += 1
	klaar(false)

# ------------------------------------------------------------------ de tekens

const WOLK := ["............########............", "..........############..........", ".........##############.........", "....####.###############........", "...#####################........", "..########################......", ".###########################....",
	".############################...", "##############################..", "###############################.", "################################", "################################", "################################", "################################", ".##############################.", "...##########################..."]
const PIJL := [[15, 3, 4, 5], [12, 8, 10, 1], [13, 9, 8, 1], [14, 10, 6, 1], [15, 11, 4, 1], [16, 12, 2, 1]]
const STREEP := [[11, 8, 10, 2]]
const WOLK_K := [".........######.........", ".......##########.......", "..####.###########......", ".##################.....", "#####################...", "#######################.", "########################", "########################", "########################", "########################", "#######################.", "..###################..."]
const PIJL_K := [[11, 2, 2, 4], [8, 6, 8, 1], [9, 7, 6, 1], [10, 8, 4, 1], [11, 9, 2, 1]]
const STREEP_K := [[8, 6, 8, 2]]

static func wolk(vorm: Array, stukken: Array, vul: Color, kl: Color) -> Image:
	var b: int = vorm[0].length()
	var h := vorm.size()
	var uit := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var vol := func(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < b and y < h and vorm[y][x] == "#"
	for y in h:
		for x in b:
			if not vol.call(x, y): continue
			var rand: bool = not (vol.call(x - 1, y) and vol.call(x + 1, y) and vol.call(x, y - 1) and vol.call(x, y + 1))
			uit.set_pixel(x, y, RAND if rand else (vul if vol.call(x, y + 2) and y < h - 2 else vul.darkened(0.08)))
	for q in stukken: for y in q[3]: for x in q[2]: uit.set_pixel(q[0] + x, q[1] + y, kl)
	return uit
