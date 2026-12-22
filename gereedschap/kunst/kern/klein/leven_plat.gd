# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klein leven dat te klein is voor een lijf, en alles van het weer: met de hand in pixels, of met het penseel. Voor onderdelen/leven.gd. Wat kan kijken
## heet <beest>/<houding>/<r> (r 0 = rechts, 3 = links); de rest <ding>#k. Voetpunt in het midden, tenzij het op de grond staat (STAAT).
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const Ruis := preload("res://kern/ruis.gd")

const X := Color("#4F3D37")
const WIT := Color("#FFFDF6")

## naam -> [letters, {houding: rijen}]; kijkt naar rechts
const BEEST := {
	"libel": [{"b": "#5FA9D6", "B": "#3F7FB4", "x": "#4F3D37", "v": "#E4F6FB", "u": "#A4CFE0"}, {
		"vliegA": ["....uu..uu....", "...uvvuuvvu...", "....uvvvvu....", "BbBbBbbbbbxx..", ".BbBbBbbbbxx..", ".....uvvu.....", "......uu......"],
		"vliegB": ["..............", "..............", "..uuuuuuuuu...", "BbBbvvbvvbxx..", ".BbBbBbbbbxx..", "...uuuuuuuu...", ".............."],
		"rust": ["..............", "..uuuu........", ".uvvvvuuu.....", "BbBbBbbbbbxx..", ".BbBbBbbbbxx..", "........x.x...", ".............."]}],
	"libel@groen": [{"b": "#7CC58E", "B": "#4F9A70", "x": "#4F3D37", "v": "#EFFAEA", "u": "#B4D8BC"}, "libel"],
	"lieveheer": [{"r": "#E8705E", "R": "#BE4F50", "x": "#4F3D37", "w": "#FFFDF6"}, {
		"loopA": ["..rrrr...", ".rrxrrxxx", "Rrrrrxxwx", "RxrrRrxxx", ".x..x.x.."], "loopB": ["..rrrr...", ".rrxrrxxx", "Rrrrrxxwx", "RxrrRrxxx", "..x..x.x."],
		"vliegA": [".uu.uu...", "uvvuvvu..", ".rrrrxxx.", "RrxrrxwxX", ".RrrRrxx."], "vliegB": [".........", "uuuuuu...", ".rrrrxxx.", "RrxrrxwxX", ".RrrRrxx."]}],
	"mieren": [{"x": "#7A5548", "X": "#5F4038", "k": "#E2B67C", "K": "#C08E58", "r": "#E8705E", "g": "#80B477", "w": "#FFFDF6"}, {
		"loopA": [
			".........................................gg...", ".........................................rrr..", "........................kkkk............rrwrr.", "........................kKkkk...........rrrrr.",
			".xx.xX....xx.xX....xx.xXkkKk.xx.xX....xx.rrr..", "xxxxxx...xxxxxx...xxxxxxxxx.xxxxxx...xxxxxxxx.", ".x.x.x....x.x.x....x.x.x.x...x.x.x....x.x.x..."],
		"loopB": [
			"..............................................", ".........................................gg...", ".........................................rrr..", "........................kkkk............rrwrr.",
			".xx.xX....xx.xX....xx.xXkKkkkxx.xX....xx.rrrr.", "xxxxxx...xxxxxx...xxxxxxkkKkxxxxxx...xxxxxxrr.", "x.x.x....x.x.x....x.x.x.x...x.x.x....x.x.x...."]}],
	"kat": [{"o": "#F2B27A", "O": "#D98F5C", "l": "#FCE6CC", "x": "#4F3D37", "p": "#EE9AA4", "g": "#8CC27E", "w": "#FFFDF6"}, {
		"midden": [".O.......O.", "OoO.....OoO", "OpooOoOoopO", "OooooOooooO", "OogxooogxoO", "OogxooogxoO", "OoollpllooO", ".OollxxlloO", "..OolllooO.", ".OooooooooO", "OooOooooOoo", "OoooooooooO"],
		"zij": [".O.......O.", "OoO.....OoO", "OpooOoOoopO", "OooooOooooO", "OooxgooooxO", "OooxgooooxO", "OooollpllOO", ".OoollxxlO.", "..OoolloO..", ".OooooooooO", "OooOooooOoo", "OoooooooooO"],
		"dicht": [".O.......O.", "OoO.....OoO", "OpooOoOoopO", "OooooOooooO", "OooooooooOO", "OxxxooxxxoO", "OoollpllooO", ".OollxxlloO", "..OolllooO.", ".OooooooooO", "OooOooooOoo", "OoooooooooO"],
		"gaap": [".O.......O.", "OoO.....OoO", "OpooOoOoopO", "OooooOooooO", "OxxoooooxxO", "OooollloooO", "OoolxxxllO.", ".OolxppxloO", "..Oolpplo..", ".OooooooooO", "OooOooooOoo", "OoooooooooO"]}],
	"mot": [{"m": "#D8C3A5", "M": "#B0927A", "l": "#F4E8D4", "x": "#5F4C48"}, {
		"vliegA": ["mm...mm", "mlmxmlm", ".MmxmM.", "..MxM..", "...x..."], "vliegB": [".......", ".m.x.m.", ".MmxmM.", ".MMxMM.", "...x..."], "rust": [".......", "...x...", "..mxm..", ".mlxlm.", ".MM.MM."]}],
	"spin": [{"p": "#8E7BB0", "P": "#6C5B90", "l": "#B7A6D2", "x": "#4F3D37", "w": "#FFFDF6"}, {
		"rust": ["....x....", "x..lll..x", ".xplllpx.", "..wxpwx..", "xxwxpwxxx", "..PpppP..", ".x.PPP.x.", "x..x.x..x"],
		"trap": ["....x....", ".x.lll.x.", "x.plllp.x", "..wxpwx..", ".xwxpwxx.", "x.PpppP.x", "..xPPPx..", ".x.....x."],
		"dicht": ["....x....", "x..lll..x", ".xplllpx.", "..ppppp..", "xxxxpxxxx", "..PpppP..", ".x.PPP.x.", "x..x.x..x"]}],
	"kat@grijs": [{"o": "#B9B2C4", "O": "#948CA4", "l": "#F1ECF2", "x": "#4F3D37", "p": "#EE9AA4", "g": "#F0C65E", "w": "#FFFDF6"}, "kat"],
	"ganzen": [{"x": "#6D6684", "X": "#8D86A6"}, {
		"vliegA": ["x...x.....................", ".x.x......x...x...........", "..xX.......x.x............", "............xX......x...x.", "x...x................x.x..", ".x.x......x...x.......xX..", "..xX.......x.x............", "............xX............"],
		"vliegB": ["..........................", "..........................", "..xX......................", "xx..xx......xX............", "..........xx..xx......xX..", "..xX................xx..xx", "xx..xx......xX............", "..........xx..xx.........."]}],
	"zwaluw": [{"b": "#5C6A9A", "w": "#FFF1E2", "r": "#E58A72"}, {
		"vliegA": ["b.........b", ".bb.....bb.", "..bbb.bbb..", "...bbbbbr..", "b.bbwwwb...", ".b.........", "..........."], "vliegB": ["...........", "...........", "...........", ".bbbbbbbbr.", "bbbbwwwbbbb", ".b.......bb", "..........."],
		"zeil": ["...........", "...........", "bbb.....bbb", "..bbbbbbbr.", "b..bwwwb...", ".b.........", "..........."]}],
}
## losse dingen: naam -> [letters, [rijen per beeldje]]
const DING := {
	"adem": [{"w": "#FFFFFFF0", "v": "#9FB7D6B8"}, [["vv", "vv"], [".vvv.", "vwwwv", "vwwv.", ".vv.."], ["..vvv..", ".vwwwv.", "vwwwwwv", "vwwvwwv", ".vv.vv."], [".vv..v.", "v..v..v", "..v..v.", ".v...v."]]],
	"rimpel": [{"w": "#FFFFFFD0", "v": "#FFFFFF80"}, [["www"], [".vwwwv.", "v.....v", ".vwwwv."], ["..vvvvvvv..", ".v.......v.", "v.........v", ".v.......v.", "..vvvvvvv.."]]],
	"spat": [{"c": "#D9F1F8", "b": "#9CCBE2"}, [["b.b", ".c."], ["c...c", ".b.b.", "..c.."], ["b.....b", "..c.c..", "......."]]],
	"plonsje": [{"c": "#EAF9FC", "b": "#9CCBE2"}, [["...c...c...", "..cb.c.bc..", "..bc.b.cb..", "...cbbbc..."], ["c..c...c..c", ".b...c...b.", "..cb...bc..", "...b.c.b..."], [".c.......c.", "b...c.c...b", "...........", "...b...b..."]]],
	"drup": [{"b": "#7FB6D8", "c": "#E2F6F4"}, [["b", "c", "b"]]],
	"vlok": [{"w": "#FFFFFF", "c": "#C6DDF0"}, [["...w...", ".w.w.w.", "..www..", "wwwcwww", "..www..", ".w.w.w.", "...w..."], ["..w....", ".w...w.", "..w.w.w", "...c...", "w.w.w..", ".w...w.", "....w.."]]],
	"pluis": [{"w": "#FFFFFF", "v": "#E9E4DC", "k": "#9A7450"}, [["w.v.w", ".www.", "w.w.v", "..k..", "..k..", "..K.."], [".w.vw", "w.ww.", ".ww.v", "..k..", ".k...", ".K..."]]],
	"veer": [{"w": "#FFFDF6", "v": "#D9CDE0", "k": "#A79BB4"}, [["......wv.", "...wwwwkw", ".wwwkkkw.", "wwkkwwv..", "kk.vv...."], ["kvv......", ".kwwwv...", ".wkkwwwv.", "..vwkkwww", "....vvwk."]]],
	"herfstblad": [{"o": "#F0AA69", "O": "#DB8A5E", "y": "#FBC97F", "r": "#DE6F62", "R": "#BE5555"}, [[".oo...", "oyoOo.", ".oOyoo", "..ooO.", "....O."], ["ooo..", "OOOoo", ".oooo"], [".rr...", "rRrrr.", ".rrRrr", "..rrR.", "....R."], ["...rr", ".rrRr", "rRRrr", ".rr.."]]],
	"stofje": [{"w": "#FFF8DC", "v": "#FFF2C0B0", "u": "#FFEFB060"}, [["u"], ["v"], ["vu", "uv"], ["w"]]],
	"sneeuwplof": [{"w": "#FFFFFF", "c": "#DCE7F4", "b": "#B4C8E0"}, [["..www...", ".wwwwwc.", "wwwwwwcc", "cwwwcccb", ".cccbbb."], [".....ww....w..", "..wwwwwwc.wwc.", ".wwwwwwwwcwwcc", "ccwwccwwcccccb", ".bbbbbbbbbbbb."]]],
	"zzz": [{"w": "#FFFDF6D8", "v": "#BEB4D4C0"}, [[".v.", "vwv", ".v."], [".vvv.", "vw..v", "v...v", ".vvv."], ["..vvv..", ".vw..v.", "v.....v", ".v...v.", "..vvv.."]]],
}
const STAAT := ["lieveheer", "mieren", "kat", "kat@grijs", "kat~", "kat~@grijs", "sneeuwplof"]

