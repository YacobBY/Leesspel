# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## De race (schermen/race): de rij stappen, elk kaartje van elke hindernis op het scherm, de omwegen, de hints, weg en terug, en een kapotte stand.

const Regels := preload("res://schermen/race/regels.gd")
const Grappen := preload("res://schermen/race/grappen.gd")
const LOOPS := ["slak", "paard"]

var h: Hoofd
var uit: Array = []
var bewaard: Array = []

func st() -> Dictionary: return h.stand()

func open(in_: Dictionary, meer := {}, maat := Vector2i(360, 640)) -> Speelvorm:
	h = await hoofd(maat)
	PratendPortret.figuren = {"komma": {"naam": "Komma"}, "knol": {"naam": "Knol"}}
	uit = []
	bewaard = []
	return await leg(in_, meer)

func leg(in_: Dictionary, meer := {}) -> Speelvorm:
	var los: Array = JSON.parse_string(FileAccess.get_file_as_string("res://schermen/race/los.json"))
	var hints: Array = los[0]["hints"].map(func(z: Array) -> Dictionary: return {"id": z[0], "wie": z[1], "gevoel": z[2], "tekst": z[3]})
	var b := h.leg_op("race", {"id": "race", "in": in_, "hints": hints, "speler": "hond@speler", "maatje": "muis@komma"}.merged(meer, true)) as Speelvorm
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	b.bewaar.connect(func(t: Dictionary) -> void: bewaard.append(t))
	await beelden(3)
	return b

## Speelt tot het uit is; `kies(b)` geeft de stap, anders zet().
func speel(b: Speelvorm, kies := Callable(), tot := Callable()) -> void:
	for i in 3000:
		if not uit.is_empty() or not is_instance_valid(b): return
		if tot.is_valid() and tot.call(): return
		var z: Dictionary = st()["spel"]["zet"]
		if z.has("lees") and kies.is_valid(): z = await kies.call(b, z)
		if z.has("lees"): lees_zin(b.strook.ronde, int(z["lees"]) - 1)
		elif z.has("tik"): b.strook.tik()
		await beelden(2)
	fout("de race komt niet uit: %s" % [st().get("spel")])

func test_de_rij_stappen() -> void:
	for loop: String in LOOPS:
		var gezien := {}
		for zaad in range(1, 301):
			var in_ := {"loop": loop, "zaad": zaad, "keer": zaad % 2}
			var r := Regels.opgaven(in_)
			gelijk(Regels.keur(in_), [], loop + ": keur")
			gelijk(r, Regels.opgaven(in_), "zelfde zaad, zelfde race")
			waar(Regels.heel(in_, r) and Regels.heel(in_, JSON.parse_string(JSON.stringify(r))), "heel, ook na bewaren")
			gelijk(r.size(), 8, "vier keer juichen, drie hindernissen, de vlag")
			gelijk(Regels.los_op(in_).size(), 8, "acht zinnen")
			var juich := r.filter(func(s: Dictionary) -> bool: return s["soort"] == "juich").map(func(s: Dictionary) -> int: return s["zin"])
			for i in juich.size(): waar(juich.count(juich[i]) == 1, "geen juichzin twee keer")
			for s: Dictionary in r: if s["soort"] == "hindernis":
				gezien[s["wat"]] = true
				var eerste := Regels.kaartjes(in_, s).map(func(k: Array) -> String: return str(k[1]).get_slice(" ", 0).trim_suffix(","))
				for w: String in eerste: gelijk(eerste.count(w), 1, "%s/%s: elk kaartje begint anders" % [loop, s["wat"]])
				waar(Regels.kaartjes(in_, s, true).size() == 2, "na de lol liggen er nog twee")
		gelijk(gezien.size(), 8, loop + ": alle acht komen voor")
		var ging: Array = Regels.zinnen(loop)["hindernissen"].keys().slice(0, 5).map(func(w: String) -> String: return loop + "_" + w)
		for zaad in 20: for s: Dictionary in Regels.opgaven({"loop": loop, "zaad": zaad, "ging": ging}): if s["soort"] == "hindernis": waar(not (loop + "_" + s["wat"]) in ging, "eerst wat dit kind nog niet had")
	gelijk(Regels.keur({"loop": "slak", "hindernissen": ["plas", "plas", "zee"]}).size(), 3, "keur vindt fouten")
	gelijk(Regels.keur({"loop": "koe"}).size(), 1, "en een loop die er niet is")

