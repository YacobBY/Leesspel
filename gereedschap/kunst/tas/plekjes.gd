# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Voor de kaart: van elke plek een klein plaatje, recht van voren, 46 x 46. De voet staat op rij 42, het midden is (23, 23).
## Een nieuwe plek op de kaart: hier een functie met het id van de plek, en een regel in PLEKKEN van onderdelen/kaart.gd.
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")

const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const DONKER := Color("#5F473D")

const Jaar := preload("res://kern/jaargetijde.gd")
const GROEN := ["kas_oerwoud"]                          ## dit blad bloeit niet mee in de lente: het is sla en tomaat

static func teken(id: String) -> Image:
	var t := Penseel.new(46, 46)
	var ik = load("res://tas/plekjes.gd")
	ik.call(id, t)
	if not id in GROEN: return t.klaar()
	var was: String = Jaar.nu
	Jaar.nu = ""
	var uit := t.klaar()
	Jaar.nu = was
	return uit

# ------------------------------------------------------------------ hulpjes

static func _raam(t: Penseel, x: float, y: float, b := 4.0, h := 5.0, aan := false) -> void:
	t.bk(x - 0.9, y - 0.9, x + b + 0.9, y + h + 0.9, [WIT[1]], {"lijn": false})
	t.bk(x, y, x + b, y + h, [Palet.LICHT_D if aan else Palet.WATER[3]], {"lijn": false})
	t.stip([[int(x + b) - 1, int(y)]], Palet.LICHT if aan else Palet.WATER[0])

static func _deur(t: Penseel, x: float, y1: float, b: float, h: float, r: Array) -> void:
	t.bk(x, y1 - h, x + b, y1, r, {"toon": 3, "rond": 1.6})
	t.stip([[int(x + b) - 2, int(y1 - h * 0.45)]], Palet.GEEL[1])

static func _rook(t: Penseel, x: float, y: float) -> void:
	t.ov(x, y, 2.4, 1.9, WIT, {"toon": 0})
	t.ov(x + 3, y - 3.6, 3.0, 2.3, WIT, {"toon": 0})

static func _boom(t: Penseel, x: float, y: float, r: float, kl: Array = Palet.LOOF, toon := 2) -> void:
	t.bk(x - 1.4, y - 5, x + 1.4, y, HOUT, {"toon": 4})
	t.ov(x - r * 0.45, y - r * 0.95 - 2, r * 0.75, r * 0.7, kl, {"toon": toon + 1, "bol": true})
	t.ov(x + r * 0.4, y - r * 1.0 - 2, r * 0.8, r * 0.75, kl, {"toon": toon, "bol": true})
	t.ov(x, y - r * 1.55 - 2, r * 0.85, r * 0.8, kl, {"toon": toon, "bol": true})

static func _den(t: Penseel, x: float, y: float, h: float, r: Array = Palet.NAALD) -> void:
	t.bk(x - 1, y - 3, x + 1, y, HOUT, {"toon": 4})
	for i in 3:
		var b := h * (0.34 - i * 0.07)
		var yy := y - 2 - i * h * 0.26
		t.vh([[x - b, yy], [x, yy - h * 0.42], [x + b, yy]], r, {"toon": 2})

static func _bloem(t: Penseel, x: int, y: int, k: Color) -> void:
	t.stip([[x, y + 1], [x, y + 2]], Palet.LOOF[4])
	t.stip([[x - 1, y], [x + 1, y], [x, y - 1], [x, y + 1]], k)
	t.stip([[x, y]], Palet.GEEL[0])

## Een rond lijstje: voor wat je alleen binnen ziet.
static func _lijst(t: Penseel, binnen: Color, vloer: Color) -> void:
	t.ov(23, 23, 18.4, 18.4, Palet.GEEL, {"toon": 3})
	t.ov(23, 23, 15.8, 15.8, [binnen])
	t.verf(Rect2i(6, 30, 34, 12), func(_x: int, _y: int, k: Color): return vloer if k == binnen else k)

# ------------------------------------------------------------------ dorp

static func markt(t: Penseel) -> void:
	# een vlaggenlijn, de put en een kraam
	t.slinger([[2, 11], [14, 15], [30, 13], [44, 8]], 1.0, [HOUT[4]])
	for q in [[6, 13, 0], [12, 15, 1], [18, 15.4, 2], [24, 15, 0], [38, 11, 2]]: t.vh([[q[0] - 2, q[1]], [q[0] + 2, q[1]], [q[0], q[1] + 4]], [Palet.ROZE, Palet.GEEL, Palet.BLAUW][q[2]], {"toon": 2, "lijn": false, "glad": true})
	t.bk(28, 28, 43, 41, HOUT, {"toon": 1})
	t.bk(26.4, 31, 44, 34.6, HOUT, {"toon": 2})
	for q in [[30, 0], [34, 1], [38, 2], [41.6, 0]]: t.ov(q[0], 29.8, 2.2, 2.0, [Palet.ROOD, Palet.GEEL, Palet.LOOF][q[1]], {"toon": 2})
	t.vh([[28, 16.6], [42, 16.6], [45, 25], [25, 25]], WIT, {"toon": 0})
	for x in [27.0, 33.4, 39.8]: t.vh([[x + 1.6, 16.6], [x + 4, 16.6], [x + 3.6, 25], [x + 0.2, 25]], [Palet.MINT[2]], {"op": true})
	t.ov(13, 38, 10.6, 4.6, Palet.STEEN, {"toon": 3})
	t.bk(2.4, 31, 23.6, 38, Palet.STEEN, {"toon": 2, "lijn": false})
	t.ov(13, 31.4, 10.6, 3.2, Palet.STEEN, {"toon": 1})
	t.ov(13, 31.8, 8, 1.9, [Palet.WATER[4]])
	for x in [5.0, 21.0]: t.st([[x, 31], [x, 21]], 2.0, HOUT, {"toon": 3})
	t.vh([[13, 10], [25.4, 23], [0.8, 23]], Palet.DAKPAN, {"toon": 2})
	t.stip([[8, 20], [13, 17], [18, 20], [10, 16], [15, 21], [5, 21], [21, 21]], Palet.DAKPAN[3])
	t.stip([[5, 35], [10, 37], [16, 35], [20, 37]], Palet.STEEN[3])

static func bakkerij(t: Penseel) -> void:
	_rook(t, 34, 6)
	t.bk(31, 9, 36, 20, Palet.BAKSTEEN, {"toon": 2})
	t.bk(7, 21, 39, 42, Palet.PLEISTER, {"toon": 1})
	t.vh([[23, 7], [43, 23], [3, 23]], Palet.DAKPAN, {"toon": 2})
	# een brood zo groot als het dak
	t.ov(23, 18, 9.0, 5.2, HOUT, {"toon": 2, "bol": true, "hoek": -8})
	for x in [18.0, 22.4, 26.8]: t.st([[x, 20.6], [x + 2.2, 15.4]], 1.8, [Palet.PLEISTER[1]], {"op": true})
	t.bk(25, 29, 36, 37, [Palet.LICHT_D])
	t.ov(28.4, 35, 2.4, 1.8, HOUT, {"toon": 2})
	t.ov(33, 35, 2.4, 1.8, HOUT, {"toon": 2})
	_deur(t, 11, 42, 8, 13, Palet.MINT)
	t.vh([[23.4, 25], [37.6, 25], [39.4, 30], [21.6, 30]], WIT, {"toon": 0})
	for x in [23.0, 28.6, 34.2]: t.vh([[x + 0.8, 25], [x + 3.2, 25], [x + 3, 30], [x, 30]], [Palet.ROZE[2]], {"op": true})

static func post(t: Penseel) -> void:
	t.bk(8, 19, 38, 42, Palet.BLAUW, {"toon": 1})
	t.vh([[12, 8], [34, 8], [42, 20], [4, 20]], Palet.LILA, {"toon": 3})
	for y in [12, 16]: t.st([[8, y], [38, y]], 0.9, [Palet.LILA[4]], {"op": true})
	_deur(t, 26, 42, 8, 13, Palet.ROOD)
	_raam(t, 12, 34, 9, 4)
	# de grote envelop boven de deur
	t.bk(11, 17.4, 33, 31, Palet.PLEISTER, {"toon": 0, "rond": 1})
	t.st([[11.6, 18.4], [22, 25.6], [32.4, 18.4]], 1.4, [Palet.PLEISTER[4]], {"lijn": false})
	t.ov(22, 25.6, 2.8, 2.8, Palet.ROOD, {"toon": 2})

static func zolder(t: Penseel) -> void:
	_lijst(t, HOUT[4], HOUT[2])
	for q in [[23, 6, 9, 26], [23, 6, 37, 26]]: t.st([[q[0], q[1] + 1.6], [q[2], q[3]]], 2.0, [HOUT[5]], {"op": true})
	t.ov(23, 17, 5.2, 5.2, WIT, {"toon": 1})
	t.ov(23, 17, 3.7, 3.7, [Palet.LICHT], {"lijn": false})
	t.st([[23, 13.4], [23, 20.6]], 1.0, [WIT[1]], {"lijn": false})
	t.bk(13, 26, 33, 36, Palet.BLAUW, {"toon": 3, "rond": 1.4})
	t.bk(13, 24, 33, 29.6, Palet.BLAUW, {"toon": 2, "rond": 2.4})
	for x in [15.4, 28.6]: t.bk(x, 24, x + 2.2, 36, [Palet.GEEL[2]], {"lijn": false})
	t.bk(21.4, 27.6, 24.8, 31.6, Palet.GEEL, {"toon": 2})

static func kermis(t: Penseel) -> void:
	t.ov(23, 38.6, 18.6, 4.6, Palet.LILA, {"toon": 2})
	t.ov(23, 36.8, 17, 3.6, [Palet.LILA[0]], {"lijn": false})
	for x in [9.0, 23.0, 37.0]: t.st([[x, 18], [x, 37]], 1.8, Palet.GEEL, {"toon": 3})
	# twee paardjes
	for q in [[15.4, 30, Palet.MINT], [30.0, 28, Palet.BLAUW]]:
		t.st([[q[0], q[1] - 8], [q[0], 37]], 1.2, [Palet.GEEL[3]])
		t.ov(q[0], q[1], 4.6, 2.8, q[2], {"toon": 1})
		t.vh([[q[0] + 2, q[1]], [q[0] + 3.4, q[1] - 5.6], [q[0] + 7, q[1] - 3.6], [q[0] + 5, q[1] - 1.6]], q[2], {"toon": 1, "lijn": false})
		for d in [-3.0, 2.6]: t.st([[q[0] + d, q[1] + 2], [q[0] + d - 0.6, q[1] + 5]], 1.5, q[2], {"toon": 2, "lijn": false})
	t.vh([[23, 6], [42.6, 19], [40, 23], [6, 23], [3.4, 19]], WIT, {"toon": 0})
	for q in [[3.4, 11], [18.4, 27.6], [35, 42.6]]: t.vh([[23, 6], [q[1], 23.4], [q[0], 23.4]], [Palet.ROZE[2]], {"op": true})
	for i in 5: t.ov(7.4 + i * 7.8, 23, 3.4, 2.4, Palet.GEEL, {"toon": 2, "lijn": false})
	t.st([[23, 7], [23, 1.6]], 1.2, [HOUT[4]])
	t.vh([[23.4, 1.4], [30, 3.2], [23.4, 5.2]], Palet.ROOD, {"toon": 2})

static func station(t: Penseel) -> void:
	# een treintje op het spoor
	for x in range(4, 44, 5): t.bk(x, 40, x + 2.4, 43, HOUT, {"toon": 4})
	t.st([[2, 40.4], [44, 40.4]], 1.6, Palet.STEEN, {"toon": 4})
	_rook(t, 33, 9)
	t.bk(6, 16, 21, 34, Palet.ROOD, {"toon": 2, "rond": 1})
	t.bk(4, 13, 23, 17, Palet.BLAUW, {"toon": 3, "rond": 1.4})
	_raam(t, 9.4, 20, 8, 7)
	t.bk(30, 14, 35, 24, Palet.STEEN, {"toon": 5})
	t.bk(28.4, 12, 36.6, 15.4, Palet.STEEN, {"toon": 4, "rond": 1})
	t.bk(20, 22, 40, 35, Palet.ROOD, {"toon": 2, "rond": 4})
	t.bk(25.6, 22, 27.6, 35, [Palet.GEEL[2]], {"lijn": false})
	t.ov(23.6, 21.4, 2.6, 2.6, Palet.GEEL, {"toon": 2})
	t.ov(40, 28, 2.6, 3.0, Palet.GEEL, {"toon": 0})
	t.vh([[38, 34], [45, 40.6], [36, 40.6]], Palet.STEEN, {"toon": 4})
	for q in [[12, 36, 4.6], [24, 37, 3.6], [33, 37, 3.6]]:
		t.ov(q[0], q[1], q[2], q[2], Palet.STEEN, {"toon": 5})
		t.ov(q[0], q[1], q[2] - 2.2, q[2] - 2.2, [Palet.GEEL[2]], {"lijn": false})

