# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kostuums op het portret. Zelfde stukken en kleuren als in gasten_kostuum.gd, hier van voren en groot getekend.
## Laag: "lijf" (trui, jas), "hals" (sjaal, onder de kin), "achter" (achter de kop), "hoed", "voor" (bril).
const Kostuum := preload("res://kern/gasten_kostuum.gd")
const Palet := preload("res://kern/palet.gd")

const LAAG := {
	"jas": "lijf", "trui": "lijf", "tuinbroek": "lijf", "schort": "lijf", "riem": "lijf", "speld": "lijf", "posttas": "", "tas": "", "knapzak": "", "camera": "",
	"halsdoek": "hals", "sjaal": "hals", "omslagdoek": "hals", "strikje": "hals", "fluitje": "hals", "sluier": "achter", "bril": "voor", "meel": "voor",
	"parels": "hals", "reistas": "", "gerei": "lijf", "potlood": "voor",
}
const GOUD := Color("#F4CB58")

static func stukken(pak: String) -> Array: return [pak]

static func teken(d, p, m: Dictionary, pak: Array, laag: String) -> void:
	var hy: float = m["hals"][0]
	var hb: float = m["hals"][1]
	var y0: float = m["hoed"][0]
	var w: float = m["hoed"][1]
	for stuk in (pak[0] if pak[0] is Array else Kostuum.stukken(p.kind, pak[0])):       # een nieuw dier (dier_portret.gd) geeft zijn stukken zelf
		var naam: String = stuk[0]
		var o: Dictionary = stuk[1]
		if LAAG.get(naam, "hoed") != laag: continue
		match naam:
			"jas": _jas(d, p, o, hy, hb)
			"trui": _trui(d, p, o, hy, hb)
			"tuinbroek": _tuinbroek(d, o)
			"schort":
				_trui(d, p, {"kl": o["kl"], "streep": o["kl"]}, hy, hb)
			"riem": _riem(d, o)
			"gerei":
				if p.kind == "kangoeroe": _gerei(d)
			"speld":
				d.stip(57, 90, 3.5, 3.5, (o["kl"] as Color).darkened(0.25))
				d.stip(57, 90, 2.5, 2.5, o["kl"])
			"halsdoek": _halsdoek(d, o, hy, hb)
			"sjaal": _sjaal(d, o, hy, hb)
			"omslagdoek": _omslagdoek(d, o, hy, hb)
			"strikje": _strikje(d, o, hy)
			"fluitje":
				for s: float in [-1.0, 1.0]: d.lijn(44 + s * hb * 0.8, hy - 2, 44, hy + 8, Color("#DB6A62"), 2)
				d.bol(45, hy + 10, 4.5, 3.0, GOUD, {"rand": 0.8})
				d.px(46, int(hy + 9 + d.dy), Color("#7A5B45"))
			"sluier": _sluier(d, y0, w)
			"koksmuts": _koksmuts(d, y0, w)
			"pet": _pet(d, o, y0, w)
			"kepi": _kepi(d, o, y0, w)
			"piccolo":
				d.bol(44, y0 - 8, w * 0.6, 10, o["kl"], {"e": 5.0, "val": 2})
				d.bol(44, y0 - 1, w * 0.62, 2.5, GOUD, {"e": 4.0})
			"slappepet": _slappepet(d, o, y0, w)
			"plattepet", "baret": _plattepet(d, o, y0, w)
			"strohoed", "imkerhoed": _strohoed(d, o, y0, w)
			"randhoed": _randhoed(d, o, y0, w)
			"tropenhelm": _tropenhelm(d, o, y0, w)
			"hogehoed": _hogehoed(d, o, y0, w)
			"slaapmuts", "puntmuts": _slaapmuts(d, o, y0, w)
			"speurpet": _speurpet(d, o, y0, w)
			"hoofddoek", "kapje":
				var kl: Color = o.get("kl", Color("#FFFBF4"))
				d.bol(44, y0, w + 1, 13, kl, {"e": 2.4, "ytot": y0 + 1, "val": 2})
				if o.has("stip"): _stippen(d, 44, y0 - 6, w, 7, o["stip"], kl)
			"knotje": _knotje(d, o, y0)
			"bril": _bril(d, p, m, o["kl"])
			"bril_op": _bril_op(d, y0, o["kl"])
			"parels":
				for i in 9:
					var t := (i - 4) / 4.0
					d.bol(44 + t * hb * 1.05, hy + 6.5 - t * t * 6.0, 2.6, 2.6, Color("#FBF4E8") if i % 2 == 0 else GOUD, {"rand": 0.7})
			"potlood":
				d.hoeken([[60, 44], [62, 41.5], [77, 50], [75.5, 53]], GOUD, {"rand": 0.5, "rond": 1.5})
				d.hoeken([[60, 44], [62, 41.5], [58, 40.5]], Color("#F6E3C4"), {"rond": 1.0})
				d.px(58, int(41 + d.dy), Color("#4F3D37"))
				d.hoeken([[75.5, 53], [77, 50], [80, 52], [78.5, 55]], Color("#DB6A62"), {"rand": 0.4, "rond": 1.5})
			"wolmuts": _wolmuts(d, o, y0, w)
			"papierhoed": _papierhoed(d, y0, w)
			"meel":
				for q in [[-16, 47], [-13, 49], [20, 62], [22, 59], [9, 46], [-21, 64]]: d.px(int(44 + q[0]), int(q[1] + d.dy), Color("#FFFBF4"))

