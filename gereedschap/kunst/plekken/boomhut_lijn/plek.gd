# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De boomhut na de storm (aflevering 2): dak en klimop zijn weg, en waar het huisje stond staat het hart van de praatlijn. Alleen herfst.
## Zelfde reuzenboom als plekken/boomhut, maar hij staat nu links en de blik is naar het dal open: vloer van het huisje, kast, paraplu, draden.
const Licht := preload("res://texturen/licht.gd")
const Mod := preload("res://plekken/boomhut_lijn/modellen.gd")
const Dek := preload("res://plekken/boomhut_lijn/texturen.gd")

func gegevens() -> Dictionary:
	return {
		"naam": "De boomhut", "gebied": "bos", "geluid": "bos", "avond": true,
		"vloer": [[19, 32], [19, 2], [28, 2], [34, 8], [52, 8], [64, 14], [67, 24], [72, 44], [72, 72], [56, 80], [34, 80], [22, 72], [17, 60], [15, 40]],
		"staan": {"speler": [47, 52, 0], "maatje": [60, 32, 3], "gast": [-20, -18, 3], "gast2": [33, -15, 3]},
		"bij": {"gast": [40, 56]},                       # praten met Tjilp doe je van links voor: anders sta je met je rug voor de draden
		"eigen_zit": ["gast", "gast2"],
		"uitgangen": [{"id": "ladder", "naar": "markt_tafel", "vlak": [146, 282, 52, 76], "loop": [67, 62], "richting": "voor"}],
		"grapjes": [
			{"id": "blik", "ding": "blik", "geluid": "tring", "zin": "Hallo? Hier de lijn. Wie daar?",
				"doet": _ratel("blik", ["blik#1", "blik#2"], 3) + [{"deeltjes": "noot"}, {"wacht": 200}] + _ratel("blik", ["blik#1", "blik#2"], 2),
				"derde_zin": "Dit blikje is bezet. Ik woon erin.",
				"derde": _ratel("blik", ["blik#1", "blik#2"], 2) + [{"beeld": "blik#3", "ms": 500}, {"geluid": "plop"}, {"beeld": "blik#4", "ms": 900}, {"beeld": "blik#5", "ms": 300}, {"beeld": "blik#4", "ms": 700}, {"beeld": "blik#3", "ms": 500}, {"beeld": "blik#0", "ms": 100}]},
			{"id": "paraplu", "ding": "paraplu", "geluid": "druppel", "zin": "Ik ben het dak nu. Ik lek een beetje.",
				"doet": [{"beeld": "paraplu#1", "ms": 300}, {"deeltjes": "druppel"}, {"schud": 1}, {"beeld": "paraplu#0", "ms": 400}, {"beeld": "paraplu#1", "ms": 300}, {"deeltjes": "druppel"}, {"beeld": "paraplu#0", "ms": 100}],
				"derde_zin": "Hatsjoe! Pardon. Ik klapte dicht.",
				"derde": [{"schud": 2}, {"geluid": "zoef"}, {"beeld": "paraplu#2", "ms": 120}, {"beeld": "paraplu#3", "ms": 900}, {"geluid": "zoef"}, {"beeld": "paraplu#2", "ms": 120}, {"beeld": "paraplu#0", "ms": 100}, {"deeltjes": "druppel"}, {"schud": 1}]},
			{"id": "stokken", "ding": "stokken", "geluid": "ritsel", "zin": "Ik ben een tak. Geen stok. Zeg dat tegen Flap.",
				"doet": _ratel("stokken", ["stokken~1", "stokken~2"], 3, 130),
				"derde_zin": "Te laat. Er zit al een zegel op.",
				"derde": _ratel("stokken", ["stokken~1", "stokken~2"], 1, 130) + [{"geluid": "plop"}, {"beeld": "stokken#1", "ms": 900}, {"beeld": "stokken#1~1", "ms": 130}, {"beeld": "stokken#1", "ms": 900}, {"beeld": "stokken#0", "ms": 100}]},
			{"id": "draden", "ding": "draden", "geluid": "tik", "zin": "Klik! Nu praat de markt met de maan.",
				"doet": [{"beeld": "draden#1", "ms": 350}, {"geluid": "tik"}, {"beeld": "draden#2", "ms": 350}, {"geluid": "tik"}, {"beeld": "draden#3", "ms": 1400}, {"beeld": "draden#2", "ms": 300}, {"beeld": "draden#1", "ms": 250}, {"beeld": "draden#0", "ms": 100}],
				"derde_zin": "Oeps. Verkeerde draad. Dag maan!",
				"derde": [{"beeld": "draden#1", "ms": 250}, {"beeld": "draden#2", "ms": 250}, {"beeld": "draden#3", "ms": 300}, {"beeld": "draden#4", "ms": 140}, {"deeltjes": "ster"}, {"beeld": "draden#5", "ms": 160}, {"beeld": "draden#4", "ms": 140}, {"geluid": "plop"}, {"beeld": "draden#2", "ms": 600}, {"beeld": "draden#1", "ms": 250}, {"beeld": "draden#0", "ms": 100}]},
			{"id": "klimop", "ding": "klimop", "geluid": "ritsel", "zin": "Wij zaten erop. Al jaren. Niemand keek.",
				"doet": _ratel("klimop", ["klimop~1", "klimop~2"], 3, 110) + [{"deeltjes": "blad"}],
				"derde_zin": "Ik hoorde alles. Ik zeg niets.",
				"derde": _ratel("klimop", ["klimop~1", "klimop~2"], 1, 110) + [{"geluid": "plop"}, {"beeld": "klimop#1", "ms": 700}, {"beeld": "klimop#2", "ms": 180}, {"beeld": "klimop#1", "ms": 300}, {"beeld": "klimop#2", "ms": 180}, {"beeld": "klimop#1", "ms": 800}, {"beeld": "klimop#0", "ms": 100}]},
			{"id": "maanbal", "ding": "maanbal", "vlak": [87, 73, 34, 34], "geluid": "schuiffluit_op", "zin": "Daar gaat hij. Dag bal!",
				"doet": [{"beeld": "maanbal#1", "ms": 260}, {"beeld": "maanbal#2", "ms": 260}, {"beeld": "maanbal#1", "ms": 260}, {"beeld": "maanbal#2", "ms": 500}, {"deeltjes": "ster"}, {"beeld": "maanbal", "ms": 100}]},
			{"id": "uil", "ding": "uil", "geluid": "uil", "zin": "Sst! De zon schijnt nog.",
				"doet": [{"beeld": "uil#2", "ms": 600}, {"beeld": "uil#3", "ms": 700}, {"beeld": "uil#4", "ms": 300}, {"beeld": "uil#5", "ms": 700}, {"beeld": "uil#4", "ms": 200}, {"beeld": "uil#3", "ms": 600}, {"beeld": "uil#2", "ms": 400}, {"beeld": "uil#0", "ms": 100}]},
			{"id": "mand", "ding": "mand", "vlak": [24, 236, 46, 56], "geluid": "zwengel",
				"doet": _mandreis(["mand_laars"], 900), "derde_zin": "Is dit de lift naar boven?", "derde": _mandreis(["mand_staart", "mand_eekhoorn", "mand_zwaai", "mand_eekhoorn", "mand_zwaai", "mand_eekhoorn"], 340)}],
		"verstop": [
			{"id": "bij_de_klimop", "x": 69, "z": 40, "y": 0, "achter": ""},
			{"id": "bij_de_mand", "x": 38, "z": 75, "y": 0, "achter": ""},
			{"id": "achter_de_kast", "x": 24, "z": 0, "y": 0, "achter": ""},
			{"id": "onder_de_paraplu", "x": 24, "z": 22, "y": 0, "achter": ""},
			{"id": "op_de_rand", "x": 54, "z": 77, "y": 0, "achter": ""},
			{"id": "bij_de_deur", "x": 14, "z": 40, "y": 0, "achter": ""}],
	}

