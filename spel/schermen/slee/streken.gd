# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar de slee langs komt: per bord een streek van de berg, met een grap erin. leg() legt baan, bobbels en spullen neer, en geeft waar er gestopt wordt:
##   {"bobbels": [plaats, ...], "eind": plaats van de splitsing of van de laatste sprong}
## Een bord dat hier niet staat krijgt een gewoon stuk helling. Wat er meekomt zegt het verhaal (`mee`), niet de streek.

const Berg := preload("res://schermen/slee/berg.gd")

static func leg(b: Berg, bord: String, bobbels: int, volgend: Array, mee := "", rijp := false) -> Dictionary:
	var uit := {"bobbels": [], "eind": 0.0}
	var van := b.einde()
	match bord:
		"": _boven(b)
		"pop": _pop(b, van)
		"den": _den(b, van)
		"was": _was(b, van)
		"ijs": _ijs(b, van)
		"kasteel": _kasteel(b, van)
		"bos": _bos(b, van)
		_: if volgend.is_empty(): _laatste(b, bord, van)
		else: b.glij(200)
	if mee != "" and not bord in ["pop", "den", "was", "ijs", "kasteel", "bos"] and mee != "bal": b.straks(van + 60.0, _komt_mee.bind(b, mee))
	if rijp and b.rijp_van == INF: b.rijp_van = ceilf((b.einde() - 30.0) / 256.0) * 256.0      # op een hele tegel: dan loopt de sneeuw zonder naad over in rijp
	if bord == "bos": b.straks(b.einde() + 40.0, func() -> void: b.donker = 0.0)
	for i in bobbels:
		b.glij(150.0 + 50.0 * i if i > 0 or bord != "" else 120.0)
		uit["bobbels"].append(b.bobbel())
	if not volgend.is_empty():
		b.glij(110)
		uit["eind"] = b.vork(volgend)
	else: uit["eind"] = _sprong(b, bord)
	var tot: float = uit["eind"] - 30.0 if not volgend.is_empty() else b.einde()      # bij een splitsing blijft het leeg: daar gaan twee wegen uit elkaar
	if b.lichtjes: _publiek(b, van - (70.0 if bord != "" else 60.0), uit["eind"] + (170.0 if not volgend.is_empty() else 0.0), uit["bobbels"])
	_vul(b, van - (70.0 if bord != "" else 0.0), tot)
	return uit

static func _komt_mee(b: Berg, wat: String) -> void:
	b.wagen.neem(wat)
	Geluid.speel({"mee_klok": "tring", "mee_kussen": "plof"}.get(wat, "zwiep"))
	b.wagen.allen("juich", 0.6)

# ------------------------------------------------------------------ bomen, struiken en hoopjes, waar nog niets staat

static func _vul(b: Berg, van: float, tot: float) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash([int(van), int(tot)])
	var bezet: Array = b.dingen.map(func(d: Dictionary) -> Array: return [d["s"], d["r"]])
	for bd in b.borden: bezet.append([bd["s"], bd["r"]])
	var kan := func(x: float, rij: float, ruim: float) -> bool:
		return not bezet.any(func(q: Array) -> bool: return absf(q[0] - x) < ruim and absf(q[1] - rij) < 46.0)
	var x := van + 30.0
	while x < tot:
		var wit := x < b.rijp_van + 120.0
		if r.randf() < 0.78 and kan.call(x, -40.0, 64.0):
			var n: String = ["spar/0", "spar/1", "spar/2", "spar/1", "hoop/0"][r.randi() % 5] if wit else ["rijpden/0", "rijpden/1", "rijpden/2", "struik/0", "struik/1"][r.randi() % 5]
			b.zet({"beeld": n, "s": x, "r": r.randf_range(-47.0, -36.0), "boom": n.contains("spar") or n.contains("den")})
		if r.randf() < 0.62:
			var n: String = ["spar/2", "spar/1", "hoop/0", "hoop/1", "hek"][r.randi() % 5] if wit else ["rijpden/2", "rijpden/1", "struik/0", "struik/1", "hek"][r.randi() % 5]
			var laag: float = Berg.Wagen.plaat(n).maat().y + r.randf_range(22.0, 70.0)
			if kan.call(x + 30.0, laag, 50.0): b.zet({"beeld": n, "s": x + 30.0, "r": laag, "boom": n.contains("spar") or n.contains("den")})
		x += r.randf_range(58.0, 118.0)