# ---------------------------------------------------------------- lijf en hals

## Verft wat er van het lijf al staat; `val` valt niet buiten het dier.
static func _romp(d, p, kl: Color) -> void:
	d.bol(44, 118, 40, 40, kl, {"op": true, "e": 2.4})

static func _jas(d, p, o: Dictionary, hy: float, hb: float) -> void:
	var kl: Color = o["kl"]
	_romp(d, p, kl)
	var donker := kl.darkened(0.13)
	# kraagpunten
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * hb * 0.9, hy - 5], [44 + s * 2, hy + 7], [44 + s * 11, hy + 9], [44 + s * (hb + 3), hy + 1]], o.get("bies", donker), {"op": true, "rand": 0.4, "rond": 2.0})
	d.lijn(43.5, hy + 6, 43.5, 97, donker)
	if o.has("knoop"):
		for i in 2: d.stip(47.5, hy + 8 + i * 6, 1.5, 1.5, o["knoop"])
	if o.has("ster") or o.has("stip"):
		var st: Color = o.get("ster", o.get("stip"))
		for q in [[25, 90], [33, 95], [56, 92], [64, 88], [61, 95]]: _ster(d, q[0], q[1], st)

static func _trui(d, p, o: Dictionary, hy: float, hb: float) -> void:
	_romp(d, p, o["kl"])
	for i in 4:
		var y := hy - 1 + i * 5
		if o["streep"] != o["kl"]: d.bol(44, y + 22, 36, 22, o["streep"], {"op": true, "e": 2.2, "ytot": 97.0})
		if o["streep"] != o["kl"]: d.bol(44, y + 24.5, 36, 22, o["kl"], {"op": true, "e": 2.2, "ytot": 97.0})
	d.bol(44, hy + 1, hb * 0.86, 5, o["kl"], {"rand": 0.5, "e": 2.6})

static func _tuinbroek(d, o: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 10, 74], [44 + s * 16, 74], [44 + s * 15, 97], [44 + s * 9, 97]], o["kl"], {"op": true, "rond": 1.5, "rand": 0.4})
	d.bol(44, 100, 15, 9, o["kl"], {"op": true, "e": 4.0, "rand": 0.4})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 12, 92.5, 1.8, 1.8, GOUD)

static func _riem(d, o: Dictionary) -> void:
	d.hoeken([[24, 78], [30, 78], [58, 97], [50, 97]], o["kl"], {"op": true, "rond": 1.5, "rand": 0.5})
	if o.has("touw"):
		for i in 7: d.lijn(27 + i * 4, 79 + i * 2.7, 28 + i * 4, 81.5 + i * 2.7, o["touw"])

## Uit de buidel van de bakker: links een deegroller, rechts een houten lepel. Ze komen over de rand van het beeld omhoog.
static func _gerei(d) -> void:
	d.hoeken([[13.5, 83], [17, 81], [20.5, 88], [17.5, 89.5]], Color("#6E9BDC"), {"rand": 0.5, "rond": 1.5, "glad": 1})
	d.hoeken([[13, 90], [22, 86], [30, 102], [20, 106]], Color("#E6BF85"), {"rand": 0.6, "rond": 2.5})
	d.hoeken([[67, 88], [70.5, 89.5], [65, 104], [61, 104]], Color("#B87E48"), {"rand": 0.4, "rond": 1.2})
	d.bol(71, 84.5, 5.2, 7.0, Color("#D9A468"), {"hoek": 22.0, "rand": 0.6})
	d.bol(71, 84.0, 2.8, 4.2, Color("#B87E48"), {"hoek": 22.0, "op": true})

