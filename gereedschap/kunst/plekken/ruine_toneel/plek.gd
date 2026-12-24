# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het oude kasteel als schouwburg in de sneeuw. Links het podium: twee zuilen met een waslijn ertussen, en daaraan het doek (de was van Krul); ervoor zeven
## stallantaarns, het voetlicht. Rechts de halve toren: bovenin, achter een lappendeken, de loge van de draak. Ervoor twee rijen stoelen met de rug naar ons, met
## een gangpad waar de das van Wolle ligt. Linksvoor de kassa, rechtsvoor het harnas, rechts de weg omhoog.
##
## Twee standen: de gewone plaat is de nacht (sneeuw op de stoelen, een lantaarn aan), "winter" is de ochtend erna (geveegd, vlaggetjes). Zie jaargetijden.gd.
## Het podium is 3 voxels hoog. Een figuur erop staat in het spel op (x - 3, z - 3): op het scherm is dat dezelfde pixel, en zo blijft de loopvloer op 0.
const O := Vector2i(140, 118)
const PH := 3
const TOREN := Vector2(58, 18)
const TROON := Vector2(16, 41)
const ZUIL := Vector2(9, 9)            ## de rechter zuil; de linker staat SPAN verder langs z
const RIJ1 := 59.0
const RIJ2 := 80.0
const M := preload("res://plekken/ruine_toneel/modellen.gd")
const Sporen := preload("res://erbij4/_sporen.gd")

static func g(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundf(s + d) / 2.0, roundf(s - d) / 2.0]

static func rij(punten: Array) -> Array: return punten.map(func(q): return g(q[0], q[1]))
static func sta(px: float, py: float, kant: int) -> Array: return g(px, py) + [kant]
static func plekje(naam: String, px: float, py: float) -> Dictionary:
	var q := g(px, py)
	return {"id": naam, "x": q[0], "z": q[1], "y": 0, "achter": ""}

