# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het veld: een wijd, stil sneeuwveld in de langste nacht, met één lantaarn. Alleen in zijn kring is de sneeuw wit, en daar lopen drie sporen doorheen.
## Geen paden en geen wegwijzers: elk spoor is een weg. De nacht is avond.png; de gewone plaat is de dag erna, met een lage zon en half dichte sporen.
const Tex := preload("res://plekken/sporenveld/texturen.gd")
const Mijn := preload("res://plekken/sporenveld/modellen.gd")
const Spoor := preload("res://erbij4/_sporen.gd")
const O := Vector2i(135, 96)

const LAMP := Vector2(114, 234)               ## de voet van de lantaarn, in pixels
const BRUG := Vector2(32, 318)
const KOM := [Vector2(114, 348), 31.0, 19.0] ## het ijs: midden in pixels, halve maten in voxels (langs x en langs z)

const NACHT := ["niet", "zon_op"]
const BOL := ["lot", "droom", "bol"]

## De sporen in pixels: soort en punten.
const GROOT := [["beer", [[212, 172], [212, 184], [204, 197], [186, 206], [160, 211], [134, 208], [106, 210], [80, 219], [68, 234], [76, 247]]], ["beer", [[188, 212], [180, 228], [166, 242], [150, 249]]]]
const KLEIN := [["mol", [[50, 176], [60, 190], [76, 206], [96, 222], [112, 240], [134, 256], [160, 270], [188, 286], [216, 301], [244, 314], [276, 328]]]]
const TOUW_KORT := [["streep", [[106, 220], [96, 236], [84, 248], [64, 255]]]]
const TOUW := [["streep", [[106, 220], [96, 236], [82, 249], [70, 262], [63, 280], [56, 294], [46, 305]]]]
const PLAT := [["gans", [[116, 226], [106, 242], [94, 257], [84, 270], [77, 285], [70, 299], [58, 312]]]]

## Van pixel naar voxel op de vlakke grond.
static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))

static func schuil(id_: String, px: float, py: float, achter := "") -> Dictionary:
	var q := v(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter}

static func b_(naam: String, rij: Array) -> Array:
	return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "Het veld", "gebied": "dorp", "geluid": "sneeuwnacht", "avond": true, "vloer_op_water": true,
		"vloer": vv([[42, 182], [70, 180], [130, 194], [196, 186], [228, 180], [250, 206], [262, 226], [266, 336], [240, 348], [160, 350], [104, 352], [78, 330], [58, 322], [22, 340], [6, 328], [44, 306], [14, 282], [12, 232], [40, 208]]),
		"staan": {"speler": v(108, 282) + [0], "maatje": v(164, 288) + [3], "gast": v(40, 246) + [0], "gast2": v(182, 236) + [3],
			"bij_brug": v(55, 310) + [3], "steiger": v(114, 342) + [3], "kijk": v(222, 292) + [3], "kijk_maatje": v(240, 334) + [3]},
		"eigen_zit": ["gast"],
		"uitgangen": [
			{"id": "gang", "naar": "kristalgang", "vlak": [26, 124, 52, 58], "loop": v(54, 190), "richting": "achter"},
			{"id": "kasteel", "naar": "ruine_toneel", "vlak": [186, 150, 52, 50], "loop": v(212, 192), "richting": "achter"},
			{"id": "markt", "naar": "markt_zaal", "vlak": [0, 302, 46, 58], "loop": v(18, 330), "richting": "links"},
			{"id": "molen", "naar": "molen_deken", "vlak": [226, 294, 44, 60], "loop": v(256, 322), "richting": "rechts"}],
		"grapjes": [
			{"id": "lantaarn", "ding": "lantaarn", "geluid": "tinkel", "zin": "Kom maar dichterbij. Ik brand voor iedereen die 's nachts verdwaalt.",
				"doet": b_("lantaarn", [[1, 160], [2, 160], [1, 160], [2, 900], [0, 100]]),
				"derde_zin": "Zo. Nu ben ik de zon. Heel even.",
				"derde": b_("lantaarn", [[1, 200]]) + [{"deeltjes": "sneeuw"}] + b_("lantaarn", [[3, 180], [4, 180], [5, 180], [6, 180], [3, 180], [4, 180], [5, 180], [6, 180], [3, 180], [4, 180], [5, 180], [6, 180], [0, 100]])},
			{"id": "hoop", "ding": "hoop", "geluid": "stoom", "zin": "Pff. Het rijst hier goed.",
				"doet": [{"schud": 1}, {"geluid": "stoom"}, {"wacht": 400}, {"deeltjes": "sneeuw"}]},
			{"id": "leuning", "ding": "leuning", "vlak": [0, 262, 54, 38], "geluid": "kraak", "zin": "Krak. Ik ben een brug. Of een hek. Kies maar.",
				"doet": b_("leuning", [[1, 160], [2, 420], [1, 160], [2, 420], [1, 140], [0, 100]]),
				"derde_zin": "Wie over mij springt, is een schaap.",
				"derde": b_("leuning", [[3, 420], [4, 190], [5, 240], [6, 190], [7, 700], [0, 100]])},
			{"id": "eend", "ding": "eend", "geluid": "kwak", "zin": "Kwak. Ik slaap op één poot. De andere droomt.",
				"doet": b_("eend", [[2, 1400], [0, 100]]),
				"derde_zin": "Kwak. Nu wissel ik. Slaap lekker, poot.",
				"derde": b_("eend", [[2, 500], [3, 180], [4, 900], [5, 1400], [3, 160], [0, 100]])},
			{"id": "kikker", "ding": "kikker", "geluid": "bubbel", "zin": "Kwaak. Ik lig onder het ijs. Slaap lekker.",
				"doet": b_("kikker", [[3, 400], [4, 360], [3, 260], [4, 360], [3, 500], [5, 1200], [0, 100]])},
			{"id": "bootje", "ding": "bootje", "geluid": "piep", "zin": "Sst. Ik zit muurvast in het ijs. Heerlijk rustig.",
				"doet": b_("bootje", [[1, 160], [2, 160], [1, 160], [2, 160], [3, 900], [4, 600], [3, 500], [0, 100]])}],
		"verstop": [
			schuil("bij_riet", 204, 308),
			schuil("achter_hoop", 24, 214),
			schuil("bij_boom", 238, 274),
			schuil("bij_steen", 212, 270),
			schuil("onder_brug", 60, 336),
			schuil("bij_opening", 80, 183)]}

