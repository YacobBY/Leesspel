# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/figuren2.gd"
## Los beeld van aflevering 6. Voor een plek: `const Fig := preload("res://kern/figuren6.gd")` en in tabel() `.merged(Fig.tabel6())`; elk model neemt {"beeld": k}.
##   stoetgast   {"wie": tinus giraf kuiken rem egel opa chef boswachter, "beeld": 0 | 1} een gast van vier uur die loopt, met een gebreide pet op
##               ("ballon": Color = met een ballon aan een touwtje, bij dal.baan=ballon). Voetpunt tussen de voeten. Kost een paar seconden per gast
##   glimworm    0 uit, 1 en 2 aan (hij gloeit op en neer); {"r": 3} de andere kant op
##   petje       alleen de gebreide pet, {"kleur": rij, "bies": Color}
const Teken6 := preload("res://kern/teken.gd")
const Pen := preload("res://tas/penseel.gd")
const GASTEN := {
	"tinus": [Palet.MINT, 7, -45], "giraf": [Palet.LILA, 14, -78], "kuiken": [Palet.BLAUW, 5, -15], "rem": [Palet.ZEE, 4, -39],
	"egel": [Palet.ROZE, 4, -27], "opa": [Palet.LILA, 9, -43], "chef": [Palet.MINT, 13, -33], "boswachter": [Palet.HERFST, 14, -33]}

static func tabel6() -> Dictionary: return tabel().merged({"stoetgast": stoetgast, "glimworm": glimworm_p, "petje": petje})

static func _maak6(n: String, h: String, r := 0, maat := 1.0) -> Art.Plaat:
	var ik = load("res://kern/figuren6.gd").new()
	ik.naam = n
	ik.groot = maat
	return ik.plaat(h, r)