static func _halsdoek(d, o: Dictionary, hy: float, hb: float) -> void:
	var kl: Color = o["kl"]
	d.hoeken([[44 - hb, hy], [44 + hb, hy], [44 + 6, hy + 11], [44, hy + 15], [44 - 6, hy + 11]], kl, {"glad": 1, "rand": 0.4, "val": 1})
	d.bol(44, hy, hb + 1.5, 4.5, kl, {"e": 2.8, "rand": 0.4})
	if o.has("stip"): _stippen(d, 44, hy + 4, hb * 0.8, 7, o["stip"], kl)

static func _sjaal(d, o: Dictionary, hy: float, hb: float) -> void:
	var kl: Color = o["kl"]
	d.hoeken([[53, hy + 1], [62, hy], [64, 97], [53, 97]], kl, {"rand": 0.5, "rond": 2.0, "val": 1})
	d.bol(44, hy + 1.5, hb + 3.5, 6.0, kl, {"e": 3.0, "rand": 0.5, "val": 2})
	if o.has("streep"):
		for i in 5:
			var x := 44 - hb + 1 + i * (hb * 2.0 / 4.6)
			d.hoeken([[x, hy - 4], [x + 3, hy - 4], [x + 5, hy + 7], [x + 2, hy + 7]], o["streep"], {"op": true, "rond": 0.1, "plat": 1.0})
		d.hoeken([[53.5, hy + 10], [63, hy + 10], [63, hy + 12.5], [53.5, hy + 12.5]], o["streep"], {"op": true, "rond": 0.1, "plat": 1.0})

static func _omslagdoek(d, o: Dictionary, hy: float, hb: float) -> void:
	var kl: Color = o["kl"]
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 6, hy - 6], [44 + s * 24, hy - 2], [44 + s * 31, 97], [44 + s * 8, 97], [44 - s * 1, hy + 9]], kl, {"glad": 1, "rand": 0.4, "val": 1})
	var fr: Color = o.get("franje", kl)
	for s: float in [-1.0, 1.0]:
		for i in 4: d.stip(44 + s * (9 + i * 5.5), hy + 4 + i * 2.6 + (i % 2) * 2, 1.4, 1.4, fr)
	d.bol(44, hy + 8, 3.6, 3.2, GOUD, {"rand": 0.6})

static func _strikje(d, o: Dictionary, hy: float) -> void:
	var kl: Color = o["kl"]
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44, hy + 5], [44 + s * 11, hy - 1], [44 + s * 12, hy + 11]], kl, {"rand": 0.6, "glad": 1, "rond": 2.0, "val": 1})
	d.bol(44, hy + 5, 3, 3.4, kl.darkened(0.12), {"rand": 0.5})

# ------------------------------------------------------------------------ hoeden

static func _koksmuts(d, y0: float, w: float) -> void:
	var kl := Color("#FFFBF4")
	for q in [[-0.55, -20, 0.5, 9], [0.55, -20, 0.5, 9], [0, -23.5, 0.62, 9.5]]: d.bol(44 + w * q[0], y0 + q[1], w * q[2], q[3], kl, {"rand": 0.25})
	d.bol(44, y0 - 15, w * 0.86, 8, kl, {"e": 2.4})
	d.bol(44, y0 - 5, w * 0.82, 7, kl.darkened(0.05), {"e": 5.0, "val": 2, "rand": 0.25})
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * w * 0.4, y0 - 9, 44 + s * w * 0.42, y0 - 2, kl.darkened(0.14))

