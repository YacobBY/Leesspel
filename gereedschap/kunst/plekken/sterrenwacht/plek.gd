# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De sterrenwacht op de top van een heuvel. Het is hier altijd nacht: de grote kijker steekt uit de open koepel, links draait
## het planetenmodel, en beneden in het dal branden de ramen van het dorp.
##
## NACHT. kern/plekbouw.gd kent alleen een avond naast een dag. Hier is het gewone beeld al nacht: alles wordt in dagkleuren
## getekend en daarna door _avondkleur() nachtblauw gemaakt, behalve waar maan of lamp erop schijnt. Dieren tekent het spel in hun
## gewone kleuren; daarom ligt het midden van het terras in het licht.
const M := preload("res://plekken/sterrenwacht/modellen.gd")
const TOREN := Vector2(35, 11)
const BOL := Vector2(17, 57)          ## het planetenmodel
const MAANPLEK := Vector2(230, 40)

func gegevens() -> Dictionary:
	return {
		"naam": "De sterrenwacht", "gebied": "hoog", "geluid": "nacht",
		"vloer": [[32, 36], [48, 34], [60, 32], [74, 28], [92, 40], [98, 60], [92, 82], [76, 96], [56, 98], [46, 100], [40, 108], [32, 102], [34, 88], [34, 78], [34, 60], [28, 44]],
		"staan": {"speler": [57, 76, 0], "maatje": [82, 74, 3], "gast": [70, 45, 3]},
		"uitgangen": [{"id": "ruine", "naar": "ruine", "vlak": [0, 264, 44, 54], "loop": [38, 98], "richting": "links"}],
		"grapjes": [
			{"id": "kijker", "ding": "kijker", "vlak": [92, 50, 88, 80], "geluid": "zwengel", "zin": "Hé! Ik zie jou ook!",
				"doet": [{"beeld": "kijker#1", "ms": 220}, {"beeld": "kijker#2", "ms": 220}, {"beeld": "kijker#3", "ms": 500}, {"geluid": "plop"}, {"beeld": "kijker#4", "ms": 700}, {"beeld": "kijker#5", "ms": 350}, {"beeld": "kijker#6", "ms": 350}, {"beeld": "kijker#4", "ms": 250}, {"beeld": "kijker#3", "ms": 130}, {"geluid": "giechel"}, {"beeld": "kijker#7", "ms": 800}, {"geluid": "zwengel"}, {"beeld": "kijker#2", "ms": 220}, {"beeld": "kijker#1", "ms": 220}, {"beeld": "kijker#0", "ms": 100}]},
			{"id": "deur", "ding": "deur", "geluid": "klop", "zin": "Boe! Ben je bang?",
				"doet": [{"wacht": 300}, {"geluid": "knars"}, {"beeld": "deur#1", "ms": 500}, {"beeld": "deur#2", "ms": 300}, {"geluid": "hee"}, {"beeld": "deur#3", "ms": 260}, {"beeld": "deur#2", "ms": 180}, {"beeld": "deur#3", "ms": 800}, {"geluid": "oei"}, {"beeld": "deur#4", "ms": 700}, {"beeld": "deur#5", "ms": 600}, {"geluid": "piep"}, {"beeld": "deur#6", "ms": 200}, {"beeld": "deur#5", "ms": 200}, {"beeld": "deur#6", "ms": 200}, {"beeld": "deur#5", "ms": 500}, {"beeld": "deur#1", "ms": 350}, {"geluid": "deur_dicht"}, {"beeld": "deur#0", "ms": 100}]},
			{"id": "planeten", "ding": "planeten", "geluid": "ratel",
				"doet": [{"beeld": "planeten#0", "ms": 90}, {"beeld": "planeten#4", "ms": 90}, {"beeld": "planeten#8", "ms": 80}, {"beeld": "planeten#12", "ms": 80}, {"beeld": "planeten#16", "ms": 80}, {"beeld": "planeten#20", "ms": 90}, {"geluid": "tover"}] + _hoepel(4) + [{"deeltjes": "ster"}, {"beeld": "planeten#0", "ms": 100}]},
			{"id": "kip", "ding": "kip", "geluid": "ster",
				"doet": [{"beeld": "kip#1", "ms": 380}, {"beeld": "kip#2", "ms": 700}, {"geluid": "kef"}, {"beeld": "kip#3", "ms": 260}, {"beeld": "kip#2", "ms": 160}, {"beeld": "kip#3", "ms": 360}, {"beeld": "kip#2", "ms": 900}, {"beeld": "kip#1", "ms": 200}, {"beeld": "kip#0", "ms": 100}],
				"derde_zin": "Tok! Tok! Een ei!",
				"derde": [{"beeld": "kip#2", "ms": 500}, {"beeld": "kip#4", "ms": 500}, {"schud": 2}, {"geluid": "plop"}, {"beeld": "kip#5", "ms": 900}, {"geluid": "krak"}, {"beeld": "kip#6", "ms": 700}, {"deeltjes": "ster"}, {"geluid": "piep"}, {"beeld": "kip#7", "ms": 500}, {"beeld": "kip#8", "ms": 250}, {"beeld": "kip#7", "ms": 200}, {"beeld": "kip#8", "ms": 250}, {"beeld": "kip#7", "ms": 1200}, {"beeld": "kip#0", "ms": 100}]},
			{"id": "maan", "ding": "maan", "geluid": "tring", "zin": "Ik ga naar bed.",
				"doet": [{"beeld": "maan#1", "ms": 700}, {"geluid": "gaap"}, {"beeld": "maan#2", "ms": 900}, {"beeld": "maan#3", "ms": 350}, {"beeld": "maan#4", "ms": 600}, {"geluid": "snurk"}, {"beeld": "maan#5", "ms": 500}, {"beeld": "maan#4", "ms": 300}, {"beeld": "maan#5", "ms": 700}, {"beeld": "maan#3", "ms": 250}, {"beeld": "maan#0", "ms": 100}]},
			{"id": "kaart", "ding": "kaart", "geluid": "papier", "zin": "Mm! De maan is van kaas.",
				"doet": [{"beeld": "kaart#1", "ms": 350}, {"geluid": "zoef"}, {"beeld": "kaart#2", "ms": 90}, {"beeld": "kaart#3", "ms": 90}, {"beeld": "kaart#4", "ms": 700}, {"geluid": "knaag"}, {"beeld": "kaart#5", "ms": 700}, {"deeltjes": "kruimel"}, {"beeld": "kaart#6", "ms": 700}, {"beeld": "kaart#7", "ms": 900}, {"geluid": "zoef"}, {"beeld": "kaart#2", "ms": 120}, {"beeld": "kaart#1", "ms": 100}, {"beeld": "kaart#0", "ms": 100}]},
			# twee keer pfff; de derde keer doet hij het
			{"id": "raket", "ding": "raket", "geluid": "ratel",
				"doet": [{"schud": 2}, {"beeld": "raket#1", "ms": 200}, {"geluid": "boer"}, {"beeld": "raket#2", "ms": 400}, {"hop": 3}, {"beeld": "raket#1", "ms": 250}, {"beeld": "raket#0", "ms": 100}],
				"derde_zin": "Ik was op de maan!",
				"derde": [{"schud": 2}, {"beeld": "raket#2", "ms": 250}, {"geluid": "stoom"}, {"schud": 3}, {"beeld": "raket#3", "ms": 120}, {"beeld": "raket#4", "ms": 120}, {"geluid": "schuiffluit_op"}, {"schuif": [0, -330], "ms": 1500}, {"wacht": 700}, {"beeld": "raket#5", "ms": 100}, {"geluid": "schuiffluit_neer"}, {"schuif": [0, 330], "ms": 2600}, {"geluid": "plof"}, {"deeltjes": "stof"}, {"beeld": "raket#6", "ms": 2200}, {"beeld": "raket#0", "ms": 100}]},
			{"id": "struik", "ding": "struik", "geluid": "ritsel",
				"doet": [{"schud": 2}, {"beeld": "struik#1", "ms": 800}, {"beeld": "struik#2", "ms": 130}, {"beeld": "struik#1", "ms": 600}, {"geluid": "piep"}, {"beeld": "struik#3", "ms": 700}, {"beeld": "struik#4", "ms": 200}, {"beeld": "struik#3", "ms": 300}, {"beeld": "struik#5", "ms": 900}, {"geluid": "giechel"}, {"beeld": "struik#6", "ms": 300}, {"schud": 2}, {"beeld": "struik#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_de_deur", "x": 56, "z": 36, "y": 0, "achter": ""},
			{"id": "bij_planeten", "x": 36, "z": 72, "y": 0, "achter": ""},
			{"id": "onder_kaart", "x": 76, "z": 20, "y": 0, "achter": ""},
			{"id": "achter_raket", "x": 91, "z": 50, "y": 0, "achter": "raket"},
			{"id": "bij_boeken", "x": 98, "z": 82, "y": 0, "achter": "boeken"},
			{"id": "bij_struik", "x": 79, "z": 110, "y": 0, "achter": "struik"}],
	}

static func _hoepel(n: int) -> Array:
	var uit := []
	for _i in n: for k in 4: uit.append({"beeld": "planeten#%d" % (24 + k), "ms": 110})
	return uit

func bouw() -> void:
	maat(270, 360, Vector2i(135, 150))
	_hemel()
	_dal()
	# --- de heuveltop: een bolle rand, daarachter het dal
	grond("gras/kort", 158)
	for i in _mt.size():
		var x := i / _nz + _x0
		var z := i % _nz + _z0
		var u := (x - z) * 2.0 - 30.0
		if x + z + o.y < 168.0 + u * u * 0.0021: _mt[i] = -1
	vlak(ovaal(60, 60, 43, 43).ruw(1.5), "gras/bos", {"rafel": 0.6})
	pad([[52, 88], [44, 105], [38, 122], [30, 144]], 16, "steen/plavei", {"rand": "gras/bos", "randbreed": 2.0, "rafel": 0.3})
	vlak(ovaal(60, 60, 40, 40), "eigen/terras")
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 120, {"op": ["gras"]})
	strooi(["klokje", "korenbloem"], overal(), 18, {"op": ["gras"], "groep": 3})
	strooi(["madelief"], overal(), 10, {"op": ["gras"], "groep": 3})
	# --- de toren
	zet("den", 5, 77, {"p": {"zaad": 5, "maat": 0.6}, "los": false})      # de voet staat op de heuvel, net buiten beeld
	zet("toren", TOREN.x, TOREN.y, {"los": false, "blok": [int(TOREN.x) - 21, int(TOREN.y) - 21, int(TOREN.x) + 21, int(TOREN.y) + 21]})
	ding("kijker", "kijker", TOREN.x, TOREN.y, 8, {"lus": false, "d": 60, "blok": false, "schaduw": false})
	ding("deur", "deur", TOREN.x, TOREN.y + 20, 7, {"lus": false, "y": 0, "d": 1, "blok": false, "schaduw": false})
	zet("deurlamp", TOREN.x + 13, TOREN.y + 20, {"y": 18, "d": 6, "blok": false, "los": false, "schaduw": false})
	ding("kaart", "rolkaart", TOREN.x + 20, TOREN.y - 1, 8, {"als": "kaart", "lus": false, "y": 4, "d": 8, "blok": false, "schaduw": false})
	zet("mat_ster", 34, 44, {"ver": true})
	ding("boeken", "boeken", 114, 85, 4, {"ms": 320})
	# --- links
	zet("voet", BOL.x, BOL.y)
	ding("planeten", "planeten", BOL.x, BOL.y, 28, {"ms": 260, "d": 1, "blok": false, "schaduw": false})
	dingen[-1]["beeld"] = dingen[-1]["beeld"].slice(0, 24)
	ding("sterrenbord", "sterrenbord", 28, 85)
	zet("lantaarn_laag", 62, 109)
	# --- rechts
	zet("lanceerplank", 104, 54)
	ding("raket", "raket", 104, 54, 7, {"lus": false, "y": 2, "d": 1})
	ding("struik", "ogenstruik", 76, 122, 7, {"als": "struik", "lus": false})
	# --- aan de hemel
	_plat("kip", "kip", 6, 6, 9, {"lus": false})
	_plat("maan", "maan", int(MAANPLEK.x), int(MAANPLEK.y), 6, {"lus": false})
	_plat("valster", "valster", 158, 34, 7, {"ms": 90})
	var val: Array = dingen[-1]["beeld"]
	dingen[-1]["beeld"] = [val[2], val[3], val[4], val[5]] + _keer(val[6], 60) + [val[0], val[1]]
	for i in 4:
		_plat("fonkel%d" % i, "fonkel", [118, 194, 262, 104][i], [14, 12, 92, 118][i], 3, {"als": "fonkel", "ms": [420, 510, 460, 560][i]})
		var f: Array = dingen[-1]["beeld"]
		dingen[-1]["beeld"] = [f[0], f[0], f[1], f[0], f[2], f[0]].slice(i % 2) + [f[0]]
	_plat("vuurtoren", "baken", 104, 146, 3, {"ms": 240})
	var bk: Array = dingen[-1]["beeld"]
	dingen[-1]["beeld"] = [bk[1], bk[2], bk[2], bk[1]] + _keer(bk[0], 12)
	# --- vooraan
	vooraan("gras_voor", 220, 370, {"zaad": 6, "breed": 26, "bloem": Palet.LILA[2]})

static func _keer(x, n: int) -> Array:
	var uit := []
	for _i in n: uit.append(x)
	return uit

func _plat(ding_id: String, naam: String, px: int, py: int, n: int, op: Dictionary) -> void:
	var q := voxel(px, py)
	op.merge({"ver": true, "schaduw": false})
	ding(ding_id, naam, q.x, q.y, n, op)

# ------------------------------------------------------------------ de hemel en het dal

static func _luchttrap() -> Array:
	var n: Array = Palet.LUCHT["nacht"]
	var a: Array = Palet.LUCHT["avond"]
	return [n[0], n[0].lerp(n[1], 0.6), n[1].lerp(n[2], 0.4), n[2], n[3], a[0].lerp(n[3], 0.3), a[1], a[2].lerp(a[1], 0.4), a[3].lerp(a[2], 0.4)]

func _hemel() -> void:
	lucht(_luchttrap(), 162)
	# de melkweg: een schuine baan van linksonder naar middenboven
	for y in 150:
		for x in b:
			var mid := 70.0 + (150 - y) * 0.72 + (Ruis.vlek(y, 3.0, 34.0, 5) - 0.5) * 20.0
			var d := absf(x - mid) / (26.0 + (Ruis.wolk(x, y, 15.0, 8) - 0.5) * 34.0)
			if d > 1.0: continue
			var sterk := 1.0 - d
			var kern := Ruis.wolk(x + 40.0, y, 11.0, 12)
			var t := 0.0
			if sterk > 0.12 and (x + y) % 2 == 0 or sterk > 0.3: t = 0.14
			if sterk > 0.45 and kern > 0.42: t = 0.26
			if sterk > 0.6 and kern > 0.56: t = 0.38
			if t > 0.0: punt(x, y, Palet.LILA[2] if kern > 0.5 else Palet.ROZE[2], t)
			if Ruis.punt(x, y, 77) < 0.035 * sterk: punt(x, y, Color("#E6DCE4"))
	for i in 120:
		var x := Ruis.heel(i, 3, 21) % b
		var y := int(pow(Ruis.punt(i, 4, 21), 1.3) * 140.0)
		if Rect2(4, 4, 90, 84).has_point(Vector2(x, y)) and i % 4: continue      # rust achter de kip
		if Vector2(x, y).distance_to(MAANPLEK) < 34.0: continue
		var k: Color = [Color("#FFF6D8"), Color("#DDE6FF"), Color("#FFE3D0")][i % 3]
		punt(x, y, k if i % 3 == 0 else [k, Palet.LILA[2], Palet.LILA[3]][i % 3])
		if i % 9 == 0: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: punt(x + d.x, y + d.y, Color("#7C73B5"))
	# een krans om de maan
	for y in range(-44, 45):
		for x in range(-44, 45):
			var d := Vector2(x, y).length()
			if d < 27.0 or d < 42.0 and (x + y) % 2 == 0: punt(int(MAANPLEK.x) + x, int(MAANPLEK.y) + y, Palet.LILA[1], 0.24 if d < 27.0 else 0.13)

func _dal() -> void:
	verte("bergen", 142, 46, {"nevel": 0.35, "nevelkleur": Palet.LILA[2], "zaad": 7, "schuif": 26})
	verte("zee/rustig", 160, 22, {"nevel": 0.25, "nevelkleur": Palet.LILA[2]})
	verte("heuvels/ver", 170, 26, { "zaad": 5, "schuif": 40})
	verte("heuvels/velden", 214, 56, {"zaad": 3, "schuif": 12})
	verte("huizen/toren", 188, 26, {"zaad": 5, "schuif": 96})
	_ruine(92, 170)
	verte("bos/den", 226, 28, {"zaad": 8, "schuif": 40})

## De ruine waar het pad heen gaat, als donker silhouet beneden op een heuvel.
func _ruine(px: int, voet: int) -> void:
	var q := [".r..................", ".rrr................", ".rr.................", ".b..................", "b.b.................", "aab.................", "aab..........b.b.b..", "aab..........aaaab..", "alb...b......alaab..", "aab..aab.....aaaab..", "aabbaaab.b...aaaab..", "aaaaaaabaab.baacab..", "aaccaaaaaab.aaaaab..", "aaccaaccaaabaaaaab..", "aaccaaccaaaaaaaaab.."]
	for y in q.size():
		for x in q[y].length():
			var k = {"a": Palet.LILA[4], "b": Palet.LILA[2], "c": Palet.GROT[5], "r": Palet.ROOD[1], "l": Palet.LICHT}.get(q[y][x])
			if k == null: continue
			punt(px + x, voet - q.size() + y, k)
			_laag[(voet - q.size() + y) * b + px + x] = VERTE

# ------------------------------------------------------------------ nacht

const GEWOON := Vector3(0.97, 0.95, 0.98)
const NACHT := Vector3(0.50, 0.57, 0.86)
## [x, y, straal, kracht, kleur]: waar licht valt, in pixels
const SCHIJN := [
	[150, 276, 170, 0.90, Vector3(0.94, 0.93, 0.99)],         # de maan op het terras
	[176, 116, 112, 0.84, Vector3(0.96, 0.95, 1.02)],         # en op de koepel
	[164, 208, 56, 1.0, Vector3(1.04, 0.93, 0.76)],          # de lamp bij de deur
	[228, 190, 50, 0.86, Vector3(0.98, 0.96, 0.98)],          # de kaart
	[51, 200, 78, 0.95, Vector3(1.04, 0.93, 0.78)],          # het zonnetje van het planetenmodel
	[53, 302, 78, 1.0, Vector3(1.04, 0.93, 0.76)]]           # de lantaarn bij het pad

var _helder := 0.0          ## zoveel licht krijgt een los ding altijd
var _schijn := 1.0          ## hoe sterk de lampen erop schijnen
var _helderkleur := GEWOON
var _wit := 0.0             ## 1 = lamplicht zonder geel, zodat blauw blauw blijft

func _avondkleur(c: int, x: int, y: int) -> int:
	if _gloei.is_empty(): super(c, x, y)                    # vult de lijst met kleuren die licht geven
	if _gloei.has(c): return c
	var uit := Art._donker(c, NACHT) + 0x080A1C
	if _helder > 0.0: uit = _meng(uit, _keerop(c, _helderkleur), _helder)
	for l: Array in SCHIJN:
		var a := Vector2(x - l[0], (y - l[1]) * 1.35).length() / float(l[2])
		if a >= 1.0: continue
		var v := minf(1.0, (1.0 - a) * 2.0) * 5.0
		var t := floorf(v)
		if v - t > 0.72 and (x + y) % 2 == 0: t += 1.0         # in trapjes, met een smal randje om en om
		if t > 0.0: uit = _meng(uit, _keerop(c, (l[4] as Vector3).lerp(Vector3(0.98, 0.97, 0.99), _wit)), t / 5.0 * float(l[3]) * _schijn)
	return _trap(uit)

## Rondt af op vaste trapjes: anders zijn er zoveel tinten dat er in de png (256 kleuren) banen van de lucht verkleuren.
static func _trap(c: int, n := 8) -> int:
	var h := n / 2
	return mini(255, ((c >> 16 & 255) + h) / n * n) << 16 | mini(255, ((c >> 8 & 255) + h) / n * n) << 8 | mini(255, ((c & 255) + h) / n * n)

static func _keerop(c: int, k: Vector3) -> int:
	return mini(255, int((c >> 16 & 255) * k.x)) << 16 | mini(255, int((c >> 8 & 255) * k.y)) << 8 | mini(255, int((c & 255) * k.z))

func maak_af() -> Image:
	super()
	for i in _kl.size():
		if _laag[i] == LUCHT:
			continue
		if _laag[i] == VERTE:
			if _gloei.is_empty(): _avondkleur(0, 0, 0)
			if not _gloei.has(_kl[i]): _kl[i] = Art._donker(_kl[i], Vector3(0.46, 0.50, 0.80)) + 0x10101E
		else: _kl[i] = _avondkleur(_kl[i], i % b, i / b)
		_kl[i] = _trap(_kl[i])
	# hoogstens 250 tinten; die van de lucht blijven zoals ze zijn
	var tel := {}
	var lucht_ := {}
	for i in _kl.size():
		tel[_kl[i]] = tel.get(_kl[i], 0) + 1
		if _laag[i] == LUCHT: lucht_[_kl[i]] = true
	var naar := _minder(tel, lucht_, 250)
	for i in _kl.size(): _kl[i] = naar[_kl[i]]
	return _naar_image()

## In een png van 256 kleuren verkleuren hele banen lucht als er te veel tinten zijn. Dit voegt eerst zelf tinten samen: een kleur
## gaat op in de dichtstbijzijnde die vaker voorkomt, net zo ruim als nodig is. `houd` = kleuren die blijven. Geeft {van: naar}.
static func _minder(tel: Dictionary, houd: Dictionary, hoogstens: int) -> Dictionary:
	var lijst: Array = tel.keys()
	lijst.sort_custom(func(a, c): return tel[a] > tel[c] if tel[a] != tel[c] else a < c)
	var grens := 30
	while true:
		var over := PackedInt32Array()
		var uit := {}
		for c: int in houd:
			if tel[c] < 3: continue
			over.append(c)
			uit[c] = c
		for c: int in lijst:
			if uit.has(c): continue
			var wie := -1
			var beste := grens
			for k in over:
				var dr := (c >> 16 & 255) - (k >> 16 & 255)
				var dg := (c >> 8 & 255) - (k >> 8 & 255)
				var db := (c & 255) - (k & 255)
				var d := 2 * dr * dr + 3 * dg * dg + db * db
				if d < beste:
					beste = d
					wie = k
			if wie < 0:
				if over.size() >= hoogstens: break
				over.append(c)
				wie = c
			uit[c] = wie
		if uit.size() == tel.size(): return uit
		grens = int(grens * 1.2) + 4
	return {}

static func _tel(img: Image, tel: Dictionary) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5: tel[Art.rgb(c)] = tel.get(Art.rgb(c), 0) + 1

static func _verkleur(img: Image, naar: Dictionary) -> Image:
	var uit := img.duplicate() as Image
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5: continue
			var k: int = naar[Art.rgb(c)]
			uit.set_pixel(x, y, Color8(k >> 16 & 255, k >> 8 & 255, k & 255))
	return uit

## Wat het spel los tekent moet ook in de nacht staan. Wat aan de hemel staat heeft zijn eigen kleuren al.
const HEMEL := ["kip", "maan", "valster", "fonkel", "vuurtoren"]

func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	var klaar := {}
	for d in dingen:
		if HEMEL.any(func(q): return str(d.id).begins_with(q)): continue
		var begin: String = str(d.plaat).split("#")[0]
		for n: String in platen.keys():
			if klaar.has(n) or n.split("#")[0] != begin: continue
			klaar[n] = true
			# [licht dat er altijd op valt, hoeveel het van de lampen krijgt, hoe wit dat lamplicht is]
			var l: Array = {"kijker": [0.55, 1.0, 0.0], "planeten": [0.5, 1.0, 0.8], "kaart": [0.88, 0.0, 0.0], "raket": [0.55, 1.0, 0.0],
				"deur": [0.72, 0.4, 0.8], "struik": [0.75, 0.2, 0.0]}.get(d.id, [0.2, 1.0, 0.0])
			_helder = l[0]
			_schijn = l[1]
			_wit = l[2]
			_helderkleur = Vector3(0.58, 0.76, 0.66) if d.id == "struik" and Jaar.nu == "" else GEWOON
			platen[n] = uitsnede(platen[n], pixel(d.x, d.z, d.y))
	_helder = 0.0
	_schijn = 1.0
	_wit = 0.0
	var tel := {}
	for n: String in platen: _tel(platen[n].img, tel)
	var naar := _minder(tel, {}, 250)
	for n: String in platen: platen[n] = Art.Plaat.new(_verkleur(platen[n].img, naar), platen[n].dx, platen[n].dy)
	if _voor != null:
		for y in h:
			for x in b:
				var c := _voor.get_pixel(x, y)
				if c.a < 0.5: continue
				var k := _avondkleur(Art.rgb(c), x, y)
				_voor.set_pixel(x, y, Color8(k >> 16 & 255, k >> 8 & 255, k & 255))
