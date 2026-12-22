# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Stempels: heel kleine tekeningen voor strooi(). Letters staan in kern/palet.gd (LETTERS); punt = doorzichtig.
## Voetpunt = middenonder. Een eigen plek kan er in texturen.gd `const STEMPELS := {...}` bij zetten.

static func tabel() -> Dictionary:
	return {
		"spriet": ["h.h", "gGg", ".G."],
		"spriet_hoog": ["h....", "g..h.", "gh.g.", ".gGg.", ".GG.."],
		"pol": ["..h..h.", "h.g.gh.", "gG.gG.h", ".GgGGg.", "..GGG.."],
		"klaver": ["g.g", ".G.", "g.g"],
		"madelief": [".w.", "wyw", ".w.", ".G."],
		"madelief_klein": ["w", "y", "G"],
		"boterbloem": ["yl", "Yy", "G."],
		"klaproos": [".rr.", "rRRr", ".Rr.", ".G..", ".G.."],
		"korenbloem": ["b.b", ".B.", "b.b", ".G."],
		"klokje": [".vv", ".Vv", "G..", "G.."],
		"tulp_roze": ["p.p", "pPp", ".P.", ".G.", "gG."],
		"tulp_geel": ["l.l", "yyy", ".Y.", ".G.", ".Gg"],
		"paardenbloem": [".W.", "WwW", ".W.", ".G.", ".G."],
		"kiezel": [".ts", "sSS"],
		"kiezels": [".ts...", "sSS.ts", "....SS"],
		"kei": ["..tts..", ".ttssS.", "tsssSSS", ".SSSSS."],
		"schelp": [".p.", "pwp", "PpP"],
		"zeester": ["..o..", "ooooo", ".oOo.", ".o.o."],
		"blad_oranje": [".oO", "oO."],
		"blad_geel": ["y.", "Yy"],
		"takje": ["a....a", ".aaAa.", "....a."],
		"eikel": ["A.", "ea", "ea"],
		"paddo": [".rr.", "rwrr", ".zz.", ".zz."],
		"paddo_bruin": [".aa.", "aeaA", ".zZ."],
		"riet_stomp": ["h.e", "g.E", "gGG"],
		"stro": ["y..y", ".Yy.", "y..Y"],
		"plas_glans": ["..ww...", "cc..cc."],
		"scheur": ["S...", ".SS.", "...S"],
		"pootje": ["Z.Z", ".Z.", "ZZZ"],
		"sneeuwpol": [".www.", "wwwwW"],
		"glinster": [".w.", "www", ".w."],
		"graspluim": [".h..", "gh.h", ".gGg", ".GG."],
		"hartjesblad": ["h.h", "hgh", ".G."],
		"naald_l": ["a..", ".a.", "..a"],
		"naald_r": ["..a", ".a.", "a.."],
		"naald_plat": ["aa.", ".aa"],
		"naald_donker": ["A..", ".AA"],
		"dennenappel": [".e.", "aEa", "aAa", ".A."],
		"twijgje": ["A...", ".AAa", "..a."],
		"steentje": ["ts", "SS"],
		"steentje_plat": [".tt.", "sssS"],
		"kroos": ["hg", "gG"],
		"kroos_groot": [".hg.", "hgGg", ".gG."],
		"kiem": ["h.h", "gGg", ".G."], "plantje": [".h.h.", "hgHgh", ".gGg."], "sla": [".hhh.", "hglgh", "gGgGg"],
		"kiem_klein": ["h.", "Gh"],
		"halm_l": ["y...", ".yy.", "...Y"],
		"halm_r": ["...y", ".yy.", "Y..."],
		"halm_plat": ["lyy..", "..yyY"],
		"halm_licht": ["..ll", "ll.."],
		"hooi_l": ["l...", ".ll.", "...l"], "hooi_r": ["...l", ".ll.", "l..."], "hooi_d": ["YY..", "..YY"], "hooi_e": ["...Y", "YYY."],
		"confetti_r": ["rr"], "confetti_b": ["bb"], "confetti_y": ["y", "y"], "confetti_p": ["PP"], "confetti_v": ["vv"], "confetti_w": ["w"],
		"slinger_r": ["p.p", ".r.", "p.."], "slinger_b": [".b.", "b.b", "..b"], "slinger_y": ["y..", ".y.", "y.."],
		"schelp_wit": [".t.", "twt", "sws"],
		"wier": ["H..H.", ".HG.H", "..HG."], "wier_kort": ["GH.", ".HG"],
		"helm": ["h..h..", ".g.h.g", ".ghg.g", "..GgG."], "helm_kort": ["h.g", "gGg", ".G."],
		"halm_kort": ["l", "y", "Y"], "halm_kort2": ["y", "Y"],
		"kras": ["...w", ".ww.", "w..."],
		# jaargetijden (kern/jaargetijde.gd zet ze vanzelf neer, maar ze zijn van iedereen)
		"blad_rood": ["rR", ".r"], "blad_goud": [".yo", "yy."], "blad_om": ["OA.", ".O."], "blad_groot": [".oo.", "oOoo", ".RO."], "blad_groot_y": [".yl.", "yYyy", ".YO."], "pluis": [".t.", "tWt", ".G."],
		"dor": ["t..z.", ".z.Z.", ".Zz..", "..Z.."], "dor_klein": ["t.z", ".Z."], "kei_sneeuw": ["..ww..", ".wwwwW.", "twwWsSS", ".SSSSS."],
		"narcis": [".l.", "lYl", ".l.", ".G.", "gG."], "krokus": ["v.v", "vVv", ".G."], "krokus_wit": ["w.w", "wyw", ".G."], "tulp_rood": ["r.r", "rRr", ".R.", ".G.", "gG."], "druifje": ["b", "B", "B", "G"],
		"blaadje_roze": ["pp"], "blaadje_wit": ["w"],
	}

