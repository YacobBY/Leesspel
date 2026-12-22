# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kermis in aflevering 3: de duizend lampjes van aflevering 2 hangen er nog, en als het hier altijd blijft sneeuwen (dal.sneeuw = tent) ligt er in elk
## jaargetijde een dik pak op de rode tent, met een eigen wolk erboven.
const N := preload("res://erbij3/_modellen.gd")
const Oud := preload("res://erbij/kermis.gd")
const Kermis := preload("res://plekken/kermis/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const S: Array = Palet.SNEEUW
const LEVEND := ["sneeuwtent", "sneeuwwolk", "feestlampjes"]
const TENT := ["en", "sneeuw_buiten", ["dal", "sneeuw", "tent"]]

static func tabel() -> Dictionary: return {"sneeuwtent": sneeuwtent, "sneeuwwolk": N.sneeuwwolk, "feestlampjes": Oud.feestlampjes}

static func bouw(e) -> void:
	e.ding("feestlampjes", [["feestlampjes3#0", "feestlampjes", {"beeld": 0}], ["feestlampjes3#1", "feestlampjes", {"beeld": 1}]], 21, 63, {"lus": 2, "ms": 520, "d": 60, "schaduw": false, "gloed": true})
	e.ding("sneeuwplek", [["sneeuwtent", "sneeuwtent", {}]], 22, -12, {"atlas": "dal3", "d": 0.5, "schaduw": false, "als": TENT})
	var l: Array = []
	for i in 3: l.append(["sneeuwwolk_tent#%d" % i, "sneeuwwolk", {"beeld": i, "b": 46, "val": 58}])
	e.ding("sneeuwwolk", l, 14, -10, {"atlas": "dal3", "y": 50, "d": 6, "lus": 3, "ms": 420, "schaduw": false, "als": TENT})

static func gegevens() -> Dictionary:
	return {"staan_blijft": {"gast": [75, 83, 3], "gast2": [74, 54, 3]}, "niet_samen": ["sneeuwplek", "sneeuwwolk", "feestlampjes"], "grapjes": [
		{"id": "tent", "ding": "tentdeur", "vlak": [176, 58, 64, 92], "geluid": "trommel", "zin": "Hier komt de sterke reus! Met een sjaal om.",
			"doet": [{"beeld": "tentdeur#1", "ms": 700}, {"beeld": "tentdeur#2", "ms": 500}, {"beeld": "tentdeur#3", "ms": 800}, {"geluid": "piep"}, {"beeld": "tentdeur#4", "ms": 700}, {"geluid": "toeter"}, {"beeld": "tentdeur#5", "ms": 600},
				{"beeld": "tentdeur#6", "ms": 260}, {"beeld": "tentdeur#5", "ms": 500}, {"deeltjes": "ster"}, {"beeld": "tentdeur#7", "ms": 900}, {"beeld": "tentdeur#1", "ms": 200}, {"beeld": "tentdeur#0", "ms": 100}]}]}

const STANDEN := [
	{"naam": "Schildje zoekt de markt", "kleur": "goud", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["schildpad", "gast"]]},
	{"naam": "winter: Vries woont in de tent", "jaar": "winter", "met": ["sneeuwplek", "sneeuwwolk"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["schildpad", "gast"], ["pinguin", "gast2"]]},
	{"naam": "avond", "jaar": "winter", "avond": true, "met": ["sneeuwplek", "sneeuwwolk"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast2"]]},
	{"naam": "ook in de lente", "jaar": "lente", "weg": ["feestlampjes"], "met": ["sneeuwplek", "sneeuwwolk"], "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast2"]]},
	{"naam": "en in de zomer", "jaar": "", "weg": ["feestlampjes"], "met": ["sneeuwplek", "sneeuwwolk"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["pinguin", "gast2"]]}]

## Het pak sneeuw op de rode tent: over het hele dak, met een golvende rand en pegels langs de schulprand. Alleen de sneeuw, dus het past op elke tent.
static func sneeuwtent(_p := {}) -> Art.Plaat:
	var v: Array = Kermis.tent({})
	var oud := Art.bak(v, false)
	var top := {}
	for q in v:
		var s := Vector2i(q["x"], q["z"])
		if q["y"] > top.get(s, -99): top[s] = q["y"]
	var R := Kermis.TENT_R
	for s: Vector2i in top:
		var d := Vector2(s).length()
		if d < 2.4: continue
		var a := Vector2(s).angle()
		var rand := R * (0.36 + 0.24 * absf(sin(a * 4.0 + 0.4)) + 0.14 * Ruis.vlek(a * 9.0 + 40.0, 2.0, 3.4, 6))
		if d < rand: Vorm.bx(v, s.x, top[s] + 1, s.y, 1, 2, 1, S[0])
		elif d < rand + 1.4: Vorm.bx(v, s.x, top[s] + 1, s.y, 1, 1, 1, S[1])
		elif d > R - 3.4 and d <= R + 0.4 and Ruis.vlek(a * 14.0 + 60.0, 5.0, 2.6, 7) > 0.34: Vorm.bx(v, s.x, top[s] + 1, s.y, 1, 1, 1, S[0])
		elif d > R + 0.4 and d < R + 1.8 and cos(a) + sin(a) > -0.3:                       # op de rand, met pegels
			if Ruis.vlek(a * 14.0 + 60.0, 5.0, 2.6, 7) > 0.34: Vorm.bx(v, s.x, Kermis.TENT_H + 1, s.y, 1, 1, 1, S[0])
			if Ruis.heel(s.x, s.y, 8) % 4 == 0: for i in 3 + Ruis.heel(s.x, s.y, 9) % 5: Vorm.bx(v, s.x + signi(maxi(0, s.x)), Kermis.TENT_H - 3 - i, s.y + signi(maxi(0, s.y)), 1, 1, 1, S[1] if i < 2 else Palet.WATER[0])
	return N.verschil(oud, Art.bak(v, false))