func _ratel(ding_: String, om: Array, keer: int, ms := 70) -> Array:
	var uit: Array = []
	for k in keer: for n in om: uit.append({"beeld": n, "ms": ms})
	uit.append({"beeld": ding_ + "#0", "ms": 120})
	return uit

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

## Het laatste ding wiegt: dezelfde plaat, een paar pixels verschoven. Kost geen beeld.
func _wieg(gang: Array, ms: int) -> void:
	var d: Dictionary = dingen[-1]
	var bron: String = d.plaat
	var namen: Array = []
	for q: Array in gang:
		var n := bron if q == [0, 0] else "%s~%d_%d" % [bron, q[0], q[1]]
		if n != bron: verschoven(n, bron, Vector2i(q[0], q[1]))
		namen.append(n)
	d.beeld = namen
	d.ms = ms
	d.lus = true

## Hoort (x, z) bij het dek? De planken lopen langs z en houden op waar ze willen; de storm brak er een paar af.
func dek(x: float, z: float) -> bool:
	if hut(x, z): return true
	var nr: int = Dek.plank(int(x))[0]
	var q := absf((x - 38.0) / 38.0)
	if q > 1.0: return false
	var half := 41.0 * pow(1.0 - pow(q, 3.0), 1.0 / 3.0)
	return z > 44.0 - half + Ruis.punt(nr, 2, 6) * 9.0 and z < 42.0 + half - Ruis.punt(nr, 1, 6) * 6.0

