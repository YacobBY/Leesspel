# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De olifant: kermisbaas met een hoge hoed en een strik. Groot en rond, en zijn slurf vertelt hoe het met hem gaat: omhoog als hij blij
## is, slap over de vloer als hij sip is. Hij wijst en zwaait er ook mee; zijn voeten blijven dan op de vloer.
## Eigen grapjes: niesA en niesB (hatsjoe, confetti!) en verlegenA en verlegenB (verstopt zich achter zijn oren en gluurt eromheen).
## Getekend met gladde vormen, zie kern/dier_rond.gd. De getallen hier zijn die van het raster (0..30), O schuift ze naar het voetpunt.

const HOED := Color("#DB6A62")
const GOUD := Color("#F4CB58")
const CONFETTI := [Color("#F4CB58"), Color("#EE8FA6"), Color("#6FC2AE"), Color("#FFFDF6"), Color("#DB6A62"), Color("#7FB0E0"), Color("#A98CCB")]
const O := Vector3(-14.8, 0.0, -7.5)          ## iets naar achteren: kop en slurf wegen mee
const NEK := Vector3(20.0, 20.0, 7.5)          ## hier draait de kop om

## De slurf: punten vanaf het voorhoofd, met de kop in rust. z 7.5 = midden, hoger = de kant die je ziet.
const SLURF := {
	"rust": [[28.5, 20, 7.5], [32, 15.5, 7.5], [33, 11, 7.5], [33.4, 7.5, 7.5], [35.2, 5.6, 7.5], [37.4, 7.0, 7.5]],
	"links": [[28.5, 20, 7.5], [32, 15.5, 8], [32.6, 11, 9.5], [32.8, 7.5, 11.2], [34, 6.0, 13], [35.5, 7.6, 14.6]],
	"rechts": [[28.5, 20, 7.5], [32, 15.5, 7], [33, 11, 6], [33.6, 7.5, 4.5], [35, 6.0, 3], [36.6, 7.6, 1.6]],
	"op": [[28.5, 20, 7.5], [34, 16, 6.5], [39.5, 16.5, 4.0], [42.5, 21.5, 1.5], [42.5, 27.5, 0.0], [44.5, 31.5, -1.0], [47.5, 32, -1.5]],
	"op2": [[28.5, 20, 7.5], [34, 16, 6.5], [39.5, 16, 4.0], [43.5, 20.5, 1.5], [44.5, 26.5, 0.0], [43.0, 31, -1.0], [40.0, 31.5, -1.5]],
	"praat": [[28.5, 20, 7.5], [33, 16.5, 7.5], [36.5, 14, 7.5], [40, 14.5, 7.5], [41.5, 18, 7.5], [40, 21, 7.5]],
	"wijs": [[28.5, 20, 7.5], [33, 16.5, 7.0], [38, 16, 6.5], [43, 18, 5.5], [47, 20, 4.5]],
	"wuifA": [[28.5, 20, 7.5], [33.5, 17, 7.0], [38, 19, 6.0], [39.5, 25, 4.5], [39, 31, 3.0], [36.5, 35, 2.5]],
	"wuifB": [[28.5, 20, 7.5], [33.5, 17, 7.0], [38, 19, 5.5], [40, 24.5, 3.0], [41.5, 29.5, -0.5], [44, 32.5, -4.0]],
	"slap": [[28.5, 20, 7.5], [32, 15.5, 8.0], [32.5, 11, 8.6], [32, 6, 9.4], [32.5, 2.5, 11.0], [34.5, 1.6, 13.5], [36.0, 1.6, 16.5]],
	"grond": [[28.5, 20, 7.5], [33, 15, 7.5], [35, 10, 7.5], [36.6, 5.5, 7.5], [39.5, 3.0, 7.5], [42, 4.0, 7.5]],
	"mond": [[28.5, 20, 7.5], [33.5, 16, 7.5], [36, 10.5, 7.5], [34.5, 6.8, 7.5], [31.5, 7.6, 7.5], [30.4, 11, 7.5]],
	"slaap": [[28.5, 20, 7.5], [32.5, 15, 8], [34, 10.5, 9.5], [34, 7.5, 13], [31, 7, 17], [27, 7, 19]],
	"krul": [[28.5, 20, 7.5], [33.5, 17, 7.5], [39, 19, 7.5], [41.5, 25, 7.5], [40, 31, 7.5], [36, 32, 7.5], [34, 29, 7.5]],
	"toet": [[28.5, 20, 7.5], [33.5, 17, 7.5], [38, 18.5, 7.5], [41.5, 23, 7.5], [44, 28, 7.5]],
	"wang": [[28.5, 20, 7.5], [32.5, 16, 8], [33.5, 11, 9], [32.5, 7.6, 11.5], [31, 8.4, 15], [30, 12.5, 15.8]],
}
## Welke slurf bij welke houding hoort, en wat er verder anders is dan bij de andere dieren.
const DOET := {
	"rust": ["rust"], "knipper": ["rust"], "kijk": ["links"], "zit": ["rust"], "slaaptA": ["slaap"], "slaaptB": ["slaap"],
	"blijA": ["op"], "blijB": ["op2"], "sip": ["slap"], "schrikA": ["op"], "schrikB": ["op2"], "juichA": ["op"], "juichB": ["op2"],
	"praatA": ["praat"], "praatB": ["rust"], "wijs": ["wijs"], "wuifA": ["wuifA"], "wuifB": ["wuifB"],
	"loopA": ["links"], "loopM": ["rust"], "loopB": ["rechts"], "hap1": ["grond", {"hx": 1, "hy": -2}], "hap2": ["mond", {"hx": 0, "hy": -1}],
	"niesA": ["krul"], "niesB": ["toet"], "verlegenA": ["wang"], "verlegenB": ["wang"],
}

