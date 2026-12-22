# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/leeuw.gd"
## Krul zonder rollen: op de lange slee waaien ze eruit, en dan heeft hij steil haar, in slierten langs zijn wangen en een pony tot op zijn ogen. Alleen voor
## de slee (slee/mee.gd bakt een paar houdingen, naar rechts gekeken); op de plekken loopt hij gewoon met zijn krulspelden rond.

const STANDJES := ["zit", "juichA", "juichB", "schrikA", "schrikB", "slaaptA", "slaaptB", "blijA", "blijB", "kijk"]

static func platen() -> Dictionary:
	var d = load("res://slee/krul_steil.gd").new()
	d.id = "leeuw"
	d.geg = d.gegevens()
	d.C = d.geg["kleuren"]
	var uit := {}
	for h: String in STANDJES: uit["krul/" + h] = d.plaat(h, 0)
	d.ankerpunten("rust")                                # laat de onderdelen los
	return uit

func _speld(_c: Vector3, _as: Vector3, _soort: String, _r := 1.5, _lang := 2.4) -> void: pass

func _kbol(c: Vector3, r: Vector3, k: Color, deel: String, o := {}) -> void:
	if not deel.begins_with("krul"): super(c, r, k, deel, o)

func _kop() -> void:
	super()
	var f: float = _s["pluis"]
	var n := 13
	for i in n:                                          # slierten van de scheiding naar beneden, om en om twee tinten; hoe verder opzij, hoe langer
		var a := lerpf(-2.0, 2.0, i / float(n - 1))
		var naam := "krul%dm" % i
		var k: Color = [C["m"], C["m3"], C["m2"]][i % 3]
		var x := -1.4 + 1.2 * cos(a)
		var boven := Vector3(x, 0.8 + cos(a * 0.62) * 6.0, sin(a * 0.62) * 5.6)
		var midden := Vector3(x + 0.4, 0.6 + cos(a) * 2.6, sin(a) * 7.4)
		var onder := Vector3(x + 0.8, -6.4 - absf(sin(a)) * 1.6 + 0.8 * float(i % 2), sin(a) * 7.0)
		if absf(a) < 0.9: continue
		_worst(_k(boven), _k(midden), 1.5 * f, 1.7, k, naam)
		_worst(_k(midden), _k(onder), 1.7, 1.0, k, naam)
	for i in 9:                                          # over zijn achterhoofd
		var z := lerpf(-5.6, 5.6, i / 8.0)
		_worst(_k(Vector3(-1.5, 6.6 - absf(z) * 0.25, z * 0.8)), _k(Vector3(-6.6, 3.0, z)), 1.7, 1.8, [C["m"], C["m2"]][i % 2], "krul%dm2" % i)
		_worst(_k(Vector3(-6.6, 3.0, z)), _k(Vector3(-6.0, -6.6, z * 1.05)), 1.8, 1.1, [C["m"], C["m2"]][i % 2], "krul%dm2" % i)
	for i in 7:                                          # de pony, recht afgeknipt
		var z := lerpf(-3.6, 3.6, i / 6.0)
		_worst(_k(Vector3(0.6, 6.6 - absf(z) * 0.2, z * 0.9)), _k(Vector3(4.7 - absf(z) * 0.28, 2.9 - 0.35 * float(i % 2), z * 1.05)), 1.1, 0.95, [C["m3"], C["m"]][i % 2], "krul%dp" % i)
