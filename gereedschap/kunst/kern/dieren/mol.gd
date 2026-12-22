# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Stoer, de mol. Donkergrijs fluweel met een lichter gezicht, een lange snuit met een roze neus die altijd een beetje omhoog wijst (hij luistert),
## heel brede roze graafpoten met lichte nagels, en zijn blauwe helm met de deuk. Geen kleren. Zijn ogen zijn bijna dicht: twee boogjes; alleen als
## hij schrikt gaan ze open. Klein, slank en rechtop. Als slaapwandelaar, met muts en nachthemd, is hij `mol@slaap` (aflevering 4). Zie kern/dier_rond.gd.
## Eigen grapjes, doe("<naam>"): voelt (een poot vooruit, langs iets heen), tikt (op zijn helm, met een wolkje aarde), legt (zet iets neer), knikt,
## schudt, lacht, geeft (houdt iets voor zich), houdt (een lijn, poot omhoog), snuft. Los: zit en zitpraatA/B (op het stoeltje), draagt en draagtA/M/B
## (de zak op zijn rug). Punten in de .json: `kop` = de rand van zijn helm (hoed, kap), `bek` = wat hij vasthoudt, `rug`.

const Palet := preload("res://kern/palet.gd")
const B: Array = Palet.BLAUW
const ZAK := Color("#D8BC8C")
const ZAK_D := Color("#B5936A")
const AARDE := Color("#A47C61")

var _helmT := Transform3D.IDENTITY      ## waar zijn helm zit: y omhoog, x naar voren (kern/mol_dracht.gd zet er een hoed op)

func _init() -> void: groot = 0.86

static func _h(o: Dictionary) -> Dictionary: return {"hx": 0, "hy": 0, "oor": "rust", "staart": "mid"}.merged(o, true)

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#77708E"), "d": Color("#565070"), "e": Color("#F2A5AF"), "l": Color("#A9A1BE"), "t": Color("#F2A5AF"), "n": Color("#FFE3DE")},
		"loop": [0.75, 0.40, 1.2],
		"staat": "twee",
		"plek": "markt",
		"eigen": {
			"voeltA": _h({"doet": "voelt", "k": 0}), "voeltB": _h({"doet": "voelt", "k": 1, "hx": 1}),
			"tiktA": _h({"doet": "tikt", "k": 0}), "tiktB": _h({"doet": "tikt", "k": 1, "hy": -1}),
			"legtA": _h({"doet": "legt", "k": 0, "hx": 1, "hy": -1}), "legtB": _h({"doet": "legt", "k": 1, "hx": 1, "hy": -2}),
			"kniktA": _h({"doet": "knikt", "k": 0, "hy": 1}), "kniktB": _h({"doet": "knikt", "k": 1, "hy": -3}),
			"schudtA": _h({"doet": "schudt", "k": 0}), "schudtB": _h({"doet": "schudt", "k": 1}),
			"lachtA": _h({"doet": "lacht", "k": 0, "oog": 1, "mond": 3, "hy": 1}), "lachtB": _h({"doet": "lacht", "k": 1, "oog": 1, "mond": 1, "hy": -1}),
			"geeftA": _h({"doet": "geeft", "k": 0}), "geeftB": _h({"doet": "geeft", "k": 1, "hx": 1}),
			"houdtA": _h({"doet": "houdt", "k": 0, "oog": 1, "mond": 1, "hy": 1}), "houdtB": _h({"doet": "houdt", "k": 1, "oog": 1, "mond": 1}),
			"snuftA": _h({"doet": "snuft", "k": 0, "hy": 1}), "snuftB": _h({"doet": "snuft", "k": 1, "hy": 2, "hx": 1}),
			"zitpraatA": _h({"zit": 1, "mond": 3, "hy": 1}), "zitpraatB": _h({"zit": 1, "hy": 0}),
			"draagt": _h({"doet": "draagt", "k": 0, "hy": -1}), "draagtA": _h({"doet": "draagt", "k": 0, "stap": 1, "hx": 1, "hy": -1}),
			"draagtM": _h({"doet": "draagt", "k": 1, "zweef": 1, "hx": 1}), "draagtB": _h({"doet": "draagt", "k": 0, "stap": 2, "hx": 1, "hy": -1}),
		},
	}

func ankerpunten(houding_: String) -> Dictionary:
	var uit := super(houding_)                       # en `kop`: waar de rand van zijn helm zit, per richting
	uit["kop"] = []
	for rot in 4:
		var q := _naar(_punt["kop"], 0 if rot in [0, 3] else 1)
		uit["kop"].append([floori(-q.x if rot in [2, 3] else q.x), floori(q.y)])
	return uit

