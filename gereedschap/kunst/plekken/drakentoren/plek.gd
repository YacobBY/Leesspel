# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De toren van de draak: boven in de halve toren van het oude kasteel. Een rond nest zonder dak, hoog tussen de wolken. Achterin slaapt het
## draakje onder zijn lappendeken; links komt de wenteltrap door de vloer omhoog, rechts staat de muur nog overeind, met een spitsboog erin.
##
## kern/plekbouw.gd kent alleen rechte muren. De ronde, kapotte muur en de rand vooraan tekent _schil(): per pixel een kijklijn door een ring van steen
## (straal R tot R2 om voxel (60, 60)) met de hoogten uit TOP. Een plek op de muur is een hoek: 0 = recht achterin, min = links, plus = rechts.
## Punten op de grond staan hier als pixels van het beeld: g(px, py).
const O := Vector2i(135, 136)
const MX := 60.0
const R := 55.0
const R2 := 61.0
const TRAP := Vector2(42, 238)                 ## het trapgat (pixels), en zijn straal in voxels
const TRAPR := 11.5
const NEUS := Vector2(147, 228)                 ## het puntje van zijn neus, voor de gloed
const NEST := Vector2(136, 215)
## Hoogte van de muur in voxels: [tot deze hoek, hoogte].
const TOP := [[-56.0, 62.0], [-50.0, 56.0], [-44.5, 46.0], [-38.5, 41.0], [-33.0, 31.0], [-27.0, 27.0], [-21.5, 32.0], [-16.0, 27.0], [-9.5, 37.0], [-3.0, 22.0], [3.5, 17.0], [9.0, 22.0], [14.5, 32.0], [20.0, 47.0],
	[25.5, 57.0], [31.0, 67.0], [36.0, 73.0], [41.5, 71.0], [46.5, 78.0], [51.5, 68.0], [90.0, 73.0]]
const RAAM := [24.5, 41.5, 25.0, 42.0]          ## de spitsboog: van hoek, tot hoek, onderkant, hoogte waar de boog begint
const GAT := [49.0, 50.0, 4.4]                  ## het gat van de kauw: hoek, hoogte, straal (voxels)

static func g(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundf(s + d) / 2.0, roundf(s - d) / 2.0]

