# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Jouw wagon: de laatste wagon van de trein, voorgoed op een zijspoor. De lange zijwand en de voorste helft van het dak zijn eraf, als bij een
## poppenhuis. In de maten van de wagon: x van -30 (links) tot 29 (de deur), z van -9 (achterwand) tot 9 (open kant), de vloer op y = 8.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const M := preload("res://erbij/_modellen.gd")
const Fig := preload("res://kern/figuren2.gd")
const Station := preload("res://plekken/station/modellen.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const H: Array = Palet.HOUT
const IJZER := Color("#5D5670")
const ROEST := [Color("#E3A07A"), Color("#CB8162"), Color("#AB6553"), Color("#875049")]
const YV := 8                    ## de vloer
const TOP := 37                  ## de bovenkant van de wand

const LEVEND := ["pluim", "vlinder", "rad", "klusser", "plaksnor", "bladkring", "gloedlamp", "spiegel", "bed", "klompje", "gordijn", "plank", "steen_buiten", "blikje", "hoorntje", "binnenlamp", "raam", "boekje"]

static func tabel() -> Dictionary:
	return M.tabel().merged(Fig.tabel()).merged({"wagonhuis": wagonhuis, "wagondak": wagondak, "deur": deur, "naambord": naambord, "bed": bed, "spiegel": spiegel, "plank": plank, "steen_buiten": steen, "blikje": blikje,
		"klompje": klompje, "hoorntje": hoorntje, "raam": raam, "gordijn": gordijn, "binnenlamp": binnenlamp, "pijp": pijp, "pluim": pluim, "wiel": wiel_, "stootblok": stootblok, "mat": mat, "brievenbusje": brievenbusje,
		"bordje": bordje, "bladkring": bladkring, "perronver": perronver, "rad": Station.reuzenrad, "vlinder": vlinder, "trede": trede, "haken": haken,
		"draadje": func(_p := {}) -> Art.Plaat: return M.draad(20, 2, -32, -2, 5.0)})

# ------------------------------------------------------------------ de wagon

static func wagonhuis(_p := {}) -> Array:
	var v: Array = []
	var mi: Array = Palet.MINT
	# onderstel
	Vorm.bx(v, -29, 3, -6, 58, 3, 12, IJZER)
	for x in [-13, 13, 22]: _wiel(v, x, 9)
	Vorm.bx(v, -31, 5, -9, 61, 1, 19, mi[4])
	# de vloer: planken, met een randje goud langs de open kant
	for x in range(-30, 30):
		for z in range(-9, 10):
			var plankje := posmod(z + 9, 4)
			Vorm.bx(v, x, 6, z, 1, 2, 1, H[3] if plankje == 0 or posmod(x + (z + 9) / 4 * 7, 19) == 0 else [H[1], H[2], H[1]][Ruis.heel((z + 9) / 4, floori((x + (z + 9) / 4 * 7) / 19.0), 3) % 3])
	Vorm.verf(v, -31, 29, 6, 6, 9, 9, mi[3])
	Vorm.verf(v, -31, 29, 7, 7, 9, 9, Palet.GEEL[2])
	# achterwand en linkerwand van binnen: warme latjes, met een plint en een sierlijst
	for y in range(YV, TOP):
		for x in range(-30, 30): v.append({"x": x, "y": y, "z": -9, "k": _wand(x, y)})
		for z in range(-9, 10): v.append({"x": -30, "y": y, "z": z, "k": _wand(z + 60, y) if z < 9 else WIT[0]})
		for z in range(-9, 10): v.append({"x": 29, "y": y, "z": z, "k": _buiten(z, y)})
	# de twee hoekstijlen aan de open kant, en een smalle rand waar de wand zat
	for x in [-30, 28]: Vorm.bx(v, x, YV, 9, 2, TOP - YV, 1, WIT[0])
	for x in [-30, 28]: Vorm.bx(v, x, YV, 9, 2, 5, 1, mi[3])
	# een kleedje op de vloer
	for x in range(-7, 9): for z in range(-2, 7):
		var r := Vector2((x - 0.5) / 8.0, (z - 2.0) / 4.4).length()
		if r < 1.0: v.append({"x": x, "y": YV, "z": z, "k": Palet.ROZE[2] if r > 0.8 else (WIT[0] if r > 0.62 else Palet.ROZE[1])})
	return v

static func wagondak(_p := {}) -> Array:
	var v: Array = []
	var mi: Array = Palet.MINT
	# het dak: alleen de achterste helft; aan de voorkant zie je hoe dik het is
	for x in range(-33, 33):
		for z in range(-12, 2):
			var y := TOP + 4 - roundi(pow(absf(z) / 12.0, 2.0) * 5.0)
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, mi[2] if x in [-33, 32] or z == -12 else (mi[1] if posmod(x, 8) else mi[2]))
		if x > -31 and x < 30: for y in range(TOP, TOP + 3): Vorm.bx(v, x, y, 1, 1, 1, 1, WIT[1] if y < TOP + 2 else mi[3])
	for z in range(2, 12):                                 # aan de twee kopse kanten loopt het dak door: daar zie je de boog
		var y := TOP + 4 - roundi(pow(z / 12.0, 2.0) * 5.0)
		for x in [-33, -32, -31, -30, 29, 30, 31, 32]:
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, mi[2] if x in [-33, 32] or z == 11 else mi[1])
			if x in [-30, 29]: Vorm.bx(v, x, TOP, z, 1, maxi(0, y - TOP - 1), 1, WIT[1])
	for z in range(-9, 2): for x in [29]: Vorm.bx(v, x, TOP, z, 1, 3, 1, WIT[1])
	if Jaar.nu == "herfst":                                 # blad op het dak, in de kleur die het kind kiest
		for i in 34:
			var x := Ruis.heel(i, 4, 7) % 60 - 30
			var z := -(Ruis.heel(i, 5, 7) % 11)
			var y := TOP + 4 - roundi(pow(absf(z) / 12.0, 2.0) * 5.0) + 1
			var k: Color = [Jaar.GOUD, Jaar.ORANJE, Jaar.ROOD][i % 3][2 + i % 2]
			for q in ([[0, 0], [1, 0], [0, -1]] if i % 2 else [[0, 0], [0, 1]]): Vorm.bx(v, x + q[0], y, z + q[1], 1, 1, 1, k)
	return v

