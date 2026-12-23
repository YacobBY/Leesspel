# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## Draf, het paard dat liever rent: van opzij, naar rechts. Vosbruin, slank, met lichte manen die laten zien hoe hard hij gaat.
## Een been = [hoek vanaf recht naar beneden (+ is vooruit), knie (- is naar achteren)]; per houding [hoog, knik (+ is voorover), achter ver, achter dicht, voor ver,
## voor dicht], en wat er verder anders is: hals [vooruit, omhoog], kop (knik), wind (0 hangt, 1 waait), oog, mond, oor.
const KL := {"b": Color("#D8925F"), "d": Color("#B4714A"), "l": Color("#FBE3C4"), "m": Color("#FFF0C6"), "h": Color("#7A5B52"), "e": Color("#F0B49C")}
const STA := [0.0, 0.0, [0.04, -0.06], [-0.10, 0.0], [0.06, 0.0], [-0.04, 0.0]]
const DOET := {
	"stap0": [0.0, 0.0, [0.42, -0.10], [-0.42, -0.10], [-0.36, -0.05], [0.42, -0.05]], "stap1": [0.8, 0.02, [0.05, 0.0], [0.05, -0.75], [0.25, -0.85], [0.05, 0.0]],
	"stap2": [0.0, 0.0, [-0.42, -0.10], [0.42, -0.10], [0.42, -0.05], [-0.36, -0.05]], "stap3": [0.8, 0.02, [0.05, -0.75], [0.05, 0.0], [0.05, 0.0], [0.25, -0.85]],
	"galop0": [4.4, 0.04, [0.85, -1.35], [0.60, -1.30], [0.10, -1.60], [-0.15, -1.40], {"wind": 1}], "galop1": [2.0, -0.10, [0.75, -0.55], [0.45, -0.50], [0.75, -1.65], [0.55, -1.60], {"wind": 1}],
	"galop2": [1.0, -0.14, [0.15, -0.15], [-0.15, -0.15], [1.15, -0.95], [0.95, -0.85], {"wind": 1}], "galop3": [3.4, -0.02, [-0.75, -0.25], [-0.95, -0.35], [1.25, -0.20], [1.05, -0.15], {"wind": 1, "hals": [2.0, -1.0]}],
	"galop4": [1.2, 0.12, [-0.95, -0.95], [-0.80, -1.10], [0.55, 0.0], [0.30, 0.0], {"wind": 1, "hals": [2.4, -1.6]}], "galop5": [1.6, 0.12, [-0.10, -1.55], [0.15, -1.50], [-0.40, -0.05], [-0.60, -0.20], {"wind": 1, "hals": [1.4, -1.0]}],
	"spring0": [4.0, -0.52, [-0.10, -0.15], [-0.30, -0.10], [1.25, -2.0], [1.05, -1.9], {"wind": 1}], "spring1": [7.0, -0.06, [-1.05, -0.55], [-1.25, -0.45], [1.35, -1.9], [1.15, -1.8], {"wind": 1, "hals": [2.6, -0.6], "oog": "blij"}],
	"spring2": [5.0, 0.36, [-0.80, -1.10], [-0.60, -1.20], [0.75, 0.0], [0.45, 0.0], {"wind": 1, "hals": [1.0, 1.0]}],
	"kijk": [0.0, -0.02, [0.04, 0.0], [-0.10, 0.0], [0.06, 0.0], [-0.04, 0.0], {"hals": [-2.6, 2.2], "kop": -0.62}], "buig": [-1.6, 0.10, [0.30, -0.35], [0.15, -0.35], [0.40, -0.40], [0.10, -0.35], {"hals": [6.6, -13.0], "kop": -0.05, "oog": "blij", "oor": "laag"}],
	"klop0": [0.0, -0.04, [0.04, 0.0], [-0.10, 0.0], [0.0, 0.0], [1.15, -1.25]], "klop1": [0.0, -0.02, [0.04, 0.0], [-0.10, 0.0], [0.0, 0.0], [1.35, -0.45], {"kop": 0.10}],
	"lig0": [-15.8, 0.0, [-1.35, -0.30], [1.45, -2.80], [1.42, 0.10], [1.50, 0.02], {"hals": [4.0, -4.0], "oor": "laag"}], "lig1": [-15.2, -0.05, [-1.45, -0.10], [1.35, -2.60], [1.30, 0.20], [1.58, -0.10], {"hals": [5.4, -4.6], "oor": "laag", "oog": "dicht"}],
	"rol0": [0.0, 0.0, [0.50, -1.4], [-0.30, -1.0], [0.30, -1.5], [-0.20, -1.1], {"om": true, "hals": [3.0, -5.0], "oog": "blij", "mond": 1}], "rol1": [0.0, 0.0, [-0.30, -1.1], [0.50, -1.5], [-0.20, -1.2], [0.40, -1.6], {"om": true, "hals": [3.0, -5.0], "oog": "blij", "mond": 1}],
	"sluip0": [-2.4, 0.04, [0.45, -0.50], [-0.10, -0.55], [0.10, -0.45], [0.95, -1.50], {"hals": [4.4, -5.0], "oor": "laag"}], "sluip1": [-2.4, 0.04, [-0.10, -0.55], [0.75, -1.40], [0.45, -0.60], [0.10, -0.45], {"hals": [4.4, -5.6], "oor": "laag"}],
	"blij0": [1.0, -0.06, [0.0, -0.05], [-0.14, -0.05], [0.10, 0.0], [0.0, 0.0], {"oog": "blij", "mond": 1, "kop": -0.16}], "blij1": [3.4, -0.34, [0.0, -0.20], [-0.20, -0.20], [1.10, -1.60], [0.90, -1.50], {"oog": "blij", "mond": 1, "kop": 0.10, "wind": 0.5}],
	"praat0": STA, "praat1": [0.0, 0.0, [0.04, 0.0], [-0.10, 0.0], [0.06, 0.0], [-0.04, 0.0], {"mond": 2, "kop": -0.10}], "oor1": [0.0, -0.02, [0.04, 0.0], [-0.10, 0.0], [0.06, 0.0], [-0.04, 0.0], {"hals": [0.4, 1.4], "oor": "op"}],
	"oor2": [0.4, -0.06, [0.04, 0.0], [-0.10, 0.0], [0.06, 0.0], [0.40, -0.90], {"hals": [0.6, 2.2], "oor": "op", "wind": 0.35}]}