# ------------------------------------------------------------------ het feest langs de lange slee

## Wie niet op de slee zit staat onder de baan te zwaaien, bij elke bobbel een ander; daartussen lampions, mussen op een hek en een pop van sneeuw. Zo is de
## helling ook op een lang scherm tot beneden toe vol. r = zoveel lager dan de baan.
static func _publiek(b: Berg, van: float, tot: float, bobbels: Array) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash(["feest", int(van)])
	for x: float in bobbels:
		var wie := b.volgende_kijker()
		if wie != "": b.zet({"rijder": b.maak_kijker(wie), "s": x + 34.0, "r": 158.0, "kijkt": true})
		b.zet({"beeld": "lampion/%d" % (int(x) % 3), "s": x + 78.0, "r": 150.0, "gloed": true})
		b.zet({"rij": ["hekmus/0", "hekmus/0", "hekmus/0", "hekmus/1"], "beeld": "hekmus/0", "ms": 230.0, "s": x - 62.0, "r": 208.0, "kijkt": true})
	var x := van + 20.0
	var i := 0
	while x < tot:
		var laag := 196.0 + 74.0 * (i % 2) + r.randf_range(-14.0, 14.0)
		var vrij := not b.dingen.any(func(d: Dictionary) -> bool: return d["r"] > 100.0 and absf(d["s"] - x) < 46.0 and absf(d["r"] - laag) < 56.0)
		if vrij:
			match i % 5:
				0, 2, 3: b.zet({"beeld": "lampion/%d" % ((i / 2) % 3), "s": x, "r": laag, "gloed": true})
				1: b.zet({"rij": ["pop/0", "pop/1"], "beeld": "pop/0", "ms": 420.0, "s": x, "r": laag, "kijkt": true})
				4: b.zet({"beeld": "spar/2", "s": x, "r": laag + 26.0, "boom": true})
		x += r.randf_range(46.0, 74.0)
		i += 1

# ------------------------------------------------------------------ boven, en de zes streken

static func _boven(b: Berg) -> void:
	b.zet({"beeld": "hut", "s": -34.0, "r": -40.0})
	b.zet({"beeld": "spar/1", "s": 66.0, "r": -46.0, "boom": true})
	b.glij(90)

## Een pop van sneeuw langs de kant. Hij blijkt benen te hebben, en springt achterop.
static func _pop(b: Berg, van: float) -> void:
	b.glij(560)
	var d := b.zet({"beeld": "pop/0", "s": van + 170.0, "r": -20.0, "id": "pop"})
	b.zet({"beeld": "hoop/1", "s": van + 190.0, "r": 26.0})
	b.straks(van + 185.0, func() -> void:
		d["rent"] = true
		d.erase("beeld")
		d["rij"] = ["pop/6", "pop/7"]
		d["ms"] = 95.0
		Geluid.speel("hee")
		b.wagen.maatje.doe("schrik", 0.7)
		if Hoofd.rust: _pop_erop(b, d)
		else: _pop_rent(b, d))

static func _pop_rent(b: Berg, d: Dictionary) -> void:
	while is_instance_valid(b) and b.is_inside_tree() and d.has("rent"):
		await b.get_tree().process_frame
		if not is_instance_valid(b) or b.stand != "glij": break
		var dt := b.get_process_delta_time() * b.tempo
		var af: float = b.s - 54.0 - d["s"]
		d["s"] += (b.v + clampf(af * 4.0, -170.0, 260.0)) * dt
		d["r"] = move_toward(d["r"], -4.0, 40.0 * dt)
		if absf(af) < 12.0:
			d["dy"] = -26.0
			break
	if is_instance_valid(b): _pop_erop(b, d)

static func _pop_erop(b: Berg, d: Dictionary) -> void:
	if not d.has("rent"): return
	d.erase("rent")
	b.dingen.erase(d)
	b.wagen.neem("mee_pop")
	b.schud(2.0)
	b.stuif(b.s - 54.0, 10, 70.0)
	Geluid.speel("sneeuwbal")
	b.wagen.allen("juich", 0.8)