static func rij(punten: Array) -> Array: return punten.map(func(q): return g(q[0], q[1]))
static func sta(px: float, py: float, kant: int) -> Array: return g(px, py) + [kant]
static func plekje(naam: String, px: float, py: float, achter := "", y := 0) -> Dictionary:
	var q := g(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": y, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "De toren van de draak", "gebied": "hoog", "geluid": "wind", "avond": true,
		"vloer": rij([[18, 262], [66, 256], [78, 232], [70, 204], [92, 198], [98, 240], [136, 252], [186, 240], [196, 212], [214, 214], [222, 246], [256, 262], [256, 286], [214, 296], [204, 322], [160, 332], [104, 332], [52, 318], [18, 290]]),
		"staan": {"speler": sta(110, 290, 0), "maatje": sta(152, 322, 3), "gast": sta(200, 268, 3), "gast2": sta(41, 272, 0)},
		"uitgangen": [{"id": "trap", "naar": "ruine", "vlak": [4, 200, 66, 60], "loop": g(78, 254), "richting": "links"}],
		"grapjes": [
			{"id": "draak", "ding": "draak", "vlak": [116, 190, 64, 52], "geluid": "snurk", "zin": "Snurk. Nog vijf nachtjes. Snurk.",
				"doet": [{"beeld": "draak#1", "ms": 500}, {"beeld": "draak#2", "ms": 500}, {"beeld": "draak#3", "ms": 1100}, {"geluid": "plop"}, {"beeld": "draak#4", "ms": 260}, {"beeld": "draak#5", "ms": 300}, {"beeld": "draak#0", "ms": 100}],
				"derde_zin": "Snurk. Een bloem voor jou. Snurk.",
				"derde": [{"beeld": "draak#1", "ms": 300}, {"beeld": "draak#2", "ms": 300}, {"beeld": "draak_blaast#0", "ms": 700}, {"geluid": "plop"}, {"beeld": "draak_blaast#1", "ms": 160}, {"beeld": "draak_blaast#2", "ms": 160}, {"beeld": "draak_blaast#3", "ms": 1300}, {"deeltjes": "hart"}, {"beeld": "draak#0", "ms": 100}]},
			{"id": "deken", "ding": "deken", "vlak": [92, 164, 82, 30], "geluid": "ritsel", "zin": "Ik ben van honderd lapjes. Eén is een sok.",
				"doet": [{"schud": 1}, {"beeld": "deken_sok#0", "ms": 300}, {"beeld": "deken_sok#1", "ms": 300}, {"beeld": "deken_sok#0", "ms": 300}, {"beeld": "deken#0", "ms": 100}],
				"derde_zin": "Die sok is van de reus. Sst!",
				"derde": [{"beeld": "deken_sok#0", "ms": 200}, {"beeld": "deken_sok#1", "ms": 220}, {"beeld": "deken_sok#2", "ms": 220}, {"beeld": "deken_sok#1", "ms": 220}, {"beeld": "deken_sok#2", "ms": 220}, {"beeld": "deken_sok#1", "ms": 700}, {"beeld": "deken_sok#0", "ms": 200}, {"beeld": "deken#0", "ms": 100}]},
			{"id": "tekening", "ding": "tekening", "geluid": "papier", "zin": "Dit ben ik. Heel groot en heel eng.",
				"doet": [{"beeld": "tekening#1", "ms": 260}, {"beeld": "tekening#2", "ms": 260}, {"beeld": "tekening#1", "ms": 260}, {"beeld": "tekening#2", "ms": 700}, {"beeld": "tekening#0", "ms": 100}],
				"derde_zin": "Goed, ik ben klein. Maar wel groen.",
				"derde": [{"beeld": "tekening#1", "ms": 260}, {"geluid": "plop"}, {"beeld": "tekening#3", "ms": 1600}, {"beeld": "tekening#0", "ms": 100}]},
			{"id": "vlokken", "ding": "vlokken", "geluid": "tinkel", "zin": "Wij hangen. Is dit binnen of buiten?",
				"doet": [{"schud": 1}, {"beeld": "vlokken_stem#0", "ms": 300}, {"beeld": "vlokken#0", "ms": 300}],
				"derde_zin": "Wij stemmen. Eén zegt binnen. Eén zegt buiten.",
				"derde": [{"beeld": "vlokken_stem#0", "ms": 260}, {"beeld": "vlokken_stem#1", "ms": 700}, {"geluid": "tik"}, {"beeld": "vlokken_stem#2", "ms": 600}, {"geluid": "tik"}, {"beeld": "vlokken_stem#3", "ms": 600}, {"beeld": "vlokken_stem#1", "ms": 400}, {"beeld": "vlokken_stem#0", "ms": 200}, {"beeld": "vlokken#0", "ms": 100}]},
			{"id": "bloemen", "ding": "bloemen", "geluid": "ritsel", "zin": "Wij komen uit zijn neus. Echt waar.",
				"doet": [{"beeld": "bloemen#1", "ms": 240}, {"beeld": "bloemen#0", "ms": 160}, {"beeld": "bloemen#2", "ms": 240}, {"beeld": "bloemen#0", "ms": 160}, {"beeld": "bloemen#1", "ms": 240}, {"beeld": "bloemen#0", "ms": 100}],
				"derde_zin": "Ruik maar. Wij ruiken naar warm brood.",
				"derde": [{"beeld": "bloemen#3", "ms": 400}, {"geluid": "snuif"}, {"beeld": "bloemen#4", "ms": 400}, {"beeld": "bloemen#3", "ms": 400}, {"beeld": "bloemen#4", "ms": 700}, {"beeld": "bloemen#0", "ms": 100}]},
			{"id": "ridder", "ding": "ridder", "geluid": "tik", "zin": "Ik ben een ridder. Ik pas op de draak.",
				"doet": [{"beeld": "ridder#1", "ms": 300}, {"beeld": "ridder#2", "ms": 260}, {"beeld": "ridder#1", "ms": 260}, {"beeld": "ridder#2", "ms": 500}, {"beeld": "ridder#0", "ms": 100}],
				"derde_zin": "Gaap. Mijn dienst zit erop.",
				"derde": [{"beeld": "ridder#3", "ms": 600}, {"geluid": "gaap"}, {"beeld": "ridder#3", "ms": 400}, {"hop": 8}, {"beeld": "ridder#4", "ms": 300}, {"geluid": "ritsel"}, {"beeld": "ridder#5", "ms": 500}, {"beeld": "ridder#6", "ms": 500}, {"beeld": "ridder#5", "ms": 500}, {"beeld": "ridder#6", "ms": 900}, {"beeld": "ridder#0", "ms": 100}]},
			{"id": "kachel", "ding": "kachel", "geluid": "stoom", "zin": "Pff. Ik word warm van zijn adem.",
				"doet": [{"beeld": "kachel#1", "ms": 300}, {"beeld": "kachel#2", "ms": 400}, {"beeld": "kachel#1", "ms": 300}, {"beeld": "kachel#0", "ms": 100}],
				"derde_zin": "Pof! Ik was mais.",
				"derde": [{"beeld": "kachel#1", "ms": 300}, {"schud": 2}, {"beeld": "kachel#3", "ms": 260}, {"geluid": "plop"}, {"beeld": "kachel#4", "ms": 220}, {"geluid": "plop"}, {"beeld": "kachel#5", "ms": 220}, {"beeld": "kachel#6", "ms": 1200}, {"beeld": "kachel#0", "ms": 100}]},
			{"id": "kauw", "ding": "kauw", "geluid": "kwak", "zin": "Kra! Ik woon hier ook. Onder de staart.",
				"doet": [{"beeld": "kauw#2", "ms": 260}, {"beeld": "kauw#3", "ms": 200}, {"beeld": "kauw#2", "ms": 200}, {"beeld": "kauw#3", "ms": 500}, {"beeld": "kauw#0", "ms": 100}],
				"derde_zin": "Kra! Hij snurkt. Ik slaap er goed van.",
				"derde": [{"beeld": "kauw#3", "ms": 300}, {"beeld": "kauw#4", "ms": 700}, {"geluid": "zucht"}, {"beeld": "kauw#5", "ms": 700}, {"beeld": "kauw#4", "ms": 700}, {"beeld": "kauw#5", "ms": 500}, {"beeld": "kauw#0", "ms": 100}]},
			{"id": "rode_draad", "ding": "rode_draad", "vlak": [84, 102, 30, 84], "geluid": "touw", "zin": "Kriebel! Er trekt iemand aan mij.",
				"doet": [{"beeld": "rode_draad_trek#0", "ms": 160}, {"beeld": "rode_draad_trek#1", "ms": 160}, {"beeld": "rode_draad_trek#0", "ms": 160}, {"beeld": "rode_draad_trek#1", "ms": 160}, {"beeld": "rode_draad#0", "ms": 100}],
				"derde_zin": "Mee! Mee!",
				"derde": [{"beeld": "rode_draad_trek#1", "ms": 300}, {"geluid": "boing"}, {"beeld": "rode_draad_trek#2", "ms": 260}, {"beeld": "rode_draad_trek#0", "ms": 160}, {"beeld": "rode_draad_trek#2", "ms": 300}, {"beeld": "rode_draad_trek#0", "ms": 160}, {"beeld": "rode_draad#0", "ms": 100}]}],
		"verstop": [
			plekje("achter_nest", 190, 208),
			plekje("bij_trap", 72, 250),
			plekje("onder_tekening", 82, 206),
			plekje("bij_kachel", 214, 238),
			{"id": "in_muurgat", "x": 71.0, "z": 23.0, "y": 14, "achter": ""},
			plekje("bij_bloempot", 206, 312)],
	}

