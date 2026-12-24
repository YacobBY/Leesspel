# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## AFGESPROKEN: deze map en onderdelen/slaap.gd maakt de bouwer van de SPEELVORM van aflevering 4. Hier: het wolkje, waar iemand van droomt, de
## belletjes, en alles wat een slaper bij zich heeft of overhoudt. Het harnas staat in slaap/harnas.gd. Alles staat zoals het naar rechts kijkt.
const Penseel := preload("res://tas/penseel.gd")
const Bontmuts := preload("res://kern/bontmuts.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")

const RAND := Color("#6B5876")
const WIT := [Color("#FFFFFF"), Color("#FFFAF0"), Color("#EFE9F6"), Color("#DCD3EA"), Color("#C3B7D8")]
const KOPER := [Color("#FFE9A0"), Color("#F5C86B"), Color("#DFA24F"), Color("#B97B45"), Color("#8E5C41")]
const GRIJS := [Color("#EDEAF0"), Color("#CFCBD8"), Color("#AAA5BA"), Color("#86809B"), Color("#676180")]
const TOUW := [Color("#F6E3B8"), Color("#E6C78F"), Color("#CBA36B"), Color("#A57F54"), Color("#7F6148")]
const RUIT := [Color("#EF937F"), Color("#DE6F62"), Color("#BE5555"), Color("#964650")]
const JEANS := [Color("#D9ECFA"), Color("#B5D8F2"), Color("#8DBCE4"), Color("#6A9CCF"), Color("#527EB2")]

static func alle() -> Dictionary:
	var uit := {}
	for m in 3: for k in 2: uit["droomwolk/%d#%d" % [m, k]] = wolk(m, k)
	for n: String in DROMEN: uit["droom_" + n] = Art.Plaat.new(_droom(n), -9, -9)
	for k in 4: uit["belletje#%d" % k] = belletje(k)
	for k in 2: uit["belletje_pats#%d" % k] = pats(k)
	uit.merge(_dracht())
	for k in 4: uit["aarde#%d" % k] = aarde(k)
	uit["wijspoot"] = wijspoot()
	return uit

# ------------------------------------------------------------------ het wolkje

## m = 0, 1, 2: het wolkje zwelt op met elk woord dat binnenkomt. k = 0, 1: het ademt.
static func wolk(m: int, k: int) -> Art.Plaat:
	var b := 30 + m * 5
	var h := 24 + m * 4
	var t := Penseel.new(b + 6, h + 6)
	var c := Vector2(b, h) * 0.5 + Vector2(3, 3)
	var bollen: Array = []
	for i in 7:
		var a := i * TAU / 7.0 + 0.3 + (0.16 if k else 0.0)
		var r := (7.2 if i % 2 == k else 6.2) + m * 0.9
		bollen.append([c.x + cos(a) * (b * 0.5 - r), c.y + sin(a) * (h * 0.5 - r), r])
	for q in bollen: t.ov(q[0], q[1] + 1.0, q[2], q[2], [WIT[3]], {"glad": true, "lijn": false})
	t.ov(c.x, c.y, b * 0.5 - 4.0, h * 0.5 - 4.0, [WIT[1]], {"glad": true, "lijn": false})
	for q in bollen: t.ov(q[0], q[1] - 0.6, q[2] - 0.8, q[2] - 0.8, [WIT[1]], {"glad": true, "lijn": false})
	for q in bollen: if q[1] < c.y - 2.0 and q[0] > c.x - 4.0: t.ov(q[0] + 0.6, q[1] - 1.6, q[2] * 0.5, q[2] * 0.42, [WIT[0]], {"glad": true, "lijn": false})
	return Art.Plaat.new(_rand(t), -roundi(c.x), -roundi(c.y))

## Een vaste lila rand, zoals om een ballon.
static func _rand(t: Penseel) -> Image:
	var in_ := t.klaar(false)
	var uit := in_.duplicate() as Image
	for y in in_.get_height():
		for x in in_.get_width():
			if in_.get_pixel(x, y).a > 0.0: continue
			for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p := Vector2i(x, y) + q
				if p.x >= 0 and p.y >= 0 and p.x < in_.get_width() and p.y < in_.get_height() and in_.get_pixelv(p).a > 0.0: uit.set_pixel(x, y, RAND)
	return uit

static func belletje(k: int) -> Art.Plaat:
	var r: Array = [["bb", "bb"], [".bb.", "bwcb", "bccb", ".bb."], [".bbb.", "bwwcb", "bwccb", "bcccb", ".bbb."], ["..bbb..", ".bwwcb.", "bwwcccb", "bwccccb", "bcccccb", ".bcccb.", "..bbb.."]][k]
	return Teken.vel(r, {"b": Color("#8DBCE4"), "c": Color(0.80, 0.91, 0.98, 0.55), "w": Color("#FFFFFF")}, -r[0].length() / 2, -r.size() / 2)

static func pats(k: int) -> Art.Plaat:
	var r: Array = [["b..b..b", ".......", ".b...b.", "b.....b", ".b...b.", ".......", "b..b..b"], ["b...b...b", ".........", ".........", ".........", "b.......b", ".........", ".........", ".........", "b...b...b"]][k]
	return Teken.vel(r, {"b": Color("#C2E4F6")}, -r[0].length() / 2, -r.size() / 2)

# ------------------------------------------------------------------ waar droomt hij van? 18 x 18

const DROMEN: Array[String] = ["brood", "schaap", "maan", "brief", "vis", "vos", "klok", "boek", "troon", "kopje", "sok", "schat"]

