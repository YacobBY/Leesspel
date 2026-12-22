# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Pictogrammen voor de knoppen, in dezelfde pixels als de rest: `knop/<naam>` is 24 x 24 (past in elke knop van 44 of 48 breed),
## `klein/<naam>` is 16 x 16 (het oorlampje, een teken bij een regel). Er staat er geen een met een rood kruis of een letter in.
## Een nieuw pictogram: een regel in KNOPPEN of KLEIN en een functie knop_<naam> of klein_<naam>.
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")

const KNOPPEN := {
	"boekje": "het boekje", "kaart": "de kaart", "tas": "de tas", "huis": "naar de titel", "oor": "er wordt geluisterd, of Lees voor",
	"microfoon": "de microfoon", "hand": "tikken in plaats van lezen", "oog": "bekijk dit", "weg": "terug, sluit het gesprek", "sluit": "sluit een blad",
	"hint": "een hint", "verder": "verder", "meer": "nog meer kaartjes, naar beneden", "nogeens": "nog een keer", "klaar": "klaar", "groot": "voor grote mensen",
	"lied": "bladzijde Het windlied", "sporen": "bladzijde Sporen", "doelen": "bladzijde Wat nu?", "lintjes": "bladzijde Lintjes",
	"geluid": "geluid aan", "stil": "geluid uit", "nieuw": "nieuw verhaal", "slot": "nog dicht",
}
const KLEIN := {"oor": "het oor is klaar", "hand": "er wordt getikt", "laadt#0": "het oor laadt", "laadt#1": "", "laadt#2": "", "laadt#3": "",
	"vink": "gedaan", "open": "nog te doen", "noot": "een regel van het lied", "slot": "nog dicht", "ster": "nieuw"}

const PAPIER := [Color("#FFFDF6"), Color("#FFF8E8"), Color("#F9EAD2"), Color("#E6D3B8"), Color("#CDB599")]
const HUID := [Color("#FFF1E2"), Color("#FDE0CC"), Color("#F6CBB4"), Color("#E2AC98"), Color("#C08A80")]
const INKT := Color("#5B4A55")
const PAARS: Array = Palet.LILA

static func alle() -> Dictionary:
	var ik = load("res://tas/knoppen.gd")
	var uit := {}
	for n: String in KNOPPEN:
		var t := Penseel.new(24, 24)
		ik.call("knop_" + n, t)
		uit["knop/" + n] = t.klaar()
	for n: String in KLEIN:
		var t := Penseel.new(16, 16)
		var d := n.split("#")
		if d.size() > 1: ik.call("klein_" + d[0], t, int(d[1]))
		else: ik.call("klein_" + n, t)
		uit["klein/" + n] = t.klaar()
	return uit

# ------------------------------------------------------------------ 24 x 24

static func knop_boekje(t: Penseel) -> void:
	t.vh([[1.6, 5.4], [11.4, 4.4], [12.6, 4.4], [22.4, 5.4], [22.4, 21], [12.8, 20.6], [12, 22], [11.2, 20.6], [1.6, 21]], Palet.ROOD, {"toon": 2})
	t.vh([[3, 3.6], [8.6, 2.6], [12, 4.4], [12, 19.2], [8.6, 17.6], [3, 18.6]], PAPIER, {"toon": 1})
	t.vh([[21, 3.6], [15.4, 2.6], [12, 4.4], [12, 19.2], [15.4, 17.6], [21, 18.6]], PAPIER, {"toon": 0})
	t.st([[12, 5], [12, 19]], 1.0, [PAPIER[4]], {"lijn": false})
	for y in [7, 10, 13]:
		t.st([[4.8, y + 0.4], [9.6, y]], 1.0, [Palet.BLAUW[3]], {"lijn": false})
		t.st([[14.4, y], [19.2, y + 0.4]], 1.0, [Palet.BLAUW[3]], {"lijn": false})

static func knop_kaart(t: Penseel) -> void:
	t.vh([[1.6, 5.4], [8, 2.4], [15.6, 5.4], [22.4, 2.4], [22.4, 18.4], [15.6, 21.4], [8, 18.4], [1.6, 21.4]], Palet.GRAS, {"toon": 1})
	t.vh([[8, 2.4], [15.6, 5.4], [15.6, 21.4], [8, 18.4]], Palet.GRAS, {"toon": 2, "op": true})
	t.vh([[15.6, 14], [22.4, 9], [22.4, 18.4], [15.6, 21.4]], Palet.WATER, {"toon": 2, "op": true, "glad": true})
	t.stip([[4, 16], [5, 14], [7, 13], [9, 13], [11, 14], [13, 13], [14, 11]], Palet.WITHOUT[0])
	t.stip([[8, 5], [8, 8], [8, 17], [15, 8], [15, 17], [15, 20]], Palet.GRAS[5])
	t.vh([[13.4, 5], [20, 5], [16.7, 12]], Palet.ROOD, {"toon": 2, "glad": true})
	t.ov(16.7, 5, 3.8, 3.8, Palet.ROOD, {"toon": 2, "lijn": false})
	t.ov(16.7, 5, 1.5, 1.5, [Palet.WITHOUT[0]], {"lijn": false})