func gegevens() -> Dictionary:
	return {
		"naam": "Het oude kasteel", "gebied": "hoog", "geluid": "wind", "avond": true,
		"vloer": [[4, 6], [31, 6], [31, 20], [37, 34], [52, 35], [74, 35], [92, 33], [106, 26], [116, 34], [126, 60], [150, 96], [126, 112], [98, 126], [88, 106], [70, 112], [40, 84], [31, 68], [4, 68]],
		"staan": {"speler": sta(176, 296, 3), "maatje": sta(132, 326, 3), "troon": [TROON.x - 12, TROON.y - 14, 0], "gast": [16, 62, 0], "toneel": [24.5, 20.5, 0], "stoel": [RIJ1 - 6, 63, 0],
			"gast2": [61, 43, 0], "blaas": [61, 43, 1], "deur": [60, 36, 0]},
		"eigen_zit": ["troon", "stoel", "deur", "blaas"],
		"uitgangen": [
			{"id": "veld", "naar": "sporenveld", "vlak": [120, 326, 76, 34], "loop": g(160, 344), "richting": "voor"},
			{"id": "sterren", "naar": "sterrenwacht", "vlak": [226, 208, 44, 76], "loop": g(246, 254), "richting": "rechts"}],
		"grapjes": [
			{"id": "troon", "ding": "troon", "geluid": "snurk", "zin": "Snurk. Nu jij, berg.",
				"doet": [{"schud": 1}, {"beeld": "troon#0", "ms": 500}, {"hop": 2}, {"geluid": "snurk"}, {"schud": 1}],
				"derde_zin": "Sst! De berg is aan de beurt.",
				"derde": [{"beeld": "troon#1", "ms": 400}, {"geluid": "snurk"}, {"beeld": "troon#2", "ms": 900}, {"geluid": "windvlaag"}, {"beeld": "troon#0", "ms": 300}]},
			{"id": "draak", "ding": "draak", "geluid": "snurk", "zin": "Zzz. Boe. Zzz.",
				"doet": [{"schud": 1}, {"beeld": "draak#2", "ms": 400}, {"geluid": "snuif"}, {"beeld": "draak_op#3", "ms": 1100}, {"deeltjes": "ster"}, {"beeld": "draak_op#0", "ms": 400}, {"beeld": "draak#0", "ms": 100}],
				"derde_zin": "Die staart is over. Neem maar.",
				"derde": [{"beeld": "draak#1", "ms": 300}, {"geluid": "gaap"}, {"beeld": "draak_op#0", "ms": 600}, {"beeld": "draak_op#1", "ms": 900}, {"beeld": "draak#0", "ms": 100}]},
			{"id": "doek", "ding": "doek", "geluid": "vlag", "zin": "Ik ben de was van Krul. Vannacht speel ik gordijn.",
				"doet": _doek("doek"), "derde_zin": "Sst! Straks ga ik open. Dan begint het.", "derde": _doek_dicht("doek")},
			{"id": "doek_links", "ding": "doek_links", "geluid": "vlag", "zin": "Ik ben de was van Krul. Vannacht speel ik gordijn.",
				"doet": _doek("doek_links"), "derde_zin": "Sst! Straks ga ik open. Dan begint het.", "derde": _doek_dicht("doek_links")},
			{"id": "stoelen", "ding": "stoelen", "geluid": "knars", "zin": "Wij kwamen zelf. Op vier poten. In onze slaap.",
				"doet": [{"hop": 3}, {"wacht": 120}, {"hop": 3}, {"wacht": 120}, {"hop": 2}],
				"derde_zin": "Schuif eens op. Ik zit liever vooraan.",
				"derde": [{"hop": 3}, {"schuif": [-14, -7], "ms": 500}, {"geluid": "knars"}, {"wacht": 1500}, {"hop": 3}, {"schuif": [14, 7], "ms": 500}]},
			{"id": "voetlicht", "ding": "voetlicht_4", "geluid": "tinkel", "zin": "Uit! Het toneelstuk begint pas als het dag is.",
				"doet": [{"beeld": "licht_aan#1", "ms": 160}, {"beeld": "licht_uit", "ms": 900}, {"geluid": "tinkel"}, {"beeld": "licht_aan#0", "ms": 100}],
				"derde_zin": "Oeps. Te vroeg aan. Niemand zag het.",
				"derde": [{"beeld": "licht_uit", "ms": 300}, {"beeld": "licht_aan#1", "ms": 120}, {"beeld": "licht_uit", "ms": 160}, {"beeld": "licht_aan#0", "ms": 700}, {"beeld": "licht_uit", "ms": 700}, {"beeld": "licht_aan#0", "ms": 100}]},
			{"id": "vlag", "ding": "vlag", "geluid": "windvlaag", "zin": "Oei! Dat is mijn vlag niet.",
				"doet": [{"beeld": "vlag#1", "ms": 70}, {"beeld": "vlag#3", "ms": 70}, {"beeld": "vlag#6", "ms": 160}, {"schud": 2}, {"beeld": "vlag#6", "ms": 160}, {"geluid": "vlag"}, {"beeld": "vlag#7", "ms": 200}, {"beeld": "vlag#8", "ms": 200}, {"beeld": "vlag#9", "ms": 200}, {"beeld": "vlag#7", "ms": 200}, {"beeld": "vlag#8", "ms": 200}, {"beeld": "vlag#9", "ms": 200}, {"geluid": "zwiep"}, {"beeld": "vlag#6", "ms": 200}, {"beeld": "vlag#0", "ms": 100}]},
			{"id": "harnas", "ding": "harnas", "geluid": "rinkel", "zin": "Kwaak. Een ridder waakt. Ik slaap dus niet.",
				"doet": [{"schud": 2}, {"beeld": "harnas#1", "ms": 350}, {"geluid": "piep"}, {"beeld": "harnas#2", "ms": 700}, {"geluid": "kwaak"}, {"beeld": "harnas#3", "ms": 500}, {"beeld": "harnas#2", "ms": 600}, {"geluid": "bonk"}, {"beeld": "harnas#0", "ms": 100}],
				"derde_zin": "Oeps! Mijn hoed zit scheef.",
				"derde": [{"schud": 3}, {"geluid": "boing"}, {"beeld": "harnas#4", "ms": 220}, {"beeld": "harnas#5", "ms": 900}, {"geluid": "kwaak"}, {"beeld": "harnas#4", "ms": 160}, {"geluid": "bonk"}, {"beeld": "harnas#6", "ms": 1200}, {"schud": 3}, {"geluid": "rinkel"}, {"beeld": "harnas#0", "ms": 100}]},
			{"id": "deur", "ding": "deur", "geluid": "klop", "zin": "Nog een deur? En nog een!",
				"doet": [{"schud": 1}, {"geluid": "deur"}, {"beeld": "deur#1", "ms": 800}, {"geluid": "deur"}, {"beeld": "deur#2", "ms": 800}, {"geluid": "deur"}, {"beeld": "deur#3", "ms": 500}, {"geluid": "piepmuis"}, {"beeld": "deur#3", "ms": 900}, {"geluid": "deur_dicht"}, {"beeld": "deur#2", "ms": 160}, {"geluid": "deur_dicht"}, {"beeld": "deur#1", "ms": 160}, {"geluid": "bonk"}, {"beeld": "deur#0", "ms": 100}, {"deeltjes": "stof"}]},
			{"id": "rek", "ding": "rek", "geluid": "tinkel", "zin": "Honderd schone borden. Tel gerust na.",
				"doet": [{"beeld": "rek4#1", "ms": 160}, {"beeld": "rek4#0", "ms": 160}, {"beeld": "rek4#1", "ms": 260}, {"beeld": "rek4#0", "ms": 100}, {"deeltjes": "ster"}]}],
		"verstop": [
			plekje("achter_kassa", 60, 300),
			plekje("onder_stoel", 200, 262),
			plekje("bij_harnas", 206, 330),
			plekje("achter_doek", 128, 150),
			plekje("bij_bord", 222, 258),
			plekje("bij_de_zuil", 34, 222)],
	}

