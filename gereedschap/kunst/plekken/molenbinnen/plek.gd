# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De molen binnen. Een achtkante toren van binnen: links een schuine wand met het grote rad, in het midden een platte wand met de
## open deur en een rond raam, rechts een schuine wand met de takel en de ladder naar de vliering. Door het luik valt een baan licht.
##
## Voor het verhaal (tmp/plan/aflevering1.json) heten vier dingen precies zo:
##   takel      "takel_hoog" (er hangt een zak meel, de zwengel is weg) of "takel_leeg" (alleen de haak, en de zwengel zit erop)
##   raderen    "raderen_stil" is de gewone stand (de wind is weg); "raderen_draait" met lus = 9 beeldjes, als de wind terug is
##   wiek       door het ronde raam: "wiek_stil" of "wiek_draait" met lus, samen met de raderen
##   radenbord  het bordje om te lezen
## Een grapje met "derde" doet bij elke derde tik die stappen in plaats van "doet" (en zegt dan "derde_zin").

const HOEK := 22                 ## de platte wand loopt waar x + z = HOEK
const DEUR := Rect2i(139, 94, 34, 54)
const RAAM := Vector2i(156, 50)  ## het midden van het ronde raam
const RAAM_R := 25
const VOET := 30                 ## zoveel voxels hoog is de witte onderkant
const BALK := 5
const LUIK := [230, 268, 68]     ## de lichtbaan begint hier: links, rechts, rij
const PLAS := [128, 258, 68, 28] ## en eindigt in deze plas: midden, straal opzij, straal omlaag

