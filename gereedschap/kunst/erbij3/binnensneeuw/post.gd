# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/post/plek.gd"
## De post onder de sneeuw. De trap is een gladde witte helling: dat is het losse ding `helling` (erbij3/post.gd), hier ligt er alleen sneeuw op de treden.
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

const REGELS := {"model": {"spoor": ["", {}]}, "grond": {"eigen/vloer": "steen:0.9", "eigen/plein": "plein"},
	"kaal": ["duif", "koker", "slurpoog", "leegte", "wal", "bult", "papierboot"], "dun": {"trapkast": 0.95, "stok": 0.6, "stokkenbak": 0.6}, "vast": ["slurper", "torentop", "pakje", "stempels"]}

func dik_pak() -> void:
	_eigen_modellen.merge(Pak.tabel())
	_wal("x", 34, 0, 34, 8.0, 7.0, 3)
	_wal("z", 0, 52, 40, 8.0, 9.0, 4)
	_bult(18, 34, 6, 12, 5, 2)
	_bult(36, 14, 8, 5, 5, 5)
	_bult(74, 56, 6, 10, 5, 6)
	_bult(104, 84, 8, 7, 4, 8)
	Pak.pootjes(self, [[47, 12], [50, 24], [55, 36]])
	Pak.pootjes(self, [[58, 44], [62, 62], [78, 82]], false)

## De kar ligt vol: daar landt de slee.
static func modellen() -> Dictionary: return {"brievenkar": func(p := {}) -> Array:
	var v: Array = load("res://plekken/post/modellen.gd").brievenkar(p)
	v.append_array(Pak.bult({"rx": 13.0, "rz": 9.0, "hoog": 7, "zaad": 4}).map(func(q): return {"x": q["x"], "y": q["y"] + 14, "z": clampi(q["z"], -8, 7), "k": q["k"]}))
	return v}