static func _wand(a: int, y: int) -> Color:
	if y < YV + 2: return H[4]
	if y in [YV + 2, TOP - 3]: return H[0]
	return H[2] if posmod(a, 5) == 0 else (H[0].lerp(H[1], 0.35) if Ruis.heel(floori(a / 5.0), 2, 4) % 3 else H[1])

static func _buiten(z: int, y: int) -> Color:
	if y < YV + 5: return Palet.MINT[3]
	if y == YV + 5: return Palet.GEEL[2]
	if absi(z) == 9: return WIT[1]
	return WIT[0] if posmod(z, 4) else WIT[1]

static func _wiel(v: Array, x: int, z: int) -> void:
	for a in range(-5, 6):
		for y in range(-5, 6):
			var d := Vector2(a, y).length()
			if d > 4.7: continue
			var k: Color = Palet.GEEL[3] if d > 3.6 else (Palet.GEEL[1] if d < 1.3 or a == 0 or y == 0 or absi(a) == absi(y) else IJZER)
			Vorm.bx(v, x + a, 4 + y, z, 1, 1, 2, k)

## Het balkonnetje bij de deur en de trede ervoor.
static func trede(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 30, 5, -7, 7, 2, 15, H[3])
	for z in range(-7, 8, 4): Vorm.verf(v, 30, 36, 6, 6, z, z, H[4])
	Vorm.bx(v, 30, 5, 8, 7, 1, 1, Palet.GEEL[2])
	for z in [-7, 7]:
		for x in [36]: Vorm.bx(v, x, 7, z, 1, 9, 1, Palet.MINT[3])
	Vorm.bx(v, 36, 15, -7, 1, 1, 15, Palet.MINT[2])
	Vorm.bx(v, 31, 0, 9, 6, 3, 4, H[2])
	Vorm.verf(v, 31, 36, 2, 2, 9, 12, H[1])
	return v

# ------------------------------------------------------------------ de deur en het bord

## De deur aan de kopse kant, met een rond raampje. kleur: "goud" "rood" "roze" (de herfst van het kind); open: een kier, met een pootje dat zwaait.
static func deur(p := {}) -> Array:
	var v: Array = []
	var rij: Array = {"goud": [Color("#FFE9A0"), Color("#FBD069"), Color("#E9AF4A"), Color("#C48A44")], "rood": [Color("#F6AB90"), Color("#E67566"), Color("#CB5958"), Color("#A04650")],
		"roze": [Color("#FFDDE6"), Color("#F7B7CB"), Color("#E593B1"), Color("#BF6F95")]}[p.get("kleur", "goud")]
	for y in range(0, 23):
		for z in range(-6, 7):
			var boog := 16.6 + sqrt(maxf(0.0, 36.0 - z * z))
			if y > boog: continue
			var rand := absi(z) == 6 or y > boog - 1.4
			var k: Color = WIT[0] if rand else (rij[1] if absi(z) % 3 != 2 else rij[2])
			var d := Vector2(z, y - 14.0).length()
			if not rand:
				if d < 2.6: k = Palet.LICHT if p.get("nacht", false) else (Palet.BLAUW[0] if z - y < -15 else Palet.BLAUW[1])
				elif d < 3.7: k = Palet.GEEL[2]
				elif y in [3, 9]: k = rij[3]
				elif y == 4: k = rij[0]
			v.append({"x": 0, "y": y, "z": z, "k": k})
	Vorm.bx(v, 1, 10, 3, 1, 1, 2, Palet.GEEL[1])
	Vorm.bx(v, 1, 9, 4, 1, 1, 1, Palet.GEEL[3])
	return v