static func _doek(n: String) -> Array:
	var uit := [{"schud": 1}]
	for k in [6, 2, 6, 1, 0]: uit.append({"beeld": "%s#%d" % [n, k], "ms": 200})
	return uit

static func _doek_dicht(n: String) -> Array:
	return [{"beeld": n + "#6", "ms": 200}, {"geluid": "zwiep"}, {"beeld": n + "#4", "ms": 160}, {"beeld": n + "#5", "ms": 1500}, {"geluid": "zwiep"}, {"beeld": n + "#4", "ms": 160}, {"beeld": n + "#0", "ms": 100}]

const MAAN := Color("#9DB4E8")
var dag := false                     ## de ochtend erna

func bouw() -> void:
	if Jaar.nu == "":                                          # de gewone plaat is winter, en nacht
		Jaar.zet("winter", map)
		Jaar.regels["eerst"] = true
		Jaar.regels.grond["eigen/toneel"] = "steen:0.22"             # in de nacht ligt er wat sneeuw op het podium
	dag = not Jaar.regels.has("eerst")
	if dag: Jaar.regels["kaal"] = Jaar.regels.get("kaal", []) + ["stoel"]      # in de ochtend zijn de stoelen schoongeveegd
	maat(270, 360, O)
	tint = Vector3(0.72, 0.78, 0.90)
	_ver_weg()
	_grond()
	_kasteel()
	_podium()
	_zaal()
	_verhaal()
	_lichtjes()
	if dag:                                                    # feest: vlaggetjes van de zuil naar de vlaggenmast. Als laatste: de nummers van wat vast staat (vast_<nr>) zijn dan in beide standen gelijk
		var top := pixel(ZUIL.x, ZUIL.y, PH + 47)
		var mast := pixel(TOREN.x - 11, TOREN.y - 11, 58)
		zet("slinger", ZUIL.x, ZUIL.y, {"y": PH + 47, "d": 60, "los": false, "blok": false, "schaduw": false, "p": {"naar": Vector2(mast - top), "zak": 15.0}})

# ------------------------------------------------------------------ ver weg