func gegevens() -> Dictionary:
	return {
		"naam": "In de molen", "gebied": "heuvels", "binnen": true, "geluid": "molen", "avond": true,
		# niet achter de maalstenen langs: daar zou een dier verdwijnen
		"vloer": [[15, 17], [19, 11], [64, 11], [143, 87], [81, 149], [9, 77], [25, 75], [34, 58], [34, 29], [23, 21]],
		"staan": {"speler": [73, 97, 0], "maatje": [104, 98, 3], "gast": [73, 50, 3]},
		"uitgangen": [{"id": "deur", "naar": "molen", "vlak": [134, 90, 44, 70], "loop": [19, 14], "richting": "deur"}],
		"grapjes": [
			# er is geen wind: het rad komt een tand vooruit en valt weer terug. De derde tik geeft een muis een rondje in het reuzenrad
			{"id": "raderen", "ding": "raderen", "vlak": [24, 20, 112, 128], "geluid": "krak",
				"doet": [{"schud": 1}, {"beeld": "raderen_draait#1", "ms": 260}, {"beeld": "raderen_draait#2", "ms": 260}, {"geluid": "knars"}, {"beeld": "raderen_draait#3", "ms": 500}, {"deeltjes": "stof"},
					{"beeld": "raderen_draait#2", "ms": 160}, {"beeld": "raderen_draait#1", "ms": 160}, {"beeld": "raderen_stil", "ms": 100}],
				"derde_zin": "Nog een keer! Nog een keer!",
				"derde": [{"geluid": "raderen"}, {"beeld": "raderen_rit#0", "ms": 420}] + _rit() + [{"geluid": "giechel"}, {"deeltjes": "hart"}, {"beeld": "raderen_stil", "ms": 100}]},
			# de molen heeft de hik
			{"id": "steenbak", "ding": "steenbak", "geluid": "hik",
				"doet": [{"beeld": "steenbak#1", "ms": 200}, {"hop": 3}, {"geluid": "poef"}, {"beeld": "steenbak#2", "ms": 200}, {"beeld": "steenbak#3", "ms": 260}, {"beeld": "steenbak#4", "ms": 300}, {"beeld": "steenbak#0", "ms": 700},
					{"geluid": "hik"}, {"beeld": "steenbak#1", "ms": 200}, {"hop": 5}, {"beeld": "steenbak#2", "ms": 200}, {"beeld": "steenbak#3", "ms": 260}, {"beeld": "steenbak#4", "ms": 300}, {"beeld": "steenbak#0", "ms": 100}]},
			# een witte uil? Welnee, dat is meel
			{"id": "uil", "ding": "uil", "geluid": "snurk", "zin": "Zo! Nu ben ik weer schoon.",
				"doet": [{"beeld": "uil#2", "ms": 450}, {"beeld": "uil#3", "ms": 400}, {"geluid": "vleugels"}, {"beeld": "uil#4", "ms": 110}, {"beeld": "uil#5", "ms": 110}, {"beeld": "uil#4", "ms": 110}, {"beeld": "uil#5", "ms": 110}, {"beeld": "uil#4", "ms": 110}, {"beeld": "uil#5", "ms": 160},
					{"beeld": "uil#6", "ms": 1500}, {"geluid": "poef"}, {"beeld": "uil#7", "ms": 700}, {"beeld": "uil#3", "ms": 600}, {"geluid": "zucht"}, {"beeld": "uil#0", "ms": 100}]},
			# wie slaapt er in die klompen?
			{"id": "klompen", "ding": "klompen", "geluid": "klop", "zin": "Stil toch! Wij slapen nog.",
				"doet": [{"schud": 1}, {"beeld": "klompen#2", "ms": 500}, {"geluid": "piepmuis"}, {"beeld": "klompen#3", "ms": 600}, {"beeld": "klompen#4", "ms": 1100}, {"geluid": "plof"}, {"beeld": "klompen#5", "ms": 900}, {"geluid": "snurk"}, {"beeld": "klompen#0", "ms": 100}]},
			# een kaas komt van de ladder, tree voor tree
			{"id": "ladder", "ding": "ladder", "vlak": [230, 88, 40, 118], "geluid": "bonk",
				"doet": [{"beeld": "ladder#1", "ms": 200}, {"beeld": "ladder#2", "ms": 150}, {"geluid": "bonk"}, {"beeld": "ladder#3", "ms": 170}, {"beeld": "ladder#4", "ms": 150}, {"geluid": "bonk"}, {"beeld": "ladder#5", "ms": 170}, {"beeld": "ladder#6", "ms": 150}, {"geluid": "bonk"}, {"beeld": "ladder#7", "ms": 160}, {"geluid": "plof"}, {"beeld": "ladder#8", "ms": 600}, {"geluid": "piepmuis"}, {"beeld": "ladder#9", "ms": 1300}, {"deeltjes": "hart"}, {"beeld": "ladder#0", "ms": 100}]},
			# een zak meel die er geen zin in heeft
			{"id": "zak", "ding": "zak", "geluid": "oei", "zin": "Nee! Ik word geen koek.",
				"doet": [{"beeld": "zak#1", "ms": 600}, {"beeld": "zak#4", "ms": 200}, {"geluid": "hoeven"}, {"beeld": "zak#2", "ms": 1}, {"schuif": [-7, 1], "ms": 170}, {"beeld": "zak#3", "ms": 1}, {"schuif": [-7, 1], "ms": 170}, {"beeld": "zak#2", "ms": 1}, {"schuif": [-7, 1], "ms": 170}, {"beeld": "zak#3", "ms": 1}, {"schuif": [-7, 1], "ms": 170}, {"beeld": "zak#4", "ms": 700},
					{"beeld": "zak#1", "ms": 500}, {"beeld": "zak#2", "ms": 1}, {"schuif": [14, -2], "ms": 220}, {"beeld": "zak#3", "ms": 1}, {"schuif": [14, -2], "ms": 220}, {"geluid": "plof"}, {"beeld": "zak#0", "ms": 100}, {"deeltjes": "stof"}]}],
		"verstop": [
			{"id": "achter_zak", "x": 104, "z": 76, "y": 0, "achter": "zak"},
			{"id": "onder_ladder", "x": 59, "z": 17, "y": 0, "achter": ""},
			{"id": "bij_steen", "x": 40, "z": 42, "y": 0, "achter": ""},
			{"id": "bij_koren", "x": 56, "z": 108, "y": 0, "achter": "schoof"},
			{"id": "bij_deur", "x": 27, "z": 17, "y": 0, "achter": ""}],
	}

static func _rit() -> Array:
	var uit: Array = []
	for i in range(1, 9): uit.append({"beeld": "raderen_rit#%d" % i, "ms": 150 if i != 4 else 260})
	return uit

