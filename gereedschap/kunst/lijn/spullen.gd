# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat los is in de praatlijn (atlas `lijn`), naam -> Art.Plaat. Het voetpunt is steeds waar het spel het neerzet: midden onder voor wat staat,
## het midden voor wat vliegt. De loc, zijn lampen en Rem in het raam delen een voetpunt, dat van de loc.
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Penseel := preload("res://tas/penseel.gd")
const Station := preload("res://plekken/station/modellen.gd")
const Portret := preload("res://kern/portret.gd")
const DierPortret := preload("res://kern/dier_portret.gd")
const Rollen := preload("res://kern/gasten_rollen.gd")
const Rem := preload("res://lijn/rem.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")

const KOPER := [Color("#FFE3BE"), Color("#F8C893"), Color("#E9A86E"), Color("#CF8655"), Color("#A96649"), Color("#814C44")]
const INKT := Color("#6B5876")
## Kop -> [vel, dat is een rol of een los dier; hoeveel het uitsneetje zakt; achtergrond]
const KOPPEN := {"flap": ["hond@postbode", 0, Palet.BLAUW[0]], "bol": ["kangoeroe@bakker", -4, Palet.PLEISTER[1]], "knol": ["konijn@knol", -3, Palet.GRAS[0]], "roest": ["vos@schipper", 0, Palet.WATER[1]],
	"olifant": ["olifant", 0, Palet.ROZE[0]], "dons": ["gans@dons", -3, Palet.LILA[0]], "dommel": ["poes@dommel", 0, Palet.GEEL[1]]}

static func platen() -> Dictionary:
	var uit := {}
	_koppen(uit)
	_lijn(uit)
	_trein(uit)
	_rem(uit)
	_dingen(uit)
	_kwalen(uit)
	return uit

static func _mid(t: Penseel, omlijn := true) -> Art.Plaat:
	var img: Image = t.klaar(omlijn)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - img.get_width() / 2, r.position.y - img.get_height() / 2)

# ------------------------------------------------------------------ de koppen op de bank

## kop/<dier>/0 rust, /1 praat, /2 ogen dicht: 64 x 64, rond, met een randje. kop/leeg = zijn plaats als hij op een paal staat.
static func _koppen(uit: Dictionary) -> void:
	for d: String in KOPPEN:
		var wie: String = KOPPEN[d][0]
		for k in 3:
			var o := {"gevoel": ["neutraal", "blij", "neutraal"][k], "mond": [0, 2, 0][k], "dicht": k == 2}
			var img: Image
			if wie == "olifant": img = DierPortret.maak_dier(wie, o)
			else:
				for r in Rollen.alles(): if r[0] == wie: img = Portret.maak(r[1], o.merged({"pak": r[2], "vacht": r[3], "trek": r[4]}))
			uit["kop/%s/%d" % [d, k]] = _rond(img, Vector2i(12, 26 + int(KOPPEN[d][1])), KOPPEN[d][2])
	uit["kop/leeg"] = _rond(null, Vector2i.ZERO, Palet.WITHOUT[1])

static func _rond(bron: Image, van: Vector2i, grond: Color) -> Art.Plaat:
	var img := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var a := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(32, 32))
			if a > 31.7: continue
			var c := grond if y < 40 else grond.darkened(0.05)
			if bron != null:
				var k := bron.get_pixel(x + van.x, y + van.y)
				if k.a > 0.0: c = c.lerp(Color(k, 1.0), k.a)
			if a > 29.4: c = INKT
			elif a > 27.8: c = Color("#FFFDF6") if y < 34 else c.lerp(INKT, 0.28)
			img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -32, -32)

# ------------------------------------------------------------------ de lijn

