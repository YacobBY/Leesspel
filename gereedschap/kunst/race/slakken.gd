# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## Haast en Vlug, de slakken van de race (spel/schermen/race): van opzij, ze kruipen naar rechts. Zelfde lijf, andere kleuren. Hun ogen zeggen alles:
## bij elk woord dat het oor hoort gaan ze een trede omhoog (oog0 tot oog4), in volle vaart waaien ze naar achteren.
const KL := {
	"haast": {"lijf": Color("#F7DDB0"), "zool": Color("#E9BE8E"), "huis": Color("#F2A08F"), "krul": Color("#C9605F"), "wang": Color("#F4A3AB")},
	"vlug": {"lijf": Color("#DCE6B4"), "zool": Color("#B9CB8E"), "huis": Color("#9DB4E4"), "krul": Color("#5F78B8"), "wang": Color("#F1B7A0")}}
const DOET := {
	"haast": ["kruip0", "kruip1", "kruip2", "kruip3", "oog1", "oog2", "oog3", "oog4", "vaart0", "vaart1", "kijk", "knijp", "huis", "plat0", "plat1", "hap0", "hap1", "tenen", "slaap", "blij0", "blij1", "praat0", "praat1"],
	"vlug": ["kruip0", "kruip1", "kruip2", "kruip3", "hap0", "hap1", "gaap", "blij0", "blij1", "praat0", "praat1", "slaap"]}

static func platen() -> Dictionary:
	var uit := {}
	for wie: String in DOET:
		var s = load("res://race/slakken.gd").new()
		s.kleur = wie
		for h: String in DOET[wie]: uit["%s/%s" % [wie, h]] = s.plaat(h, 0)
	return uit

func houding(_h: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0}

func vorm() -> void:
	C = KL[kleur].merged({"l": Color("#FFFDF6")})
	var nr := int(doet.right(1)) if doet.right(1).is_valid_int() else 0
	var h := doet.rstrip("0123456789")
	_lijf(-0.62)
	if h == "huis":
		_huis(Vector3(-1.5, 9.4, 0), 9.6, 0.1)
		_bol(Vector3(6.6, 3.6, 0), Vector3(2.6, 3.4, 5.0), C["lijf"], "kop")
		_kleur(Vector3(8.6, 3.2, 0), Vector3(2.4, 1.9, 3.2), Color("#8C6256"), "kop")
		return
	if h == "plat":
		_bol(Vector3(-2.0 - nr, 3.2, 0), Vector3(12.5, 3.2, 7.4), C["huis"], "huis")
		_krul(Vector3(-2.0 - nr, 3.2, 0), 12.0, 3.2, 7.4)
		_staf(Vector3(-17.0, 0.8, 0), Vector3(17.0 + nr, 0.8, 0), 0.9, 1.5, C["zool"], "kop", 1.0)
		_kop(Vector3(18.5 + nr, 2.6, 0), 3.0, 3.4, [Vector3(1.6, 3.4, 3.2), Vector3(1.6, 3.4, -3.2)], "open")
		return
	var u: float = [0.0, 1.0, 2.0, 1.0][nr] if h == "kruip" else 0.0          # de golf door zijn zool: lang, kort, lang
	var bol: float = [0.0, 0.8, 0.2, -0.3][nr] if h == "kruip" else 0.0
	var hop := 2.4 * nr if h == "blij" else 0.0
	var neig := 0.0                                                       # het huis achterover
	var kop := Vector3(12.6 + u, 7.6, 0)
	var ogen := [Vector3(1.0, 8.6, 2.5), Vector3(1.8, 8.6, -2.5)]
	var kijkt := "open"
	match h:
		"oog": ogen = [Vector3(1.0 + 0.3 * nr, 8.6 + 1.7 * nr, 2.7), Vector3(1.9 + 0.3 * nr, 8.8 + 1.7 * nr, -2.7)]; kop.y += 0.35 * nr
		"vaart": neig = 0.32; kop = Vector3(16.4 + nr, 5.6, 0); ogen = [Vector3(-5.0, 4.4 + nr, 3.0), Vector3(-4.6, 6.2 - nr, -2.6)]; kijkt = "groot"
		"kijk": kop += Vector3(-1.2, 1.6, 0); ogen = [Vector3(-1.6, 9.6, 2.6), Vector3(-0.6, 10.0, -2.6)]
		"knijp": kijkt = "dicht"; ogen = [Vector3(1.4, 6.6, 2.5), Vector3(2.2, 6.6, -2.5)]
		"tenen": kop.y += 1.2; ogen = [Vector3(1.8, 6.0, 2.6), Vector3(2.6, 6.0, -2.6)]; hop = 2.6
		"slaap": kop = Vector3(13.4, 3.4, 0); ogen = [Vector3(3.4, 2.2, 3.0), Vector3(3.6, 3.0, -2.4)]; kijkt = "dicht"
		"blij": kijkt = "blij"; ogen = [Vector3(0.2, 9.8, 2.8), Vector3(1.8, 9.8, -2.8)]; kop.y += 0.8
		"praat": kop.y += 0.6 * nr
		"hap": kop = Vector3(14.0, 4.4 - 1.2 * nr, 0); ogen = [Vector3(1.6, 7.0, 2.6), Vector3(2.4, 7.0, -2.6)]; kijkt = "blij" if nr else "open"
		"gaap": kop += Vector3(-0.8, 1.2, 0); kijkt = "dicht"
	# de zool: laag en lang, met een punt achteraan
	var rek := 2.0 if h == "vaart" else 0.0
	_staf(Vector3(-16.0 - rek + u * 1.2, 0.7, 0), Vector3(-6.0, 1.5, 0), 0.6, 2.5, C["zool"], "kop", 1.6)
	_staf(Vector3(-6.0, 1.7 + bol + hop * 0.6, 0), Vector3(3.0, 1.7 + bol * 0.4 + hop, 0), 2.6, 2.9, C["lijf"], "kop", 2.0)
	_staf(Vector3(3.0, 1.7 + hop, 0), Vector3(kop.x - 3.4, 2.4 + hop * 0.6, 0), 2.9, 2.7, C["lijf"], "kop", 2.0)
	_staf(Vector3(kop.x - 3.6, 2.6 + hop * 0.4, 0), kop - Vector3(0.6, 1.0, 0), 2.7, 3.0, C["lijf"], "kop", 2.0)
	if h == "tenen": for x: float in [-9.0, -3.0, 3.0, 8.0]: _staf(Vector3(x, 3.4, 1.6), Vector3(x + 0.8, 0.6, 1.8), 1.3, 0.9, C["zool"], "teen%d" % int(x))
	_huis(Vector3(-3.6 - rek * 0.6 + u * 0.3, 12.0 + bol * 0.5 + hop, 0), 9.6, 0.1 + neig)
	_kop(kop, 3.9, 3.8, ogen, kijkt, {"praat": nr * 2, "gaap": 3, "hap": 1 + nr, "blij": 1, "vaart": 1}.get(h, 0))