func test_elk_kaartje_heeft_een_beweging() -> void:
	for loop: String in LOOPS:
		var g := Grappen.new(null, load("res://schermen/race/baan.gd").new(), loop)
		for wat: String in Regels.zinnen(loop)["hindernissen"]: waar(g.has_method("_%s_%s" % [loop, wat]), "%s: %s" % [loop, wat])
		g.b.free()
	for q: Array in [["slak", ["plas", "blad", "tak"]], ["slak", ["drup", "hek", "beest"]], ["slak", ["pompoen", "pijl", "plas"]], ["paard", ["plas", "touw", "kasteel"]], ["paard", ["parasol", "krab", "duin"]], ["paard", ["meeuwen", "hek", "plas"]]]:
		for hoe: String in ["goed", "ander", "lol"]:
			var in_ := {"loop": q[0], "hindernissen": q[1], "zaad": 4, "keer": 1 if hoe == "ander" else 0}
			var b := await open(in_, {}, Vector2i(360, 640) if hoe != "lol" else Vector2i(540, 720))
			await speel(b, func(v: Speelvorm, z: Dictionary) -> Dictionary:
				await beelden(6)
				past(h, "%s %s" % [q[0], hoe])
				if v.deel != "kiest" or hoe == "goed": return z
				var n: int = v._kaart(hoe)
				return {"lees": n} if n > 0 else z)
			gelijk(uit.size(), 1, "%s %s: een keer klaar" % [q, hoe])
			gelijk(uit[0].get("uit") if not uit.is_empty() else "", "goed", "%s %s" % [q, hoe])
			var zelf: Array = [] if hoe == "ander" else q[1].map(func(w: String) -> String: return "race/%s_%s/zelf" % [q[0], w])
			gelijk(uit[0].get("gevonden", []), zelf, "%s %s: wat er lukte" % [q, hoe])
			ruim_op()

func test_hints() -> void:
	var b := await open({"loop": "slak", "hindernissen": ["hek", "tak", "plas"], "zaad": 2})
	await speel(b, Callable(), func() -> bool: return b.deel == "kiest" and b.strook.leest())
	for i in 3:
		await b.geef_hint()
		gelijk(b.hint_nr, i + 1, "hint")
	gelijk(b._wijst, b.zet()["lees"] - 1, "de derde hint laat het goede kaartje gloeien")
	await beelden(2)
	waar(b._gloed.vak.size.x > 200.0, "en dat is te zien")
	await speel(b)
	gelijk(uit[0]["gevonden"][0], "race/slak_hek/hulp", "met een hint is het met hulp")
	gelijk(uit[0]["gevonden"][1], "race/slak_tak/zelf", "de volgende gaat weer zelf")
	ruim_op()

## Wat Knol of Draf bij de vlag zegt klopt met wat je ziet: samen is neus aan neus, en wie wint is voor.
func test_wie_er_het_eerst_is() -> void:
	for loop: String in LOOPS: for q: Array in [["samen", 0], ["jij", 0], ["ander", 1]]:
		var b := await open({"loop": loop, "hindernissen": ["plas"], "zaad": 5, "keer": q[1]})
		b.stappen[-1].merge({"alles": q[0], "anders": q[0]}, true)
		await speel(b, Callable(), func() -> bool: return b.baan.af >= 1.0 and b.strook.zegt())
		var gat: float = b.baan.ander.x + b.baan.neus(b.baan.ander) - b.baan.ik.x - b.baan.neus(b.baan.ik)
		waar(absf(gat) <= 8.0 if q[0] == "samen" else gat < -8.0 if q[0] == "jij" else gat > 8.0, "%s, %s: de ander is %.0f pixels verder" % [loop, q[0], gat])
		if loop == "paard" and q[0] == "samen": waar(b.baan.ander.r > 0.0, "Flap staat voor het paard, niet erachter")
		ruim_op()