## Een grote den midden op de baan, met een sjaal. De slee gaat er achterlangs, en het losse eind blijft haken.
static func _den(b: Berg, van: float) -> void:
	b.glij(460)
	var d := b.zet({"rij": ["den/0", "den/1", "den/2", "den/3"], "beeld": "den/0", "ms": 260.0, "s": van + 210.0, "r": 46.0, "id": "den", "boom": true})
	b.straks(van + 206.0, func() -> void:
		d["wip"] = 0.7
		b.schud(1.5)
		b.stuif(van + 210.0, 16, 60.0, ["vlok/0", "vlok/1", "stuif/0"], -70.0)
		Geluid.speel("zwiep")
		b.wagen.neem("mee_sjaal")
		b.wagen.speler.doe("schrik", 0.5))

## Drie lakens dwars over de baan: weg is de slee, en daar is hij weer. Bij het tweede hangt er een broek op je hoofd.
static func _was(b: Berg, van: float) -> void:
	b.glij(560, 0.55)
	for i in 3:
		var x := van + 150.0 + i * 74.0
		b.zet({"beeld": "waspaal/achter", "s": x, "r": -0.5})
		b.zet({"beeld": "waspaal/voor", "s": x, "r": 1.0})
		var d := b.zet({"beeld": "laken/%d/0" % i, "s": x, "r": 0.0, "dwars": true})
		b.straks(x - 16.0, _laken.bind(b, d, i))
	b.straks(van + 224.0, func() -> void:
		b.wagen.neem("mee_broek")
		Geluid.speel("boing")
		b.wagen.speler.doe("schrik", 0.8))
	b.straks(van + 330.0, func() -> void:
		b.wagen.maatje.doe("blij", 1.4)
		b.wagen.speler.doe("blij", 1.0))

static func _laken(b: Berg, d: Dictionary, i: int) -> void:
	Geluid.speel("zwiep", -4.0)
	if Hoofd.rust: return
	for k: Array in [[1, 0.05], [2, 0.07], [3, 0.16], [2, 0.12], [1, 0.12], [0, 0.10], [1, 0.12], [0, 0.0]]:
		d["beeld"] = "laken/%d/%d" % [i, k[0]]
		if k[1] > 0.0: await b.get_tree().create_timer(k[1]).timeout
		if not is_instance_valid(b): return

## IJs: de slee tolt om en om, en aan het eind springt er een vis op schoot.
static func _ijs(b: Berg, van: float) -> void:
	b.glij(90)
	b.stuk(470, 0.46, 0.05)
	b.glij(110)
	b.strook("ijs", van + 70.0)
	b.straks(van + 120.0, _tol.bind(b))
	b.straks(van + 440.0, func() -> void:
		b.wagen.neem("mee_vis")
		b.wagen.maatje.doe("schrik", 0.9)
		b.stuif(b.s + 22.0, 14, 95.0, ["druppel"])
		Geluid.speel("plons"))

static func _tol(b: Berg) -> void:
	Geluid.speel("schuiffluit_neer")
	b.wagen.allen("schrik", 1.6)
	if Hoofd.rust: return
	for i in 8:
		b.wagen.rot = (3 - i % 4) % 4
		b.stuif(b.s, 3, 50.0, ["vlok/0", "glans/1"])
		await b.get_tree().create_timer(0.11 + 0.012 * i).timeout
		if not is_instance_valid(b) or b.stand != "glij": break
	if is_instance_valid(b): b.wagen.rot = 0

## Dwars door het kasteel: onder de poort door, langs een stapel borden. Er blijft er een onder je arm steken, en het kuiken gaat mee op reis.
static func _kasteel(b: Berg, van: float) -> void:
	b.glij(620, 0.56)
	b.zet({"beeld": "poort/achter", "s": van + 140.0, "r": 0.0, "dwars": true})
	b.zet({"beeld": "poort/voor", "s": van + 140.0, "r": 0.5})
	b.strook("loper", van + 180.0)
	for q: Array in [[70.0, -40.0], [236.0, -40.0], [330.0, -38.0], [250.0, 74.0]]: b.zet({"beeld": "muurtje", "s": van + q[0], "r": q[1]})
	var d := b.zet({"beeld": "borden/0", "s": van + 300.0, "r": 27.0, "id": "borden"})
	b.straks(van + 236.0, func() -> void: d["beeld"] = "borden/1")
	b.straks(van + 292.0, func() -> void:
		d["beeld"] = "borden/2"
		b.schud(3.0)
		Geluid.speel("rinkel")
		b.wagen.neem("mee_bord")
		b.wagen.allen("schrik", 0.7))
	b.straks(van + 340.0, func() -> void: b.dingen.erase(d))
	b.straks(van + 400.0, func() -> void:
		b.wagen.neem("kuiken")
		b.riep.emit("kasteel")
		Geluid.speel("piep")
		b.wagen.maatje.doe("blij", 1.2))