static func _lijn(uit: Dictionary) -> void:
	uit["paal"] = Art.bak(_paal())
	uit["blik"] = Art.bak(_blik())
	uit["stronk"] = Art.bak(_stronk())
	uit["hoorn"] = Art.bak(_hoorn())
	var t := Penseel.new(18, 20)                                        # hier kan iemand staan
	t.vh([[5, 2], [13, 2], [13, 9], [17, 9], [9, 18], [1, 9], [5, 9]], Palet.GEEL, {"toon": 2})
	uit["pijl"] = _mid(t)
	for k in 3: uit["bobbel/%d" % k] = _zin(k)
	for k in 3:                                                         # het blad waar een woord op valt
		t = Penseel.new(76, 36)
		var h: float = [-7.0, 5.0, 0.0][k]
		var m := Vector2(38, 18)
		var om := func(l: Array) -> Array: return l.map(func(q: Array) -> Array:
			var v := (Vector2(q[0], q[1]) - m).rotated(deg_to_rad(h)) + m
			return [v.x, v.y])
		var rij: Array = [Color("#FFF0B4"), Color("#FBDE8C"), Color("#F9D07A"), Color("#E3AA58"), Color("#C38A50")]
		t.vh(om.call([[4, 18], [12, 10], [24, 7], [38, 6], [52, 7], [63, 11], [70, 18], [62, 25], [50, 29], [36, 30], [22, 29], [11, 25]]), rij, {"toon": 1})
		t.st(om.call([[70, 18], [75, 15]]), 2.0, Palet.HOUT, {"toon": 4})
		for s: Array in [[[10, 18], [18, 12]], [[10, 18], [18, 24]], [[62, 18], [55, 11]], [[62, 18], [55, 25]]]: t.st(om.call(s), 1.0, [rij[3], rij[3], rij[3]], {"lijn": false, "glad": true, "op": true})
		uit["woordblad/%d" % k] = _mid(t)

## De zin onderweg: een wit kaartje met twee regels letters, een dikke donkere rand en twee vleugeltjes die slaan. Zo zie je hem op goud, groen en roze blad.
static func _zin(k: int) -> Art.Plaat:
	var kl := {"o": INKT, "w": Color("#FFFDF6"), "c": Color("#F3E6D2"), "t": INKT.lerp(Color.WHITE, 0.18), "g": Palet.GEEL[1], "G": Palet.GEEL[2], "b": Palet.BLAUW[0], "B": Palet.BLAUW[1]}
	var vleugel: Array = [
		["......", "......", "......", "......", "..oooo", ".obbbo", "obBBbo", "oBBbbo", ".ooobo", "...ooo"],
		["......", "...oo.", "..obbo", ".obBbo", ".obBbo", "..obbo", "...obo", "....oo", "......", "......"],
		["..oo..", ".obbo.", ".obBbo", ".obBbo", "..obBo", "..obbo", "...obo", "....oo", "......", "......"]][k]
	var lijf := [".oooooooooooooooo.", "owwwwwwwwwwwwwwwwo", "owwwwwwwwwwwwwwwwo", "owttttwtttwttttwwo", "owttttwtttwttttwwo", "owwwwwwwwwwwwwwwwo", "owtttwtttttwwwwwwo", "owtttwtttttwwwwwwo", "owwwwwwwwwwwwwwwwo", "occcccccccccccccco", ".oooooooooooooooo."]
	var rij: Array = []
	for y in 14:
		var v: String = vleugel[y - 1] if y >= 1 and y < 11 else "......"
		var m: String = lijf[y - 2] if y >= 2 and y < 13 else ".................."
		rij.append(v + m + v.reverse())
	return Teken.vel(rij, kl, -15, -8)

## Een paal van de lijn: hoog, met een rond plankje om op te zitten en een koperen hoorntje eronder. Voetpunt onder; het plankje ligt 72 px hoger.
static func _paal() -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.6, 34, Palet.HOUT[3], 2.1)
	Vorm.spikkel(v, 0, [Palet.HOUT[2], Palet.HOUT[4], Palet.HOUT[3]], 0.45, 3)
	for i in 26:                                                         # klimop die de storm liet zitten
		var h := i * 0.7
		if i % 5 == 4: continue
		Vorm.bx(v, roundi(cos(h) * 2.6), 1 + i, roundi(sin(h) * 2.6), 1, 1, 1, Palet.MOS[2 + i % 3])
	for y in [31, 32]: Vorm.cil(v, 0, y, 0, 3.0, 1, KOPER[2])
	Vorm.cil(v, 0, 34, 0, 9.0, 1, Palet.HOUT[4])
	Vorm.cil(v, 0, 35, 0, 9.4, 1, Palet.HOUT[1])
	for q: Dictionary in v: if q["y"] == 35 and posmod(q["x"] + 40, 4) == 0: q["k"] = Palet.HOUT[2]
	for i in 4: Vorm.cil(v, 4 + i, 27, 4 + i, 1.0 + i * 0.75, 1 + i / 2, KOPER[1 + i / 2])      # het hoorntje, schuin naar ons toe
	return v