static func _pet(d, o: Dictionary, y0: float, w: float) -> void:
	var kl: Color = o["kl"]
	var band: Color = o.get("band", kl.darkened(0.12))
	d.bol(44, y0 - 9, w + 3, 9, kl, {"e": 2.5})
	d.bol(44, y0 - 2, w - 1, 6, band, {"e": 4.0, "rand": 0.2})
	d.bol(44, y0 + 3.0, w * 0.86, 4.5, o["klep"], {"e": 2.4, "val": 3})
	d.lijn(44 - w * 0.4, y0 + 1, 44 + w * 0.55, y0 + 1, (o["klep"] as Color).lightened(0.25))
	match o.get("teken", ""):
		"brief":
			d.bol(44, y0 - 6, 5.5, 4.2, Color("#FFFBF4"), {"e": 8.0, "rand": 0.8})
			for s: float in [-1.0, 1.0]: d.lijn(44 + s * 4 - 0.5, y0 - 8.5, 44 - 0.5, y0 - 5.5, Color("#DB6A62"))
		"anker":
			d.bol(44, y0 - 6, 5, 5, GOUD, {"rand": 0.9})
			d.lijn(43.5, y0 - 9, 43.5, y0 - 3, Color("#8A5C3A"))
			d.lijn(41, y0 - 7, 46, y0 - 7, Color("#8A5C3A"))
			d.boog(44, y0 - 3.5, 3.0, -1.5, Color("#8A5C3A"))
		_: d.stip(44, y0 - 6, 3, 3, o.get("knop", GOUD))

static func _kepi(d, o: Dictionary, y0: float, w: float) -> void:
	d.bol(44, y0 - 10, w * 0.84, 12, o["kl"], {"e": 4.5})
	d.bol(44, y0 - 19.5, w * 0.80, 3.4, (o["kl"] as Color).lightened(0.12), {"e": 2.6})
	d.bol(44, y0 - 1.5, w * 0.88, 3.2, o["band"], {"e": 4.0})
	d.bol(44, y0 + 3.0, w * 0.80, 4.2, o["klep"], {"e": 2.4, "val": 3})
	d.lijn(44 - w * 0.4, y0 + 1, 44 + w * 0.5, y0 + 1, (o["klep"] as Color).lightened(0.25))
	# een wieltje als speld
	d.stip(44, y0 - 10, 4.5, 4.5, GOUD)
	d.stip(44, y0 - 10, 2.6, 2.6, o["kl"])
	d.stip(44, y0 - 10, 1.2, 1.2, GOUD)

static func _slappepet(d, o: Dictionary, y0: float, w: float) -> void:
	var kl: Color = o["kl"]
	d.bol(50, y0 - 9, w * 0.95, 10, kl, {"e": 2.3, "hoek": 14.0})
	d.bol(41, y0 - 7, w * 0.9, 9, kl, {"e": 2.4})
	d.bol(44, y0 - 0.5, w * 0.94, 4, kl.darkened(0.09), {"e": 4.0, "val": 2, "rand": 0.3})
	d.lijn(48, y0 - 14, 56, y0 - 6, kl.darkened(0.14))
	d.lijn(33, y0 - 11, 38, y0 - 5, kl.darkened(0.14))

static func _plattepet(d, o: Dictionary, y0: float, w: float) -> void:
	var kl: Color = o["kl"]
	d.bol(44, y0 - 5, w + 2, 10, kl, {"e": 2.4})
	if o.has("ruit"):
		for i in 7: d.hoeken([[23 + i * 7, y0 - 16], [24.2 + i * 7, y0 - 16], [24.2 + i * 7, y0 + 4], [23 + i * 7, y0 + 4]], o["ruit"], {"op": true, "rond": 0.1})
		for i in 3: d.bol(44, y0 + 6 + i * 6, w + 1, 15, o["ruit"], {"op": true, "yvan": y0 - 9.0 + i * 5, "ytot": y0 - 8.0 + i * 5})
	_opnieuw_buiten(d)
	d.bol(44, y0 + 2.0, w * 0.9, 4.5, kl.darkened(0.14), {"e": 2.4, "val": 3})
	d.stip(44, y0 - 14.5, 2, 1.2, kl.darkened(0.2))

static func _opnieuw_buiten(_d) -> void: pass