func model() -> void:
	if p["lig"]: _ligt()
	else: _staat()

func _staat() -> void:
	var doet := str(p.get("doet", ""))
	var k := int(p.get("k", 0))
	var hop := float(p.get("hop", 0)) * 0.6
	var zit: bool = p["zit"] > 0
	var arm := int(p.get("poot", 0))
	var stap := int(p["stap"])
	var schrik: bool = int(p["oog"]) == 4
	var sip: bool = p["mond"] == 2
	var hap := float(p["hy"]) < -3.0
	var voet := 5.2 + hop + (0.5 if p.get("zweef", 0) else 0.0) - (2.6 if zit else 0.0)
	var schuin := 0.02
	if hap: schuin = 0.34
	if sip: schuin = 0.10
	if doet == "legt": schuin = 0.12 + k * 0.16
	if doet == "draagt": schuin = 0.20
	if doet == "voelt": schuin = 0.10
	if doet == "houdt" or schrik: schuin = -0.08
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var x := 0.0
		var y := hop * 0.6
		if stap > 0:
			var voor := (stap == 1) == (kant < 0.0)
			x = 2.0 if voor else -1.6
			if voor: y += 0.8
		if zit:
			_staf(Vector3(0.6, voet - 0.6, kant * 2.4), Vector3(4.6, 1.9, kant * 3.0), 2.0, 1.6, C["b"], "voet%d" % kant)
			_bol(Vector3(6.4, 2.2, kant * 3.2), Vector3(1.4, 2.4, 2.1), C["t"], "voet%d" % kant, 0.5)
			continue
		_staf(Vector3(-0.2 + x * 0.4, voet - 0.8, kant * 2.2), Vector3(0.2 + x, 1.8 + y, kant * 2.7), 2.0, 1.6, C["b"], "voet%d" % kant)
		_bol(Vector3(1.5 + x, 1.2 + y, kant * 2.9), Vector3(3.0, 1.3, 2.1), C["t"], "voet%d" % kant, 0.5)
	var zij := 0.07 if stap == 1 else (-0.07 if stap == 2 else 0.0)
	if doet == "lacht": zij = 0.07 if k else -0.05
	var L := _stelsel(Vector3(0, voet, 0), schuin, 0.0, zij)
	_T = L
	_romp()
	var kn := -0.16 + hy * -0.05
	var draai := 0.40
	var scheef := 0.04
	if doet == "knikt": kn = -0.24 if k == 0 else 0.34
	if doet == "schudt": draai = 0.86 if k == 0 else -0.06; kn = -0.02
	if doet == "snuft": kn = -0.34
	if doet == "legt": kn = 0.02
	if doet == "tikt": scheef = -0.08; kn = 0.0
	if doet == "lacht": kn = -0.34 if k == 0 else -0.14
	if schrik: kn = -0.06
	if sip: kn = 0.16
	if hap: kn = 0.24
	_kop(L * _stelsel(Vector3(0.6 + hx * 0.5, 7.7 + maxf(hy, -4.0) * 0.4, 0), kn, draai, scheef))
	var kopT := _T
	if doet == "draagt": _zak(L, k)
	_T = L
	var ver := Vector3(4.0, 4.4, -4.8)
	var bij := Vector3(4.2, 5.4, 4.6)
	match doet:
		"voelt": ver = Vector3(9.4 + k * 1.4, 5.0 + k * 1.8, -4.6 + k * 1.0); bij = Vector3(4.2, 5.2, 4.8)
		"tikt": bij = Vector3(2.4, 15.0, 7.0) if k else Vector3(3.4, 13.4, 9.8)
		"legt": ver = Vector3(7.0 + k * 1.2, 3.0 - k * 1.2, -2.8); bij = Vector3(6.6 + k * 1.2, 3.8 - k * 1.2, 3.0)
		"lacht": ver = Vector3(4.0, 3.4, -4.4); bij = Vector3(4.4, 4.4 + k * 0.8, 3.4)
		"geeft": ver = Vector3(7.4 + k, 4.0, -3.4); bij = Vector3(7.4 + k, 4.0, 3.4)
		"houdt": ver = Vector3(5.0 + k * 0.6, 12.4 - k * 1.0, -7.2); bij = Vector3(4.0, 9.0 - k * 0.6, 7.4)
		"draagt": ver = Vector3(2.4, 8.0, -5.6); bij = Vector3(2.6, 7.4, 5.4)
		_:
			if arm == 1: ver = Vector3(8.8, 6.6, -5.0)
			elif arm > 1: ver = Vector3(2.6, 11.4, -8.6 + (arm - 2) * 2.0)
			elif schrik: ver = Vector3(4.6, 9.0, -6.6); bij = Vector3(4.6, 8.4, 6.8)
			elif p["mond"] == 3: ver = Vector3(5.6, 4.6, -5.2); bij = Vector3(5.0, 5.0, 4.8)
			elif p["mond"] == 1: ver = Vector3(4.6, 5.4 + hy * 0.4, -6.0); bij = Vector3(4.4, 5.0 + hy * 0.4, 6.0)
			elif zit: ver = Vector3(4.6, 3.8, -4.2); bij = Vector3(4.8, 4.4, 4.0)
			elif stap > 0: ver = Vector3(5.6 if stap == 2 else 4.6, 4.2, -5.0); bij = Vector3(5.6 if stap == 1 else 4.2, 5.4, 4.8)      # hij voelt bij elke stap
	if arm > 1 and p.get("steiger", 0): bij = Vector3(2.4, 11.2, 8.4 - (arm - 2) * 1.6)
	_arm(Vector3(0.3, 5.8, -3.0), ver, "arm_ver", doet)
	_arm(Vector3(0.3, 5.8, 3.0), bij, "arm", doet)
	if doet in ["geeft", "legt"]: _wijs("bek", (ver + bij) * 0.5 + Vector3(2.4, 2.0 if doet == "geeft" else 0.0, 0))
	elif doet in ["houdt", "voelt"]: _wijs("bek", ver + Vector3(1.0, 1.0, 0))
	else: _T = kopT; _wijs("bek", Vector3(7.6, 0.4, 0))
	if doet == "tikt" and k:
		_T = kopT
		_wijs("wolk", Vector3(0.0, 12.4, 2.0))
		_ruim.append(_T * Vector3(4, 19, 0)); _ruim.append(_T * Vector3(0, 8, 14)); _ruim.append(_T * Vector3(0, 8, -12))
	_T = kopT