static func wagon(t: Penseel) -> void:
	# jouw wagon: een zijwand open, een gouden deur, en een lampje aan
	t.st([[2, 41], [44, 41]], 1.6, Palet.STEEN, {"toon": 4})
	for x in range(4, 44, 5): t.bk(x, 41, x + 2.4, 43.6, HOUT, {"toon": 4})
	t.ov(36, 12, 7, 6, Palet.LOOF, {"toon": 2, "bol": true})
	t.bk(7, 8, 10, 15, Palet.STEEN, {"toon": 5})
	t.bk(5, 18, 41, 36, WIT, {"toon": 0})
	t.bk(7.4, 20, 30, 33.4, HOUT, {"toon": 1, "lijn": false})
	t.bk(9, 27, 19, 32, Palet.ROZE, {"toon": 1, "rond": 1})
	t.bk(9, 25.6, 12.6, 28.6, WIT, {"toon": 0, "rond": 1, "lijn": false})
	t.bk(21, 22, 26, 32.6, Palet.BLAUW, {"toon": 1, "rond": 2})
	t.ov(16, 22.4, 1.9, 1.9, [Palet.LICHT_D], {"lijn": false})
	_deur(t, 32.4, 35, 6.4, 14, Palet.GEEL)
	t.vh([[2, 18.6], [5, 13], [41, 13], [44, 18.6]], Palet.MINT, {"toon": 1})
	t.bk(4, 34.4, 42, 36.6, Palet.MINT, {"toon": 3})
	for x in [11.0, 20.0, 34.0]:
		t.ov(x, 38, 4, 4, Palet.GEEL, {"toon": 3})
		t.ov(x, 38, 1.6, 1.6, [Palet.GEEL[1]], {"lijn": false})

# ------------------------------------------------------------------ aflevering 3: het sneeuwt binnen

static func wagon_vol(t: Penseel) -> void:
	# thuis, vol met sneeuw tot het dak: de open kant is wit, en er puilt wat uit
	wagon(t)
	t.bk(7, 19.4, 30.4, 34, Palet.SNEEUW, {"toon": 0, "lijn": false})
	for q in [[10, 34, 5, 3.4], [18, 35.6, 7, 4], [27, 34.4, 5, 3.4], [17, 39.4, 9, 3.2]]: t.ov(q[0], q[1], q[2], q[3], Palet.SNEEUW, {"toon": 0, "bol": true, "lijn": false})
	for q in [[11, 24], [20, 22], [25, 28], [14, 30]]: t.stip([q, [q[0] + 1, q[1]]], Palet.WATER[1])

static func kas(t: Penseel) -> void:
	# een glazen huisje met witte stipjes erin: een bol waar het in sneeuwt
	t.ov(23, 41, 21, 3.4, Palet.GRAS, {"toon": 3})
	t.vh([[4, 41], [4, 20], [23, 6], [42, 20], [42, 41]], Palet.MINT, {"toon": 2})
	t.vh([[6.6, 39], [6.6, 21.4], [23, 9.4], [39.4, 21.4], [39.4, 39]], [Palet.WATER[1]], {"lijn": false})
	t.bk(6.6, 35, 39.4, 39, Palet.SNEEUW, {"toon": 0, "lijn": false})
	for x in [11.0, 17.0, 29.0, 35.0]: t.ov(x, 35, 2.8, 2.4, Palet.GRAS, {"toon": 1, "bol": true})
	for x in [11.0, 17.0, 29.0, 35.0]: t.ov(x, 33.4, 1.8, 1.0, [Palet.SNEEUW[0]], {"lijn": false})
	for x in [14.6, 31.4]: t.st([[x, 40], [x, 15.8]], 1.4, Palet.MINT, {"toon": 1, "lijn": false})
	t.st([[5, 21], [41, 21]], 1.6, Palet.MINT, {"toon": 1, "lijn": false})
	t.bk(19, 26, 27, 41, Palet.MINT, {"toon": 3, "rond": 1.4})
	t.bk(20.8, 28, 25.2, 39, [Palet.WATER[0]], {"lijn": false})
	for q in [[10, 25], [13, 30], [17, 24], [18, 17], [23, 14], [23, 21], [28, 18], [29, 25], [34, 24], [33, 30], [37, 27], [27, 23]]: t.stip([q, [q[0] + 1, q[1]], [q[0], q[1] + 1], [q[0] + 1, q[1] + 1]], Color.WHITE)

static func drakentoren(t: Penseel) -> void:
	# een halve toren met een groen staartje over de rand
	var r: Array = Palet.STEEN
	t.ov(23, 41, 17, 3.6, Palet.GRAS, {"toon": 3})
	t.vh([[10, 41], [11, 14], [8, 14], [8, 6], [13, 6], [13, 9], [17, 9], [17, 6], [21, 6], [22, 12], [28, 15], [31, 13], [36, 16], [37, 21], [35, 23], [36, 41]], r, {"toon": 2})
	t.st([[8, 15], [22, 15], [36, 22]], 1.6, [r[3]], {"op": true})
	t.bk(18, 30, 26, 41, [Palet.GROT[4]], {"rond": 3.8})
	_raam(t, 14, 21, 4, 5)
	for q in [[29, 27], [13, 34], [30, 36], [22, 21]]: t.st([[q[0], q[1]], [q[0] + 3, q[1]]], 1.0, [r[3]], {"op": true})
	t.ov(26, 12.6, 7.6, 5.0, Palet.GRAS, {"toon": 1, "bol": true})
	t.slinger([[32, 14], [38, 14], [40, 20], [37, 27], [41, 31]], 3.4, Palet.GRAS, {"toon": 1})
	t.vh([[39, 29], [44.6, 31.4], [39.4, 35]], Palet.GRAS, {"toon": 3})
	for q in [[21, 9], [25, 7], [29, 8]]: t.vh([[q[0] - 1.6, q[1] + 1], [q[0], q[1] - 2.6], [q[0] + 1.6, q[1] + 1]], Palet.GEEL, {"toon": 1})
	t.ov(9, 38, 4, 3, Palet.LOOF, {"toon": 3})

static func markt_kamer(t: Penseel) -> void:
	# de put met een staande lamp en een bank ernaast
	t.ov(23, 41, 21, 3.4, Palet.ROOD, {"toon": 2})
	t.bk(8, 14, 10, 32, HOUT, {"toon": 3})
	t.bk(22, 14, 24, 32, HOUT, {"toon": 3})
	t.vh([[3, 17], [16, 5], [29, 17]], Palet.ROOD, {"toon": 2})
	t.bk(6, 29, 26, 40, Palet.STEEN, {"toon": 2, "rond": 2})
	for q in [[9, 33], [16, 32], [21, 36], [12, 37]]: t.st([[q[0], q[1]], [q[0] + 3, q[1]]], 1.0, [Palet.STEEN[4]], {"op": true})
	t.st([[39, 40], [39, 17]], 1.8, HOUT, {"toon": 4})
	t.vh([[34, 18], [36, 9], [42, 9], [44, 18]], Palet.GEEL, {"toon": 0})
	t.bk(24, 30, 42, 38, Palet.ROZE, {"toon": 1, "rond": 2.4})
	t.bk(22.6, 34, 43.4, 41, Palet.ROZE, {"toon": 2, "rond": 2})
	for q in [[28, 33], [34, 32], [38, 34]]: _bloem(t, q[0], q[1], WIT[0])

static func bakkerij_winter(t: Penseel) -> void:
	bakkerij(t)
	# een pegel aan de luifel, en wit achter het raam en op de stoep
	t.ov(23, 42, 21, 2.6, Palet.SNEEUW, {"toon": 0})
	for q in [[24, 26, 5], [29, 26, 7], [34, 26, 4], [39, 26, 6]]: t.vh([[q[0] - 1.6, q[1]], [q[0] + 1.6, q[1]], [q[0], q[1] + q[2]]], [Palet.WATER[0]], {"lijn": false})

static func zolder_helling(t: Penseel) -> void:
	# het huis van de post met het ronde raam open, en een witte glijbaan eruit
	t.ov(22, 41, 20, 3, Palet.GRAS, {"toon": 3})
	t.bk(6, 17, 34, 41, WIT, {"toon": 0})
	t.vh([[3, 19], [20, 3], [37, 19]], Palet.LILA, {"toon": 2})
	t.ov(20, 18, 7.4, 7.4, Palet.GEEL, {"toon": 2})
	t.ov(20, 18, 5.2, 5.2, [Palet.GROT[4]], {"lijn": false})
	t.vh([[16, 20], [24, 17], [33, 25], [45, 38], [45, 42], [30, 42], [25, 31]], Palet.SNEEUW, {"toon": 0})
	t.st([[25, 21], [33, 30], [40, 39]], 1.2, [Palet.WATER[1]], {"op": true})
	_deur(t, 10, 41, 7, 11, Palet.BLAUW)

# ------------------------------------------------------------------ water

static func vijver(t: Penseel) -> void:
	t.ov(23, 30, 21, 12, Palet.ZAND, {"toon": 2})
	t.ov(23, 29.6, 19, 10.4, Palet.WATER, {"toon": 3})
	t.ov(25, 27.6, 14, 6, [Palet.WATER[2]], {"lijn": false})
	for q in [[13, 26], [30, 24], [21, 36], [34, 33]]: t.st([[q[0] - 2.6, q[1]], [q[0] + 2.6, q[1]]], 1.0, [Palet.WATER[0]], {"lijn": false})
	for q in [[10, 32, 3.6], [16, 35.4, 2.8]]:
		t.ov(q[0], q[1], q[2], q[2] * 0.6, Palet.LOOF, {"toon": 2})
		t.ov(q[0], q[1] - 1.8, 1.7, 1.5, Palet.ROZE, {"toon": 1})
	# een eend
	t.ov(26, 27, 7.4, 4.4, WIT, {"toon": 0, "bol": true})
	t.vh([[19.6, 27], [17, 21.6], [23, 24]], WIT, {"toon": 1, "lijn": false})
	t.ov(32.4, 20.4, 4.0, 4.0, WIT, {"toon": 0, "bol": true})
	t.vh([[35.4, 19.6], [40.4, 21.4], [35.4, 23]], Palet.HERFST, {"toon": 2})
	t.stip([[33, 19], [33, 20]], DONKER)
	# riet
	for q in [[38, 32, 39.4, 12], [42, 32, 42.4, 16], [4.6, 27, 4, 12], [7.6, 25, 8.6, 15]]:
		t.st([[q[0], q[1]], [q[2], q[3]]], 1.4, [Palet.LOOF[4]])
		t.bk(q[2] - 1.5, q[3] - 1, q[2] + 1.5, q[3] + 6, HOUT, {"toon": 4, "rond": 1.4})

static func haven(t: Penseel) -> void:
	# een vissersboot met een rood zeil
	t.st([[21, 36], [21, 3]], 2.2, HOUT, {"toon": 3})
	t.vh([[23, 4], [40.6, 27.6], [23, 27.6]], Palet.DAKPAN, {"toon": 2})
	t.vh([[23.4, 16], [33.4, 19], [36, 22], [23.4, 19.6]], [Palet.DAKPAN[1]], {"op": true})
	t.vh([[19, 8], [19, 27], [7, 27]], WIT, {"toon": 0})
	t.vh([[21, 1], [29, 3.2], [21, 5.4]], Palet.GEEL, {"toon": 2})
	t.vh([[2.6, 29.4], [43.4, 28], [38, 39.6], [9, 39.6]], Palet.BLAUW, {"toon": 3})
	t.vh([[2.6, 29.4], [43.4, 28], [42.4, 31.4], [4, 32.4]], [WIT[0]], {"lijn": false})
	for x in [13.0, 20.0, 27.0]: t.ov(x, 35.4, 1.5, 1.5, [Palet.GEEL[1]], {"lijn": false})
	for q in [[2, 40], [14, 41.4], [26, 40], [36, 41.4]]: t.st([[q[0], q[1]], [q[0] + 4, q[1] + 1], [q[0] + 8, q[1]]], 1.8, [Palet.WATER[1]], {"lijn": false})

static func strand(t: Penseel) -> void:
	t.ov(23, 36, 21, 7.6, Palet.ZAND, {"toon": 1})
	# een parasol
	t.st([[34, 38], [31, 10]], 1.6, HOUT, {"toon": 2})
	t.vh([[16, 17], [20, 9], [29, 5], [38, 7.6], [44, 15], [38, 15], [31, 14.6], [23, 16]], WIT, {"toon": 0})
	t.vh([[30, 4], [23, 17], [16, 18], [20, 8]], [Palet.ROOD[1]], {"op": true})
	t.vh([[30, 4], [38, 16], [45, 16], [40, 7]], [Palet.ROOD[1]], {"op": true})
	# een zandkasteel
	t.bk(6, 27, 26, 39, Palet.ZAND, {"toon": 3})
	for x in [4.6, 21.0]:
		t.bk(x, 22, x + 6.4, 39, Palet.ZAND, {"toon": 2})
		t.stip([[int(x) + 1, 21], [int(x) + 3, 21], [int(x) + 5, 21]], Palet.ZAND[2])
	t.ov(16, 38, 3, 5, [Palet.ZAND[5]], {"op": true})
	t.st([[8, 21], [8, 14.6]], 1.0, [HOUT[4]])
	t.vh([[8.4, 14], [14, 16], [8.4, 18.4]], Palet.BLAUW, {"toon": 2})
	t.ov(37, 38.6, 3.4, 2.8, Palet.ROZE, {"toon": 1})

