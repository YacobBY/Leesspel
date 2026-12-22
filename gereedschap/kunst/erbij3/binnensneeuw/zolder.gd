# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/zolder/plek.gd"
## De zolder onder de sneeuw: Wolle zit er vast. De spiegel is beslagen, op de kist, het paard en de hoedendozen ligt een laag.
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

const REGELS := {"grond": {"eigen/vloer": "hout:0.88"},
	"kaal": ["spin", "duif", "stof", "balk", "bundel", "dakvlieger", "sokkenlijn", "muizendeur", "leegte", "wal", "bult"], "dun": {"trapleuning": 0.7, "paspop": 0.6}, "vast": ["reiskist", "hobbelpaard", "paspop"]}

func dik_pak() -> void:
	_eigen_modellen.merge(Pak.tabel())
	_wal("x", 32, 0, 60, 9.0, 8.0, 3)
	_wal("z", 0, 20, 40, 7.0, 7.0, 4)
	_bult(34, 28, 8, 6, 5, 2)
	_bult(74, 18, 9, 6, 6, 5)
	_bult(104, 24, 10, 7, 6, 6)
	_bult(26, 66, 6, 6, 4, 8)
	Pak.pootjes(self, [[56, 72], [70, 62], [84, 48]])
	Pak.pootjes(self, [[62, 40], [76, 52], [80, 70]], false)

## De spiegel is beslagen; iemand tekende er met een vinger een hart in.
static func modellen() -> Dictionary: return {"passpiegel": func(p := {}) -> Array:
	var v: Array = load("res://plekken/zolder/modellen.gd").passpiegel(p)
	if int(p.get("beeld", 0)) != 0: return v
	for q in v:
		if q["z"] != 0 or absi(q["x"]) > 7 or q["y"] < 5 or q["k"] in Palet.GEEL: continue
		var x: int = q["x"] + 3
		var y: int = q["y"] - 17
		var hart: bool = [y, absi(x)] in [[2, 1], [2, 2], [1, 3], [1, 0], [0, 3], [-1, 2], [-2, 1], [-3, 0]]
		q["k"] = Color("#A9CBDB") if hart else (Color("#F4F3F6") if Ruis.vlek(q["x"], q["y"], 5.0, 4) > 0.22 else Color("#DCE8F0"))
	return v}