## Het bord boven de deur. leeg: alleen het hout; anders streepjes die glinsteren. beeld 1, 2: de glinster loopt.
static func naambord(p := {}) -> Array:
	var v: Array = []
	for z in range(-8, 9):
		for y in range(0, 5):
			var rand := absi(z) == 8 or y in [0, 4]
			v.append({"x": 0, "y": y, "z": z, "k": Palet.MINT[4] if rand else Palet.PLEISTER[0]})
	if not p.get("leeg", false):
		var g: int = p.get("beeld", 0)
		for q in [[6, 5], [3, 0], [-2, -6]]:
			for z in range(q[1], q[0] + 1): for y in [2]: Vorm.verf(v, 0, 0, y, y, z, z, Palet.GEEL[0] if posmod(z + g * 3, 7) == 0 else Palet.HOUT[4])
	Vorm.bx(v, 1, 5, 0, 1, 1, 1, Palet.GEEL[3])                       # het lampje boven de deur
	Vorm.ell(v, 2, 3.8, 0, 1.3, 1.3, 1.3, Palet.LICHT if p.get("aan", false) else Palet.GEEL[1])
	return v

# ------------------------------------------------------------------ binnen (het voetpunt staat op de vloer van de wagon)

## De trui met zes mouwen die als deken op je bed ligt: dezelfde strepen als in plekken/heg (het is hetzelfde bed).
const TRUI := [Palet.ROOD[2], Palet.WITHOUT[0], Palet.MINT[2], Palet.MINT[2], Palet.GEEL[2], Palet.BLAUW[2]]

static func _mouw(v: Array, x: float, y: float, z: float, lang: float) -> void:
	for i in 11:
		var t := i / 10.0
		Vorm.ell(v, x, y - lang * t * t, z + 2.0 * sin(t * PI * 0.5), 1.6, 1.5, 1.5, TRUI[(i / 2) % 6] if i < 9 else Palet.ROOD[2], {"e": 2.4})

## Je bed, hoofd naar links: een creme matras en de trui als deken, precies zoals het in de heg stond. Op het kussen ligt het plakboek.
## 0 stil, 1 ingeveerd, 2 omhoog, 3 er springt een veer uit met een sok erop.
static func bed(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var z0 := -4
	var op: int = [0, -1, 2, 0][k]
	for x in [-10, 8]: for z in [z0, z0 + 7]: Vorm.bx(v, x, 0, z, 2, 2, 2, H[4])
	Vorm.bx(v, -10, 1, z0, 20, 1, 9, H[4])
	for x in range(-11, 11):
		for z in range(z0 - 1, z0 + 10):
			if x in [-11, 10] and z in [z0 - 1, z0 + 9]: continue
			Vorm.bx(v, x, 2 + maxi(0, op), z, 1, 4 + mini(0, op), 1, WIT[0] if posmod(x, 6) else Palet.BLAUW[1])
	var y := 6 + op
	Vorm.verf(v, -11, 10, y - 3, y - 3, z0 + 9, z0 + 9, WIT[2])
	for x in range(-3, 11): for z in range(z0 - 1, z0 + 11):             # de trui
		var hoog := y + int(Ruis.punt(x >> 2, z >> 2, 5) > 0.55)
		var kl: Color = TRUI[posmod(x + 3, 6)]
		if z < z0 + 10: Vorm.bx(v, x, hoog, z, 1, 1, 1, kl)
		else: Vorm.bx(v, x, hoog - 3, z, 1, 3, 1, kl)
	Vorm.bx(v, -4, y + 1, z0 + 1, 2, 2, 7, Palet.ROOD[2])                # de col, omgeslagen
	for x in [0, 6]: _mouw(v, x, y, z0 + 9.5, 6.0 + mini(op, 0))
	Vorm.ell(v, -7.5, y + 1.2, 0.5, 3.2, 2.0, 4.6, WIT[0], {"e": 2.7})
	Vorm.bx(v, -9, y + 3, 0, 4, 1, 4, Palet.ROOD[3])                     # het plakboek
	Vorm.bx(v, -8, y + 3, 1, 2, 1, 2, Palet.GEEL[1])
	Vorm.bx(v, -9, y + 2, 4, 4, 1, 1, WIT[0])
	if k == 3:
		for i in 14: Vorm.bx(v, 3 + roundi(cos(i * 1.4) * 1.4), y + 1 + i, roundi(sin(i * 1.4) * 1.4) + 1, 1, 1, 1, Palet.STEEN[2 if i % 2 else 4])
		for q in [[3, 15, 1, 2, 5, 2], [4, 15, 1, 4, 2, 2]]: Vorm.bx(v, q[0], y + q[1], q[2], q[3], q[4], q[5], Palet.ROOD[2])
		Vorm.verf(v, 3, 4, y + 18, y + 18, 1, 2, WIT[0])
	return v

## Staande spiegel tegen de achterwand, met een houten boog. glans: een streep licht loopt over het glas.
static func spiegel(p := {}) -> Array:
	var v: Array = []
	var g: int = p.get("beeld", 0)
	for x in range(-5, 6):
		for y in range(0, 20):
			var boog := 13.0 + sqrt(maxf(0.0, 25.0 - x * x)) * 1.2
			if y > boog: continue
			var rand := absi(x) >= 4 or y < 2 or y > boog - 1.6
			var s := posmod(x + y + g * 4, 12)
			v.append({"x": x, "y": y, "z": 0, "k": Palet.GEEL[3 if y < 2 else 2] if rand else (WIT[0] if s < 2 else (Palet.WATER[1] if s < 6 else Palet.WATER[2]))})
	return v

## Vijf haakjes op een rij en een lager haakje voor Komma, met een petje en een sjaal eraan.
static func haken(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -5, 13, 0, 11, 2, 1, H[4])
	for x in [-4, -2, 0, 2, 4]: Vorm.bx(v, x, 12, 1, 1, 1, 1, Palet.GEEL[2])
	Vorm.bx(v, -6, 5, 0, 3, 2, 1, H[4])                                  # laag: dat van Komma
	Vorm.bx(v, -5, 4, 1, 1, 1, 1, Palet.GEEL[2])
	Vorm.bx(v, -5, 1, 1, 1, 3, 1, Palet.GEEL[1])
	for y in range(4, 12): Vorm.bx(v, -2, y, 1, 1, 1, 1, Palet.ROOD[2] if y / 2 % 2 else WIT[0])
	Vorm.ell(v, 1, 10, 2, 2.0, 1.6, 1.4, Palet.BLAUW[3])
	Vorm.bx(v, 4, 7, 1, 2, 5, 1, Palet.MINT[3])
	return v

## De plank aan de linkerwand, langs z.
static func plank(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, -6, 4, 1, 12, H[3])
	Vorm.bx(v, 3, 0, -6, 1, 1, 12, H[2])
	for z in [-4, 4]: Vorm.bx(v, 0, -3, z, 2, 3, 1, H[4])
	return v

## De steen van deze aflevering: een platte steen met een woord.
static func steen(_p := {}) -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 2, 0, 2.6, 2.4, 1.6, Palet.STEEN[1], {"e": 2.6, "ymin": 0})
	Vorm.verf(v, -1, 1, 2, 2, 1, 2, Palet.STEEN[5])
	return v

