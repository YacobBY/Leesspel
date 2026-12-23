# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://lijn/boomhut.gd"
## Het decor van de praatlijn na de storm: dezelfde uitsnede, einder, tak en voet van de palen als lijn/boomhut.gd, dus het spelletje blijft kloppen. Nieuw is de
## hoek van het dek waar jij staat: geen touwleuning meer, maar de kast vol gaatjes onder de gestreepte paraplu. Alleen de herfst.
## onderdelen/lijn.gd bakt dit als het in achter() voor "boomhut" dit script neemt in plaats van res://lijn/boomhut.gd.
const Nieuw := preload("res://plekken/boomhut_lijn/modellen.gd")

func bouw() -> void:
	maat(BREED, HOOG, O)
	_eigen_modellen = _tabel_eigen().merged({"tak": tak, "lijnkast": Nieuw.kast, "lijndraden": Nieuw.draden, "lijnparaplu": Nieuw.paraplu, "lijnlamp": Nieuw.lantaarn, "stok": stok}, true)
	_uitzicht()
	grond("eigen/dek", 0, {"zij": "planken/donker", "zaad": 3})
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			if not dek(x, z): _mt[_i(x, z)] = -1
	na_grond(_onderkant)
	# links: de kast, met de paraplu erboven
	var k := {"los": false, "blok": false, "schaduw": false}
	zet("lijnkast", -18, 0, k.merged({"d": -40, "schaduw": true}, true))
	zet("lijndraden", -18, 0, k.merged({"d": 20}))
	zet("stok", -12, 6, k.merged({"y": 32, "d": -60}))
	zet("lijnparaplu", -12, 6, k.merged({"y": 66, "d": 60}))
	var l := voxel(92, 283)
	zet("lijnlamp", l.x, l.y, k.merged({"y": 0, "d": 200}))
	# rechts de boom van Tjilp met zijn tak
	zet("buurboom", 60, -92, {"p": {"van": -70, "tot": 200}, "los": false, "blok": false, "schaduw": false})
	zet("tak", 60, -92, {"los": false, "blok": false, "schaduw": false, "d": 4})
	zet("blad_boven", 60, -92, {"p": {"zaad": 3, "bollen": [[10, 92, -8, 12], [-6, 104, 6, 12], [-24, 104, 20, 7], [16, 80, -2, 8], [-12, 120, 10, 14], [8, 132, -4, 15], [-30, 126, 28, 9]]}, "los": false, "blok": false, "schaduw": false, "d": 8})

static func stok(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 1, 40, 1, Palet.HOUT[1])
	return v
