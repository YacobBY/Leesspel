# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De boomhut van de Vliegers: hoog in een oude boom, met een omgekeerde roeiboot als dak. Hier komt de bende bij elkaar.
## Van achter naar voren: lucht, bergen, dal met dorp en molen, een zee van boomkruinen, het platform met het huis, bladeren vooraan.
## Het platform is `grond`, maar alleen binnen dek(); daarbuiten zie je de kruinen, die meteen bij de verte getekend worden.
const Licht := preload("res://texturen/licht.gd")
const Dek := preload("res://plekken/boomhut/texturen.gd")

func gegevens() -> Dictionary:
	return {
		"naam": "De boomhut", "gebied": "bos", "geluid": "bos", "avond": true,
		"vloer": [[33, 36], [33, 2], [35, -6], [35, -40], [45, -46], [51, -40], [45, -30], [45, -5], [78, -2], [85, 10], [85, 44], [76, 66], [44, 68], [22, 64], [16, 50], [16, 39]],
		"staan": {"speler": [58, 54, 0], "maatje": [80, 42, 3], "gast": [62, 12, 3]},
		"uitgangen": [{"id": "ladder", "naar": "bosrand", "vlak": [4, 262, 46, 90], "loop": [46, 64], "richting": "voor"}],
		"grapjes": [
			{"id": "bloembak", "ding": "bloembak", "geluid": "ritsel", "zin": "Oei, ik groef te ver omhoog!",
				"doet": [{"beeld": "bloembak#1", "ms": 160}, {"beeld": "bloembak#0", "ms": 120}, {"beeld": "bloembak#1", "ms": 160}, {"geluid": "schuif"}, {"beeld": "bloembak#2", "ms": 260}, {"deeltjes": "stof"}, {"beeld": "bloembak#3", "ms": 500}, {"geluid": "plop"}, {"beeld": "bloembak#4", "ms": 900}, {"beeld": "bloembak#5", "ms": 350}, {"beeld": "bloembak#4", "ms": 300}, {"beeld": "bloembak#5", "ms": 350}, {"beeld": "bloembak#4", "ms": 500}, {"beeld": "bloembak#3", "ms": 250}, {"beeld": "bloembak#2", "ms": 160}, {"beeld": "bloembak#0", "ms": 100}]},
			{"id": "huisdeur", "ding": "huisdeur", "vlak": [96, 154, 38, 70], "geluid": "klop",
				"doet": [{"wacht": 350}, {"geluid": "deur"}, {"beeld": "huisdeur#1", "ms": 500}, {"beeld": "huisdeur#2", "ms": 700}, {"geluid": "tjilp"}, {"beeld": "huisdeur#3", "ms": 350}, {"beeld": "huisdeur#2", "ms": 250}, {"beeld": "huisdeur#3", "ms": 350}, {"beeld": "huisdeur#2", "ms": 600}, {"beeld": "huisdeur#1", "ms": 250}, {"geluid": "deur_dicht"}, {"beeld": "huisdeur#0", "ms": 100}]},
			{"id": "pijp", "ding": "pijp", "geluid": "schuiffluit_op",
				"doet": [{"beeld": "pijp#1", "ms": 260}, {"beeld": "pijp#2", "ms": 800}, {"beeld": "pijp#4", "ms": 130}, {"beeld": "pijp#2", "ms": 450}, {"beeld": "pijp#1", "ms": 160}, {"beeld": "pijp#3", "ms": 900}, {"beeld": "pijp#1", "ms": 160}, {"beeld": "pijp#2", "ms": 300}, {"beeld": "pijp#4", "ms": 400}, {"geluid": "schuiffluit_neer"}, {"beeld": "pijp#1", "ms": 200}, {"beeld": "pijp#0", "ms": 100}]},
			{"id": "uil", "ding": "uil", "geluid": "uil", "zin": "Sst! De zon schijnt nog.",
				"doet": [{"beeld": "uil#2", "ms": 600}, {"beeld": "uil#3", "ms": 700}, {"beeld": "uil#4", "ms": 300}, {"beeld": "uil#5", "ms": 700}, {"beeld": "uil#4", "ms": 200}, {"beeld": "uil#3", "ms": 600}, {"beeld": "uil#2", "ms": 400}, {"beeld": "uil#0", "ms": 100}]},
			{"id": "molentje", "ding": "molentje", "geluid": "ratel",
				"doet": [{"beeld": "molentje#1", "ms": 150}, {"beeld": "molentje#0", "ms": 130}, {"beeld": "molentje#1", "ms": 110}, {"beeld": "molentje#0", "ms": 90}, {"beeld": "molentje#1", "ms": 70}, {"beeld": "molentje#2", "ms": 80}, {"beeld": "molentje#3", "ms": 80}, {"beeld": "molentje#2", "ms": 80}, {"beeld": "molentje#3", "ms": 80}, {"geluid": "zoef"}, {"beeld": "molentje#4", "ms": 90}, {"schuif": [6, -30], "ms": 700}, {"beeld": "molentje#5", "ms": 90}, {"schuif": [26, 8], "ms": 500}, {"beeld": "molentje#4", "ms": 90}, {"schuif": [-32, 22], "ms": 600}, {"beeld": "molentje#2", "ms": 100}, {"beeld": "molentje#1", "ms": 160}, {"beeld": "molentje#0", "ms": 100}]},
			{"id": "vlieger", "ding": "vlieger", "geluid": "giechel", "zin": "Hihi, dat kietelt!",
				"doet": [{"beeld": "vlieger_lach#1", "ms": 160}, {"beeld": "vlieger_lach#2", "ms": 160}, {"schud": 2}, {"beeld": "vlieger_lach#3", "ms": 260}, {"schud": 3}, {"beeld": "vlieger_lach#2", "ms": 180}, {"beeld": "vlieger_lach#3", "ms": 260}, {"deeltjes": "ster"}, {"beeld": "vlieger_lach#1", "ms": 260}, {"beeld": "vlieger_lach#0", "ms": 100}]},
			{"id": "blik", "ding": "blik", "geluid": "tring", "zin": "Hallo? Er is niemand thuis!",
				"doet": [{"beeld": "blik#1", "ms": 70}, {"beeld": "blik#2", "ms": 70}, {"beeld": "blik#1", "ms": 70}, {"beeld": "blik#2", "ms": 70}, {"beeld": "blik#0", "ms": 260}, {"geluid": "tring"}, {"beeld": "blik#1", "ms": 70}, {"beeld": "blik#2", "ms": 70}, {"beeld": "blik#1", "ms": 70}, {"beeld": "blik#2", "ms": 70}, {"beeld": "blik#0", "ms": 200}, {"hop": 6}, {"deeltjes": "noot"}]},
			# Elke derde keer (`derde`, `derde_zin`) zit er iets heel anders in de mand.
			{"id": "mand", "ding": "mand", "vlak": [198, 250, 48, 62], "geluid": "zwengel",
				"doet": _mandreis(["mand_laars"], 900), "derde_zin": "Is dit de lift naar boven?", "derde": _mandreis(["mand_staart", "mand_eekhoorn", "mand_zwaai", "mand_eekhoorn", "mand_zwaai", "mand_eekhoorn"], 340)}],
		"verstop": [
			{"id": "nest", "x": 22, "z": 51, "y": 2, "achter": ""},
			{"id": "deur", "x": 34, "z": 22, "y": 0, "achter": ""},
			{"id": "vlag", "x": 34, "z": -3, "y": 0, "achter": ""},
			{"id": "brug", "x": 40, "z": -19, "y": 0, "achter": ""},
			{"id": "rand", "x": 77, "z": 5, "y": 0, "achter": ""},
			{"id": "hoek", "x": 80, "z": 54, "y": 0, "achter": ""}],
	}