const F := 1.2                     ## zoveel groter is zijn kop dan die van een echt paard: dan horen zijn ogen bij die van de anderen

static var _rug := {}

static func platen() -> Dictionary:
	var uit := {}
	_rug = {}
	var s = load("res://race/paard.gd").new()
	for h: String in DOET:
		uit["draf/" + h] = s.plaat(h, 0)
		var q: Vector3 = s._naar(s._punt["rug"], 0)
		_rug["draf/" + h] = [roundi(q.x), roundi(q.y)]
	var heel: Art.Plaat = uit["draf/praat1"]                        # zijn kop, voor op het blad Spelletjes
	var b := heel.img.get_width()
	uit["draf/kop"] = Art.Plaat.new(_borst(heel.img.get_region(Rect2i(b - 66, 0, 66, 50))), -33, -49)
	return uit

## Alleen zijn kop en hals, met een ronde rand: zo hangt hij op het blad met de spelletjes.
static func _borst(img: Image) -> Image:
	var bron := img.duplicate() as Image
	var buiten := func(x: int, y: int) -> bool: return x < 0 or y >= bron.get_height() or y > 12 and x < 36 and Vector2((x - 34) / 33.0, (y - 14) / 33.0).length() > 1.0
	for y in img.get_height(): for x in 44:
		if buiten.call(x, y): img.set_pixel(x, y, Color.TRANSPARENT)
		elif bron.get_pixel(x, y).a > 0.0 and [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN].any(func(q: Vector2i) -> bool: return buiten.call(x + q.x, y + q.y)): img.set_pixel(x, y, Color("#7A5342"))
	return img

static func rug() -> Dictionary: return _rug

func houding(_h: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0}

var _o := {}                       ## wat er in deze houding anders is