## Het blikje waar je in praat: wit en roze, open naar boven, met de draad onderaan.
static func _blik() -> Array:
	var v: Array = []
	for y in 13:
		var c: Color = Palet.STEEN[1] if y in [0, 12] else (Palet.WITHOUT[0] if y in [4, 5, 8] else Palet.ROZE[3])
		Vorm.cil(v, 0, y, 0, 6.4 if y in [0, 12] else 6.0, 1, c)
	for q: Dictionary in v:
		if q["y"] == 12 and Vector2(q["x"], q["z"]).length() < 4.9: q["k"] = Palet.GROT[5] if Vector2(q["x"] + 1, q["z"] + 1).length() < 3.6 else Palet.GROT[3]
		elif q["y"] == 0: q["k"] = Palet.STEEN[2]
	return v

static func _stronk() -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 7.0, 9, Palet.HOUT[4], 6.2)
	Vorm.spikkel(v, 0, [Palet.HOUT[3], Palet.HOUT[5], Palet.HOUT[4]], 0.4, 7)
	Vorm.cil(v, 0, 9, 0, 6.6, 1, Palet.HOUT[1])
	for q: Dictionary in v: if q["y"] == 9 and int(Vector2(q["x"], q["z"]).length() + 0.5) in [2, 5]: q["k"] = Palet.HOUT[2]
	for i in 3: Vorm.bx(v, 6 - i * 5, 0, 5 - i, 3, 2, 3, Palet.HOUT[4])
	return v

## Waar de zin eruit komt, bij wie er luistert: een koperen hoorn op een poot, de mond schuin omhoog naar linksonder.
static func _hoorn() -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 3.4, 1, Palet.HOUT[4])
	Vorm.cil(v, 0, 1, 0, 1.2, 15, Palet.HOUT[4])
	for i in 9:
		var r := 1.3 + i * i * 0.075
		var n := v.size()
		Vorm.ell(v, 0, 17 + i * 0.45, -2.0 + i * 1.15, r, r, 1.0, KOPER[1] if i < 8 else KOPER[0])
		for j in range(n, v.size()): if v[j]["y"] < 17 + i * 0.45 - r * 0.3: v[j]["k"] = KOPER[2]
	for q: Dictionary in v: if q["z"] >= 8 and Vector2(q["x"], q["y"] - 20.6).length() < 4.4: q["k"] = KOPER[5] if Vector2(q["x"], q["y"] - 20.6).length() < 2.6 else KOPER[4]
	return v

# ------------------------------------------------------------------ de trein en de boom

