# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## Mutsen voor de sla (schermen/mutsen): de bedden en elk getal van 0 tot en met 99 zonder beeld, de voorste rij en de zijkant die los te tellen zijn, en
## het spel met een vinger: uitgespeeld op telefoon en tablet, elke andere uitkomst, de drie hints, weg en terug.

const R := preload("res://schermen/mutsen/regels.gd")
const T := preload("res://schermen/mutsen/tuin.gd")
const Kas := preload("res://schermen/mutsen/tuin_kas.gd")
const TABLET := Vector2i(540, 720)
const BEDJE := {"opgaven": [[3, 5], [4, 7]]}

func leg(in_: Dictionary, stand := {}, maat := KLEIN) -> Speelvorm:
	h = await hoofd(maat)
	return erop(in_, stand)

func erop(in_: Dictionary, stand := {}) -> Speelvorm:
	uit = []
	bewaard = []
	var hints: Array = JSON.parse_string(FileAccess.get_file_as_string("res://schermen/mutsen/los.json"))[0]["hints"].map(func(z: Array) -> Dictionary: return {"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]})
	var b := h.leg_op("mutsen", {"id": "mutsen", "in": in_, "stand": stand, "hints": hints, "speler": "hond@speler", "maatje": "muis@komma"}) as Speelvorm
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	b.bewaar.connect(func(s: Dictionary) -> void: bewaard.append(s))
	return b

## Een haal met de pen is geen knop: die hoeft niet zo groot te zijn.
func _midden(naam: String) -> Vector2:
	if not naam.begins_with("pen_"): return super(naam)
	var r: Array = st()["knoppen"].get(naam, [-9, -9, 0, 0])
	return Vector2(r[0] + r[2] * 0.5, r[1] + r[3] * 0.5)

func deel(b: Speelvorm, wat: String) -> bool: return b.deel == wat and not b.bezig and not b.strook.zegt()

## Schrijft n met de vinger, en leest de zin.
func schrijf(b: Speelvorm, n: int) -> void:
	await speel_uit(b, 0, 0, func() -> bool: return deel(b, "schrijven"))
	b.vlak._wil = n
	b.vlak._leg()
	await speel_uit(b, 0, 0, func() -> bool: return deel(b, "lezen") and b.strook.leest())
	gelijk(b.getal, n, "op het bordje staat wat het kind schreef")

# ------------------------------------------------------------------ zonder beeld

func test_de_bedden() -> void:
	var alle: Array = R.BEDDEN[0] + R.BEDDEN[1] + R.BEDDEN[2]
	gelijk([alle.size(), alle.map(R.naam).reduce(func(a: Dictionary, n: String) -> Dictionary: return a.merged({n: 1}), {}).size()], [25, 25], "25 bedden, elk een keer")
	for b: Array in alle: waar(b[0] <= b[1] and b[0] in [2, 3, 4, 5] and b[1] <= 10 and R.hoeveel(b) in range(12, 51), "%s mag" % [b])
	gelijk(R.keur({"opgaven": [[4, 7], [3, 5]]}), [], "keur")
	for mis: Dictionary in [{"opgaven": [[6, 7]]}, {"opgaven": []}, {"opgaven": ["4x7"]}, {"kies": 0}]: waar(not R.keur(mis).is_empty(), "keur ziet %s" % mis)

func test_kiezen() -> void:
	for zaad in range(1, 301):
		var in_ := {"zaad": zaad, "kies": 3, "ging": ["2x6", "4x7"]}
		var o := R.opgaven(in_)
		gelijk(o, R.opgaven(in_), "zelfde zaad, zelfde bedden")
		gelijk(R.keur({"opgaven": o}), [], "zaad %d" % zaad)
		for i in 3: waar(R.BEDDEN[i].has(o[i]) and not R.naam(o[i]) in in_["ging"], "stap %d, en niet wat al ging" % i)
		gelijk(R.los_op(in_).size(), 7, "per bed schrijven en lezen, en een laatste zin")
	waar(R.opgaven({"zaad": 3, "ging": (R.BEDDEN[0] + R.BEDDEN[1] + R.BEDDEN[2]).map(R.naam)}).size() == 3, "alles al gehad: gewoon weer drie")
	var o := R.opgaven({"kies": 5})
	for i in 5: gelijk(o.find(o[i]), i, "nooit twee keer hetzelfde bed")

func test_elk_getal() -> void:
	for l: Array in R.BEDDEN: for b: Array in l:
		for n in 100:
			var u := R.uitkomst(b, n)
			waar(u == "klopt" if n == R.hoeveel(b) else u in ["rij", "weinig", "over", "sneeuw"], "%s met %d" % [b, n])
			waar(not R.zeg(b, n, 0).is_empty(), "er is altijd iets te zeggen")
			var weg := {}
			for i in n: weg[str(R.waar(b, i, n))] = true
			gelijk(weg.size(), n, "elke muts een eigen plek")
	for q: Array in [[21, "rij"], [27, "weinig"], [0, "weinig"], [28, "klopt"], [29, "over"], [34, "over"], [35, "sneeuw"], [99, "sneeuw"]]: gelijk(R.uitkomst([4, 7], q[0]), q[1], "4 rijen van 7, %d mutsen" % q[0])
	for q: Array in [[29, "wil hem wel"], [30, "nu twee"], [34, "nu drie"]]: waar(str(R.zeg([4, 7], q[0], 0)[0][3]).contains(q[1]), "wat Knol zegt klopt met de slak: %d" % q[0])

## Van wat je moet tellen is nooit meer dan een kwart bedekt, en alles staat in beeld.
func test_de_rand_is_te_tellen() -> void:
	for l: Array in R.BEDDEN: for q: Array in l:
		var b := T.Bed.new(q)
		var tuin := T.new()
		var bol := func(p: Vector2, r: int, c: int) -> bool: return ((p - b.krop(r, c) + Vector2(0, 10)) / Vector2(12.5, 10.5)).length() <= 1.0
		for r in b.rijen: for c in (b.lang if r == 0 else 1):
			var vol := 0
			var weg := 0
			for x in range(-13, 14): for y in range(-21, 2):
				var p := b.krop(r, c) + Vector2(x, y)
				if not bol.call(p, r, c): continue
				vol += 1
				var hoog := b.onder() - 14.0 - p.y
				if (r == 0 and c + 1 < b.lang and bol.call(p, 0, c + 1)) or (r > 0 and (bol.call(p, r - 1, 0) or hoog >= 0.0 and hoog < (b.rijen - 1) * 16 + 10 and p.x > tuin._doek_x(b, hoog))): weg += 1
			waar(weg * 4 <= vol, "%s: krop %d,%d is voor %d van de %d bedekt" % [q, r, c, weg, vol])
			waar(Rect2(0, -187, 270, 187).encloses(Rect2(b.krop(r, c) - Vector2(12, 21), Vector2(24, 22))), "%s: krop %d,%d staat in beeld" % [q, r, c])
		tuin.free()

# ------------------------------------------------------------------ op het scherm

func test_uitspelen_op_telefoon_en_tablet() -> void:
	for maat: Vector2i in [KLEIN, TABLET]:
		var b := await leg({"zaad": 7}, {}, maat)
		await volgende(b)
		past(h, str(maat))
		var bedden: Array = b.opgaven
		waar(await speel_uit(b, 2), "speelt uit, met twee keer nog eens tellen")
		gelijk(uit[0]["uit"], "goed", "goed")
		gelijk(uit[0]["gevonden"], bedden.map(func(q: Array) -> String: return "mutsen/%s/zelf" % R.naam(q)), "drie bedden, zelf gedaan")
		ruim_op()

## Het toneel in de kas van Knol: hetzelfde spel, en geen muts vliegt door het glas. Ook na het rijm, als het buiten winter is.
func test_in_de_kas() -> void:
	gelijk(R.keur(BEDJE.merged({"toneel": "kas"})), [], "keur")
	waar(not R.keur({"toneel": "maan"}).is_empty(), "een toneel dat er niet is")
	for jaar: String in ["binnensneeuw", "winter"]: for maat: Vector2i in [KLEIN, TABLET]:
		Platen.zet_jaar(jaar)
		var b := await leg(BEDJE.merged({"toneel": "kas"}), {}, maat)
		await volgende(b)
		waar(b.tuin is Kas, "de kas")
		past(h, "%s %s" % [jaar, maat])
		for i in 99:
			var p: Vector2 = b.tuin._hoogste(i, fmod(i * 0.618, 1.0))
			waar(p.y - 17.0 > Kas.dak(p.x) and p.x > 14.0 and p.x < 256.0, "muts %d blijft onder het dak" % i)
		waar(await speel_uit(b, 1), "speelt uit")
		gelijk(uit[0]["gevonden"], ["mutsen/3x5/zelf", "mutsen/4x7/zelf"], "en telt net zo")
		ruim_op()
	Platen.zet_jaar("")
	var los := await leg({"opgaven": [[4, 7]]})
	waar(not los.tuin is Kas, "zonder `toneel` is het de tuin bij nacht")
	ruim_op()
	var verhaal: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/aflevering3/aflevering.json"))
	gelijk(verhaal["spelen"]["mutsen_bed"]["in"].get("toneel"), "kas", "in aflevering 3 ligt de sla binnen")

## Wat over de sla ligt heet overal een deken: de doek is van Krul.
func test_het_is_een_deken() -> void:
	var hints: Array = JSON.parse_string(FileAccess.get_file_as_string("res://schermen/mutsen/los.json"))[0]["hints"]
	for z: String in R.teksten({}).map(func(q: Array) -> String: return q[1]) + hints.map(func(q: Array) -> String: return q[3]): waar(not "doek" in z.to_lower(), z)

func test_elk_ander_getal_is_een_grap() -> void:
	var b := await leg({"opgaven": [[4, 7]]})
	for q: Array in [[21, "Eén hele rij"], [20, "Brr!"], [30, "nu twee"], [70, "Het sneeuwt"]]:
		await schrijf(b, q[0])
		await stap({"lees": 1})
		await speel_uit(b, 0, 0, func() -> bool: return b.deel == "gooien" and b.strook.zegt())
		waar(str(st()["tekst"]).contains(q[1]), "%d: %s" % [q[0], st()["tekst"]])
		gelijk(b.tuin.bed().plek.size(), q[0], "er vlogen precies zoveel mutsen")
		past(h, str(q))
	gelijk(b.hint_nr, 1, "na drie keer zegt Komma waar je kunt kijken")
	await schrijf(b, 28)
	waar(await speel_uit(b), "en daarna gewoon goed")
	gelijk(uit[0]["gevonden"], ["mutsen/4x7/hulp"], "met hulp")
	ruim_op()

func test_de_hints() -> void:
	var b := await leg(BEDJE)
	await speel_uit(b, 0, 0, func() -> bool: return deel(b, "schrijven"))
	for i in 3:
		await stap({"tik": "hint"})
		gelijk([st()["los"], b.strook.bezig()], [b.hints[i]["tekst"], false], "hint %d staat op het toneel, en het kind kan gewoon schrijven" % (i + 1))
		await beelden(12)
	gelijk([b.hint_nr, b.tuin.hulp, b.getal], [3, 3, -1], "de getallen staan achter de rijen, het laatste schrijft het kind")
	await speel_uit(b, 0, 0, func() -> bool: return b.nr == 1 and deel(b, "schrijven"))
	gelijk([b.hint_nr, b.tuin.hulp], [0, 0], "bij het volgende bed begint de hulp weer vooraan")
	await speel_uit(b)
	gelijk(uit[0]["gevonden"], ["mutsen/3x5/hulp", "mutsen/4x7/zelf"], "met hulp, en zelf")
	ruim_op()

func test_weg_en_terug() -> void:
	var b := await leg(BEDJE)
	await speel_uit(b, 0, 0, func() -> bool: return b.nr == 1 and deel(b, "lezen") and b.strook.leest())
	await tik("weg")
	gelijk(uit, [{"weg": true, "gevonden": ["mutsen/3x5/zelf"]}], "wat lukte telt, ook halverwege")
	var bleef: Dictionary = JSON.parse_string(JSON.stringify(bewaard[-1]))
	await beelden(3)
	b = erop({"zaad": 99}, bleef)
	await beelden(3)
	gelijk([b.opgaven, b.nr, b.getal, b.deel], [[[3, 5], [4, 7]], 1, 28, "lezen"], "zelfde bedden, zelfde bordje")
	gelijk(b.tuin.bedden[0].fase, "slaap", "het eerste bed slaapt nog")
	await speel_uit(b)
	gelijk(uit[0]["gevonden"], ["mutsen/4x7/zelf"], "alleen wat er nu bij kwam")
	ruim_op()

func test_een_kapotte_stand() -> void:
	h = await hoofd(KLEIN)
	for kapot: Dictionary in [{"opgaven": "nee", "nr": {}}, {"opgaven": [[9, 9]], "nr": 7}, {"opgaven": [[4, 7]], "nr": 80, "getal": [], "anders": "x"}, {"opgaven": [[4, 7]], "nr": -3, "getal": 1000}]:
		var b := erop({"zaad": 1}, kapot)
		await beelden(4)
		waar(b.nr in [0, 1] and b.getal <= 99 and R.keur({"opgaven": b.opgaven}).is_empty(), "onzin in de opslag: %s" % kapot)
		h.terug()
		await beelden(2)
	ruim_op()

func test_tellen_met_je_vinger() -> void:
	var b := await leg({"opgaven": [[3, 5]]})
	await speel_uit(b, 0, 0, func() -> bool: return deel(b, "schrijven"))
	for c in 5:
		var p: Vector2 = b.tuin.position + (b.tuin.bed().krop(0, c) - Vector2(0, 9)) * b.tuin.scale
		vinger(p, true)
		vinger(p, false)
	gelijk(b.tuin._geteld.size(), 5, "vijf kroppen op de voorste rij")
	ruim_op()

func test_liggend() -> void:
	for maat in BOEK: for toneel: String in ["tuin", "kas"]:
		var b := await leg(BEDJE.merged({"toneel": toneel}), {}, maat)
		waar(await speel_liggend(b, [], "%s op %s" % [toneel, maat], 1, toneel == "kas"), "%s speelt uit op %s" % [toneel, maat])
		ruim_op()

## Draait het toestel midden in het schrijven, dan staat wat er al stond er nog.
func test_draaien_onder_het_schrijven() -> void:
	var b := await leg({"opgaven": [[4, 7]]}, {}, BOEK[0])
	await speel_uit(b, 0, 0, func() -> bool: return b.deel == "schrijven" and b.vlak._lijnen.size() == 3)
	var n: int = b.vlak._lijnen.size()
	waar(n > 0, "er staat iets")
	for maat in [Vector2i(480, 640), Vector2i(360, 640), BOEK[1], BOEK[0]]:
		await draai(maat)
		gelijk(b.vlak._lijnen.size(), n, "de lijnen staan er nog op %s" % maat)
		for l: PackedVector2Array in b.vlak._lijnen: for p in l: waar(b.vlak.hokje(0).merge(b.vlak.hokje(1)).grow(2.0).has_point(p), "in een hokje op %s: %s" % [maat, p])
	await speel_uit(b, 0, 0, func() -> bool: return b.getal >= 0)
	gelijk(b.getal, 28, "en het getal is goed te lezen")
	waar(await speel_uit(b), "speelt uit")
	ruim_op()