static func _kl(d: Dictionary) -> Dictionary:
	var uit := {"X": X, "o": Palet.LETTERS["o"]}
	for k: String in d: uit[k] = Color(d[k])
	return uit

static func alle() -> Dictionary:
	var uit := {}
	for n: String in BEEST:
		var h = BEEST[n][1]
		if h is String: h = BEEST[h][1]
		var kl := _kl(BEEST[n][0])
		if n == "lieveheer": kl.merge({"u": Color("#A9CFDF"), "v": Color("#F2FBFD")})
		for doet: String in h:
			var r: Array = h[doet]
			for rij: String in r: if rij.length() != (r[0] as String).length(): push_error("%s %s: rij '%s' is niet even breed" % [n, doet, rij])
			for kant in [0, 3]: uit["%s/%s/%d" % [n, doet, kant]] = _vel(r if kant == 0 else r.map(func(t: String): return t.reverse()), kl, n in STAAT)
	for r: String in RAMEN: _achter_raam(uit, r)
	for n: String in DING:
		for k in DING[n][1].size():
			var r: Array = DING[n][1][k]
			for rij: String in r: if rij.length() != (r[0] as String).length(): push_error("%s#%d: rij '%s' is niet even breed" % [n, k, rij])
			uit["%s#%d" % [n, k]] = _vel(r, _kl(DING[n][0]), n in STAAT)
	for k in 5: uit["hoed#%d" % k] = _penseel(hoed(k), 14, 14 if k < 4 else 19)
	for k in 9: uit["walvis#%d" % k] = _penseel(walvis(k), 24, 40)
	for k in 4: uit["valster#%d" % k] = _valster(k)
	for k in 3: for i in 4: uit["bladgroot%d#%d" % [k, i]] = _vel(BLADVORM[i], _kl(BLAD[k]), false)
	for k in 2: uit["bladbeest#%d" % k] = _vel(BLADBEEST[k], {"o": Color("#FAD27A"), "O": Color("#E5AE55"), "R": Color("#AE7A3E"), "r": Color("#DE5F56"), "x": X, "w": Color("#FFFDF6")}, false)
	for k in 2: uit["ballon#%d" % k] = _penseel(ballon(k), 8, 26)
	for k in 2: uit["luchtballon#%d" % k] = _penseel(luchtballon(k), 14, 38)
	for k in 3: uit["wolkwalvis#%d" % k] = _penseel(wolkwalvis(k), 36, 24)
	for k in 3: uit["wolkkomma#%d" % k] = _penseel(wolkkomma(k), 26, 28)
	for k in 3: uit["plas#%d" % k] = _plas(k)
	for k in 2: uit["schaduw#%d" % k] = _schaduw([Vector2(8, 3.4), Vector2(4.6, 2.2)][k])
	uit["regenboog"] = _regenboog()
	for k in 2: uit["bui#%d" % k] = _bui(k)
	for k in 2: uit["mist#%d" % k] = _mist(k)
	return uit