## De loc zonder lampen: twee lampen zitten er los op, dan kan er een aan, en een af.
static func _trein(uit: Dictionary) -> void:
	var v: Array = Station._locovorm({}).filter(func(q: Dictionary) -> bool: return not (q["z"] in [15, 16, 17, 18] and q["y"] >= 22 and q["y"] <= 26 and absi(q["x"]) < 4))
	uit["loc"] = Art.bak(v)
	for i in 2: for k in 2: uit["lamp%d/%d" % [i + 1, k]] = _deel(v, _lamp([-7, 3][i], k == 1))
	uit["lamp_los"] = Art.bak(_lamp(-2, false).map(func(q: Dictionary) -> Dictionary: return {"x": q["x"], "y": q["y"] - 19, "z": q["z"] - 15, "k": q["k"]}))
	uit["lamp_los_aan"] = Art.bak(_lamp(-2, true).map(func(q: Dictionary) -> Dictionary: return {"x": q["x"], "y": q["y"] - 19, "z": q["z"] - 15, "k": q["k"]}))
	uit["wagon"] = Art.bak(Station.wagon({}))
	var kl := {"b": Palet.BLAUW[3], "B": Palet.BLAUW[5], "c": Palet.BLAUW[2], "y": Palet.GEEL[2], "w": Palet.WITHOUT[0], "W": Palet.WITHOUT[2], "d": Station.DONKER, "n": Station.OOG, "s": Palet.STEEN[4], "p": Palet.ROZE[1]}
	const DAS := ["....ccccccc....", "..cbbbbybbbbb..", "..bbbbyyybbbb..", ".BBBBBBBBBBBBB.", ".swdddwwwdddws.", ".swdddwwwdddws.", ".swdwnwwwnwdws.", ".swdnnwwwnndws.", ".sWddwwwwwddWs.", "..sWwwnnnwwWs..", "..sWwwwnwwwWs..", "...sWwwwwwWs..."]
	uit["raam/0"] = Station._samen([[Teken.vel(DAS, kl, -7, 0), 39, -49]])
	var dicht: Array = DAS.duplicate()
	dicht[6] = ".swddddwddddws."
	dicht[7] = ".swnnnwwwnnnws."
	uit["raam/1"] = Station._samen([[Teken.vel(dicht, kl, -7, 0), 39, -49]])
	for i in 3:                                                          # een wolkje stoom, groter en groter
		var t := Penseel.new(30, 28)
		var r: float = [4.0, 6.5, 9.0][i]
		var wit := [Color("#FFFFFF"), Color("#FFFFFF"), Color("#F4F1F6"), Color("#D9D3E2"), Color("#C4BCD2")]
		for q: Array in [[0.0, 0.0, 1.0], [-0.75, 0.25, 0.66], [0.8, 0.15, 0.7], [0.15, -0.6, 0.62]]: t.ov(15 + q[0] * r, 15 + q[1] * r, r * q[2], r * q[2] * 0.92, wit, {"bol": true, "lijn": false})
		uit["stoom/%d" % i] = _mid(t, false)
	Jaar.zet("herfst", "res://plekken/boomhut")
	for k in 2: uit["boom/%d" % k] = _boom(k)
	for i in 3: uit["kruin/%d" % i] = load("res://lijn/boomhut.gd").new().los_kruin(i)
	Jaar.zet("", "")

## Alleen de voxels van `deel` die je ziet als ze op `lijf` zitten.
static func _deel(_lijf: Array, deel: Array) -> Art.Plaat:
	return Art.bak(deel)

static func _lamp(x: int, aan: bool) -> Array:
	var v: Array = []
	Vorm.bx(v, x + 1, 19, 15, 2, 1, 2, Palet.STEEN[4])
	Vorm.bx(v, x, 20, 14, 4, 5, 3, Palet.GEEL[3])
	Vorm.bx(v, x - 0, 25, 14, 4, 1, 3, Palet.GEEL[1])
	Vorm.bx(v, x, 21, 17, 4, 3, 1, Palet.LICHT if aan else Palet.STEEN[2])
	if not aan: Vorm.bx(v, x, 23, 17, 1, 1, 1, Palet.STEEN[0])
	return v

## De omgewaaide boom: de kruin tegen de neus van de loc, de stam naar linksvoor, met zijn wortels in de lucht. Voetpunt = midden van de kruin op de grond.
static func _boom(k: int) -> Art.Plaat:
	var v: Array = []
	Vorm.tak(v, Vector3(0, 8, 0), Vector3(6, 5, 34), 2.4, Palet.HOUT[4])
	Vorm.tak(v, Vector3(6, 5, 34), Vector3(7, 4, 44), 3.0, Palet.HOUT[4])
	for q: Array in [[7, 14, 48], [0, 8, 50], [14, 7, 49], [4, -1, 49], [11, 13, 46]]: Vorm.tak(v, Vector3(7, 4, 44), Vector3(q[0], q[1], q[2]), 1.0, Palet.HOUT[5])
	Vorm.spikkel(v, 0, [Palet.HOUT[3], Palet.HOUT[5]], 0.35, 5)
	Vorm.tak(v, Vector3(3, 7, 18), Vector3(12, 14, 14), 0.8, Palet.HOUT[4])
	var i := 0
	for q: Array in [[0, 10, -2, 11.0], [-9, 9, 5, 8.0], [9, 9, 4, 8.5], [2, 16, 6, 8.5], [3, 8, 14, 7.0], [13, 15, 14, 4.0]]:
		Vorm.loof(v, q[0], q[1], q[2], q[3], q[3] * 0.82, q[3], Jaar.GOUD if i % 3 == 1 else Jaar.ORANJE, {"zaad": 11 + i + k * 20, "ruw": 0.5})
		i += 1
	return Art.bak(v)