## De mand zakt tot onder in beeld en komt met iets erin weer boven.
func _mandreis(boven: Array, ms: int) -> Array:
	var uit: Array = []
	for k in 4: uit.append({"beeld": "mand_leeg#%d" % (k + 1), "ms": 130})
	uit.append_array([{"wacht": 500}, {"geluid": "ketting"}])
	for k in 4: uit.append({"beeld": "%s#%d" % [boven[0], 4 - k], "ms": 150})
	uit.append({"geluid": "boing"})
	for n in boven: uit.append({"beeld": n + "#0", "ms": ms})
	uit.append({"geluid": "zwengel"})
	for k in 4: uit.append({"beeld": "%s#%d" % [boven[0], k + 1], "ms": 110})
	for k in 4: uit.append({"beeld": "mand_leeg#%d" % (4 - k), "ms": 110})
	uit.append({"beeld": "mand#0", "ms": 100})
	return uit

## Hoort (x, z) bij het platform? Elke plank houdt op waar zij wil. De uitkijk aan de overkant hoort er ook bij.
func dek(x: float, z: float) -> bool:
	if Vector2(x - 42.0, z + 40.0).length() < 10.6: return true
	var nr: int = Dek.plank(int(z))[0]
	var q := absf((z - 33.0) / 42.0)
	if q > 1.0: return false
	var half := 40.0 * pow(1.0 - pow(q, 3.2), 1.0 / 3.2)
	return x > 52.0 - half - Ruis.punt(nr, 2, 6) * 3.0 and x < 48.0 + half - Ruis.punt(nr, 1, 6) * 4.0