static func _strohoed(d, o: Dictionary, y0: float, w: float) -> void:
	var kl: Color = o.get("kl", Color("#EFD08A"))
	var lint: Color = o.get("lint", Color("#DB6A62"))
	d.bol(44, y0 - 9, w * 0.80, 12, kl, {"e": 2.8})
	d.bol(44, y0 - 1.5, w * 0.82, 4.5, lint, {"e": 4.0})
	d.bol(44, y0 + 2.0, minf(41.0, w + 14), 4.6, kl, {"e": 2.2, "val": 4, "rand": 0.25})
	# vlechtwerk
	for i in 6: d.lijn(44 - w * 0.6 + i * w * 0.24, y0 - 15 + absf(i - 2.5) * 1.2, 44 - w * 0.6 + i * w * 0.24 + 2, y0 - 14 + absf(i - 2.5) * 1.2, kl.darkened(0.14))
	for i in 9: d.lijn(16 + i * 6.6, y0 + 2 + (i % 2) * 1.5, 18.5 + i * 6.6, y0 + 2 + (i % 2) * 1.5, kl.darkened(0.13))
	if o.has("bloem"): _bloem(d, 57, y0 - 3, o["bloem"])

static func _bloem(d, x: float, y: float, kl: Color) -> void:
	d.bol(x - 6, y + 2, 4, 2, Color("#74AE76"), {"hoek": 20.0, "rand": 0.4})
	for i in 5: d.bol(x + cos(TAU * i / 5.0 - 1.57) * 3.6, y + sin(TAU * i / 5.0 - 1.57) * 3.6, 2.8, 2.8, kl, {"rand": 0.35})
	d.stip(x, y, 2, 2, GOUD)

static func _randhoed(d, o: Dictionary, y0: float, w: float) -> void:
	var kl: Color = o["kl"]
	if o.has("veer"):
		d.bol(66, y0 - 13, 3.4, 11, o["veer"], {"hoek": 24.0, "rand": 0.5})
		d.lijn(62, y0 - 4, 69, y0 - 20, (o["veer"] as Color).lightened(0.3))
	d.bol(38, y0 - 14, w * 0.52, 9, kl, {"e": 2.4})
	d.bol(50, y0 - 14, w * 0.52, 9, kl, {"e": 2.4})
	d.bol(44, y0 - 7, w * 0.80, 10, kl, {"e": 3.2})
	d.lijn(43.5, y0 - 19, 43.5, y0 - 12, kl.darkened(0.2))
	d.bol(44, y0 - 1.5, w * 0.84, 4, o["band"], {"e": 4.0})
	d.bol(44, y0 + 2.5, minf(41.0, w + 13), 4.6, kl, {"e": 2.2, "val": 4, "rand": 0.3})

static func _tropenhelm(d, o: Dictionary, y0: float, w: float) -> void:
	var kl: Color = o["kl"]
	d.bol(44, y0 - 21.5, 3.5, 3, kl.darkened(0.1), {"rand": 0.3})
	d.bol(44, y0 - 3, w * 0.94, 18, kl, {"e": 2.3, "ytot": y0 + 2})
	for s: float in [-1.0, 1.0]: d.boog(44 + s * w * 0.42, y0 - 10, 1.4, 5.0, kl.darkened(0.12))
	d.bol(44, y0 - 1.0, w * 0.96, 3.6, o["band"], {"e": 4.0})
	d.bol(44, y0 + 4.0, w + 6, 5.0, kl, {"e": 2.3, "val": 4, "rand": 0.3})
	d.stip(44, y0 - 1, 2.5, 2.5, GOUD)

static func _hogehoed(d, o: Dictionary, y0: float, w: float) -> void:
	var kl: Color = o["kl"]
	d.bol(44, y0 - 14.5, w * 0.78, 16.5, kl, {"e": 6.0})
	d.bol(44, y0 - 29, w * 0.80, 3.2, kl.lightened(0.1), {"e": 2.8, "rand": 0.2})
	d.bol(44, y0 - 4, w * 0.80, 5, o["band"], {"e": 6.0})
	if o.has("band2"): d.bol(44, y0 - 9.5, w * 0.80, 1.6, o["band2"], {"e": 6.0})
	d.bol(44, y0 + 2.0, minf(40.0, w + 8), 4.4, kl, {"e": 2.3, "val": 4, "rand": 0.35})
	_ster(d, 44, y0 - 18, o.get("band2", GOUD), 3.6)