func bouw() -> void:
	maat(270, 360, Vector2i(150, 126))
	# --- buiten: alleen te zien door de deur en het ronde raam
	lucht("dag", 132, {"wolken": 0})
	wolk(148, 58, 30, 4)
	verte("heuvels/ver", 120, 22, {"zaad": 6, "nevel": 0.2})
	verte("heuvels/velden", 132, 20, {"zaad": 3})
	verte("veld/bloemen", 154, 26, {"zaad": 2})
	for y in range(126, 154):
		var breed := 1.5 + (y - 126) * 0.42
		var hart := 157.0 + 5.0 * sin((y - 126) * 0.16)
		for x in range(int(hart - breed), int(hart + breed) + 1): punt(x, y, Palet.ZAND[1] if Ruis.punt(x, y, 3) > 0.16 else Palet.ZAND[2])
	var buiten := _kl.duplicate()
	var laag := _laag.duplicate()
	# --- de kamer
	kamer("pleister", "eigen/vloer")
	na_grond(_teken_wanden.bind(buiten, laag))
	na_grond(_teken_meel)
	if not avond: na_grond(_teken_licht)
	# --- het werk van de molen
	_stand("steenbak", "steenbak", 17, 44, "steenbak#0", {}, {"d": -0.5, "blok": [4, 31, 31, 57]})
	blok.append([11, 57, 24, 73])
	for i in range(1, 5): beeldje("steenbak#%d" % i, "steenbak", {"beeld": i})
	_stand("raderen", "raderen", 17, 44, "raderen_stil", {}, {"blok": false, "schaduw": false})
	for i in 9:
		beeldje("raderen_draait#%d" % i, "raderen", {"beeld": i})
		beeldje("raderen_rit#%d" % i, "raderen", {"rit": i})
	_stand("wiek", "wiek", 3, 0, "wiek_stil", {"r": RAAM_R - 3}, {"ver": true, "y": (o.y + 3 - RAAM.y) / 2.0})
	for i in 9: beeldje("wiek_draait#%d" % i, "wiek", {"r": RAAM_R - 3, "beeld": i})
	ding("radenbord", "radenbord", 0, 54, 1, {"ver": true, "y": 16})
	_stand("takel", "takel", 41, 1, "takel_hoog", {"zak": true}, {"ver": true})
	beeldje("takel_leeg", "takel", {"zak": false})
	# --- wie hier woont
	ding("uil", "uil", 0, 1, 2, {"ver": true, "y": 27.5, "ms": 1100})
	for i in range(2, 8): beeldje("uil#%d" % i, "uil", {"beeld": i})
	zet("deurblad", 17, 5, {"blok": false, "p": {"breed": 10}})
	zet("lantaarn_haak", 7, 15, {"ver": true, "y": 16})
	ding("klompen", "klompen", 38, 9, 2, {"ms": 900})
	for i in range(2, 6): beeldje("klompen#%d" % i, "klompen", {"beeld": i})
	zet("vliering", 55, 1, {"blok": [55, 1, 67, 12], "schaduw": false})
	ding("ladder", "kaas", 55, 1, 10, {"lus": false, "als": "ladder", "blok": false, "schaduw": false, "d": 1})
	# --- vooraan
	ding("zak", "zak", 119, 78, 5, {"lus": false})
	zet("zak", 108, 57)
	ding("schoof", "schoof", 66, 122, 1, {"p": {"zaad": 1}})
	vooraan("schoof", 10, 374, {"zaad": 5, "hoog": 30, "dik": 1.25})
	ding("stofjes", "stofjes", -96.5, -21.5, 8, {"y": 0, "d": 900, "ms": 420, "blok": false, "schaduw": false, "p": {"breed": 270, "hoog": 258, "baan": [110, 266, 50, 200]}})
	# --- 's avonds: de lantaarn, en licht door het luik
	lichtje(7, 19, 24, 190)         # groot: het lamplicht haalt ook het rad, de klompen en de vloer
	lichtje(61, 6, 58, 84)
	if not avond:
		for id_ in ["takel", "radenbord", "raderen", "steenbak"]: _ook_avond(id_)      # niet wat steeds beweegt: de andere beeldjes hebben geen avondplaat