func bouw() -> void:
	maat(270, 360, Vector2i(88, 168))
	_uitzicht()
	grond("eigen/dek", 0, {"zij": "planken/donker", "zaad": 3})
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			if not dek(x, z): _mt[_i(x, z)] = -1
	Licht.vlekjes(self, vak(20, -20, 110, 90), {"dicht": 0.5, "sterk": 0.30, "zaad": 7})
	na_grond(_onderkant)
	# --- het huis en de boom die erdoorheen groeit
	zet("oude_boom", 6, 14, {"los": false, "blok": false, "d": -60, "schaduw": false})
	zet("huis_boot", 0, 0, {"los": false, "blok": [0, 0, 29, 35]})
	ding("huisdeur", "huisdeur", 0, 0, 4, {"lus": false, "d": 28, "blok": false, "schaduw": false})
	ding("bloembak", "bloembak", 13, 34, 6, {"y": 3, "lus": false, "blok": false, "schaduw": false})
	zet("nest", 22, 50, {"blok": [14, 42, 30, 58]})
	# --- de hangbrug naar de uitkijk
	zet("buurboom", 39, -52, {"los": false, "blok": false, "schaduw": false})
	zet("hangbrug", 40, -9, {"p": {"lang": 22, "deel": "achter"}, "blok": false, "los": false, "schaduw": false})
	ding("brugtouw", "hangbrug", 40, -9, 1, {"p": {"lang": 22, "deel": "voor"}, "als": "brugtouw", "d": 6, "blok": false, "schaduw": false})
	ding("kijker", "kijker", 42, -38, 1, {"p": {"draai": 1}})
	zet("touwleuning", 0, 0, {"p": {"hoog": 9, "punten": [[52, -7], [68, -6], [82, 1]]}, "blok": false, "los": false, "schaduw": false})
	# --- de touwladder naar beneden, en de telefoon
	zet("touwladder", 48, 74, {"p": {"lang": 48}, "blok": [40, 70, 57, 75]})
	ding("blik", "blik", 57, 71, 3, {"y": 3, "lus": false, "schaduw": false, "blok": false})
	# --- wat je kunt aantikken
	ding("vlag", "vlag", 28, -3, 1, {"p": {"beeld": 0}, "als": "vlag_slap", "y": 23, "blok": false})
	for k in 3: beeldje("vlag_wappert#%d" % k, "vlag", {"beeld": k + 1})
	ding("pijp", "pijp", 13, 32, 5, {"y": 41, "lus": false, "d": 10, "blok": false, "schaduw": false})
	ding("molentje", "molentje", 13, -8, 6, {"y": 39, "lus": false, "d": 40, "blok": false})
	ding("uil", "uil", 13, 21, 2, {"y": 61, "d": -40, "blok": false, "ms": 1300})
	for k in range(2, 6): beeldje("uil#%d" % k, "uil", {"beeld": k})
	ding("vlieger", "vlieger_lach", 36, -16, 4, {"y": 75, "lus": false, "blok": false})
	ding("mand", "mand", 45, -21, 4, {"p": {"touw": 266}, "y": 80, "d": 150, "blok": false, "ms": 420})
	for k in 5:
		var laag: int = [0, 12, 34, 62, 96][k]
		if k > 0: beeldje("mand_leeg#%d" % k, "mand", {"touw": 266, "opzij": 0, "laag": laag})
		for q in ["laars", "staart"]: beeldje("mand_%s#%d" % [q, k], "mand", {"touw": 266, "opzij": 0, "laag": laag, "in": q})
	for q in ["eekhoorn", "zwaai"]: beeldje("mand_%s#0" % q, "mand", {"touw": 266, "opzij": 0, "in": q})
	# --- wat zachtjes beweegt
	ding("vlinder", "vlinder", 100, 74, 2, {"y": 3, "ms": 190, "blok": false, "schaduw": false})
	ding("dwarrel", "dwarrel", 70, 20, 16, {"y": 6, "ms": 300, "d": 200})
	ding("zwerm", "zwerm", 34, -26, 2, {"y": 48, "ms": 380, "ver": true})
	# --- lichtjes in potjes
	for q in [[17, 6, 69, 9], [43, -31, 73, 12]]:
		zet("potlicht", q[0], q[1], {"p": {"lang": q[3]}, "y": q[2], "los": false, "blok": false})
		lichtje(q[0], q[1], q[2] - q[3] / 2.0 - 2, 34)
	lichtje(28, 14, 12, 40)
	lichtje(40, 16, 0, 62)
	lichtje(14, 36, 14, 34)
	# --- bladeren van onze boom, boven in beeld en rechts vooraan
	zet("blad_boven", 0, 0, {"p": {"zaad": 3, "bollen": [[-22, 96, 26, 15], [-8, 104, 12, 15], [6, 106, 2, 13], [-30, 88, 40, 13], [20, 100, -12, 12], [32, 96, -24, 11], [44, 96, -36, 13], [56, 90, -46, 12]]}, "los": false, "blok": false, "schaduw": false, "d": 60})
	zet("blad_boven", 0, 0, {"p": {"zaad": 9, "licht": 0.04, "bollen": [[14, 84, -10, 5], [30, 78, -28, 4.5], [47, 82, -42, 5.5], [-12, 78, 20, 7]]}, "los": false, "blok": false, "schaduw": false, "d": 61})
	vooraan("blad_boven", 262, 360, {"zaad": 5, "licht": -0.16, "bollen": [[0, 0, 0, 8], [5, 7, -5, 7], [-8, -3, 7, 6], [-14, -7, 13, 5]]})