# ------------------------------------------------------------------ hulpjes

func neer(naam: String, px: float, py: float, op := {}) -> void:
	var q := voxel(px, py)
	zet(naam, roundf(q.x), roundf(q.y), op)

func los(id_: String, naam: String, px: float, py: float, beeld := 1, op := {}) -> void:
	var q := v(px, py)
	ding(id_, naam, q[0], q[1], beeld, op.merged({"als": id_}))

func bouw() -> void:
	tint = Vector3(0.86, 0.91, 0.90)          # niet hoger: wit komt anders boven de 255 uit (_avondkleur)
	maat(270, 360, O)
	var n := "nacht" if avond else ""
	_lucht()
	verte("eigen/%sheuvel" % n, 164, 40, {"zaad": 6})
	verte("eigen/%smarkt" % n, 158, 13, {"zaad": 3, "schuif": 4})
	verte("eigen/%sheuvel" % n, 170, 15, {"zaad": 12})
	grond("eigen/%ssneeuw" % n, 166, {"golf": 3.0})
	# het beekje, met een kom ijs vooraan
	var kom := voxel(KOM[0].x, KOM[0].y)
	var oever := voxel(182, 344)              # tot aan het riet
	var a := voxel(-20, 292)
	var c := voxel(70, 337)
	var beek := samen(strook([[a.x, a.y], [c.x, c.y]], 11), samen(ovaal(kom.x, kom.y, KOM[1], KOM[2]), ovaal(oever.x, oever.y, 12, 12))).ruw(2.2, 11.0, 4)
	vlak(beek, "eigen/%sijs" % n, {"rand": "eigen/%swal" % n, "randbreed": 1.8, "rafel": 0.15})
	na_grond(_op_de_grond)
	# --- ver weg
	neer("kasteel", 172, 172, {"ver": true, "p": {"nacht": avond}})
	neer("molen", 238, 176, {"ver": true, "p": {"nacht": avond}})
	neer("berg", 50, 176, {"ver": true, "p": {"nacht": avond}})
	# --- de lichtjes
	lichtje_px(LAMP.x + 6, LAMP.y + 16, 138, Color("#FFF2DC"))
	lichtje_px(LAMP.x, LAMP.y - 72, 34)
	lichtje_px(51, 160, 30, Color("#A4DAE8"))
	# --- het veld
	los("lantaarn", "lantaarn", LAMP.x, LAMP.y, 7, {"lus": false, "schaduw": false, "blok": false})
	_schaduw_en_blok("lantaarn_vorm", v(LAMP.x, LAMP.y)[0], v(LAMP.x, LAMP.y)[1], {"schaduw": false}, {})
	var l := v(LAMP.x, LAMP.y)
	ding("lampbord", "lampbord", l[0] + 1, l[1], 1, {"y": 13, "d": 2, "blok": false, "schaduw": false})
	platen["lantaarn@avond"] = uitsnede(_plaat("lantaarn", {"aan": true}), Vector2i(pixel(l[0], l[1])))
	dingen[-2]["avond"] = "lantaarn@avond"
	los("boom", "boom", 251, 260, 1)
	los("steen", "steen", 226, 247, 1)
	neer("brug", BRUG.x, BRUG.y, {"blok": false, "los": false})
	var br := v(BRUG.x, BRUG.y)
	ding("leuning", "leuning", br[0] - 7, br[1], 8, {"lus": false, "schaduw": false, "d": -8})
	# --- op en in het ijs
	los("eend", "eend", 78, 340, 2, {"ms": 1100})
	for k in range(2, 6): beeldje("eend#%d" % k, "eend", {"beeld": k})
	los("kikker", "kikker", 116, 347, 3, {"ms": 900, "ver": true})
	for k in range(3, 6): beeldje("kikker#%d" % k, "kikker", {"beeld": k})
	los("bootje", "bootje", 154, 344, 5, {"lus": false})
	los("riet", "riet", 180, 330, 4, {"ms": 420, "blok": false, "schaduw": false})
	# --- wie droomt er: de hoop sneeuw (alleen als Bol een brood is)
	los("hoop", "hoop", 40, 246, 3, {"ms": 420, "d": -6, "blok": false})
	for q: Array in [[0, {"damp": 0}], [1, {"damp": 1}], [2, {"damp": 2}]]: beeldje("hoop#%d" % q[0], "hoop", q[1])
	beeldje("hoop_leeg", "hoop", {"leeg": true, "laag": true})
	los("hoop_voor", "hoop", 40, 246, 1, {"d": 8, "blok": false, "p": {"kant": 1}})
	beeldje("hoop_voor_leeg", "hoop", {"kant": 1, "laag": true})
	los("vuurvlieg", "vlieg", 209, 306, 6, {"ms": 170, "d": 30, "blok": false, "schaduw": false})
	dingen[-1]["lampje"] = 30
	# --- wat zachtjes beweegt
	los("dans", "dans", LAMP.x, LAMP.y, 8, {"ms": 260, "y": 40, "d": 3, "blok": false, "schaduw": false})
	for i in 4:
		var q: Array = [[148, 232], [30, 286], [206, 268], [186, 214]][i]
		los("fonkel%d" % i, "fonkel", q[0], q[1], 4, {"ms": [520, 610, 470, 560][i], "blok": false, "schaduw": false, "ver": true})
		dingen[-1]["beeld"] = range(4).map(func(k): return "fonkel%d#%d" % [i, (k + i) % 4])
	if avond:
		for q in [[120, 24], [182, 74], [96, 58], [252, 92]]: punt(q[0], q[1], Palet.LICHT)
	_sporen()
	# wat er maar even is (telt bij het binnenkomen; het verhaal zet de rest met `toestand`)
	var wanneer := {"sporen_groot": NACHT, "sporen_touw": NACHT, "sporen_klein": NACHT, "kikker": NACHT, "dans": NACHT, "hoop": BOL, "hoop_voor": BOL,
		"vuurvlieg": ["en", ["lot", "vos", "sporenveld"], ["niet", "brom_in_bed"]]}
	for d in dingen: if wanneer.has(d.id): d["als"] = wanneer[d.id]
	vooraan("gras", 262, 366, {"breed": 70, "zaad": 3})
	vooraan("gras", 4, 370, {"breed": 60, "zaad": 6})