static func knop_tas(t: Penseel) -> void:
	t.ring(12, 7.4, 6, 6, 1.8, Palet.HOUT, {"toon": 4, "van": 180.0, "tot": 360.0})
	t.vh([[4, 7.6], [20, 7.6], [22.2, 19], [20, 22.2], [4, 22.2], [1.8, 19]], Palet.HOUT, {"toon": 2})
	t.vh([[3.6, 7.4], [20.4, 7.4], [21, 12], [16, 15.6], [8, 15.6], [3, 12]], Palet.HOUT, {"toon": 1})
	t.bk(9.8, 12.8, 14.2, 18.2, Palet.GEEL, {"rond": 1, "toon": 2})
	t.stip([[12, 16]], Palet.HOUT[5])

static func knop_huis(t: Penseel) -> void:
	t.bk(15.6, 2.6, 19.4, 9, Palet.BAKSTEEN, {"toon": 2})
	t.bk(4.4, 9.6, 19.6, 22, Palet.PLEISTER, {"toon": 1})
	t.vh([[12, 1.6], [23, 11.4], [20.4, 13.6], [12, 6.4], [3.6, 13.6], [1, 11.4]], Palet.DAKPAN, {"toon": 2})
	t.vh([[12, 6.8], [18, 12], [6, 12]], Palet.PLEISTER, {"toon": 1, "lijn": false, "glad": true})
	t.bk(9.6, 13.8, 14.4, 22, Palet.MINT, {"toon": 3})
	t.stip([[13, 18]], Palet.GEEL[1])

static func _oor(t: Penseel) -> void:
	t.vh([[13, 1.4], [18.4, 3], [21, 8], [20, 13], [16.4, 16.4], [15, 20.4], [11.4, 22.6], [7.6, 20.6], [7.4, 17], [9, 14], [6.4, 11], [6, 6.6], [8.6, 2.8]], HUID, {"toon": 1})
	t.slinger([[9.4, 9.8], [9.8, 6.4], [13, 4.8], [16.6, 6.8], [17.2, 10.4], [14.6, 13], [13.6, 16.4], [11.4, 18.6]], 1.8, [HUID[3]], {"lijn": false})
	t.slinger([[11.8, 9.4], [13.4, 8.6], [13.8, 10.6], [12, 12.2]], 1.4, [HUID[4]], {"lijn": false})

static func knop_oor(t: Penseel) -> void:
	t.schuif = Vector2(2.0, 0)
	_oor(t)
	t.schuif = Vector2.ZERO
	for r in [10.6]: t.ring(12.6, 11, r, r, 1.7, [PAARS[3]], {"van": 146.0, "tot": 214.0, "lijn": false, "glad": true})

static func knop_microfoon(t: Penseel) -> void:
	t.ring(12, 10.6, 8.2, 8.4, 2.0, Palet.STEEN, {"toon": 3, "van": 0.0, "tot": 180.0})
	t.bk(10.8, 18, 13.2, 22, Palet.STEEN, {"toon": 3})
	t.bk(7, 20.4, 17, 23, Palet.STEEN, {"rond": 1, "toon": 3})
	t.bk(7.4, 1.4, 16.6, 16, PAARS, {"rond": 4.6, "toon": 2})
	for y in [5.4, 8.4, 11.4]: t.st([[8.6, y], [12, y]], 1.0, [PAARS[4]], {"lijn": false})
	t.st([[14.4, 4.4], [14.4, 8]], 1.4, [PAARS[0]], {"lijn": false})