const NACHTLUCHT := [Color("#5A64A0"), Color("#6670AC"), Color("#757FB8"), Color("#8A90C4"), Color("#A5A4CE"), Color("#C2B9D8")]
const EERSTE := [Color("#8DBCE6"), Color("#A9CBEA"), Color("#C9D5EA"), Color("#E8D8E0"), Color("#FBD9C8"), Color("#FFDDA8")]          ## de zon is er net
const OCHTEND := [Color("#6FB4EA"), Color("#86C3EF"), Color("#A3D3F3"), Color("#C4E2F4"), Color("#E6EDEE"), Color("#FFF0D2")]

func _ver_weg() -> void:
	if avond: lucht("nacht", 150, {"avond": NACHTLUCHT, "maan": Vector2i(250, 24)})
	else: lucht(OCHTEND if dag else EERSTE, 150, {"zon": Vector2i(30, 34) if dag else Vector2i(24, 62), "wolken": 0})
	if dag and not avond:
		wolk(222, 30, 40, 5)
		wolk(178, 18, 26, 9)
	var nevel := (Color("#DCE8F4") if dag else Color("#F3DFE4")) if not avond else Color("#9A9CCB")
	verte("eigen/witteberg", 150, 128, {"nevel": 0.10, "nevelkleur": nevel, "zaad": 4})
	verte("eigen/koepelberg", 156, 112, {"nevel": 0.06, "nevelkleur": nevel, "zaad": 7})

# ------------------------------------------------------------------ de grond

const ZAAL := [[44, 236], [112, 210], [176, 206], [226, 232], [252, 258], [236, 292], [206, 326], [140, 344], [92, 324], [58, 286]]

func _grond() -> void:
	grond("gras/wei", 124)
	# achter de muren gaat het steil naar beneden
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			if x < 0 or (z < 0 and x < 72): _mt[(x - _x0) * _nz + z - _z0] = -1
	verhoog(vak(4, 4, 36, 80), PH * 2, 0, {"zij": "steen/blok"})
	vlak(vak(4, 4, 36, 80), "eigen/toneel")
	if dag: vlak(veelhoek(rij(ZAAL)).ruw(3.0), "eigen/plein", {"rafel": 0.5})
	if dag: strooi(["snipper_r", "snipper_g", "snipper_b", "snipper_m"], veelhoek(rij(ZAAL)), 60, {"op": ["eigen"], "zaad": 5})
	else: na_grond(_stoelsporen)
	pad(rij([[196, 288], [236, 262], [262, 244], [300, 220]]), 10, "sneeuw/pad", {"rafel": 0.4})
	pad(rij([[172, 300], [164, 330], [158, 380]]), 16, "sneeuw/pad", {"rafel": 0.4})

## De stoelen kwamen zelf: een rij stippen van vier poten in de sneeuw, van linksvoor naar hun plaats.
func _stoelsporen() -> void:
	for baan: Array in [[Vector2(16, 268), Vector2(60, 262), Vector2(88, 264)], [Vector2(60, 344), Vector2(88, 312), Vector2(122, 296)]]:
		for deel in 2:
			for i in 5:
				var q: Vector2 = (baan[deel] as Vector2).lerp(baan[deel + 1], (i + (0.25 if deel else 0.0)) / 5.0)
				for d: Vector2i in [Vector2i(-8, 0), Vector2i(8, 0), Vector2i(0, -4), Vector2i(0, 4)]:
					for w: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]:
						var x := int(q.x) + d.x + w.x
						var y := int(q.y) + d.y + w.y + i % 2
						if x > 0 and y > 0 and x < b and y < h and _laag[y * b + x] == GROND: punt(x, y, Palet.SNEEUW[5], 0.75)

# ------------------------------------------------------------------ de muren en de toren

