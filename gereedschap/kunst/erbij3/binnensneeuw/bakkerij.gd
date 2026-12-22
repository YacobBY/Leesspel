# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/bakkerij/plek.gd"
## De bakkerij onder de sneeuw. De oven is uit (hij staat hier altijd op oven_uit) en heeft een witte muts; het valt door de schoorsteen naar binnen.
## Door het raam en de deur is het gewoon herfst; de muren blijven schoon. bak.gd zet het jaargetijde op winter, dus sneeuw op spullen komt vanzelf.
const Pak := preload("res://erbij3/binnensneeuw/_pak.gd")

func _buiten(f: Callable) -> void:
	Jaar.nu = "herfst"
	Jaar.binnen = true
	f.call()
	Jaar.nu = "winter"
	Jaar.binnen = false
func lucht(soort = "dag", tot := 110, opties := {}) -> void: _buiten(func(): super.lucht(soort, tot, opties))
func wolk(x: int, y: int, breed: int, z := 1) -> void: _buiten(func(): super.wolk(x, y, breed, z))
func verte(naam: String, voet: int, hoog: int, opties := {}) -> void: _buiten(func(): super.verte(naam, voet, hoog, opties))
func _teken_muren() -> void:
	Jaar.binnen = true
	super()
	Jaar.binnen = false
func _wal(langs: String, x: float, z: float, lang: int, hoog: float, diep: float, zaad := 1) -> void:
	zet("wal", x, z, {"ver": true, "p": {"langs": langs, "lang": lang, "hoog": hoog, "diep": diep, "zaad": zaad}, "schaduw": false, "blok": false})
func _bult(x: float, z: float, rx: float, rz: float, hoog: float, zaad := 1, o := {}) -> void:
	zet("bult", x, z, {"p": {"rx": rx, "rz": rz, "hoog": hoog, "zaad": zaad}, "blok": false, "los": false, "schaduw": false}.merged(o, true))

const REGELS := {"laat": ["oven"], "grond": {"eigen/vloer": "steen:0.9", "eigen/plein": "steen", "eigen/kraam": ""},
	"kaal": ["ovenogen", "koeraam", "tegelgans", "pannen", "stofjes", "deeg", "zak", "schoorsteen", "hanglamp", "leegte", "wal", "bult"],
	"dun": {"broodkoor": 0.6, "oma": 0.8, "appelkist": 0.55}, "vast": ["toonbank", "koekklok"]}

func dik_pak() -> void:
	_eigen_modellen.merge(Pak.tabel())
	_wal("z", 0, 30, 40, 9.0, 8.0, 3)
	_wal("x", 26, 0, 34, 8.0, 7.0, 4)
	_wal("x", 58, 0, 30, 5.0, 6.0, 7)
	_bult(12, 62, 9, 7, 5, 5)
	_bult(50, 100, 9, 6, 4, 6)
	_bult(92, 62, 9, 5, 4, 8)
	_bult(118, 48, 6, 8, 5, 9)
	Pak.pootjes(self, [[70, 14], [68, 30], [58, 42]])
	Pak.pootjes(self, [[60, 46], [66, 64], [92, 82], [104, 92]], false)

static func modellen() -> Dictionary: return {"oven": load("res://erbij3/bakkerij.gd").oven_wit}