func _uitzicht() -> void:
	lucht("dag", 112, {"zon": Vector2i(160, 74), "maan": Vector2i(160, 74)})
	verte("bergen", 104, 40, {"nevel": 0.42, "zaad": 7, "schuif": 20})
	verte("heuvels/ver", 108, 30, {"nevel": 0.22, "zaad": 3})
	verte("heuvels/velden", 118, 26, {"zaad": 5, "nevel": 0.08, "schuif": 60})
	_stempel("molen_ver", {}, 226, 104)
	verte("huizen/toren", 120, 24, {"zaad": 5, "schuif": 10, "nevel": 0.08})
	verte("bos", 126, 14, {"zaad": 8, "nevel": 0.12})
	verte("bos", 360, 240, {"zaad": 2, "kleur": Palet.NAALD[5]})
	# de zee van kruinen: ver weg klein en licht, onder ons groter en blauwer
	var rijen := [[129, 0.34, 0.26], [138, 0.46, 0.20], [151, 0.58, 0.15], [167, 0.72, 0.12], [188, 0.86, 0.10], [212, 0.98, 0.10], [240, 1.08, 0.10], [270, 1.16, 0.12], [302, 1.20, 0.14], [334, 1.20, 0.16], [366, 1.20, 0.18]]
	for r in rijen.size():
		var q: Array = rijen[r]
		var stap: float = 50.0 * q[1]
		if r == 7: _stempel("buurboom", {"van": -56, "tot": 1}, 270, 155)          # de stam zakt weg tussen de kruinen
		for i in range(-1, ceili(b / stap) + 2):
			var h := Ruis.heel(i, r, 35)
			var x := i * stap + (stap * 0.5 if r % 2 else 0.0) + (Ruis.punt(i, r, 31) - 0.5) * stap * 0.5
			var y: float = q[0] + (Ruis.punt(i, r, 32) - 0.5) * 16.0 * q[1]
			var m: float = q[1] * [0.86, 1.0, 1.1][h % 3]
			_kruin(roundi(x), roundi(y), {"maat": snappedf(m, 0.01), "zaad": h / 3 % 4 + 1, "kleur": ["groen", "geel", "groen", "blauw", "mos", "groen", "geel", "roze"][h / 13 % 8]}, q[2], r)


