# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het perron, zoals je het in de praatlijn ziet: dezelfde bouwstenen als plekken/station, iets naar rechts en veel hoger, zodat de trein boven staat en er
## vooraan ruimte is voor jou en de palen. Alleen de herfst. Breder en hoger dan een telefoon: een tablet en een lang scherm zien meer.
const X := 40                       ## het midden van het spoor
const BREED := 405
const HOOG := 452

func bouw() -> void:
	maat(BREED, HOOG, O)
	lucht("ochtend", 170, {"zon": Vector2i(300, 60)})
	wolk(250, 40, 40, 3)
	wolk(330, 26, 26, 5)
	verte("heuvels/ver", 160, 40, {"nevel": 0.25, "zaad": 6})
	verte("heuvels/velden", 166, 26, {"zaad": 3, "schuif": 30, "nevel": 0.1})
	verte("bos", 170, 12, {"zaad": 8, "schuif": 40})
	grond("gras", 165, {"golf": 2.0})
	_heuvel()
	var bed := vak(X - 12, -3, X + 11.5, 260)
	vlak(bed, "eigen/spoor")
	verhoog(bed, -6, 0.0, {"zij": "steen/blok"})
	vlak(vak(-20, -40, X - 12, 80), "eigen/perron")
	vlak(vak(X + 11.5, -2, 230, 74), "eigen/perron")
	vlak(vak(X + 11.5, -2, X + 15, 74), "steen/tegel", {"kleur": Palet.WITHOUT[0]})
	vlak(vak(X + 11.5, 71, 230, 74.5), "steen/tegel", {"kleur": Palet.ROTS[1]})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 260, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein", "boterbloem", "klaproos"], overal(), 40, {"op": ["gras"], "groep": 4})
	# de storm is net voorbij: plassen, en blad op hoopjes
	for q in [[86, 116, 9, 6], [128, 92, 7, 4], [54, 150, 8, 5], [128, 160, 10, 6]]: water(ovaal(q[0], q[1], q[2], q[3]).ruw(1.6), {"diep": 2, "oever": "aarde/pad", "oeverbreed": 1.4})
	zet("bladerhoop", 20, 96, {"p": {"maat": 0.8, "zaad": 2}, "los": false})
	zet("pompoenhoop", 12, 74, {"p": {"maat": 0.7}, "los": false})
	zet("bladerhoop", 146, 88, {"p": {"maat": 0.7, "zaad": 5}, "los": false})
	zet("stationshuis", 8, 40, {"d": -60, "los": false})
	zet("klokplaat", 12, 40, {"y": 36, "ver": false, "d": -40, "los": false, "schaduw": false})
	zet("tunnelmond", X, -2, {"los": false})
	for q in [["struik", 48, -17, 0.55, 5], ["struik", 58, -9, 0.4, 2]]:
		zet(q[0], q[1], q[2], {"p": {"zaad": q[4], "maat": q[3]}, "los": false, "d": -24})

const O := Vector2i(67 + 165, 122)

func _heuvel() -> void:
	var m = load(map + "/modellen.gd")
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			var i := _i(x, z)
			var hoog_: float = m.heuvel(x, z)
			if _mt[i] < 0:
				if hoog_ < 18.0: continue
				_mt[i] = _stof("gras")
				_zy[i] = _stof("aarde")
			_hg[i] = roundi(hoog_)

func _texturen():
	return load("res://lijn/texturen.gd")