static func _droom(n: String) -> Image:
	var t := Penseel.new(18, 18)
	match n:
		"brood":
			for x: float in [6.0, 10.5]: t.slinger([[x, 5.0], [x + 1.2, 3.4], [x - 0.6, 1.2]], 1.0, [WIT[4]], {"lijn": false, "glad": true})
			t.vh([[1.6, 11], [3.4, 7.4], [7, 6.2], [12, 6.2], [15.2, 7.6], [16.6, 11], [16, 15], [2.2, 15]], Palet.HERFST, {"toon": 3})
			t.vh([[2.6, 10.6], [4.4, 8.2], [8, 7.2], [12, 7.2], [14.4, 8.4], [15.6, 11], [9, 12]], Palet.HERFST, {"toon": 2, "glad": true, "lijn": false})
			for x: float in [5.4, 8.8, 12.2]: t.st([[x - 0.8, 10.6], [x + 0.9, 7.8]], 1.1, [Palet.HERFST[0]], {"op": true, "glad": true})
		"schaap":
			for x: int in [4, 6, 10, 12]: t.bk(x, 11, x + 1.2, 14.4, [Palet.STEEN[5]], {"glad": true})
			for q: Array in [[4.4, 8.4], [7.4, 6.6], [10.6, 7.2], [11.6, 9.8], [8.2, 10.4], [5.0, 10.2]]: t.ov(q[0], q[1], 2.9, 2.7, WIT, {"toon": 1, "lijn": false})
			t.ov(14.0, 7.6, 2.4, 2.8, Palet.STEEN, {"toon": 4})
			t.stip([[14, 7], [15, 7]], WIT[0])
			for i in 5: t.stip([[2 + i * 3 - i, 16], [2 + i * 3 - i, 17]], RAND)      # geteld
		"maan":
			t.ov(8.6, 7.2, 5.6, 5.6, Palet.GEEL, {"toon": 1})
			t.stip([[7, 5], [10, 5]], Palet.GEEL[5])
			t.stip([[6, 7], [7, 8], [8, 8], [9, 8], [10, 7]], Palet.GEEL[4])
			t.vh([[2, 10], [15, 10], [14.4, 14.6], [12.4, 16.6], [4.6, 16.6], [2.6, 14.6]], GRIJS, {"toon": 2})
			t.st([[14.6, 11.4], [17.4, 10.6]], 1.6, GRIJS, {"toon": 3})
		"brief":
			t.vh([[0.6, 4.4], [5, 5.0], [6, 9.4], [2.2, 8.4]], WIT, {"toon": 2})
			t.vh([[17.4, 4.4], [13, 5.0], [12, 9.4], [15.8, 8.4]], WIT, {"toon": 2})
			t.bk(4, 6, 14, 14, Palet.WITHOUT, {"toon": 1})
			t.st([[4.6, 6.8], [9, 10.6], [13.4, 6.8]], 1.0, [Palet.WITHOUT[4]], {"op": true, "glad": true})
			t.ov(9, 11.0, 1.7, 1.7, Palet.ROOD, {"toon": 2})
		"vis":
			t.vh([[1.4, 5.4], [6, 9], [1.4, 12.6]], Palet.BLAUW, {"toon": 3})
			t.ov(9.8, 9, 6.2, 4.2, Palet.BLAUW, {"toon": 2})
			t.stip([[13, 8]], RAND)
			t.st([[8.4, 6.8], [9.6, 9], [8.4, 11.2]], 1.0, [Palet.BLAUW[1]], {"op": true, "glad": true})
			for q: Array in [[14, 4], [16, 2]]: t.stip([q], Palet.BLAUW[2])
		"vos":
			t.vh([[4, 1.6], [7.4, 4.4], [10.6, 4.4], [14, 1.6], [14.8, 7.4], [9, 12.2], [3.2, 7.4]], Palet.HERFST, {"toon": 3})
			t.vh([[3.6, 7.6], [7, 8.4], [9, 11.6], [11, 8.4], [14.4, 7.6], [9, 12.6]], [WIT[1]], {"op": true, "glad": true})
			t.stip([[6, 6], [11, 6], [9, 11], [8, 11]], RAND)
			t.vh([[5.4, 12.4], [12.6, 12.4], [13.6, 17], [4.4, 17]], Palet.HERFST, {"toon": 2})
			t.st([[7, 13.4], [8.4, 14.8]], 1.0, [RAND], {"op": true, "glad": true})
		"klok":
			t.ov(9, 9, 7.6, 7.6, KOPER, {"toon": 2})
			t.ov(9, 9, 5.8, 5.8, WIT, {"toon": 1, "glad": true})
			t.st([[9, 9], [9, 4.6]], 1.1, [RAND], {"glad": true})
			t.st([[9, 9], [11.8, 10.8]], 1.3, [RAND], {"glad": true})      # vier uur
			t.stip([[9, 3], [14, 9], [9, 14], [3, 9]], KOPER[3])
		"boek":
			t.vh([[1, 4.6], [8.8, 6.2], [8.8, 16], [1, 14.2]], Palet.WITHOUT, {"toon": 1})
			t.vh([[17, 4.6], [9.2, 6.2], [9.2, 16], [17, 14.2]], Palet.WITHOUT, {"toon": 0})
			t.st([[1, 15], [9, 16.8], [17, 15]], 1.6, Palet.ROOD, {"toon": 2})
			for y: int in [7, 9, 11]:
				t.slinger([[2.6, y], [3.8, y - 0.8], [5.0, y + 0.8], [6.8, y + 0.4]], 0.9, [Palet.LILA[4]], {"op": true, "glad": true})
				t.slinger([[11.2, y + 0.4], [12.6, y + 0.8], [13.8, y - 0.8], [15.4, y]], 0.9, [Palet.LILA[4]], {"op": true, "glad": true})
		"troon":
			t.bk(4, 3, 14, 13, KOPER, {"toon": 2})
			for x: float in [4.6, 9.0, 13.4]: t.vh([[x - 1.6, 4], [x, 0.8], [x + 1.6, 4]], KOPER, {"toon": 1})
			t.bk(6, 5, 12, 11, Palet.ROOD, {"toon": 2})
			t.bk(3, 10.6, 15, 14, Palet.ROOD, {"toon": 1})
			for x: float in [2.6, 13.4]: t.bk(x, 8.6, x + 2.2, 16.6, KOPER, {"toon": 2})
		"kopje":
			for x: float in [6.0, 10.0]: t.slinger([[x, 5.4], [x + 1.4, 3.6], [x - 0.8, 1.2]], 1.0, [WIT[4]], {"lijn": false, "glad": true})
			t.ring(13.4, 10, 3.2, 3.0, 1.4, Palet.ROZE, {"toon": 2})
			t.vh([[2.4, 7], [13.6, 7], [12.6, 13.4], [10.4, 15.4], [5.6, 15.4], [3.4, 13.4]], Palet.ROZE, {"toon": 1})
			t.ov(8, 7.4, 5.0, 1.4, Palet.AARDE, {"toon": 2, "glad": true})
			t.bk(3, 15.6, 13.4, 17, Palet.ROZE, {"toon": 2})
		"sok":
			t.vh([[6, 1.4], [12, 1.4], [12, 8.6], [16, 11.4], [16.4, 14.4], [14, 16], [9.4, 15.6], [6.4, 12]], Palet.LILA, {"toon": 3})
			for y: float in [5.4, 9.0]: t.bk(5, y, 13, y + 1.6, [Palet.GEEL[1]], {"op": true, "glad": true})
			t.bk(5.4, 1, 12.6, 3.4, Palet.GEEL, {"toon": 1})
			t.vh([[13.4, 10.4], [17, 12], [16.6, 15.6], [13, 16.4]], [Palet.GEEL[1]], {"op": true, "glad": true})
		"schat":
			t.bk(2, 7, 16, 16, Palet.HOUT, {"toon": 3})
			t.vh([[2, 8.6], [2.6, 4], [5, 2], [13, 2], [15.4, 4], [16, 8.6]], Palet.HOUT, {"toon": 2})
			t.bk(2, 8, 16, 9.6, KOPER, {"toon": 2})
			t.bk(7.4, 7.2, 10.6, 11.4, KOPER, {"toon": 1})
			t.stip([[9, 9], [9, 10]], RAND)
	return t.klaar()

