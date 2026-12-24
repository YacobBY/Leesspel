# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De markt na aflevering 5: van je sneeuwdier bleef de hoed over, met iets eronder dat groeit. Het verhaal zelf speelt op de plek `markt_papier`; de andere modellen hieronder (de dikke bus, het hoopje met
## een brief, de put met acht brieven, het antwoord) horen bij die plek.
const M := preload("res://erbij5/_modellen.gd")
const Twee := preload("res://erbij/_modellen.gd")
const Markt := preload("res://plekken/markt/modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const WIT: Array = Palet.WITHOUT

const WEG := []
const LEVEND := ["put5", "bus5", "hoopje5", "uit_buik", "kopje5"]
const REGELS := {"alle": {"kaal": ["hoopje5", "uit_buik"]}}

static func tabel() -> Dictionary:
	return M.tabel().merged({"bus5": bus5, "hoopje5": hoopje5, "dierhoed": dierhoed, "uit_buik": uit_buik, "put5": put5, "kopje5": kopje5, "antwoord": antwoord})

static func bouw(e) -> void:
	# --- van je sneeuwdier
	var q: Vector2 = e.v(252, 271)
	e.ding("dierhoed", ["muts", "hoog", "pan"].map(func(s): return ["dierhoed_" + s, "dierhoed", {"soort": s}]), q.x, q.y, {"atlas": "dal5", "vul": "dierhoed_{dier.3#}"})
	q = e.v(236, 280)
	e.ding("uit_buik", ["zaadje", "zaadje#1", "bel", "bel#1", "koek", "koek#1"].map(func(s): return ["uit_" + s, "uit_buik", {"soort": s.get_slice("#", 0), "beeld": 1 if "#" in s else 0}]), q.x, q.y, {"atlas": "dal5", "vul": "uit_{buik#}", "d": 2, "schaduw": ["plat", {"r": 4}], "vlak": [219, 252, 34, 34]})

static func gegevens() -> Dictionary:
	return {"blok_ook": ["dierhoed"], "grapjes": [
		_uit("zaadje", "Ik was een zaadje. In een buik van sneeuw.", "tinkel"), _uit("bel", "Ting! Wij leren luiden. Het gaat al.", "bel"), _uit("koek", "Er lag koek. Toen zijn we gebleven.", "tjilp")]}

static func _uit(soort: String, zin: String, geluid: String) -> Dictionary:
	var a := "uit_%s" % soort
	return {"id": a, "ding": "uit_buik", "als": ["dal", "buik", soort], "geluid": geluid, "zin": zin, "doet": [{"schud": 1}, {"beeld": a + "#1", "ms": 260}, {"beeld": a, "ms": 220}, {"beeld": a + "#1", "ms": 260}, {"beeld": a, "ms": 220}, {"beeld": a + "#1", "ms": 700}, {"beeld": a, "ms": 100}]}

const STANDEN := [{"naam": "na het slot", "met": ["dierhoed", "uit_buik"], "beeld": {"vlag": "vlag_wappert"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["gans@dons", "gast"]]}]

# ------------------------------------------------------------------ modellen

## De brievenbus met buikpijn. 0 bol, met een natte punt papier uit de gleuf; 1 hij blaast zich op, 2 BURP: de brief schiet eruit, 3 leeg en opgelucht.
static func bus5(p := {}) -> Array:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	var r: Array = Palet.ROOD
	var mond := Color("#5A3A40")
	var bol: float = [2.2, 3.6, 1.0, 0.0][k]
	Vorm.bx(v, -1, 0, -1, 3, 7, 3, Palet.STEEN[4])
	for y in 12:
		var dik := bol * sin(PI * clampf((y + 0.5) / 9.5, 0.0, 1.0))
		for x in range(-9, 10):
			for z in range(-8, 9):
				var bx := 4.4 + dik - maxi(0, y - 9)
				var bz := 3.4 + dik
				if absf(x) > bx or absf(z) > bz: continue
				if dik > 1.0 and pow(absf(x) / bx, 3.0) + pow(absf(z) / bz, 3.0) > 1.15: continue
				v.append({"x": x, "y": 6 + y, "z": z, "k": r[1] if y > 9 else (r[2] if y > 1 else r[3])})
	var zv: int = [5, 7, 4, 3][k]                                          # de voorkant van zijn buik, op ooghoogte
	var zo := 3 + (1 if k < 2 else 0)
	if k == 3: Vorm.bx(v, -2, 10, 4, 5, 1, 1, mond); Vorm.bx(v, -3, 11, 4, 1, 1, 1, mond); Vorm.bx(v, 3, 11, 4, 1, 1, 1, mond)       # een glimlach
	elif k == 2:
		Vorm.bx(v, -3, 8, zv, 7, 5, 1, mond)
		Vorm.bx(v, -1, 8, zv, 3, 2, 2, Palet.ROZE[2])
	else:
		Vorm.bx(v, -3, 11, zv, 7, 1, 1, mond)
		Vorm.bx(v, 0, 8, zv + 1, 4, 3, 1, WIT[1])                              # de natte punt
		Vorm.bx(v, 1, 7, zv + 1, 2, 1, 1, Palet.BLAUW[1])
		Vorm.bx(v, 2, 9, zv + 1, 1, 1, 1, Palet.BLAUW[2])
	for x in [-4, 2]:                                                      # ogen: zwaar, groot van schrik, dicht, blij
		match k:
			0:
				Vorm.bx(v, x, 14, zo, 3, 3, 1, WIT[0]); Vorm.bx(v, x + 1, 14, zo, 1, 1, 1, mond); Vorm.bx(v, x, 15, zo, 3, 2, 1, r[3])
			1:
				Vorm.bx(v, x, 14, zo, 3, 4, 1, WIT[0]); Vorm.bx(v, x + 1, 15, zo, 1, 2, 1, mond)
			2: Vorm.bx(v, x, 14, 4, 3, 1, 1, mond)
			3:
				Vorm.bx(v, x, 14, 4, 3, 3, 1, WIT[0]); Vorm.bx(v, x + 1, 14, 4, 1, 2, 1, mond)
	if k == 2:                                                             # daar vliegt hij, met spetters
		Vorm.bx(v, 1, 12, 15, 9, 6, 1, WIT[0])
		Vorm.bx(v, 1, 12, 15, 9, 1, 1, WIT[2])
		Vorm.bx(v, 5, 14, 16, 2, 2, 1, Palet.ROOD[2])
		for q in [[-2, 8, 12], [4, 9, 11], [8, 7, 13], [-4, 12, 11], [2, 20, 13]]: Vorm.bx(v, q[0], q[1], q[2], 1, 2, 1, Palet.WATER[2])
	return v

## Het hoopje met de brief voor S in het gat, en wat jij erbij legde. beeld 1 tot 3: het puft.
static func hoopje5(p := {}) -> Art.Plaat:
	var pl: Art.Plaat = M.ruim(Twee.hoopje({"beeld": p.get("beeld", 0)}), 2, 14, 4, 0)
	var o := Vector2i(-pl.dx, -pl.dy)
	var wip: int = [0, -2, -1, 0][p.get("beeld", 0)]
	var brief := ["......ww......", ".....wwww.....", "....wwbwww....", "...wwwwbbww...", "..wwwbwwwwww..", ".wwwwwbbwwwwl.", "wwwwwwwwbwwll.", ".wwwwwwwwwll..", "..wwwwwwwll...", "...ddddddd...."]
	var kl := {"w": WIT[0], "l": WIT[2], "b": Palet.BLAUW[2], "d": Color("#59413F")}
	var laag: Array = [[brief, -8, -19, kl]]
	match p.get("wat", "koek"):
		"koek":
			laag.append([["...eeeee...", ".eeaaaaabe.", "eaaakaaabbe", "eaakaaakbbe", "eaaaaaabbbe", ".ebkbbbkbe.", "..eebbbee..", "....eee...."], 0, -17, {"e": Palet.HOUT[5], "a": Palet.HERFST[1], "b": Palet.HERFST[2], "k": Palet.HOUT[5]}])
		"lint":
			laag.append([[".rr.....rr.", "rRRr...rRRr", "rRRRrkrRRRr", ".rRRrkrRRr.", "..rrkkkrr..", "...rRkRr...", "..rRr.rRr..", ".rRr...rRr.", ".rr.....rr."], -7, -20, {"r": Palet.ROOD[3], "R": Palet.ROOD[1], "k": Palet.ROOD[2]}])
		"tekening":
			laag.append([["..eeeeeeeee.", ".ewwwwwwwwe.", ".ewgwgwwwwe.", ".ewgggwowwe.", "ewwgggwoowe.", "ewwwgwwoowe.", "ewwgwgwowwe.", "ewwwwwwwwe..", ".eeeeeeeee.."], 0, -20, {"w": WIT[0], "e": M.LIJN, "g": Palet.STEEN[4], "o": Palet.HERFST[3]}])
	for l: Array in laag:
		var t := Teken.vel(l[0], l[3], 0, 0)
		if l[0] == brief: Markt._omlijn(t.img)
		pl.img.blend_rect(t.img, Rect2i(Vector2i.ZERO, t.img.get_size()), o + Vector2i(l[1], l[2] + wip))
	return pl

## De hoed van je sneeuwdier, op een stok in een potje aarde: hij zakte met de sneeuw mee naar beneden.
static func dierhoed(p := {}) -> Array:
	var v: Array = []
	const K := 15
	Vorm.cil(v, 0, 0, 0, 3.4, 2, Palet.AARDE[2], 2.6)
	for q in [[2, 2], [-3, 1], [1, -3]]: Vorm.bx(v, q[0], 1, q[1], 1, 2, 1, Palet.GRAS[2])
	Vorm.bx(v, 0, 1, 0, 1, K + 1, 1, Palet.HOUT[3])
	Vorm.tak(v, Vector3(0, 8, 0), Vector3(3, 12, -2), 0.0, Palet.HOUT[4])
	match p.get("soort", "muts"):
		"muts":
			Vorm.cil(v, 0, K - 2, 0, 5.6, 3, Palet.GEEL[3])
			for y in 7: Vorm.cil(v, 0, K + 1 + y, 0, 5.0 - y * y * 0.075, 1, [Palet.LILA[4], Palet.LILA[3]][y / 2 % 2])
			for q in v: if q["y"] in range(K - 2, K + 1) and Vector2(q["x"], q["z"]).length() > 2 and posmod(q["x"] - q["z"], 3) == 0: q["k"] = Palet.GEEL[4]
			Vorm.ell(v, 0, K + 9.4, 0, 2.4, 2.2, 2.4, Palet.GEEL[1])
		"hoog":
			Vorm.cil(v, 0, K - 1, 0, 7.0, 1, Palet.GROT[3])
			var n := v.size()
			Vorm.cil(v, 0, K, 0, 4.4, 11, Palet.GROT[4], 5.0)
			for i in range(n, v.size()):
				if v[i]["y"] in [K + 1, K + 2, K + 3]: v[i]["k"] = Palet.ROOD[2]
				elif v[i]["y"] == K + 10: v[i]["k"] = Palet.GROT[3]
		"pan":
			for y in 6: Vorm.cil(v, 0, K - 1 + y, 0, 6.0, 1, Palet.BLAUW[3] if y else Palet.BLAUW[4])
			Vorm.cil(v, 0, K + 5, 0, 5.2, 1, Palet.BLAUW[2])
			Vorm.bx(v, 6, K + 2, -1, 7, 1, 2, Palet.HOUT[3])
			Vorm.bx(v, 12, K + 2, -1, 1, 1, 2, Palet.HOUT[1])
	return v

## Wat er uit zijn buik kwam. zaadje: een jonge zonnebloem; bel: een belletje aan een tak, met twee mussen; koek: een nest met drie mussen. beeld 1: ze bewegen.
static func uit_buik(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"g": Palet.LOOF[4], "h": Palet.LOOF[2], "G": Palet.LOOF[5], "y": Palet.GEEL[2], "Y": Palet.GEEL[3], "z": Palet.GEEL[1], "b": Palet.HOUT[5], "B": Palet.HOUT[4], "k": M.OOG, "w": WIT[0], "t": Palet.HOUT[4], "T": Palet.HOUT[5],
		"m": Palet.HOUT[3], "M": Palet.HOUT[4], "l": WIT[1], "o": Palet.GEEL[4], "a": Palet.AARDE[2], "A": Palet.AARDE[3], "s": Palet.ZAND[3], "S": Palet.ZAND[5], "r": Palet.ROZE[2]}
	var r: Array = []
	match p.get("soort", "zaadje"):
		"zaadje":
			r = ["....zy.yz.....", "..zyyYyyyyz...", "..yYbbbbbYy...", ".zybkbbbkbyz..", ".yYbbbbbbbYy..", ".zybrbkkrbyz..", "..yYbbbbbYy...", "..zyyYyyyyz...", "....zyhyz.....", "......gG......", ".hh...gG...hh.", "hggh..gG..hggh", ".hggh.gG.hggG.", "...hggggggG...", "......gG......", "......gG......", "....aagGaa....", "..aaAaaaaAaa.."]
			if k == 1: r = ["....zy.yz.....", "..zyyYyyyyz...", "..yYbbbbbYy...", ".zybbbbbbbyz..", ".yYkkbbbkkYy..", ".zybrbbbrbyz..", "..yYbbkbbYy...", "..zyyYyyyyz...", "....zyhyz.....", "......gG......", "......gG......", "..hh..gG..hh..", ".hggh.gG.hggh.", ".hgghggggggGh.", "......gG......", "......gG......", "....aagGaa....", "..aaAaaaaAaa.."]
		"bel":
			r = ["..........MMM.......", ".MMM.....MmkMo......", "omkM.....MmmM.......", ".MmmMMTTTTmlmMTTT...", ".MlmMMttttttttttTT..", "TTTTTTT..yy....tT...", "ttt......yy....tT...", "........yyyY...tT...", ".......zyyyyY..tT...", ".......zyyyyY..tT...", "......zyyyyyyY.tT...", "......YYYYYYYY.tT...", ".........oo....tT...", "...............tT...", "...............tT...", ".............aatTaa.", "............aAaaaAaa"]
			if k == 1: r = ["....................", ".MMM.......MMM......", ".MkmoM...oMkmM......", ".MmmMMTTTTMmmMTTT...", ".MlmMMttttttttttTT..", "TTTTTTT..yy....tT...", "ttt.......yy...tT...", "..........yyyY.tT...", ".........yyyyyYtT...", "........zyyyyyYtT...", ".......zyyyyyYYtT...", ".......YYYYYY..tT...", "........oo.....tT...", "...............tT...", "...............tT...", ".............aatTaa.", "............aAaaaAaa"]
		"koek":
			r = ["....................", ".......MMMM.........", "......MmmmmM........", "..MMM.MkmmkM.MMM....", ".MmmmMMmoomMMmmmM...", ".MkmkMMmllmMMkmkM...", ".MmomMMllllMMmomM...", "sSlllSsSsSsSslllSs..", ".sSsSsSsssSsSsSsSs..", "..SsSsSsSsSsSsSsS...", "...sSsSsSsSsSsSs....", "g...gSsSsSsSsSg..g..", ".gg.gg..hg..gg.gg...", "..hg.gh.gh.hg.gh...."]
			if k == 1: r = ["..MMM........MMM....", ".MmmmM.MMMM.MmmmM...", ".MkmkMMmmmmMMkmkM...", ".MmomMMkmmkMMmomM...", ".MmoomMmoomMMmoomM..", ".MlllMMmoomMMlllM...", ".MlllMMllllMMlllM...", "sSlllSsSsSsSslllSs..", ".sSsSsSsssSsSsSsSs..", "..SsSsSsSsSsSsSsS...", "...sSsSsSsSsSsSs....", "g...gSsSsSsSsSg..g..", ".gg.gg..hg..gg.gg...", "..hg.gh.gh.hg.gh...."]
	var pl := Teken.vel(r, kl, 0, 0)
	pl = M.ruim(pl, 1, 1, 1, 1)
	Markt._omlijn(pl.img)
	return Art.Plaat.new(pl.img, -pl.img.get_width() / 2, -pl.img.get_height() + 3)

## De put met de inktvis, die acht brieven tegelijk leest.
static func put5(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 4)
	var pl: Art.Plaat = M.ruim(Art.bak(Markt.marktput({"beeld": k, "tulpen": true})), 6, 0, 6, 0)
	if k < 4: return pl
	var o := Vector2(-pl.dx, -pl.dy)
	var hoog := k == 4
	for i in 8:
		var a := deg_to_rad(200.0 + i * 20.0)                                     # in een waaier om zijn kop
		var q := o + Vector2(cos(a) * 34.0, -22.0 + sin(a) * 20.0 + (4 if (i % 2 == 0) == hoog else 0))
		if i in [0, 7]: q.y += 7
		_blad(pl.img, roundi(q.x), roundi(q.y), i)
	return pl

static func _blad(img: Image, x: int, y: int, i: int) -> void:
	for b in 11:
		for h in 9:
			var rand := b in [0, 10] or h in [0, 8]
			var k: Color = M.LIJN if rand else ([WIT[0], Palet.PLEISTER[0], Palet.BLAUW[0], WIT[0]][i % 4])
			if not rand and h in [2, 4, 6] and b > 1 and b < (9 if h < 6 else 6): k = M.INKT
			M._zet(img, x - 5 + b, y - 4 + h + (b / 5 if i > 3 else (10 - b) / 5), k)
	for q in [[-1, 4], [0, 5], [1, 4]]: M._zet(img, x + q[0], y + q[1], Palet.LILA[3])       # een puntje van een arm

## Het tweede kopje, leeggedronken.
static func kopje5(_p := {}) -> Art.Plaat:
	return Teken.vel(["...eeeeeee....", "..eaaaaaaae...", ".eabdddddbae..", ".embbdddbbmeee", ".emmbbbbbmmmeme", ".eMmmmmmmmmMe.e", "..eMmmmmmmMe.ee", "..eMMmmmmMMeee.", "llleMMMMMMelll.", "elllleeeeellle.", ".eelllllllllee.", "...eeeeeeeee..."].map(func(q): return q.rpad(15, ".")), {"e": Palet.MINT[5], "a": Palet.MINT[0], "b": Palet.MINT[3], "d": Palet.MINT[4], "m": Palet.MINT[1], "M": Palet.MINT[2], "l": WIT[0]}, -6, -9)

## Een briefje met een punaise op het bord van Dons.
static func antwoord(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(16, 18, false, Image.FORMAT_RGBA8)
	for a in 13:
		for h in 12:
			var rand := a in [0, 12] or h in [0, 11]
			var k: Color = M.LIJN if rand else (Palet.PLEISTER[0] if h < 10 else Palet.PLEISTER[1])
			if not rand and h in [4, 6, 8] and a > 1 and a < (11 if h < 8 else 7): k = M.INKT
			M._zet(img, 1 + a, 6 + h - a / 2, k)
	for q in [[6, 4], [7, 4], [6, 5], [7, 5]]: M._zet(img, q[0], q[1], Palet.ROOD[2])
	return Art.Plaat.new(img, 1, -48)