static func _slaapmuts(d, o: Dictionary, y0: float, w: float) -> void:
	var kl: Color = o["kl"]
	var st: Color = o.get("ster", o.get("stip", GOUD))
	d.hoeken([[44 - w * 0.95, y0], [44 - w * 0.6, y0 - 17], [44 + 2, y0 - 27], [44 + w * 0.9, y0 - 26], [44 + w + 11, y0 - 12], [44 + w + 13, y0 + 2], [44 + w + 6, y0 - 2], [44 + w * 0.95, y0]], kl, {"glad": 2, "rond": 6.0})
	d.lijn(58, y0 - 14, 66, y0 - 12, kl.darkened(0.18))
	for q in [[33, -10], [44, -18], [52, -8], [60, -19]]: _ster(d, q[0], y0 + q[1], st)
	d.bol(44, y0 + 0.5, w + 0.5, 4.6, kl.lightened(0.38), {"e": 3.0, "val": 3, "rand": 0.25})
	_ster(d, 44 + w + 12, y0 + 6, st, 6.0, true)

static func _wolmuts(d, o: Dictionary, y0: float, w: float) -> void:
	var kl: Color = o["kl"]
	var bol: Color = o.get("bol", o["boord"])
	d.bol(44, y0 - 22, 6.5, 6, bol, {"rand": 0.25})
	for q in [[41, -24], [46, -22], [43, -20]]: d.px(q[0], int(y0 + q[1] + d.dy), bol.darkened(0.16))
	d.bol(44, y0 - 3, w * 0.98, 16, kl, {"e": 2.3, "ytot": y0 + 1})
	for i in 5: d.boog(44 + (i - 2) * w * 0.36, y0 - 9 + absf(i - 2) * 2.0, 2.5, -2.0, kl.darkened(0.16))
	for i in 4: d.boog(44 + (i - 1.5) * w * 0.36, y0 - 14 + absf(i - 1.5) * 2.0, 2.5, -2.0, kl.darkened(0.16))
	d.bol(44, y0 + 0.5, w + 1, 4.8, o["boord"], {"e": 3.4, "val": 3, "rand": 0.25})
	for i in 9: d.lijn(44 + (i - 4) * w * 0.22, y0 - 2.5, 44 + (i - 4) * w * 0.22, y0 + 3.5, (o["boord"] as Color).darkened(0.16))

## Een hoedje van krantenpapier; de letters zijn streepjes.
static func _papierhoed(d, y0: float, w: float) -> void:
	var wit := Color("#FFFBF4")
	d.hoeken([[44 - w * 0.62, y0 - 3], [44, y0 - 23], [44 + w * 0.62, y0 - 3]], wit, {"rond": 4.0})
	d.lijn(43.5, y0 - 20, 43.5, y0 - 6, wit.darkened(0.14))
	d.hoeken([[44 - w * 1.02, y0 + 1], [44 - w * 0.80, y0 - 7], [44 + w * 0.80, y0 - 7], [44 + w * 1.02, y0 + 1], [44, y0 + 3]], wit.darkened(0.04), {"rand": 0.4, "rond": 3.0, "val": 3})
	for q in [[-10, -4, 6], [-1, -4, 5], [8, -4, 4], [-8, -1.5, 4], [0, -1.5, 6]]: d.lijn(44 + q[0], y0 + q[1], 44 + q[0] + q[2], y0 + q[1], Color("#A9A3AE"))
	for q in [[-5, -10, 3], [2, -10, 4], [-2, -13, 3]]: d.lijn(44 + q[0], y0 + q[1], 44 + q[0] + q[2], y0 + q[1], Color("#C4BEC8"))

## De bril omhoog geschoven, tegen het voorhoofd.
static func _bril_op(d, y0: float, kl: Color) -> void:
	for s: float in [-1.0, 1.0]:
		var cx := 44 + s * 8.5
		d.bol(cx, y0 - 1, 7.5, 6.0, kl, {"toon": 3})
		d.bol(cx, y0 - 1, 6.0, 4.6, Color("#DDF1F4"), {"toon": 3})
		d.lijn(cx + 1, y0 - 4, cx + 3, y0 - 2, Color("#FFFFFF"))
		d.lijn(cx + s * 7.5, y0 - 1, cx + s * 10.5, y0 + 2, kl, 2)
	d.lijn(42, y0 - 2, 45, y0 - 2, kl, 2)