## Deze dingen staan in het lamplicht: geef ze een eigen plaat voor 's avonds, dan steken ze niet blauw af.
func _ook_avond(id_: String) -> void:
	for d in dingen:
		if d.id != id_: continue
		platen[id_ + "@avond"] = uitsnede(platen[d.beeld[0]], pixel(d.x, d.z, d.y))
		d["avond"] = id_ + "@avond"

## Een ding met een eigen naam voor hoe het erbij staat ("takel_hoog"), zoals het verhaal het straks omzet.
func _stand(id_: String, model: String, x: float, z: float, plaat: String, p: Dictionary, op: Dictionary) -> void:
	beeldje(plaat, model, p)
	dingen.append({"id": id_, "plaat": plaat, "x": x, "z": z, "y": op.get("y", 0), "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": [plaat], "ms": op.get("ms", 150), "lus": false})
	_schaduw_en_blok(model, x, z, op, p)

# ------------------------------------------------------------------ de drie wanden

## Welke wand (0 links, 1 plat, 2 rechts), hoe ver erlangs en hoe hoog (voxels). De wanden lopen naar boven naar elkaar toe.
func _wand(px: int, py: int) -> Vector3:
	var v0 := maxf(0.0, (o.y + HOEK - py) / 2.0)
	var l := o.x - HOEK * 2 + v0 * 0.13
	var r := o.x + HOEK * 2 - v0 * 0.13
	var voet := o.y + HOEK
	if px < l: return Vector3(0, (l - px) / 2.0, (voet + (l - px) / 2.0 - py) / 2.0)
	if px >= r: return Vector3(2, (px - r) / 2.0, (voet + (px - r) / 2.0 - py) / 2.0)
	return Vector3(1, (px - l) / 2.0, (voet - py) / 2.0)

func _teken_wanden(buiten: PackedInt32Array, laag: PackedByteArray) -> void:
	var kalk: Dictionary = _stoffen[_stof("eigen/kalk")]
	var hout: Dictionary = _stoffen[_stof("eigen/wand")]
	var tint := [Vector3(0.99, 0.98, 0.98), Vector3(0.93, 0.92, 0.95), Vector3(0.86, 0.85, 0.92)]
	var h2 := Palet.HOUT
	for py in h:
		for px in b:
			var w := _wand(px, py)
			if w.z <= 0.0: continue
			var i := py * b + px
			var kant := int(w.x)
			var a := w.y
			var v := w.z
			var dak := 1.0 if py > 46 else (0.95 if py > 30 else (0.89 if py > 14 else 0.83))
			# de gaten
			if kant == 1:
				var gat_ := _deur_of_raam(px, py)
				if gat_ == 1:
					# buiten schijnt de lantaarn niet: daar kleurt de avond hier al, zonder lamplicht
					var los := avond and laag[i] != LUCHT
					_kl[i] = Art._donker(buiten[i], AVONDTINT) + 0x0A0818 if los else buiten[i]
					_laag[i] = LUCHT if los else laag[i]
					continue
				if gat_ > 1:
					_kl[i] = Art._donker(Art.rgb([h2[3], h2[1], h2[5], Palet.STEEN[1]][gat_ - 2]), tint[1])
					_laag[i] = MUUR
					continue
			var c: int
			var p := Vector2i(int(a) + kant * 200, int(v))
			var q := Vector2i(int(a * 2.0) + kant * 400, int(v * 2.0))
			if v < VOET:
				c = _kleur(kalk, p, q)
				if v < 2.5: c = Art.rgb(Palet.ROOD[2]) if v < 1.5 else Art.rgb(Palet.ROOD[1])
				elif v > VOET - 1.6: c = Art._donker(c, 0.86)
			elif v < VOET + BALK:
				c = Art.rgb(h2[3])
				if v > VOET + BALK - 1.0: c = Art.rgb(h2[1])
				elif v < VOET + 0.6: c = Art.rgb(h2[5])
			else: c = _kleur(hout, p, q)
			c = Art._donker(c, tint[kant] * dak)
			_kl[i] = c
			_laag[i] = MUUR
	# de stijlen in de hoeken, dik en schuin
	for zij in 2:
		for py in range(0, o.y + HOEK + 3):
			var v0 := (o.y + HOEK - py) / 2.0
			var x0 := o.x + (-1 if zij == 0 else 1) * (HOEK * 2 - roundi(maxf(0.0, v0) * 0.13))
			for dx in range(-4, 4):
				var k: Color = h2[3] if dx < 0 else h2[4]
				if zij == 1: k = h2[2] if dx < 0 else h2[4]
				if dx == -4 or dx == 3: k = h2[5]
				if py % 23 == 0 and dx in [-2, 1]: k = Palet.STEEN[4]
				punt(x0 + dx, py, Color(k.r * 0.97, k.g * 0.95, k.b * 0.97))
				if x0 + dx >= 0: _laag[py * b + x0 + dx] = MUUR