## De ramen waar een kat achter kan zitten: naam -> [plek, x en y van zijn voetpunt, welke kleur het glas heeft]. De naam staat ook in leven.json bij `punten`.
const RAMEN := {"gevel": ["markt", 207, 58, "blauw"], "bakker": ["markt", 95, 50, "blauw"], "boom": ["openplek", 249, 142, "blauw"], "kasteel": ["ruine", 239, 199, "geel"], "patrijs": ["post", 38, 76, "blauw"]}

## Een kat die achter het kozijn en de roeden zit: van hem blijft alleen over wat op glas valt. "kat~<raam>/<houding>/<r>"
static func _achter_raam(uit: Dictionary, raam: String) -> void:
	var g: Array = RAMEN[raam]
	var plek := Image.load_from_file(ProjectSettings.globalize_path("res://").path_join("../../spel/plekken/%s/achter.png" % g[0]))
	for n: String in ["kat", "kat@grijs"]:
		for doet: String in BEEST["kat"][1]:
			var r: Array = BEEST["kat"][1][doet] + ["OoooooooooO", "OoooooooooO", "OoooooooooO", "OoooooooooO"]
			for kant in [0, 3]:
				var q := _vel(r if kant == 0 else r.map(func(t: String): return t.reverse()), _kl(BEEST[n][0]), true)
				for y in q.img.get_height(): for x in q.img.get_width():
					var k := plek.get_pixel(g[1] + q.dx + x, g[2] + q.dy + y)
					if not (k.b - k.r > 0.09 if g[3] == "blauw" else k.r - k.b > 0.25): q.img.set_pixel(x, y, Color(0, 0, 0, 0))
				uit["%s/%s/%d" % [n.replace("kat", "kat~" + raam), doet, kant]] = q