# ------------------------------------------------------------------ wat een slaper bij zich heeft
# Voetpunt: van een hoed midden onder (op het punt `kop`); van wat hij vasthoudt het midden (bij zijn bek of zijn voorpoten); van wat om zijn lijf zit
# het midden van dat lijf. Waar het hoort staat in spel/schermen/wereld/spul.gd.

static func _dracht() -> Dictionary:
	var uit := {}
	uit["dracht/glas"] = _mid(glas(), 15, 6)
	uit["dracht/pan_maan"] = _mid(pan(), 13, 9)
	uit["dracht/tak"] = _mid(tak(), 13, 6)
	uit["dracht/tandwiel"] = _mid(tandwiel(), 9, 9)
	uit["dracht/steen"] = _mid(steen(), 8, 6)
	uit["dracht/touw"] = _mid(touw(), 13, 5)
	for hoog: bool in [false, true]: uit["dracht/kleed" + ("_hoog" if hoog else "")] = _mid(kleed(hoog), 16, 11)
	uit["dracht/broek"] = _mid(broek(), 21, 24)
	for k in 2: uit["dracht/mus#%d" % k] = _mid(mus(k), 9, 13)
	uit["dracht/sneeuwmuts"] = _mid(sneeuwmuts(), 12, 11)
	uit["dracht/wol"] = _mid(wol(), 19, 15)
	uit["dracht/kroon"] = _mid(kroon(), 9, 12)
	uit["dracht/boter"] = _mid(boter(), 7, 6)
	uit["dracht/stoel"] = _mid(stoel(), 12, 4)
	for k in 2: uit["dracht/ballonnen#%d" % k] = _mid(ballonnen(k), 21, 61)
	uit["sneeuwhoop"] = _mid(sneeuwhoop(), 20, 15)
	uit["poot_leeg"] = Teken.vel(["."], {}, 0, 0)
	for k in 4: uit["poot_zwaait#%d" % k] = _mid(poot(k), 22, 46)
	uit["grond/broek"] = _mid(broek_plat(), 20, 14)
	uit["grond/kleed"] = _mid(kleed_plat(), 19, 14)
	for k in 5: uit["boterham#%d" % k] = _mid(boterham(k), 17, 28)
	uit["lichtbloem_dicht"] = _mid(lichtbloem(0), 16, 24)
	uit["lichtbloem_half"] = _mid(lichtbloem(1), 16, 24)
	for k in 2: uit["lichtbloem#%d" % k] = _mid(lichtbloem(2 + k), 16, 24)
	for k in 2: uit["vliegbloem#%d" % k] = _mid(vliegbloem(k), 14, 14)
	uit["portret/glas"] = _mid(glas_groot(), 19, 19)      # op het grote portret (spel/ui/portret.gd weet bij wie en waar)
	uit["portret/kroon"] = _mid(kroon_groot(), 18, 22)
	return uit

static func _mid(i: Image, x: int, y: int) -> Art.Plaat: return Art.Plaat.new(i, -x, -y)

## Het glas van de kijker, als een brilglas voor een oog: een koperen ring met haar witte veren erin en haar dichte oog, twee keer zo groot. Haar snavel, haar andere oog
## en haar muts blijven te zien.
static func glas() -> Image:
	var t := Penseel.new(17, 17)
	t.ov(8.5, 8.5, 7.5, 7.5, KOPER, {"toon": 2, "bol": true})
	t.ov(8.5, 8.5, 5.6, 5.6, VEREN, {"toon": 1})
	for q: Array in [[4, 8], [5, 9], [6, 10], [7, 10], [8, 10], [9, 10], [10, 10], [11, 9], [12, 8], [5, 11], [8, 12], [11, 11]]: t.stip([q], Color("#4F3D37"))
	for q: Array in [[5, 6], [6, 5], [7, 4], [6, 4], [5, 5]]: t.stip([q], Color("#FFFFFF"))
	return t.klaar()

const VEREN := [Color("#FFFCF4"), Color("#FBF3E6"), Color("#EBDFDA")]