func lichtje_px(px: float, py: float, straal: int, kleur := Palet.LICHT_D) -> void:
	lichtjes.append([Vector2i(int(px), int(py)), straal, kleur])

func _lucht() -> void:
	# de nachtkleuren gaan in het spel nog eens door de nacht heen: hier staan ze dus lichter
	lucht("ochtend", 168, {"zon": Vector2i(226, 74), "maan": Vector2i(230, 66),
		"avond": [Color("#434C93"), Color("#4B569E"), Color("#5661A8"), Color("#646EB2"), Color("#767DBC"), Color("#8C8EC6"), Color("#A8A2CE")]})

# ------------------------------------------------------------------ sporen

## Overdag liggen de sporen er half dicht bij. 's Nachts zijn het losse dingen: het zijn de wegen, en je kunt erop tikken.
func _op_de_grond() -> void:
	if avond: return
	# de zon staat laag: een lange schaduw van de lantaarn, schuin over het veld
	for i in range(3, 96):
		var m := LAMP + Vector2(-i, i * 0.30)
		var half := 2.0 if i < 70 else 8.0 - absf(i - 82) * 0.55
		for y in range(-int(half), int(half) + 1): punt(int(m.x), int(m.y) + y, Tex.S[4], 0.75)
	for lijn: Array in GROOT + KLEIN + TOUW + PLAT:
		var veld := _veld([lijn])
		for q: Vector2i in veld:
			if Ruis.wolk(q.x, q.y * 2.0, 14.0, 22) < 0.46 or not _op_sneeuw(q): continue
			punt(q.x, q.y, Tex.S[4] if veld[q] > 0 else Tex.S[0], 0.55)