func hut(x: float, z: float) -> bool: return x >= 0 and x < 31 and z >= -8 and z < 31

func bouw() -> void:
	if Jaar.nu == "": Jaar.zet("herfst", "res://plekken/boomhut_lijn")
	maat(270, 360, Vector2i(135, 170))
	_uitzicht()
	grond("eigen/dek", 0, {"zij": "planken/donker", "zaad": 3})
	vlak(vak(0, -8, 31, 31), "eigen/hutvloer")
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			if not dek(x, z): _mt[_i(x, z)] = -1
	na_grond(_onderkant)
	# --- links: de reuzenboom, met de uil en de vlag
	zet("reus", 1, 54, {"los": false, "blok": [-12, 42, 13, 66], "schaduw": false, "d": -30})
	ding("uil", "uil", 1, 54, 2, {"y": 57, "d": 20, "blok": false, "ms": 1300, "schaduw": false})
	for k in range(2, 6): beeldje("uil#%d" % k, "uil", {"beeld": k})
	ding("vlag", "vlag", 1, 54, 4, {"y": 39, "d": 20, "blok": false, "ms": 260, "schaduw": false})
	# --- het hart van de lijn
	zet("muurtje", 0, 0, {"los": false, "blok": false, "d": -110})
	zet("kast", 0, 0, {"los": false, "blok": [0, -10, 18, 28], "d": -70})
	zet("waaier", 0, 0, {"los": false, "blok": false, "schaduw": false, "d": -80})
	ding("draden", "draden", 0, 0, 6, {"lus": false, "d": 20, "blok": false, "schaduw": false})
	ding("paraplu", "paraplu", 6, 6, 4, {"y": 66, "lus": false, "d": -40, "blok": false, "schaduw": false})
	_wieg([[0, 0], [1, 0], [1, 1], [0, 1], [0, 0], [-1, 0]], 420)
	for i in 4:
		var q: Array = Mod.WAAIER[i]
		var plek_: Vector2 = voxel(q[2], q[3])
		var soort: String = ["klok", "tent", "anker", "hoed"][i]
		ding("lijn_" + soort, "lijnblik", plek_.x, plek_.y, 1, {"p": {"soort": soort}, "als": "lijn_" + soort, "d": 60, "blok": false, "schaduw": false})
		_wieg([[[0, 0], [1, 0], [0, 0], [-1, 0]], [[0, 0], [-1, 0], [-1, 0], [0, 0], [1, 0]], [[0, 0], [-1, 0], [0, 0], [1, 0]], [[0, 0], [1, 0], [1, 0], [0, 0], [-1, 0]]][i], [380, 440, 410, 360][i])
	ding("paraschaduw", "schaduwvlek", 26, 40, 1, {"ver": true, "blok": false, "schaduw": false})
	_wieg([[0, 0], [1, 0], [2, 1], [1, 1], [0, 0], [-1, 0]], 420)
	ding("deur", "deur", 2, 31, 1, {"blok": [0, 29, 16, 34]})
	ding("blik", "blik", 14, -11, 6, {"y": 13, "lus": false, "blok": false, "schaduw": false})
	# --- rechts: de tak van Flap, en zijn stokken
	zet("zijboom", 49, -19, {"los": false, "blok": false, "schaduw": false, "d": -100})
	ding("stokken", "stokken", 49, -19, 2, {"lus": false, "d": -90, "blok": false, "schaduw": false})
	verschoven("stokken~1", "stokken#0", Vector2i(-2, 0)); verschoven("stokken~2", "stokken#0", Vector2i(2, 0)); verschoven("stokken#1~1", "stokken#1", Vector2i(1, 0))
	ding("stokbrief", "stokbrief", 49, -19, 1, {"d": -80, "blok": false, "schaduw": false})
	# --- voor: ladder, klimop, de lift, de bal
	zet("touwladder", 74, 62, {"p": {"draai": 3, "lang": 40}, "blok": [71, 52, 76, 70]})
	ding("klimop", "klimop", 75, 27, 3, {"lus": false, "blok": [69, 18, 84, 36], "schaduw": false})
	verschoven("klimop~1", "klimop#0", Vector2i(-1, 0)); verschoven("klimop~2", "klimop#0", Vector2i(1, 0))
	zet("hijspaal", 24, 78, {"blok": [21, 75, 27, 81]})
	ding("mand", "mand", 38, 86, 4, {"p": {"touw": 44}, "y": 36, "d": 30, "blok": false, "ms": 420, "schaduw": false})
	for k in 5:
		var laag: int = [0, 12, 34, 62, 100][k]
		if k > 0: beeldje("mand_leeg#%d" % k, "mand", {"touw": 44, "opzij": 0, "laag": laag})
		for q in ["laars", "staart"]: beeldje("mand_%s#%d" % [q, k], "mand", {"touw": 44, "opzij": 0, "laag": laag, "in": q})
	for q in ["eekhoorn", "zwaai"]: beeldje("mand_%s#0" % q, "mand", {"touw": 44, "opzij": 0, "in": q})
	ding("bal", "bal_tjilp", 19, 52, 1, {"als": "bal"})
	verschoven("bal", "bal#0", Vector2i.ZERO)
	ding("maanbal", "maanbal", voxel(104, 90).x, voxel(104, 90).y, 3, {"d": -300, "lus": false, "blok": false, "schaduw": false})
	verschoven("maanbal", "maanbal#0", Vector2i.ZERO)
	ding("zwerm", "zwerm", voxel(78, 84).x, voxel(78, 84).y, 2, {"ms": 380, "ver": true, "blok": false, "schaduw": false})
	ding("dwarrel", "dwarrel", 60, 10, 16, {"y": 6, "ms": 300, "d": 200, "schaduw": false, "blok": false})
	var lamp := voxel(163, 79)
	ding("lantaarn", "lantaarn", lamp.x, lamp.y, 1, {"d": 110, "blok": false, "schaduw": false})
	_wieg([[0, 0], [0, 0], [1, 0], [1, 0]], 420)
	lichtje(voxel(162, 88).x, voxel(162, 88).y, 0, 66)
	lichtje(27, 12, 0, 74)
	for q: Array in Mod.WAAIER: lichtje(voxel(q[2], q[3] + 14).x, voxel(q[2], q[3] + 14).y, 0, 17)
	lichtje(voxel(185, 168).x, voxel(185, 168).y, 0, 22)
	vooraan("blad_boven", 4, 366, {"zaad": 5, "licht": -0.10, "bollen": [[0, 0, 0, 6], [10, 0, -4, 6], [20, -1, -8, 5]]})
	zet("blad_boven", 0, 0, {"p": {"zaad": 3, "bollen": [[-34, 92, 34, 10], [-22, 104, 22, 9], [-17, 80, 16, 6], [-3, 86, -1, 5], [22, 81, -22, 7], [30, 88, -36, 9], [34, 76, -40, 5]]}, "los": false, "blok": false, "schaduw": false, "d": 60})

