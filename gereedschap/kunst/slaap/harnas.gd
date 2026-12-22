# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het stuk in het kasteel: het harnas veegt met de bezem (harnas_veegt#0..3), of de bezem veegt met het harnas (bezem_veegt#0..3). Het harnas zelf is dat
## van plekken/ruine/modellen.gd, met de kikker erin; zelfde voetpunt en zelfde draai als ruine/harnas.
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const STAAL := [Color("#EEF1F6"), Color("#CFD7E4"), Color("#A9B5CB")]

static func alle() -> Dictionary:
	var ruine = load("res://plekken/ruine/modellen.gd")
	var uit := {}
	for k in 4:
		uit["harnas_veegt#%d" % k] = _bak(_veegt(ruine.harnas({"beeld": 3 if k in [0, 2] else 2}), k))
		uit["bezem_veegt#%d" % k] = _bak(_geveegd(ruine.harnas({"beeld": 3}), k))
	return uit

static func _bak(v: Array) -> Art.Plaat:
	for i in 3: v = Art.kwartslag(v)
	return Art.bak(v)

## [de sokkel, het harnas zonder bezem]
static func _los(v: Array) -> Array:
	var voet: Array = []
	var lijf: Array = []
	for q in v:
		if q["y"] <= 0: voet.append(q)
		elif q["k"] == Palet.HOUT[3] or q["y"] >= 29 and q["z"] >= 4 and q["x"] >= 1: continue
		else: lijf.append(q)
	return [voet, lijf]

## Een bezem van zijn kop (op de grond) naar het eind van zijn steel.
static func _bezem(v: Array, kop: Vector3, eind: Vector3) -> void:
	var r := (eind - kop).normalized()
	_steel(v, kop + r * 6.0, eind, Palet.HOUT[3])
	var dwars := Vector3(0, 0, 1)
	for i in 7:
		for j in 6:
			var p := kop + r * float(j) + dwars * (i - 3) * (1.35 - j * 0.12)
			Vorm.bx(v, roundi(p.x), maxi(1, roundi(p.y)), roundi(p.z), 2, 1, 1, Palet.GEEL[1 if (i + j) % 3 else 3])
	for i in range(-3, 4):
		var p := kop + r * 6.0 + dwars * i
		Vorm.bx(v, roundi(p.x), roundi(p.y), roundi(p.z), 2, 2, 1, Palet.ROOD[2])

## Een voxel dik, net als in de hand van het harnas dat stilstaat.
static func _steel(v: Array, a: Vector3, b: Vector3, k: Color) -> void:
	var n := ceili(a.distance_to(b) * 1.5)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		Vorm.bx(v, roundi(p.x), roundi(p.y), roundi(p.z), 1, 1, 1, k)

static func _veegt(v: Array, k: int) -> Array:
	var d := _los(v)
	var zij: float = [-9.0, 0.0, 9.0, 0.0][k]
	var uit: Array = d[0]
	for q in d[1]:                                          # hij leunt mee: hoe hoger, hoe verder
		if absi(int(q["z"])) >= 6 and q["y"] < 16: continue  # zijn armen hangen niet meer
		var hoog := clampf((q["y"] - 8) / 20.0, 0.0, 1.0)
		uit.append(q.merged({"x": q["x"] + roundi(hoog * 2.0), "z": q["z"] + roundi(hoog * zij * 0.2)}, true))
	var kop := Vector3(13, 1, zij)
	var eind := Vector3(3, 25, zij * -0.3 + 2.0)
	_bezem(uit, kop, eind)
	for s: float in [-1.0, 1.0]:                            # twee handen aan de steel
		var hand := kop.lerp(eind, 0.56 - s * 0.08)
		Vorm.tak(uit, Vector3(2, 16, s * 6.0 + zij * 0.1), hand, 1.2, STAAL[1])
		Vorm.bx(uit, roundi(hand.x) - 1, roundi(hand.y) - 1, roundi(hand.z) - 1, 3, 3, 3, STAAL[2])
	return uit

static func _geveegd(v: Array, k: int) -> Array:
	var d := _los(v)
	var zij: float = [-0.42, 0.0, 0.42, 0.0][k]
	var hop: int = [0, 1, 0, 1][k]
	var uit: Array = d[0]
	for q in d[1]:                                          # het harnas hangt ondersteboven, met zijn pluim op de grond; het zwaait aan zijn voeten
		var diep: int = q["y"] - 1
		uit.append(q.merged({"x": q["x"] + 1 + roundi(diep * 0.34), "y": 33 + hop - diep, "z": -int(q["z"]) + roundi(diep * zij)}, true))
	for i in range(uit.size() - 1, -1, -1): if uit[i]["y"] < 0: uit.remove_at(i)
	# en de bezem staat er rechtop achter, op zijn eigen haren, met twee twijgen als armen
	var w: Array = []
	_bezem(w, Vector3(-5, 1, 0), Vector3(-5, 41, 0))
	for s: float in [-1.0, 1.0]: _steel(w, Vector3(-5, 28, 0), Vector3(0, 32, s * 3.0), Palet.HOUT[4])
	for q in w: uit.append(q.merged({"y": q["y"] + hop}, true))
	return uit