## Een blikje aan een touwtje: het aandenken aan de lijn.
static func blikje(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 1.6, 4, Palet.STEEN[1])
	Vorm.cil(v, 0, 1, 0, 1.7, 2, Palet.ROOD[2])
	for q in [[2, 0], [3, -1], [3, -2], [4, -3]]: Vorm.bx(v, q[0], q[1], 1, 1, 1, 1, Palet.ZAND[3])
	return v

## Een klompje als bed van Komma: 0 stil, 1 wipt, 2 er staat een nog kleiner klompje naast, 3 daarin kijkt een lieveheersbeest.
static func klompje(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var y: int = 1 if k == 1 else 0
	Vorm.ell(v, 0, 2.4 + y, 0, 4.6, 2.8, 2.8, Palet.GEEL[2], {"e": 2.5, "ymin": y})
	Vorm.ell(v, 4.6, 2.6 + y, 0, 1.8, 2.4, 1.8, Palet.GEEL[2], {"e": 2.3, "ymin": y + 1})
	Vorm.verf(v, -9, 9, y, y, -9, 9, Palet.GEEL[4])
	Vorm.verf(v, -3, 1, y + 4, y + 5, -1, 1, Color("#7A5B45"))
	Vorm.bx(v, -3, y + 4, -1, 3, 1, 3, Palet.BLAUW[1])                 # zijn dekentje
	Vorm.bx(v, -3, y + 5, -1, 1, 1, 3, WIT[0])
	Vorm.verf(v, 2, 3, y + 3, y + 3, 2, 3, Palet.ROOD[2])
	if k >= 2:
		Vorm.ell(v, 1, 1.0, 6, 2.0, 1.4, 1.2, Palet.ROZE[2], {"e": 2.4, "ymin": 0})
		if k == 3:
			Vorm.ell(v, 0, 3, 6, 1.1, 1.0, 1.1, Palet.ROOD[2])
			Vorm.bx(v, 1, 3, 6, 1, 1, 1, OOG)
	return v

## Het hoorntje van de lijn aan de linkerwand; gloeit als er iemand praat (1, 2).
static func hoorntje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"a": M.KOPER[0], "b": M.KOPER[1], "c": M.KOPER[2], "d": M.KOPER[3], "e": M.KOPER[4], "x": Color("#6E4A4C") if k == 0 else Palet.GEEL[1], "h": H[4], "H": H[3]}
	return Teken.vel(["hh..........", "hH...ee.....", "hHdeeabee...", "hHccbbxxae..", "hHddcbxxbe..", "hH..dcbbbe..", "hH...ddee...", "hh.........."], kl, 0, -4)