func _kasteel() -> void:
	zet("kantelmuur", 0, 0, {"los": false, "p": {"lang": 88, "hoog": 21, "zaad": 3, "klimop": [[34, 4.0], [70, 3.4]]}})
	zet("kantelmuur", 0, 0, {"los": false, "p": {"lang": 46, "hoog": 21, "zaad": 8, "kant": 1, "schuif": 4, "klimop": [[30, 4.0]]}})
	var t := TOREN
	zet("loge", t.x, t.y, {"los": false})
	zet("torenlamp", t.x + 11, t.y + 14, {"y": 13, "blok": false, "schaduw": false, "d": 4, "los": false})
	ding("draak", "draak", t.x, t.y, 4, {"y": M.VLOER + 3, "ms": 420, "d": 12, "blok": false, "schaduw": false})
	for k in 6: beeldje("draak_op#%d" % k, "draak_op", {"beeld": k})
	for k in 2: beeldje("draak_kijkt#%d" % k, "draak4", {"beeld": k})
	beeldje("draak_leeg", "draak4", {"leeg": true})
	ding("vlag", "vlag", t.x - 11, t.y - 11, 6, {"y": 46, "ms": 170, "blok": false, "schaduw": false})
	for k in [6, 7, 8, 9]: beeldje("vlag#%d" % k, "vlag", {"beeld": k})
	ding("sprei", "sprei", t.x, t.y, 1, {"d": 14, "blok": false, "schaduw": false})
	ding("deur", "torendeur", t.x, t.y + 13, 4, {"als": "deur", "lus": false, "blok": false, "schaduw": false})

# ------------------------------------------------------------------ het podium

func _podium() -> void:
	for s in 2: zet("zuil", ZUIL.x, ZUIL.y + s * M.SPAN, {"y": PH, "los": false, "blok": false})
	zet("lijn", ZUIL.x, ZUIL.y, {"y": PH, "los": false, "blok": false, "schaduw": false, "d": 40})
	for s in 2:
		var n: String = ["doek", "doek_links"][s]
		var p := {"kant": 1 - s * 2}
		ding(n, "doek", ZUIL.x, ZUIL.y + s * M.SPAN, 4, {"als": n, "y": PH, "d": -10, "p": p, "ms": 520, "blok": false})
		for k in [4, 5, 6]: beeldje("%s#%d" % [n, k], "doek", p.merged({"beeld": k}))
	var t := TROON
	zet("troontrede", t.x, t.y, {"y": PH, "los": false, "blok": false})
	var y := PH + 2
	ding("troon", "troon", t.x, t.y, 6, {"y": y, "lus": false, "d": -36, "blok": [t.x - 12, t.y - 14, t.x + 5, t.y + 6]})
	ding("troon_voor", "troonarm", t.x, t.y, 1, {"als": "troon_voor", "y": y, "d": -15, "blok": false, "schaduw": false})
	ding("rek_achter", "rek4", t.x, t.y, 1, {"als": "rek_achter", "y": y, "d": -35, "p": {"kant": 0}, "blok": false, "schaduw": false})
	ding("rek", "rek4", t.x, t.y, 2, {"y": y, "d": -14, "p": {"kant": 1}, "lus": false, "blok": false, "schaduw": false})
	dingen[-1]["vlak"] = [108, 130, 34, 42]                    # de hoge stapel rechts van de troon: links ligt de zitting ervoor
	ding("rek_droog", "niets", t.x, t.y, 1, {"als": "leeg_rek", "y": y, "d": 90, "ms": 260, "blok": false, "schaduw": false})
	for k in 9: beeldje("rek_waai#%d" % k, "droog", {"beeld": k})
	for k in 3: beeldje("rek_droog#%d" % k, "droog", {"beeld": 9 + k})
	# --- het voetlicht
	beeldje("licht_uit", "licht", {})
	for k in 2: beeldje("licht_aan#%d" % k, "licht", {"aan": true, "beeld": k})
	for i in LAMPEN.size(): ding("voetlicht_%d" % (i + 1), "licht", 38, LAMPEN[i], 1, {"als": "licht_uit", "ms": 420, "blok": false})
	for d in dingen:
		if not d.id.begins_with("voetlicht"): continue
		var aan: bool = dag or d.id == "voetlicht_4"
		d["plaat"] = "licht_aan#0" if d.id == "voetlicht_4" else "licht_uit"
		d["beeld"] = ["licht_aan#0", "licht_aan#1"] if d.id == "voetlicht_4" else ["licht_uit"]
		if d.id == "voetlicht_4":
			d["ms"] = 420
			d["lus"] = true
			d["avond"] = "licht_aan#0"

const LAMPEN := [10, 19, 28, 37, 46, 65, 74]

# ------------------------------------------------------------------ de zaal