static func _speurpet(d, o: Dictionary, y0: float, w: float) -> void:
	var kl: Color = o["kl"]
	var ruit: Color = o["ruit"]
	d.bol(44, y0 - 3, w, 17, kl, {"e": 2.3, "ytot": y0 + 1})
	for i in 5: d.bol(44 - w * 0.8 + i * w * 0.4, y0 - 5, 1.6, 16, kl.lerp(ruit, 0.5), {"op": true, "ytot": y0, "yvan": y0 - 19.0})
	for i in 2: d.bol(44, y0 + 6 - i * 8, w - 1, 12, kl.lerp(ruit, 0.5), {"op": true, "yvan": y0 - 6.0 - i * 7, "ytot": y0 - 4.0 - i * 7})
	d.bol(44, y0 + 2.5, w * 0.84, 4.6, ruit, {"e": 2.4, "val": 3})
	for s: float in [-1.0, 1.0]: d.hoeken([[44, y0 - 20], [44 + s * 8, y0 - 25], [44 + s * 8, y0 - 16]], Color("#DB6A62"), {"rand": 0.5, "rond": 1.5})
	d.stip(44, y0 - 20, 2, 2, Color("#B9524F"))

static func _sluier(d, y0: float, w: float) -> void:
	var licht := Color("#F3EEE4")
	d.hoeken([[44 - w - 8, y0], [44 + w + 8, y0], [44 + w + 11, y0 + 30], [44 + w + 5, y0 + 44], [44 - w - 5, y0 + 44], [44 - w - 11, y0 + 30]], licht, {"glad": 1, "rond": 4.0})
	var x0 := int(44 - w - 12)
	for x in range(x0, int(44 + w + 13)):
		for y in range(int(y0), int(y0 + 46)):
			if (x + y) % 4 == 0 or posmod(x - y, 4) == 0: d.px(x, y + int(d.dy), Color("#D9D2C8"))

static func _knotje(d, o: Dictionary, y0: float) -> void:
	var kl: Color = o["kl"]
	d.bol(44, y0 - 13, 10, 9, kl, {"rand": 0.3, "val": 2})
	d.boog(44, y0 - 13, 6, 4.0, kl.darkened(0.14))
	d.boog(45, y0 - 9, 5, 3.0, kl.darkened(0.14))
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 13, y0 - 13 - s * 3, 2.2, 2.2, o["speld"], {"rand": 0.5})
	d.lijn(33, y0 - 11, 55, y0 - 16, o["speld"])
	d.bol(44, y0 - 13, 7, 6, kl, {"plat": 0.2})

static func _bril(d, p, m: Dictionary, kl: Color) -> void:
	var q: Array = m["oog"]
	var r: float = maxf(q[2], q[3]) + 3.0
	var cy: float = q[1] + 1.0 + d.dy
	for s: float in [-1.0, 1.0]:
		var cx: float = 44 + s * q[0]
		for y in range(floori(cy - r - 1), ceili(cy + r + 1)):
			for x in range(floori(cx - r - 1), ceili(cx + r + 1)):
				var a := Vector2(x + 0.5 - cx, y + 0.5 - cy).length()
				if a <= r and a > r - 1.35: d.px(x, y, kl, false)
		d.lijn(cx + s * r, cy - d.dy - 1, cx + s * (r + 6), cy - d.dy - 3, kl, 1)
		# glans op het glas
		d.px(int(cx + r * 0.45), int(cy - r * 0.62), Color("#FFFFFF"))
		d.px(int(cx + r * 0.45) + 1, int(cy - r * 0.62) + 1, Color("#FFFFFF"))
	d.boog(44, m["oog"][1] + 0.5, maxf(1.0, q[0] - r + 0.6), 1.5, kl, 1)

# ---------------------------------------------------------------------- versiering

static func _ster(d, x: float, y: float, kl: Color, r := 2.6, bol := false) -> void:
	var p: Array = []
	for i in 10:
		var a := TAU * i / 10.0 - PI / 2
		var f := r if i % 2 == 0 else r * 0.48
		p.append([x + cos(a) * f, y + sin(a) * f])
	d.hoeken(p, kl, {"op": not bol, "rond": 1.5, "toon": -1, "rand": 0.4 if bol else 0.0})

static func _stippen(d, x: float, y: float, rx: float, ry: float, kl: Color, op: Color) -> void:
	for j in 3:
		for i in 7:
			var sx := x + (i - 3) * 6.5 + (3 if j % 2 else 0)
			var sy := y + (j - 1) * 5.0
			if pow((sx - x) / rx, 2) + pow((sy - y) / ry, 2) < 1.0: d.bol(sx, sy, 1.3, 1.3, kl, {"op": true})