func _stempel(naam: String, p: Dictionary, px: int, py: int) -> void:
	var pl := _plaat(naam, p)
	_plak(pl.img, px + pl.dx, py + pl.dy, VERTE)

func _kruin(px: int, py: int, p: Dictionary, nevel: float, rij: int) -> void:
	var pl := _plaat("kruin", p)
	var nk := Color("#CFE6E4") if not avond else Color("#B493BC")
	if not avond and Jaar.nu in ["herfst", "winter"]: nk = Color("#F3DFC6") if Jaar.nu == "herfst" else Color("#DEE6F6")
	var laag := clampf((rij - 4) / 5.0, 0.0, 1.0)
	for y in pl.img.get_height():
		# elke kruin is boven licht en onder donker en blauw: zo blijven het losse bollen
		var t := float(y) / pl.img.get_height()
		var tint := Vector3(1.06, 1.05, 0.98).lerp(Vector3(0.56, 0.68, 0.80), smoothstep(0.30, 1.0, t)) * lerpf(1.0, 0.90, laag)
		for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			if c.a < 0.5: continue
			c = Color(minf(1.0, c.r * tint.x), minf(1.0, c.g * tint.y), minf(1.0, c.b * tint.z)).lerp(nk, nevel)
			var xx := px + pl.dx + x
			var yy := py + pl.dy + y
			if xx < 0 or yy < 0 or xx >= b or yy >= h: continue
			punt(xx, yy, c)
			_laag[yy * b + xx] = VERTE

## De dikke rand onder het platform: plankkoppen, een balk en de schaduw daaronder. Loopt van elke onderrand omlaag tot er iets staat.
func _onderkant() -> void:
	for x in b:
		for y in range(h - 2, 0, -1):
			if _cel[y * b + x] < 0 or _cel[(y + 1) * b + x] >= 0: continue
			var klein := x > 215 and y < 200
			for k in (8 if klein else 12):
				var yy := y + 1 + k
				if yy >= h or _cel[yy * b + x] >= 0: break
				var c: Color
				if k < 2: c = Palet.HOUT[3]
				elif k == 2: c = Palet.HOUT[6]
				elif k < (6 if klein else 9): c = Palet.HOUT[4] if k < 4 else Palet.HOUT[5]
				else: c = Palet.HOUT[6]
				punt(x, yy, c if x > (252 if klein else 134) else Color(c.r * 0.84, c.g * 0.82, c.b * 0.90))
				_laag[yy * b + x] = GROND