func _init() -> void: groot = 0.95            ## de grootste van allemaal, maar hij moet wel naast een kraam passen

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#AFC1D8"), "d": Color("#8FA2C0"), "e": Color("#EBC3CB"), "l": Color("#D6E0EC"), "t": Color("#FBF3E4")},
		"loop": [1.0, 0.5, 1.6],
		"staat": "twee",
		"plek": "kermis",
		"eigen": {
			"niesA": {"hx": -2, "hy": 2, "oor": "vooruit", "oog": 1, "mond": 3}, "niesB": {"hx": 2, "hy": -1, "oor": "hang", "oog": 1, "staart": "r", "wolk": 1},
			"verlegenA": {"hy": -2, "oor": "dicht", "oog": 2, "staart": "laag"}, "verlegenB": {"hy": -1, "oor": "gluur", "oog": 0, "staart": "laag"},
		},
	}

func houding(naam: String) -> Dictionary:
	var q := super(naam).duplicate()
	var w: Array = DOET.get(naam, ["rust"])
	q["slurf"] = w[0]
	if w.size() > 1: q.merge(w[1], true)
	return q

## Draait om punt `m` van het raster.
static func _om(m: Vector3, knik: float) -> Transform3D:
	return _stelsel(m, knik) * Transform3D(Basis.IDENTITY, -m)

func model() -> void:
	var hop := float(p.get("hop", 0))
	var til := float(p.get("steiger", 0)) * 0.045
	var adem := 0.7 if p.get("adem", 0) else 0.0
	var lijf := Transform3D(Basis.IDENTITY, O + Vector3(0, hop, 0))
	if p["lig"]: lijf = lijf.translated(Vector3(0, -6.8, 0))
	elif p["zit"]: lijf = lijf.translated(Vector3(0, -0.6, 0)) * _om(Vector3(17, 9, 7.5), -0.30)
	elif til > 0.0: lijf = lijf * _om(Vector3(5, 7, 7.5), -til)
	elif p.get("zweef", 0): lijf = lijf.translated(Vector3(0, 0.7, 0))
	# romp: een grote ronde ton, de schoft loopt vloeiend over in de kop
	_T = lijf
	_bol(Vector3(10.2, 16.0 + adem * 0.5, 7.5), Vector3(11.2, 9.2 + adem, 9.4), C["b"], "lijf")
	_bol(Vector3(17.0, 17.4, 7.5), Vector3(7.0, 7.6, 7.6), C["b"], "lijf", 5.0)
	_wijs("rug", Vector3(7, 25.2, 7.5))
	_staart()
	_benen(lijf, til)
	_kop(lijf, til)

func _benen(lijf: Transform3D, til: float) -> void:
	var grond := Transform3D(Basis.IDENTITY, O + Vector3(0, float(p.get("hop", 0)), 0))
	var duw := Gasten.duwen(int(p["stap"]))
	for i in 4:
		var voor := i >= 2
		var kant := -1.0 if i % 2 == 0 else 1.0
		var z := 7.5 + kant * 4.5
		var heup: Vector3 = lijf * Vector3(16.8 if voor else 4.6, 11.0, z)
		var voet: Vector3 = grond * Vector3((17.4 if voor else 4.4) + int(duw[i]) * 2.6, 0.0, z)
		if int(duw[i]) > 0 or p.get("zweef", 0) and i in [0, 3]: voet.y += 1.0
		var g := "been%d" % i
		_T = Transform3D.IDENTITY
		if p["lig"]:
			voet = grond * Vector3(25.5 if voor else 9.5, 0.0, 7.5 + kant * (7.4 if voor else 9.6))
			_staf(Vector3(voet.x - 8.0, 3.4, voet.z - kant * 1.2), Vector3(voet.x - 1.0, 2.8, voet.z), 3.7, 3.0, C["b"], g)
			_teentjes(Vector3(voet.x, 1.6, voet.z), 2.9, i)
			continue
		if p["zit"] and not voor:                 # benen vooruit, je ziet zijn zolen
			voet = grond * Vector3(13.0, 0.0, 7.5 + kant * 9.0)
			_staf(heup + Vector3(1.0, -2.0, kant * 1.0), Vector3(voet.x, 3.3, voet.z), 4.6, 3.5, C["b"], g)
			_teentjes(Vector3(voet.x + 1.2, 2.6, voet.z), 2.9, i)
			continue
		if voor and til > 0.0: voet = heup + Vector3(2.4 + til * 6.0, -10.0, kant * 0.8)
		_staf(heup, voet + Vector3(0, 3.2, 0), 4.4, 3.6, C["b"], g)
		_bus(voet + Vector3(0, 1.6, 0), 1.7, 4.0, 3.5, C["b"], g, 1.1)
		_teentjes(voet + Vector3(0, 1.0, 0), 4.0, i)

