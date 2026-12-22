# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het oude kasteel in aflevering 5: Krul wast af op zijn troon. Een teil vol sop op de zitting, honderd schone borden eromheen, en soms een kikker met een dot schuim op zijn kop.
const M := preload("res://erbij5/_modellen.gd")
const Drie := preload("res://erbij3/ruine.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT
const WEG := []
const LEVEND := ["teil", "rek5"]
static func tabel() -> Dictionary: return M.tabel().merged({"teil": teil, "rek5": rek})

static func bouw(e) -> void:
	e.ding("rek", [["rek5", "rek5", {}], ["rek5#1", "rek5", {"beeld": 1}]], 38, 48, {"y": 6, "d": 6.5, "schaduw": false})
	e.ding("teil", [["teil#0", "teil", {"beeld": 0}], ["teil#1", "teil", {"beeld": 1}], ["teil#2", "teil", {"beeld": 2}]], 39, 47, {"y": 14, "d": 20, "lus": 3, "ms": 520, "schaduw": false, "vlak": [102, 146, 36, 38]})
	e.los_op(39, 47, 14, [["teil_bel#0", "teil", {"beeld": 3}], ["teil_bel#1", "teil", {"beeld": 4}], ["teil_bel#2", "teil", {"beeld": 5}]])
	e.van("kikkers", "hik", ["hik/kop_sop#0"], 41.4, 49.4, {"y": 19, "d": 22, "vlak": [101, 138, 36, 34], "als": ["en", ["lot", "water_hik", "ruine"], ["niet", "hik_mee"]]})
	var q: Vector2 = e.v(131, 256)
	e.ding("brievenhoop", M.hoop(), q.x, q.y, {"schaduw": false, "als": ["niet", "dag_klaar"]})
	e.los_op(q.x, q.y, 0, [["brievenpap", "brievenpap"]])

static func gegevens() -> Dictionary:
	return {"niet_samen": ["hik"], "toestanden": M.hooptoestand(), "grapjes": [M.hoopgrap(),
		# uit het sop groeit een bel, en in de bel zit een bord
		{"id": "teil", "ding": "teil", "geluid": "plonsje", "zin": "Blub. Nog een bord. En nog een.", "doet": [{"beeld": "teil_bel#0", "ms": 420}, {"beeld": "teil_bel#1", "ms": 500}, {"beeld": "teil_bel#2", "ms": 1300}, {"geluid": "plop"}, {"deeltjes": "druppel"}, {"beeld": "teil#0", "ms": 100}]}]}

const STANDEN := [
	{"naam": "Krul wast af", "met": ["brievenhoop"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"], ["leeuw", "gast"]]},
	{"naam": "Hik in de teil", "met": ["brievenhoop", "hik"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["leeuw", "gast"]]},
	{"naam": "avond, regen", "avond": true, "nat": true, "met": ["brievenhoop"], "beeld": {"brievenhoop": "brievenpap"}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["leeuw", "gast"]]}]

## De schone borden van aflevering 3, maar de zitting is vrij.
static func rek(p := {}) -> Array:
	return Drie.rek(p).filter(func(q): return not (absi(q["z"]) <= 6 and q["y"] >= 10 and q["y"] < 22 and q["x"] > -5))

## Een zinken teil met sop, en een bord op de rand. 0 tot 2 het sop beweegt; 3 tot 5 er groeit een bel uit met een bord erin.
static func teil(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for x in range(-7, 8):
		for z in range(-7, 8):
			var d := Vector2(x, z).length()
			for y in 6:
				var r := 4.8 + y * 0.22
				if d > r + 0.1 or d < r - 1.1 and y > 0 and y != 4: continue
				var rand := d >= r - 1.1
				v.append({"x": x, "y": y, "z": z, "k": (Palet.STEEN[1] if y == 5 else Palet.STEEN[3 if y == 2 else 2]) if rand else Palet.WATER[1]})
	for q in [[6, -2], [-2, 6]]: Vorm.bx(v, q[0], 4, q[1], 1, 1, 3 if q[0] == 6 else 1, Palet.STEEN[4])
	for i in 11:                                                            # het sop, een paar toppen boven de rand
		var a := i * 2.4
		var r := 0.8 + Ruis.punt(i, 1, 4) * 3.0
		Vorm.ell(v, cos(a) * r, 5.0 + Ruis.punt(i, 2, 4) * 1.4 + 0.5 * sin(k * 2.1 + i), sin(a) * r, 1.7, 1.5, 1.7, Color.WHITE if i % 3 else Palet.BLAUW[0], {"e": 2.0})
	for a in range(-3, 4):                                                  # een bord dat tegen de rand staat te druipen
		for b in range(0, 7):
			var d := Vector2(a, b - 3).length()
			if d < 3.4: v.append({"x": 6 - b / 3, "y": 2 + b, "z": 2 + a, "k": Palet.BLAUW[2] if d > 2.4 else WIT[0]})
	var pl: Art.Plaat = M.ruim(Art.bak(v), 0, 26, 0, 0)
	if k > 2:
		var r: float = [4.0, 7.5, 10.5][k - 3]
		var o := Vector2(-pl.dx - 1, -pl.dy - 12 - r)
		for y in range(-12, 13):
			for x in range(-12, 13):
				var d := Vector2(x, y).length()
				if d > r: continue
				var px := int(o.x) + x
				var py := int(o.y) + y
				var bd := Vector2(x, y * 1.0).length()
				if d > r - 1.1: M._zet(pl.img, px, py, Palet.BLAUW[1] if x + y > 0 else Color.WHITE)
				elif k == 5 and bd < 5.6: M._zet(pl.img, px, py, Palet.ROZE[2] if bd > 4.4 else (WIT[1] if bd > 2.6 else WIT[0]))
				elif Vector2(x + r * 0.45, y + r * 0.45).length() < r * 0.2: M._zet(pl.img, px, py, Color.WHITE)
				elif py >= 0 and px >= 0 and px < pl.img.get_width() and pl.img.get_pixel(px, py).a < 0.5: pl.img.set_pixel(px, py, Color(0.85, 0.93, 1.0, 0.45))
	return pl