static func _vel(r: Array, kl: Dictionary, staat: bool) -> Art.Plaat:
	return Teken.vel(r, kl, -((r[0] as String).length() / 2), -r.size() + 1 if staat else -(r.size() / 2))

static func _penseel(img: Image, mx: int, my: int) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - mx, r.position.y - my)

# ------------------------------------------------------------------ dingen die waaien en zweven

const STRO := [Color("#FFF0C0"), Color("#F8DD9C"), Color("#EBC67E"), Color("#D2A564"), Color("#B0854E")]

## Een strohoed: 0..3 rollend in de wind, 4 = met een mus erin (de rand ligt dan op de grond).
static func hoed(k: int) -> Image:
	var t := Penseel.new(28, 28)
	var draai: float = [0.0, 62.0, 180.0, 250.0, 180.0][k]
	var m := Vector2(14, 14)
	var o := {"hoek": draai}
	var op := Vector2(0, -3.6).rotated(deg_to_rad(draai))
	if k != 4: t.ov(m.x, m.y, 11.0, 3.4, STRO, {"hoek": draai, "toon": 2})
	t.ov(m.x + op.x, m.y + op.y, 6.2, 5.0, STRO, {"hoek": draai, "bol": true, "toon": 2})
	var lint := op * 0.42
	if k in [0, 2, 4]: t.bk(m.x + lint.x - 6.0, m.y + lint.y - 1.2, m.x + lint.x + 6.0, m.y + lint.y + 1.2, Palet.BLAUW, {"toon": 2, "op": true, "hoek": draai})
	else: t.bk(m.x + lint.x - 5.6, m.y + lint.y - 1.2, m.x + lint.x + 5.6, m.y + lint.y + 1.2, Palet.BLAUW, o.merged({"toon": 2, "op": true}))
	if k == 4: t.ov(m.x, m.y - 0.2, 11.0, 2.8, STRO, {"toon": 1})
	elif k == 0: t.ov(m.x, m.y + 0.8, 11.0, 2.4, STRO, {"toon": 1})
	return t.klaar()

static func ballon(k: int) -> Image:
	var t := Penseel.new(16, 28)
	var z := [0.0, 1.0][k] as float
	t.schuif = Vector2.ZERO
	t.ov(8, 7, 5.4, 6.4, Palet.ROOD, {"bol": true, "toon": 2})
	t.vh([[7, 13], [9.4, 13], [10, 15], [6.4, 15]], Palet.ROOD, {"toon": 3})
	t.stip([[10, 4], [11, 5]], Color("#FFF4EC"))
	var img := t.klaar()
	for y in range(15, 27): img.set_pixel(8 + roundi(sin((y + z * 3.0) * 0.7) * 1.2), y, Color("#8A7A84"))
	return img