static func glimworm_p(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var r := int(p.get("r", 0))
	var q := _maak6("glimworm", ["uit", "half", "aan"][k], r, float(p.get("maat", 1.0)))
	if k == 0: return q
	var g := Image.create_empty(24, 20, false, Image.FORMAT_RGBA8)          # de gloed om zijn staartje
	for y in 20:
		for x in 24:
			var a := Vector2((x - 11.5) / (9.0 + k * 1.5), (y - 9.5) / (7.0 + k * 1.4)).length()
			if a <= 1.0: g.set_pixel(x, y, Color(1.0, 1.0, 0.72, 0.42 if a < 0.6 else 0.20))
	return _samen([[g, -18 if r in [0, 1] else -6, -17], [q.img, q.dx, q.dy]])

## Een gebreide pet met een boordje en een bolletje; voetpunt = het midden van het boord.
static func petje(p := {}) -> Art.Plaat:
	var r: Array = p.get("kleur", Palet.BLAUW)
	var t := Pen.new(22, 18)
	t.ov(11, 4.2, 2.8, 2.6, p.get("bol", Palet.GEEL), {"bol": true, "toon": 2})
	t.vh([[3.6, 12.6], [4.4, 8.2], [8.0, 5.4], [14.0, 5.4], [17.8, 8.2], [18.6, 12.6]], r, {"toon": 2})
	t.st([[4.6, 9.4], [17.6, 9.4]], 1.6, [p.get("bies", Palet.GEEL[1])], {"op": true, "lijn": false, "glad": true})
	for i in 5: t.st([[5.4 + i * 2.9, 7.2], [5.4 + i * 2.9, 8.2]], 0.9, [r[3]], {"op": true, "lijn": false})
	t.bk(2.6, 11.2, 19.4, 14.6, r, {"rond": 1.4, "toon": 1})
	for i in 6: t.st([[4.4 + i * 2.8, 12], [4.4 + i * 2.8, 14]], 0.9, [r[3]], {"op": true, "lijn": false})
	return Art.Plaat.new(t.klaar(), -11, -13)

static func stoetgast(p := {}) -> Art.Plaat:
	var wie := str(p.get("wie", "tinus"))
	var k := int(p.get("beeld", 0))
	var h: String = ["loopA", "loopB"][k]
	var q: Art.Plaat
	match wie:
		"tinus", "rem": q = load("res://kern/dier.gd").laad({"tinus": "wasbeer", "rem": "das"}[wie]).plaat(h, 0)
		"giraf": q = _maak6("giraf", h)
		"kuiken": q = _bruin(_maak("kuikentje", "kijk", 0), k)
		_:
			var g: Array = {"egel": ["egel", ""], "opa": ["gans", "opa"], "chef": ["hond", "stationschef"], "boswachter": ["vos", "boswachter"]}[wie]
			var rol := []
			for r in Rollen.alles(): if r[1] == g[0] and r[2] == g[1]: rol = r
			q = Gasten.plaat(g[0], h, 0, g[1], rol[3] if rol else "", rol[4] if rol else [])
	var pet := petje({"kleur": GASTEN[wie][0], "bies": Palet.GEEL[1]})
	var uit := [[q.img, q.dx, q.dy], [pet.img, pet.dx + GASTEN[wie][1], pet.dy + GASTEN[wie][2] + (k if wie != "kuiken" else -k)]]
	if p.has("ballon"):
		var b := Pen.new(24, 60)
		b.slinger([[12, 20], [10.4, 34], [13, 46], [12, 59]], 1.0, [Palet.STEEN[4]], {"lijn": false})
		b.ov(12, 11, 8.6, 9.6, p["ballon"], {"bol": true})
		b.vh([[10.4, 19.8], [13.6, 19.8], [12, 22.4]], p["ballon"], {"toon": 3})
		uit.push_front([b.klaar(), -26, GASTEN[wie][2] - 34 + k])
	return _samen(uit)

const Rollen := preload("res://kern/gasten_rollen.gd")

static func _samen(lagen: Array) -> Art.Plaat:
	var vlak := Rect2i(lagen[0][1], lagen[0][2], lagen[0][0].get_width(), lagen[0][0].get_height())
	for l in lagen: vlak = vlak.merge(Rect2i(l[1], l[2], l[0].get_width(), l[0].get_height()))
	var img := Image.create_empty(vlak.size.x, vlak.size.y, false, Image.FORMAT_RGBA8)
	for l in lagen: img.blend_rect(l[0], Rect2i(Vector2i.ZERO, l[0].get_size()), Vector2i(l[1], l[2]) - vlak.position)
	return Art.Plaat.new(img, vlak.position.x, vlak.position.y)

## Het kuiken na een jaar reizen: zijn geel is bruin van de zon.
static func _bruin(q: Art.Plaat, k: int) -> Art.Plaat:
	for y in q.img.get_height():
		for x in q.img.get_width():
			var c := q.img.get_pixel(x, y)
			if c.a > 0.0 and c.r > c.b + 0.20 and c.g > c.r * 0.68: q.img.set_pixel(x, y, Color(c.r * 0.90, c.g * 0.82, c.b * 0.86))
	return Art.Plaat.new(q.img, q.dx, q.dy - k * 2)

# ------------------------------------------------------------------------- de giraf

func giraf() -> void:
	var g := Color("#F7D27A")
	var li := Color("#FFF1CC")
	var vl := Color("#C98B57")
	var hoef := Color("#8A6552")
	var s1 := 1.0 if doet == "loopA" else -1.0
	_lijf(0.10)
	_paar(func(s: float):
		for x: float in [-7.0, 5.6]:
			var d := s * s1 * (1.0 if x > 0.0 else -1.0) * 2.0
			var g1 := "poot%d%d" % [int(s), int(x)]
			_staf(Vector3(x, 15.0, s * 2.6), Vector3(x + d * 0.6, 7.0, s * 2.7), 1.9, 1.3, g, g1)
			_staf(Vector3(x + d * 0.6, 7.0, s * 2.7), Vector3(x + d, 1.4 + (0.9 if d > 0.0 else 0.0), s * 2.7), 1.3, 1.2, g, g1)
			_staf(Vector3(x + d, 0.9 + (0.9 if d > 0.0 else 0.0), s * 2.7), Vector3(x + d + 0.5, 0.7 + (0.9 if d > 0.0 else 0.0), s * 2.7), 1.6, 1.6, hoef, g1))
	_bol(Vector3(-0.8, 17.4, 0), Vector3(9.6, 5.2, 4.9), g, "lijf", 1.0)
	_staf(Vector3(-9.6, 18.4, 0), Vector3(-12.0, 11.0 + s1, 0.6), 0.6, 0.45, g, "staart")
	_bol(Vector3(-12.2, 10.0 + s1, 0.7), Vector3(0.9, 1.6, 0.9), hoef, "staart")
	var top := Vector3(12.4, 52.0, 0)
	_staf(Vector3(6.0, 19.0, 0), Vector3(9.6, 34.0, 0), 3.8, 2.5, g, "lijf", 3.0)
	_staf(Vector3(9.6, 34.0, 0), top, 2.5, 2.1, g, "lijf", 1.0)
	for q in [[-6.0, 18.6, 4.0, 2.3, 1.9], [-1.4, 19.4, 4.4, 2.0, 1.7], [-3.2, 15.0, 4.4, 2.1, 1.5], [2.6, 16.6, 4.4, 1.9, 1.8], [5.6, 21.4, 3.4, 1.7, 1.8], [7.4, 26.4, 2.6, 1.5, 1.7], [8.8, 31.0, 2.4, 1.4, 1.5], [9.8, 35.8, 2.2, 1.3, 1.5],
			[10.4, 40.4, 2.2, 1.2, 1.4], [11.4, 45.0, 2.0, 1.2, 1.4], [9.0, 28.6, -1.0, 1.6, 1.3], [11.8, 38.2, 0.2, 1.4, 1.2], [12.8, 43.0, 0.2, 1.3, 1.2], [-8.8, 15.4, 2.6, 1.7, 1.7]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], 1.8), vl, "lijf")
	_deel(top + Vector3(0.6, 2.0, 0), 0.06, 0.50)
	_bol(Vector3(0, 0, 0), Vector3(3.6, 3.1, 3.2), g, "kop", 1.0)
	_staf(Vector3(1.6, -0.6, 0), Vector3(6.4, -1.8, 0), 2.6, 1.9, li, "kop", 1.6)
	_paar(func(s: float):
		_staf(Vector3(-0.8, 2.4, s * 1.3), Vector3(-1.4, 5.2, s * 1.6), 0.6, 0.6, g, "hoorn%d" % s)
		_bol(Vector3(-1.4, 5.8, s * 1.6), Vector3.ONE * 1.0, vl, "hoorn%d" % s)
		_blad(Vector3(-1.4, 1.2, s * 4.6), Vector3(-0.2, 0.25, s), Vector3(0, 1, 0), Vector3(2.4, 1.2, 0.6), g, "oor%d" % s))
	_kijkers(Vector3(2.0, 1.0, 2.5), "open")
	_stip(Vector3(8.0, -1.2, 0.8), ["X"], {"X": vl})
	_stip(Vector3(6.6, -3.2, 0.6), ["X..X", ".XX."], {"X": hoef})
	_terug()