static func knop_hand(t: Penseel) -> void:
	# een wijzende hand die iets aantikt
	for q in [[9, 1, 9, 2.6], [3.4, 3.4, 4.8, 4.6], [14.6, 3.4, 13.2, 4.6], [1.6, 8.6, 3.6, 8.6]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.4, [Palet.GEEL[3]], {"lijn": false})
	t.vh([[4.6, 14.6], [7.4, 14.6], [9, 17], [20.6, 13], [21.4, 18], [18.6, 22.6], [10.4, 22.6], [6.4, 19.6]], HUID, {"toon": 1})
	t.bk(7, 5.4, 11.2, 18, HUID, {"rond": 2, "toon": 1, "lijn": false})
	for x in [11.4, 14.8, 18]: t.bk(x, 10.6 + (x - 11.4) * 0.16, x + 3.2, 17, HUID, {"rond": 1.5, "toon": 1})
	t.vh([[8, 14], [20, 15], [18, 21], [10, 21]], [HUID[1]], {"lijn": false})

static func knop_oog(t: Penseel) -> void:
	t.vh([[1.4, 12.4], [5, 7.4], [9.4, 5], [14.6, 5], [19, 7.4], [22.6, 12.4], [19, 17], [14.6, 19.2], [9.4, 19.2], [5, 17]], Palet.WITHOUT, {"toon": 0, "glad": true})
	t.ov(12, 12, 5.4, 5.8, Palet.BLAUW, {"toon": 3})
	t.ov(12, 12, 2.8, 3.0, [INKT], {"lijn": false})
	t.bk(13, 8.6, 15.4, 11, [Palet.WITHOUT[0]], {"lijn": false})
	for q in [[4.6, 5.8, 2.8, 3.8], [12, 3.4, 12, 1.2], [19.4, 5.8, 21.2, 3.8]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.5, [Palet.HOUT[4]], {"lijn": false})

static func knop_weg(t: Penseel) -> void:
	# een pijl die omdraait
	t.ring(13, 13.4, 8.6, 7.4, 4.0, PAARS, {"toon": 2, "van": 270.0, "tot": 460.0, "lijn": false})
	t.bk(8.6, 6, 13.4, 10, PAARS, {"toon": 2, "lijn": false})
	t.vh([[1.6, 8], [9.8, 1.4], [9.8, 14.6]], PAARS, {"toon": 2, "lijn": false})

static func knop_sluit(t: Penseel) -> void:
	t.st([[5, 5], [19, 19]], 4.6, PAARS, {"toon": 2, "lijn": false})
	t.st([[19, 5], [5, 19]], 4.6, PAARS, {"toon": 2, "lijn": false, "glad": true})

static func knop_hint(t: Penseel) -> void:
	for q in [[2.6, 10, 1.2, 10], [21.4, 10, 22.8, 10], [4.4, 3.6, 3.2, 2.4], [19.6, 3.6, 20.8, 2.4]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.6, [Palet.GEEL[3]], {"lijn": false})
	t.ov(12, 9.4, 7.6, 7.8, Palet.GEEL, {"bol": true, "toon": 1})
	t.vh([[8, 13], [16, 13], [15, 18.4], [9, 18.4]], Palet.GEEL, {"toon": 2, "lijn": false, "glad": true})
	t.slinger([[9.8, 16], [9.4, 11], [11, 9.6], [12, 12], [13, 9.6], [14.6, 11], [14.2, 16]], 1.1, [Palet.GEEL[4]], {"lijn": false})
	t.bk(8.8, 17.6, 15.2, 20.4, Palet.STEEN, {"toon": 3})
	t.bk(9.8, 20.4, 14.2, 22.8, Palet.STEEN, {"toon": 4, "rond": 1})

static func knop_verder(t: Penseel) -> void:
	t.vh([[2, 8.4], [11.4, 8.4], [11.4, 2.6], [22.4, 12], [11.4, 21.4], [11.4, 15.6], [2, 15.6]], Palet.GRAS, {"toon": 3})

static func knop_meer(t: Penseel) -> void:
	t.vh([[8.4, 2], [15.6, 2], [15.6, 11.4], [21.4, 11.4], [12, 22.4], [2.6, 11.4], [8.4, 11.4]], PAARS, {"toon": 2})

static func knop_nogeens(t: Penseel) -> void:
	t.ring(12, 13, 9.6, 9.4, 3.8, Palet.BLAUW, {"toon": 2, "van": -30.0, "tot": 250.0, "lijn": false})
	t.vh([[8, 0.8], [17.4, 5.6], [8.6, 11.4]], Palet.BLAUW, {"toon": 2, "lijn": false})

static func knop_klaar(t: Penseel) -> void:
	t.st([[4, 12.6], [9.6, 18.2]], 5.0, Palet.GRAS, {"toon": 3, "lijn": false})
	t.st([[9.6, 18.2], [20, 5.4]], 5.0, Palet.GRAS, {"toon": 3, "lijn": false})