func bouw() -> void:
	maat(270, 360, O)
	# --- ver weg: hoog boven de wolken
	lucht(["#B9C6DA", "#C5D0E0", "#D2DAE6", "#DFE3EA", "#EBE9EC", "#F4EDEA"].map(func(s): return Color(s)), 190)
	_dek()
	verte("eigen/sneeuwberg", 166, 132, {"nevel": 0.16, "nevelkleur": Color("#E3E2EC") if not avond else Color("#B493BC")})
	verte("eigen/sterrenberg", 160, 76, {"nevel": 0.10, "nevelkleur": Color("#E3E2EC") if not avond else Color("#B493BC")})
	verte("eigen/wolkenzee", 198, 92, {"zaad": 4})
	# --- de toren
	grond("eigen/vloer", 150)
	na_grond(_schil)
	na_grond(_trapgat)
	# --- klimop, zo ver als hij kwam
	var top := []
	var rand := []
	for px in b:
		var c := (px + 0.5 - O.x) / 2.0
		var si := sqrt(2.0 * R * R - c * c)
		top.append(roundi(O.y + 2.0 * MX - si - 2.0 * _hoogte(rad_to_deg(atan2(c, si)))))
		rand.append(roundi(O.y + 2.0 * MX + sqrt(2.0 * R2 * R2 - c * c) - 5.0))
	_vast("klimop", 135, 180, {"p": {"top": top, "rand": rand}})
	_vast("theeplank", 214, 164)
	# --- het nest
	var n := g(NEST.x, NEST.y)
	zet("nest", n[0], n[1], {"los": true, "d": -14, "schaduw": false, "blok": [n[0] - 16, n[1] - 16, n[0] + 16, n[1] + 16]})
	ding("draak", "draak", n[0], n[1], 6, {"ms": 620, "d": -4, "blok": false, "schaduw": false})
	for k in 4: beeldje("draak_blaast#%d" % k, "draak", {"beeld": 6 + k})
	for k in 2: beeldje("draak_lacht#%d" % k, "draak", {"beeld": 10 + k})
	beeldje("draak_weg", "draak", {"beeld": 12})
	ding("deken", "deken", n[0], n[1], 6, {"ms": 620, "d": 0, "blok": false, "schaduw": false})
	for k in 3: beeldje("deken_sok#%d" % k, "deken", {"beeld": 6 + k})
	beeldje("deken_plat", "deken", {"beeld": 9})
	# --- links: de trap en de lantaarn
	var q := g(15, 246)
	ding("lantaarn", "lantaarn", q[0], q[1], 1, {"blok": false, "schaduw": false})
	# --- aan de muur
	_plat("tekening", "tekening", 74, 160, 4, {"lus": false})
	_plat("draaknaam", "draaknaam", 75, 181, 3, {"ms": 420})
	_plat("kauw", "kauw", 252, 96, 6, {"lus": false})
	_plat("ridder", "ridder", 205, 162, 7, {"lus": false, "ver": false, "d": 60})
	# --- rechts: het kacheltje
	q = g(243, 232)
	ding("kachel", "kachel", q[0], q[1], 7, {"lus": false})
	# --- voor: wat hij snurkte
	for l in [[96, 246, "geel", 3, false], [80, 258, "roze", 2, true], [188, 250, "lila", 3, true], [30, 306, "roze", 4, false], [52, 318, "wit", 3, true], [168, 246, "rood", 2, false]]:
		_vast("losse_bloem", l[0], l[1], {"p": {"kleur": l[2], "maat": l[3], "om": l[4]}})
	q = g(236, 304)
	ding("bloemen", "bloemen", q[0], q[1], 5, {"lus": false})
	# --- wat hangt
	_plat("wolkje", "wolkje", 168, 84, 8, {"ms": 800, "p": {"zaad": 3, "breed": 40}})
	_plat("vlokken", "vlokken", 142, 104, 4, {"ms": 700})
	for k in 4: beeldje("vlokken_stem#%d" % k, "vlokken", {"beeld": 4 + k})
	_plat("rode_draad", "rode_draad", 82, 170, 4, {"ms": 520, "blok": false})
	for k in 3: beeldje("rode_draad_trek#%d" % k, "rode_draad", {"beeld": 4 + k})
	# --- 's avonds
	var l := voxel(23, 206)
	lichtje(l.x, l.y, 0, 104)
	l = voxel(NEUS.x, NEUS.y)
	lichtje(l.x, l.y, 0, 62, Color("#FFB98A"))
	l = voxel(TRAP.x - 4, TRAP.y + 2)
	lichtje(l.x, l.y, 0, 30)