## Wie er na het slot onder het hoopje bij je wagon zit. 0: alleen zijn muts met een flap. 1: zijn poot komt op. 2 en 3: hij zwaait. Een graafpoot is
## plat en breed, met vijf korte nagels naast elkaar. Voetpunt = dat van het hoopje.
static func poot(k: int) -> Image:
	var t := Penseel.new(45, 48)
	var vacht := [Color("#A29EB2"), Color("#87839A"), Color("#6F6B84"), Color("#5A566E"), Color("#474459")]
	var roze := [Color("#FFE0E2"), Color("#FBC4CC"), Color("#F2A6B5"), Color("#DC879D"), Color("#BC6A84")]
	var blauw := [Color("#8DBCE4"), Color("#5F8AC4"), Color("#4F75AC"), Color("#44658F"), Color("#364E72")]
	var laag: float = [5.0, 1.0, 0.0, 1.0][k]
	# zijn bontmuts, blauw met gele banen: de kap, het bont eromheen, en een flap die op de sneeuw ligt. Hij wipt mee.
	var geel := [Color("#FFE9A0"), Color("#F6CB63"), Color("#E3B14E"), Color("#C98F3E"), Color("#9A6B35")]
	var bont := [Color("#E2AB55"), Bontmuts.BONT, Color("#B98347"), Color("#A97648"), Bontmuts.BONT_D]
	var y := 35.4 + laag * 0.8
	t.ov(13.4, y - 3.0, 9.6, 11.4, blauw, {"toon": 1, "bol": true})
	t.st([[13.4, y - 13.6], [13.4, y]], 2.2, [geel[1]], {"op": true, "glad": true, "lijn": false})
	for s: float in [-1.0, 1.0]: t.slinger([[13.4 + s * 1.6, y - 13.6], [13.4 + s * 5.4, y - 9.0], [13.4 + s * 7.2, y]], 1.9, [geel[1]], {"op": true, "glad": true, "lijn": false})
	t.st([[22.0, y + 1.0], [22.6, y + 5.0]], 5.4, bont, {"toon": 2})
	t.bk(6, y + 2.0, 21, y + 9.0, [bont[4]], {"glad": true})                                           # onder de rand is het donker
	if k > 0:
		var p: Vector2 = [Vector2.ZERO, Vector2(29.0, 23.0), Vector2(25.0, 14.6), Vector2(33.0, 14.6)][k]
		var knik: float = [0.0, 0.0, -9.0, 9.0][k]
		t.st([[29, 48], [29.0 + (p.x - 29.0) * 0.35, 34], [p.x, p.y + 4.0]], 8.6, vacht, {"toon": 1})
		t.st([[24.4, 43.4], [33.6, 43.4]], 4.4, JEANS, {"toon": 1})                                      # het mouwtje van zijn nachthemd
		var om := func(q: Vector2) -> Array:
			var r := q.rotated(deg_to_rad(knik)) + p
			return [r.x, r.y]
		for i in 5:                                                                                          # vingers als een schep: dicht naast elkaar
			var x := -7.2 + i * 3.6
			var top := -8.4 - (1.6 if i in [1, 2, 3] else 0.0)
			t.st([om.call(Vector2(x, 0.0)), om.call(Vector2(x * 1.06, top))], 3.5, roze, {"toon": 1, "lijn": false})
			t.st([om.call(Vector2(x * 1.06, top - 1.0)), om.call(Vector2(x * 1.07, top - 1.5))], 2.6, [Color("#FFF6EC")], {"glad": true, "lijn": false})
		t.ov(p.x, p.y, 9.4, 7.0, roze, {"toon": 1, "lijn": false, "hoek": knik})
		t.ov(p.x, p.y + 1.6, 4.8, 3.0, roze, {"toon": 2, "lijn": false, "glad": true, "hoek": knik})
	for q: Array in [[10, 46.6, 5.0], [17, 45.6, 4.6], [24, 46.6, 4.6], [31, 46.0, 5.2], [37, 47.4, 3.4]] if k > 0 else [[10, 46.6, 5.0], [17, 45.8, 4.6], [22, 47.0, 3.6]]: t.ov(q[0], q[1], q[2], q[2] * 0.72, Palet.SNEEUW, {"toon": 1, "bol": true, "lijn": false})      # hij duwt de sneeuw opzij
	t.st([[5.4, y + 1.0], [4.6, y + 6.6]], 7.0, bont, {"toon": 1})                                      # de flap met zijn kwastje ligt op de sneeuw
	t.ov(4.4, minf(y + 11.4, 46.4), 1.7, 1.9, blauw, {"toon": 2})
	t.st([[5.0, y - 0.4], [13.4, y + 1.2], [21.6, y - 0.4]], 6.2, bont, {"toon": 1})
	for q: Array in [[4, -1], [8, 1], [11, -1], [14, 2], [17, 0], [20, 1], [23, -1], [4, 5]]: t.stip([[q[0], int(y) + q[1]], [q[0] + 1, int(y) + q[1] + 1], [q[0] + 2, int(y) + q[1]]], bont[3])
	return t.klaar()

## Hetzelfde glas op haar portret: erachter is haar dichte oog heel groot.
static func glas_groot() -> Image:
	var t := Penseel.new(39, 39)
	t.ov(19.5, 19.5, 18.0, 18.0, KOPER, {"toon": 2, "bol": true})
	t.ov(19.5, 19.5, 14.2, 14.2, VEREN, {"toon": 1})
	t.slinger([[9.0, 18.6], [13.4, 24.0], [19.5, 25.8], [25.6, 24.0], [30.0, 18.6]], 2.8, [Color("#4F3D37")], {"lijn": false, "glad": true})
	for q: Array in [[[11.0, 21.8], [8.2, 25.0]], [[15.4, 25.0], [13.8, 29.0]], [[23.6, 25.0], [25.2, 29.0]], [[28.0, 21.8], [30.8, 25.0]]]: t.st(q, 1.8, [Color("#4F3D37")], {"lijn": false, "glad": true})
	t.st([[11.4, 14.6], [16.0, 9.8]], 2.8, [Color("#FFFFFF")], {"lijn": false, "glad": true})
	t.st([[19.6, 8.8], [21.4, 8.4]], 2.0, [Color("#FFFFFF")], {"lijn": false, "glad": true})
	return t.klaar()

## De papieren kroon van de koning, op zijn portret.
static func kroon_groot() -> Image:
	var t := Penseel.new(37, 25)
	t.vh([[3.0, 22.6], [1.8, 5.0], [10.2, 12.6], [18.5, 1.8], [26.8, 12.6], [35.2, 5.0], [34.0, 22.6]], Palet.GEEL, {"toon": 1})
	t.bk(3.0, 18.8, 34.0, 23.0, Palet.GEEL, {"toon": 2})
	for q: Array in [[18.5, 13.6, Palet.ROOD], [9.4, 16.0, Palet.BLAUW], [27.6, 16.0, Palet.BLAUW]]: t.ov(q[0], q[1], 2.2, 2.4, [q[2][2]], {"op": true, "glad": true})
	for x: int in [7, 13, 24, 30]: t.st([[x, 20.0], [x + 2, 21.6]], 1.0, [Palet.GEEL[4]], {"op": true, "glad": true, "lijn": false})      # potloodstreepjes
	return t.klaar()