func vorm() -> void:
	C = KL
	var d: Array = DOET[doet]
	_o = d[6] if d.size() > 6 else {}
	var fase := int(doet.right(1)) * 1.05 if doet.right(1).is_valid_int() else 0.0
	var om: bool = _o.get("om", false)
	_basis = _stelsel(Vector3(-2.0, float(d[0]) - 1.6, 0), 0.0, -0.56)
	if om: _basis = _basis * Transform3D(Basis(Vector3.RIGHT, PI * 0.90), Vector3(0, 36, 0))
	var grond := _basis
	var LIJF := _basis * _stelsel(Vector3(0, 27, 0), float(d[1])) * Transform3D(Basis.IDENTITY, Vector3(0, -27, 0))
	_T = LIJF
	_bol(Vector3(8.5, 27.6, 0), Vector3(7.6, 7.6, 6.2), C["b"], "lijf")
	_bol(Vector3(0, 27.4, 0), Vector3(10, 6.6, 5.8), C["b"], "lijf", 4.0)
	_bol(Vector3(-9.0, 28.4, 0), Vector3(7.6, 7.4, 6.4), C["b"], "lijf", 4.0)
	_kleur(Vector3(1.0, 21.0, 0), Vector3(11.0, 2.4, 5.0), C["l"], "lijf")
	_wijs("rug", Vector3(-0.5, 33.4, 0))
	for i in 4:
		var voor := i >= 2
		var kant := -1.0 if i % 2 == 0 else 1.0
		_been(LIJF * Vector3(10.0 if voor else -10.4, 24.2, kant * 3.4), d[2 + i], float(d[1]) * 0.35, grond.basis, "been%d" % i, voor)
	var wind: float = _o.get("wind", 0.0)
	_staart(LIJF, wind, fase)
	_kop(LIJF, wind, fase)

func _been(heup: Vector3, hoek: Array, scheef: float, naar: Basis, g: String, voor: bool) -> void:
	_T = Transform3D.IDENTITY
	var a := float(hoek[0]) - scheef
	var b := a + float(hoek[1])
	var knie := heup + naar * Vector3(sin(a), -cos(a), 0) * 9.8
	var voet := knie + naar * Vector3(sin(b), -cos(b), 0) * 10.8
	_staf(heup, knie, 4.3 if voor else 5.0, 2.7, C["b"], g)
	_staf(knie, voet, 2.6, 2.0, C["b"], g, 0.8)
	var teen := naar * Vector3(sin(b), -cos(b), 0)
	_staf(voet - teen * 3.4, voet - teen * 1.6, 2.2, 2.3, C["l"], g, 0.4)
	_staf(voet, voet + teen * 0.5 + naar * Vector3(cos(b), sin(b), 0) * 0.7, 2.3, 2.5, C["h"], g)

## Een sliert haar: bollen die van dik naar dun lopen, met `licht` om en om.
func _haar(punten: Array, dik: float, g: String) -> void:
	var n := punten.size() - 1
	for i in n * 3:
		var t := i / 3.0
		var a := mini(int(t), n - 1)
		var q := (punten[a] as Vector3).cubic_interpolate(punten[a + 1], punten[maxi(a - 1, 0)], punten[mini(a + 2, n)], t - a)
		_bol(q, Vector3.ONE * dik * (0.55 + 0.75 * sin(PI * (0.25 + 0.72 * t / n))), C["m"], g, 1.6)

func _staart(L: Transform3D, wind: float, fase: float) -> void:
	_T = L
	var g := 1.6 * sin(fase * 1.3)
	var stil := [Vector3(-15.6, 31.0, 0), Vector3(-19.4, 29.6, 0.4), Vector3(-21.4, 24.0, 0.8), Vector3(-21.6, 17.4, 1.2), Vector3(-20.0, 11.6, 1.4)]
	var waait := [Vector3(-15.6, 31.0, 0), Vector3(-20.0, 32.6 + g * 0.4, 0), Vector3(-25.4, 31.6 - g, 0.6), Vector3(-30.6, 29.6 + g * 1.4, 1.0), Vector3(-35.0, 28.0 - g * 0.8, 1.2)]
	_haar(range(5).map(func(i: int) -> Vector3: return (stil[i] as Vector3).lerp(waait[i], wind)), 2.9, "staart")