## De lantaarn krijgt voor de avond een brandende plaat, de draak een neus die gloeit.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	if avond_ == null: return
	for d in dingen:
		var p: Dictionary = {"lantaarn": {"aan": true}, "draak": {"beeld": 0, "gloed": true}}.get(d.id, {})
		if p.is_empty(): continue
		var naam := "%s@avond" % d.id
		platen[naam] = avond_.uitsnede(_plaat(d.id, p), pixel(d.x, d.z, d.y))
		d["avond"] = naam

## Het grijze wolkendek, van onderen gezien: drie lagen bollen die van boven naar beneden hangen, de verste het laagst en het lichtst.
func _dek() -> void:
	var tint := [["#EEEEF4", "#E2E5EE"], ["#DCE1EC", "#CFD6E5"], ["#C6CFE1", "#B7C2D8"]] if not avond else [["#D9A6BE", "#C597BF"], ["#A886BC", "#967DB8"], ["#7E70B0", "#6C67A8"]]
	for laag in 3:
		var licht := Color(tint[laag][0])
		var donker := Color(tint[laag][1])
		var stap := [21.0, 27.0, 34.0][laag] as float
		for px in b:
			var onder := -99.0
			for i in range(-1, 15):
				var m := Vector2(i * stap + 11.0 * Ruis.punt(i, laag, 3), [47.0, 27.0, 5.0][laag] + 13.0 * (Ruis.vlek(i * stap, laag * 50.0, 60.0, 4) - 0.5) * 2.0)
				var r := stap * (0.52 + 0.28 * Ruis.punt(i, laag, 5))
				var d := absf(px - m.x)
				if d < r: onder = maxf(onder, m.y + sqrt(r * r - d * d) * 0.62)
			for py in range(0, roundi(onder)): punt(px, py, licht if py > onder - 3.0 or (py > onder - 5.0 and (px + py) % 2) else donker)

