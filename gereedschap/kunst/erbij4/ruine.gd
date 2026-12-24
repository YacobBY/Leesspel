# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het oude kasteel na aflevering 4: het bed in de toren als de draak op pad is. De nacht en het stuk zelf spelen op de plek `ruine_toneel`; de modellen hieronder (borden, troonleuning, draak) horen bij die plek.
const M := preload("res://erbij/_modellen.gd")
const N := preload("res://erbij4/_modellen.gd")
const Drie := preload("res://erbij3/ruine.gd")
const R := preload("res://plekken/ruine/modellen.gd")
const Wacht := preload("res://erbij4/sterrenwacht.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const LEVEND := N.LEVEND + ["draak4", "rek4", "droog"]
const REGELS := {"winter": {"kaal": ["draak4", "rek4"]}}

static func g(px: float, py: float) -> Array: return [roundf((py - 110) + (px - 135) / 2.0) / 2.0, roundf((py - 110) - (px - 135) / 2.0) / 2.0]
static func sta(px: float, py: float, kant: int) -> Array: return g(px, py) + [kant]

static func tabel() -> Dictionary: return N.tabel().merged({"troonarm": troonarm, "rek4": rek, "draak4": draak, "droog": droog})

static func bouw(e) -> void:
	e.bij("draak", [["draak_leeg", "draak4", {"leeg": true}]], {"atlas": "dal4", "avond": {"nacht": true}, "lichtje": [14, -10, 40]})      # zo staat zijn toren er later in het jaar ook bij

static func gegevens() -> Dictionary: return {}

const STANDEN := [{"naam": "later in het jaar", "licht": "avond", "beeld": {"draak": "draak_leeg", "rook": ""}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["leeuw", "gast"]]}]

## De voorste leuning van de troon, precies zoals hij in R.troon staat.
static func troonarm(_p := {}) -> Array:
	return R.troon({"beeld": 0}).filter(func(q): return q["z"] >= 6 and q["z"] <= 8 and q["x"] >= -5 and q["y"] >= 2 and q["y"] <= 12)

## De schone borden van aflevering 3, zonder die op de zitting: daar zit Krul. kant 0 = de verste leuning en het torentje, 1 = de leuning vooraan en de treden.
static func rek(p := {}) -> Array:
	var voor: bool = p.get("kant", 1) == 1
	return Drie.rek({"beeld": p.get("beeld", 0)}).filter(func(q):
		if absi(q["z"]) <= 5 and q["y"] >= 9: return false
		var achter: bool = (q["z"] < 0 and q["y"] >= 10)
		return achter != voor)

## Het bed in de toren. leeg: alleen de deken, met een kuiltje, een kussen en de nachtkaars. Anders kijkt de draak over de rand, deken om (0 kijkt, 1 knippert).
static func draak(p := {}) -> Array:
	var v: Array = []
	if p.get("leeg", false):
		R._bed(v, 3.6)
		v = v.filter(func(q): return not (Vector2((q["x"] + 2.5) / 4.6, q["z"] / 5.6).length() < 1.0 and q["y"] > 2 - int(Vector2((q["x"] + 2.5) / 3.0, q["z"] / 3.6).length() < 1.0)))
		for z in range(-3, 4): Vorm.bx(v, 7 + (1 if absi(z) < 2 else 0), 4, z, 2, 1, 1, Palet.WITHOUT[2])
	else:
		R._bed(v, 3.4)
		var n := v.size()
		Vorm.ell(v, 1.5, 6.0, 0, 6.6, 8.6, 7.6, Palet.LILA[2], {"e": 2.6, "ymin": 1})                   # de deken om zijn schouders
		for i in range(n, v.size()):
			var q: Dictionary = v[i]
			var t := posmod(floori((q["z"] + 2) / 4.0) + floori((q["y"] + 1) / 4.0) * 2, 5)
			q["k"] = [Palet.LILA[1], Palet.ROZE[2], Palet.GEEL[2], Palet.BLAUW[1], Palet.LILA[2]][t]
			if q["x"] > 5 and absi(q["z"]) <= 1: q["k"] = R.BUIK
		R._drakenkop(v, 4.6, 17.0, "open" if p.get("beeld", 0) == 0 else "blij", 0.0)
		for z in [-6, 4]:                                                                          # twee pootjes over de rand
			Vorm.bx(v, 7, 5, z, 5, 2, 3, R.HUID[0])
			Vorm.bx(v, 11, 3, z, 2, 3, 3, R.HUID[1])
			for i in 3: Vorm.bx(v, 12, 3, z + i, 1, 1, 1, Palet.GEEL[0] if i != 1 else R.HUID[1])
	Vorm.cil(v, 10, 1, -11, 1.4, 1, Palet.BLAUW[2])
	Vorm.bx(v, 10, 2, -11, 1, 3, 1, Palet.WITHOUT[0])
	Vorm.bx(v, 10, 5, -11, 1, 2, 1, Palet.VUUR if not p.get("nacht", false) else Palet.LICHT)
	return v

## Waar de borden staan, vanaf het voetpunt van het rek; op volgorde van links naar rechts.
const BORDEN := [[-26, -14], [-18, 10], [-4, -4], [6, 4], [16, -18], [22, 8]]

## De draak blaast de borden droog. 0 tot 2: de druppels waaien eraf, naar rechts. 3 tot 8: de borden glimmen een voor een. 9 tot 11: zo blijft het, een lichtje hier en daar.
static func droog(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var lijst: Array = []
	var stip := func(x: int, y: int, wat: Array, kl: Dictionary) -> void: lijst.append([Teken.vel(wat, kl), x, y])
	var DR := {"d": Color("#3F78B8"), "a": Color("#E8F7FF"), "b": Color("#8FC8F0"), "c": Color("#5FA0DC")}
	if k < 3:
		for i in 18:
			var b: Array = BORDEN[i % 6]
			var af := k * (8.0 + (i * 5) % 8)
			stip.call(b[0] + (i * 7) % 13 - 6 + int(af * 1.5), b[1] - 14 - (i * 3) % 9 - int(af * 0.6) + k * k, (["..d..", ".dad.", "dabbd", "dbbcd", ".dcd.", "..d.."] if k < 2 else [".d.", "dad", "dbd", ".d."]), DR)
	var W := {"o": Color("#FFFFFF"), "g": Color("#FFE58C"), "h": Color("#F5B93E")}      # met een rand van goud: wit op een wit bord zie je niet
	var ster := ["......h......", "......h......", ".....hgh.....", ".....hgh.....", "....hgogh....", "..hhgooogghh.", "hhggooooogghh", "..hhgooogghh.", "....hgogh....", ".....hgh.....", ".....hgh.....", "......h......", "......h......"]
	var klein := ["...h...", "..hgh..", ".hgogh.", "hgooogh", ".hgogh.", "..hgh..", "...h..."]
	if k in range(3, 9):
		stip.call(BORDEN[k - 3][0], BORDEN[k - 3][1] - 14, ster, W)
		if k > 3: stip.call(BORDEN[k - 4][0], BORDEN[k - 4][1] - 14, klein, W)
	if k > 8: stip.call(BORDEN[[0, 4, 3][k - 9]][0], BORDEN[[0, 4, 3][k - 9]][1] - 14, klein, W)
	return M.samen(lijst)