## Een pan met de maan erin.
static func pan() -> Image:
	var t := Penseel.new(27, 19)
	t.ov(12, 6.6, 6.4, 6.0, Palet.GEEL, {"toon": 1})
	t.stip([[9, 4], [13, 4]], Palet.GEEL[5])
	t.stip([[9, 6], [10, 7], [11, 7], [12, 7], [13, 6]], Palet.GEEL[4])
	t.st([[21, 10.4], [25.6, 9.4]], 2.2, Palet.HOUT, {"toon": 4})
	t.vh([[2.6, 8.4], [21.6, 8.4], [21, 14.4], [18, 17.4], [6.2, 17.4], [3.2, 14.4]], GRIJS, {"toon": 2})
	t.bk(2, 7.6, 22.2, 9.8, GRIJS, {"toon": 1})
	return t.klaar()

static func tak() -> Image:
	var t := Penseel.new(27, 13)
	t.st([[1.6, 8.4], [9, 7.0], [17, 7.4], [25, 4.6]], 2.4, Palet.HOUT, {"toon": 4})
	t.st([[17, 7.4], [21.6, 11]], 1.6, Palet.HOUT, {"toon": 4})
	t.st([[7.4, 7.2], [4.6, 3.4]], 1.6, Palet.HOUT, {"toon": 4})
	for q: Array in [[22.4, 11, 20], [25, 3.4, -30], [4.0, 2.6, 40]]: t.ov(q[0], q[1], 2.4, 1.5, Palet.HERFST, {"toon": 3, "hoek": q[2]})
	t.st([[9.6, 5.6], [15.6, 6.0]], 1.5, [Color("#FFFFFF")], {"lijn": false, "glad": true})
	return t.klaar()

static func tandwiel() -> Image:
	var t := Penseel.new(19, 19)
	for i in 8:
		var a := i * TAU / 8.0
		t.st([[9.5, 9.5], [9.5 + cos(a) * 7.6, 9.5 + sin(a) * 7.6]], 3.2, KOPER, {"toon": 2, "lijn": false})
	t.ov(9.5, 9.5, 6.2, 6.2, KOPER, {"toon": 2, "bol": true, "lijn": false})
	t.gum(9.5, 9.5, 2.0)
	return t.klaar()

## De steen met "binnen": rond, met een hap eruit.
static func steen() -> Image:
	var t := Penseel.new(17, 13)
	t.bk(1.4, 1.4, 15.6, 11.6, Palet.STEEN, {"toon": 2, "rond": 3.6})
	t.gum(15.8, 2.2, 2.6)
	t.slinger([[3.8, 7.2], [5.2, 5.0], [6.4, 7.6], [8.0, 5.2], [9.4, 7.6], [11.4, 6.0]], 1.1, [Palet.STEEN[5]], {"op": true, "glad": true})
	return t.klaar()

## Het touw om zijn middel, met een knoop. Het eind sleept: dat tekent het spel (spel/schermen/slapers/sleeptouw.gd).
static func touw() -> Image:
	var t := Penseel.new(27, 12)
	t.slinger([[1.6, 2.4], [6, 6.0], [13, 7.6], [20, 6.0], [25, 2.4]], 2.8, TOUW, {"toon": 1})
	t.slinger([[1.8, 5.4], [6.4, 8.8], [13, 10.2], [19.6, 8.8], [24.6, 5.4]], 2.4, TOUW, {"toon": 2})
	for i in 7: t.stip([[3 + i * 3, 4 + [0, 2, 3, 3, 3, 2, 0][i]], [4 + i * 3, 7 + [0, 1, 2, 2, 2, 1, 0][i]]], TOUW[3])
	t.ov(17.4, 7.6, 2.6, 2.6, TOUW, {"toon": 1})
	t.stip([[17, 7], [18, 8]], TOUW[4])
	return t.klaar()

static func _ruit(t: Penseel, b: int, h: int) -> void:
	t.verf(Rect2i(0, 0, b, h), func(x: int, y: int, k: Color) -> Color:
		var a := posmod(x + (y / 5), 6) < 3
		var c := posmod(y - (x / 9), 6) < 3
		var licht := k.get_luminance()
		if a and c: return RUIT[1] if licht > 0.86 else RUIT[2]
		if a or c: return RUIT[0] if licht > 0.86 else RUIT[1]
		return k)

## Een stijf bevroren tafelkleed als mantel. Laag: over de rug van wie op vier poten staat. Hoog: om de schouders van een gans.
static func kleed(hoog: bool) -> Image:
	var t := Penseel.new(33, 25)
	if hoog: t.vh([[16.4, 1.4], [24, 1.8], [28.4, 7], [28.6, 21], [24.6, 18.6], [20.8, 23.4], [16.0, 19.8], [11.4, 23.6], [7.4, 19.4], [2.6, 20.8], [4.6, 13], [10, 5]], WIT, {"toon": 1})
	else: t.vh([[4, 4.6], [10, 1.8], [20, 1.4], [27.4, 4.2], [30.6, 11], [28.4, 19.4], [24.4, 16.6], [20.6, 20.4], [16, 17], [11.4, 20.6], [7.4, 16.8], [2.8, 18.4], [1.8, 10]], WIT, {"toon": 1})
	_ruit(t, 33, 25)
	return t.klaar()

## Een gestreepte broek op zijn kop: de band om zijn voorhoofd, de pijpen als oren, stijf van de vorst.
static func broek() -> Image:
	var t := Penseel.new(43, 27)
	var m := [Color("#F2FBF5"), Color("#D3EFE1"), Color("#A9DBC6"), Color("#7ABCA6"), Color("#5D9E8D")]
	t.vh([[13, 17], [3.4, 6.6], [2.4, 2.4], [10.6, 1.2], [20.4, 13]], m, {"toon": 2})
	t.vh([[30, 17], [39.6, 5.6], [40.6, 1.6], [32.4, 0.8], [22.6, 13]], m, {"toon": 2})
	t.vh([[11.6, 15.4], [18, 10.6], [25, 10.6], [31.4, 15.4], [30.8, 22.6], [12.2, 22.6]], m, {"toon": 2})
	t.verf(Rect2i(0, 0, 43, 27), func(x: int, y: int, k: Color) -> Color:
		var baan := posmod((x + y if x < 21 else x - y) + 1, 6)
		return k if k.get_luminance() < 0.5 else (Color("#FFFDF6") if baan < 3 else k.lerp(Color("#5D9E8D"), 0.42)))
	t.bk(11.2, 20.4, 31.8, 24.6, KOPER, {"toon": 3})
	t.bk(19.6, 19.8, 23.6, 25.2, KOPER, {"toon": 1})
	for y: float in [0.6, 1.4]: t.st([[3.2, 5.0 - y], [10.4, 3.6 - y]], 1.2, [Color("#FFFFFF")], {"op": true, "glad": true})
	return t.klaar()