## Het donkere bos: ogen tussen de stammen, en een hoop blad die terugkijkt.
static func _bos(b: Berg, van: float) -> void:
	b.glij(620, 0.58)
	b.straks(van + 40.0, func() -> void:
		b.donker = 1.0
		b.wagen.maatje.doe("schrik", 1.6)
		Geluid.speel("uil", -4.0))
	for i in 7:
		var x := van + 90.0 + i * 78.0
		b.zet({"beeld": "stam/%d" % (i % 3), "s": x, "r": -42.0 if i % 3 != 2 else 58.0, "boom": true})
		if i % 3 != 2: b.zet({"rij": ["ogen/0", "ogen/0", "ogen/0", "ogen/0", "ogen/1"], "beeld": "ogen/0", "ms": 260.0 + i * 37.0, "s": x + 34.0, "r": -40.0, "dy": -46.0 - (i % 2) * 22.0, "ogen": true})
	b.strook("blad", van + 220.0)
	var d := b.zet({"beeld": "mee/egel/0", "s": van + 372.0, "r": 0.5, "id": "egel"})
	b.straks(van + 352.0, func() -> void:
		b.dingen.erase(d)
		b.wagen.neem("mee_egel")
		b.stuif(b.s + 10.0, 16, 80.0, ["blad/0", "blad/1"])
		Geluid.speel("ritsel")
		b.wagen.maatje.doe("schrik", 0.6))

# ------------------------------------------------------------------ het laatste stuk: hier merk je al wat er komt

static func _laatste(b: Berg, bord: String, van: float) -> void:
	match bord:
		"wak":
			b.glij(420, 0.56)
			for i in 2:
				b.strook("plas", van + 90.0 + i * 190.0)
				for j in 3: b.straks(van + 130.0 + i * 190.0 + j * 44.0, func() -> void:
					b.stuif(b.s + 16.0, 9, 105.0, ["druppel"])
					Geluid.speel("plonsje" if j % 2 else "plons", -5.0))
		"hut":
			b.glij(210)
			b.stuk(120, 0.0, 0.05)                      # de weg gaat omhoog. Dat kan niet, en toch
			b.stuk(150, -0.42, 0.05)
			b.straks(van + 270.0, func() -> void: b.wagen.allen("kijk", 1.6))
		"oven":
			b.glij(400)
			b.strook("kruimel", van + 60.0)
			b.strook("kruimel", van + 250.0)
			for i in 9: b.straks(van + 60.0 + i * 40.0, func() -> void: b.deeltje("geur/%d" % (i % 2), Vector2(b.s + 90.0 + (i % 3) * 26.0, b.hoogte(b.s + 90.0) - 22.0), Vector2(20, -34), 1.4, 0.0, 4.0))
		"zolder":
			b.glij(430)
			b.strook("draad", van + 20.0)
		"troon":
			b.glij(110)
			b.strook("trap", b.einde())
			var hier := b.einde()
			for i in 10: b.stuk(24, 0.0 if i % 2 else 1.25, 0.9)          # treden: bonkerdebonk
			for i in 8: b.straks(hier + 16.0 + i * 28.0, func() -> void:
				b.schud(2.2)
				Geluid.speel("bonk", -7.0)
				b.wagen.speler.vy -= 60.0
				b.wagen.maatje.vy -= 80.0)
			b.glij(60)
			b.strook("loper", hier + 236.0)
		"meel":
			b.glij(420)
			b.strook("meel", van + 110.0)
			for i in 6: b.straks(van + 130.0 + i * 40.0, func() -> void:
				b.stuif(b.s, 9, 70.0, ["stuif/1", "stuif/0", "stuif/2"])
				b.wagen.wit = minf(1.0, i * 0.16)
				if i == 0: Geluid.speel("poef"))
		"tent":
			b.glij(430)
			for i in 7: b.zet({"beeld": "sla", "s": van + 150.0 + i * 38.0, "r": -34.0 if i % 2 else 32.0})
			for i in 5: b.straks(van + 70.0 + i * 66.0, func() -> void: b.deeltje("roep", Vector2(b.s + 150.0, b.hoogte(b.s + 150.0) - 40.0 - (i % 2) * 14.0), Vector2(-30, -6), 0.9, 0.0, 1.0))
		"bed":
			b.glij(420, 0.44)
			b.strook("blad", van + 60.0)
			b.strook("blad", van + 250.0)
			for i in 6: b.straks(van + 50.0 + i * 60.0, func() -> void: b.deeltje("zz", Vector2(b.s + 120.0, b.hoogte(b.s + 120.0) - 24.0), Vector2(-4, -26), 1.5, 0.0, 6.0))
		"steil":
			b.glij(60)
			b.stuk(300, 1.05, 0.05)
			b.straks(van + 90.0, func() -> void:
				b.wagen.allen("juich", 1.8)
				Geluid.speel("zoef"))
			b.glij(120)
		"hoop":
			b.glij(180)
			b.zet({"beeld": "hoop/groot", "s": van + 236.0, "r": 12.0, "id": "hoop"})
			b.straks(van + 206.0, func() -> void: word_bal(b))
			b.glij(380, 0.70)
		"kluit":
			b.glij(420)
			b.zet({"beeld": "hoop/groot", "s": van + 210.0, "r": 20.0})
			b.straks(van + 180.0, func() -> void:
				b.stuif(b.s, 40, 150.0)
				b.schud(5.0)
				Geluid.speel("sneeuwbal")
				b.wagen.allen("schrik", 0.9))
		"schaap":                                                       # de rode draad ligt klaar, tot beneden
			b.glij(520)
			b.strook("draad", van + 20.0)
			for i in 3: b.straks(van + 120.0 + i * 130.0, func() -> void: _feestje(b, 14))
		"dommel":                                                       # zo zacht dat iedereen in slaap valt. Tot de hoop
			b.glij(560, 0.34)
			b.straks(van + 120.0, func() -> void:
				b.wagen.allen("slaapt", 2.6)
				Geluid.speel("snurk", -4.0))
			for i in 9: b.straks(van + 130.0 + i * 34.0, func() -> void: b.deeltje("zz", Vector2(b.s - 150.0 + (i * 53) % 170, b.hoogte(b.s - 60.0) - 46.0), Vector2(6, -22), 1.6, 0.0, 6.0))
			b.straks(van + 500.0, func() -> void:
				b.wagen.allen("schrik", 0.8)
				Geluid.speel("tring", -4.0)
				_feestje(b, 30))
		"wasbeer":                                                      # steil, en alle poten in de lucht
			b.glij(60)
			b.stuk(420, 0.98, 0.05)
			b.straks(van + 100.0, func() -> void:
				b.wagen.allen("juich", 2.4)
				Geluid.speel("zoef"))
			for i in 4: b.straks(van + 130.0 + i * 90.0, func() -> void: _feestje(b, 14))
			b.glij(140)
		_: b.glij(380)