func _uitzicht() -> void:
	lucht("dag", 150, {"zon": Vector2i(222, 40), "maan": Vector2i(222, 40)})
	for q in [[70, 104, 44, 3], [100, 118, 30, 5], [186, 60, 40, 8], [246, 58, 30, 2]]: wolk(q[0], q[1], q[2], q[3])
	verte("heuvels/velden", 140, 26, {"zaad": 5, "nevel": 0.08, "schuif": 60})
	verte("huizen/toren", 142, 24, {"zaad": 5, "schuif": 10, "nevel": 0.08})
	verte("bos", 360, 214, {"zaad": 2, "kleur": Palet.NAALD[5]})
	var rijen := [[151, 0.42, 0.24], [164, 0.55, 0.18], [182, 0.70, 0.14], [204, 0.84, 0.12], [230, 0.98, 0.10], [262, 1.10, 0.10], [296, 1.18, 0.12], [330, 1.20, 0.14], [364, 1.20, 0.16]]
	for r in rijen.size():
		var q: Array = rijen[r]
		var stap: float = 50.0 * q[1]
		for i in range(-1, ceili(b / stap) + 2):
			var h_ := Ruis.heel(i, r, 35)
			var x := i * stap + (stap * 0.5 if r % 2 else 0.0) + (Ruis.punt(i, r, 31) - 0.5) * stap * 0.5
			var y: float = q[0] + (Ruis.punt(i, r, 32) - 0.5) * 16.0 * q[1]
			_kruin(roundi(x), roundi(y), {"maat": snappedf(q[1] * [0.86, 1.0, 1.1][h_ % 3], 0.01), "zaad": h_ / 3 % 4 + 1}, q[2], r)
		if r == 1:
			_stempel("heg_ver", {}, 197, 142)

	# het dak van het huisje, in de boom vlak onder ons; de takken vooraan houden het vast
	_stempel("dakschip", {}, 50, 334)
	for q in [[4, 366, 0.7, 2], [112, 368, 0.7, 3], [62, 384, 0.9, 1]]: _kruin(q[0], q[1], {"maat": q[2], "zaad": q[3]}, 0.05, 7)