## Een mus die slaapt (0) of even opkijkt (1).
static func mus(k: int) -> Image:
	var t := Penseel.new(19, 14)
	var r := [Color("#D9C3A2"), Color("#C09A74"), Color("#A47C5C"), Color("#835F4C"), Color("#65493F")]
	t.vh([[1.0, 6.4], [6.4, 6.0], [6.4, 9.4], [2.0, 8.8]], r, {"toon": 3})
	t.ov(8.6, 8.4, 5.6, 4.6, r, {"toon": 2, "bol": true})
	t.ov(10.4, 10.2, 3.8, 2.6, [Color("#F6EAD6")], {"op": true, "glad": true})
	var y := 5.6 if k else 7.0
	t.ov(12.6, y, 3.6, 3.4, r, {"toon": 2, "bol": true, "lijn": k == 1})
	t.ov(13.4, y + 1.4, 2.0, 1.5, [Color("#F6EAD6")], {"op": true, "glad": true})
	t.vh([[15.8, y - 0.2], [18.2, y + 0.9], [15.8, y + 1.8]], [KOPER[2]], {"glad": true})
	if k: t.stip([[14, 5], [14, 4]], Color("#4F3D37"))
	else: t.stip([[13, 7], [14, 7]], Color("#4F3D37"))
	return t.klaar()

static func sneeuwmuts() -> Image:
	var t := Penseel.new(25, 13)
	t.vh([[1.4, 11.2], [2.6, 7.4], [6.4, 6.4], [8, 3], [12.4, 1.4], [16.4, 3.4], [18, 6], [22, 7.2], [23.6, 11.2], [18, 12.2], [7, 12.2]], Palet.SNEEUW, {"toon": 1})
	t.ov(12.6, 4.6, 3.4, 1.8, [Palet.SNEEUW[0]], {"op": true, "glad": true})
	t.stip([[5, 9], [9, 6], [15, 8], [19, 9]], Palet.SNEEUW[3])
	return t.klaar()

## Een vacht van sneeuw: krul naast krul, over de rug heen. In het midden laat hij het lijf zien waar de kop zit.
static func wol() -> Image:
	var t := Penseel.new(38, 30)
	for q: Array in [[6, 13, 5], [5, 19, 4.6], [9, 23, 4.8], [15, 25, 4.8], [21, 24.6, 4.6], [10, 7.6, 5.0], [16.4, 5.4, 4.8], [11, 15, 6.0], [17, 18, 6.0], [17, 11, 5.6], [22, 9, 4.4], [23.4, 19, 5.0], [27, 23.6, 4.0]]:
		t.ov(q[0], q[1], q[2], q[2] * 0.94, Palet.SNEEUW, {"toon": 1, "bol": true, "lijn": false})
	for q: Array in [[8, 11], [13, 8], [12, 18], [18, 21], [18, 13], [7, 20], [23, 21]]:
		t.ring(q[0], q[1], 2.6, 2.4, 1.0, [Palet.SNEEUW[3]], {"op": true, "glad": true, "van": 20, "tot": 230})
	return t.klaar()

## Een kroon van papier, met een plakbandje.
static func kroon() -> Image:
	var t := Penseel.new(19, 14)
	t.vh([[1.6, 12.4], [1.2, 3.4], [5.4, 7.2], [9.5, 1.4], [13.6, 7.2], [17.8, 3.4], [17.4, 12.4]], Palet.GEEL, {"toon": 1})
	t.bk(1.8, 10.6, 17.2, 12.4, Palet.GEEL, {"toon": 2})
	t.ov(9.5, 8.6, 1.6, 1.8, [Palet.ROOD[2]], {"op": true, "glad": true})
	t.stip([[4, 9], [15, 9]], Palet.BLAUW[3])
	return t.klaar()

## Sneeuw, op zijn buik gesmeerd.
static func boter() -> Image:
	var t := Penseel.new(15, 13)
	t.vh([[2, 3.4], [7, 1.4], [13, 3], [12.4, 8], [9.6, 7.4], [8.8, 11.4], [6.2, 8], [3, 9.4]], Palet.SNEEUW, {"toon": 1})
	return t.klaar()

## De stoel van Ebbe (dal.baan sjouwer): hij houdt hem bij de leuning vast, het voetpunt is die leuning.
static func stoel() -> Image:
	var t := Penseel.new(25, 31)
	for q: Array in [[[5.4, 18], [4.4, 26]], [[19.4, 18], [20.6, 26]]]: t.st(q, 2.4, Palet.HOUT, {"toon": 4})      # de achterste poten
	for x: float in [6.0, 19.0]: t.st([[x, 3.4], [x, 19]], 2.8, Palet.HOUT, {"toon": 3})
	t.bk(4.6, 1.6, 20.4, 6.0, Palet.HOUT, {"toon": 2, "rond": 2})
	t.bk(6.0, 9.0, 19.0, 12.0, Palet.HOUT, {"toon": 2})
	t.vh([[4.6, 16.4], [20.4, 16.4], [22.6, 21.0], [2.4, 21.0]], Palet.ROOD, {"toon": 1})
	t.bk(2.4, 20.6, 22.6, 23.0, Palet.HOUT, {"toon": 3})
	for x: float in [4.0, 21.0]: t.st([[x, 22.6], [x, 29.4]], 2.6, Palet.HOUT, {"toon": 3})
	return t.klaar()