static func luchtballon(k: int) -> Image:
	var t := Penseel.new(28, 40)
	t.st([[8, 22], [10.6, 31]], 1.0, [Color("#9A7450")], {"lijn": false})
	t.st([[20, 22], [17.4, 31]], 1.0, [Color("#9A7450")], {"lijn": false})
	t.ov(14, 12.4, 11.4, 11.6, Palet.BLAUW, {"bol": true, "toon": 1})
	t.vh([[5.4, 19.6], [22.6, 19.6], [17.6, 26], [10.4, 26]], Palet.BLAUW, {"toon": 2, "lijn": false, "glad": true})
	t.ov(14, 12.4, 6.4, 11.4, Palet.GEEL, {"bol": true, "toon": 1, "op": true})
	t.ov(14, 12.4, 2.2, 11.4, Palet.ROZE, {"toon": 1, "op": true, "glad": true})
	t.vh([[10.4, 23], [17.6, 23], [16.6, 26], [11.4, 26]], Palet.ROOD, {"toon": 2, "op": true})
	t.bk(9.6, 31, 18.4, 37, Palet.HOUT, {"toon": 2, "rond": 1.0})
	# een muisje met een sjaal, dat zwaait
	t.ov(11.6, 27.2, 1.5, 1.6, Palet.ROZE, {"toon": 2, "glad": true})
	t.ov(16.4, 27.2, 1.5, 1.6, Palet.ROZE, {"toon": 2, "glad": true})
	t.ov(14, 29.4, 2.7, 2.4, [Color("#D6CDDA"), Color("#C6BCCB"), Color("#B4A9BB")], {"toon": 1})
	t.stip([[12, 29], [15, 29]], X)
	t.stip([[14, 30]], Palet.ROZE[3])
	if k == 1: t.st([[17, 30.4], [20, 27.4]], 1.4, [Color("#C6BCCB")], {"lijn": false})
	else: t.st([[17, 31], [20.2, 30.4]], 1.4, [Color("#C6BCCB")], {"lijn": false})
	return t.klaar()

## Een kleine walvis die boven komt: 0 een bult, 1 hij kijkt, 2 en 3 spuiten, 4 ogen dicht, 5 tot 7 zijn staart zwaait, 8 de klap. Rij 40 is het wateroppervlak.
static func walvis(k: int) -> Image:
	var t := Penseel.new(50, 44)
	var huid := [Color("#A9CBE6"), Color("#86AFD6"), Color("#6A95C4"), Color("#527CAE"), Color("#446A98")]
	if k < 5:
		t.ov(23, 41 + (5 if k == 0 else 0), 17, 14, huid, {"bol": true, "toon": 1})
		if k > 0: t.ov(29, 43, 11.4, 6.0, [Color("#F2F8FB"), Color("#E2EEF6"), Color("#CADDEB")], {"toon": 1, "op": true})
	elif k < 8:
		var a: float = [0.0, -13.0, 13.0][k - 5]
		t.vh([[19, 42], [21.6, 27], [26.4, 27], [29, 42]], huid, {"toon": 2})
		for zij: float in [-1.0, 1.0]:
			var vin := [Vector2(0, 5), Vector2(3.4, -1), Vector2(10, -7), Vector2(17.6, -9), Vector2(15.4, -2), Vector2(9.6, 3.4), Vector2(3, 6.4)]
			t.vh(vin.map(func(q: Vector2) -> Array: return [24.0 + q.x * zij, 22.0 + q.y + q.x * zij * a * 0.026]), huid, {"toon": 1 if zij < 0.0 else 2})
	var img := t.klaar()
	img.fill_rect(Rect2i(0, 40, 50, 4), Color(0, 0, 0, 0))
	if k in [1, 2, 3]:
		img.fill_rect(Rect2i(30, 31, 3, 4), X)
		img.set_pixel(32, 31, WIT)
	if k in [1, 2, 3, 4]: for q in [[34, 38], [35, 37], [36, 36]]: img.set_pixel(q[0], q[1], Color("#446A98"))
	if k == 4: for q in [[29, 33], [30, 34], [31, 34], [32, 34], [33, 33]]: img.set_pixel(q[0], q[1], X)
	if k in [2, 3, 4]:                                   # een fontein die naar twee kanten omvalt
		var hoog: float = [9.0, 17.0, 12.0][k - 2]
		for zij: float in [-1.0, 1.0]: for i in 26:
			var u := i / 25.0
			var q := Vector2(20.0 + zij * u * 8.0, 27.0 - hoog * 4.0 * u * (1.0 - u * 0.78) * 0.62)
			if k < 4 or i % 3 == 0: img.fill_rect(Rect2i(roundi(q.x) - (1 if zij < 0.0 else 0), roundi(q.y), 2, 2), WIT if i % 4 < 2 else Color("#BFE3F0"))
	var breed: float = [13.0, 19.0, 19.0, 19.0, 19.0, 9.0, 9.0, 9.0, 21.0][k]
	for x in range(ceili(24 - breed), floori(24 + breed) + 1):
		var h := 2 if (x * 7 + k * 3) % 5 < 3 else 1
		img.fill_rect(Rect2i(x, 40 - h, 1, h + 1), WIT if (x + k) % 3 else Color("#CBE8F2"))
	if k == 8: for i in 26:
		var a := PI * (0.12 + 0.76 * i / 25.0)
		img.fill_rect(Rect2i(24 + roundi(cos(a) * (12 + i % 4 * 3)), 38 - roundi(sin(a) * (9 + i % 3 * 5)), 2, 2), WIT if i % 2 else Color("#CBE8F2"))
	return img

