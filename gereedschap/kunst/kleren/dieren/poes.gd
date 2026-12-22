# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/poes_rond.gd"
## De poes, om aan te kleden. Haar lijf komt uit kern/gast/poes_rond.gd; hier staat alleen waar kleren zitten. Zie kleren/naald.gd.
const Naald := preload("res://kleren/naald.gd")
const Stukken := preload("res://kleren/stukken.gd")

var aan := ""                      ## het stuk dat hij nu draagt, "" = bloot; zie Naald.kies()
var stofkl: Array = []             ## de verf daarvan
var stof := {}                     ## groepen die stof zijn
var streep := {}                   ## kleuren die als verf op zijn vacht liggen
var stempels := {}                 ## losse pixels van het stuk
var verfd := []
var maten := {}                    ## waar iets op zijn kop zit in deze houding
var _los := {}                     ## stukken uit gasten_kostuum.gd die nu even aan zijn

func _init() -> void:
	super()
	id = "poes"
	C = Gasten.palet("poes", "poes_rood")
	geg = {"kleuren": C}

func _stuk(naam: String) -> Dictionary: return _los.get(naam, {})
func _heeft(_naam: String) -> bool: return false

func _hoed() -> void:
	var t := _T
	maten = {"kop": t, "hoed": t * _stelsel(Vector3(-0.7, 4.3, 0), -0.16) * Transform3D(Basis.from_scale(Vector3.ONE * 0.98), Vector3.ZERO), "hc": Vector3.ZERO,
		"hr": Vector3(4.9, 5.0, 6.1), "neus": Vector3(5.4, -1.2, 0), "oog": Vector3(4.4, 0.5, 3.1), "oog_ver": Vector3(4.4, 0.5, -3.1), "wang": Vector3(3.9, -1.5, 5.0), "oor": _oorpunt(), "snor": 0.68, "smal": 0.86}
	Naald.trek_aan(self, "kop", maten)

func _kleed() -> void:
	var r := _romp(0.5)
	var soort: String = S.get("soort", "vier")
	var nek := _nek(0.30) * Transform3D(Basis.from_scale(Vector3.ONE * 0.90), Vector3.ZERO)
	var lang: float = (S["heup"] as Vector3).distance_to(S["borst"])
	Naald.trek_aan(self, "lijf", {"nek": nek, "hang": (nek.basis.inverse() * Vector3(0.12, -1, 0)).normalized(), "rug": r * _stelsel(Vector3(0, float(S["rh"]) - 0.2, 0)), "R": float(S["rh"]),
		"l": lang * 0.5 + (0.6 if soort != "vier" else -0.2), "s": lang * 0.5 + (0.6 if soort == "vier" else 2.0), "lig": soort == "lig", "op": soort in ["zit", "op"]})

func halsdoek(k: Array) -> void:
	_los = {"halsdoek": {"kl": k[0], "stip": k[1]}}
	super._kleed()
	_los = {}

func reistas(k: Array) -> void:
	_T = _romp(0.45)
	_kleur(Vector3.ZERO, Vector3(0.75, 11, 11), k[1], "lijf", Vector3(0, 0, 0.12))
	_T = _romp(0.40)
	var z := 5.3 if S.get("soort", "vier") == "vier" else 6.0
	if S.get("soort", "vier") != "vier": _T = Transform3D(Basis.IDENTITY, _T.origin + Vector3(-0.8, 0, 0))
	for y: float in [-3.0, -1.2, 0.4]: _staf(Vector3(-2.0, y, z), Vector3(2.0, y, z), 1.5, 1.5, k[0], "tas", 0.6)
	_kleur(Vector3(0, 1.6, z), Vector3(4.6, 2.5, 3.0), k[1], "tas")
	_wijs("gesp", Vector3(0, -1.0, z + 1.6))

# ------------------------------------------------------------ hetzelfde bij elk dier

func _kijk(zicht: int) -> Dictionary: return Naald.kijk(self, super(zicht))

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	stempels = {}
	return super(z, zicht, spiegel)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if aan != "": Stukken.pixels(self, aan, stofkl, img, z, o, spiegel, maten)

## Het dichte oor: [puntje, richting], in de wereld.
func _oorpunt() -> Array:
	for i in range(_vorm.size() - 1, -1, -1):
		var q: Dictionary = _vorm[i]
		if q["g"] != "oor1": continue
		if q.has("a"): return [q["b"], q["b"] - q["a"]] if (q["b"] - q["a"] as Vector3).length() > 4.0 else _blad_oor()
		return _blad_oor()
	return [Vector3.ZERO, Vector3.UP]

func _blad_oor() -> Array:
	for q: Dictionary in _vorm:
		if q["g"] == "oor1" and q.has("inv"):
			var t: Transform3D = (q["inv"] as Transform3D).affine_inverse()
			return [t.origin + t.basis.x.normalized() * q["r"].x, t.basis.x]
	return [Vector3.ZERO, Vector3.UP]