## Iets vasts dat plat tegen de muur of op de vloer ligt, op een plek in pixels.
func _vast(naam: String, px: int, py: int, op := {}) -> void:
	var q := g(px, py)
	zet(naam, q[0], q[1], {"ver": true, "schaduw": false, "blok": false}.merged(op, true))

## Een los ding plat tegen de muur of in de lucht, op een plek in pixels.
func _plat(ding_id: String, naam: String, px: int, py: int, n: int, op: Dictionary) -> void:
	var q := g(px, py)
	ding(ding_id, naam, q[0], q[1], n, {"ver": true, "schaduw": false, "blok": false}.merged(op, true))

# ------------------------------------------------------------------ de ronde muur

static func _hoogte(a: float) -> float:
	for t in TOP: if a < t[0]: return t[1]
	return 50.0

## Is er steen op deze hoek (graden) en hoogte (voxels)?
static func _steen(a: float, y: float) -> bool:
	if y >= _hoogte(a): return false
	if a > RAAM[0] and a < RAAM[1] and y >= RAAM[2]:
		var half: float = (RAAM[1] - RAAM[0]) / 2.0
		var u: float = absf(a - RAAM[0] - half) / half                       # 0 = midden, 1 = kant
		if y < RAAM[3] + 15.0 * (1.0 - pow(u, 1.6)): return false
	if Vector2(deg_to_rad(a - GAT[0]) * R, y - GAT[1]).length() < GAT[2]: return false
	return true

func _verf(px: int, py: int, k: Color, keer := Vector3.ONE) -> void:
	if py < 0 or py >= h: return
	var i := py * b + px
	_kl[i] = Art._donker(Art.rgb(k), keer) if keer != Vector3.ONE else Art.rgb(k)
	_laag[i] = MUUR

func _schil() -> void:
	for px in b:
		var c := (px + 0.5 - O.x) / 2.0
		var si := sqrt(2.0 * R * R - c * c)
		var so := sqrt(2.0 * R2 * R2 - c * c)
		for py in h:
			var q := py + 0.5 - O.y - 2.0 * MX
			if q < -si:                                             # de muur achter
				var s := -si
				var eerst := true
				while s > -so:
					var y := (s - q) / 2.0
					var a := rad_to_deg(atan2(c, -s))
					if _steen(a, y):
						_achtermuur(px, py, a, y, eerst, not _steen(a, y + 0.8))
						break
					eerst = false
					s -= 0.5
			elif q > si - 12.0:                                      # de rand vooraan, en de buitenkant van de toren
				var s := so
				var eerst := true
				while s > si:
					var y := (s - q) / 2.0
					var u := atan2(c, s) * R2
					if y < _voorrand(u):
						_voormuur(px, py, u, y, eerst)
						break
					eerst = false
					s -= 0.5