func _op_sneeuw(q: Vector2i) -> bool:
	return q.x >= 0 and q.y >= 168 and q.x < b and q.y < h and _laag[q.y * b + q.x] == 2

func _veld(lijnen: Array) -> Dictionary:
	var veld := {}
	for l: Array in lijnen:
		var punten: Array = l[1].map(func(q): return voxel(q[0], q[1]))
		if l[0] in ["streep", "mol"]: Spoor._geul(self, veld, punten, 1.7 if l[0] == "streep" else 0.42, l[0] == "mol")
		if Spoor.PAS.has(l[0]): Spoor._passen(self, veld, l[0], punten)
	var rand := {}
	for q: Vector2i in veld:
		for s: Vector2i in [Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(0, 1)]:
			if veld[q] == 2 and not veld.has(q + s): rand[q + s] = -1
	veld.merge(rand)
	return veld

## Een spoor als los plaatje: in de lichtkring blauw op wit, erbuiten donker met een lichte rand, zodat je het kunt volgen.
func _spoorplaat(lijnen: Array) -> Art.Plaat:
	var veld := _veld(lijnen)
	var r := Rect2i()
	var goed: Array = []
	for q: Vector2i in veld:
		if q.x < 0 or q.x >= b or q.y < 172 or q.y >= h: continue
		goed.append(q)
		r = Rect2i(q, Vector2i.ONE) if goed.size() == 1 else r.expand(q).expand(q + Vector2i.ONE)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q: Vector2i in goed:
		var licht := Tex.kring(q) < 1.0
		var d: int = veld[q]
		var k: Color = (Color("#4C6CD6") if d == 2 else (Color("#8FA9F0") if d == 1 else Color("#FFFFFF"))) if licht else (Color("#5F689C") if d == 2 else (Color("#7F89BC") if d == 1 else Color("#DCEBFA")))
		img.set_pixelv(q - r.position, k)
	return Art.Plaat.new(img, r.position.x - o.x, r.position.y - o.y)

func _sporen() -> void:
	platen["sporen_groot"] = _spoorplaat(GROOT)
	platen["sporen_touw"] = _spoorplaat(TOUW_KORT + PLAT)
	platen["sporen_touw_door"] = _spoorplaat(TOUW + PLAT)
	platen["sporen_klein"] = _spoorplaat(KLEIN)
	for q: Array in [["sporen_groot", [138, 190, 62, 34]], ["sporen_touw", [60, 240, 44, 48]], ["sporen_klein", [118, 246, 60, 34]]]:
		dingen.append({"id": q[0], "plaat": q[0], "x": 0, "z": 0, "y": 0, "d": 0, "ver": true, "beeld": [q[0]], "ms": 0, "lus": false, "vlak": q[1]})