static func vuurtoren(t: Penseel) -> void:
	t.vh([[4, 42.4], [8, 36], [16, 34], [30, 34], [39, 37], [43, 42.4]], Palet.ROTS, {"toon": 3})
	t.vh([[1, 8], [16, 11], [16, 13], [1, 17]], [Palet.LICHT], {"lijn": false})
	t.vh([[45, 8], [30, 11], [30, 13], [45, 17]], [Palet.LICHT], {"lijn": false})
	t.vh([[17.6, 17], [28.4, 17], [31.4, 38], [14.6, 38]], WIT, {"toon": 0})
	for y in [20.6, 30.0]: t.vh([[10, y], [36, y], [36, y + 4.8], [10, y + 4.8]], [Palet.ROOD[2]], {"op": true})
	t.verf(Rect2i(14, 17, 5, 22), func(_x: int, _y: int, k: Color): return Palet.ROOD[3] if k == Palet.ROOD[2] else k)
	t.bk(15, 15, 31, 18, Palet.STEEN, {"toon": 4, "rond": 1})
	t.bk(18, 8, 28, 15, [Palet.LICHT_D])
	t.bk(21.6, 8, 24.4, 15, [Palet.LICHT], {"lijn": false})
	t.vh([[23, 1.4], [30.6, 8.6], [15.4, 8.6]], Palet.ROOD, {"toon": 2})
	_deur(t, 20.4, 38, 5.4, 7, Palet.BLAUW)

static func grot(t: Penseel) -> void:
	t.vh([[2, 42], [4, 28], [10, 16], [18, 11], [25, 6], [33, 11], [40, 22], [44, 33], [44, 42]], Palet.STEEN, {"toon": 4})
	t.vh([[25, 6], [33, 11], [40, 22], [36, 24], [28, 16], [20, 14]], [Palet.STEEN[3]], {"op": true})
	t.vh([[10, 42], [11, 30], [17, 22], [24, 20], [31, 24], [35, 32], [36, 42]], [Palet.GROT[5]])
	for q in [[18, 42, 26, 3.4, Palet.MINT], [27.6, 42, 24, 4.0, Palet.WATER], [23, 42, 32, 3.0, Palet.ROZE]]:
		t.vh([[q[0] - q[3], q[1]], [q[0] - q[3], q[2] + 4], [q[0], q[2]], [q[0] + q[3], q[2] + 4], [q[0] + q[3], q[1]]], q[4], {"toon": 2})
		t.st([[q[0] + 1, q[2] + 4], [q[0] + 1, q[1] - 3]], 1.0, [q[4][0]], {"lijn": false})

static func hol(t: Penseel) -> void:
	# een kamer onder de grond: een straal licht op een bolle zak, en rechts een blauwe helm
	t.ov(23, 23, 19, 19, Palet.GEEL, {"toon": 3})
	t.ov(23, 23, 16.4, 16.4, Palet.AARDE, {"toon": 4})
	t.vh([[8, 31], [38, 31], [34, 36], [23, 39.4], [12, 36]], Palet.AARDE, {"toon": 1, "op": true, "lijn": false})
	t.st([[12, 32], [13, 20], [20, 9]], 2.4, HOUT, {"toon": 3, "op": true, "lijn": false})
	t.st([[35, 31], [33, 20], [26, 9]], 2.4, HOUT, {"toon": 3, "op": true, "lijn": false})
	t.vh([[19, 9], [26, 9], [31, 33], [13, 33]], [Color("#C7A075")], {"op": true, "lijn": false, "glad": true, "toon": 0})
	t.vh([[20.4, 9], [24.6, 9], [28, 33], [16, 33]], [Palet.GEEL[1]], {"op": true, "lijn": false, "glad": true, "toon": 0})
	t.ov(22.6, 9.6, 4.6, 2.4, Palet.WATER, {"toon": 0})
	t.ov(22, 30, 5.6, 5.2, Palet.ZAND, {"toon": 3, "bol": true})
	t.bk(20, 23, 24.4, 25, Palet.BLAUW, {"toon": 3})
	t.vh([[18.6, 20.6], [25.8, 20.6], [24, 23.4], [20.4, 23.4]], Palet.ZAND, {"toon": 2})
	t.ov(33, 27.6, 3.4, 3.2, Palet.BLAUW, {"toon": 2, "bol": true})
	t.bk(29.4, 28.4, 36.6, 30, Palet.BLAUW, {"toon": 4})
	t.ov(33, 31.6, 2.6, 2.2, Palet.GROT, {"toon": 1})
	t.stip([[32, 31], [34, 31]], DONKER)

static func tunnel(t: Penseel) -> void:
	t.vh([[1, 42], [5, 26], [14, 13], [24, 9], [34, 14], [42, 27], [45, 42]], Palet.GRAS, {"toon": 4})
	t.vh([[9, 42], [9, 28], [14, 20], [23, 16.6], [32, 20], [37, 28], [37, 42]], Palet.STEEN, {"toon": 2})
	for q in [[9, 34, 13, 34], [10, 27, 14, 29], [15, 20, 18, 24], [23, 17, 23, 21], [31, 20, 28, 24], [36, 27, 32, 29], [37, 34, 33, 34]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.0, [Palet.STEEN[4]], {"op": true})
	t.vh([[13.4, 42], [13.4, 30], [17, 24.4], [23, 22], [29, 24.4], [32.6, 30], [32.6, 42]], [Palet.GROT[5]])
	# een karretje met blauwe stenen
	t.st([[15, 42], [31, 42]], 1.6, [Palet.STEEN[3]], {"lijn": false})
	for q in [[19.4, 29.6], [23.4, 28.2], [27, 29.6]]: t.vh([[q[0] - 2.4, q[1] + 2], [q[0], q[1] - 2], [q[0] + 2.4, q[1] + 2]], Palet.WATER, {"toon": 2})
	t.vh([[15.6, 31], [30.4, 31], [28.6, 38.4], [17.4, 38.4]], HOUT, {"toon": 2})
	for x in [19.0, 27.0]: t.ov(x, 39.6, 2.3, 2.3, Palet.STEEN, {"toon": 2})
	t.ov(23, 13, 2, 2, [Palet.LICHT_D])

# ------------------------------------------------------------------ aflevering 6: de woorden zijn weg (nazomer; elk bord is een wit vlakje)

## Een leeg bordje: wit, met een dun randje hout.
static func _wit(t: Penseel, x0: float, y0: float, x1: float, y1: float) -> void: t.bk(x0, y0, x1, y1, [Color.WHITE], {"rond": 0.8})

const RIJP := [Color("#FFEDB0"), Color("#F9D884"), Color("#EFC062"), Color("#D9A24E"), Color("#B98344")]
static func _koren(t: Penseel, x0: float, x1: float, voet: float, hoog := 7.0) -> void:
	var x := x0
	while x <= x1:
		var h := hoog + sin(x * 1.7) * 1.4
		t.st([[x, voet], [x + sin(x) * 0.8, voet - h]], 1.6, RIJP, {"toon": 2, "lijn": false})
		t.ov(x + sin(x) * 0.8, voet - h, 1.2, 2.1, RIJP, {"toon": 1, "lijn": false})
		x += 2.3

## Jouw bed aan vijf vliegers. De lijn naar de markt tekent de kaart erbij (onderdelen/kaarten.gd, `lijn`).
static func vliegers(t: Penseel) -> void:
	for q in [[6.4, 13.0], [14.0, 7.0], [23.4, 8.0], [33.0, 7.4], [40.4, 13.6]]: t.st([[q[0], q[1] + 3], [23 + (q[0] - 23) * 0.55, 30]], 0.7, [Palet.LILA[2]], {"lijn": false})
	t.vh([[23.4, 0.4], [28.4, 6.4], [23.4, 14.4], [18.4, 6.4]], Palet.ROOD, {"toon": 2})                         # de ruit
	t.vh([[23.4, 0.4], [28.4, 6.4], [23.4, 6.4]], [Palet.ROOD[1]], {"lijn": false, "op": true})
	t.ov(12.8, 6.6, 4.6, 2.9, Palet.BLAUW, {"toon": 2})                                                         # de vis
	t.vh([[8.8, 6.6], [5.0, 3.6], [5.0, 9.6]], Palet.HERFST, {"toon": 2})
	t.stip([[15, 6]], DONKER)
	t.vh([[34, 9], [28.6, 3.8], [33.6, 5.6], [36.4, 2.8], [41.4, 4.6], [37, 6.4]], Palet.LILA, {"toon": 2})            # de vogel
	t.bk(2.4, 11.4, 9.4, 18.0, Palet.MINT, {"toon": 2})                                                         # de doos
	t.bk(2.8, 13.8, 9.0, 15.4, [WIT[0]], {"lijn": false, "op": true})
	t.vh([[40.4, 9.0], [42.0, 13.0], [45.4, 13.4], [42.8, 16.0], [43.6, 20.0], [40.4, 17.8], [37.2, 20.0], [38.0, 16.0], [35.4, 13.4], [38.8, 13.0]], Palet.GEEL, {"toon": 2})      # de ster
	for x in [9.6, 34.4]: t.bk(x, 27, x + 2.4, 41.6, HOUT, {"toon": 3, "rond": 1})                               # het bed
	t.bk(10, 35.4, 36, 38.6, HOUT, {"toon": 2})
	t.bk(11.4, 30.6, 35, 36, WIT, {"toon": 0, "rond": 1})
	t.bk(18.6, 29.6, 35.4, 36.4, Palet.ROOD, {"toon": 2, "rond": 1.4})
	for q in [[21.4, WIT[0]], [24.6, Palet.MINT[2]], [27.8, Palet.GEEL[2]], [31.0, Palet.BLAUW[2]]]: t.st([[q[0], 30.2], [q[0], 35.8]], 1.6, [q[1]], {"lijn": false, "op": true})
	t.ov(14.8, 30.0, 3.5, 2.1, WIT, {"toon": 0})

## De put, en over het plein een lijn vol witte borden.
static func markt_wit(t: Penseel) -> void:
	t.ov(23, 39.4, 11.4, 4.4, Palet.STEEN, {"toon": 3})
	t.bk(11.6, 32, 34.4, 39.4, Palet.STEEN, {"toon": 2, "lijn": false})
	t.ov(23, 32.4, 11.4, 3.2, Palet.STEEN, {"toon": 1})
	t.ov(23, 32.8, 8.6, 1.9, [Palet.WATER[4]])
	t.stip([[14, 36], [19, 38], [25, 36], [29, 38]], Palet.STEEN[3])
	for x in [14.6, 31.4]: t.st([[x, 32], [x, 22]], 2.0, HOUT, {"toon": 3})
	t.vh([[23, 9.4], [36, 23.4], [10, 23.4]], Palet.DAKPAN, {"toon": 2})
	t.stip([[18, 20], [23, 17], [28, 20], [20, 15], [25, 21], [15, 21], [31, 21], [26, 14]], Palet.DAKPAN[3])
	t.ov(23, 7.0, 2.4, 2.0, Palet.GEEL, {"toon": 1})                                                            # de gouden haan
	t.vh([[24.6, 6.4], [27.4, 7.4], [24.6, 8.2]], Palet.GEEL, {"toon": 3})
	t.vh([[21.2, 7.0], [18.6, 4.0], [20.4, 9.0]], Palet.GEEL, {"toon": 2})
	t.st([[3, 41], [3, 13]], 1.8, HOUT, {"toon": 3})
	t.st([[43, 41], [43, 13]], 1.8, HOUT, {"toon": 3})
	t.slinger([[3, 14], [10, 17.4], [23, 19.4], [36, 17.4], [43, 14]], 1.2, [HOUT[5]], {"lijn": false})
	_wit(t, 4.6, 17.0, 11.4, 24.6)
	_wit(t, 13.0, 19.0, 20.0, 26.6)
	_wit(t, 26.0, 19.0, 33.0, 26.6)
	_wit(t, 34.6, 17.0, 41.4, 24.6)

## Vier paadjes die kruisen in het koren, en een bosje palen met lege pijlen alle kanten op.
static func viersprong(t: Penseel) -> void:
	t.ov(23, 31, 21.6, 11.6, RIJP, {"toon": 2})
	t.verf(Rect2i(0, 18, 46, 26), func(x: int, y: int, k: Color): return RIJP[1] if k == RIJP[2] and posmod(x + y / 3 * 2, 4) < 2 else k)
	for q in [[[2, 26], [23, 32]], [[44, 26], [23, 32]], [[23, 32], [23, 42]], [[23, 32], [23, 21]]]: t.st(q, 5.6, [Palet.ZAND[1]], {"lijn": false, "op": true})
	t.ov(23, 32.4, 9.4, 4.8, [Palet.ZAND[1]], {"lijn": false, "op": true})
	_koren(t, 4, 14, 24, 5.0)
	_koren(t, 32, 42, 24, 5.0)
	var pijl := func(x: float, y: float, s: float, l: float) -> void:                                           # s = 1 naar rechts, -1 naar links
		t.vh([[x - s, y - 2.3], [x + s * (l - 2.4), y - 2.3], [x + s * l, y], [x + s * (l - 2.4), y + 2.3], [x - s, y + 2.3]], [Color.WHITE, WIT[0], WIT[1]], {"toon": 0})
	for q in [[11.6, 34, 15], [35.0, 34, 13]]:
		t.st([[q[0], q[1]], [q[0] + (1.4 if q[0] > 20 else -1.4), q[2]]], 1.8, Palet.STEEN, {"toon": 4})
	pijl.call(10.6, 17.6, -1.0, 9.0)
	pijl.call(10.8, 23.6, 1.0, 8.0)
	pijl.call(36.0, 15.8, 1.0, 9.0)
	pijl.call(35.6, 22.0, -1.0, 8.0)
	t.st([[23, 36], [23, 5]], 2.6, Palet.STEEN, {"toon": 4})
	pijl.call(23, 8.6, 1.0, 13.0)
	pijl.call(23, 14.2, -1.0, 13.0)
	pijl.call(23, 19.8, 1.0, 11.0)
	pijl.call(23, 25.4, -1.0, 11.0)
	t.ov(22.6, 3.6, 3.2, 2.2, Palet.LILA, {"toon": 5})                                                           # de kraai
	t.vh([[25.0, 2.6], [28.4, 3.6], [25.0, 4.6]], Palet.HERFST, {"toon": 2})