## Drie ballonnen aan een touwtje (dal.baan ballon); voetpunt = de knoop in zijn slurf. k = 0, 1: ze dobberen.
static func ballonnen(k: int) -> Image:
	var t := Penseel.new(43, 64)
	var q := [[10.4 - k, 19.0 + k, Palet.BLAUW], [32.4 + k, 17.0 - k, Palet.GEEL], [21.4, 11.4 + k, Palet.ROOD]]
	for b: Array in q: t.slinger([[b[0], b[1] + 10.0], [21.0 + (b[0] - 21.0) * 0.5, 44], [21, 61]], 1.0, [WIT[3]], {"lijn": false, "glad": true})
	for b: Array in q:
		t.vh([[b[0] - 1.8, b[1] + 12.0], [b[0], b[1] + 9.0], [b[0] + 1.8, b[1] + 12.0]], b[2], {"toon": 3})
		t.ov(b[0], b[1], 8.4, 9.8, b[2], {"toon": 2, "bol": true})
		t.st([[b[0] - 4.2, b[1] - 2.4], [b[0] - 2.4, b[1] - 5.6]], 1.8, [Color("#FFFFFF")], {"lijn": false, "glad": true})
	return t.klaar()

## Daar zit hij met zijn kop in.
static func sneeuwhoop() -> Image:
	var t := Penseel.new(41, 20)
	for q: Array in [[8, 13, 6.4, 4.6], [16, 10, 8.0, 7.4], [25, 9.4, 8.4, 7.8], [33, 13, 6.6, 4.8]]: t.ov(q[0], q[1], q[2], q[3], Palet.SNEEUW, {"toon": 1, "bol": true, "lijn": false})
	t.bk(3, 13, 38, 17.4, [Palet.SNEEUW[1], Palet.SNEEUW[1], Palet.SNEEUW[2], Palet.SNEEUW[3]], {"toon": 1, "rond": 2, "lijn": false})
	return t.klaar()

# ------------------------------------------------------------------ hij zakt in de grond

## 0 een barst, 1 en 2 het bobbelt, 3 een rond hoopje. Voetpunt midden.
static func aarde(k: int) -> Art.Plaat:
	var t := Penseel.new(38, 20)
	var a: Array = Palet.AARDE
	if k == 0:
		for q: Array in [[[10, 12], [15, 10], [19, 13], [24, 11], [28, 13]], [[19, 13], [17, 16]], [[24, 11], [26, 8]]]: t.st(q, 1.4, [a[4]], {"glad": true})
		return Art.Plaat.new(t.klaar(false), -19, -12)
	var h: float = [0.0, 3.4, 5.4, 7.6][k]
	t.ov(19, 13.6, 13.0 + k, 4.6, a, {"toon": 4})
	t.ov(19, 13.4 - h * 0.42, 10.6 + k, 3.0 + h * 0.62, a, {"toon": 2, "bol": true, "lijn": false})
	for q: Array in [[9, 14, 2.6], [29, 14.4, 2.4], [14, 16.4, 2.2], [24, 16.2, 2.6], [19, 12 - h * 0.6, 2.4], [25, 11, 2.0], [12.6, 10.6, 2.0]]: t.ov(q[0], q[1], q[2], q[2] * 0.8, a, {"toon": 1 if int(q[0]) % 2 else 3, "lijn": false})
	if k == 3:                                               # hij is weg: er blijft een rond gat, met een licht randje
		t.ov(19, 8.2, 6.6, 3.7, [a[0]], {"lijn": false})
		t.ov(19, 8.7, 5.6, 3.0, [Color("#59413F")], {"lijn": false})
		t.ov(19, 9.4, 4.4, 1.9, [Color("#3F2E33")], {"lijn": false})
	return Art.Plaat.new(t.klaar(), -19, -14)

## De poot van Komma, die een kaartje aanwijst.
static func wijspoot() -> Art.Plaat:
	var t := Penseel.new(20, 12)
	var r := [Color("#F4EFEA"), Color("#DAD3DC"), Color("#BDB4C2"), Color("#9C92A6")]
	t.st([[1, 6.4], [9, 6]], 5.0, Palet.ROOD, {"toon": 2})
	t.ov(12, 6, 4.2, 3.8, r, {"toon": 1, "bol": true})
	t.st([[13, 4.6], [18, 4.6]], 2.4, r, {"toon": 1})
	return Art.Plaat.new(t.klaar(), -19, -5)

# ------------------------------------------------------------------ wat er op de grond ligt

static func _slagschaduw(t: Penseel, x: float, y: float, rx: float, ry: float) -> void:
	t.ov(x, y, rx, ry, [Color("#7C7FA6")], {"glad": true, "lijn": false})

## Dezelfde broek, slap op zijn kant in de sneeuw: de pijpen over elkaar, de band opzij.
static func broek_plat() -> Image:
	var t := Penseel.new(41, 20)
	var m := [Color("#F2FBF5"), Color("#D3EFE1"), Color("#A9DBC6"), Color("#7ABCA6"), Color("#5D9E8D")]
	_slagschaduw(t, 20, 15.4, 18.0, 3.6)
	t.vh([[11, 5.4], [20, 5.0], [29, 8.4], [38.6, 12.6], [37.0, 16.2], [27, 14.4], [18, 12.4], [11, 12.4]], m, {"toon": 3})
	t.vh([[10, 6.4], [19, 7.4], [26.6, 12.0], [31.6, 16.6], [27.4, 18.6], [19, 15.8], [10, 15.4]], m, {"toon": 2})
	t.verf(Rect2i(0, 0, 41, 20), func(x: int, y: int, c: Color) -> Color:
		return c if c.get_luminance() < 0.56 else (Color("#FFFDF6") if posmod(x + y / 2, 6) < 3 else c.lerp(Color("#5D9E8D"), 0.42)))
	t.st([[8.8, 5.6], [8.2, 15.0]], 3.6, KOPER, {"toon": 3})
	t.bk(6.8, 9.0, 10.4, 12.0, KOPER, {"toon": 1})
	return t.klaar()

## Het kleed ligt gevouwen, zoals het viel.
static func kleed_plat() -> Image:
	var t := Penseel.new(39, 20)
	_slagschaduw(t, 19.4, 15.0, 17.6, 3.8)
	t.vh([[2.4, 13.0], [8, 7.0], [17, 8.4], [24, 5.0], [33, 8.6], [36.6, 13.4], [29, 16.8], [21, 14.8], [12, 17.8]], WIT, {"toon": 1})
	_ruit(t, 39, 20)
	t.slinger([[8, 13.4], [15, 12.0], [22, 12.6]], 1.2, [RUIT[3]], {"op": true, "glad": true})
	t.slinger([[24, 7.6], [27, 10.6], [26, 13.6]], 1.2, [RUIT[3]], {"op": true, "glad": true})
	return t.klaar()