# ------------------------------------------------------------------ Rem en het kuiken

static func _rem(uit: Dictionary) -> void:
	var d = Rem.new()
	d.id = "rem"
	d.geg = d.gegevens()
	d.C = d.geg["kleuren"]
	for h: String in Rem.EIGEN: uit["rem/" + h] = d.plaat(h, 3)
	for k in 2:                                                          # het kuiken met de rugzak, op het dak van de wagon
		var p := Beestjes.plaat("kuiken", ["rust", "piep"][k], 3)
		var img := Image.create_empty(p.img.get_width() + 8, p.img.get_height(), false, Image.FORMAT_RGBA8)
		img.blit_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i.ZERO)
		var x := p.img.get_width() / 2 + 1
		var y := p.img.get_height() / 2 - 1
		var tas := [".rrrr.", "rRRRRr", "rRyyRr", "rRRRRr", "rrrrrr", ".rrrr."]
		for j in tas.size(): for i in tas[j].length(): if tas[j][i] != ".": img.set_pixel(x + i, y + j, {"r": Palet.ROOD[3], "R": Palet.ROOD[2], "y": Palet.GEEL[2]}[tas[j][i]])
		uit["kuiken/%d" % k] = Art.Plaat.new(img, p.dx, p.dy)

# ------------------------------------------------------------------ losse dingen