## Waar de drie teentjes van voet i komen (getekend in _gezicht).
func _teentjes(m: Vector3, r: float, i: int) -> void:
	for k in 3:
		var h := deg_to_rad([12.0, 45.0, 78.0][k])
		_wijs("teen%d%d" % [i, k], m + Vector3(cos(h) * r, 0, sin(h) * r))

func _staart() -> void:
	var tz: float = {"l": -3.5, "r": 3.5}.get(p["staart"], 1.0)
	var ty := -3.0 if p["staart"] == "laag" else 0.0
	var m := Vector3(-3.0, 15.0 + ty * 0.5, 7.5 + tz * 0.6)
	var eind := Vector3(-4.2, 10.5 + ty, 7.5 + tz)
	_staf(Vector3(0.4, 19, 7.5), m, 1.1, 0.8, C["b"], "staart")
	_staf(m, eind, 0.8, 0.7, C["b"], "staart")
	_bol(eind + Vector3(0, -1.0, 0), Vector3(1.5, 2.2, 1.5), C["d"].darkened(0.28), "kwast")

func _kop(lijf: Transform3D, til: float) -> void:
	var knik := -float(hy) * 0.05 + til * 0.7
	var draai := 0.34
	var op := Vector3(hx * 0.7, hy * 0.7, 0)
	if p["zit"]: knik += 0.26
	if p["lig"]: op = Vector3(1.5, -1.6, 0); knik = 0.10
	if p["slurf"] in ["slap"]: op += Vector3(0, -1.6, 0); knik = 0.20
	var K := lijf * _stelsel(NEK + op, knik, draai) * Transform3D(Basis.IDENTITY, -NEK)
	_T = K
	# een hoog rond voorhoofd en dikke wangen
	_bol(Vector3(22.5, 21.6, 7.5), Vector3(6.7, 7.2, 7.3), C["b"], "kop")
	_bol(Vector3(24.6, 16.8, 7.5), Vector3(5.0, 4.2, 6.3), C["b"], "kop", 3.0)
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(27.0, 17.6, 7.5 + kant * 5.6), Vector3(3.0, 1.2, 1.5), C["b"].lerp(Color("#F0A6B4"), 0.55), "kop")
	_wijs("oog_ver", Vector3(28.0, 21.8, 7.5 - 4.3))
	_wijs("oog", Vector3(28.0, 21.8, 7.5 + 4.3))
	# de onderkaak zakt als hij praat of lacht
	var open: float = {1: 1.2, 3: 2.0}.get(int(p["mond"]), 0.0)
	if open > 0.0: _bol(Vector3(26.6, 13.6, 7.5), Vector3(3.5, 1.9, 4.2), MOND, "kop")
	_bol(Vector3(26.0, 13.2 - open, 7.5), Vector3(3.9, 1.7, 4.4), C["l"], "kop", 0.6)
	for kant: float in [-1.0, 1.0]: _staf(Vector3(27.4, 15.6, 7.5 + kant * 4.6), Vector3(30.8, 13.6, 7.5 + kant * 5.4), 1.1, 0.7, C["t"], "tand%d" % kant)
	_wijs("strik", Vector3(24.5, 11.6, 14.5))
	_oren()
	_hoed()
	_slurf(K)