## Een blauw lint met drie rijen stapstenen erover, en een knotwilg.
static func beek(t: Penseel) -> void:
	t.ov(23, 30.6, 21.8, 11.8, Palet.GRAS, {"toon": 3})
	t.vh([[1.6, 25.4], [12, 23.0], [30, 24.6], [44.4, 21.4], [45, 34], [31, 37.6], [14, 36.0], [2, 38.0]], Palet.WATER, {"toon": 3})
	for q in [[6, 27.4], [34, 27.0], [40, 31.6], [5, 34.6], [27, 25.8]]: t.st([[q[0] - 2.4, q[1]], [q[0] + 2.4, q[1]]], 1.0, [Palet.WATER[0]], {"lijn": false})
	for q in [[13.0, -1.6], [23.6, 0.0], [34.0, -1.0]]:
		for i in 3: t.ov(q[0] + i * 1.6 - 1.6, 34.6 - i * 4.6 + q[1], 3.6 - i * 0.3, 2.1, Palet.STEEN, {"toon": 0 if i % 2 else 1})
	t.bk(3.6, 12, 8.6, 27, HOUT, {"toon": 4, "rond": 1.6})
	for q in [[2.6, 12], [9.6, 11], [6.0, 7.6]]: t.ov(q[0] + 1.0, q[1], 5.0, 4.6, Palet.WILG, {"toon": 2, "bol": true})
	for q in [[1.8, 14, 24], [5.4, 13, 20], [10.8, 13, 25], [13.8, 12, 21]]: t.slinger([[q[0], q[1]], [q[0] + 0.8, (q[1] + q[2]) / 2.0], [q[0] + 0.2, q[2]]], 1.8, Palet.WILG, {"toon": 3, "lijn": false})
	for q in [[39.4, 24, 40.4, 11], [43.0, 24, 43.4, 14]]:
		t.st([[q[0], q[1]], [q[2], q[3]]], 1.4, [Palet.LOOF[4]])
		t.bk(q[2] - 1.4, q[3] - 1, q[2] + 1.4, q[3] + 5, HOUT, {"toon": 4, "rond": 1.3})

## Het perron zonder tijd: de grote klok, en eronder een bord waar niets meer op staat.
static func station_tijd(t: Penseel) -> void:
	t.st([[1, 41.6], [45, 41.6]], 1.6, Palet.STEEN, {"toon": 4})
	for x in range(2, 44, 5): t.bk(x, 41, x + 2.4, 44, HOUT, {"toon": 4})
	t.bk(3, 34.4, 43, 39.6, Palet.STEEN, {"toon": 1, "rond": 1})
	for x in [7.0, 36.6]: t.bk(x, 17, x + 2.4, 35, HOUT, {"toon": 3})
	t.vh([[1.6, 20.6], [7, 13.4], [39, 13.4], [44.4, 20.6]], Palet.LILA, {"toon": 2})
	t.verf(Rect2i(1, 13, 44, 8), func(x: int, _y: int, k: Color): return Palet.LILA[3] if k == Palet.LILA[2] and x % 5 == 0 else k)
	t.bk(10.4, 22.4, 35.6, 34.0, HOUT, {"toon": 3, "rond": 1})
	for j in 3: for i in 4: t.bk(12.2 + i * 5.6, 24.0 + j * 3.2, 16.6 + i * 5.6, 26.2 + j * 3.2, [Color.WHITE], {"lijn": false, "op": true})
	t.ov(23, 11.4, 9.4, 9.4, Palet.GEEL, {"toon": 3})
	t.ov(23, 11.4, 7.2, 7.2, WIT, {"toon": 0, "lijn": false})
	for i in 12:
		var h := TAU * i / 12.0
		t.stip([[int(23 + cos(h) * 5.9), int(11.4 + sin(h) * 5.9)]], Palet.LILA[5])
	t.st([[23, 11.4], [23, 6.8]], 1.3, [DONKER], {"lijn": false})
	t.st([[23, 11.4], [19.6, 9.4]], 1.5, [Palet.ROOD[3]], {"lijn": false})

## De molen in feestkleren: lampions langs de wieken, een tafel in het koren en een bleke maan erboven.
static func molen_feest(t: Penseel) -> void:
	t.ov(36.4, 8.4, 7.4, 7.4, [Palet.LICHT, WIT[0], Palet.GEEL[0], Palet.GEEL[1]], {"toon": 1})
	for q in [[34, 6], [38, 10], [36, 12]]: t.ov(q[0], q[1], 1.4, 1.2, [Palet.GEEL[1]], {"lijn": false, "op": true})
	_koren(t, 2, 44, 40, 6.0)
	t.vh([[13.6, 18], [26.4, 18], [30.4, 41], [9.6, 41]], Palet.PLEISTER, {"toon": 1})
	t.bk(8, 30, 32, 32.4, HOUT, {"toon": 2})
	_deur(t, 16.6, 41, 6.8, 8, Palet.MINT)
	t.vh([[11.6, 18.6], [14, 11], [20, 7], [26, 11], [28.4, 18.6]], Palet.DAKPAN, {"toon": 2})
	var c := Vector2(20, 17.6)
	for i in 4:
		var h := TAU * i / 4.0 + 0.5
		var r := Vector2(cos(h), sin(h))
		var d := Vector2(-r.y, r.x)
		var p := func(a: float, b: float) -> Array: return [c.x + r.x * a + d.x * b, c.y + r.y * a + d.y * b]
		t.vh([p.call(6, 0), p.call(19.4, 0), p.call(19.4, 5.2), p.call(6, 5.2)], WIT, {"toon": 0})
		t.st([p.call(0, 0), p.call(19.4, 0)], 2.0, HOUT, {"toon": 4, "lijn": false})
	for i in 4:
		var h := TAU * i / 4.0 + 0.5
		for k in 2:
			var a: float = [11.0, 18.4][k]
			t.ov(c.x + cos(h) * a + sin(h) * 1.6, c.y + sin(h) * a - cos(h) * 1.6 + 1.6, 2.1, 2.3, [Palet.ROZE, Palet.GEEL, Palet.BLAUW, Palet.ROOD][(i + k * 2) % 4], {"toon": 1})
	t.ov(c.x, c.y, 2.6, 2.6, Palet.GEEL, {"toon": 3})
	for x in [31.6, 42.0]: t.bk(x, 37, x + 1.6, 43, HOUT, {"toon": 3})
	t.vh([[29.4, 34], [44, 34], [45, 38.6], [28.6, 38.6]], [Color.WHITE, WIT[0], WIT[1]], {"toon": 0})
	for q in [[32.6, Palet.ROZE], [36.8, Palet.MINT], [41.0, Palet.GEEL]]: t.ov(q[0], 34.4, 1.9, 1.7, q[1], {"toon": 1})

# ------------------------------------------------------------------ bos

static func bosrand(t: Penseel) -> void:
	_boom(t, 11, 36, 10, Palet.LOOF, 3)
	_boom(t, 35, 34, 9.4, Palet.LOOF, 2)
	# de wegwijzer
	t.bk(21.4, 16, 25, 42, HOUT, {"toon": 3})
	t.vh([[14, 18.6], [33, 18.6], [38, 22], [33, 25.4], [14, 25.4]], HOUT, {"toon": 0})
	t.vh([[32, 28], [13, 28], [8, 31.4], [13, 34.8], [32, 34.8]], HOUT, {"toon": 1})
	t.st([[17, 22], [30, 22]], 1.2, [HOUT[4]], {"lijn": false})
	t.st([[15, 31.4], [28, 31.4]], 1.2, [HOUT[4]], {"lijn": false})

static func boomhut(t: Penseel) -> void:
	t.vh([[19, 42.6], [21, 24], [28, 24], [30, 42.6]], HOUT, {"toon": 4})
	for q in [[11, 16, 9.4, 8.4], [36, 16, 9, 8.6], [23, 9, 12, 8]]: t.ov(q[0], q[1], q[2], q[3], Palet.LOOF, {"toon": 3, "bol": true})
	t.bk(9, 27, 38, 30, HOUT, {"toon": 3})
	t.bk(14, 16.6, 33, 27.4, HOUT, {"toon": 1})
	t.vh([[23.4, 7.6], [37, 18], [10, 18]], Palet.DAKPAN, {"toon": 2})
	_raam(t, 26, 20.4, 4, 3.6, true)
	_deur(t, 17, 27, 6, 7.6, Palet.MINT)
	for x in [11.0, 16.0]: t.st([[x, 29], [x, 42]], 1.2, [HOUT[2]])
	for y in [32, 35.4, 38.8]: t.st([[11, y], [16, y]], 1.2, [HOUT[2]], {"lijn": false})

static func openplek(t: Penseel) -> void:
	t.ov(23, 31, 21, 11, Palet.GRAS, {"toon": 1})
	t.ov(23, 30, 11, 4.6, [Palet.GRAS[0]], {"lijn": false})
	for q in [[23, 24, 1.0, Palet.LILA], [10, 27, 0.9, Palet.ROZE], [36, 27, 0.9, Palet.GEEL], [6.6, 35, 0.95, Palet.BLAUW], [39, 35, 0.95, Palet.MINT], [16, 41, 1.05, Palet.ROOD], [30, 41, 1.05, Palet.ROOD]]:
		var s: float = q[2]
		t.bk(q[0] - 2.2 * s, q[1] - 6 * s, q[0] + 2.2 * s, q[1], WIT, {"toon": 1, "rond": 1})
		t.vh([[q[0] - 6.6 * s, q[1] - 5 * s], [q[0] - 5 * s, q[1] - 10 * s], [q[0], q[1] - 13 * s], [q[0] + 5 * s, q[1] - 10 * s], [q[0] + 6.6 * s, q[1] - 5 * s]], q[3], {"toon": 2})
		t.bk(q[0] - 3, q[1] - 9 * s, q[0] - 1, q[1] - 7 * s, [WIT[0]], {"lijn": false})
		t.bk(q[0] + 1.4, q[1] - 11 * s, q[0] + 3, q[1] - 9 * s, [WIT[0]], {"lijn": false})

static func holleboom(t: Penseel) -> void:
	t.vh([[4, 43], [10, 36], [11, 14], [35, 14], [36, 36], [42, 43]], HOUT, {"toon": 4})
	for q in [[15, 18, 14.4, 28], [32, 20, 32.6, 34], [29, 16, 29.4, 22]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.2, [HOUT[5]], {"op": true})
	for q in [[9, 11, 7.6, 6.6], [37, 11, 7.6, 6.6], [23, 7.6, 12, 6.6]]: t.ov(q[0], q[1], q[2], q[3], Palet.LOOF, {"toon": 3, "bol": true})
	t.bk(16.4, 25, 29.6, 43, HOUT, {"rond": 6, "toon": 1})
	t.bk(18, 26.6, 28, 43, Palet.MINT, {"rond": 5, "toon": 3})
	t.stip([[26, 36], [26, 35]], Palet.GEEL[1])
	t.ov(23, 19.4, 3.6, 3.4, [Palet.LICHT_D])
	t.st([[23, 16.6], [23, 22.4]], 1.0, [HOUT[5]], {"lijn": false})
	t.ov(38, 40, 3.6, 2.6, Palet.ROOD, {"toon": 2})

static func moeras(t: Penseel) -> void:
	t.ov(23, 34, 21, 9, Palet.MOERAS, {"toon": 4})
	t.ov(23, 33, 18, 7, [Palet.MOERAS[3]], {"lijn": false})
	for q in [[12, 36], [30, 38], [34, 31]]: t.st([[q[0] - 3, q[1]], [q[0] + 3, q[1]]], 1.0, [Palet.MOERAS[1]], {"lijn": false})
	# een kale kromme boom met drie lichtjes
	t.slinger([[13, 34], [14, 24], [19, 16], [17, 6]], 4.2, HOUT, {"toon": 5})
	t.slinger([[18, 17], [26, 12], [34, 13]], 2.8, HOUT, {"toon": 5, "lijn": false})
	t.slinger([[15, 22], [8, 17], [5, 10]], 2.4, HOUT, {"toon": 5, "lijn": false})
	for q in [[33, 21, 3.2], [24, 25, 2.6], [40, 29, 2.4]]:
		t.ov(q[0], q[1], q[2] + 1.6, q[2] + 1.6, [Color("#E3E8A6")], {"lijn": false})
		t.ov(q[0], q[1], q[2], q[2], [Palet.LICHT], {"lijn": false})
		t.ov(q[0], q[1], 1.1, 1.1, [Color.WHITE], {"lijn": false})
	for q in [[3, 32, 3.6, 20], [6, 34, 7, 24], [41, 38, 42, 26]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.4, [Palet.MOERAS[4]])

# ------------------------------------------------------------------ heuvels