# ------------------------------------------------------------------ het eind van het stuk (kasteel): wat de draak met zijn bloem doet

## De boterham van Brom op een bord. 0 wit en koud, 1 aan een kant goud, 2 bruin; 3 en 4 bruin, en hij dampt.
static func boterham(k: int) -> Image:
	var t := Penseel.new(35, 34)
	if k > 2: for q: Array in [[12.0, 0.0], [18.0, 1.4], [24.0, 0.6]]:
		var s := 1.0 if k == 3 else -1.0
		t.slinger([[q[0], 11.0], [q[0] + 1.8 * s, 7.4 - q[1]], [q[0] - 1.8 * s, 4.0 - q[1]], [q[0] + 0.8 * s, 1.4]], 1.5, [Color("#FFFDF6")], {"lijn": false, "glad": true})
	t.ov(17.4, 28.0, 16.0, 4.8, JEANS, {"toon": 0})
	t.ov(17.4, 27.2, 12.0, 3.0, [WIT[1]], {"op": true, "glad": true})
	var kruim: Array = [[Color("#FFFDF3"), Color("#FBF3DF"), Color("#EFE3C6"), Color("#DCC9A2"), Color("#C0A67C")], [Color("#FFF3CC"), Color("#FBE3A8"), Color("#EFC97E"), Color("#D9A85C"), Color("#B98449")],
		[Color("#FFE3A4"), Color("#F8C878"), Color("#E9AA56"), Color("#CE8741"), Color("#A96A38")]][mini(k, 2)]
	var korst: Array = [Palet.HOUT[1], Palet.HOUT[2], Palet.HOUT[3], Palet.HOUT[4]] if k == 0 else [Color("#D99A55"), Color("#BD7C41"), Color("#9C6236"), Color("#7C4D33")]
	t.vh([[5.4, 26.4], [5.6, 17.4], [3.8, 14.6], [6.0, 11.4], [11.4, 10.0], [17.4, 11.0], [23.4, 10.0], [28.8, 11.4], [31.0, 14.6], [29.2, 17.4], [29.4, 26.4], [17.4, 27.8]], korst, {"toon": 1})
	t.vh([[7.6, 24.6], [7.8, 17.2], [6.2, 14.6], [8.0, 12.8], [12.0, 12.0], [17.4, 13.0], [22.8, 12.0], [26.8, 12.8], [28.6, 14.6], [27.0, 17.2], [27.2, 24.6], [17.4, 25.8]], kruim, {"toon": 1, "glad": true})
	if k == 1: t.vh([[7.6, 24.6], [7.8, 17.2], [6.2, 14.6], [8.0, 12.8], [12.0, 12.0], [15.0, 25.4]], [Color("#FFFDF3")], {"op": true, "glad": true, "lijn": false})
	for q: Array in [[11, 16], [15, 20], [21, 16], [24, 21], [18, 23], [10, 22]]: t.stip([q], kruim[3])
	if k > 1: for q: Array in [[[10.4, 15.0], [13.0, 14.0]], [[20.0, 14.6], [23.0, 14.6]]]: t.st(q, 1.2, [Color("#FFF6D8")], {"op": true, "glad": true, "lijn": false})
	return t.klaar()

const GLOED_L := [Color("#FFFDF0"), Color("#FFF0B8"), Color("#FFD98A"), Color("#FFB765"), Color("#F08F5B")]

static func _krans(t: Penseel, m: Vector2, r: float, n: int, draai: float) -> void:
	for i in n:
		var a := TAU * i / n + draai
		t.ov(m.x + cos(a) * r, m.y + sin(a) * r, r * 0.62, r * 0.62, GLOED_L, {"toon": 2, "lijn": false})
	for i in n:
		var a := TAU * i / n + draai
		t.ov(m.x + cos(a) * r * 0.86, m.y + sin(a) * r * 0.86, r * 0.34, r * 0.34, [GLOED_L[1]], {"glad": true, "lijn": false})
	t.ov(m.x, m.y, r * 0.62, r * 0.62, [GLOED_L[0]], {"glad": true, "lijn": false})

static func _gloed(b: int, h: int, m: Vector2, r: float, sterk: float) -> Image:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h: for x in b:
		var d := Vector2(x + 0.5, y + 0.5).distance_to(m) / r
		var s := (1.0 - d) * sterk
		if s > 0.0: img.set_pixel(x, y, Color(1.0, 0.88, 0.56, (floorf(s * 5.0 + (0.5 if (x + y) % 2 else 0.0)) / 5.0) * 0.75))
	return img

## Een bloem van licht op een steeltje. 0 een knop, 1 half open, 2 en 3 open: hij ademt. Zestien pixels breed, met een krans licht eromheen.
static func lichtbloem(k: int) -> Image:
	var t := Penseel.new(33, 34)
	var m := Vector2(16.4, 13.6)
	t.st([[16.4, 15], [16.4, 24]], 2.0, Palet.MINT, {"toon": 3})
	if k > 0: t.ov(20.0, 21.0, 3.2, 1.7, Palet.MINT, {"toon": 2, "hoek": -24.0})
	if k == 0: t.vh([[13.4, 15.4], [14.0, 11.0], [16.4, 8.0], [18.8, 11.0], [19.4, 15.4], [16.4, 17.4]], GLOED_L, {"toon": 3})
	else: _krans(t, m, [0.0, 4.2, 6.0, 6.4][k], 6, 0.52 if k == 3 else 0.3)
	var bloem := t.klaar(k == 0)
	if k == 0: return bloem
	var uit := _gloed(33, 34, m, 13.0 + k, [0.0, 0.5, 0.8, 0.9][k])
	uit.blend_rect(bloem, Rect2i(0, 0, 33, 34), Vector2i.ZERO)
	return uit

## Dezelfde bloem los in de lucht: zo komt hij uit zijn bek.
static func vliegbloem(k: int) -> Image:
	var t := Penseel.new(29, 29)
	_krans(t, Vector2(14.5, 14.5), 6.2, 6, 0.52 * k)
	var uit := _gloed(29, 29, Vector2(14.5, 14.5), 14.4, 0.85)
	uit.blend_rect(t.klaar(false), Rect2i(0, 0, 29, 29), Vector2i.ZERO)
	return uit