func _stoel(x: float, z: float, nr: int, opties := {}) -> void:
	zet("stoel", x, z, {"p": {"zaad": nr, "dag": dag}}.merged(opties, true))

func _zaal() -> void:
	# de voorste rij: Brom (zijn stoel staat omgedraaid), Tjilp, en twee voor Ebbe
	ding("stoel_brom", "stoel", RIJ1, 68, 1, {"als": "stoel_brom", "p": {"zaad": 0, "dag": dag, "draai": 2}, "d": -20})
	ding("stoel_tjilp", "stoel", RIJ1, 80, 1, {"als": "stoel_tjilp", "p": {"zaad": 3, "dag": dag}})
	ding("stoel_ebbe_1", "stoel", RIJ1, 91, 1, {"als": "stoel_ebbe", "p": {"zaad": 0, "dag": dag}})
	ding("stoel_ebbe_2", "stoel", RIJ1, 101, 1, {"als": "stoel_ebbe_twee", "p": {"zaad": 2, "dag": dag}})
	# de tweede rij
	ding("stoelen", "stoel", RIJ2, 68, 1, {"als": "stoelen", "p": {"zaad": 1, "dag": dag}})
	_stoel(RIJ2, 80, 2)
	_stoel(RIJ2, 92, 0)
	# --- wie er in de ochtend zit
	ding("rug_ebbe", "niets", RIJ1, 96, 1, {"als": "leeg_ebbe", "d": 1, "ms": 900, "blok": false, "schaduw": false})
	ding("rug_tjilp", "niets", RIJ1, 80, 1, {"als": "leeg_tjilp", "d": 1, "ms": 700, "blok": false, "schaduw": false})
	for k in 2:
		beeldje("rug_ebbe#%d" % k, "rug_ebbe", {"beeld": k})
		beeldje("rug_tjilp#%d" % k, "rug_tjilp", {"beeld": k})
	# --- de kassa, het harnas en het bord
	var q := g(20, 326)
	zet("kassa", q[0], q[1], {"p": {"dag": dag}})
	ding("kassabord", "kassabord", q[0] + 11, q[1], 1, {"y": 24, "d": 6, "blok": false, "schaduw": false})
	q = g(243, 338)
	ding("harnas", "harnas", q[0], q[1], 7, {"p": {"draai": 3}, "lus": false})
	q = g(246, 236)
	ding("sterbord", "pijlbord", q[0], q[1], 1, {"p": {"icoon": "ster", "om": true}})

# ------------------------------------------------------------------ wat het verhaal nodig heeft

const DAS := [[34, 78], [64, 92], [92, 108], [112, 128], [112, 152], [100, 176]]          ## vanaf (60, 180), in pixels

func _verhaal() -> void:
	var q := g(110, 232)
	ding("sporen", "niets", 0, 0, 1, {"als": "leeg_sporen", "ver": true, "schaduw": false})
	ding("das", "das4", q[0], q[1], 1, {"ver": true, "schaduw": false, "p": {"baan": [[-8, -25], [40, -1], [80, 20], [92, 44], [78, 70], [58, 96], [48, 128]], "breed": 7.0, "eind": [true, false]}})
	dingen[-1]["vlak"] = [168, 250, 72, 70]                    # niet tot onder de pijl naar het veld
	ding("gloed", "niets", 0, 0, 1, {"als": "leeg_gloed", "ver": true, "schaduw": false})
	q = g(200, 262)
	ding("vuurvlieg", "vlieg4", q[0], q[1], 6, {"ms": 170, "d": 30, "blok": false, "schaduw": false})
	q = g(186, 196)
	ding("bloem", "niets", q[0], q[1], 1, {"als": "leeg_bloem", "d": 700, "blok": false, "schaduw": false})
	ding("bloem_links", "niets", q[0] - 9, q[1] + 9, 1, {"als": "leeg_bloem_links", "d": 700, "blok": false, "schaduw": false})
	for k in 2: beeldje("vliegbloem#%d" % k, "bloem", {"beeld": k})
	q = g(214, 254)
	ding("boterham", "niets", q[0], q[1], 1, {"als": "leeg_boterham", "d": 20, "blok": false, "schaduw": false})
	for k in 5: beeldje("boterham#%d" % k, "boterham", {"beeld": k})