## Een vallende ster: 0 en 1 hij flonkert op zijn plek, 2 hij valt met een lange staart, 3 alleen de staart nog.
static func _valster(k: int) -> Art.Plaat:
	const B := 66
	const H := 27
	if k < 2: return _vel([["..w..", "..w..", "wwWww", "..w..", "..w.."], ["....y....", "....w....", "..y.w.y..", "...www...", "ywwwWwwwy", "...www...", "..y.w.y..", "....w....", "....y...."]][k], {"w": Color("#FFF8DE"), "W": Color.WHITE, "y": Color("#FFEDB0A0")}, false)
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var kop := Vector2(5, 22)
	var punt := Vector2(65, 1)
	for y in H: for x in B:
		var q := Vector2(x, y) - kop
		var as_ := (punt - kop).normalized()
		var u := q.dot(as_) / kop.distance_to(punt)
		var v := absf(q.dot(as_.orthogonal()))
		if u < 0.0 or u > 1.0: continue
		var dik := 2.9 * (1.0 - u) + 0.5
		if v > dik: continue
		var trap := int((1.0 - u) * 5.0 + (0.5 if (x + y) % 2 == 0 else 0.0))
		var kl: Color = Color("#FFFBEA") if v < dik * 0.45 and u < 0.45 else Color("#FFE9A6") if u < 0.6 else Color("#F6D8C0")
		img.set_pixel(x, y, Color(kl, [0.16, 0.34, 0.56, 0.78, 0.95, 1.0][clampi(trap - (1 if k == 3 else 0), 0, 5)] * (0.5 if k == 3 else 1.0)))
	if k == 2: for d in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1], [2, 0], [-2, 0], [0, 2], [0, -2], [1, 1], [-1, -1], [1, -1], [-1, 1], [3, 0], [-3, 0], [0, 3], [0, -3]]: img.set_pixel(5 + d[0], 22 + d[1], Color.WHITE)
	return Art.Plaat.new(img, -5, -22)

const BLAD := [{"o": "#F4AE68", "O": "#DE8850", "R": "#A85B3C"}, {"o": "#E4745F", "O": "#C75651", "R": "#8F3F45"}, {"o": "#FAD27A", "O": "#E5AE55", "R": "#AE7A3E"}]
## Een herfstblad van dichtbij, 9 x 8: vier standen terwijl het tuimelt.
const BLADVORM := [["....o....", ".o.ooo.o.", ".ooooooo.", "ooooOoooo", ".ooOooOR.", "..OooOR..", ".R.RRR...", "R........"], [".........", "..oooo...", ".oooooooo", "oOOOOOoR.", ".RRRRR..."],
	[".o.o.....", ".oooooo..", "oooOooooo", ".oooOooo.", ".OoooOoR.", "..ROooOR.", "...RRR.R.", "........R"], [".....oo", "..oooOR", "ooOOR..", "RR....."]]

## Een blad met een lieveheersbeestje erop dat meereist (aflevering 2). Het zwaait met een pootje.
const BLADBEEST := [["....rrr.....", "...rxrrxx...", "o.orrrxrwx.o", ".oooxoxooooo", "oOoooooooOo.", ".oOOooooOO.R", "..RROOOOR...", ".R..RRR....."],
	["....rrr...x.", "...rrxrxx.x.", ".ooxrrrrwxo.", "ooooxoxoooo.", ".oOooooooOoo", "..OOOoooOO..", "..RRROOR....", ".R...RR....."]]