## Zijn lijf zonder armen en kop, staand en liggend (mol@slaap trekt er een nachthemd aan).
func _romp() -> void:
	_staf(Vector3(-3.4, -0.6, 0), Vector3(-6.4, 0.4 + (0.8 if p["staart"] == "l" else 0.0), 0), 0.9, 0.5, C["t"], "staart")
	_bol(Vector3(-0.2, 1.0, 0), Vector3(4.2, 4.2, 4.2), C["b"], "lijf")
	_bol(Vector3(0.0, 5.0, 0), Vector3(3.5, 3.8, 3.8), C["b"], "lijf", 3.0)
	_kleur(Vector3(4.0, 1.8, 0), Vector3(2.4, 3.8, 2.7), C["l"], "lijf")
	_wijs("rug", Vector3(-4.2, 4.6, 0))

func _romp_lig(adem: float) -> void: _bol(Vector3(-2.0, 3.4 + adem * 0.5, 0), Vector3(5.8, 3.8 + adem, 5.0), C["b"], "lijf")

## Een korte arm met een brede hand, de palm naar buiten, en drie lichte nagels.
func _arm(s: Vector3, h: Vector3, g: String, _doet := "") -> void:
	var r := (h - s).normalized()
	_staf(s, h - r * 0.8, 1.7, 1.5, C["b"], g)
	var dwars := Vector3(0, 0, 1) if absf(r.z) < 0.8 else Vector3(1, 0, 0)
	dwars = (dwars - r * dwars.dot(r)).normalized()
	var m := h + r * 1.1
	_blad(m, r, dwars, Vector3(2.3, 2.7, 1.5), C["t"], g, 0.5)
	for i: float in [-1.0, 0.0, 1.0]:
		var a := m + r * 1.7 + dwars * i * 1.6
		_staf(a, a + r * 0.9 + dwars * i * 0.3, 0.62, 0.45, C["n"], g)

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0, 3.6, 0), Vector3(5.0, 5.0, 5.5), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.6, 1.8, kant * 2.6), Vector3(3.6, 3.0, 3.2), C["b"], "kop", 1.2)
	_kleur(Vector3(5.4, 2.6, 0), Vector3(3.8, 3.6, 5.6), C["l"], "kop")
	_staf(Vector3(2.8, 1.6, 0), Vector3(7.8, 2.3, 0), 2.7, 1.5, C["l"], "kop", 1.6)
	if p["mond"] == 3: _bol(Vector3(5.2, -0.6, 0), Vector3(2.0, 1.4, 1.7), C["l"], "kop", 0.8)
	_bol(Vector3(9.3, 3.0, 0), Vector3(1.45, 1.4, 1.65), C["e"], "neus")
	_wijs("oog_ver", Vector3(4.6, 4.0, -3.1))
	_wijs("oog", Vector3(4.6, 4.0, 3.1))
	_wijs("glans", Vector3(10.2, 4.0, 0.0))
	_wijs("mond", Vector3(6.6, -0.5, 0.6))
	_T = t * _stelsel(Vector3(-0.8, 7.2, 0), -0.16)
	_helmT = _T
	_wijs("kop", Vector3(1.6, 0.0, 0))
	_helm()
	_T = t