## Ging het al twee keer anders, dan zegt Komma vanzelf iets: bij de laatste hindernis, niet erna.
func test_een_hint_vanzelf_als_er_nog_iets_ligt() -> void:
	var b := await open({"loop": "slak", "hindernissen": ["plas", "blad", "tak"], "zaad": 3})
	var ander := func(v: Speelvorm, z: Dictionary) -> Dictionary: return {"lees": v._kaart("ander")} if v.deel == "kiest" else z
	await speel(b, ander, func() -> bool: return b._mis == 2 and b.deel == "kiest" and b.strook.leest())
	await beelden(3)
	gelijk([b.hint_nr, st()["tekst"]], [1, "Kijk eens goed wat er op de weg ligt."], "bij de derde")
	await speel(b, ander, func() -> bool: return b._mis == 3 and b.deel == "juicht" and b.strook.leest())
	gelijk(b.hint_nr, 0, "erna niet meer")
	ruim_op()

func test_weg_en_terug() -> void:
	for loop: String in LOOPS:
		var in_ := {"loop": loop, "zaad": 7}
		var b := await open(in_)
		await speel(b, Callable(), func() -> bool: return b.nr == 4 and b.strook.leest())
		var stappen: Array = b.stappen.duplicate(true)
		b.terug()
		await beelden(3)
		waar(uit.size() == 1 and uit[0].get("weg", false), "weg")
		gelijk(uit[0].get("gevonden", []).size(), 2, "wat al lukte telt")
		uit = []
		b = await leg(in_, {"stand": JSON.parse_string(JSON.stringify(bewaard[-1]))})
		gelijk(b.stappen.size(), stappen.size(), "dezelfde race")
		gelijk(b.nr, 4, "en hij is al een eind")
		await speel(b)
		gelijk(uit.size(), 1, "en uit te spelen")
		gelijk(uit[0].get("gevonden", []).size(), 1, "en hij meldt alleen wat er nu bij kwam")
		ruim_op()

func test_een_kapotte_stand() -> void:
	for kapot: Variant in [{"stappen": "x", "nr": "y"}, {"stappen": [1, 2, 3], "nr": 9}, {"nr": -4, "goed": []}, {"stappen": [{"soort": "hindernis", "wat": "zee"}, {}, {}]}, {"stappen": [{"soort": "juich", "zin": "a"}, {"soort": "vlag"}, 4], "nr": {}}]:
		var b := await open({"loop": "paard", "zaad": 3}, {"stand": kapot})
		gelijk(b.nr, 0, "gewoon een nieuwe race")
		await speel(b)
		gelijk(uit.size(), 1, "en die is te spelen")
		ruim_op()

func test_zwijgen_is_geen_fout() -> void:
	var b := await open({"loop": "slak", "zaad": 5})
	await speel(b, Callable(), func() -> bool: return b.strook.leest())
	await beelden(400)
	waar(b.strook.leest() and uit.is_empty(), "de race wacht rustig")
	gelijk(b.nr, 0, "en er is niets verloren")
	ruim_op()

# ------------------------------------------------------------------ liggend: het opengeslagen boek

func test_liggend() -> void:
	for maat: Vector2i in [Vector2i(852, 640), Vector2i(1280, 720)]:
		for loop: String in LOOPS:
			var b := await open({"loop": loop, "zaad": 5}, {}, maat)
			var wat := "%s op %s" % [loop, maat]
			var hoog: Array = []
			await speel(b, func(_v: Speelvorm, z: Dictionary) -> Dictionary:
				await beelden(4)
				op_zijn_bladzij(h, [], wat)
				hoog.append(b.baan.voet)
				return z)
			gelijk(uit.size() and uit[0]["uit"] == "goed", true, wat)
			waar(hoog.size() >= 8 and hoog.min() == hoog.max(), "%s: de baan blijft waar ze is: %s" % [wat, hoog])
			ruim_op()

func test_liggend_draaien() -> void:
	var b := await open({"loop": "slak", "hindernissen": ["hek", "tak", "plas"], "zaad": 2}, {}, Vector2i(480, 640))
	await speel(b, Callable(), func() -> bool: return b.deel == "kiest" and b.strook.leest())
	var kaart := b.strook.kaart(0)
	for maat: Vector2i in [Vector2i(852, 640), Vector2i(1280, 720)]:
		await draai(maat)
		op_zijn_bladzij(h, [], "gedraaid naar %s" % maat)
		waar(b.strook.kaart(0).position.x > b.size.x, "de kaartjes liggen nu rechts")
	await draai(Vector2i(480, 640))
	gelijk(b.strook.kaart(0), kaart, "en staand precies waar ze lagen")
	await speel(b)
	gelijk(uit.size() and uit[0]["uit"] == "goed", true, "en de race loopt af")
	ruim_op()