const WOLK := [Color("#FFFFFF"), Color("#FFFFFF"), Color("#F6FAFD"), Color("#E3ECF6"), Color("#CFDDEC")]

static func _bollen(t: Penseel, b: Array, toon := 1) -> void:
	for q in b: t.ov(q[0], q[1], q[2], q[3], WOLK, {"toon": toon, "glad": true, "lijn": false})

## De onderkant van een wolk is wat grijzer.
static func _wolkschaduw(img: Image) -> Image:
	var r := img.get_used_rect()
	for x in range(r.position.x, r.end.x):
		var diep := 0
		for y in range(r.end.y - 1, r.position.y - 1, -1):
			if img.get_pixel(x, y).a < 0.5:
				diep = 0
				continue
			if diep < 2 + int(Ruis.punt(x / 4, 1, 3) * 2.0): img.set_pixel(x, y, WOLK[3])
			diep += 1
	return img

## Een wolk die sprekend op een walvis lijkt: 1 = hij spuit een wolkje, 2 = zijn staart gaat omhoog.
static func wolkwalvis(k: int) -> Image:
	var t := Penseel.new(72, 36)
	_bollen(t, [[24, 23, 16, 8.4], [36, 22, 17, 9], [14, 24, 8, 6], [48, 24, 12, 5.6]])
	var st := -3.0 if k == 2 else 0.0
	t.st([[54, 24], [62, 19 + st]], 4.6, WOLK, {"toon": 1, "glad": true, "lijn": false})
	t.ov(61, 15 + st, 3.0, 4.2, WOLK, {"toon": 1, "glad": true, "lijn": false, "hoek": -30.0})
	t.ov(67, 18 + st, 4.2, 2.6, WOLK, {"toon": 1, "glad": true, "lijn": false, "hoek": -14.0})
	var img := _wolkschaduw(t.klaar(false))
	if k == 1:
		for q in [[27, 6, 1, 6], [28, 6, 1, 6], [25, 4, 2, 1], [29, 4, 2, 1], [26, 5, 4, 1], [22, 3, 3, 2], [31, 3, 3, 2], [20, 5, 2, 2], [34, 5, 2, 2], [19, 8, 1, 2], [36, 8, 1, 2]]: img.fill_rect(Rect2i(q[0], q[1], q[2], q[3]), WOLK[0])
	img.fill_rect(Rect2i(15, 21, 2, 2), Color("#8FA9C6"))
	for q in [[8, 26], [9, 27], [10, 27], [11, 28], [12, 28], [13, 28], [14, 28]]: img.set_pixel(q[0], q[1], Color("#B4C8DE"))
	return img

## Een wolk met muizenoren: 1 = hij knipoogt, 2 = hij zwaait.
static func wolkkomma(k: int) -> Image:
	var t := Penseel.new(52, 42)
	_bollen(t, [[15, 11, 8, 8], [35, 11, 8, 8], [25, 20, 13, 10], [25, 31, 11, 7.4], [16, 33, 6, 4.6], [34, 33, 6, 4.6]])
	if k == 2: _bollen(t, [[39, 25, 3, 3], [43, 21, 3.4, 3.2]])
	var img := _wolkschaduw(t.klaar(false))
	for x in [12, 34]: for y in range(8, 13): for i in 4: if (i + y) % 5 > 0: img.set_pixel(x + i, y, Color("#F6DCE4"))
	var oog := Color("#8FA9C6")
	img.fill_rect(Rect2i(19, 18, 2, 3), oog)
	if k == 1: img.fill_rect(Rect2i(29, 19, 3, 1), oog)
	else: img.fill_rect(Rect2i(29, 18, 2, 3), oog)
	img.fill_rect(Rect2i(24, 22, 2, 1), Color("#EDB4C4"))
	for q in [[22, 25], [23, 26], [24, 26], [25, 26], [26, 26], [27, 25]]: img.set_pixel(q[0], q[1], oog)
	return img

# ------------------------------------------------------------------ weer