func _oren() -> void:
	# [naar achteren, omhoog, hoe hoog hij vastzit, hoe ver naar buiten]
	var w: Array = {"perk": [-0.05, 0.42, 24.5, 8.0], "hang": [-0.55, -0.42, 21.0, 6.6], "vooruit": [0.30, 0.10, 22.5, 7.8],
		"gluur": [1.0, 0.12, 21.5, 7.8]}.get(p["oor"], [-0.12, -0.02, 22.5, 7.8])
	for kant: float in [-1.0, 1.0]:
		var dwars := Vector3(w[0], w[1], kant).normalized()
		var langs := Vector3(0, -1, kant * float(w[1])).normalized()
		var m := Vector3(20.4, float(w[2]) - 1.6, 7.5 + kant * 4.6) + dwars * float(w[3])
		var g := "oor%d" % kant
		if p["oor"] == "dicht" or p["oor"] == "gluur" and kant < 0.0:      # als een gordijntje voor zijn oog
			langs = Vector3(-0.1, -1, 0)
			dwars = Vector3(0.62, 0, -0.78 * kant)
			m = Vector3(29.0, 20.6, 7.5 + kant * 6.4)
		_blad(m, langs, dwars, Vector3(8.8, 7.2, 1.3), C["d"].lerp(C["b"], 0.35), g)
		var b := _vlak(langs, dwars)
		var plat := b.z if b.z.x > 0.0 else -b.z
		_vlek.append([(_T * Transform3D(b, m + plat * 1.4 - dwars * 0.3)).affine_inverse(), Vector3(6.4, 5.0, 1.6), C["e"], g])

func _slurf(K: Transform3D) -> void:
	var q: Array = SLURF[p["slurf"]]
	var pt: Array[Vector3] = []
	for i in q.size(): pt.append(K * Vector3(q[i][0], q[i][1], q[i][2]))
	_T = Transform3D.IDENTITY
	var n := pt.size() - 1
	var stap := 4
	var licht: Color = C["b"].lerp(C["l"], 0.45)
	var vorig := pt[0]
	for i in n * stap:
		var t := float(i + 1) / stap
		var a := mini(int(t), n - 1)
		var r := lerpf(3.3, 1.7, sqrt((i + 1.0) / (n * stap)))
		var w := pt[a].cubic_interpolate(pt[a + 1], pt[maxi(a - 1, 0)], pt[mini(a + 2, n)], t - a)
		w.y = maxf(w.y, r + float(p.get("hop", 0)) * 0.0)
		var begin := i < stap / 2
		_staf(vorig, w, lerpf(3.3, 1.7, sqrt(float(i) / (n * stap))), r, licht, "kop" if begin else "slurf", 2.0 if begin else 0.0)
		if i > stap and i % 3 == 0:            # rimpels
			var langs := (w - vorig).normalized()
			var b := _vlak(langs, Vector3.UP if absf(langs.y) < 0.8 else Vector3.RIGHT)
			_vlek.append([Transform3D(b, w).affine_inverse(), Vector3(0.38, 5.0, 5.0), C["b"].lerp(C["d"], 0.55), "slurf"])
		vorig = w
	_punt["bek"] = vorig
	if p.get("wolk", 0): _ruim = [vorig + Vector3(13, 13, -9), vorig + Vector3(13, 0, 9), vorig + Vector3(15, 20, 0)]

func _hoed() -> void:
	_T = _T * _stelsel(Vector3(21.2, 28.3, 7.5), -0.10, 0.0, -0.06)
	_bus(Vector3(0, 0, 0), 0.6, 5.6, 5.6, HOED, "rand")
	_bus(Vector3(0, 4.6, 0), 4.3, 3.7, 4.2, HOED, "hoed", 0.7)
	_bus(Vector3(0, 1.9, 0), 1.2, 3.95, 4.0, GOUD, "band", 0.2)

# ------------------------------------------------------------------ strik, teentjes en confetti, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_ogen_erop(img, z, o, spiegel)
	for i in 4:
		for k in 3: _erop(img, z, "teen%d%d" % [i, k], ["ww", "wW"], {"w": C["t"], "W": C["t"].darkened(0.1)}, o, spiegel)
	if not p["lig"]:
		_erop(img, z, "strik", ["go.......og", "gggo...oggg", "ggggokogggG", "gggGokoGggG", "ggggokogggG", "gGGo...oGGG", "Go.......oG"],
			{"g": GOUD, "G": GOUD.darkened(0.14), "o": GOUD.darkened(0.34), "k": GOUD.darkened(0.22)}, o, spiegel)
	if not p.get("wolk", 0): return
	var r := RandomNumberGenerator.new()
	r.seed = 11
	var van := _pix("bek", z, o, spiegel)
	for i in 48:
		var ver := 3.0 + 19.0 * sqrt(r.randf())
		var hoek := deg_to_rad(r.randf_range(-85.0, 45.0))
		var x := roundi(cos(hoek) * ver)
		var q := van + Vector2i(-x if spiegel else x, roundi(sin(hoek) * ver))
		var k: Color = CONFETTI[i % CONFETTI.size()]
		for d: Vector2i in ([Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)] if i % 3 else [Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]):
			var u := q + d
			if u.x >= 0 and u.y >= 0 and u.x < img.get_width() and u.y < img.get_height(): img.set_pixelv(u, k if d.y == 0 else k.darkened(0.1))