static func molen(t: Penseel) -> void:
	t.vh([[15.6, 18], [30.4, 18], [35, 42], [11, 42]], Palet.PLEISTER, {"toon": 1})
	for q in [[16, 26], [28, 24], [30, 33], [14, 35]]: t.st([[q[0], q[1]], [q[0] + 3, q[1]]], 1.0, [Palet.PLEISTER[3]], {"op": true})
	t.bk(9, 31, 37, 33.4, HOUT, {"toon": 2})
	_deur(t, 19.4, 42, 7.4, 8, Palet.MINT)
	t.vh([[13.6, 18.6], [16, 11], [23, 7], [30, 11], [32.4, 18.6]], Palet.DAKPAN, {"toon": 2})
	# de wieken
	for i in 4:
		var h := TAU * i / 4.0 + 0.5
		var r := Vector2(cos(h), sin(h))
		var d := Vector2(-r.y, r.x)
		var c := Vector2(23, 17.6)
		var p := func(a: float, b: float) -> Array: return [c.x + r.x * a + d.x * b, c.y + r.y * a + d.y * b]
		t.vh([p.call(6, 0), p.call(22, 0), p.call(22, 6), p.call(6, 6)], WIT, {"toon": 0})
		t.st([p.call(0, 0), p.call(22, 0)], 2.0, HOUT, {"toon": 4, "lijn": false})
	t.ov(23, 17.6, 2.8, 2.8, Palet.GEEL, {"toon": 3})

static func molenbinnen(t: Penseel) -> void:
	_lijst(t, HOUT[5], HOUT[1])
	# een tandrad boven de molensteen
	for i in 10:
		var h := TAU * i / 10.0
		t.st([[23 + cos(h) * 7, 18.6 + sin(h) * 7], [23 + cos(h) * 10.6, 18.6 + sin(h) * 10.6]], 3.0, HOUT, {"toon": 1, "lijn": false})
	t.ov(23, 18.6, 8.4, 8.4, HOUT, {"toon": 1, "lijn": false})
	t.ov(23, 18.6, 4.4, 4.4, [HOUT[4]])
	t.ov(23, 18.6, 2.0, 2.0, Palet.GEEL, {"toon": 2, "lijn": false})
	t.bk(12.4, 30, 33.6, 36.4, Palet.STEEN, {"toon": 2, "rond": 1.6})
	t.st([[14, 33.2], [32, 33.2]], 1.0, [Palet.STEEN[4]], {"lijn": false})

static func moestuin(t: Penseel) -> void:
	for i in 3:
		t.ov(23, 33 + i * 4.4, 20 - i, 2.8, Palet.AARDE, {"toon": 3})
	for q in [[6, 31], [40, 31], [34, 31], [8, 36], [15, 36], [38, 36], [31, 36]]:
		t.vh([[q[0] - 1.8, q[1] + 1], [q[0] + 1.8, q[1] + 1], [q[0], q[1] + 4.4]], Palet.HERFST, {"toon": 2})
		for d in [-2, 0, 2]: t.st([[q[0], q[1] + 1], [q[0] + d, q[1] - 3]], 1.3, [Palet.LOOF[3]], {"lijn": false})
	# de vogelverschrikker
	t.st([[23, 40], [23, 16]], 2.4, HOUT, {"toon": 3})
	t.st([[8, 22], [38, 22]], 2.2, HOUT, {"toon": 3})
	t.vh([[11, 18.6], [35, 18.6], [35, 25], [29, 25], [30, 34], [16, 34], [17, 25], [11, 25]], Palet.BLAUW, {"toon": 2})
	t.bk(19, 27, 23, 31, Palet.ROOD, {"toon": 2})
	for x in [8.4, 37.6]: t.ov(x, 22, 3.0, 2.4, Palet.GEEL, {"toon": 2})
	t.ov(23, 13, 5.6, 5.4, Palet.ZAND, {"toon": 1, "bol": true})
	t.stip([[21, 13], [25, 13]], DONKER)
	t.stip([[21, 15], [22, 16], [23, 16], [24, 16], [25, 15]], DONKER)
	t.ov(23, 9.4, 10, 2.4, Palet.GEEL, {"toon": 3})
	t.vh([[17.6, 9], [19.4, 3], [26.6, 3], [28.4, 9]], Palet.GEEL, {"toon": 2})
	t.bk(18.4, 6.6, 27.6, 8.6, [Palet.ROOD[2]], {"op": true})

static func bijenwei(t: Penseel) -> void:
	for x in [11.0, 31.0]: t.bk(x, 36, x + 4, 42, HOUT, {"toon": 4})
	t.bk(6, 34, 40, 37.4, HOUT, {"toon": 2})
	for i in 5:
		var b: float = [15.4, 15.6, 14.0, 11.0, 6.0][i]
		t.bk(23 - b, 28.4 - i * 5.2, 23 + b, 34.6 - i * 5.2, Palet.GEEL, {"toon": 2 if i % 2 else 3, "rond": 2.8, "lijn": false})
	t.ov(23, 31, 3.6, 3.4, [DONKER])
	for q in [[5, 12], [38, 7], [41, 23]]:
		t.ov(q[0] - 1.4, q[1] - 3, 1.7, 2.2, [Palet.WATER[1]], {"lijn": false})
		t.ov(q[0] + 1.6, q[1] - 3, 1.7, 2.2, [Palet.WATER[1]], {"lijn": false})
		t.ov(q[0], q[1], 3.6, 2.6, Palet.GEEL, {"toon": 2})
		t.st([[q[0] - 1, q[1] - 2], [q[0] - 1, q[1] + 2]], 1.0, [DONKER], {"op": true})
		t.st([[q[0] + 1.2, q[1] - 2], [q[0] + 1.2, q[1] + 2]], 1.0, [DONKER], {"op": true})
	for q in [[4, 38, 0], [8, 40, 1], [38, 40, 2], [42, 37, 0], [20, 40, 2], [26, 41, 1]]: _bloem(t, q[0], q[1], [Palet.ROZE[2], WIT[0], Palet.LILA[2]][q[2]])

# ------------------------------------------------------------------ hoog en ver

static func ruine(t: Penseel) -> void:
	var r: Array = Palet.STEEN
	t.ov(23, 40, 21, 4.4, Palet.GRAS, {"toon": 3})
	t.vh([[24, 41], [24, 24], [29, 24], [29, 27], [33, 27], [33, 30], [38, 31], [38, 35], [42, 36], [42, 41]], r, {"toon": 3})
	t.vh([[6, 41], [7, 8], [10, 8], [10, 11], [13, 11], [13, 8], [17, 8], [17, 11.4], [20, 11.4], [22, 15], [25, 17], [25, 41]], r, {"toon": 2})
	t.bk(12, 17, 17, 25, [Palet.GROT[4]], {"rond": 2.4})
	t.bk(12.6, 31, 20.4, 41, [Palet.GROT[4]], {"rond": 3.6})
	for q in [[9, 14], [20, 20], [9, 28], [21, 29], [29, 32], [35, 37], [27, 38]]: t.st([[q[0], q[1]], [q[0] + 3, q[1]]], 1.0, [r[3]], {"op": true})
	for q in [[8, 39, 4, 3], [23.4, 18, 3, 2.4], [32, 28, 3, 2], [7.4, 9.6, 2, 2]]: t.ov(q[0], q[1], q[2], q[3], Palet.LOOF, {"toon": 3})
	t.bk(33, 38, 38, 42, r, {"toon": 2, "rond": 1})

static func sneeuwtop(t: Penseel) -> void:
	var r: Array = Palet.STEEN
	t.vh([[1, 42], [14, 20], [22, 5], [27, 3], [33, 14], [45, 42]], r, {"toon": 4})
	t.vh([[27, 3], [33, 14], [45, 42], [31, 42], [28, 22]], [r[3]], {"op": true})
	t.vh([[22, 5], [27, 3], [33, 14], [37, 23], [32, 21], [29, 26], [25, 21], [20, 25], [18, 20], [12, 24], [15, 19]], Palet.SNEEUW, {"toon": 1})
	t.vh([[27, 3], [33, 14], [37, 23], [32, 21], [29, 24], [28, 14]], [Color.WHITE], {"op": true})
	# de hut
	t.bk(12, 30, 26, 41, HOUT, {"toon": 2})
	t.vh([[19, 22.4], [30, 32], [8, 32]], Palet.SNEEUW, {"toon": 0})
	_raam(t, 20, 34, 3.6, 3.4, true)
	_deur(t, 14, 41, 4.4, 6.6, Palet.ROOD)
	t.ov(23, 42, 20, 2.6, Palet.SNEEUW, {"toon": 1})
	_den(t, 37, 42, 15)

## De hut van Dot, van dichtbij: een punt met een dik pak sneeuw, de rode deur, een paarse muts op de schoorsteen, en drie vlokjes die eruit komen.
static func vlokken(t: Penseel) -> void:
	t.ov(23, 42, 20, 2.8, Palet.SNEEUW, {"toon": 2})
	t.bk(9, 14, 15, 28, Palet.STEEN, {"toon": 2})
	t.ov(12, 13, 5.0, 4.4, Palet.LILA, {"toon": 4, "bol": true})
	t.ov(12, 8.6, 2.0, 1.8, Palet.LILA, {"toon": 2})
	t.vh([[24, 15], [35, 41], [13, 41]], HOUT, {"toon": 2})
	for x in [18.0, 30.0]: t.st([[x, 40], [x, 32]], 0.9, [HOUT[3]], {"op": true})
	t.vh([[24, 9], [40, 41], [34, 42], [24, 20], [14, 42], [8, 41]], Palet.SNEEUW, {"toon": 0})
	t.bk(19.4, 28, 28.6, 41, Palet.ROOD, {"toon": 2, "rond": 4.0})
	t.stip([[22, 32], [25, 32], [22, 33], [23, 33], [24, 33], [25, 33], [23, 34], [24, 34]], Palet.LICHT)
	t.stip([[27, 37]], Palet.GEEL[1])
	for q in [[22, 5], [33, 11], [40, 3]]:
		t.stip([[q[0], q[1] - 2], [q[0], q[1] - 1], [q[0], q[1] + 1], [q[0], q[1] + 2], [q[0] - 2, q[1]], [q[0] - 1, q[1]], [q[0] + 1, q[1]], [q[0] + 2, q[1]],
			[q[0] - 1, q[1] - 1], [q[0] + 1, q[1] + 1], [q[0] - 1, q[1] + 1], [q[0] + 1, q[1] - 1]], Color.WHITE)
		t.stip([[q[0], q[1]]], Palet.ROOD[2])

static func sterrenwacht(t: Penseel) -> void:
	t.ov(23, 41, 20, 4, Palet.GRAS, {"toon": 4})
	t.bk(9, 24, 37, 41, WIT, {"toon": 1})
	t.vh([[7, 25], [8.6, 16], [14, 9.4], [23, 6.6], [32, 9.4], [37.4, 16], [39, 25]], Palet.LILA, {"toon": 3, "bol": true})
	t.vh([[21, 25], [22, 7], [31, 9], [33, 25]], [Palet.LUCHT.nacht[1]])
	t.stip([[29, 13], [25, 20], [30, 21]], Palet.LICHT)
	t.st([[25, 22], [38, 7]], 5.0, Palet.GEEL, {"toon": 3})
	t.st([[36.4, 8.8], [39.4, 5.4]], 6.6, Palet.GEEL, {"toon": 2})
	t.bk(7, 24, 39, 27, Palet.LILA, {"toon": 2, "rond": 1})
	_deur(t, 13, 41, 7, 10, Palet.BLAUW)
	_raam(t, 27, 31, 5, 5, true)
	for q in [[5, 8], [13, 3], [43, 17]]: t.zet(q[0] - 1, q[1] - 1, [".l.", "lyl", ".l."])

# ------------------------------------------------------------------ aflevering 2: de plekken na de storm (alleen op kaart_afl2)

## Een groen blok, met jouw bed erin en de roze hoed erop.
static func heg(t: Penseel) -> void:
	t.vh([[4, 17], [25, 11], [42, 18], [42, 36], [22, 43], [4, 34]], Palet.NAALD, {"toon": 2})
	t.vh([[4, 17], [25, 11], [42, 18], [22, 25]], Palet.NAALD, {"toon": 1, "lijn": false, "op": true})
	t.vh([[22, 25], [42, 18], [42, 36], [22, 43]], Palet.NAALD, {"toon": 3, "lijn": false, "op": true})
	for q in [[9, 19], [15, 17], [21, 15], [16, 21], [30, 20], [7, 32], [17, 38], [27, 30], [32, 36], [37, 27], [25, 37]]: t.ov(q[0], q[1], 1.7, 1.2, Palet.LOOF, {"toon": 1, "lijn": false, "op": true})
	t.vh([[6, 22], [20, 27], [20, 36.4], [6, 31]], [HOUT[5]], {})
	t.vh([[7, 27], [19.6, 31.6], [19.6, 35.4], [7, 30.4]], WIT, {"toon": 0})
	t.vh([[11, 28.4], [19.6, 31.6], [19.6, 35], [11, 32]], Palet.ROOD, {"toon": 1, "lijn": false})
	t.st([[14, 29.6], [14, 33]], 1.4, [Palet.GEEL[1]], {"lijn": false})
	t.st([[17.4, 30.8], [17.4, 34.2]], 1.4, [Palet.BLAUW[1]], {"lijn": false})
	t.ov(8.8, 27.4, 2.2, 1.5, WIT, {"toon": 0})
	t.ov(31, 15.6, 9.6, 4.2, Palet.ROZE, {"toon": 2})
	t.ov(31, 14.6, 7.4, 2.8, [Palet.ROZE[4]], {"lijn": false})
	t.bk(14.4, 5, 18.6, 14.6, Palet.STEEN, {"toon": 4})
	t.bk(13.2, 4, 19.8, 6.8, Palet.STEEN, {"toon": 3, "rond": 1})