func _kop(L: Transform3D, wind: float, fase: float) -> void:
	var h: Array = _o.get("hals", [0.0, 0.0])
	var nek := Vector3(18.0 + h[0], 42.4 + h[1], 0)
	_T = L
	_staf(Vector3(10.4, 30.4, 0), nek, 6.4, 4.5, C["b"], "hals", 3.0)
	# de manen: over de kam van zijn hals, en in de wind naar achteren
	var langs := (nek - Vector3(10.4, 30.4, 0)).normalized()
	var op := Vector3(-langs.y, langs.x, 0)
	for i in 5:
		var q := Vector3(10.4, 30.4, 0).lerp(nek, 0.18 + i * 0.23) + op * (5.6 - i * 0.35)
		var g := sin(fase * 1.3 + i * 0.9) * 1.1
		var af := Vector3(-1.4, -4.2, 3.0).lerp(Vector3(-7.4, 1.0 + g, 0.6), wind)
		_haar([q, q + af * 0.5 + Vector3(0, 0.6, 0.6), q + af], 2.5, "manen")
	_T = L * _stelsel(nek + Vector3(1.6, 3.2, 0), 0.42 + float(_o.get("kop", 0.0)), 0.46)
	if _o.get("om", false): _T = _stelsel(Vector3(_T.origin.x + 1.0, 7.4, _T.origin.z), -0.10, 0.0)          # hij ligt op zijn rug en kijkt je aan
	_bol(Vector3.ZERO, Vector3(5.6, 5.3, 5.0) * F, C["b"], "kop")
	_staf(Vector3(3.0, -0.8, 0) * F, Vector3(9.4, -1.6, 0) * F, 4.5 * F, 3.7 * F, C["b"], "kop", 2.2)
	_bol(Vector3(10.8, -1.9, 0) * F, Vector3(3.5, 3.5, 3.9) * F, C["l"], "kop", 1.6)
	_kleur(Vector3(4.0, 4.0, 0) * F, Vector3(5.4, 2.6, 1.3) * F, Color("#FFF8EC"), "kop")
	if int(_o.get("mond", 0)) > 0: _bol(Vector3(9.4, -5.0, 0) * F, Vector3(3.0, 1.7, 3.0) * F, C["l"], "kop", 0.8)
	for s: float in [-1.0, 1.0]:
		var r: Vector3 = {"laag": Vector3(-1.0, 0.45, s * 0.5), "op": Vector3(0.18, 1.0, s * 0.16)}.get(_o.get("oor", ""), Vector3(-0.25, 1.0, s * 0.34))
		r = r.normalized()
		var m := Vector3(-1.2, 4.0, s * 3.1) * F
		_blad(m + r * 3.2, r, Vector3(0, 0, 1), Vector3(4.0, 2.0, 1.2), C["b"], "oor%d" % int(s))
		_kleur(m + r * 3.2 + Vector3(1.2, 0, 0), Vector3(1.3, 2.7, 1.2), C["e"], "oor%d" % int(s))
	_haar([Vector3(-2.6, 5.2, 0), Vector3(1.0, 6.4, 0.4), Vector3(4.0, 4.4, 0.9)] if wind < 0.9 else [Vector3(1.0, 5.2, 0), Vector3(-2.0, 7.4, 0), Vector3(-6.4, 7.8, 0.4)], 2.3, "kuif")
	var oog: String = _o.get("oog", "open")
	var k := {"m": Color("#8E5A48"), "r": Color("#8C4650"), "t": Color("#EE93A0"), "p": Color("#F4A3A0")}
	_stip(Vector3(5.6, 1.6, -3.6) * F, {"open": [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."], "blij": [".XX.", "X..X"], "dicht": ["X..X", ".XX."]}[oog])
	_stip(Vector3(4.2, 1.6, 4.5) * F, {"open": [".XXXX.", "XXXooX", "XXXooX", "XXXXXX", "XoXXXX", "XXXXXX", ".XXXX."], "blij": [".XXX.", "XX.XX", "X...X"], "dicht": ["X...X", "XX.XX", ".XXX."]}[oog])
	_stip(Vector3(5.4, -2.4, 4.3) * F, ["pppp", ".pp."], k)
	for s: float in [-1.4, 1.6]: _stip(Vector3(13.8, -0.8, s) * F, ["mm"], k)
	_stip(Vector3(12.4, -4.2, 1.4) * F, [["m....m", ".mmmm."], ["mmmmmm", ".mrrm.", "..tt.."], [".mmmm.", "mrrrrm", ".mttm."]][int(_o.get("mond", 0))], k)
	_punt["bek"] = _T * (Vector3(12.0, -3.0, 0) * F)