static func _feestje(b: Berg, n: int) -> void:
	b.confetti(b.s - 50.0, n)
	b.wagen.allen("juich", 0.6)
	Geluid.speel("sleebel", -5.0)

static func word_bal(b: Berg) -> void:
	b.bal = 0.0
	b.stuif(b.s + 20.0, 34, 130.0)
	b.schud(4.0)
	Geluid.speel("sneeuwbal")

static func _poortje(b: Berg, x: float) -> void:
	b.zet({"beeld": "poort/achter", "s": x, "r": 0.0, "dwars": true})
	b.zet({"beeld": "poort/voor", "s": x, "r": 0.5})

## Het allerlaatste: een schans, de schoorsteen van de bakker, of gewoon door. Vanaf hier neemt einde.gd het over.
static func _sprong(b: Berg, bord: String) -> float:
	var x := b.einde()
	match bord:
		"oven":
			b.glij(60)
			x = b.einde() + 34.0
			b.zet({"beeld": "schoorsteen/achter", "s": x, "r": -1.0})
			b.zet({"beeld": "schoorsteen/voor", "s": x, "r": 1.0})
			b.glij(260)
			return x
		"zolder", "meel", "tent", "bed":
			b.glij(70)
			x = b.einde()
			b.zet({"beeld": "schans", "s": x, "r": -0.5})
			b.stuk(20, -0.1, 0.4)
			b.stuk(16, -0.7, 0.6)
			b.stuk(300, 0.9, 0.5)
			return x + 26.0
		"hut":
			b.stuk(260, -0.40, 0.05)
			return x
		"steil", "hoop":
			b.glij(520)
			_poortje(b, x + 150.0)
			b.strook("loper", x + 170.0)
			return x + 230.0
	b.glij(330)
	return x + 40.0