static func knop_groot(t: Penseel) -> void:
	for i in 8:
		var h := TAU * i / 8.0 + 0.2
		t.st([[12 + cos(h) * 6, 12 + sin(h) * 6], [12 + cos(h) * 9.2, 12 + sin(h) * 9.2]], 4.0, Palet.STEEN, {"toon": 3, "lijn": false})
	t.ov(12, 12, 7.8, 7.8, Palet.STEEN, {"toon": 2, "lijn": false})
	t.ov(12, 12, 3.6, 3.6, Palet.STEEN, {"toon": 5, "lijn": false, "glad": true})
	t.gum(12, 12, 2.4)

static func knop_lied(t: Penseel) -> void:
	t.vh([[8, 3.6], [20.6, 1.4], [20.6, 6.4], [8, 8.6]], PAARS, {"toon": 3})
	t.st([[9, 5], [9, 18]], 2.0, PAARS, {"toon": 3, "lijn": false, "glad": true})
	t.st([[19.6, 4], [19.6, 16]], 2.0, PAARS, {"toon": 3, "lijn": false, "glad": true})
	t.ov(6.4, 18.8, 4.0, 3.2, PAARS, {"toon": 2, "hoek": -18})
	t.ov(17, 16.8, 4.0, 3.2, PAARS, {"toon": 2, "hoek": -18})

static func knop_sporen(t: Penseel) -> void:
	t.ov(12, 15.6, 6.2, 5.2, Palet.HOUT, {"toon": 4, "bol": true})
	for q in [[4.4, 10.4, 2.6, 3.2, -24], [9, 5, 2.7, 3.6, -8], [15, 5, 2.7, 3.6, 8], [19.6, 10.4, 2.6, 3.2, 24]]: t.ov(q[0], q[1], q[2], q[3], Palet.HOUT, {"toon": 4, "hoek": q[4]})

static func knop_doelen(t: Penseel) -> void:
	t.bk(2.6, 2.4, 21.4, 22.4, PAPIER, {"rond": 1, "toon": 1})
	for y in [6.4, 11.8, 17.2]:
		t.bk(5, y - 1.8, 8.8, y + 2, Palet.WITHOUT, {"toon": 0})
		t.st([[11.4, y], [18.6, y]], 1.6, [Palet.BLAUW[3]], {"lijn": false})
	for y in [6, 11]: t.stip([[5, y], [6, y + 1], [7, y], [8, y - 1], [9, y - 2]], Palet.GRAS[5])

static func knop_lintjes(t: Penseel) -> void:
	var r: Array = Palet.ROZE
	t.vh([[10.6, 12], [13.6, 13], [9.4, 22.6], [7.2, 19.8], [4, 21]], r, {"toon": 3})
	t.vh([[10.4, 13], [13.4, 12], [20, 21], [16.8, 19.8], [14.6, 22.6]], r, {"toon": 3})
	t.vh([[11, 10.6], [3.6, 3], [1.4, 5], [1.4, 14], [3.6, 16]], r, {"toon": 2})
	t.vh([[13, 10.6], [20.4, 3], [22.6, 5], [22.6, 14], [20.4, 16]], r, {"toon": 2})
	t.vh([[8.4, 10.4], [4, 7.4], [4, 12.4]], r, {"toon": 4, "lijn": false, "glad": true})
	t.vh([[15.6, 10.4], [20, 7.4], [20, 12.4]], r, {"toon": 4, "lijn": false, "glad": true})
	t.bk(9.2, 7.4, 14.8, 13.6, r, {"rond": 1.6, "toon": 1})

static func _toeter(t: Penseel) -> void:
	t.bk(2, 8.4, 6.6, 15.6, Palet.STEEN, {"toon": 3, "rond": 1})
	t.vh([[6, 8.6], [13, 3], [13, 21], [6, 15.4]], Palet.STEEN, {"toon": 2})

static func knop_geluid(t: Penseel) -> void:
	_toeter(t)
	t.ring(12, 12, 6.2, 6.2, 1.8, [PAARS[3]], {"van": -50.0, "tot": 50.0, "lijn": false})
	t.ring(12, 12, 10.2, 10.2, 1.8, [PAARS[3]], {"van": -50.0, "tot": 50.0, "lijn": false})

static func knop_stil(t: Penseel) -> void:
	_toeter(t)
	# z z: het geluid slaapt
	t.zet(15, 11, ["vvvv", "..v.", ".v..", "vvvv"], {"v": PAARS[4]})
	t.zet(19, 5, ["vvv", ".v.", "vvv"], {"v": PAARS[4]})