func _helm() -> void:
	_bol(Vector3(0, 0.0, 0), Vector3(5.0, 4.9, 5.3), B[3], "helm")
	_bus(Vector3(0.2, 0.0, 0), 0.55, 5.6, 5.5, B[4], "helm", 0.4)
	_kleur(Vector3(0, 0.7, 0), Vector3(5.6, 0.6, 5.8), B[2], "helm")
	_kleur(Vector3(0, 4, 0), Vector3(9, 3.0, 1.0), B[2], "helm")                                             # een ribbel over het midden
	_kleur(Vector3(2.4, 3.2, 3.2), Vector3(1.8, 1.3, 1.5), B[5], "helm", Vector3(0.45, 0, -0.35))               # de deuk: een vouw, met een licht randje eronder
	_kleur(Vector3(2.9, 2.0, 3.4), Vector3(1.5, 0.5, 1.5), B[1], "helm", Vector3(0.45, 0, -0.35))

## De jute zak op zijn rug, bol van de stenen.
func _zak(L: Transform3D, k: int) -> void:
	_T = L * _stelsel(Vector3(-6.0, 5.4 + k * 0.5, 0), 0.10)
	_bol(Vector3(-0.6, 0.0, 0), Vector3(5.0, 6.2, 6.2), ZAK, "zak")
	_staf(Vector3(1.0, 5.6, 0), Vector3(2.0, 8.0, 0), 1.6, 2.6, ZAK, "zak", 1.2)
	_kleur(Vector3(1.2, 6.1, 0), Vector3(3.4, 0.7, 3.4), Palet.HOUT[4], "zak")
	for q in [[-2.0, 1.0, 5.4, 1.7], [-1.0, -3.0, 5.0, 1.5], [1.4, -0.4, 5.6, 1.3], [-4.4, -1.0, 3.4, 1.6]]: _bol(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], ZAK, "zak", 1.0)
	_kleur(Vector3(-1.6, -4.6, 4.2), Vector3(1.6, 1.2, 1.8), ZAK_D, "zak")

func _ligt() -> void:
	var adem := 0.6 if p.get("adem", 0) else 0.0
	_T = _stelsel(Vector3(-2.0, 0, 0))
	_romp_lig(adem)
	_bol(Vector3(-7.6, 1.4, 2.4), Vector3(1.8, 1.7, 2.0), C["t"], "voet1")
	_wijs("rug", Vector3(-2, 7.2, 0))
	_arm(Vector3(2.4, 2.6, 3.0), Vector3(7.0, 1.7, 5.0), "arm")
	_kop(_stelsel(Vector3(3.4, 0.9 + adem * 0.3, 0), 0.08, 0.40, 0.06))
	_wijs("bek", Vector3(7.6, 0.4, 0))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#2A2438"), "x": Color("#6B6484"), "m": Color("#4A3F5A"), "r": MOND, "t": TONG, "w": Color("#FFFDF6"), "g": Color("#FFD9DC"), "p": Color("#E3A3B5"), "a": AARDE, "A": AARDE.lightened(0.25)}
	var oog: Array = {1: [[".XXX.", "X...X"], [".XX.", "X..X"]], 2: [["..XXX", "XXX.."], ["XX..", "..XX"]], 3: [["X...X", ".XXX."], ["X..X", ".XX."]],
		4: [["XXXX", "XwXX", "XXXX", "XXXX"], ["XXX", "XwX", "XXX", "XXX"]]}.get(int(p["oog"]), [[".XX.", "XXwX"], [".X.", "XXX"]])
	_erop(img, z, "oog", oog[0], K, o, spiegel)
	_erop(img, z, "oog_ver", oog[1], K, o, spiegel)
	_erop(img, z, "glans", ["g"], K, o, spiegel)
	_erop(img, z, "mond", {1: ["m..m", ".mm."], 2: [".mm.", "m..m"], 3: ["rrr", "rtr"]}.get(int(p["mond"]), ["m..", ".mm"]), K, o, spiegel)
	if _punt.has("wolk"): _erop(img, z, "wolk", ["....AA......A....", "..AAaaA..a.AaA...", ".AaaaaAa..AaaaA..", "A.aaa.a....aaa.a.", "...a...a..a...a..", ".a..........a..a."], K, o, spiegel, Vector2i.ZERO, true)