## 0 muur, 1 open, 2 lijst, 3 lichte rand, 4 donkere rand, 5 dorpel.
func _deur_of_raam(px: int, py: int) -> int:
	var d := Vector2(px - RAAM.x, py - RAAM.y).length()
	if d < RAAM_R - 3.0: return 1
	if d < RAAM_R: return 3 if py > RAAM.y + 9 else (2 if d < RAAM_R - 1.0 else 4)
	if DEUR.grow(3).has_point(Vector2i(px, py)) and py < DEUR.end.y:
		if not DEUR.has_point(Vector2i(px, py)): return 4 if not DEUR.grow(2).has_point(Vector2i(px, py)) else (3 if py < DEUR.position.y else 2)
		return 5 if py >= DEUR.end.y - 3 else 1
	return 0

## De baan licht door het luik van de vliering, met een plas licht op de vloer waar iedereen staat.
func _teken_licht() -> void:
	var warm := Palet.LICHT.lerp(Color.WHITE, 0.35)
	for py in range(LUIK[2], h):
		var f := float(py - LUIK[2]) / (PLAS[1] - LUIK[2])
		var l := lerpf(LUIK[0], PLAS[0] - PLAS[2], f)
		var r := lerpf(LUIK[1], PLAS[0] + PLAS[2], f)
		for px in b:
			var i := py * b + px
			if _laag[i] <= VERTE: continue
			var rond := Vector2((px - PLAS[0]) / float(PLAS[2]), (py - PLAS[1]) / float(PLAS[3])).length()
			if _laag[i] == GROND:
				if rond < 1.0: punt(px, py, warm, 0.42 if rond < 0.86 or (px + py) % 2 else 0.24)
				elif rond < 1.12 and (px + py) % 2: punt(px, py, warm, 0.16)
			if f > 1.0 or rond < 1.0 or px < l or px > r: continue
			var u := (px - l) / (r - l)
			var streep := 0.32 if u > 0.12 and u < 0.40 or u > 0.52 and u < 0.86 else 0.17
			if (u < 0.05 or u > 0.95) and (px + py) % 2: continue
			punt(px, py, warm, streep * (1.0 - 0.35 * f))

## Gemorst meel voor de open zak, en pootjes van daar naar de klompen: daar slaapt dus iemand.
func _teken_meel() -> void:
	for q in [[52, 221, 17, 5], [74, 215, 9, 3], [39, 214, 8, 3]]:
		for y in range(-q[3], q[3] + 1):
			for x in range(-q[2], q[2] + 1):
				var d := Vector2(x / float(q[2]), y / float(q[3])).length() + (Ruis.punt(q[0] + x >> 1, q[1] + y, 8) - 0.5) * 0.5
				if d < 1.0: punt(q[0] + x, q[1] + y, Palet.WITHOUT[0], 0.85 if d < 0.7 else 0.5)
	var weg := [[84, 222], [101, 221], [118, 217], [134, 211], [149, 205], [163, 199], [175, 193]]
	for i in weg.size():
		for kant in 2:
			var x: int = weg[i][0] + kant * 5
			var y: int = weg[i][1] + (4 if kant else 0) - (1 if kant else 0)
			for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, -1), Vector2i(3, 0)]: punt(x + d.x, y + d.y, Palet.WITHOUT[0], 0.85 - i * 0.06)