## Het raam boven het bed; stand: dag avond nacht sneeuw. beeld 1 knippert er een ster of valt er een vlok.
static func raam(p := {}) -> Array:
	var v: Array = []
	var s: String = p.get("stand", "dag")
	var lucht: Array = {"dag": [Palet.LUCHT.dag[0], Palet.LUCHT.dag[2], Palet.LUCHT.dag[4]], "avond": [Palet.LUCHT.avond[1], Palet.LUCHT.avond[3], Palet.LUCHT.avond[5]], "nacht": [Palet.LUCHT.nacht[0], Palet.LUCHT.nacht[1], Palet.LUCHT.nacht[3]],
		"sneeuw": [Color("#BCD6EC"), Color("#D3E4F2"), Color("#EEF3F8")]}[s]
	for x in range(-7, 8):
		for y in range(0, 14):
			var rand := absi(x) == 7 or y in [0, 13]
			var k: Color = WIT[0] if rand or x == 0 or y == 7 else lucht[2 - clampi((y - 1) / 4, 0, 2)]
			if not rand and x != 0 and y != 7:
				if s == "dag" and y < 5 and y < 3 + absi(x) % 3: k = Palet.HERFST[1 + absi(x) % 2] if Jaar.nu == "herfst" else (Palet.LOOF[2 + absi(x) % 2] if Jaar.nu != "winter" else Palet.SNEEUW[1])
				elif s == "nacht" and Ruis.heel(x, y, 4) % 9 == 0: k = Palet.LICHT
				elif s == "avond" and Vector2(x - 4, y - 10).length() < 1.6: k = Palet.LICHT
				elif s == "sneeuw" and (Ruis.heel(x, y, 6) % 5 == 0 or y < 4): k = Color.WHITE
			v.append({"x": x, "y": y, "z": 0, "k": k})
	Vorm.bx(v, -8, -1, 0, 17, 1, 2, WIT[1])
	return v