static func _dingen(uit: Dictionary) -> void:
	uit["bal"] = _mid(_p(16, func(t: Penseel) -> void:
		t.ov(8, 8, 6, 6, Palet.WITHOUT, {"bol": true, "toon": 1})
		t.vh([[8, 1], [12, 3], [10, 8], [12, 13], [8, 15], [5, 13], [7, 8], [5, 3]], Palet.ROOD, {"op": true, "toon": 2, "glad": true})))
	uit["stok"] = _mid(_p(56, func(t: Penseel) -> void:
		t.st([[4, 30], [22, 28], [52, 26]], 4.0, Palet.HOUT, {"toon": 3})
		t.st([[36, 27], [42, 18]], 2.6, Palet.HOUT, {"toon": 3})
		t.ov(43, 16, 4, 2.6, Palet.HERFST, {"toon": 2, "hoek": -30})))
	uit["koek"] = _mid(_p(20, func(t: Penseel) -> void:
		t.ov(10, 10, 7.6, 7, [Color("#F9DDAE"), Color("#EFC68C"), Color("#E0AC70"), Color("#C68C5A"), Color("#A36E4C")], {"bol": true, "toon": 1})
		for q: Array in [[7, 7], [12, 6], [13, 11], [8, 12], [10, 9]]: t.zet(q[0], q[1], ["AA", "AA"])))
	uit["touw"] = _mid(_p(24, func(t: Penseel) -> void:
		t.ring(12, 13, 8, 6, 3, Palet.ZAND, {"toon": 2})
		t.st([[18, 9], [22, 4]], 2.4, Palet.ZAND, {"toon": 2})))
	uit["maan"] = _mid(_p(40, func(t: Penseel) -> void:
		t.ov(20, 20, 14, 14, [Color("#FFFFFF"), Color("#FBFAF2"), Color("#F1EFEA"), Color("#DEDFE8"), Color("#CCD2E4")], {"bol": true, "toon": 1, "lijn": false})
		for q: Array in [[15, 16, 3.0], [24, 24, 3.8], [25, 14, 1.8], [15, 26, 1.7]]: t.ov(q[0], q[1], q[2], q[2] * 0.85, [Color("#DEDFE8"), Color("#DEDFE8"), Color("#D3D6E4"), Color("#CCD2E4")], {"op": true, "lijn": false, "toon": 2})))
	for i in 6:                                                          # vallend blad: drie kleuren, plat en op zijn kant
		uit["blaadje/%d" % i] = _mid(_p(14, func(t: Penseel) -> void:
			var rij: Array = [Palet.HERFST, Palet.GEEL, Palet.ROOD][i % 3]
			if i < 3: t.vh([[2, 8], [5, 4], [9, 3], [12, 6], [9, 10], [5, 11]], rij, {"toon": 2})
			else: t.vh([[3, 7], [7, 5], [12, 7], [7, 9]], rij, {"toon": 2})
			t.st([[2, 8.5], [6, 7]], 1.0, [rij[4], rij[4], rij[4]], {"lijn": false, "glad": true})))
	uit["ster"] = _mid(_p(14, func(t: Penseel) -> void:
		t.vh([[7, 1], [8.6, 5.4], [13, 7], [8.6, 8.6], [7, 13], [5.4, 8.6], [1, 7], [5.4, 5.4]], Palet.GEEL, {"toon": 1})))
	# wat Tjilp in handen krijgt als je onzin verstuurt; de naam is het laatste stuk van de zin-id
	uit["ding/bal"] = uit["bal"]
	uit["ding/vlag"] = _mid(_p(28, func(t: Penseel) -> void:
		t.st([[6, 3], [6, 26]], 2.4, Palet.HOUT, {"toon": 3})
		t.vh([[7, 4], [16, 6], [25, 4], [23, 10], [25, 16], [16, 18], [7, 16]], Palet.BLAUW, {"toon": 2})
		t.ov(15, 11, 3, 3, Palet.GEEL, {"op": true, "toon": 2, "glad": true})))
	uit["ding/hoed"] = _mid(_p(28, func(t: Penseel) -> void:
		t.vh([[14, 4], [22, 17], [6, 17]], Palet.WITHOUT, {"toon": 0})
		t.vh([[2, 16], [26, 16], [22, 23], [6, 23]], Palet.WITHOUT, {"toon": 1})
		for x: int in [8, 13, 18]: t.zet(x, 19, ["SSS"])))
	uit["ding/veren"] = _mid(_p(24, func(t: Penseel) -> void:
		t.ov(12, 11, 4.6, 9.4, Palet.BLAUW, {"toon": 2, "hoek": 28})
		t.st([[17, 3], [6, 21]], 1.4, Palet.WITHOUT, {"toon": 1, "lijn": false})))
	uit["ding/lied"] = _mid(_p(24, func(t: Penseel) -> void:
		t.st([[9, 18], [9, 5], [19, 3], [19, 15]], 2.6, Palet.LILA, {"toon": 4})
		t.ov(6.5, 18, 3.8, 3, Palet.LILA, {"toon": 3, "hoek": -20})
		t.ov(16.5, 15.5, 3.8, 3, Palet.LILA, {"toon": 3, "hoek": -20})))
	uit["ding/mand"] = _mid(_p(28, func(t: Penseel) -> void:
		t.ring(14, 13, 9, 11, 2.4, Palet.HOUT, {"toon": 3, "van": 180, "tot": 360})
		t.vh([[3, 12], [25, 12], [22, 25], [6, 25]], Palet.HOUT, {"toon": 1})
		for y: int in [15, 18, 21]: for x in range(6, 23, 4): t.zet(x + (y / 3 % 2) * 2, y, ["ee"])))
	uit["ding/molen"] = _mid(_p(30, func(t: Penseel) -> void:
		t.st([[15, 14], [15, 29]], 2.4, Palet.HOUT, {"toon": 3})
		for i in 4: t.ov(15 + cos(i * PI / 2 + 0.6) * 6.5, 12 + sin(i * PI / 2 + 0.6) * 6.5, 6, 3.4, [Palet.ROOD, Palet.GEEL, Palet.BLAUW, Palet.MINT][i], {"toon": 2, "hoek": rad_to_deg(i * PI / 2 + 0.6)})
		t.ov(15, 12, 2, 2, Palet.GEEL, {"toon": 0})))
	uit["ding/touw"] = uit["touw"]
	uit["ding/wuif"] = _mid(_p(28, func(t: Penseel) -> void:
		for q: Array in [[19, 7, -50], [17, 13, -28], [15, 19, -8]]: t.ov(q[0], q[1], 8.5, 3.6, Palet.BLAUW, {"toon": 2, "hoek": q[2]})
		t.ov(8, 16, 4, 6.5, Palet.BLAUW, {"toon": 3})))
	uit["ding/naam"] = _mid(_p(28, func(t: Penseel) -> void:
		t.vh([[4, 12], [10, 11], [22, 4], [22, 24], [10, 17], [4, 16]], KOPER, {"toon": 1})
		t.ov(22, 14, 3, 10, KOPER, {"toon": 3})))
	uit["ding/stamp"] = _mid(_p(24, func(t: Penseel) -> void:
		t.st([[12, 3], [12, 14]], 3.4, Palet.GEEL, {"toon": 4})
		for x: int in [5, 12, 19]: t.st([[12, 14], [x, 20]], 3.6, Palet.GEEL, {"toon": 3})))
	uit["ding/zee"] = _mid(_p(32, func(t: Penseel) -> void:
		t.vh([[3, 20], [14, 12], [18, 19], [7, 27]], Palet.MINT, {"toon": 2})
		t.vh([[13, 11], [25, 3], [30, 12], [18, 20]], Palet.MINT, {"toon": 1})
		t.st([[13, 11], [18, 20]], 2.4, Palet.GEEL, {"toon": 3})
		t.st([[25, 3], [30, 12]], 2.4, Palet.GEEL, {"toon": 3})))