## Waar een heg stond: een kale plek met blad (die ligt vast op het blad van de kaart, onder het plaatje van de heg).
static func heg_kaal(t: Penseel) -> void:
	t.vh([[5, 34], [25, 27], [42, 34], [22, 43]], Palet.AARDE, {"toon": 1})
	t.vh([[10, 34], [25, 29.4], [37, 34], [22, 40.4]], [Palet.AARDE[0]], {"lijn": false})
	for q in [[9, 33, 1], [15, 30, 2], [33, 31, 1], [38, 35, 3], [29, 39, 2], [18, 40, 1], [24, 34, 2], [30, 35, 1], [13, 37, 3]]: t.ov(q[0], q[1], 1.8, 1.2, Palet.HERFST, {"toon": q[2], "lijn": false})

## De grote tent: rood met wit, een vlaggetje, en een donkere opening.
static func tent(t: Penseel) -> void:
	t.bk(6, 24, 40, 39, WIT, {"toon": 0})
	for x in [6, 17.4, 28.8]: t.bk(x, 24, x + 5.7, 39, [Palet.ROOD[2]], {"op": true, "lijn": false})
	t.ov(23, 39, 17, 3.6, WIT, {"toon": 1, "op": true})
	t.vh([[16, 41.6], [23, 24], [30, 41.6]], [Palet.GROT[4]], {})
	t.vh([[23, 6], [43.6, 23], [40, 27], [6, 27], [2.4, 23]], WIT, {"toon": 0})
	for q in [[2.4, 9.6], [17.4, 28.6], [36.4, 43.6]]: t.vh([[23, 6], [q[1], 27], [q[0], 27]], [Palet.ROOD[2]], {"op": true})
	for i in 6: t.ov(6.4 + i * 6.7, 26.6, 3.0, 2.2, [Palet.MINT, Palet.LILA][i % 2], {"toon": 2, "lijn": false})
	t.st([[23, 7], [23, 1.4]], 1.2, [HOUT[4]])
	t.vh([[23.4, 1.2], [31, 3.2], [23.4, 5.2]], Palet.GEEL, {"toon": 2})

## Een rond lijstje: de blauwe pet van Rem achter zijn hendel, en het vuurdeurtje.
static func loc(t: Penseel) -> void:
	_lijst(t, HOUT[2], HOUT[4])
	t.ov(23, 20, 9.4, 9.4, Palet.GEEL, {"toon": 4})
	t.ov(23, 20.6, 5.4, 5.4, [Palet.LICHT_D])
	t.ov(23, 21.6, 3.2, 3.2, [Palet.LICHT], {"lijn": false})
	t.ov(15.4, 31.6, 6.0, 5.2, WIT, {"toon": 0})
	for x in [12.6, 18.2]: t.bk(x - 1, 28.4, x + 1, 35, [Palet.STEEN[5]], {"lijn": false})
	t.bk(9.6, 23, 21.2, 28, Palet.BLAUW, {"toon": 3, "rond": 2})
	t.vh([[8, 27.4], [16, 27.4], [15, 29.6], [7, 29.4]], Palet.BLAUW, {"toon": 4})
	t.st([[29, 37], [34, 20]], 2.4, HOUT, {"toon": 1})
	t.ov(34.4, 18.8, 2.6, 2.6, Palet.ROOD, {"toon": 2})

## De put met het rode dak, en dwars erdoorheen de lange gedekte tafel.
static func markt_tafel(t: Penseel) -> void:
	for x in [6.0, 40.0]: t.st([[x, 33], [x, 42]], 2.2, HOUT, {"toon": 3})
	for x in [15.4, 30.6]: t.st([[x, 28], [x, 15]], 2.2, HOUT, {"toon": 3})
	t.vh([[23, 2], [37, 17], [9, 17]], Palet.DAKPAN, {"toon": 2})
	t.stip([[18, 13], [23, 9], [28, 13], [20, 7], [25, 15], [14, 15], [32, 15]], Palet.DAKPAN[3])
	for q in [[21, 24], [25.4, 21.4]]: t.ov(q[0], q[1], 2.6, 2.0, WIT, {"toon": 0, "lijn": false})
	t.vh([[4, 27], [42, 27], [45, 33.6], [1, 33.6]], WIT, {"toon": 0})
	t.vh([[1, 33.6], [45, 33.6], [44, 38], [2, 38]], WIT, {"toon": 1})
	for i in 3: t.vh([[3.4 + i * 7.0, 27], [6.6 + i * 7.0, 27], [5.6 + i * 7.2, 38], [2.2 + i * 7.2, 38]], [Palet.GEEL[2]], {"op": true, "lijn": false})
	for i in 3: t.vh([[25.4 + i * 6.4, 27], [28.6 + i * 6.2, 27], [30.4 + i * 6.2, 38], [27.0 + i * 6.4, 38]], [Palet.MINT[2]], {"op": true, "lijn": false})
	t.ov(23, 29.6, 7.6, 2.6, Palet.STEEN, {"toon": 2})
	t.ov(23, 29.4, 5.4, 1.5, [Palet.GEEL[3]], {"lijn": false})
	for x in [7.0, 13.0, 33.0, 39.0]: t.ov(x, 30.2, 2.2, 1.2, WIT, {"toon": 0})

## De boom, met een paraplu waar het dak was en draden naar alle kanten.
static func boomhut_lijn(t: Penseel) -> void:
	t.vh([[19, 42.6], [21, 26], [28, 26], [30, 42.6]], HOUT, {"toon": 4})
	for q in [[9, 20, 8.4, 7.6], [38, 19, 7.6, 7.6]]: t.ov(q[0], q[1], q[2], q[3], Palet.LOOF, {"toon": 3, "bol": true})
	t.bk(9, 28, 38, 31, HOUT, {"toon": 3})
	t.bk(16, 18, 31, 28.4, HOUT, {"toon": 4})
	for y in [20.6, 24.2]: for x in [18.6, 22.0, 25.4]: t.stip([[int(x), int(y)], [int(x) + 1, int(y)]], Palet.GEEL[1])
	t.st([[23.4, 20], [23.4, 3]], 1.4, HOUT, {"toon": 2})
	t.vh([[23.4, 3], [36, 9], [41, 16.6], [6, 16.6], [11, 9]], WIT, {"toon": 0})
	for q in [[6, 13], [20, 27], [34, 41]]: t.vh([[23.4, 3], [q[1], 16.6], [q[0], 16.6]], [Palet.ROOD[2]], {"op": true})
	for q in [[[31, 22], [38, 27], [45, 24]], [[16, 22], [8, 28], [1, 25]], [[31, 26], [38, 35], [44, 37]]]: t.slinger(q, 1.0, [HOUT[5]], {"lijn": false})
	for q in [[43, 22], [2, 23.4], [42, 36]]: t.bk(q[0] - 1.8, q[1], q[0] + 1.8, q[1] + 4, Palet.STEEN, {"toon": 1})
	for x in [11.0, 16.0]: t.st([[x, 30], [x, 42]], 1.2, [HOUT[2]])
	for y in [33, 36.4, 39.8]: t.st([[11, y], [16, y]], 1.2, [HOUT[2]], {"lijn": false})

## De boot van Roest, scheef op de planken.
static func haven_kade(t: Penseel) -> void:
	for i in 4: t.vh([[1, 33 + i * 2.8], [45, 33 + i * 2.8], [45, 35.8 + i * 2.8], [1, 35.8 + i * 2.8]], HOUT, {"toon": 2 + i % 2})
	t.st([[21, 32], [25, 4]], 2.2, HOUT, {"toon": 3})
	t.vh([[27, 5], [39.6, 28.6], [24, 26]], Palet.DAKPAN, {"toon": 2})
	t.vh([[22.4, 9], [19.4, 26], [8.6, 24]], WIT, {"toon": 0})
	t.vh([[25, 2], [32.6, 5], [24.4, 6.6]], Palet.GEEL, {"toon": 2})
	t.vh([[3, 24], [43, 31], [36, 40.4], [9, 35.6]], Palet.BLAUW, {"toon": 3})
	t.vh([[3, 24], [43, 31], [41.6, 33.8], [4.6, 27.2]], [WIT[0]], {"lijn": false})
	for q in [[13.0, 31.4], [20.0, 32.8], [27.0, 34.2]]: t.ov(q[0], q[1], 1.5, 1.5, [Palet.GEEL[1]], {"lijn": false})
	for x in [12.0, 32.0]:
		t.ov(x, 41, 4.4, 3.4, HOUT, {"toon": 1})
		t.ov(x, 41, 2.0, 1.6, [HOUT[4]], {"lijn": false})

# ------------------------------------------------------------------ aflevering 4: de lange nacht (alleen op kaart_afl4; de kaart maakt er zelf nacht van, zie kaarten.gd)

const NACHT := [Color("#4A5390"), Color("#3B4379"), Color("#2C3364"), Color("#232950")]

static func _maantje(t: Penseel, x: float, y: float, r := 4.6) -> void:
	t.ov(x, y, r, r, Palet.GEEL, {"toon": 0})
	for q in [[-0.3, -0.3, 0.26], [0.36, 0.1, 0.32], [-0.2, 0.46, 0.22]]: t.ov(x + q[0] * r, y + q[1] * r, q[2] * r, q[2] * r, [Palet.GEEL[1]], {"lijn": false, "op": true})

static func _sneeuwvoet(t: Penseel, rx := 21.0) -> void: t.ov(23, 41, rx, 3.6, Palet.SNEEUW, {"toon": 1})

## Een berg met een hoge, scheve spleet; erin staat jouw bed op een kar.
static func kristalgang(t: Penseel) -> void:
	t.vh([[1, 42], [6, 25], [14, 12], [24, 4], [32, 9], [40, 23], [45, 42]], Palet.GROT, {"toon": 1})
	t.vh([[6, 25], [14, 12], [24, 4], [32, 9], [37, 18], [32, 15.6], [28, 20], [23, 13], [17, 21], [12, 19]], Palet.SNEEUW, {"toon": 0})
	t.vh([[8, 41.6], [13, 27], [24, 16.6], [33, 24], [39, 41.6]], NACHT, {"toon": 2})
	t.st([[7, 41], [40, 41]], 1.4, Palet.STEEN, {"toon": 2, "lijn": false})
	for q in [[12, 33], [35, 31], [27, 21]]: t.zet(q[0], q[1], [".l.", "lll", ".l."], {"l": Palet.LICHT_D})
	for x in [15.0, 31.0]:
		t.ov(x, 38.6, 3.2, 3.2, HOUT, {"toon": 4})
		t.ov(x, 38.6, 1.2, 1.2, [Palet.GEEL[2]], {"lijn": false})
	t.bk(11, 33.4, 35, 36.6, HOUT, {"toon": 2})
	t.bk(12, 28, 34, 33.4, WIT, {"toon": 0, "rond": 1})
	t.bk(19, 27, 34, 32.6, Palet.ROOD, {"toon": 2, "rond": 1})
	for q in [[22.6, WIT[0]], [25.8, Palet.MINT[2]], [29.0, Palet.GEEL[2]], [32.0, Palet.BLAUW[2]]]: t.st([[q[0], 27.8], [q[0], 32.2]], 1.6, [q[1]], {"lijn": false, "op": true})
	t.ov(15.4, 27.6, 3.4, 2.0, WIT, {"toon": 0})

## Een rondje licht op de sneeuw met een lantaarn, en drie soorten sporen.
static func sporenveld(t: Penseel) -> void:
	t.ov(23, 32, 21.6, 10.6, Palet.SNEEUW, {"toon": 2})
	t.ov(23, 32, 17.6, 8.2, [Palet.LICHT], {"lijn": false})
	t.ov(23, 32, 12.4, 5.6, [Palet.GEEL[0]], {"lijn": false})
	for q in [[37, 27.4], [33.6, 31.6], [38.6, 33.0]]:
		t.ov(q[0], q[1], 1.9, 1.3, [Palet.BLAUW[4]], {"lijn": false})
	t.slinger([[17, 34], [12, 36.6], [6, 34.6]], 1.6, [Palet.BLAUW[4]], {"lijn": false})
	for q in [[24, 38], [27, 39], [30, 38], [33, 38.4]]: t.stip([[q[0], int(q[1])], [q[0] + 1, int(q[1]) + 1]], Palet.BLAUW[5])
	t.st([[21, 33], [21, 14]], 2.4, Palet.GROT, {"toon": 3})
	t.bk(17.6, 32, 24.4, 34.6, Palet.GROT, {"toon": 3, "rond": 1})
	t.vh([[16, 13.4], [14.4, 5.4], [27.6, 5.4], [26, 13.4]], [Palet.LICHT, Palet.LICHT, Palet.LICHT_D], {"toon": 1})
	t.bk(19.4, 7.6, 22.6, 12.6, [Palet.VUUR], {"lijn": false})
	t.vh([[12.6, 5.8], [21, 0.6], [29.4, 5.8]], Palet.GROT, {"toon": 2})