static func knop_nieuw(t: Penseel) -> void:
	var p: Array = []
	for i in 10:
		var h := -PI / 2 + PI * i / 5.0
		var r := 11.2 if i % 2 == 0 else 5.2
		p.append([12 + cos(h) * r, 12.8 + sin(h) * r])
	t.vh(p, Palet.GEEL, {"toon": 2})

static func knop_slot(t: Penseel) -> void:
	t.ring(12, 9, 6, 7, 2.4, Palet.STEEN, {"toon": 3, "van": 180.0, "tot": 360.0})
	t.bk(3.8, 9.4, 20.2, 22, Palet.GEEL, {"rond": 2, "toon": 3})
	t.ov(12, 14.4, 2, 2, [Palet.HOUT[6]], {"lijn": false})
	t.st([[12, 14], [12, 18]], 1.8, [Palet.HOUT[6]], {"lijn": false})

# ------------------------------------------------------------------ 16 x 16

static func klein_oor(t: Penseel) -> void:
	t.vh([[8, 1.4], [12, 2.4], [14, 5.6], [13, 9], [10.8, 11], [10, 13.6], [7.2, 14.6], [4.8, 13], [5.2, 10.4], [3.6, 7.6], [3.8, 4], [5.4, 2]], HUID, {"toon": 1})
	t.slinger([[6, 6.6], [7, 4.2], [9.6, 4.2], [11, 6.8], [9.2, 9], [8, 12]], 1.4, [HUID[4]], {"lijn": false})

static func klein_hand(t: Penseel) -> void:
	t.vh([[2.4, 8.6], [4.8, 8.6], [6, 10], [13.8, 8], [14, 11.4], [12, 14.8], [6.4, 14.8], [3.6, 12.6]], HUID, {"toon": 1})
	t.bk(4.6, 1.4, 8, 11, HUID, {"rond": 1.6, "toon": 1, "lijn": false})
	for x in [8, 11]: t.bk(x, 6, x + 2.8, 10.4, HUID, {"rond": 1.2, "toon": 1})
	t.vh([[5.4, 9], [13, 9.4], [11.6, 13.6], [6.6, 13.6]], [HUID[1]], {"lijn": false})

static func klein_laadt(t: Penseel, k: int) -> void:
	for i in 8:
		var h := TAU * i / 8.0
		var ver := posmod(i - k * 2, 8)
		t.ov(8 + cos(h) * 5.2, 8 + sin(h) * 5.2, 1.6, 1.6, [PAARS[4 if ver > 5 else (3 if ver > 3 else (2 if ver > 1 else 1))]], {"lijn": false})

static func klein_vink(t: Penseel) -> void:
	t.st([[3.4, 8.6], [6.6, 11.8]], 3.4, Palet.GRAS, {"toon": 4, "lijn": false})
	t.st([[6.6, 11.8], [12.8, 4]], 3.4, Palet.GRAS, {"toon": 4, "lijn": false})

static func klein_open(t: Penseel) -> void:
	t.bk(2.6, 2.6, 13.4, 13.4, Palet.WITHOUT, {"rond": 2, "toon": 0})

static func klein_noot(t: Penseel) -> void:
	t.vh([[5, 2.6], [13.4, 1.4], [13.4, 4.8], [5, 6]], PAARS, {"toon": 3, "lijn": false})
	t.st([[5.8, 4], [5.8, 12]], 1.6, PAARS, {"toon": 3, "lijn": false, "glad": true})
	t.st([[12.6, 3], [12.6, 11]], 1.6, PAARS, {"toon": 3, "lijn": false, "glad": true})
	t.ov(4.4, 12.4, 2.6, 2.2, PAARS, {"toon": 3, "lijn": false})
	t.ov(11.2, 11.2, 2.6, 2.2, PAARS, {"toon": 3, "lijn": false})

static func klein_slot(t: Penseel) -> void:
	t.ring(8, 6.4, 4, 5, 1.8, Palet.STEEN, {"toon": 3, "van": 180.0, "tot": 360.0})
	t.bk(2.6, 6.6, 13.4, 14.6, Palet.GEEL, {"rond": 1.4, "toon": 3})
	t.st([[8, 9.6], [8, 11.8]], 1.8, [Palet.HOUT[6]], {"lijn": false})

static func klein_ster(t: Penseel) -> void:
	var p: Array = []
	for i in 10:
		var h := -PI / 2 + PI * i / 5.0
		var r := 7.2 if i % 2 == 0 else 3.4
		p.append([8 + cos(h) * r, 8.4 + sin(h) * r])
	t.vh(p, Palet.GEEL, {"toon": 2})