static func _p(maat: int, f: Callable) -> Penseel:
	var t := Penseel.new(maat, maat)
	f.call(t)
	return t

# ------------------------------------------------------------------ wat een dier van een zin maakt

## Een rond plaatje van 24 x 24 bij de kop, zodra het kind die kwaal een keer gezien heeft.
static func _kwalen(uit: Dictionary) -> void:
	var maak := func(naam: String, f: Callable) -> void:
		var t := Penseel.new(24, 24)
		t.ov(12, 12, 11.4, 11.4, Palet.WITHOUT, {"toon": 0, "glad": true})
		f.call(t)
		uit["kwaal/" + naam] = _mid(t)
	maak.call("stok", func(t: Penseel) -> void:
		t.st([[5, 16], [19, 9]], 3.0, Palet.HOUT, {"toon": 3})
		t.st([[13, 12], [14, 6]], 2.0, Palet.HOUT, {"toon": 3}))
	maak.call("lekker", func(t: Penseel) -> void:
		t.ov(12, 12, 6.4, 6, [Color("#F9DDAE"), Color("#EFC68C"), Color("#E0AC70"), Color("#C68C5A"), Color("#A36E4C")], {"toon": 1})
		for q: Array in [[9, 9], [14, 10], [11, 14]]: t.zet(q[0], q[1], ["AA", "AA"]))
	maak.call("meer", func(t: Penseel) -> void:                        # twee wortels, waar er een was
		for q: Array in [[8, 13], [16, 13]]:
			t.vh([[q[0] - 3, q[1] - 4], [q[0] + 3, q[1] - 4], [q[0], q[1] + 6]], Palet.HERFST, {"toon": 3})
			t.st([[q[0], q[1] - 5], [q[0], q[1] - 8]], 2.4, Palet.LOOF, {"toon": 3}))
	maak.call("maan", func(t: Penseel) -> void:
		t.ov(12, 12, 7, 7, Palet.GEEL, {"toon": 1})
		t.ov(15.5, 10, 5.6, 5.6, Palet.WITHOUT, {"toon": 0, "glad": true, "lijn": false}))
	maak.call("liever", func(t: Penseel) -> void:                      # een slurf die nee wijst: heen en weer
		t.st([[6, 9], [18, 9]], 2.2, Palet.BLAUW, {"toon": 4})
		t.vh([[7, 5], [7, 13], [2.6, 9]], Palet.BLAUW, {"toon": 4})
		t.vh([[17, 5], [17, 13], [21.4, 9]], Palet.BLAUW, {"toon": 4})
		t.ov(12, 17, 2.2, 2.2, Palet.BLAUW, {"toon": 4}))
	maak.call("kuiken", func(t: Penseel) -> void:
		t.ov(12, 13, 6.6, 6.2, Palet.GEEL, {"toon": 2})
		t.zet(8, 11, ["k", "k"])
		t.zet(14, 11, ["k", "k"])
		t.zet(10, 14, ["OOO", ".O."])
		t.st([[12, 7], [13, 4]], 1.6, Palet.GEEL, {"toon": 3}))
	maak.call("kort", func(t: Penseel) -> void:                        # de laatste stukjes vallen eraf
		t.st([[4, 9], [12, 9]], 3.0, Palet.LILA, {"toon": 4})
		t.st([[15, 12], [17, 13]], 2.6, Palet.LILA, {"toon": 3})
		t.st([[18, 18], [19, 19]], 2.4, Palet.LILA, {"toon": 2}))