static func _voorrand(u: float) -> float:
	var i := floori(u / 7.0)
	return 1.6 + 1.7 * Ruis.punt(i, 5, 4) + (1.0 if posmod(i, 4) == 1 else 0.0)

## Een blok steen: [kleur, hoe ver van de voeg]. u = langs de muur, y = hoogte (voxels).
static func _blok_steen(u: float, y: float, z: int) -> Color:
	const HOOG := 5.0
	var laag := floori(y / HOOG)
	var v := u + 200.0 + (laag & 1) * 4.6 + 2.2 * Ruis.punt(laag, 3, z)
	var i := floori(v / 9.2)
	var a := fposmod(v, 9.2)
	var c := fposmod(y, HOOG)
	var t := Ruis.punt(i, laag, z)
	if t > 0.80:                                                      # soms twee kleine in plaats van een grote
		if absf(a - 4.6) < 0.32: return Palet.ROTS[2].lerp(Palet.STEEN[3], 0.5)
		t = Ruis.punt(i * 2 + int(a > 4.6), laag, z + 3)
	if a < 0.5 or c < 0.5: return Palet.ROTS[2].lerp(Palet.STEEN[3], 0.55)
	var k: Color = Palet.ROTS[0] if t < 0.26 else (Palet.ROTS[0].lerp(Palet.STEEN[1], 0.6) if t < 0.56 else (Palet.ROTS[1].lerp(Palet.STEEN[1], 0.3) if t < 0.78 else Palet.STEEN[2].lerp(Palet.ROTS[1], 0.45)))
	if c > HOOG - 0.9: return k.lerp(Color.WHITE, 0.28)
	if c < 1.2 or a > 8.6: return k.lerp(Palet.STEEN[3], 0.16)
	if t < 0.12 and absf(a - 4.0 - 0.8 * sin(c * 2.0)) < 0.35: return k.lerp(Palet.STEEN[4], 0.35)        # een barst
	if Ruis.punt(floori(u * 2.0), floori(y * 2.0), z + 9) < 0.03: return k.lerp(Palet.ROTS[3], 0.3)
	return k

## De kleur van sneeuw op steen, of niets: 's winters een wit randje op alles wat naar boven kijkt.
static func _wit() -> bool: return Jaar.nu == "winter"

func _achtermuur(px: int, py: int, a: float, y: float, binnen: bool, boven: bool) -> void:
	var licht := Vector3(1.0, 0.99, 0.975).lerp(Vector3(0.84, 0.82, 0.90), clampf((a + 52.0) / 108.0, 0.0, 1.0))
	var u := deg_to_rad(a) * R
	if not binnen:
		if boven:                                                    # de bovenkant van een blok
			var k: Color = Palet.STEEN[0].lerp(Palet.ROTS[0], 0.5 * Ruis.punt(floori(u / 5.0), floori(y / 5.0), 2))
			if _wit(): k = Palet.SNEEUW[0] if Ruis.punt(px >> 1, py, 3) > 0.12 else Palet.SNEEUW[1]
			elif Ruis.punt(px >> 1, py, 5) < 0.06: k = Palet.ROTS[1]
			_verf(px, py, k)
		else: _verf(px, py, _blok_steen(u + y, y, 7), Vector3(0.74, 0.72, 0.84))       # de zijkant van een gat of een stuk dat uitsteekt
		return
	var k := _blok_steen(u, y, 7)
	if _wit() and not _steen(a, y + 1.0 + 1.6 * Ruis.vlek(u, 0.0, 2.2, 6)): k = Palet.SNEEUW[1]
	# de omlijsting van het raam: gladde stenen eromheen
	if a > RAAM[0] - 3.2 and a < RAAM[1] + 3.2 and y > RAAM[2] - 1.0 and y < RAAM[3] + 19.0:
		var half: float = (RAAM[1] - RAAM[0]) / 2.0
		var w: float = absf(a - RAAM[0] - half) / (half + 3.0)
		if y < RAAM[3] + 18.5 * (1.0 - pow(minf(w, 1.0), 1.6)):
			k = Palet.STEEN[0] if posmod(floori(y / 3.4) + int(a > RAAM[0] + half), 2) else Palet.STEEN[1].lerp(Palet.ROTS[0], 0.5)
			if fposmod(y, 3.4) < 0.5: k = Palet.STEEN[3].lerp(Palet.ROTS[2], 0.4)
	if y < 2.0: k = k.lerp(Palet.STEEN[4], 0.30 if y < 1.0 else 0.15)
	_verf(px, py, k, licht)

