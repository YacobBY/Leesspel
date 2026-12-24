# SPDX-License-Identifier: GPL-3.0-or-later
extends VormProef
## De stokken van Flap: de regels op elke opgave die kan, en het spel uitgespeeld op drie maten, met omwegen, hints, weg en terug, en een kapotte stand.

const Regels := preload("res://schermen/stokken/regels.gd")
const MATEN := [Vector2i(360, 640), Vector2i(390, 844), Vector2i(540, 720)]

func los() -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://schermen/stokken/los.json"))[0]

func leg(in_ := {}, stand := {}, meer := {}, maat := MATEN[0]) -> Speelvorm:
	h = await hoofd(maat)
	uit = []
	bewaard = []
	var g := los()
	var hints: Array = g["hints"].map(func(z: Array) -> Dictionary: return {"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]})
	var b := h.leg_op("stokken", {"id": "stokken", "in": g["in"].merged(in_, true), "stand": stand, "hints": hints}.merged(meer, true)) as Speelvorm
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	b.bewaar.connect(func(s: Dictionary) -> void: bewaard.append(s))
	await beelden(3)
	return b

## Tikt door tot het kind stokken mag leggen.
func tot_leggen(b: Speelvorm) -> void:
	await speel_uit(b, 0, 0, func() -> bool: return b.deel == "leggen" and not b.bezig and not b.strook.bezig())

# ------------------------------------------------------------------ de regels

func test_elke_opgave_is_goed_en_te_doen() -> void:
	var per_stap := [{}, {}, {}, {}]
	for zaad in range(1, 301):
		var in_ := {"zaad": zaad, "keer": zaad % 3}
		var alle := Regels.opgaven(in_)
		gelijk(alle, Regels.opgaven(in_), "zelfde zaad, zelfde opgaven")
		gelijk(Regels.keur({"opgaven": alle}), [], "zaad %d" % zaad)
		gelijk(alle.map(func(o: Array) -> int: return Regels.stap_van(o)), [1, 2, 3], "zaad %d: heen, over het tiental, terug" % zaad)
		if in_["keer"] == 0: waar(Regels.rijtje(alle[1][0], alle[1][1])["kt"] == 0 and Regels.aantal(Regels.rijtje(alle[1][0], alle[1][1])) <= Regels.ZES, "de eerste keer kan het gewoon: %s" % [alle[1]])
		for o: Array in alle:
			per_stap[Regels.stap_van(o)][o] = true
			var ligt := Regels.rijtje(o[0], o[1])
			waar(Regels.aantal(ligt) in range(3, 7), "%s: %s" % [o, ligt])
			var weg := Regels.loop(o[0], ligt)
			gelijk([weg.size(), weg[-1][1]], [Regels.aantal(ligt), o[1]], "%s komt uit, zonder natte poten" % [o])
		gelijk(Regels.los_op(in_).filter(func(z: Dictionary) -> bool: return z == {"tik": "klaar"}).size(), 3, "drie keer klaar")
	for i in [1, 2, 3]: waar(per_stap[i].size() > 100, "stap %d: %d verschillende" % [i, per_stap[i].size()])
	gelijk(Regels.keur(los()["in"]), [], "los.json")
	waar(not Regels.keur({"opgaven": [[20, 34]]}).is_empty() and not Regels.keur({"opgaven": [[11, 16]]}).is_empty() == false and not Regels.keur({"opgaven": [[14, 69]]}).is_empty() == Regels.rijtje(14, 69).is_empty(), "keur ziet een nul en wat niet kan")

func test_wat_dit_kind_al_kon_komt_later() -> void:
	for zaad in range(1, 60):
		var o: Array = Regels.opgaven({"zaad": zaad, "ging": ["12", "13", "21", "22", "23", "31"]})[0]
		gelijk(o[1] - o[0], 32, "alleen 32 is er nog niet geweest")
	gelijk(Regels.opgaven({"zaad": 3, "ging": Regels.STAPPEN[0][0].map(func(d: int) -> String: return str(d))}).size(), 3, "alles gehad: gewoon weer")
	var gehad := {}
	for keer in 4: for nr in 3: gehad[Regels.brief({"keer": keer}, nr)] = true
	gelijk(gehad.size(), Regels.BRIEVEN.size(), "alle brieven komen langs")

func test_elke_verdeling_van_zes_stokken_heeft_een_landing() -> void:
	var n := 0
	for gh in 7: for gt in 7 - gh: for kh in 7 - gh - gt: for kt in 7 - gh - gt - kh:
		n += 1
		var ligt := {"gh": gh, "gt": gt, "kh": kh, "kt": kt}
		for van: int in [4, 27, 63, 96]:
			var weg := Regels.loop(van, ligt)
			if weg.is_empty(): continue
			var eind: int = weg[-1][1]
			for naar: int in [3, 56, 98]:
				var wie := Regels.wie(naar, eind, n % 3)
				if wie == "goed": gelijk(eind, naar, "goed is goed")
				else: waar(Regels.ANDER.has(wie) and (wie == "beek") == (eind < 1 or eind > 99), "%s vanaf %d: %s" % [ligt, van, wie])
			if van + Regels.som(ligt) in range(1, 100) and Regels.som(ligt) in range(-39, 40) and van in [27, 63]: gelijk(eind, van + Regels.som(ligt), "%s vanaf %d" % [ligt, van])
	gelijk(n, 210, "alle verdelingen")

# ------------------------------------------------------------------ gespeeld

func test_uitgespeeld_op_elke_maat() -> void:
	for maat: Vector2i in MATEN:
		var b := await leg({"zaad": maat.x}, {}, {}, maat)
		for n: String in b.plank.vlakken():
			var r: Rect2 = b.vlakken().get(n, Rect2(0, 0, 99, 99))
			waar(Rect2(Vector2.ZERO, b.size).encloses(r), "%s past op %s: %s" % [n, maat, r])
		waar(await speel_uit(b, 4), "speelt uit op %s" % maat)
		gelijk(uit[0]["uit"], "goed", "goed")
		gelijk(uit[0]["gevonden"].size(), 3, "drie brieven")
		waar(uit[0]["gevonden"][0].ends_with("/hulp") and uit[0]["gevonden"][2].ends_with("/zelf"), "%s" % [uit[0]["gevonden"]])
		ruim_op()

func test_elk_ander_hol() -> void:
	for q: Array in [[{"gh": 2, "gt": 0, "kh": 0, "kt": 0}, "slaap"], [{"gh": 3, "gt": 0, "kh": 0, "kt": 0}, "borstel"], [{"gh": 2, "gt": 0, "kh": 0, "kt": 1}, "bad"], [{"gh": 0, "gt": 4, "kh": 0, "kt": 0}, "beek"]]:
		var b := await leg({"opgaven": [[27, 56]], "keer": 1})
		await tot_leggen(b)
		b.plank.zet_ligt(q[0])
		await tik("klaar")
		await speel_uit(b, 0, 0, func() -> bool: return st().get("wie", b.strook.wie()) != "" and b.strook.zegt() and not b.toneel.hol.is_empty())
		gelijk(b.toneel.hol.get("wie"), q[1], "%s" % [q])
		await tot_leggen(b)
		gelijk(b.plank.ligt(), q[0], "het rijtje ligt er nog")
		gelijk(b.toneel.deur, 27, "en Flap staat weer waar hij begon")
		waar(await speel_uit(b), "daarna gewoon goed")
		ruim_op()

func test_tikken_en_slepen() -> void:
	var b := await leg({"opgaven": [[27, 56]], "keer": 1})
	await tot_leggen(b)
	for i in 6: await tik("groot")
	gelijk(st()["los"], "", "zes past")
	await tik("groot")
	gelijk(st()["los"], Regels.VOL[3], "bij de zevende zegt Flap dat zijn bek vol is")
	gelijk(b.plank.ligt(), {"gh": 6, "gt": 0, "kh": 0, "kt": 0}, "zes is vol")
	await tik("stok2")
	gelijk(b.plank.ligt()["gh"], 5, "een tik legt hem terug")
	await stap({"sleep": ["stok1", "terug"]})
	gelijk(b.plank.ligt(), {"gh": 4, "gt": 1, "kh": 0, "kt": 0}, "van vak naar vak")
	await stap({"sleep": ["stok5", "groot"]})
	gelijk(b.plank.ligt()["gt"], 0, "en eruit")
	await tik("terug")
	await tik("klein")
	gelijk(b.plank.ligt()["kt"], 1, "wie `terug` aantikt legt daar neer")
	ruim_op()

func test_hints_tot_en_met_de_derde() -> void:
	var b := await leg({"opgaven": [[27, 56]], "keer": 1})
	await tot_leggen(b)
	await tik("klein")
	for i in 3:
		gelijk(b.toneel.lijn.is_empty(), i < 2, "de lijn komt bij de tweede")
		await tik("hint")
		gelijk([st()["los"], b.strook.bezig()], [b.hints[i]["tekst"], false], "hint %d dekt de werkplank met de brief niet af" % (i + 1))
		waar(b._losse.position.y + b._losse.size.y < b.plank.position.y, "hij staat op het toneel")
		await beelden(20)
	gelijk(b.plank.ligt(), {"gh": 3, "gt": 0, "kh": 0, "kt": 0}, "Komma legt de grote, het kind de kleine")
	waar(await speel_uit(b), "speelt uit")
	gelijk(uit[0]["gevonden"], ["stokken/29/hulp"], "met hulp")
	ruim_op()

func test_weg_en_terug() -> void:
	var b := await leg({"zaad": 5})
	await speel_uit(b, 0, 0, func() -> bool: return b.nr == 1 and b.deel == "leggen" and not b.strook.bezig() and not b.bezig)
	await tik("groot")
	var was: Array = b.opgaven
	await tik("weg")
	await beelden(3)
	gelijk(uit[0].get("weg"), true, "weg")
	gelijk(uit[0]["gevonden"].size(), 1, "wat al lukte gaat mee")
	var s: Dictionary = JSON.parse_string(JSON.stringify(bewaard[-1]))
	ruim_op()
	b = await leg({"zaad": 99}, s)
	await tot_leggen(b)
	gelijk([b.opgaven, b.nr, b.plank.ligt()["gh"]], [was, 1, 1], "verder waar hij was, met wat er lag")
	waar(await speel_uit(b), "speelt uit")
	gelijk(uit[0]["gevonden"].size(), 2, "alleen wat er nu bij kwam")
	ruim_op()

func test_een_kapotte_stand() -> void:
	for kapot: Dictionary in [{"opgaven": "x", "nr": [], "ligt": 3}, {"opgaven": [[1, 2, 3]], "nr": 9}, {"opgaven": [[27, 56]], "nr": 44, "ligt": {"gh": 9, "gt": 0, "kh": 0, "kt": 0}}, {"opgaven": [["a", {}]]},
			{"opgaven": [[27, 56]], "nr": 0, "ligt": {"gh": "x"}}]:
		var b := await leg({}, kapot)
		waar(await speel_uit(b), "speelt uit met %s" % [kapot])
		ruim_op()

## Alles wat op de plank staat past in zijn vak, en de getallenlijn heeft plaats voor vijf cijfers.
func test_het_past() -> void:
	for t: Array in [["grote stok", 22, 158.0], ["kleine stok", 22, 158.0], ["88", 40, 100.0]]:
		waar(Stijl.LEES.get_string_size(t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, t[1]).x < t[2], t[0])
	waar(Stijl.LEES.get_string_size("88", HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x < 222.0 / 4.0 * 4.0 / 3.0 - 12.0, "vijf cijfers naast elkaar")
	for z: Array in Regels.teksten(los()["in"]): waar(z[1].length() < 80, z[1])

func test_liggend() -> void:
	for maat in BOEK:
		var b := await leg({"zaad": 5}, {}, {}, maat)
		await tot_leggen(b)
		var v: Dictionary = b.vlakken()
		for n: String in ["groot", "klein", "heen", "terug"]: waar(b.bladzij_rechts().encloses(v[n]), "%s op %s: %s" % [n, maat, v[n]])
		waar(v["groot"].end.y <= b.strook.top() and v["heen"].position.y >= b.strook.top(), "het vel dekt de vakken af, en niet de stapels")
		waar(await speel_liggend(b, [], "stokken op %s" % maat, 4, true), "speelt uit op %s" % maat)
		ruim_op()
	var b := await leg({"opgaven": [[27, 56]], "keer": 1}, {}, {}, BOEK[0])
	await tot_leggen(b)
	for i in 6: await tik("klein")
	for i in 6: waar(b.bladzij_rechts().encloses(b.vlakken()["stok%d" % (i + 1)]) and minf(b.vlakken()["stok%d" % (i + 1)].size.x, b.vlakken()["stok%d" % (i + 1)].size.y) >= 44.0, "stok %d" % (i + 1))
	await tik("klein")
	waar(b.bladzij_rechts().encloses(Rect2(b._losse.position, b._losse.size)) and b._losse.links, "Flap zegt dat het vol is, met de punt naar het toneel")
	ruim_op()
