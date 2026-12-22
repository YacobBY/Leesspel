# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mol@lamp.gd"
## Wat Stoer op heeft, als los plaatje op zijn punt `kop` (de rand van zijn helm; staat per houding en richting in spel/beeld/dieren/mol.json):
##   Dracht.plaat("hoed_punt", 0)     richting 0 = van voren, 1 = van achteren; 3 en 2 zijn het spiegelbeeld
## De hoeden zijn die uit de kleerkast (kleren/stukken.gd), een maat hoger, zodat de blauwe rand van zijn helm eronder te zien blijft.
const Kleren := preload("res://kleren/lijst.gd")
const HOEDEN := {"hoed_punt": ["toverhoed", "blauw"], "oren_mol": ["oren_mol", "grijs"], "hoed_hoog": ["hogehoed", "zwart"], "hoed_kijker": ["hoed_kijker", "groen"],
	"hoed_imker": ["hoed_imker", ""]}

var stuk := ""
var beeldje := 0

static func plaat_van(stuk_: String, zicht: int, k := 0) -> Art.Plaat:
	var d = load("res://kern/mol_dracht.gd").new()
	d.id = "mol"
	d.geg = d.gegevens()
	d.C = d.geg["kleuren"]
	d.stuk = stuk_
	d.beeldje = k
	d.licht = stuk_ == "kap_licht"
	d.ruim = 1.09
	if zicht == 1: d.set_meta("achter", true)
	var m: Dictionary = d._bouw("ademB" if k else "rust")
	var eerst := -1
	if not stuk_.begins_with("kap"): eerst = d.get_meta("van")
	var z: Dictionary = d._kijk(zicht)
	var weg := {}                      # de mol zelf dekt alleen af
	var nr := {}
	for i in d._vorm.size():
		var g: String = d._vorm[i]["g"]
		if not nr.has(g): nr[g] = nr.size()
		if i < eerst: weg[nr[g]] = true
	if stuk_.begins_with("kap"): for g in ["voet-1", "voet1"]: if nr.has(g): weg[nr[g]] = true
	for i in z["gr"].size(): if weg.has(z["gr"][i]): z["gr"][i] = -1
	var q: Art.Plaat = d._teken(z, zicht, false)
	var n: Vector3 = d._naar(d._punt["kop"], zicht)
	return Art.Plaat.new(q.img, q.dx - floori(n.x), q.dy - floori(n.y))

func model() -> void:
	if stuk.begins_with("kap"):
		super()
		return
	_blote_mol()
	set_meta("van", _vorm.size())
	var o := Transform3D(Basis.IDENTITY, Vector3(0, 2.3, 0))
	_T = _helmT * o
	if stuk == "lint":
		_T = _helmT
		_bus(Vector3(0, 1.5, 0), 0.75, 5.35, 5.0, Palet.ROZE[2], "lint", 0.3)
		for s: float in [-1.0, 1.0]:
			_blad(Vector3(3.4 + s * 1.7, 2.6 + s * 0.3, 4.4 - s * 1.7), Vector3(s, 0.35, -s), Vector3(0, 1, 0), Vector3(1.9, 1.5, 0.8), Palet.ROZE[1], "strik%d" % s)
			_staf(Vector3(3.6, 2.0, 4.4), Vector3(3.6 + s * 1.2, -0.6, 4.9 - s * 1.2), 0.6, 0.7, Palet.ROZE[2], "eind%d" % s)
		_bol(Vector3(3.7, 2.4, 4.5), Vector3.ONE * 1.0, Palet.ROZE[3], "knoop")
		return
	var h: Array = HOEDEN[stuk]
	if not Kleren.STUKKEN.has(h[0]): return
	var kl: Dictionary = Kleren.STUKKEN[h[0]]["kleuren"]
	var k: Array = (kl[h[1]] if kl.has(h[1]) else kl.values()[0]).map(func(c: String) -> Color: return Color(c))
	var m := {"hoed": _T, "kop": _helmT, "hc": Vector3(0, 0.2, 0), "hr": Vector3(5.0, 4.9, 5.3), "smal": 1.0, "neus": Vector3(10, -5, 0), "oog": Vector3(4.6, -3.4, 3.1), "oog_ver": Vector3(4.6, -3.4, -3.1),
		"nek": _helmT, "rug": _helmT, "hang": Vector3(0, -1, 0), "lig": false, "op": true, "kort": 1.0, "R": 5.0}
	load("res://kleren/stukken.gd")._doe(self, h[0], k, m)

## Het model van mol.gd zelf, voorbij de kap van mol@lamp.
func _blote_mol() -> void:
	if p["lig"]: _ligt()
	else: _staat()
