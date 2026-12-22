# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Binnen in een holle boom: een ronde kamer. Rechts groeit een wenteltrap van elfenbankjes langs de wand omhoog naar het kijkgat,
## onder de trap staat een bed van bladeren, achterin de kast vol eikels, in het midden de lantaarn van de vuurvlieg.
## De kern kent alleen rechte muren; de ronde wand met zijn gaten teken ik hier zelf (_wand).
const Schors := preload("res://texturen/schors.gd")
const Licht := preload("res://texturen/licht.gd")
const Mijn := preload("res://plekken/holleboom/modellen.gd")

const M := 60.0                 ## het midden van de kamer, voxel (60, 60) = pixel (135, 258)
const R := 53.0
const DEUR := {"g": -31.0, "y": 0.0, "b": 15.0, "h": 30.0, "dik": 7.0}
const GAT := {"g": 46.0, "y": 53.0, "b": 17.0, "h": 21.0, "dik": 6.0}

func gegevens() -> Dictionary:
	return {
		"naam": "De holle boom", "gebied": "bos", "binnen": true, "geluid": "binnen", "avond": true,
		"vloer": _vloer(),
		"staan": {"speler": [55, 77, 0], "maatje": [86, 90, 3], "gast": [81, 63, 3], "gast2": [54, 46, 0]},
		"uitgangen": [{"id": "deur", "naar": "openplek", "vlak": [38, 130, 46, 74], "loop": [28, 58], "richting": "deur"}],
		"grapjes": [
			# "derde" en "derde_zin": bij elke derde tik in plaats van "doet" en "zin"; dan barst de kast open
			{"id": "kast", "ding": "kast", "geluid": "kraak", "zin": "Er zit hier niemand!", "derde_zin": "Die zijn allemaal van mij!",
				"doet": [{"schud": 1}, {"beeld": "kast#1", "ms": 600}, {"beeld": "kast#6", "ms": 450}, {"beeld": "kast#1", "ms": 350}, {"beeld": "kast#7", "ms": 160}, {"beeld": "kast#1", "ms": 500}, {"beeld": "kast#7", "ms": 200}, {"geluid": "klik"}, {"beeld": "kast#0", "ms": 100}, {"schud": 1}],
				"derde": [{"schud": 3}, {"beeld": "kast#2", "ms": 250}, {"geluid": "rommel"}, {"beeld": "kast#3", "ms": 220}, {"beeld": "kast#4", "ms": 420}, {"deeltjes": "kruimel"},
					{"geluid": "plop"}, {"beeld": "kast#5", "ms": 1800}, {"beeld": "kast#2", "ms": 300}, {"beeld": "kast#0", "ms": 100}]},
			{"id": "lamp", "ding": "vuurvlieg", "vlak": [127, 50, 44, 54], "geluid": "zoem", "zin": "Hup, even een rondje!",
				"doet": [{"beeld": "vuurvlieg#4", "ms": 170}, {"beeld": "vuurvlieg#5", "ms": 170}, {"beeld": "vuurvlieg#6", "ms": 170}, {"beeld": "vuurvlieg#7", "ms": 170}, {"beeld": "vuurvlieg#8", "ms": 170},
					{"beeld": "vuurvlieg#9", "ms": 170}, {"beeld": "vuurvlieg#0", "ms": 100}, {"deeltjes": "ster"}]},
			{"id": "bed", "ding": "bed", "geluid": "gaap", "zin": "Mijn deken is te kort.",
				"doet": [{"beeld": "bed#1", "ms": 450}, {"beeld": "bed#2", "ms": 250}, {"beeld": "bed#1", "ms": 250}, {"beeld": "bed#2", "ms": 250}, {"geluid": "ritsel"}, {"beeld": "bed#3", "ms": 900}, {"deeltjes": "blad"}, {"beeld": "bed#0", "ms": 100}]},
			{"id": "slak", "ding": "slak", "geluid": "plop",
				"doet": [{"beeld": "slak#1", "ms": 350}, {"geluid": "noot"}, {"beeld": "slak#2", "ms": 130}, {"beeld": "slak#3", "ms": 130}, {"geluid": "noot"}, {"beeld": "slak#4", "ms": 130}, {"beeld": "slak#5", "ms": 130},
					{"geluid": "noot"}, {"beeld": "slak#6", "ms": 130}, {"beeld": "slak#7", "ms": 130}, {"geluid": "plof"}, {"beeld": "slak#8", "ms": 260}, {"beeld": "slak#9", "ms": 900},
					{"beeld": "slak#10", "ms": 450}, {"beeld": "slak#11", "ms": 450}, {"beeld": "slak#0", "ms": 100}]},
			{"id": "kijkgat", "ding": "specht", "vlak": [224, 56, 46, 54], "geluid": "klop", "zin": "Klop, klop! Is er nog koek?",
				"doet": [{"beeld": "specht#1", "ms": 450}, {"beeld": "specht#2", "ms": 140}, {"geluid": "klop"}, {"beeld": "specht#3", "ms": 90}, {"beeld": "specht#2", "ms": 140}, {"geluid": "klop"}, {"beeld": "specht#3", "ms": 90},
					{"beeld": "specht#1", "ms": 900}, {"beeld": "specht#0", "ms": 100}]},
			{"id": "mat", "ding": "mat", "geluid": "nies", "zin": "Hatsjoe! Veeg je voeten!",
				"doet": [{"beeld": "mat#3", "ms": 350}, {"deeltjes": "stof"}, {"beeld": "mat#1", "ms": 150}, {"beeld": "mat#2", "ms": 100}, {"schuif": [12, 6], "ms": 350}, {"beeld": "mat#1", "ms": 200}, {"beeld": "mat#2", "ms": 100},
					{"schuif": [-12, -6], "ms": 350}, {"beeld": "mat#0", "ms": 100}]},
			{"id": "portret", "ding": "portret", "geluid": "piep",
				"doet": [{"beeld": "portret#1", "ms": 350}, {"beeld": "portret#0", "ms": 350}, {"geluid": "knaag"}, {"beeld": "portret#2", "ms": 260}, {"beeld": "portret#3", "ms": 260}, {"beeld": "portret#2", "ms": 260}, {"beeld": "portret#3", "ms": 260}, {"deeltjes": "kruimel", "aantal": 5}, {"beeld": "portret#4", "ms": 1200}, {"beeld": "portret#0", "ms": 100}]},
			{"id": "kruk", "ding": "kruk", "geluid": "boing",
				"doet": [{"beeld": "kruk#1", "ms": 200}, {"beeld": "kruk#2", "ms": 60}, {"hop": 18}, {"beeld": "kruk#1", "ms": 130}, {"deeltjes": "stof"}, {"beeld": "kruk#2", "ms": 500}, {"beeld": "kruk#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_bed", "x": 84, "z": 40, "y": 0, "achter": "bed"},
			{"id": "onder_trap", "x": 42, "z": 24, "y": 0, "achter": ""},
			{"id": "bij_mand", "x": 96, "z": 68, "y": 0, "achter": ""},
			{"id": "bij_tafel", "x": 44, "z": 80, "y": 0, "achter": ""},
			{"id": "voor_kast", "x": 43, "z": 45, "y": 0, "achter": ""}],
	}

## De loopvloer: een cirkel, 8 voxels binnen de wand.
static func _vloer() -> Array:
	var uit: Array = []
	for i in 16:
		var h := TAU * i / 16.0
		uit.append([roundi(M + cos(h) * (R - 8.0)), roundi(M + sin(h) * (R - 8.0))])
	return uit

func bouw() -> void:
	maat(270, 360, Vector2i(135, 138))
	# --- wat je door de deur en het kijkgat ziet
	lucht("dag", 150)
	wolk(236, 92, 30, 3)
	verte("bos", 126, 26, {"zaad": 3, "nevel": 0.3})
	verte("bos/dichtbij", 190, 84, {"zaad": 5, "schuif": 66})
	verte("veld/bloemen", 206, 34, {"zaad": 2})
	# --- de vloer: jaarringen, met een kleed van mos
	grond("eigen/ringen", 150)
	_elke(overal(), 0.0, func(i: int, _a: float, x: int, z: int) -> void:
		if x + z < 2.0 * M and Vector2(x - M, z - M).length() > R + 1.0: _mt[i] = -1)
	vlak(ovaal(62, 63, 27, 25).ruw(2.6, 9.0, 4), "mos", {"rand": "mos/klaver", "randbreed": 2.0, "rafel": 0.5})
	strooi(["klaver"], ovaal(62, 63, 25, 23), 12, {"op": ["mos"]})
	strooi(["noot", "noot_om"], ovaal(34, 40, 7, 9), 3, {"op": ["eigen"], "zaad": 9})
	strooi(["loof_o", "loof_y"], ovaal(92, 42, 12, 16), 9, {"op": ["eigen"]})
	na_grond(_wand)
	# --- de trap langs de wand
	zet("trap", M, M, {"ver": true})
	# --- aan de wand
	var q := _aan_wand(-34.0, R)
	ding("portret", "portret", q.x, q.y, 5, {"ver": true, "y": 48, "lus": false})
	q = _aan_wand(-50.0, R - 1.0)
	ding("boombordje", "boombordje", q.x, q.y, 1, {"ver": true, "y": 19})
	q = _aan_wand(-6.5, R - 4.0)
	ding("kast", "kast", q.x, q.y, 8, {"ver": true, "lus": false})
	q = _aan_wand(GAT.g + 3.0, R)
	ding("specht", "specht", q.x, q.y, 4, {"ver": true, "lus": false, "y": GAT.y + 4})
	q = Mijn.rond(Mijn.trede_graad(Mijn.SLAK_TREE), R - 6.0)
	ding("slak", "slak", M + q.x, M + q.y, 12, {"ver": true, "lus": false, "y": Mijn.trede_hoog(Mijn.SLAK_TREE) + 1})
	# --- op de vloer
	ding("mat", "mat", 28, 53, 4, {"lus": false, "blok": false, "d": -12})
	ding("bed", "bed", 71, 31, 4, {"lus": false})
	ding("snurkblad", "snurkblad", 74, 30, 6, {"y": 17, "d": 6, "ms": 300, "blok": false, "schaduw": false})
	zet("tafel_stam", 55, 101)
	ding("damp", "damp", 53, 99, 4, {"y": 19, "d": 3, "ms": 320, "blok": false})
	ding("kruk", "kruk", 24, 79, 3, {"lus": false})
	zet("eikelmand", 104, 57)
	# --- de lantaarn
	ding("lamp", "lamp", 41, 34, 1, {"y": 60, "blok": false, "schaduw": false, "p": {"touw": 64}})
	beeldje("lamp@avond", "lamp", {"touw": 64})
	dingen[-1]["avond"] = "lamp@avond"
	ding("vuurvlieg", "vuurvlieg", 41, 34, 10, {"y": 60, "d": 1, "ms": 170, "lus": false, "blok": false})
	dingen[-1].merge({"beeld": ["vuurvlieg#0", "vuurvlieg#1", "vuurvlieg#2", "vuurvlieg#3"], "lus": true}, true)
	# --- licht: zon door het kijkgat, een plas licht bij de deur en rond de lamp
	Licht.schijn(self, 41, 34, 58, {"y": 67.0, "sterk": 0.34})
	if not avond:
		Licht.stralen(self, 262, 66, {"hoek": 1.02, "open": 0.34, "aantal": 3, "lang": 250, "sterk": 0.26, "over": false})
		Licht.schijn(self, 33, 57, 34, {"sterk": 0.40, "kleur": Licht.WARM})
	ding("stofjes", "stofjes", M, M, 4, {"ver": true, "y": 0, "ms": 420})
	dingen[-1]["x"] = 48
	dingen[-1]["z"] = 23
	dingen[-1]["y"] = 52
	# --- vooraan: de rand van de stam, mos en varens
	vooraan("rand", 135, 258)
	vooraan("varen", 16, 342, {"zaad": 2})
	vooraan("varen", 252, 344, {"zaad": 5})
	vooraan("paddenstoel", 232, 356, {"maat": 0.7})
	vooraan("paddenstoel", 246, 362, {"maat": 0.5})
	# --- 's avonds
	lichtje(41, 34, 62, 205)
	lichtje(56, 56, 0, 165)
	if not avond: _avondplaten(["portret", "kast", "boombordje", "slak", "mat", "kruk", "bed"])

## Losse dingen die stilstaan krijgen ook een plaat met het lamplicht erop; anders zijn ze 's avonds blauw in een warme kamer.
func _avondplaten(ids: Array) -> void:
	for d: Dictionary in dingen:
		if not d.id in ids: continue
		var n: String = d.id + "@avond"
		platen[n] = uitsnede(platen[d.beeld[0]], pixel(d.x, d.z, d.y))
		d["avond"] = n

func _aan_wand(graad: float, r: float) -> Vector2:
	return Mijn.rond(graad, r) + Vector2(M, M)

# ------------------------------------------------------------------ de ronde wand

func _binnen(g: Dictionary, a: float, y: float, groei := 0.0) -> bool:
	var u: float = (a - deg_to_rad(g.g) * R) / (g.b / 2.0 + groei)
	var h0: float = g.y - (groei if g.y > 0.0 else 0.0)
	var h: float = g.h + groei * (2.0 if g.y > 0.0 else 1.0)
	var v: float = (y - h0) / h
	if v < 0.0 or v >= 1.0 or absf(u) >= 1.4: return false
	var bibber := (Ruis.vlek(a + 90.0, y, 5.0, 21) - 0.5) * 0.16
	if g.y > 0.0: return Vector2(u, (v - 0.5) * 2.0).length() < 1.0 + bibber
	# een spleet: onderaan breed, bovenaan een scheve punt
	return Vector2(u * (1.0 if v < 0.45 else 1.0) + 0.10 * sin(v * 3.0), maxf(0.0, v - 0.38) / 0.62).length() < 1.0 + bibber

## Elke kolom pixels raakt de wand op een vaste hoek; daar loopt hij recht omhoog. Achter een gat kijken we `dik` voxels de stam in.
func _wand() -> void:
	var gaten := [DEUR, GAT]
	for px in b:
		var u := (px - o.x + 0.5) / 2.0
		var s := sqrt(2.0 * R * R - u * u)
		var voet := roundi(o.y + 2.0 * M - s)
		var t := asin(u / (sqrt(2.0) * R))
		var a := t * R
		for py in range(0, voet):
			var i := py * b + px
			var yp := voet - 1 - py
			var y := yp / 2.0
			var klaar := false
			for g: Dictionary in gaten:
				if _binnen(g, a, y):
					var d := 0.0
					var a2 := a
					var y2 := y
					while d < g.dik:
						d += 0.5
						var r2 := R + d
						a2 = asin(u / (sqrt(2.0) * r2)) * R
						y2 = (2.0 * M - (py - o.y) - sqrt(2.0 * r2 * r2 - u * u)) / 2.0
						if not _binnen(g, a2, y2): break
					if d < g.dik:
						var dorpel: bool = y2 < g.y + 0.6 or (g.y > 0.0 and _binnen(g, a2, y2 + 2.5))
						var k: Color = Palet.HOUT[1] if dorpel else (Palet.HOUT[2] if a2 < deg_to_rad(g.g) * R else Palet.HOUT[4])
						if int(d) % 3 == 2: k = k.lerp(Palet.HOUT[4], 0.3)
						_kl[i] = Art.rgb(k)
						_laag[i] = MUUR
					elif avond and _laag[i] != LUCHT:
						# buiten is het nacht: het lamplicht binnen komt daar niet
						_kl[i] = Art._donker(_kl[i], AVONDTINT) + 0x0A0818
						_laag[i] = LUCHT
					klaar = true
					break
			if klaar: continue
			_kl[i] = _wandkleur(px, py, a, y, yp, t, gaten)
			_laag[i] = MUUR

func _wandkleur(px: int, py: int, a: float, y: float, yp: int, t: float, gaten: Array) -> int:
	for g: Dictionary in gaten:
		if _binnen(g, a, y, 2.6):
			# de rand van het gat: een dikke lip, zoals een boom een wond dichtmaakt
			if not _binnen(g, a, y, 1.9): return Art.rgb(Palet.HOUT[5])
			return Art.rgb(Palet.HOUT[1] if _binnen(g, a, y, 1.1) else Palet.HOUT[2])
	var c := Art.rgb(Schors.kleur(Vector2i(floori(a), floori(y)), Vector2i(floori(a * 2.83), yp), 5, ""))
	# brede ribben in het hout: naar rechts gekeerd vangt licht, naar links is schaduw, en ertussen een donkere groef
	var w := a + 200.0 + 3.0 * sin(y * 0.07)
	var rib := Ruis.vlek(w, y * 0.10, 11.0, 31)
	var l := Ruis.vlek(w + 2.0, y * 0.10, 11.0, 31) - rib
	var f := Vector3(0.93, 0.89, 0.88)
	if rib < 0.20: f *= Vector3(0.74, 0.70, 0.76)
	elif rib < 0.27: f *= Vector3(0.85, 0.82, 0.86)
	elif l > 0.05: f *= 0.89
	elif l < -0.05: c = Art._licht(c, 0.12)
	# de hele wand: links vangt hij licht, rechts wordt hij paars
	var kant := t + (0.05 if (px + py) % 2 else 0.0)
	if kant > 0.62: f *= Vector3(0.82, 0.79, 0.89)
	elif kant > 0.22: f *= Vector3(0.88, 0.86, 0.93)
	elif kant > -0.30: f *= Vector3(0.94, 0.92, 0.96)
	# naar boven steeds donkerder: de stam is hol tot in de top. De schaduw volgt de nerf
	var hoog := py + (3 if (px + py) % 2 else 0) + int(18.0 * (Ruis.wolk(a * 2.83 + 500.0, 0, 34.0, 8) - 0.5)) + int(5.0 * Ruis.punt(floori(a * 1.1), 0, 8)) + int(12.0 * (rib - 0.5))
	for q: Array in [[70, Vector3(0.92, 0.90, 0.94)], [46, Vector3(0.88, 0.85, 0.92)], [26, Vector3(0.84, 0.81, 0.91)], [10, Vector3(0.82, 0.80, 0.91)]]:
		if hoog < q[0]: f *= q[1]
	# schaduw van de treden op de wand
	for k in Mijn.TREDEN:
		var da := a - deg_to_rad(Mijn.trede_graad(k)) * R + 2.0
		var dy := Mijn.trede_hoog(k) - y
		if absf(da) < 6.8 and dy > 0.0 and dy < 9.0 - absf(da) * 0.8:
			f *= Vector3(0.78, 0.76, 0.86)
			break
	if yp < 3: f *= Vector3(0.66, 0.62, 0.70)
	elif yp < 7: f *= Vector3(0.86, 0.84, 0.90)
	return Art._donker(c, f)