## De put met een bed ernaast, en de maan erboven.
static func markt_zaal(t: Penseel) -> void:
	_sneeuwvoet(t)
	_maantje(t, 36, 8.6, 6.0)
	t.bk(5, 16, 7, 32, HOUT, {"toon": 3})
	t.bk(17, 16, 19, 32, HOUT, {"toon": 3})
	t.vh([[1, 18], [12, 6], [23, 18]], Palet.ROOD, {"toon": 2})
	t.vh([[5.4, 13.6], [12, 6], [18.6, 13.6], [12, 12]], Palet.SNEEUW, {"toon": 0})
	t.bk(3, 29, 21, 40, Palet.STEEN, {"toon": 2, "rond": 2})
	for q in [[6, 33], [13, 32], [9, 37], [16, 36]]: t.st([[q[0], q[1]], [q[0] + 3, q[1]]], 1.0, [Palet.STEEN[4]], {"op": true})
	t.bk(20, 22, 22.4, 42, HOUT, {"toon": 3, "rond": 1})
	t.bk(42.6, 29, 45, 42, HOUT, {"toon": 3, "rond": 1})
	t.bk(22, 32, 43, 38, WIT, {"toon": 0})
	t.ov(26.4, 29.8, 4.2, 2.8, WIT, {"toon": 0})
	t.ov(36, 31.4, 7.4, 6.2, Palet.LILA, {"toon": 2, "bol": true})
	t.bk(28.4, 31.4, 43.4, 38.4, Palet.LILA, {"toon": 2, "rond": 1.4})
	for q in [[31, 34], [36, 30], [40, 35], [35, 36]]: t.ov(q[0], q[1], 1.2, 1.2, [Palet.GEEL[1]], {"lijn": false, "op": true})

## De molen met een slaapmuts op, en een deken van lapjes om.
static func molen_deken(t: Penseel) -> void:
	_sneeuwvoet(t)
	t.vh([[15.6, 18], [30.4, 18], [35, 42], [11, 42]], Palet.PLEISTER, {"toon": 1})
	t.vh([[12.6, 29], [33.4, 29], [38.6, 42], [7.4, 42]], Palet.LILA, {"toon": 1})
	var kl := [Palet.LILA[2], Palet.GEEL[2], Palet.GRAS[3], Palet.ROZE[2], Palet.BLAUW[2]]
	t.verf(Rect2i(6, 30, 35, 13), func(x: int, y: int, k: Color): return kl[posmod(x / 6 + y / 5 * 2, 5)] if k in Palet.LILA else k)
	t.slinger([[12, 29], [17, 31], [23, 29.4], [29, 31], [34, 29]], 3.0, WIT, {"toon": 0})
	t.bk(20.6, 22, 25.4, 27, [Palet.LICHT_D], {"rond": 1})
	for s: float in [-1.0, 1.0]:                                 # de wieken liggen slap op de deken, als twee armen
		t.vh([[23 + s * 3, 29], [23 + s * 17, 35], [23 + s * 14.6, 40.4], [23 + s * 1.4, 34]], WIT, {"toon": 0})
		for k: float in [6.0, 9.4, 12.8]: t.st([[23 + s * k, 30.4 + k * 0.42 - 0.6], [23 + s * (k - 1.8), 35.0 + k * 0.42 - 0.8]], 0.9, [HOUT[2]], {"lijn": false, "op": true})
		t.st([[23, 27.8], [23 + s * 18, 35]], 2.0, HOUT, {"toon": 4})
	t.ov(23, 28.4, 2.6, 2.6, Palet.GEEL, {"toon": 3})
	t.vh([[12, 18], [15.4, 9], [22, 3.6], [31, 3.4], [39, 10], [36, 12], [31, 10], [33, 18]], [Palet.LUCHT.nacht[5], Palet.LUCHT.nacht[4], Palet.LUCHT.nacht[3], Palet.LUCHT.nacht[2]], {"toon": 1})
	for q in [[19, 12], [24, 7], [28, 13], [33, 7]]: t.stip([[q[0], q[1] - 1], [q[0] - 1, q[1]], [q[0], q[1]], [q[0] + 1, q[1]], [q[0], q[1] + 1]], Palet.GEEL[1])
	t.bk(10.6, 15.8, 34.6, 20, Palet.GEEL, {"toon": 2, "rond": 1.8})
	var ster: Array = []
	for i in 10: ster.append([38.6 + sin(i * PI / 5) * (6.0 if i % 2 == 0 else 3.0), 13.4 - cos(i * PI / 5) * (6.0 if i % 2 == 0 else 3.0)])
	t.vh(ster, Palet.GEEL, {"toon": 2})

## Het oude kasteel met een rood doek ervoor, opzij gebonden, en een rijtje lichtjes.
static func ruine_toneel(t: Penseel) -> void:
	var r: Array = Palet.STEEN
	_sneeuwvoet(t)
	t.vh([[30, 40], [30, 6], [33, 6], [33, 9], [36, 9], [36, 6], [39, 6], [39, 9], [42, 9], [42, 40]], r, {"toon": 3})
	t.vh([[4, 40], [4, 14], [8, 14], [8, 17], [12, 17], [12, 14], [16, 14], [16, 17], [20, 17], [20, 14], [24, 14], [24, 17], [31, 17], [31, 40]], r, {"toon": 2})
	t.st([[36, 6], [36, 0.6]], 1.2, [HOUT[4]])
	t.vh([[36.4, 0.4], [43, 2.4], [36.4, 4.4]], Palet.GEEL, {"toon": 2})
	_raam(t, 34.4, 14, 3.4, 5, true)
	t.bk(8, 21, 31, 40, NACHT, {"toon": 1})
	t.bk(15.4, 27, 23.6, 38, Palet.GEEL, {"toon": 2, "rond": 2})
	t.bk(17.6, 30, 21.4, 38, [Palet.ROOD[2]], {"lijn": false})
	t.vh([[7, 20], [19.4, 20], [16, 26], [10.6, 31], [12, 40], [7, 40]], Palet.ROOD, {"toon": 2})
	t.vh([[32, 20], [19.6, 20], [23, 26], [28.4, 31], [27, 40], [32, 40]], Palet.ROOD, {"toon": 2})
	for q in [[[9.6, 22], [9, 39]], [[14, 22], [11.6, 28]], [[29.4, 22], [30, 39]], [[25, 22], [27.4, 28]]]: t.st(q, 1.1, [WIT[1]], {"lijn": false, "op": true})
	t.bk(5.6, 18.4, 33.4, 21.4, HOUT, {"toon": 3, "rond": 1})
	t.bk(3, 38.4, 36, 42, HOUT, {"toon": 2})
	for x in [7, 13, 19, 25, 31]: t.zet(x, 37, ["ll", "vv"], {"l": Palet.LICHT, "v": Palet.VUUR})

## Binnen in de koepel, dus in een rond lijstje: hout, een spleet met sterren, en de grote blauwe kijker.
static func koepel(t: Penseel) -> void:
	_lijst(t, HOUT[1], HOUT[3])
	for x in [13.0, 20.0]: t.st([[x, 9], [x, 29]], 1.0, [HOUT[2]], {"lijn": false, "op": true})
	t.vh([[24, 7.0], [38.4, 14.6], [35, 25], [22, 19]], [NACHT[2]], {"op": true})
	t.stip([[27, 12], [33, 14], [35, 20], [30, 10]], Palet.LICHT)
	t.st([[17.6, 38], [20, 28]], 2.6, HOUT, {"toon": 4})
	t.st([[27, 38], [22, 28]], 2.6, HOUT, {"toon": 4})
	t.st([[12.6, 32.6], [25.6, 20.6]], 8.0, Palet.BLAUW, {"toon": 2})
	t.st([[13.0, 32.2], [13.4, 31.8]], 9.0, Palet.GEEL, {"toon": 3})
	t.st([[25.8, 20.5], [26.6, 19.8]], 10.6, Palet.GEEL, {"toon": 2})
	t.ov(28.6, 18.0, 2.6, 5.4, [Palet.WATER[1]], {"hoek": 47.0})

## Een bank op de rand van de wereld: erachter alleen lucht in de kleur van de ochtend.
static func zonhalte(t: Penseel) -> void:
	t.ov(23, 23, 21, 20, [Palet.GEEL[1]])
	t.verf(Rect2i(0, 0, 46, 46), func(_x: int, y: int, k: Color): return (Palet.LILA[1] if y < 9 else (Palet.ROZE[1] if y < 16 else (Palet.HERFST[1] if y < 24 else Palet.GEEL[1]))) if k == Palet.GEEL[1] else k)
	t.vh([[1, 33], [9, 31.6], [23, 33], [37, 31.6], [45, 33], [42, 41], [30, 44], [16, 44], [4, 41]], Palet.SNEEUW, {"toon": 0})
	t.bk(36.6, 14, 38.8, 39, HOUT, {"toon": 4})
	t.bk(32.4, 20, 43, 27.6, WIT, {"toon": 0, "rond": 1})
	t.st([[34.6, 22.6], [39, 22.6]], 1.0, [DONKER], {"lijn": false})
	t.st([[34.6, 25], [40.6, 25]], 1.0, [DONKER], {"lijn": false})
	t.ov(37.7, 13, 6.4, 6.4, WIT, {"toon": 0})
	t.ov(37.7, 13, 4.8, 4.8, [Palet.BLAUW[2]], {"lijn": false})
	t.ov(37.7, 13, 2.6, 2.6, [Palet.GEEL[1]], {"lijn": false})
	var rug: Array = []                                          # de bank: een ronde rug met een zonnetje erop, zoals op de plek
	for i in 13: rug.append([17.6 + cos(PI + PI * i / 12.0) * 14.6, 32 + sin(PI + PI * i / 12.0) * 13.6])
	t.vh(rug, HOUT, {"toon": 3})
	for i in 7:
		var a := PI + PI * (i + 0.5) / 7.0
		t.st([[17.6 + cos(a) * 6.0, 32 + sin(a) * 6.0], [17.6 + cos(a) * 12.4, 32 + sin(a) * 11.6]], 1.9, [Palet.GEEL[2]], {"lijn": false, "op": true})
	t.ov(17.6, 32, 4.6, 4.6, [Palet.GEEL[1]], {"lijn": false})
	t.bk(2.4, 31.4, 33, 34.8, HOUT, {"toon": 1, "rond": 1})
	for x in [5.0, 28.0]: t.bk(x, 34.6, x + 2.4, 40, HOUT, {"toon": 4})

# ------------------------------------------------------------------ aflevering 5: het regent post

const BRIEF := [Color("#FFFDF6"), Color("#F6F1EA"), Color("#E3DDE2"), Color("#C4BCC9"), Color("#9A90A6")]

static func _envelop(t: Penseel, x: float, y: float, b: float, h: float, hoek := 0.0, zegel := true) -> void:
	var om := func(p: Array) -> Array: return p.map(func(q: Array) -> Array:
		var w := Vector2(q[0], q[1]).rotated(hoek) + Vector2(x, y)
		return [w.x, w.y])
	if b < 5.0:                                                                  # klein: een licht randje in plaats van een donker, anders loopt het dicht
		t.vh(om.call([[-b - 0.9, -h - 0.9], [b + 0.9, -h - 0.9], [b + 0.9, h + 0.9], [-b - 0.9, h + 0.9]]), [BRIEF[3]], {"lijn": false})
		t.vh(om.call([[-b, -h], [b, -h], [b, h], [-b, h]]), [Color.WHITE], {"lijn": false})
		t.st(om.call([[-b, -h], [0, h * 0.2], [b, -h]]), 0.9, [BRIEF[3]], {"lijn": false, "op": true})
		if zegel: t.stip([[int(x), int(y + 0.6)], [int(x) + 1, int(y + 0.6)], [int(x), int(y + 0.6) + 1], [int(x) + 1, int(y + 0.6) + 1]], Palet.ROOD[2])
		return
	t.vh(om.call([[-b, -h], [b, -h], [b, h], [-b, h]]), BRIEF, {"toon": 0, "glad": true})
	t.st(om.call([[-b + 0.6, -h + 0.6], [0, h * 0.3], [b - 0.6, -h + 0.6]]), 1.0, [BRIEF[3]], {"lijn": false, "op": true})
	if zegel: t.ov(x, y + 0.6, 1.5, 1.5, [Palet.ROOD[2]], {"lijn": false})

## De brievenbus met een ruitje in zijn buik: daar staat jouw bed.
static func busbuik(t: Penseel) -> void:
	var r: Array = Palet.ROOD
	t.ov(23, 42, 12, 2.6, Palet.GRAS, {"toon": 3})
	t.bk(19, 34, 27, 42, Palet.STEEN, {"toon": 4})
	_envelop(t, 13, 7.6, 6.4, 4.2, -0.35)
	t.bk(3.6, 8, 42.4, 38, r, {"toon": 2, "rond": 8})
	t.bk(3.6, 8, 42.4, 15, r, {"toon": 1, "rond": 6, "lijn": false})
	t.bk(10, 10.6, 36, 13.8, [Palet.HOUT[6]], {"rond": 1.4})                       # de gleuf
	_envelop(t, 28.6, 8.0, 6.0, 4.0, 0.22, false)
	t.ov(23, 26.4, 13.6, 10.4, Palet.GEEL, {"toon": 3})
	t.ov(23, 26.4, 11.8, 8.8, [Palet.LICHT])
	for q in [[15, 22], [21, 20], [28, 20.6], [32, 24]]: t.bk(q[0], q[1], q[0] + 3.6, q[1] + 2.4, [Color.WHITE], {"lijn": false, "op": true})
	t.bk(14, 28, 33, 32, WIT, {"toon": 1, "rond": 1})                             # het bed
	t.bk(14.4, 25.4, 19, 28.6, WIT, {"toon": 0, "rond": 1.4})
	for i in 5: t.bk(20 + i * 2.6, 26.6, 22.6 + i * 2.6, 31, [[Palet.ROOD[2], WIT[0], Palet.MINT[2], Palet.GEEL[2], Palet.BLAUW[2]][i]], {"lijn": false})