## Wat zich met de lucht en de sneeuw mengt kan pas als alles getekend is: de warme streep van vlak voor de zon, en de grote poten naar de tweede rij.
func naar_voren(vloer: Array, avond_ = null) -> void:
	if avond_ != null:
		var onder: Image = avond_._naar_image()
		onder.convert(Image.FORMAT_RGBA8)
		for y in 170: for x in b:                              # het spel kleurt een los ding zelf donker: reken dat er eerst af
			var c := onder.get_pixel(x, y)
			onder.set_pixel(x, y, Color((c.r - 0.039) / tint.x, (c.g - 0.031) / tint.y, (c.b - 0.094) / tint.z).clamp())
		platen["gloed_ruine"] = _gloed(onder)
	var grond_ := _naar_image()
	platen["sporen_ruine"] = Sporen.plaat(self, grond_, [["beer", [[122, 358], [128, 334], [150, 314], [186, 298], [222, 282], [226, 262], [204, 250], [186, 252]]]], 0.9)
	super(vloer, avond_)

## Vlak voor de zon: links achter de muur wordt de lucht geel en roze, en de berg vangt het eerste licht.
func _gloed(onder: Image) -> Art.Plaat:
	const EIND := 132
	var rij_: Array = [Palet.GEEL[0], Palet.GEEL[1], Palet.HERFST[1], Palet.HERFST[2], Palet.ROZE[2], Palet.ROZE[3], Palet.LILA[3]]
	var img := Image.create_empty(b, 170, false, Image.FORMAT_RGBA8)
	for y in 170:
		for x in b:
			var i := y * b + x
			var hoog := 124.0 * (1.0 - absf(x - 24.0) / 420.0)
			var t := clampf((EIND - y) / hoog + (Ruis.vlek(x, y * 3, 40.0, 5) - 0.5) * 0.10, 0.0, 1.0)
			var onder_: Color = onder.get_pixel(x, y)
			if _laag[i] == LUCHT:
				if t >= 1.0 or (t > 0.88 and (x + y) % 2): continue
				var v := t * rij_.size()
				var k := mini(int(v), rij_.size() - 1)
				if v - k > 0.72 and (x + y) % 2 == 0 and k < rij_.size() - 1: k += 1
				img.set_pixel(x, y, onder_.lerp(rij_[k], 1.0 if t < 0.55 else (0.8 if t < 0.72 else (0.5 if t < 0.86 else 0.25))))
			elif _laag[i] == VERTE and onder_.r > onder_.b * 0.5:
				var s := roundf(0.42 * clampf(1.15 - (x - 20.0) / 260.0, 0.3, 1.0) * clampf((y - 14.0) / 34.0, 0.45, 1.0) * 12.0) / 12.0
				img.set_pixel(x, y, onder_.lerp(Palet.HERFST[1], s))
	return Art.Plaat.new(img, -o.x, -o.y)

func _lichtjes() -> void:
	lichtje(36, LAMPEN[3], 6, 74)
	lichtje(TOREN.x + 11, TOREN.y + 16, 17, 52)
	lichtje(TOREN.x + 6, TOREN.y + 4, 42, 44)
	lichtje(TROON.x, TROON.y, 24, 62)
	var q := g(46, 312)
	lichtje(q[0], q[1], 0, 46)
	q = g(150, 304)
	lichtje(q[0], q[1], 0, 66)
	# de maan: koel licht op het doek, de stoelen en het harnas
	for l: Array in [[24, 190, 70], [130, 120, 70], [90, 268, 72], [236, 300, 66], [248, 226, 46]]:
		q = g(l[0], l[1])
		lichtje(q[0], q[1], 0, l[2], MAAN)
	if avond: return
	for d in dingen:                                          # geel op een lap is geen lamp: met een eigen avondplaat blijft het in de nacht net zo donker als de rest
		if not d.id in ["das", "sprei", "kassabord"]: continue
		var naam: String = d.beeld[0]
		platen[naam + "@avond"] = uitsnede(platen[naam], pixel(d.x, d.z, d.y))
		d["avond"] = naam + "@avond"