## Het huis, met de krul erop.
func _huis(m: Vector3, r: float, helt: float) -> void:
	_deel(m, -helt)
	_bol(Vector3.ZERO, Vector3(r, r * 0.97, r * 0.62), C["huis"], "huis")
	_bol(Vector3(r * 0.42, -r * 0.56, 0), Vector3(r * 0.62, r * 0.46, r * 0.60), C["huis"], "huis", 1.4)
	_krul(Vector3.ZERO, r * 0.96, r * 0.93, r * 0.62)
	_terug()

func _krul(m: Vector3, rx: float, ry: float, rz: float) -> void:
	for i in 110:
		var t := i / 109.0
		var a := t * TAU * 2.1 + 2.6
		var q := Vector2(cos(a) * (0.05 + 0.93 * t), sin(a) * (0.05 + 0.93 * t))
		var z := sqrt(maxf(0.0, 1.0 - q.length_squared()))
		_kleur(m + Vector3(q.x * rx, q.y * ry, z * rz), Vector3.ONE * (0.55 + 0.35 * t), C["krul"], "huis")

## `ogen` = waar de twee ogen zitten vanaf de kop [dichtbij, ver]; `mond` 0 lach, 1 blij open, 2 praat, 3 gaapt.
func _kop(m: Vector3, rx: float, ry: float, ogen: Array, kijkt: String, mond := 0) -> void:
	_deel(m, 0.0, 0.92)
	_bol(Vector3.ZERO, Vector3(rx, ry, rx), C["lijf"], "kop", 1.4)
	for i in 2:
		var o: Vector3 = ogen[i]
		var s := 1.0 if i == 0 else -1.0
		_staf(Vector3(0.2, ry * 0.6, s * 1.9), o - Vector3(0, 1.2, 0), 1.0, 0.85, C["lijf"], "steel%d" % i)
		_bol(o, Vector3.ONE * 2.7, C["l"] if kijkt in ["open", "groot"] else C["lijf"], "oog%d" % i)
		var pupil: Array = {"open": [".XX.", "XXoX", "XXXX", "XXXX", ".XX."], "groot": ["XX", "XX"], "dicht": ["X...X", ".XXX."], "blij": [".XXX.", "X...X"]}[kijkt]
		_stip(o + Vector3(2.5, -0.1, 0.35), pupil)
	var k := {"m": Color("#A06A52"), "r": Color("#8C4650"), "t": Color("#EE93A0"), "p": C["wang"]}
	_stip(Vector3(rx, -0.7, 0.2), [["m...m", ".mmm."], ["mmmmm", "mrrrm", ".mtm."], [".mmm.", "mrrrm", "mrtrm", ".mmm."], [".mmm.", "mrrrm", "mrrrm", "mrrrm", "mrttm", ".mmm."]][mond], k)
	_stip(Vector3(rx * 0.7, -0.5, rx * 0.8), ["ppp", "ppp"], k)
	_terug()
