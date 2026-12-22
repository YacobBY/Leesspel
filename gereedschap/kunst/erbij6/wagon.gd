# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Jouw wagon in aflevering 6. In het begin: drie stenen onder je eerste bord, het hoopje ligt nu tegen de trede, en op je plank staat naast het oude krasje een nieuw. De ochtend
## erna: een heuveltje met een kleine ronde deur naast de wagon. Daar woont je buur. En op je plank de la met stenen en een brief met zijn naam.
const M := preload("res://erbij6/_modellen.gd")
const Wagon := preload("res://plekken/wagon/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const WIT: Array = Palet.WITHOUT
const POTLOOD := Color("#544E72")

const WEG := ["hoopje"]
const LEVEND := ["damp6", "deurbord", "lade6", "naam6", "plankkras2"]
const REGELS := {"alle": {"kaal": ["bordje", "lade6", "naam6", "deurbord"]}}
const HEUVEL := [240, 288]

static func tabel() -> Dictionary:
	return M.tabel().merged({"plankkras2": plankkras, "lade6": lade, "naam6": naam, "molheuvel": molheuvel, "deurbord": deurbord, "damp6": damp})

static func bouw(e) -> void:
	var q: Vector2 = e.p.voxel(144, 330)
	e.ding("stenen3", [["stenen3", "stenen", {"lijst": [[0, 9, "zacht"], [0, 0, "rond"], [0, -9, "hoekig"]]}]], q.x, q.y, {"d": -6, "schaduw": false, "wanneer": ["niet", ["of", ["heeft", "groetstenen"], "gegroet"]]})
	q = e.p.voxel(206, 267)
	e.ding("hoopje", [["hoopje_deur", "hoopje"], ["hoopje_deur#1", "hoopje", {"beeld": 1}], ["hoopje_deur#2", "hoopje", {"beeld": 2}], ["hoopje_deur#3", "hoopje", {"beeld": 3}], ["hoopje_deur#4", "hoopje", {"beeld": 4}]], q.x, q.y, {"wanneer": ["niet", "slot_klaar"]})
	q = e.p.voxel(190, 300)
	e.ding("kiezels", [["kiezels", "kiezels", {}]], q.x, q.y, {"d": -14, "schaduw": false, "wanneer": ["niet", "woorden_thuis"]})
	e.bij("plank", [["plank_kras2", "plankkras2", {}]], {"atlas": "dal6"})
	var pl: Art.Plaat = M.leeg_bord(e.p.platen["bord_a#0"], M.BORD.bord_a)
	e.p._eigen_modellen["bord_a_kras"] = func(_p := {}) -> Art.Plaat: return pl
	e.bij("bord_a", [["bord_a_kras", "bord_a_kras"]])
	for b: Array in [["bord_b", "dal3"], ["bord_c", "dal4"], ["bord_d", "dal5"]]: M.vreemd_bord(e, b[0], b[1], b[0] + "#0")
	# --- de ochtend erna, en dan voor altijd
	q = e.p.voxel(HEUVEL[0], HEUVEL[1])
	e.ding("deur_mol", [["deur_mol", "molheuvel", {}]], q.x, q.y, {"atlas": "dal6", "als": "wind_slaapt", "d": -10, "schaduw": ["zuil", {"r": 9.0, "h": 8}], "vlak": [214, 240, 54, 48], "avond": {"nacht": true}})
	e.ding("damp_mol", _reeks("damp_mol", "damp6", 4), q.x, q.y, {"atlas": "dal6", "als": "wind_slaapt", "d": -9, "lus": 4, "ms": 380, "schaduw": false})
	e.ding("deurbord", [["deurbord_leeg", "deurbord"], ["deurbord_thuis", "deurbord", {"woord": "thuis,"}], ["deurbord_vriend", "deurbord", {"woord": "vriend,"}], ["deurbord_welkom", "deurbord", {"woord": "welkom,"}]], q.x, q.y, {"atlas": "dal6", "als": "wind_slaapt", "d": -8, "schaduw": false, "vlak": [219, 232, 48, 33]})
	e.staat_in_de_weg("deur_mol", [109, 57, 134, 74])
	e.ding("lade_plank", [["lade_plank", "lade6", {}]], 34, 58.5, {"atlas": "dal6", "y": 27, "d": 7, "schaduw": false, "als": "slot_klaar"})
	e.ding("naam_plank", [["naam_plank", "naam6", {}]], 33, 64.5, {"atlas": "dal6", "y": 27, "d": 8, "schaduw": false, "als": "slot_klaar"})

static func _reeks(naam_: String, model: String, n: int) -> Array: return range(n).map(func(k): return ["%s#%d" % [naam_, k], model, {"beeld": k}])

static func gegevens() -> Dictionary:
	return {
		"staan": {"deur_mol": [119.5, 78.5, 0], "gast2": [109, 84, 3]}, "wissel": [], "eigen_zit": ["deur_mol"], "niet_samen": ["deur_mol", "deurbord", "damp_mol", "lade_plank", "naam_plank"], "blok_ook": [],
		"toestanden": M.krasstand(["bord_a", "bord_b", "bord_c", "bord_d"]).merged({
			"plank": [{"beeld": "plank_kras2"}],
			"deurbord": [{"als": ["niet", "slot_klaar"], "beeld": "deurbord_leeg"}, {"als": ["dal", "deur", "vriend"], "beeld": "deurbord_vriend"}, {"als": ["dal", "deur", "welkom"], "beeld": "deurbord_welkom"}, {"beeld": "deurbord_thuis"}]}),
		"grapjes": [
			{"id": "hoopje", "ding": "hoopje", "geluid": "poef", "doet": [{"beeld": "hoopje_deur#1", "ms": 160}, {"beeld": "hoopje_deur#2", "ms": 160}, {"beeld": "hoopje_deur#3", "ms": 260}, {"beeld": "hoopje_deur", "ms": 100}]}]}

const OUD := ["bord_b", "bord_c", "bord_d", "blikje_plank", "lelieblad", "zonpotje"]
const STANDEN := [
	{"naam": "het begin", "beeld": {"plank": "plank_kras2", "bord_a": "bord_a_kras", "bord_b": "bord_b_kras", "bord_c": "bord_c_kras", "bord_d": "bord_d_kras", "naambord": "naambord#0"}, "met": OUD, "weg": ["steen"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast"], ["wasbeer", "gast2"]]},
	{"naam": "de ochtend erna", "beeld": {"plank": "plank_kras2", "bord_a": "bord_a#0", "deurbord": "deurbord_leeg", "naambord": "naambord#0"}, "met": OUD + ["deur_mol", "deurbord", "damp_mol"], "weg": ["steen", "stenen3", "kiezels", "hoopje"],
		"dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["hond@postbode", "gast", "blijA"], ["gans@dons", "gast2"], ["mol", "deur_mol", "blijA"]]},
	{"naam": "voor altijd: thuis", "beeld": {"plank": "plank_kras2", "bord_a": "bord_a#0", "deurbord": "deurbord_thuis", "naambord": "naambord#0"}, "met": OUD + ["deur_mol", "deurbord", "damp_mol", "lade_plank", "naam_plank"], "weg": ["steen", "stenen3", "kiezels", "hoopje"], "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "avond: welkom", "licht": "avond", "beeld": {"plank": "plank_kras2", "bord_a": "bord_a#0", "deurbord": "deurbord_welkom", "naambord": "naambord#0"}, "met": OUD + ["deur_mol", "deurbord", "damp_mol", "lade_plank", "naam_plank"], "weg": ["steen", "stenen3", "kiezels", "hoopje"], "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "winter: vriend", "jaar": "winter", "beeld": {"plank": "plank_kras2", "bord_a": "bord_a#0", "deurbord": "deurbord_vriend", "naambord": "naambord#0"}, "met": OUD + ["deur_mol", "deurbord", "damp_mol", "lade_plank", "naam_plank"], "weg": ["steen", "stenen3", "kiezels", "hoopje"], "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]}]

# ------------------------------------------------------------------ modellen

const KRASJE := ["a.a.a", ".aaa.", ".aaa.", ".....", "aa.aa", "aaaaa", ".aaa.", "..a.."]
## De plank met het krasje van de winter en ernaast een nieuw: het stuk *bericht* is weg.
static func plankkras(_p := {}) -> Art.Plaat:
	return M.samen([[Teken.vel(KRASJE, {"a": Palet.HOUT[6]}, 0, 0), -6, -12], [Teken.vel(KRASJE, {"a": Palet.HOUT[5]}, 0, 0), -19, 4], [Art.bak(Wagon.plank()), 0, 0]])

## De la van Oma Dons, klein genoeg voor je plank: een koperen knopje, vol stenen.
static func lade(_p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	Vorm.bx(v, -2, 0, -4, 5, 1, 8, h[4])
	Vorm.bx(v, -2, 1, -4, 1, 2, 8, h[2])
	Vorm.bx(v, -2, 1, -4, 5, 2, 1, h[2])
	Vorm.bx(v, -2, 1, 3, 5, 2, 1, h[2])
	Vorm.bx(v, 3, 0, -4, 1, 4, 8, h[1])
	Vorm.bx(v, 4, 1, -1, 1, 1, 2, Palet.GEEL[3])
	for q in [[0, -2, 0], [1, 1, 1], [-1, 1, 2]]: Vorm.ell(v, q[0], 3.0, q[1], 1.6, 1.6, 1.6, M.KEI[1] if q[2] != 2 else M.ZACHT[1])
	return v

## De brief met de naam die hij zelf schreef: van zo klein zie je alleen de eerste letter, groot en scheef, en een rode zegel.
static func naam(_p := {}) -> Art.Plaat:
	var t := Penseel.new(16, 18)
	t.vh([[2, 5], [13, 1], [14, 13], [3, 17]], WIT, {"toon": 0})
	t.zet(4, 4, [".zzz", "z...", "z...", ".zz.", "...z", "...z", "zzz."], {"z": POTLOOD})      # een grote S, en verder niets: dan herken je hem
	t.zet(8, 4, ["z"], {"z": POTLOOD})
	t.ov(11, 11.5, 2.0, 2.0, Palet.ROOD, {"toon": 2, "lijn": false})
	return Art.Plaat.new(t.klaar(), -8, -16)

## Het heuveltje van je buur: gras, een rond houten deurtje van een knie hoog met een koperen knop, een raampje en een schoorsteentje.
static func molheuvel(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("nacht", false)
	var v: Array = []
	for x in range(-14, 15):
		for z in range(-14, 15):
			var d := Vector2(x / 13.2, z / 13.2).length() + (Ruis.vlek(x, z, 6.0, 5) - 0.5) * 0.10
			if d > 1.0: continue
			var h := 13.5 * pow(maxf(0.0, 1.0 - d * d), 0.62)
			var y1 := roundi(h)
			for y in range(maxi(0, y1 - 4), y1 + 1):
				var c: Color = Palet.GRAS[2 + Ruis.heel(x >> 1, z >> 1, 3) % 2] if y == y1 else Palet.GRAS[4]
				if y == y1 and Ruis.heel(x, z, 8) % 23 == 0: c = [WIT[0], Palet.GEEL[2], Palet.ROZE[2]][Ruis.heel(x, z, 9) % 3]
				v.append({"x": x, "y": y, "z": z, "k": c})
	for y in range(9, 21): for q in [[-5, -3], [-4, -3], [-5, -2], [-4, -2]]: v.append({"x": q[0], "y": y, "z": q[1], "k": Palet.BAKSTEEN[1 + (y + q[0]) % 2] if y < 20 else Palet.STEEN[2]})
	var t := Penseel.new(40, 36)
	t.ov(18, 20, 14.5, 14.5, Palet.ROTS, {"toon": 2})
	for i in 11:
		var h := PI + PI * i / 10.0
		t.ov(18 + cos(h) * 13.0, 20 + sin(h) * 13.0, 2.6, 2.3, Palet.ROTS, {"toon": 1 + i % 2, "lijn": false})
	t.ov(18, 20, 11, 11, [Color("#9DC1E4"), Palet.BLAUW[2], Palet.BLAUW[3], Palet.BLAUW[4], Palet.BLAUW[5]], {"toon": 2})
	t.verf(Rect2i(6, 8, 25, 25), func(x: int, y: int, c: Color): return c.darkened(0.12) if x % 5 == 3 and Vector2(x - 18, y - 20).length() < 10.0 else c)
	t.bk(2, 31, 34, 36, Palet.GRAS, {"toon": 4, "lijn": false, "glad": true})
	t.bk(5, 29.6, 31, 32.6, Palet.ROTS, {"toon": 2, "rond": 1})
	t.ov(26, 21, 2.0, 2.0, Palet.GEEL, {"toon": 3})
	t.zet(3, 29, ["g..g.", "gGgGg"])
	t.zet(29, 29, [".g..g", "gGgGg"])
	var licht := []
	if nacht: licht = [[Teken.vel([".lll.", "lllll", "lllll", ".lll."], {"l": Palet.LICHT}, -2, -2), 20, -20]]
	else: licht = [[Teken.vel([".ccc.", "ccccc", "bcccc", ".bbb."], {"c": Palet.WATER[1], "b": Palet.WATER[3]}, -2, -2), 20, -20]]
	return M.samen([[Art.bak(v), 0, 0], [Art.Plaat.new(t.klaar(), -18, -33), 2, 11]] + licht)

const LETTERS := {"t": ["#.", "##", "#.", "#.", ".#"], "h": ["#..", "#..", "##.", "#.#", "#.#"], "u": ["...", "...", "#.#", "#.#", "##."], "i": ["#", ".", "#", "#", "#"], "s": ["...", "...", ".##", ".#.", "##."], "v": ["...", "...", "#.#", "#.#", ".#."],
	"r": ["..", "..", "##", "#.", "#."], "e": ["...", ".#.", "#.#", "##.", ".##"], "n": ["...", "...", "##.", "#.#", "#.#"], "d": ["..#", "..#", ".##", "#.#", ".##"], "w": [".....", ".....", "#.#.#", "#.#.#", ".#.#."], "l": ["#", "#", "#", "#", "#"], "k": ["#..", "#.#", "##.", "##.", "#.#"], "o": ["...", "...", ".#.", "#.#", ".#."], "m": [".....", ".....", "####.", "#.#.#", "#.#.#"], ",": [".", ".", ".", "#", "#"]}

## Het bordje op zijn deur, hangt aan een touwtje: leeg, of een woord in potlood met een komma erachter.
static func deurbord(p := {}) -> Art.Plaat:
	var woord: String = p.get("woord", "")
	var t := Penseel.new(50, 36)
	for x0 in [12, 35]: t.bk(x0, 12, x0 + 2.4, 34, Palet.HOUT, {"toon": 4})
	t.ov(24.5, 14.5, 22.5, 7.6, [Palet.HOUT[0], Palet.HOUT[0], Palet.HOUT[1], Palet.HOUT[3]], {"toon": 1})
	t.ov(24.5, 14.5, 20.5, 6.0, [WIT[1]], {"toon": 0, "lijn": false, "glad": true})
	var breed := -1
	for c in woord: breed += LETTERS[c][2].length() + 1
	var x := 25 - ceili(breed / 2.0)                              # `welkom,` is het langst: 27 breed
	for c in woord:
		var l: Array = LETTERS[c]
		for y in 5:
			for i in l[y].length(): if l[y][i] == "#": t.stip([[x + i, 12 + y]], POTLOOD)
		x += l[2].length() + 1
	return Art.Plaat.new(t.klaar(), -22, -46)

## Een sliertje damp uit het schoorsteentje: er staat thee.
static func damp(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(16, 26, false, Image.FORMAT_RGBA8)
	for y in 26:
		if posmod(y + k * 3, 12) > 6 + y / 8: continue
		var x := 7 + roundi((2.6 - y * 0.06) * sin((y + k * 3) * PI / 6.0))
		for i in (2 if y > 8 else 3): img.set_pixel(x + i, y, Color(WIT[0], 0.85))
	return Art.Plaat.new(img, -10, -72)