## De gordijntjes voor het raam. 0 opzij, 1 een kier dicht, 2 dicht met twee bolletjes ogen, 3 open met een mot, 4 de mot zwaait, 5 hetzelfde met een hapje eruit.
static func gordijn(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	Vorm.bx(v, -9, 14, 1, 19, 1, 1, Palet.GEEL[3])
	var half: int = [3, 5, 8, 3, 3, 3][k]
	for kant in [-1, 1]:
		for i in half:
			var x: int = -8 + i if kant < 0 else 9 - i
			for y in range(1, 14):
				if k == 5 and kant > 0 and Vector2(i - 2, y - 5).length() < 1.8: continue
				if k in [0, 3, 4, 5] and i == half - 1 and y < 5: continue
				Vorm.bx(v, x, y, 1, 1, 1, 1, Palet.ROZE[1 if (i + y / 6) % 2 else 2] if y > 1 else Palet.ROZE[3])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if k >= 3:
		var kl := {"m": Palet.ZAND[2], "M": Palet.ZAND[4], "l": Palet.AARDE[2], "k": OOG, "w": WIT[0], "r": Palet.ROOD[2]}
		kl["d"] = Palet.AARDE[4]
		lijst.append([Teken.vel(["....l....l....", ".....l..l.....", "dddd.mmmm.dddd", "dMMMdmmmmdMMMd", "dMrMmkmmkmMrMd", "dMMMmkmmkmMMMd", ".dMMmmddmmMMd.", "..ddMmmmmMdd..", "....dMMMMd....", ".....dddd....."] if k != 4 else ["....l....l....", ".....l..l.....", ".....mmmm.....", "..ddmmmmmmdd..", ".dMMmkmmkmMMd.", ".dMrmkmmkmrMd.", "..dMmmddmmMd..", "...dMmmmmMd...", "....dMMMMd....", ".....dddd....."], kl, -7, -9), 1, -9])
	return M.samen(lijst)

## De lamp die in het midden hangt.
static func binnenlamp(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 4, 0, 1, 5, 1, H[5])
	Vorm.cil(v, 0, 2, 0, 2.4, 1, Palet.ROZE[3])
	Vorm.cil(v, 0, 3, 0, 1.4, 1, Palet.ROZE[2])
	Vorm.ell(v, 0, 1, 0, 1.4, 1.4, 1.4, Palet.LICHT)
	return v

# ------------------------------------------------------------------ buiten aan de wagon

## Het kachelpijpje. 0 stil, 1 gekrompen, 2 bol.
static func pijp(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var h: int = [10, 7, 11][k]
	for y in h: Vorm.cil(v, 0, y, 0, 1.6 + (0.9 * sin(PI * y / h) if k == 2 else 0.0), 1, IJZER if y != 3 else Palet.GEEL[3])
	Vorm.cil(v, 0, h, 0, 2.6, 1, Palet.STEEN[4])
	Vorm.cil(v, 0, h + 1, 0, 1.4, 1, Palet.STEEN[3])
	return v

## Wat er uit de pijp komt: 0 tot 3 een sliertje dat oplost (lus), 4 een dikke wolk, 5 een wolk als een komma, 6 die verwaait.
static func pluim(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"w": Color("#FFFFFF"), "s": Color("#E4DFEC"), "S": Color("#C4BCD6")}
	if k == 4: return Teken.vel(["....SSSS.....", "..SSwwwwSSS..", ".SwwwwwwwwwS.", "SwwwwwwwwwwwS", "SwwwwwwwwwwsS", "SswwwwwwwwssS", ".SSswwwwssSS.", "...SSSSSS...."], kl, -5, -12)
	if k == 5: return Teken.vel(["...SSSSS...", "..SwwwwwS..", ".SwwwwwwwS.", ".SwwwwwwwwS", ".SwwwwwwwwS", "..SswwwwwwS", "...SSswwwwS", "......SwwsS", ".....SwwsS.", "...SSwwsS..", "..SsssSS...", "...SSS....."], kl, -5, -18)
	if k == 6: return Teken.vel(["..s...w..s.", ".w..s....w.", "....w..s...", ".s....w...s", "...w....s..", ".....s.....", "..s....w..."], kl, -5, -20)
	var img := Image.create_empty(16, 26, false, Image.FORMAT_RGBA8)
	for i in 3:
		var t := fposmod(k / 4.0 / 3.0 + i / 3.0, 1.0)
		var r := 1.2 + 2.0 * sin(t * PI)
		var m := Vector2(8 + sin(t * 6.0) * 2.5 - t * 2.0, 24 - t * 20.0)
		for y in 26: for x in 16: if Vector2(x, y).distance_to(m) < r: img.set_pixel(x, y, kl.w if x - m.x > -r * 0.3 else kl.s)
	return Art.Plaat.new(img, -8, -25)

## Het voorste wiel met een nest tussen de spaken. 0 leeg te zien: het nest met twee vogeltjes, 1 ze kijken op, 2 snavels open, 3 drie eitjes, 4 de eitjes wiebelen, 5 een barst met een oogje.
static func wiel_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	_wiel(v, 0, 0)
	var kl := {"n": H[4], "N": H[5], "b": Palet.BLAUW[2], "B": Palet.BLAUW[3], "w": WIT[0], "k": OOG, "y": Palet.GEEL[3], "e": Color("#D6EEF0"), "E": Color("#A9CFD8"), "r": Palet.ROOD[2]}
	var t: Array = [
		["...........", "..bb...bb..", ".bkbb.bbkb.", "nbbbynybbbn", "NnnnnnnnnnN", ".NnNnnnNnN.", "..NNNNNNN.."],
		["..bb...bb..", ".bkbb.bbkb.", ".bbbynybbb.", "nbbbbnbbbbn", "NnnnnnnnnnN", ".NnNnnnNnN.", "..NNNNNNN.."],
		[".bb.....bb.", "bkbyy.yybkb", "bbbr...rbbb", "nbbyynyybbn", "NnnnnnnnnnN", ".NnNnnnNnN.", "..NNNNNNN.."],
		["...........", "..ee.e.ee..", ".eeeEeEeee.", "neeEEeEeeEn", "NnnnnnnnnnN", ".NnNnnnNnN.", "..NNNNNNN.."],
		["..ee...ee..", ".eeee.eeee.", ".eeEEeeEee.", "nEEEEeEEEEn", "NnnnnnnnnnN", ".NnNnnnNnN.", "..NNNNNNN.."],
		["....ee.....", "..eekwe.ee.", ".eEekkeeee.", "neeEEeEeeEn", "NnnnnnnnnnN", ".NnNnnnNnN.", "..NNNNNNN.."]][k]
	return M.samen([[Art.bak(v), 0, 0], [Teken.vel(t, kl, -5, -4), 0, -2]])

## Het roestige stootblok aan het eind van het spoor. 0 dicht, 1 oogjes, 2 gaapt, 3 slaapt weer; slak: er leunt een slak met een koffertje tegenaan (4 kijkt, 5 kijkt op zijn klok).
static func stootblok(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for z in [-8, 5]:
		Vorm.tak(v, Vector3(8, 0, z + 1), Vector3(1, 9, z + 1), 0.9, ROEST[2])
		Vorm.bx(v, 0, 0, z, 3, 13, 3, ROEST[1])
		Vorm.bx(v, -1, 9, z, 1, 4, 3, IJZER)
	Vorm.bx(v, 1, 6, -10, 3, 7, 20, H[3])
	for z in range(-10, 10): if posmod(z + 1, 7) == 0: Vorm.verf(v, 1, 3, 6, 12, z, z, H[4])
	Vorm.verf(v, 1, 3, 12, 12, -10, 10, H[1])
	for i in range(0, v.size()): if v[i]["k"] == ROEST[1] and Ruis.heel(v[i]["z"], v[i]["y"], 3) % 4 == 0: v[i]["k"] = ROEST[0]
	for z in [-9, 7]: Vorm.bx(v, 4, 8, z, 1, 3, 2, Palet.ROOD[2])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	var kl := {"k": OOG, "w": WIT[0], "d": H[5], "r": Palet.ROZE[3], "l": H[4]}
	var gez: Array = [["l...l", "kkkkk"], ["ww.ww", "kw.kw"], [], ["l...l", "kkkkk"]]
	if k in [1]: lijst.append([Teken.vel(["ww....ww", "wk....wk", "wk....wk", "........", "..kkkk.."], kl, -4, 0), 9, -16])
	elif k == 2: lijst.append([Teken.vel(["kk....kk", "..kkkk..", ".kddddk.", ".kdrrdk.", "..kkkk.."], kl, -4, 0), 9, -16])
	else: lijst.append([Teken.vel(["k.k..k.k", ".k....k.", "........", "...kk..."], kl, -4, 0), 9, -15])
	if k >= 4:
		var s := {"h": Palet.HERFST[2], "H": Palet.HERFST[4], "g": Palet.HERFST[0], "l": Palet.ROTS[1], "L": Palet.ROTS[2], "k": OOG, "b": Palet.BLAUW[3], "B": Palet.BLAUW[4], "y": Palet.GEEL[1], "z": H[5]}
		lijst.append([Teken.vel(["...........k..k", "...HHHH....l..l", "..HhhhhH...l.l.", ".HhgHHghH.lllll", ".HhHggHhH.lklkl", ".HhHHghhH.lllll", "..HhhhhHllllLl.", ".lLHHHHlllllL..", "llllllllllLL..."] if k == 4 else ["..........k..k.", "...HHHH...l..l.", "..HhhhhH...ll..", ".HhgHHghH.lllll", ".HhHggHhH.lllll", ".HhHHghhH.lkklk", "..HhhhhHllllLl.", ".lLHHHHlllllL..", "llllllllllLL..."], s, -7, -8), 15, 10])
		lijst.append([Teken.vel(["..zz..", "bbbbbb", "byBByb", "BBBBBB"], s, 0, -3), 28, 11])
	return M.samen(lijst)

## De deurmat op de stoep. 0 ligt, 1 en 2 schudt zich uit, 3 een hoek omhoog, 4 er kijkt een kever onderuit, 5 de kever veegt.
static func mat(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	for x in range(-8, 9):
		for z in range(-5, 6):
			var y := 0
			if k == 1: y = roundi(1.4 + sin(x * 0.8) * 1.4)
			elif k == 2: y = roundi(1.4 - sin(x * 0.8) * 1.4)
			elif k >= 3 and x + z > 5: y = roundi((x + z - 5) * 0.75)
			var rand := absi(x) == 8 or absi(z) == 5
			v.append({"x": x, "y": y, "z": z, "k": Palet.MINT[3] if rand else (Palet.ZAND[3] if (x + z) % 3 else Palet.ZAND[2])})
	if k == 0:
		for q in [[-3, 0], [0, 0], [3, 0]]: Vorm.verf(v, q[0] - 1, q[0], 0, 0, -1, 1, H[4])                 # een woord van streepjes
	if k >= 4:
		Vorm.ell(v, 8, 1.6, 6, 2.2, 1.8, 2.0, Palet.LILA[4], {"e": 2.2, "ymin": 0})
		Vorm.verf(v, 8, 8, 3, 3, 3, 9, Palet.LILA[5])
		Vorm.bx(v, 10, 1, 6, 1, 1, 1, OOG)
		Vorm.bx(v, 8, 1, 8, 1, 1, 1, OOG)
		var dx: int = 2 if k == 5 else 0
		Vorm.tak(v, Vector3(12, 6, 3 + dx), Vector3(14, 0, 3 + dx), 0.0, H[3])
		Vorm.bx(v, 13, 0, 2 + dx, 3, 1, 3, Palet.GEEL[2])
	return v

## Een brievenbusje op een paaltje. 0 dicht, 1 en 2 het klepje gaat op en neer, 3 er steekt een blad uit.
static func brievenbusje(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.bx(v, 0, 0, 0, 2, 13, 2, H[4])
	Vorm.bx(v, -3, 13, -4, 7, 7, 9, Palet.ROOD[2])
	for y in 3: Vorm.bx(v, -3 + y, 20 + y, -4, 7 - y * 2, 1, 9, Palet.ROOD[1])
	Vorm.bx(v, 4, 13, -4, 1, 7, 9, Palet.ROOD[2])
	Vorm.verf(v, 4, 4, 13, 13, -4, 5, Palet.ROOD[3])
	Vorm.bx(v, 5, 18, -3, 1, 1, 7, WIT[0])
	var open_: int = [0, 1, 2, 2][k]
	if open_: Vorm.verf(v, 4, 4, 15, 17, -3, 3, Palet.ROOD[4])
	Vorm.bx(v, 5 + (1 if open_ == 1 else 0), 16 + open_, -3, 1 + open_, 2 if open_ == 0 else 1, 7, WIT[0])
	Vorm.bx(v, 0, 16, 5, 1, 5, 1, Palet.GEEL[3])
	Vorm.bx(v, 0, 20, 6, 1, 2, 3, Palet.GEEL[2])
	if k == 3:
		Vorm.bx(v, 5, 15, -2, 4, 1, 4, Palet.HERFST[2])
		Vorm.bx(v, 9, 15, -1, 1, 1, 2, Palet.HERFST[3])
	return v

## Een laag paaltje voor een bord. bord: het eerste bord hangt eraan, met glinsterende streepjes; glans 1, 2.
static func bordje(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 2, 9 if p.get("bord", false) else 7, 2, H[4])
	Vorm.verf(v, 0, 1, 6, 6, 0, 1, H[1])
	Vorm.bx(v, 1, 0, 2, 1, 1, 1, Palet.GRAS[4])
	if not p.get("bord", false): return v
	Vorm.bx(v, -5, 8, 2, 12, 9, 1, H[1])
	Vorm.verf(v, -5, 6, 16, 16, 2, 2, H[0])
	Vorm.verf(v, -5, 6, 8, 8, 2, 2, H[3])
	var g: int = p.get("glans", 0)
	for q in [[14, -4, -1], [14, 1, 5], [12, -4, 1], [12, 3, 4], [10, -4, 3]]:
		for x in range(q[1], q[2] + 1): Vorm.verf(v, x, x, q[0], q[0], 2, 2, Palet.GEEL[0] if posmod(x * 2 + q[0] + g * 3, 9) == 0 else H[5])
	for x in [-5, 6]: Vorm.verf(v, x, x, 15, 15, 2, 2, Palet.GEEL[4])
	return v

## Acht blaadjes die in een kring dansen, 4 beeldjes. Ze hebben de kleur die het kind koos.
static func bladkring(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var lijst: Array = []
	for i in 8:
		var h := TAU * (i + k / 4.0) / 8.0
		var rij: Array = [Jaar.GOUD, Jaar.ORANJE, Jaar.GOUD, Jaar.ROOD][i % 4]
		var kl := {"a": rij[1], "b": rij[2], "c": rij[4]}
		var vorm: Array = [["..aab.", ".aabbc", "aabbbc", "abbbc.", ".bcc..", "c....."], ["...a..", ".aabb.", "aabbbc", "abbbcc", ".bccc.", "...c.."], ["aa....", "aabb..", ".abbbc", ".bbbbc", "..bcc.", "...c.."]][(i + k) % 3]
		lijst.append([Teken.vel(vorm, kl, -3, -3), roundi(cos(h) * 37.0), roundi(sin(h) * 17.0) - 12 - roundi(sin(h * 2.0 + i) * 4.0)])
	return M.samen(lijst)

# ------------------------------------------------------------------ in de verte

## Het perron, klein: het lila dak met de spits, de klok, de grote hoorn, en de boog van de tunnel met het hart.
static func perronver(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("nacht", false)
	var img := Image.create_empty(74, 58, false, Image.FORMAT_RGBA8)
	var bleek := Color("#DDEBF2")
	var zet := func(x: int, y: int, c: Color, ver := 0.16) -> void: if x >= 0 and y >= 0 and x < 74 and y < 58: img.set_pixel(x, y, c if c in Palet.GLOEI else c.lerp(bleek, ver))
	# de heuvel met de tunnel, rechts
	for x in range(38, 74):
		var top := 26 - roundi(sin((x - 38) / 36.0 * PI * 0.75) * 12.0)
		for y in range(top, 52): zet.call(x, y, Palet.GRAS[2 if y - top < 3 else 3], 0.22)
	for x in range(44, 66):
		for y in range(28, 52):
			var d := Vector2(x - 54.5, minf(0.0, y - 41.0)).length()
			if d < 6.5: zet.call(x, y, Palet.GROT[4])
			elif d < 9.0: zet.call(x, y, WIT[1] if (x + y) % 4 else Palet.STEEN[2])
			elif y > 30: zet.call(x, y, Palet.ROTS[2] if (y % 4) and ((x + y / 4 * 2) % 5) else Palet.ROTS[3])
	for q in [[53, 31], [55, 31], [53, 32], [54, 32], [55, 32], [54, 33]]: zet.call(q[0], q[1], Palet.ROZE[3], 0.0)
	# het gebouw
	for x in range(2, 40): for y in range(32, 52): zet.call(x, y, Palet.GEEL[0] if x < 26 else Palet.GEEL[1])
	for y in range(20, 33): for x in range(2 - (y - 20) / 6 + 4 - (y - 20) / 4, 40 - 4 + (y - 20) / 3): zet.call(x, y, Palet.LILA[2 if y % 3 else 3])
	for x in range(12, 28): for y in range(18, 52): zet.call(x, y, Palet.GEEL[0])
	for y in range(3, 19): for x in range(20 - (y - 1) / 2 - 1, 20 + (y - 1) / 2 + 1): zet.call(x, y, Palet.LILA[2 if y % 3 else 3])
	for y in range(0, 4): zet.call(20, y, Palet.GEEL[3], 0.0)
	for y in range(20, 31): for x in range(14, 26):
		var d := Vector2(x - 19.5, y - 25.0).length()
		if d < 5.4: zet.call(x, y, Palet.GEEL[3] if d > 4.4 else Palet.LICHT, 0.0)
	for q in [[20, 25], [20, 24], [20, 23], [21, 25], [22, 26]]: zet.call(q[0], q[1], IJZER, 0.0)
	for q in [[5, 38], [31, 38]]: for x in 5: for y in 7: zet.call(q[0] + x, q[1] + y, WIT[0] if x == 2 or y == 3 else (Palet.LICHT if nacht else Palet.BLAUW[1]))
	for x in range(17, 23): for y in range(40, 52): zet.call(x, y, Palet.MINT[3])
	# de grote hoorn op de dakrand
	var hk := {"a": M.KOPER[0], "b": M.KOPER[2], "c": M.KOPER[4]}
	var hoorn: Image = Teken.vel([".aaa...", "abcca..", "acccabb", "abccabb", ".aaa..b", "......b"], hk).img
	img.blend_rect(hoorn, Rect2i(0, 0, 7, 6), Vector2i(5, 27))
	return Art.Plaat.new(img, 0, -52)

static func vlinder(p := {}) -> Art.Plaat:
	var kl := {"a": Palet.GEEL[1], "b": Palet.GEEL[3], "k": OOG}
	return Teken.vel(["a.k.a", "aakaa", ".aka.", "b.k.b"] if int(p.get("beeld", 0)) == 0 else ["..k..", ".aka.", ".aka.", ".bkb."], kl, -2, -4)