# ------------------------------------------------------------------ stempels in een textuur
# Voor de andere bestanden in deze map: strooi stempels in de textuur zelf, zonder verschiet of tegelpatroon.

const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const LEEG := Color(0, 0, 0, 0)
static var _st := {}             # naam -> [breed, hoog, kleuren]

static func _stempel(naam: String) -> Array:
	if not _st.has(naam):
		var rijen: Array = tabel()[naam]
		var b := 0
		for r: String in rijen: b = maxi(b, r.length())
		var kl := PackedColorArray()
		for r: String in rijen:
			for x in b: kl.append(LEEG if x >= r.length() or r[x] == "." else Palet.LETTERS[r[x]])
		_st[naam] = [b, rijen.size(), kl]
	return _st[naam]

## De kleur van een los gestrooide stempel op pixel `px`, of LEEG (a = 0). Per vak van `cel` pixels ligt er met kans
## `kans` een, ergens in dat vak; `cel` moet groter zijn dan de stempels. Vakken in een rij liggen verschoven.
static func strooi(px: Vector2i, cel: Vector2i, kans: float, namen: Array, zaad: int) -> Color:
	var r := floori(px.y / float(cel.y))
	var sx := px.x + Ruis.heel(r, 90, zaad) % cel.x
	var k := floori(sx / float(cel.x))
	if Ruis.punt(k, r, zaad) >= kans: return LEEG
	var s := _stempel(namen[Ruis.heel(k, r, zaad + 1) % namen.size()])
	var x: int = sx - k * cel.x - Ruis.heel(k, r, zaad + 2) % maxi(1, cel.x - s[0] + 1)
	var y: int = px.y - r * cel.y - Ruis.heel(k, r, zaad + 3) % maxi(1, cel.y - s[1] + 1)
	return s[2][y * s[0] + x] if x >= 0 and y >= 0 and x < s[0] and y < s[1] else LEEG

## Stempels netjes op een rooster in voxels (plantjes op een akker): op x = `begin.x` + k * `stap.x`, z net zo.
## De stempel staat met zijn voet op dat punt.
static func op_rooster(px: Vector2i, stap: Vector2i, begin: Vector2i, kans: float, namen: Array, zaad: int) -> Color:
	var beste := LEEG
	for dy: int in [0, 2, 4]:
		var s0: int = px.y + dy
		var x0 := (s0 + px.x / 2.0) / 2.0
		var z0 := (s0 - px.x / 2.0) / 2.0
		var i := roundi((x0 - begin.x) / stap.x)
		var j := roundi((z0 - begin.y) / stap.y)
		if Ruis.punt(i, j, zaad) >= kans: continue
		var gx := begin.x + i * stap.x
		var gz := begin.y + j * stap.y
		var s := _stempel(namen[Ruis.heel(i, j, zaad + 1) % namen.size()])
		var x: int = px.x - (gx - gz) * 2 + s[0] / 2
		var y: int = px.y - (gx + gz) + s[1] - 1
		if x >= 0 and y >= 0 and x < s[0] and y < s[1] and s[2][y * s[0] + x].a > 0.0: beste = s[2][y * s[0] + x]
	return beste