## De put met een duin van brieven ertegen en een wolkje van papier aan zijn dak.
static func markt_papier(t: Penseel) -> void:
	t.ov(23, 41.4, 21.6, 3.4, Palet.ZAND, {"toon": 2})
	t.bk(9, 27, 11.4, 34, HOUT, {"toon": 3})
	t.bk(24.6, 27, 27, 34, HOUT, {"toon": 3})
	t.ov(18, 38, 11, 4.4, Palet.STEEN, {"toon": 3})
	t.bk(7, 32, 29, 38.4, Palet.STEEN, {"toon": 2, "lijn": false})
	t.ov(18, 32.4, 11, 3.0, Palet.STEEN, {"toon": 1})
	t.ov(18, 32.8, 8, 1.8, [Palet.WATER[4]])
	for q in [[10, 35.4], [16, 37.4], [22, 36]]: t.st([[q[0], q[1]], [q[0] + 3, q[1]]], 1.0, [Palet.STEEN[4]], {"op": true})
	t.vh([[18, 12], [31, 26], [5, 26]], Palet.DAKPAN, {"toon": 2})
	for q in [[10, 23], [15, 24], [20, 23], [25, 24], [14, 20], [19, 19]]: t.st([[q[0], q[1]], [q[0] + 2, q[1]]], 1.0, [Palet.DAKPAN[3]], {"op": true})
	for q in [[10, 9.6, 6.4, 4.4], [18, 6.6, 7.6, 5.2], [26, 9.0, 6.8, 4.6]]: t.ov(q[0], q[1], q[2], q[3], BRIEF, {"toon": 0, "bol": true})
	for q in [[11.4, 8.6, 0.2], [24, 7.6, -0.15]]: _envelop(t, q[0], q[1], 4.2, 2.8, q[2])
	for q in [[33, 38.4, 9.8, 5.0], [38, 33, 6.4, 6.0], [33, 31, 5.0, 4.0]]: t.ov(q[0], q[1], q[2], q[3], BRIEF, {"toon": 1, "bol": true})
	for q in [[36.6, 31.6, -0.2], [30, 39.0, -0.15], [39.4, 38.4, 0.2]]: _envelop(t, q[0], q[1], 4.2, 2.8, q[2])

## Onder in de put: een ronde schacht, een cirkel licht en de grote emmer aan zijn touw.
static func putbodem(t: Penseel) -> void:
	t.ov(23, 23, 20, 20, Palet.STEEN, {"toon": 3})
	for i in 14:                                                                 # de stenen rand
		var a := TAU * i / 14.0
		t.st([[23 + cos(a) * 15.6, 23 + sin(a) * 15.6], [23 + cos(a) * 19.6, 23 + sin(a) * 19.6]], 1.0, [Palet.STEEN[5]], {"op": true, "lijn": false})
	t.ov(23, 23, 15.8, 15.8, [Color("#6E8B84")])
	for q in [[10, 20], [14, 26], [31, 25], [34, 19], [12, 14], [32, 13]]: t.bk(q[0], q[1], q[0] + 4, q[1] + 2.4, [Color("#5C7A76")], {"op": true, "lijn": false, "rond": 1})
	t.ov(23, 13, 8.4, 4.6, [Palet.LICHT])
	t.ov(23, 13, 6.4, 3.2, [Color.WHITE], {"lijn": false})
	t.verf(Rect2i(6, 31, 34, 10), func(x: int, y: int, k: Color): return (Palet.WATER[3] if (x + y * 3) % 9 else Palet.WATER[1]) if k == Color("#6E8B84") or k == Color("#5C7A76") else k)
	t.st([[23, 12], [23, 24]], 1.4, [HOUT[1]])
	t.ring(23, 25, 6.4, 5.4, 1.2, [HOUT[5]], {"van": 180, "tot": 360})
	t.vh([[15.6, 25], [30.4, 25], [28.6, 35], [17.4, 35]], HOUT, {"toon": 2})
	t.ov(23, 25, 7.4, 1.9, [HOUT[5]])
	for y in [28.0, 32.4]: t.st([[16.4, y], [29.6, y]], 1.2, [Palet.STEEN[2]], {"op": true, "lijn": false})
	for q in [[10.6, 25, 0], [35.4, 24, 1]]: t.ov(q[0], q[1], 1.5, 1.5, [Palet.LICHT_D], {"lijn": false})

## Het glazen huisje, en het groen groeit door het dak.
static func kas_oerwoud(t: Penseel) -> void:
	var g: Array = Palet.LOOF
	t.ov(23, 41, 21, 3.4, Palet.GRAS, {"toon": 3})
	for q in [[[23, 22], [20, 12], [11, 7], [3.6, 10.6]], [[24, 22], [27, 11], [36, 5.6], [43, 9]], [[23, 20], [23.6, 9], [21, 1.8]]]: t.slinger(q, 5.0, g, {"toon": 3})
	t.vh([[4, 41], [4, 25], [23, 13], [42, 25], [42, 41]], Palet.MINT, {"toon": 2})
	t.vh([[6.6, 39], [6.6, 26.4], [23, 16.2], [39.4, 26.4], [39.4, 39]], [Palet.WATER[0]], {"lijn": false})
	for q in [[10, 36, 5.6, 5], [16, 30, 6, 6], [30, 30, 6.4, 6.6], [36, 36, 5, 5], [23, 24, 6, 5]]: t.ov(q[0], q[1], q[2], q[3], g, {"toon": 2, "bol": true, "op": true})
	for x in [14.6, 31.4]: t.st([[x, 40], [x, 21.6]], 1.6, Palet.MINT, {"toon": 1, "lijn": false})
	t.st([[5, 26.4], [41, 26.4]], 1.6, Palet.MINT, {"toon": 1, "lijn": false})
	for q in [[13, 15.4, 5.6, 4.0], [33, 14.6, 6.0, 4.2], [23, 11.4, 6.2, 5.0]]: t.ov(q[0], q[1], q[2], q[3], g, {"toon": 1, "bol": true})
	for q in [[9.6, 11.6], [37.4, 12], [27.8, 16.4], [17.6, 9.4]]: t.ov(q[0], q[1], 2.5, 2.5, Palet.ROOD, {"toon": 2, "bol": true})
	t.bk(19, 29, 27, 41, Palet.MINT, {"toon": 3, "rond": 1.4})
	t.bk(20.8, 31, 25.2, 39, [g[0]], {"lijn": false})

## De boot op het droge: scheef op het zand, zonder een druppel water.
static func haven_leeg(t: Penseel) -> void:
	t.ov(23, 38, 22, 6.4, Palet.ZAND, {"toon": 1})
	for q in [[4, 38, 11], [15, 42, 24], [32, 41, 41]]: t.slinger([[q[0], q[1]], [(q[0] + q[2]) / 2.0, q[1] - 1.2], [q[2], q[1]]], 1.0, [Palet.ZAND[3]], {"op": true, "lijn": false})
	var om := func(p: Array) -> Array: return p.map(func(q: Array) -> Array:
		var w := (Vector2(q[0], q[1]) - Vector2(22, 36)).rotated(0.24) + Vector2(21, 35.4)
		return [w.x, w.y])
	t.st(om.call([[21, 34], [21, 5]]), 2.2, HOUT, {"toon": 3})
	t.vh(om.call([[23, 7], [38.6, 26.6], [23, 26.6]]), Palet.DAKPAN, {"toon": 2})
	t.vh(om.call([[27, 16], [31.4, 16.6], [31, 21], [27, 20.4]]), [Palet.GEEL[1]], {"op": true})
	t.vh(om.call([[19, 11], [19, 26], [8.4, 26]]), WIT, {"toon": 0})
	t.vh(om.call([[2.6, 28.4], [41.4, 27], [36, 38], [9, 38]]), Palet.BLAUW, {"toon": 3})
	t.vh(om.call([[2.6, 28.4], [41.4, 27], [40.4, 30.4], [4, 31.4]]), [WIT[0]], {"lijn": false})
	for x in [13.0, 20.0, 27.0]: t.ov(om.call([[x, 34.4]])[0][0], om.call([[x, 34.4]])[0][1], 1.5, 1.5, [Palet.GEEL[1]], {"lijn": false})
	t.zet(4, 38, ["..r..", ".rrr.", "rrrrr", ".rrr.", ".r.r."], {"r": Palet.HERFST[2]})                    # een zeester
	t.ov(38, 40.4, 4.6, 1.9, Palet.WATER, {"toon": 2})                             # het laatste plasje

## De theepot met de reuzenmuts, en een kikker op zijn blad.
static func moeras_pot(t: Penseel) -> void:
	t.ov(23, 36, 21.6, 7.4, Palet.MOERAS, {"toon": 3})
	t.ov(23, 35.4, 19, 5.6, [Palet.WATER[3]], {"lijn": false})
	for q in [[2.6, 34, 3.4, 20], [43, 35, 42.4, 22]]:
		t.st([[q[0], q[1]], [q[2], q[3]]], 1.4, [Palet.MOERAS[4]])
		t.st([[q[2], q[3]], [q[2], q[3] + 4]], 2.6, HOUT, {"toon": 5})
	t.ring(36.4, 24, 6.4, 7, 2.6, Palet.BLAUW, {"toon": 2})
	t.vh([[14, 31], [2.6, 19], [7.6, 16.4], [17, 23]], Palet.BLAUW, {"toon": 2})
	t.ov(4.8, 17.6, 3.0, 1.9, Palet.HERFST, {"toon": 2})
	t.ov(24, 27, 13.4, 9.0, Palet.BLAUW, {"toon": 1, "bol": true})
	t.vh([[9.6, 25.6], [11.4, 14], [17.4, 6.4], [24, 4.4], [31, 6.8], [36.6, 14], [38.4, 25.6]], Palet.GEEL, {"toon": 2})
	t.vh([[10.2, 19.6], [37.8, 19.6], [37, 14.4], [11.2, 14.4]], [Palet.ROZE[2]], {"op": true})
	for y in [14.0, 20.0]: t.st([[9, y], [39, y]], 1.4, [WIT[0]], {"op": true, "lijn": false})
	t.bk(8.8, 24, 39.2, 27.6, Palet.GEEL, {"toon": 3, "rond": 1.4})
	t.ov(24, 4.6, 4.6, 4.0, Palet.ROZE, {"toon": 1, "bol": true})
	t.bk(18.6, 27.6, 25, 35, Palet.MINT, {"toon": 4, "rond": 2.4})
	t.ov(22, 31, 1.4, 1.4, [Palet.GEEL[2]], {"lijn": false})
	t.ov(34.6, 39.6, 7.4, 2.4, Palet.LOOF, {"toon": 2})
	t.ov(34.6, 36.6, 4.6, 3.2, Palet.GRAS, {"toon": 3, "bol": true})
	for x in [32.0, 37.2]:
		t.ov(x, 33.4, 2.1, 2.1, [Color.WHITE])
		t.ov(x, 33.6, 0.9, 0.9, [DONKER], {"lijn": false})

static func _wolkje(t: Penseel, y: float, raket: bool) -> void:
	t.ov(20, 41, 19.6, 7.4 if y > 24.0 else 5.6, Palet.GRAS, {"toon": 4})
	t.verf(Rect2i(0, 44, 46, 2), func(_x: int, _y: int, _k: Color): return null)
	for q in [[8, 39], [15, 41], [25, 40.6]]: _bloem(t, q[0], q[1], Palet.ROOD[2])
	if raket:
		for q in [[35.4, 36, 32.6, 42.4], [41.6, 36, 44.2, 42.4]]: t.st([[q[0], q[1]], [q[2], q[3]]], 2.2, Palet.ROOD, {"toon": 3})
		t.vh([[38.5, 17], [43.0, 24.6], [43.0, 37.6], [34.0, 37.6], [34.0, 24.6]], WIT, {"toon": 0})
		t.vh([[38.5, 17], [42.8, 24.8], [34.2, 24.8]], Palet.ROOD, {"toon": 2})
		t.ov(38.5, 29.2, 2.3, 2.3, Palet.WATER, {"toon": 2})
		t.bk(34.2, 34.4, 42.8, 37, Palet.ROOD, {"toon": 2, "lijn": false})
	var d := 0.0 if raket else 3.0
	for q in [[8, 2, 7.0, 6.0], [27, 2, 7.0, 5.6], [13, -4, 7.6, 7.0], [22, -5, 7.4, 7.0], [17.4, 3, 12, 6.0]]: t.ov(q[0] + d, y + q[1], q[2], q[3], BRIEF, {"toon": 0, "bol": true, "lijn": q[0] == 8})
	for q in [[10, 2.2, -0.2], [24.6, 2.4, 0.2]]: _envelop(t, q[0] + d, y + q[1], 4.6, 3.0, q[2])
	# Soes, languit boven op de wolk
	t.ov(20 + d, y - 10.4, 7.4, 3.2, Palet.STEEN, {"toon": 1, "bol": true})
	for x in [10.0, 14.6]: t.vh([[x + d - 1.4, y - 12.4], [x + d, y - 16.8], [x + d + 1.8, y - 12.8]], Palet.STEEN, {"toon": 2})
	t.ov(12.4 + d, y - 10.8, 4.2, 3.4, Palet.STEEN, {"toon": 1, "bol": true})
	t.stip([[int(10 + d), int(y - 11)], [int(11 + d), int(y - 10)], [int(14 + d), int(y - 11)], [int(13 + d), int(y - 10)]], DONKER)

## De wolk van brieven op zijn heuvel, met Soes erop en de raket ernaast; na de regen hangt hij los, en de ochtend erna is de raket weg.
static func wolk(t: Penseel) -> void: _wolkje(t, 32, true)
static func wolk_hoog(t: Penseel) -> void: _wolkje(t, 22, true)
static func wolk_leeg(t: Penseel) -> void: _wolkje(t, 22, false)
