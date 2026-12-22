# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/muis_rond.gd"
## Komma, om aan te kleden. Zijn lijf komt uit kern/gast/muis_rond.gd, met het potlood achter zijn oor; zijn sjaaltje en knapzak zijn hier kleren.
const Naald := preload("res://kleren/naald.gd")
const Stukken := preload("res://kleren/stukken.gd")

var aan := ""                      ## het stuk dat hij nu draagt, "" = bloot; zie Naald.kies()
var stofkl: Array = []             ## de verf daarvan
var stof := {}                     ## groepen die stof zijn
var streep := {}                   ## kleuren die als verf op zijn vacht liggen
var stempels := {}                 ## losse pixels van het stuk
var verfd := []
var maten := {}                    ## waar iets op zijn kop zit in deze houding
var _lijf := Transform3D.IDENTITY

func _init() -> void:
	super("komma")
	id = "muis"

func _bol(m: Vector3, r: Vector3, k: Color, g: String, vloei := 0.0, hoek := Vector3.ZERO) -> void:
	if g != "sjaal": super(m, r, k, g, vloei, hoek)                  # het gele sjaaltje in _ligt()

func _sjaal(m: Vector3) -> void:
	if p["lig"]: return
	_lijf = _T
	var n := _T * _stelsel(m + Vector3(0, 0.1, 0), 0.12) * Transform3D(Basis.from_scale(Vector3.ONE * 0.78), Vector3.ZERO)
	Naald.trek_aan(self, "lijf", {"nek": n, "hang": (n.basis.inverse() * _T.basis * Vector3(0.10, -1, 0)).normalized(), "rug": _T * _stelsel(Vector3(-3.0, 2.0, 0), -PI / 2.0), "R": 3.0, "l": 3.0, "s": 4.0,
		"lig": false, "op": true})

func _knapzak(m: Vector3) -> void:
	if not p["lig"]: return
	_lijf = _T
	var n := _T * _stelsel(Vector3(1.6, 3.4, 0), 1.35) * Transform3D(Basis.from_scale(Vector3(0.82, 0.82, 1.0)), Vector3.ZERO)
	Naald.trek_aan(self, "lijf", {"nek": n, "hang": (n.basis.inverse() * Vector3(0.1, -1, 0)).normalized(), "rug": _T * _stelsel(Vector3(-2.6, 6.4, 0), -0.2), "R": 4.4, "l": 3.4, "s": 3.6,
		"lig": true, "op": false, "knap": m})

func _kop(t: Transform3D) -> void:
	super(t)
	maten = {"kop": t, "hoed": t * _stelsel(Vector3(-0.9, 4.1, 0), -0.22) * Transform3D(Basis.from_scale(Vector3.ONE * 0.90), Vector3.ZERO), "hc": Vector3.ZERO, "hr": Vector3(4.9, 4.5, 5.4),
		"neus": Vector3(5.8, -1.0, 0), "oog": Vector3(4.3, 0.9, 2.7), "oog_ver": Vector3(4.3, 0.9, -2.7), "wang": Vector3(3.6, -1.5, 4.0), "oor": _oorpunt(), "snor": 0.60}
	Naald.trek_aan(self, "kop", maten)

func halsdoek(k: Array) -> void:
	if p["lig"]:
		_T = _lijf
		super._bol(Vector3(1.4, 3.0, 0), Vector3(1.5, 3.6, 5.0), k[0], "doek")
		return
	_T = _lijf
	var m := Vector3(0.3, 5.3, 0)
	super._bol(m, Vector3(3.8, 1.5, 4.0), k[0], "doek", 0.0, Vector3(0, 0, -0.12))
	_blad(m + Vector3(2.7, -1.5, 0), Vector3(0.12, -1, 0), Vector3(0, 0, 1), Vector3(2.8, 2.7, 0.7), k[0], "doek", 0.8)
	if achter:
		for kant: float in [-1.0, 1.0]: _blad(m + Vector3(-3.5, -1.0, kant * 1.1), Vector3(-0.3, -1, kant * 0.5), Vector3(0, 0, 1), Vector3(1.7, 0.9, 0.5), k[0], "doek", 0.4)

func knapzak(k: Array) -> void:
	_T = _lijf
	var m := Vector3(-3.0, 2.6, 0) if not p["lig"] else Vector3(-6.0, 2.6, 0)
	super._bol(m, Vector3(1.7, 1.8, 3.0), k[0], "knapzak")
	for z: float in [-1.5, 1.5]: _kleur(m + Vector3(0, 0, z), Vector3(3, 3, 0.45), k[1], "knapzak")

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
	for q: Dictionary in _vorm:
		if q["g"] == "oor1" and q.has("inv"):
			var t: Transform3D = (q["inv"] as Transform3D).affine_inverse()
			var r: Vector3 = (t.basis.y * 0.75 + t.basis.z * 0.66).normalized()
			return [t.origin + r * q["r"].y, r]
	return [Vector3.ZERO, Vector3.UP]