func _stempel(naam: String, p: Dictionary, px: int, py: int) -> void:
	var pl := _plaat(naam, p)
	_plak(pl.img, px + pl.dx, py + pl.dy, VERTE)

func _kruin(px: int, py: int, p: Dictionary, nevel: float, rij: int) -> void:
	var pl := _plaat("kruin", p)
	var nk := Color("#F3DFC6") if not avond else Color("#B493BC")
	var laag := clampf((rij - 2) / 5.0, 0.0, 1.0)
	for y in pl.img.get_height():
		var t := float(y) / pl.img.get_height()
		var tint_ := Vector3(1.06, 1.05, 0.98).lerp(Vector3(0.60, 0.66, 0.80), smoothstep(0.30, 1.0, t)) * lerpf(1.0, 0.90, laag)
		for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			if c.a < 0.5: continue
			c = Color(minf(1.0, c.r * tint_.x), minf(1.0, c.g * tint_.y), minf(1.0, c.b * tint_.z)).lerp(nk, nevel)
			var xx := px + pl.dx + x
			var yy := py + pl.dy + y
			if xx < 0 or yy < 0 or xx >= b or yy >= h: continue
			punt(xx, yy, c)
			_laag[yy * b + xx] = VERTE

## De dikke rand onder het dek: plankkoppen, een balk en de schaduw daaronder.
func _onderkant() -> void:
	for x in b:
		for y in range(h - 2, 0, -1):
			if _cel[y * b + x] < 0 or _cel[(y + 1) * b + x] >= 0: continue
			for k in 13:
				var yy := y + 1 + k
				if yy >= h or _cel[yy * b + x] >= 0: break
				var c: Color = Palet.HOUT[3] if k < 2 else (Palet.HOUT[6] if k == 2 else (Palet.HOUT[4] if k < 4 else (Palet.HOUT[5] if k < 10 else Palet.HOUT[6])))
				punt(x, yy, c if x > 129 else Color(c.r * 0.84, c.g * 0.82, c.b * 0.90))
				_laag[yy * b + x] = GROND
