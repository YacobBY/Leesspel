# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mol.gd"
## Stoer als schemerlamp: een grote lampenkap van stof met franje, tot op zijn voeten, en zijn helm er bovenop. Dit is `mol` met de kap erbij in de
## vorm gebouwd, zodat er een hand onderuit kan komen: tikt en voelt (die hand), knikt, schudt, praat (de kap wipt), schrik (hij springt op), loop
## (schuifelen) en ademA/B. Wie liever `mol` met de dracht `kap` gebruikt krijgt van kern/mol_dracht.gd hetzelfde beeld, zonder die hand.
const Afl6 := preload("res://tas/afl6.gd")
const K: Array = Afl6.KAP
const R: Array = Afl6.KAP_RAND

const GLOED := [Color("#FFF9D2"), Color("#FFF3B4"), Color("#FFEDA0"), Color("#FBE394"), Color("#F9DD94"), Color("#F6D894")]

var ruim := 1.0                       ## los over `mol` heen moet hij iets wijder zijn
var licht := false                    ## met jouw lantaarn eronder: de kap gloeit

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"].merge({"ademA": _h({"adem": 0}), "ademB": _h({"adem": 1})})
	return g

func model() -> void:
	super()
	var doet := str(p.get("doet", ""))
	var k := int(p.get("k", 0))
	var houd := ["voet-1", "voet1"]
	if doet == "tikt": houd.append("arm")
	if doet == "voelt" or int(p.get("poot", 0)) > 0: houd.append("arm_ver")
	_vorm = _vorm.filter(func(q): return q["g"] in houd)
	_vlek = _vlek.filter(func(q): return q[3] in houd)
	_ruim = []
	_punt.erase("wolk")
	var schrik: bool = int(p["oog"]) == 4
	var op := 0.35 * float(p.get("adem", 0)) + float(p.get("hop", 0)) * 0.6 + (2.6 if schrik else 0.0) + (0.7 if p["mond"] == 3 and not schrik else 0.0)
	var stap := int(p["stap"])
	var zij := 0.06 if stap == 1 else (-0.06 if stap == 2 else 0.0)
	var knik := 0.0
	if doet == "knikt": knik = 0.02 if k == 0 else 0.20
	if doet == "schudt": zij = 0.12 if k == 0 else -0.12
	if p["mond"] == 2: knik = 0.10
	if doet == "lacht": zij = 0.07 if k == 0 else -0.05
	if p["zit"] or p["lig"]: op -= 1.4
	var wijd := ruim + 0.045 * float(p.get("adem", 0))
	var T := _stelsel(Vector3(0.6 + hx * 0.4, 2.4 + op, 0), knik, 0.0, zij)
	_T = T
	kap(wijd)
	_T = T * _stelsel(Vector3(0, 15.0, 0), -0.10, 0.40, 0.03)
	_helmT = _T
	_wijs("kop", Vector3(1.6, 0.0, 0))
	_helm()
	_T = T
	for n in ["oog", "oog_ver", "glans", "mond"]: _wijs(n, Vector3(0, 6, 0))
	_wijs("rug", Vector3(-7, 8, 0))
	if not _punt.has("bek") or not doet in ["voelt"]: _wijs("bek", Vector3(9, 3, 0))
	if schrik or p["mond"] == 3:                                 # zijn snuit piept eronderuit
		_T = _stelsel(Vector3(1.0, 1.6 + op * 0.3, 0), -0.1, 0.40)
		_staf(Vector3(4, 1.6, 0), Vector3(9.6, 2.0, 0), 2.6, 1.6, C["l"], "snuit")
		_bol(Vector3(11.0, 2.6, 0), Vector3(1.45, 1.4, 1.65), C["e"], "neus")

## De kap: smal van boven, wijd van onderen; de plooien zijn strepen verf, de franje losse draadjes.
func kap(wijd := 1.0) -> void:
	var r := func(y: float) -> float: return lerpf(9.6 * wijd, 4.6, pow(clampf((y - 0.6) / 14.4, 0.0, 1.0), 0.8))
	for i in 6:
		var a := 0.6 + i * 2.4
		_bus(Vector3(0, a + 1.2, 0), 1.35, r.call(a), r.call(a + 2.4), GLOED[i] if licht else K[1], "kop", 0.1)
	for i in 16:
		var h := TAU * (i + 0.5) / 16.0
		for j in 6:
			var y := 1.4 + j * 2.4
			_kleur(Vector3(cos(h) * r.call(y), y, sin(h) * r.call(y)), Vector3(0.9, 1.5, 0.34 + 0.02 * (6 - j)), K[2] if not licht else (GLOED[j] as Color).lerp(K[2], 0.55), "kop", Vector3(0, -h, 0))
	_bus(Vector3(0, 0.9, 0), 0.8, 10.0 * wijd, 9.6 * wijd, R[1], "rand", 0.3)
	for i in 12:
		var h := TAU * i / 12.0
		_kleur(Vector3(cos(h) * 10.0, 1.0, sin(h) * 10.0), Vector3.ONE * 0.62, K[0], "rand")
	for i in 30:
		var h := TAU * i / 30.0
		var v := Vector3(cos(h), 0, sin(h)) * 9.5 * wijd
		_staf(v + Vector3(0, 0.4, 0), v * 1.03 + Vector3(0, -1.3 - 0.4 * (i % 2), 0), 0.62, 0.5, R[2], "franje")
	_bus(Vector3(0, 15.0, 0), 0.4, 4.9, 4.9, R[1], "top", 0.2)

func _gezicht(_img: Image, _z: Dictionary, _o: Vector2i, _spiegel: bool) -> void: pass
