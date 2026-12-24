# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## De letter is weg (schermen/letterbord): de borden zonder beeld, elk bord uitgespeeld met zet(), een kras die wegwaait, de drie hints, weg en terug.

const R := preload("res://schermen/letterbord/regels.gd")

func los() -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://schermen/letterbord/los.json"))[0]

func leg(in_: Dictionary, stand := {}, maat := KLEIN) -> Speelvorm:
	h = await hoofd(maat)
	uit = []
	bewaard = []
	PratendPortret.figuren = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/aflevering1/aflevering.json"))["figuren"]
	return erop(in_, stand)

func erop(in_: Dictionary, stand := {}) -> Speelvorm:
	var hints: Array = los()["hints"].map(func(z: Array) -> Dictionary: return {"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]})
	var b := h.leg_op("letterbord", {"id": "letterbord", "in": in_, "stand": stand, "hints": hints, "speler": "hond@speler", "maatje": "muis@komma"}) as Speelvorm
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	b.bewaar.connect(func(s: Dictionary) -> void: bewaard.append(s))
	return b

## Een haal met de pen begint en eindigt op een punt, geen knop: die hoeft niet zo groot te zijn.
func _midden(naam: String) -> Vector2:
	if not naam.begins_with("pen_"): return super(naam)
	var r: Array = st()["knoppen"].get(naam, [-9, -9, 0, 0])
	return Vector2(r[0] + r[2] * 0.5, r[1] + r[3] * 0.5)

func test_de_borden() -> void:
	for id: String in R.BORDEN:
		gelijk(R.keur({"borden": [id]}), [], id)
		var g := R.gat(id)
		var w: String = R.BORDEN[id]["na"].split(" ")[g.x]
		gelijk(w[g.y], R.BORDEN[id]["letter"], id + ": het gat zit bij de letter")
	waar(not R.keur({"borden": ["stok", "stok"]}).is_empty(), "twee keer dezelfde letter mag niet")
	waar(not R.keur({"borden": ["boom"]}).is_empty(), "een bord dat er niet is")

func test_kiezen() -> void:
	var gezien := {}
	for zaad in range(1, 301):
		var in_: Dictionary = los()["in"].merged({"zaad": zaad})
		gelijk(R.keur(in_), [], "zaad %d" % zaad)
		var o := R.opgaven(in_)
		gelijk(o, R.opgaven(in_), "zelfde zaad, zelfde borden")
		gelijk(o.size(), 3, "drie borden")
		for b: Dictionary in o:
			gezien[b["id"]] = true
			waar(not R.BORDEN[b["id"]].has("verhaal"), "%s hoort in een verhaal" % b["id"])
	gelijk(gezien.size(), 10, "alle tien komen langs")
	for zaad in 20:
		var o := R.opgaven({"zaad": zaad, "letters": {"t": 1, "l": 3, "s": 1, "r": 2, "k": 1}}).map(func(b: Dictionary) -> String: return R.BORDEN[b["id"]]["letter"])
		o.sort()
		gelijk(o, ["i", "n", "p"], "eerst de letters die het kind nog niet schreef")
		gelijk(R.opgaven({"zaad": zaad, "ging": R.BORDEN.keys()}).size(), 3, "alles al gehad: gewoon weer drie")
		waar(not R.opgaven({"zaad": zaad, "ging": ["stok", "klok", "kast"]}).any(func(b: Dictionary) -> bool: return b["id"] in ["stok", "klok", "kast"]), "wat al ging komt later")

## Het kale plekje staat op zijn plaats, ook op een smal bord, en voor en na breken op dezelfde plek af.
func test_het_plekje() -> void:
	h = await hoofd()
	var bord: Control = load("res://schermen/letterbord/bord.gd").new()
	_vp.add_child(bord)
	for id: String in R.BORDEN: for breed: float in [250.0, 336.0, 500.0]:
		bord.hang(R.BORDEN[id]["na"], R.gat(id))
		bord.leg(breed)
		var los_: float = bord.gat_vak().get_center().x
		bord.sluit()
		waar(absf(bord.gat_vak().get_center().x - los_) < 8.0, id + ": staat de letter er, dan schuift het woord dicht")
		bord.hang(R.BORDEN[id]["na"], R.gat(id))
		bord.leg(breed)
		waar(bord.size.x <= breed + 1.0 and bord._rijen.size() <= (3 if breed < 300.0 else 2), "%s past op %d: %s" % [id, breed, bord.size])
		var vak: Rect2 = bord.gat_vak()
		waar(Rect2(Vector2.ZERO, bord.size).encloses(vak) and vak.has_area(), "%s: het plekje ligt op het bord: %s" % [id, vak])
		for kier: float in [0.0, 1.0]:
			var tekst := ""
			for p: Array in bord._stukken(kier): if not p[2] or kier == 1.0: tekst += ("" if tekst == "" or p[4] == R.gat(id).x and p[1] != R.BORDEN[id]["na"].split(" ")[p[4]].left(R.gat(id).y) else " ") + p[1]
			gelijk(tekst, R.BORDEN[id]["na" if kier == 1.0 else "voor"], "%s: wat er staat" % id)
	bord.free()
	ruim_op()

func test_elk_bord_uitspelen() -> void:
	for id: String in R.BORDEN:
		for maat: Vector2i in [KLEIN, Vector2i(540, 720)]:
			var b := await leg({"borden": [id]}, {}, maat)
			await beelden(4)
			past(h, id + " lezen")
			await speel_uit(b, 0, 0, func() -> bool: return b.deel == "schrijft" and not b.bezig)
			past(h, id + " schrijven")
			waar(b._bord.position.y + b._bord.size.y < b._vlak.position.y and Rect2(Vector2.ZERO, b.size).encloses(Rect2(b._vlak.position, b._vlak.size)), "%s: het bord en het vlak passen" % id)
			waar(await speel_uit(b, 0 if maat == KLEIN else 2), id + " speelt uit")
			gelijk(uit[0].get("uit") if not uit.is_empty() else null, "goed", id)
			if maat == KLEIN: waar("letters/%s/hoofd" % R.BORDEN[id]["letter"] in uit[0].get("gevonden", []) and "letterbord/%s/zelf" % id in uit[0]["gevonden"], "%s: gemeld: %s" % [id, uit])
			else: waar("letterbord/%s/hulp" % id in uit[0].get("gevonden", []), "%s: er waaide iets weg: %s" % [id, uit])
			ruim_op()

func test_een_ronde_met_begin_en_slot() -> void:
	var b := await leg(los()["in"].merged({"zaad": 4, "letters": {"t": 1, "l": 2, "s": 1, "k": 3}}))
	await beelden(3)
	gelijk(st().get("tekst"), los()["in"]["begin"][0][3], "Komma begint")
	waar(await speel_uit(b), "speelt uit")
	gelijk(uit[0]["gevonden"].size(), 6, "drie borden, drie letters: %s" % [uit])
	ruim_op()

func test_weg_en_terug() -> void:
	var in_ := {"borden": ["slak", "bank"]}
	for tot: String in ["schrijf", "na"]:
		var b := await leg(in_)
		await speel_uit(b, 0, 0, func() -> bool: return b.nr == 1 and b.stap == tot and not b.bezig)
		await tik("weg")
		waar(uit[0].get("weg", false), "weggaan mag")
		waar("letters/k/hoofd" in uit[0]["gevonden"], "wat lukte is gemeld")
		var stand: Dictionary = JSON.parse_string(JSON.stringify(bewaard[-1]))
		await beelden(3)
		uit = []
		b = erop(in_, stand)
		await beelden(4)
		gelijk([b.nr, b.stap], [1, tot], "verder waar je was")
		waar(await speel_uit(b), "en uit te spelen")
		waar(not "letters/k/hoofd" in uit[0].get("gevonden", []), "de letter van de vorige keer telt niet nog eens")
		ruim_op()

func test_een_kapotte_stand() -> void:
	for kapot: Dictionary in [{"borden": "stok"}, {"borden": [{"id": "boom"}]}, {"borden": [{"id": "slak", "gelezen": false}], "nr": 99, "stap": 3, "hulp": "ja"}, {"borden": [], "nr": []}]:
		var b := await leg({"borden": ["slak"]}, kapot)
		await beelden(3)
		gelijk([b.nr, b.stap], [0, "lees"], "onzin in de opslag: het begint gewoon")
		waar(await speel_uit(b), "en is uit te spelen")
		ruim_op()

func test_drie_hints_onder_het_schrijven() -> void:
	var b := await leg({"borden": ["klok"], "letters": {"l": 5}})
	await speel_uit(b, 0, 0, func() -> bool: return b.deel == "schrijft" and not b.bezig)
	gelijk(b._vlak.hoe, "hoofd", "eerst alleen een leeg plekje")
	for i in 3:
		await tik("hint")
		gelijk([b.hint_nr, st()["los"], b.strook.bezig()], [i + 1, los()["hints"][i][3], false], "hint %d staat op het toneel" % (i + 1))
		waar(not Rect2(b._losse.position, b._losse.size).intersects(Rect2(b._vlak.position, b._vlak.size)) and not Rect2(b._losse.position, b._losse.size).intersects(Rect2(b._bord.position, b._bord.size)), "en dekt het vlak en het bord niet af")
		gelijk(b._vlak.hoe, "hoofd" if i == 0 else "over", "hint %d: hoeveel er te zien is" % (i + 1))
	waar(await speel_uit(b), "en dan schrijft het kind hem zelf")
	waar("letterbord/klok/hulp" in uit[0]["gevonden"], "met hulp")
	ruim_op()

func test_een_bord_dat_al_gelezen_is() -> void:
	var b := await leg({"borden": [{"id": "bril", "gelezen": true}]})
	for i in 30: if b.deel != "schrijft": await beelden()
	gelijk(b.deel, "schrijft", "meteen de letter")
	waar(await speel_uit(b), "speelt uit")
	ruim_op()

## Met een kras erdoorheen is de s van `kast` geen s: die waait dan pas na twee tellen weg, en zo lang wacht een proef niet.
func test_liggend() -> void:
	for id: String in R.BORDEN: for maat in BOEK:
		if maat == BOEK[1] and not id in ["kaars", "kast", "boot"]: continue
		var b := await leg({"borden": [id]}, {}, maat)
		await beelden(4)
		await speel_uit(b, 0, 0, func() -> bool: return b.deel == "schrijft" and not b.bezig)
		var bord := Rect2(b._bord.position, b._bord.size)
		var vlak := Rect2(b._vlak.position, b._vlak.size)
		waar(b.bladzij_rechts().encloses(bord) and b.bladzij_rechts().encloses(vlak), "%s op %s: het bord en het vlak liggen rechts: %s %s" % [id, maat, bord, vlak])
		waar(vlak.size.x >= 330.0 and vlak.size.y >= 340.0, "%s op %s: het vlak is ruim: %s" % [id, maat, vlak.size])
		await tik("hint")
		var los_ := Rect2(b._losse.position, b._losse.size)
		waar(b._losse.visible and b.bladzij_rechts().encloses(los_) and not los_.intersects(vlak) and not los_.intersects(bord), "%s op %s: de hint past tussen het bord en het vlak: %s" % [id, maat, los_])
		waar(await speel_liggend(b, [], "%s op %s" % [id, maat], int(id != "kast"), id == "slak"), "%s speelt liggend uit" % id)
		ruim_op()

## Draait het toestel midden in een letter, dan staat er nog wat er al stond, ook als hij wordt overgetrokken.
func test_draaien_onder_het_schrijven() -> void:
	for hoe: String in ["hoofd", "over"]:
		var b := await leg({"borden": ["slak"]}, {}, BOEK[0])
		await speel_uit(b, 0, 0, func() -> bool: return b.deel == "schrijft" and not b.bezig)
		if hoe == "over": b._vlak.vraag("k", "over")
		await stap(st()["spel"]["zet"])
		await stap(st()["spel"]["zet"])
		var n: int = b._vlak._lijnen.size()
		waar(n > 0, "er staat iets")
		for maat in [Vector2i(480, 640), BOEK[1], Vector2i(360, 640), BOEK[0]]:
			await draai(maat)
			gelijk(b._vlak._lijnen.size(), n, "%s op %s: het staat er nog" % [hoe, maat])
		waar(await speel_uit(b), "en de letter is af te maken")
		ruim_op()