static func _schaduw(r: Vector2) -> Art.Plaat:
	var img := Image.create_empty(ceili(r.x) * 2, ceili(r.y) * 2, false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			if ((Vector2(x + 0.5, y + 0.5) - Vector2(ceilf(r.x), ceilf(r.y))) / r).length() <= 1.0: img.set_pixel(x, y, Color(0.29, 0.23, 0.36, 0.26))
	return Art.Plaat.new(img, -ceili(r.x), -ceili(r.y))

const PLASMAAT := [Vector2(23, 8.4), Vector2(16, 6.0), Vector2(28, 9.6)]

## Een plas met een stukje lucht erin; hij ligt plat op de grond.
static func _plas(k: int) -> Art.Plaat:
	var r: Vector2 = PLASMAAT[k]
	var b := ceili(r.x) * 2 + 4
	var h := ceili(r.y) * 2 + 4
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in b:
			var q := Vector2(x + 0.5 - b / 2.0, y + 0.5 - h / 2.0)
			var a := q.angle()
			var rek := 1.0 + 0.10 * sin(a * 3.0 + k * 1.7) + 0.06 * sin(a * 5.0 + k)
			var d := (q / r).length() / rek
			if d > 1.0: continue
			var c := Color(Palet.WATER[2], 0.74)
			if d > 0.86: c = Color(Palet.WATER[5], 0.62) if q.y < 0.0 else Color(Palet.WATER[0], 0.72)
			elif d + q.y / r.y * -0.5 > 0.92 + 0.06 * sin(x * 0.7): c = Color(Palet.WATER[3], 0.76)
			elif absf(q.y - r.y * 0.34) < 0.6 and absf(q.x - r.x * 0.22) < r.x * 0.26 or absf(q.y - r.y * 0.62) < 0.6 and absf(q.x + r.x * 0.12) < r.x * 0.20 or absf(q.y + r.y * 0.1) < 0.6 and absf(q.x + r.x * 0.3) < r.x * 0.14: c = Color(Palet.WATER[0], 0.92)
			img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -b / 2, -h / 2)

const BOOG := [Color("#F29C94"), Color("#F8BE88"), Color("#FBE394"), Color("#AEDDA2"), Color("#96C8EA"), Color("#BBA6E0")]

## Een halve regenboog (de rechter helft); het spel zet er een gespiegelde naast. Voetpunt = midden onder van de hele boog.
static func _regenboog() -> Art.Plaat:
	const R := 72
	var img := Image.create_empty(R + 2, R + 2, false, Image.FORMAT_RGBA8)
	for y in R + 2:
		for x in R + 2:
			var d := Vector2(x + 0.5, (R + 1.5 - y)).length()
			var i := (R - d) / 1.7
			if i < 0.0 or i >= BOOG.size(): continue
			var alfa := 0.66 if i > 0.4 and i < BOOG.size() - 0.5 else 0.34
			img.set_pixel(x, y, Color(BOOG[int(i)], alfa))
	return Art.Plaat.new(img, 0, -R - 1)

## Een buitje heel in de verte: een grijze wolk met een schuin gordijn eronder.
static func _bui(k: int) -> Art.Plaat:
	const B := 78
	const H := 58
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	for y in range(13, H):
		for x in B:
			var u := x + (y - 13) * 0.32                 # de regen valt een beetje schuin
			if u < 13.0 or u > 66.0: continue
			var rand := minf(u - 13.0, 66.0 - u) / 9.0
			var streep := fposmod(u * 0.5 + Ruis.punt(int(u / 2.0), 3, 5) * 2.0, 2.0) < 1.0
			var a := (0.40 if streep else 0.26) * clampf(rand, 0.0, 1.0) * (1.0 - float(y - 13) / H * 0.55)
			if (y + k * 3 + int(u) * 5) % 9 < 2: a *= 1.5
			img.set_pixel(x, y, Color(Color("#8FA6C6"), snappedf(a, 0.08)))
	for q in [[20, 11, 13, 7], [33, 8.5, 14, 8.5], [48, 9.5, 14, 7.5], [60, 12, 11, 5.5], [11, 13, 8, 4]]:
		for y in H:
			for x in B:
				var d := Vector2((x + 0.5 - q[0]) / q[2], (y + 0.5 - q[1]) / q[3])
				if d.length() > 1.0: continue
				img.set_pixel(x, y, Color("#C9D3E4") if d.y < -0.25 else (Color("#AEBCD4") if d.y < 0.45 else Color("#98A8C6")))
	return Art.Plaat.new(img, -B / 2, 0)

## Een sliert mist, in treden van doorzicht; de linker en rechter rand passen op elkaar.
static func _mist(k: int) -> Art.Plaat:
	const B := 180
	const H := 46
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in B:
			var a := TAU * x / B
			var n := sin(a + k * 2.0) * 0.5 + sin(a * 2.0 + 1.3 + k) * 0.32 + sin(a * 3.0 + y * 0.10 + k * 0.7) * 0.22
			var mid := H * 0.5 + sin(a + 0.8 + k) * 5.0
			var v := 1.0 - absf(y - mid) / (H * (0.30 + 0.13 * n))
			if v <= 0.0: continue
			var trap := floorf(minf(v * 1.9, 0.999) * 4.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 4.0
			if trap > 0.0: img.set_pixel(x, y, Color(Color("#F5F8F6"), trap * 0.40))
	return Art.Plaat.new(img, 0, -H / 2)