func _voormuur(px: int, py: int, u: float, y: float, buiten: bool) -> void:
	if not buiten:
		var k: Color = Palet.STEEN[0].lerp(Palet.ROTS[0], 0.6 * Ruis.punt(floori(u / 7.0), 1, 2))
		if fposmod(u, 7.0) < 0.5: k = Palet.STEEN[2].lerp(Palet.ROTS[2], 0.4)
		if _wit(): k = Palet.SNEEUW[0]
		_verf(px, py, k)
		return
	var licht := Vector3(0.78, 0.76, 0.87).lerp(Vector3(0.93, 0.91, 0.94), clampf((u + 45.0) / 90.0, 0.0, 1.0))
	_verf(px, py, _blok_steen(u, y + 40.0, 11), licht)

# ------------------------------------------------------------------ het trapgat

## Een rond gat in de vloer met een stenen rand; de treden draaien omlaag, en van beneden komt warm licht.
func _trapgat() -> void:
	var m := voxel(TRAP.x, TRAP.y)
	for py in range(int(TRAP.y) - 32, int(TRAP.y) + 24):
		for px in range(maxi(0, int(TRAP.x) - 42), int(TRAP.x) + 42):
			var q := py + 0.5 - TRAP.y
			var c := (px + 0.5 - TRAP.x) / 2.0
			var s := q + 10.0
			while s > q - 60.0:
				var y := (s - q) / 2.0
				var d := Vector2((s + c) / 2.0, (s - c) / 2.0)
				var r := d.length()
				var a := fposmod(-atan2(d.y, d.x) - PI * 0.16, TAU)          # 0 = rechts: daar stap je erin, dan langs achter omlaag
				if r >= TRAPR and r < TRAPR + 2.6:
					var hoog := 2.0 if a > 0.5 and a < 3.6 else 0.4
					if y < hoog and y >= -0.1:
						var binnen := r < TRAPR + 0.5 and y < hoog - 0.6
						var k: Color = Palet.STEEN[2] if binnen else (Palet.STEEN[0] if y > hoog - 0.8 else Palet.STEEN[2].lerp(Palet.ROTS[1], 0.4))
						if fposmod(a * TRAPR, 4.4) < 0.4: k = Palet.STEEN[3]
						if _wit() and y > hoog - 0.8 and hoog > 1.0: k = Palet.SNEEUW[0]
						_verf(px, py, k, Vector3(0.86, 0.84, 0.92) if binnen else Vector3.ONE)
						break
				if y < 0.0:
					if r >= TRAPR:
						if s < q - 0.6:                                         # de ronde wand van het gat
							var k: Color = _blok_steen(a * TRAPR, y + 60.0, 5)
							var diep := clampf(-y / 22.0, 0.0, 1.0)
							_verf(px, py, k.lerp(Palet.GROT[3], 0.35 + 0.35 * diep).lerp(Palet.HERFST[1], 0.42 * diep))
						break
					var tr := floori(a / TAU * 13.0)
					var th := -0.7 - tr * 1.35
					if r < 1.7 or y < th:
						var boven := r >= 1.7 and y > th - 1.0
						var diep: float = clampf(tr / 9.0, 0.0, 1.0)
						var k: Color = (Palet.STEEN[0] if tr % 2 == 0 else Palet.ROTS[1]) if boven else Palet.STEEN[3]
						var rest := fposmod(a / TAU * 13.0, 1.0) / 13.0 * TAU * r         # zo ver van de vorige tree (voxels)
						if boven and rest < 0.7: k = Palet.STEEN[4]                      # de schaduw onder de tree erboven
						elif boven and rest < 1.8: k = k.lerp(Palet.STEEN[3], 0.4)
						if r < 1.7: k = Palet.STEEN[1] if c > 0.0 else Palet.STEEN[3]
						if r < 1.7: diep = 0.35
						_verf(px, py, k.lerp(Palet.GROT[3], 0.60 * diep).lerp(Palet.HERFST[1], 0.38 * diep))
						break
				s -= 0.4