# ------------------------------------------------------------------------- de glimworm

func glimworm() -> void:
	var b := Color("#8C6B5C")
	var bl := Color("#B08A6C")
	var aan: int = {"uit": 0, "half": 1, "aan": 2}[doet]
	var licht: Color = [Color("#D9DDB0"), Color("#EAF39A"), Color("#FBFFC0")][aan]
	_lijf(0.30)
	for i in 3: _paar(func(s: float): _staf(Vector3(1.4 - i * 1.7, 1.6, s * 1.4), Vector3(1.8 - i * 1.7, 0.3, s * 2.3), 0.35, 0.35, b, "poot"))
	_bol(Vector3(-4.6, 3.0, 0), Vector3(3.6, 2.7 + aan * 0.12, 2.8 + aan * 0.12), licht, "licht")
	_kleur(Vector3(-3.0, 2.7, 0), Vector3(0.35, 4, 4), Color("#C9D878") if aan else Color("#BDBF90"), "licht")
	_kleur(Vector3(-4.8, 2.7, 0), Vector3(0.35, 4, 4), Color("#C9D878") if aan else Color("#BDBF90"), "licht")
	_bol(Vector3(-0.4, 2.8, 0), Vector3(2.9, 2.0, 2.2), b, "lijf")
	_paar(func(s: float): _bol(Vector3(-1.2, 3.7, s * 1.1), Vector3(2.9, 1.3, 1.3), bl, "vleugel%d" % s, 0.0, Vector3(0, s * 0.14, 0.12)))
	_deel(Vector3(3.0, 3.4, 0), 0.0, 0.5)
	_bol(Vector3.ZERO, Vector3(1.9, 1.8, 1.9), b, "kop")
	_kleur(Vector3(1.4, -0.4, 0), Vector3(1.2, 1.4, 1.9), Color("#D9B79A"), "kop")
	_paar(func(s: float): _staf(Vector3(0.6, 1.4, s * 0.8), Vector3(1.8, 3.4, s * 1.6), 0.32, 0.36, b, "spriet%d" % s))
	_kijkers(Vector3(1.4, 0.3, 1.1), "open" if aan < 2 else "blij")
	_terug()
