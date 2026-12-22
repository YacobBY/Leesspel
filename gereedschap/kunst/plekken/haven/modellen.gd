# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de haven: de boot van schipper Roest, de kraan, de was, en wie er in de klikgrapjes woont.
## `beeld` kiest het bewegingsplaatje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Hout := preload("res://voorwerpen/hout.gd")

const OOG := Color("#4A3F47")
const HOUT: Array = Palet.HOUT
const ROEST := [Color("#F2B08A"), Color("#E3936F"), Color("#CD7859"), Color("#AF604E"), Color("#8C4D48")]   # het zeil

## Leeft, vliegt of geeft licht: daar blijft in de winter geen sneeuw op liggen.
const LEVEND := ["rook", "meeuw", "vuurlicht", "vogel"]

static func tabel() -> Dictionary:
	return {"vissersboot": vissersboot, "bootogen": bootogen, "rook": rook, "kraan": kraan, "haak": haak, "tonpoot": tonpoot, "laars": laars, "meeuw": meeuw,
		"was": was, "walvis": walvis, "vuurlicht": vuurlicht, "boei": boei, "havenbord": havenbord, "nethoop": nethoop, "meerpaal": meerpaal,
		"loopplank": loopplank, "tros": tros, "viskrat": viskrat, "vogel": vogel}

# ------------------------------------------------------------------ de boot

## De boot langs z, de boeg naar achteren (-z). zeil: "slap" of "bol"; beeld: hoe de wimpel en het bolle zeil bewegen.
static func vissersboot(p := {}) -> Array:
	var v: Array = []
	var bol: bool = p.get("zeil", "slap") == "bol"
	var k := int(p.get("beeld", 0))
	const HALF := 28
	for z in range(-HALF, HALF + 1):
		var t := float(z) / HALF
		var w := 10.0 * (1.0 - pow(absf(t), 2.3 if t < 0.0 else 5.0)) + (3.4 * t if t > 0.0 else 0.0) * 0.6
		if t > 0.86: w = minf(w, 7.4 - (t - 0.86) * 12.0)
		var boord := roundi(10.0 + 7.0 * pow(maxf(0.0, -t), 2.2) + 3.0 * pow(maxf(0.0, t), 2.0))
		var kiel := roundi(7.0 * pow(maxf(0.0, -t), 5.0) + 2.0 * pow(maxf(0.0, t), 6.0))
		for y in range(kiel, boord + 1):
			var half := maxf(0.6, w * (0.74 + 0.26 * float(y) / boord))
			for x in range(-11, 12):
				if absf(x) > half: continue
				var schil := absf(x) > half - 1.5 or z <= -HALF + 1 or z >= HALF - 1
				if y == boord:
					if schil: v.append({"x": x, "y": y, "z": z, "k": HOUT[1]})
				elif schil or y <= kiel + 1:
					var c: Color = Palet.BLAUW[4]
					if y == boord - 1: c = Palet.BLAUW[5]
					elif y == boord - 3: c = Palet.WITHOUT[0]
					elif y < 4: c = Palet.ROOD[3]
					v.append({"x": x, "y": y, "z": z, "k": c})
				elif y == 6: v.append({"x": x, "y": y, "z": z, "k": HOUT[2 if posmod(x, 3) else 3]})
	# het hok, met ronde raampjes en een dak
	Vorm.bx(v, -6, 6, 0, 13, 9, 17, Palet.PLEISTER[0])
	Vorm.verf(v, -6, 6, 6, 7, 0, 17, Palet.PLEISTER[2])
	for zz in [4, 11]:
		for y in range(9, 14):
			for z in range(-2, 3):
				var d := Vector2(z, y - 11).length()
				if d < 2.5: Vorm.verf(v, 6, 6, y, y, zz + z, zz + z, Palet.HERFST[2] if d > 1.5 else Palet.LICHT_D)
	Vorm.bx(v, -7, 15, -1, 15, 2, 19, Palet.ROOD[2])
	Vorm.verf(v, -7, 8, 15, 15, -1, 18, Palet.ROOD[3])
	for zz in [3, 8, 13]: Vorm.verf(v, -7, 8, 16, 16, zz, zz, Palet.ROOD[1])
	Vorm.bx(v, -2, 7, 17, 5, 7, 1, HOUT[4])
	# de schoorsteen
	Vorm.cil(v, -3, 17, 13, 1.6, 6, Palet.STEEN[4])
	Vorm.cil(v, -3, 23, 13, 2.3, 1, Palet.STEEN[3])
	# achterdek: een krat en de helmstok
	Vorm.tak(v, Vector3(0, 13, 26), Vector3(0, 13, 21), 0.6, HOUT[1])
	# de mast met touwen
	Vorm.bx(v, -1, 6, -8, 2, 57, 2, HOUT[3])
	for y in [28, 36, 44]: Vorm.bx(v, -1, y, -8, 3, 1, 3, HOUT[1])
	Vorm.bx(v, -1, 63, -8, 2, 2, 2, Palet.GEEL[2])
	Vorm.tak(v, Vector3(0, 20, -6), Vector3(1, 21, 20), 0.6, HOUT[2])
	Vorm.tak(v, Vector3(0, 46, -7), Vector3(1, 65, 15), 0.6, HOUT[2])
	_zeil(v, bol, k)
	# de wimpel: hangt langs de mast, of wappert naar de boeg
	for i in 11:
		if bol: Vorm.bx(v, roundi(sin(i * 0.9 + k * PI / 2.0) * 1.2), 62 - i / 5, -9 - i, 1, maxi(1, 4 - i / 3), 1, Palet.GEEL[2 if i % 4 < 2 else 1])
		elif i < 8: Vorm.bx(v, 1, 62 - i, -9 - (i % 3) / 2, 1, 1, 2 if i < 6 else 1, Palet.GEEL[2 if i % 4 < 2 else 3])
	return v

## De twee ronde raampjes van het hok als ogen, over de boot heen. 0 niets, 1 half dicht, 2 kijkt naar de boeg, 3 kijkt naar ons, 4 blij.
static func bootogen(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(48, 34, false, Image.FORMAT_RGBA8)
	var o := Vector2i(12, 34)
	if k == 0: return Art.Plaat.new(img, -o.x, -o.y)
	for zz: int in [4, 11]:
		# het midden van het raam op de zijwand (x = 7): een stap in z is 2 px naar links en 1 omlaag
		var m := Vector2(14.0 - zz * 2.0 - 1.0, 7.0 + zz - 22.0 - 0.5)
		for y in 34:
			for x in 48:
				var q := Vector2(x + 0.5, y + 0.5) - Vector2(o) - m
				q.y += q.x * 0.5                                        # terug naar een recht rondje
				if q.length() > 5.9: continue
				var c: Color = Palet.WITHOUT[0]
				if q.length() > 4.9: c = HOUT[5]
				elif k == 1: c = Palet.ROOD[1] if q.y < 1.0 else c
				elif k == 4: c = OOG if absf(q.y - absf(q.x) * 0.8 + 1.4) < 1.0 and absf(q.x) < 4.0 else c
				else:
					var pu := q - (Vector2(1.6, -0.4) if k == 2 else Vector2(-1.2, 1.0))
					if pu.length() < 2.7: c = OOG
					if (pu - Vector2(0.9, -1.1)).length() < 0.9: c = Palet.WITHOUT[0]
				img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -o.x, -o.y)

## Het zeil tussen mast en giek. Slap: het hangt in plooien. Bol: het duwt naar ons toe. Met lapjes en een visje erop.
static func _zeil(v: Array, bol: bool, k: int) -> void:
	for z in range(-6, 22):
		var u := (z + 6) / 27.0
		var onder := lerpf(21.0, 22.0, u)
		var boven := lerpf(46.0, 65.0, u * 1.3)
		if not bol:
			onder -= 3.4 * absf(sin(u * PI * 2.0))                 # zakt uit over de giek
			boven -= 2.4 * absf(sin(minf(1.0, u * 1.3) * PI * 2.0))
		for y in range(roundi(onder), roundi(boven) + 1):
			var h := clampf((y - 21.0) / 40.0, 0.0, 1.0)
			var eind := lerpf(21.0, 14.5, h)                         # de achterkant van het zeil
			eind += 2.0 * sin(h * PI) if bol else -4.0 * sin(minf(1.0, h * 1.1) * PI)
			if z > eind: continue
			var w := clampf((z + 6) / (eind + 6.5), 0.0, 1.0)      # 0 bij de mast, 1 bij de achterkant
			var x := 1
			var c := 2
			if bol:
				var b := sin(w * PI) * sin(clampf(0.08 + h * 0.92, 0.0, 1.0) * PI)
				x = 1 + roundi(b * (5.4 + 0.6 * sin(k * PI / 2.0)))
				c = 1 if b > 0.62 else (2 if b > 0.22 else 3)
			else:
				# plooien als slappe bogen: vast aan de mast en de gaffel, doorgezakt in het midden
				var boog := y + 7.5 * sin(w * PI) + 5.0 * w
				var q := fposmod(boog, 9.0)
				c = 3 if q < 1.8 else (1 if q > 4.6 and q < 7.6 else 2)
				if w > 0.93 or w < 0.04: c = 3
			var kl: Color = ROEST[c]
			# twee lapjes, met een steek eromheen
			for l in [[2, 30, 6, 6, Palet.GEEL[2], Palet.GEEL[4]], [8, 45, 5, 5, Palet.BLAUW[2], Palet.BLAUW[4]]]:
				var a: int = z - l[0]
				var b2: int = y - l[1]
				if a >= 0 and a < l[2] and b2 >= 0 and b2 < l[3]: kl = l[5] if (a in [0, l[2] - 1] or b2 in [0, l[3] - 1]) and (a + b2) % 2 == 0 else l[4]
			Vorm.bx(v, x - 1, y, z, 2, 1, 1, kl)

## Rook uit de schoorsteen: recht omhoog, want er is geen wind. 6 beeldjes.
static func rook(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(15, 40, false, Image.FORMAT_RGBA8)
	for i in 3:
		var t := fposmod(k / 6.0 + i / 3.0, 1.0)                    # 0 = net uit de pijp
		var c := Vector2(7.0 + sin(t * 5.0 + i) * 1.6, 36.0 - t * 32.0)
		var r := 2.2 + t * 3.0
		for y in 40:
			for x in 15:
				var d := Vector2(x + 0.5, y + 0.5) - c
				if d.length() > r or (t > 0.72 and (x + y) % 2 == 0): continue
				img.set_pixel(x, y, Palet.WITHOUT[0] if d.x + -d.y > -0.4 * r else Palet.STEEN[1])
	return Art.Plaat.new(img, -7, -38)

const LIJN := 14.0        ## zoveel hoger is het lijntje bij de mast dan bij de boeg

## De was van de schipper aan een lijntje langs z. 0 hangt stil, 1 .. 3 danst.
static func was(p := {}) -> Art.Plaat:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var wit: Array = Palet.WITHOUT
	var op: int = [0, 0, 1, 0][k]
	# streepjestrui: mouwen zwaaien mee
	var t := op
	for y in 8: Vorm.bx(v, 0, t - y - 1, 17, 1, 1, 6, Palet.BLAUW[4] if y % 3 == 1 else wit[0])
	for s in 2:
		var uit: int = [0, 2, 3, 1][k]
		for y in 6: Vorm.bx(v, 0, t - 1 - y + (uit if y > 1 else 0), (16 - y * uit / 5) if s == 0 else (23 + y * uit / 5), 1, 1, 1, Palet.BLAUW[4] if y % 3 == 1 else wit[0])
	# de grote onderbroek met hartjes: de pijpen schoppen om de beurt
	var b := op
	Vorm.bx(v, 0, b - 5, 7, 1, 5, 8, Palet.ROZE[0])
	Vorm.bx(v, 0, b - 1, 7, 1, 1, 8, Palet.ROZE[2])
	for s in 2:
		var been: int = [[0, 0], [-5, 0], [0, 5], [-4, 4]][k][s]
		for y in 7:
			var schop := roundi(been * y / 6.0)
			Vorm.bx(v, 0, b - 6 - y + roundi(absf(schop) * 0.8), (7 if s == 0 else 12) + schop, 1, 1, 3, Palet.ROZE[0] if y < 6 else Palet.ROZE[2])
	for q in [[8, 3], [12, 3], [10, 4], [7 if k == 0 else 9, 5]]: Vorm.verf(v, 0, 0, b - q[1], b - q[1], q[0], q[0], Palet.ROOD[2])
	# een enkele sok. Waar is de andere?
	var c := op
	var zw: int = [0, 1, -1, 1][k]
	for y in 7: Vorm.bx(v, 0, c - 1 - y, 2 + (zw if y > 3 else 0), 1, 1, 2, Palet.GEEL[2] if y % 2 else Palet.MINT[3])
	Vorm.bx(v, 0, c - 7, 1 + zw, 1, 2, 3, Palet.MINT[3])
	for q in [[3, c], [8, b], [13, b], [18, t], [21, t]]: Vorm.bx(v, 0, q[1] - 1, q[0], 1, 2, 1, HOUT[1])
	for q in v: q["y"] += roundi(clampf(q["z"], 0, 24) * LIJN / 24.0)         # alles hangt aan een schuin lijntje
	# het lijntje zelf is dunner dan een voxel: dat komt er in pixels op
	var pl := Art.bak(v)
	var img := Image.create_empty(66, 74, false, Image.FORMAT_RGBA8)
	var o := Vector2i(6, 48)                                       # voxel (0, 0, 24) ligt hier 48 px opzij
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), o + Vector2i(48 + pl.dx, pl.dy))
	for i in 50:
		var z := i / 2.0 - 1.0
		var y := z / 24.0 * LIJN + op - sin(PI * clampf(z / 25.0, 0.0, 1.0)) * 0.8
		var q := o + Vector2i(48 - roundi(z * 2.0), roundi(z - y * 2.0))
		if img.get_used_rect().size.x > 0 and q.x >= 0 and q.x < 66 and q.y >= 0 and q.y < 73:
			img.set_pixel(q.x, q.y, Palet.ZAND[1])
			img.set_pixel(q.x, q.y + 1, HOUT[4])
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 48 - 6, r.position.y - 48)

# ------------------------------------------------------------------ de kraan

## Houten havenkraan; de arm wijst op het scherm naar rechts (+x, -z).
static func kraan(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -5, 0, -5, 11, 2, 11, Palet.STEEN[2])
	Vorm.bx(v, -4, 2, -4, 9, 1, 9, HOUT[4])
	Vorm.bx(v, -2, 2, -2, 5, 33, 5, HOUT[3])
	Vorm.verf(v, -2, 2, 10, 10, -2, 2, HOUT[5])
	Vorm.verf(v, -2, 2, 27, 27, -2, 2, HOUT[5])
	for i in 16: Vorm.bx(v, -4 + i, 35, 3 - i, 2, 3, 2, HOUT[2 if i % 6 else 4])      # de arm
	Vorm.bx(v, -5, 34, 3, 4, 5, 4, Palet.STEEN[3])                                       # tegengewicht
	Vorm.tak(v, Vector3(2, 21, -2), Vector3(9, 34, -9), 0.7, HOUT[4])
	Vorm.bx(v, 10, 34, -11, 3, 1, 3, Palet.STEEN[4])
	# het wiel met de slinger
	for y in range(-5, 6):
		for x in range(-5, 6):
			var d := Vector2(x, y).length()
			if d <= 5.2 and (d > 3.7 or absi(x) == absi(y) or d < 1.6): Vorm.bx(v, x, 14 + y, 3, 1, 1, 1, Palet.ROOD[2] if d > 3.7 else HOUT[1])
	Vorm.bx(v, 3, 17, 4, 1, 1, 3, Palet.STEEN[3])
	# een lantaarntje aan de paal
	Vorm.bx(v, 3, 27, 0, 4, 1, 1, Palet.STEEN[4])
	Vorm.bx(v, 5, 21, -1, 3, 5, 3, Palet.LICHT_D)
	Vorm.bx(v, 5, 25, -1, 3, 2, 3, Palet.STEEN[4])
	Vorm.bx(v, 5, 20, -1, 3, 1, 3, Palet.STEEN[4])
	return v

## Touw en haak. 0 hangt, 1 zakt, 2 in het water, 3 een sok, 4 een inktvis die sokken aan heeft, 5 hij zwaait.
static func haak(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lang: int = [26, 44, 60, 24, 20, 20][k]
	var last: Art.Plaat = null
	if k == 3: last = Art.bak(_sok())
	if k >= 4: last = Art.bak(Vorm.draai(inktvis({"beeld": k - 4})))        # hij kijkt naar ons, niet het beeld uit
	var img := Image.create_empty(64, 84, false, Image.FORMAT_RGBA8)
	for y in lang:
		img.set_pixel(31, y, HOUT[2] if y % 4 < 2 else HOUT[1])
		img.set_pixel(32, y, HOUT[4])
	var haakje := Teken.vel([".SSSS.", ".SssS.", "..SS..", "..SS..", "..SS.S", "S.SS.S", "SSSSSS", ".SSSS."], {"S": Palet.STEEN[5], "s": Palet.STEEN[2]})
	img.blend_rect(haakje.img, Rect2i(0, 0, 6, 8), Vector2i(29, lang))
	if last != null: img.blend_rect(last.img, Rect2i(Vector2i.ZERO, last.img.get_size()), Vector2i(32 + last.dx, lang + 7))
	if k == 2:
		for y in range(lang - 2, 84):
			for x in 64: img.set_pixel(x, y, Color(0, 0, 0, 0))
		for q in [[8.0, 1], [15.0, 0]]:
			for a in 90:
				var r := Vector2.from_angle(a * TAU / 90.0)
				if absf(r.y) < 0.25: continue
				img.set_pixel(32 + int(r.x * q[0]), lang - 2 + int(r.y * q[0] * 0.38), Palet.ZEE[0] if q[1] else Palet.ZEE[1])
	return Art.Plaat.new(img, -32, 0)

static func _sok() -> Array:
	var v: Array = []
	for y in 8: Vorm.bx(v, 0, 3 + y, 0, 3, 1, 4, Palet.GEEL[2] if y % 2 else Palet.MINT[3])
	Vorm.bx(v, 0, 0, 0, 7, 3, 4, Palet.MINT[3])
	Vorm.verf(v, 6, 6, 0, 2, 0, 3, Palet.GEEL[2])
	return v

## Een inktvisje met een sok aan elke poot. 0 kijkt, 1 zwaait en lacht.
static func inktvis(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var poten := [[5, 4], [5, -3], [0, 5], [-4, 4], [0, -5]]
	for i in poten.size():
		var q: Array = poten[i]
		var eind := Vector3(q[0], 0, q[1])
		if k == 1 and i in [1, 3]: eind = Vector3(q[0] * 1.4 + (1 if i == 1 else -1), 10, q[1] * 1.6)
		Vorm.tak(v, Vector3(q[0] * 0.4, 6, q[1] * 0.4), eind, 0.6, Palet.LILA[2])
		for s in 4: Vorm.bx(v, eind.x - 1, eind.y + s, eind.z - 1, 3, 1, 3, Palet.GEEL[2] if s % 2 else Palet.MINT[3])
	var n := v.size()
	Vorm.ell(v, 0, 10, 0, 4.6, 5.0, 4.6, Palet.LILA[1], {"e": 2.4, "ymin": 5})
	Vorm.verf(v, 0, 1, 14, 15, 2, 3, Palet.LILA[2])
	for z in [-3, 1]:
		for y in ([9, 10, 11] if k == 0 else [10, 11]):
			_erop(v, y, z, OOG, n)
			_erop(v, y, z + 1, OOG if y != 11 else Palet.WITHOUT[0], n)
	for z in [-1, 0]: _erop(v, 7, z, OOG if k == 0 else Palet.ROOD[2], n)
	return v

## Een voxel boven op de voorkant (+x) bij (y, z): zo valt een oog of mond niet weg achter de bolling.
static func _erop(v: Array, y: int, z: int, c: Color, van := 0) -> void:
	var x := -99
	for i in range(van, v.size()):
		if v[i]["y"] == y and v[i]["z"] == z and not v[i].has("op"): x = maxi(x, v[i]["x"])
	if x > -99: v.append({"x": x + 1, "y": y, "z": z, "k": c, "op": true})

# ------------------------------------------------------------------ op de kade

## Een ton. 0 gewoon, 1 en 2: er zitten pootjes onder en oogjes boven de rand.
static func tonpoot(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v := Hout.ton()
	for q in v:
		if q["k"] == Palet.STEEN[4]: q["k"] = Palet.BLAUW[4]
	if k == 0: return v
	for q in v: q["y"] += 5
	var krab: Array = Palet.ROOD
	for i in 3:
		var a := (i - 1) * 4
		var stap := 1 if (i + k) % 2 else 0
		Vorm.tak(v, Vector3(3, 4, a), Vector3(7 + stap, 1, a + stap), 0.4, krab[2])
		Vorm.bx(v, 7 + stap, 0, a + stap, 2, 2, 1, krab[3])
		Vorm.tak(v, Vector3(a, 4, 3), Vector3(a + stap, 1, 7 + stap), 0.4, krab[2])
		Vorm.bx(v, a + stap, 0, 7 + stap, 1, 2, 2, krab[3])
	Vorm.ell(v, 0, 3.5, 0, 6.6, 2.2, 6.6, krab[2], {"e": 2.4})
	# de ogen steken op steeltjes voor de ton omhoog
	for z in [-3, 3]:
		Vorm.bx(v, 7, 4, z, 1, 6, 1, krab[2])
		Vorm.bx(v, 7, 10, z - 1, 2, 3, 3, Palet.WITHOUT[0])
		Vorm.bx(v, 9, 10, z, 1, 2, 1, OOG)
	return v

## Een oude laars waar een visje in woont. 0 leeg, 1 twee ogen, 2 kop, 3 hij betaalt met een schelp.
static func laars(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var g: Array = Palet.GEEL
	Vorm.ell(v, 1.8, 0, -0.5, 6.6, 1.4, 3.6, HOUT[5], {"e": 4.0, "ymin": 0})
	Vorm.ell(v, 3.6, 2.4, -0.5, 4.6, 3.0, 3.1, g[2], {"e": 2.8, "ymin": 2})
	for y in range(2, 13):
		for x in range(-4, 4):
			for z in range(-4, 4):
				var d := Vector2(x + 0.5, z + 0.5).length()
				if d > 3.7: continue
				if d > 2.6 or y < 10: v.append({"x": x, "y": y, "z": z, "k": g[3] if y == 11 else (HOUT[6] if y == 9 and d <= 2.6 else g[2])})
	Vorm.bx(v, 3, 6, -1, 1, 2, 2, Palet.BLAUW[2])                    # een pleister
	if k == 0: return v
	var y0: int = [0, 10, 13, 17][k]
	var n := v.size()
	var b: Array = Palet.BLAUW
	Vorm.ell(v, 0, y0, -0.5, 2.9, 4.0, 2.5, b[2], {"e": 2.4, "ymin": 10})
	Vorm.verf(v, 2, 4, 10, y0 - 1, -2, 1, b[0])
	for i in range(n, v.size()):
		if v[i]["y"] < y0 - 1 and v[i]["x"] < 2 and (v[i]["y"] + v[i]["z"]) % 3 == 0: v[i]["k"] = b[3]
	for z in [-3, 2]:
		Vorm.bx(v, 1, y0 + 2, z, 1, 2, 1, Palet.WITHOUT[0])
		Vorm.bx(v, 2, y0 + 2, z, 1, 2, 1, OOG)
	if k > 1:
		Vorm.bx(v, 3, y0 - 1, -1, 1, 1, 2, Palet.ROZE[2])
		for i in 3: Vorm.bx(v, -2 - i, y0 + 3 + i, -1, 2, 2, 1, b[3])
	if k == 3:
		Vorm.bx(v, 0, y0 - 3, -5, 2, 2, 2, b[3])
		Vorm.bx(v, 0, y0 - 3, 3, 2, 2, 2, b[3])
		# de huur: een roze schelp
		for q in [[0, 3], [1, 5], [2, 5], [3, 3]]: Vorm.bx(v, 1, y0 - 4 + q[0], 5 + (5 - q[1]) / 2, 2, 1, q[1], Palet.ROZE[1 + q[0] % 2])
	return v

## Meeuw op een paal, kijkt naar rechtsonder. 0 zit, 1 kijkt opzij, 2 krijst, 3 vleugels hoog, 4 vleugels laag.
static func meeuw(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var wit: Array = Palet.WITHOUT
	var vlieg := k >= 3
	var y := 2
	if not vlieg:
		for z in [-2, 1]: Vorm.bx(v, 0, 0, z, 1, 2, 1, Palet.HERFST[2])
	Vorm.ell(v, -0.5, y + 2.0, -0.5, 4.4, 2.2, 2.4, wit[0], {"e": 2.4})
	Vorm.bx(v, -6, y + 2, -1, 2, 1, 2, wit[2])
	if not vlieg:
		for z in [-3, 2]:
			Vorm.bx(v, -4, y + 2, z, 6, 2, 1, Palet.STEEN[2])
			Vorm.bx(v, -7, y + 2, z, 3, 1, 1, Palet.STEEN[5])
	else:
		for kant in [-1, 1]:
			for i in 9:
				var h := y + 3 + (i * 0.8 if k == 3 else -i * 0.4)
				Vorm.bx(v, -3 - i / 4, h, (-0.5 + kant * (2.5 + i)), 5 - i / 4, 1, 1, Palet.STEEN[2] if i < 7 else Palet.STEEN[5])
	var hy := y + (7 if k == 2 else 6)
	Vorm.bx(v, 2, y + 3, -1, 2, hy - y - 3, 2, wit[0])
	var n := v.size()
	Vorm.ell(v, 3.4, hy, -0.5, 2.0, 1.9, 1.9, wit[0], {"e": 2.8})
	if k == 1:
		Vorm.bx(v, 3, hy, 1, 1, 1, 3, Palet.HERFST[1])
		Vorm.verf(v, 4, 5, hy + 1, hy + 1, 0, 1, OOG)
		return v
	Vorm.oog(v, hy + 1, 1, 1, OOG, n)
	Vorm.oog(v, hy + 1, -2, 1, OOG, n)
	Vorm.bx(v, 5, hy, -1, 3, 1, 1, Palet.HERFST[1])
	if k == 2: Vorm.bx(v, 5, hy - 2, -1, 2, 1, 1, Palet.HERFST[2])
	else: Vorm.bx(v, 7, hy - 1, -1, 1, 1, 1, Palet.ROOD[2])
	return v

## Bord van de haven: een groot blad met een visje erboven. Kijkt naar linksonder; op de rechter paal staat een lantaarn.
static func havenbord(_p := {}) -> Array:
	var v: Array = []
	for x in [-11, 10]:
		Vorm.bx(v, x, 0, 0, 3, 25, 3, HOUT[4])
		Vorm.bx(v, x, 25, 0, 3, 1, 3, HOUT[1])
	Vorm.bx(v, -12, 7, 2, 26, 15, 2, HOUT[3])
	Vorm.bx(v, -10, 9, 4, 22, 11, 1, Palet.PLEISTER[0])
	for q in [[-8, 17, 16], [-8, 14, 18], [-8, 11, 11]]: Vorm.verf(v, q[0], q[0] + q[2], q[1], q[1], 4, 4, HOUT[5])
	# een lantaarn op de rechter paal
	Vorm.bx(v, 10, 26, 0, 3, 5, 3, Palet.LICHT_D)
	Vorm.bx(v, 9, 31, -1, 5, 1, 5, Palet.STEEN[4])
	Vorm.bx(v, 11, 32, 1, 1, 1, 1, Palet.STEEN[3])
	# het visje
	for q in [[-4, 25, 9, 3], [-3, 24, 7, 5], [5, 24, 1, 1], [5, 28, 1, 1], [6, 23, 2, 7], [5, 25, 2, 3]]: Vorm.bx(v, q[0], q[1], 1, q[2], q[3], 2, Palet.BLAUW[2])
	Vorm.verf(v, -3, 3, 24, 24, 1, 3, Palet.BLAUW[1])
	Vorm.verf(v, -2, -2, 27, 27, 2, 2, OOG)
	Vorm.bx(v, 0, 21, 1, 2, 3, 2, HOUT[4])
	return v

## Een berg visnet met kurken en een dobber.
static func nethoop(_p := {}) -> Art.Plaat:
	var v: Array = []
	var net: Color = Palet.MINT[4]
	Vorm.ell(v, 0, 0, 0, 7.0, 6.0, 8.0, net, {"e": 2.0, "ymin": 0})
	Vorm.ell(v, 3, 0, 6, 6.0, 3.0, 6.0, net, {"e": 2.0, "ymin": 0})
	for q in [[-1, 5, 5], [5, 3, 1], [4, 2, 10], [-4, 5, -2]]: Vorm.ell(v, q[0], q[1], q[2], 1.4, 1.4, 1.4, Palet.HERFST[2], {"e": 3.0, "ymin": 0})
	var pl := Art.bak(v)
	# de mazen zijn fijner dan een voxel: schuine draadjes in pixels
	for y in range(1, pl.img.get_height() - 1):
		for x in range(1, pl.img.get_width() - 1):
			var c := pl.img.get_pixel(x, y)
			if c.a < 0.5 or c.g < c.r or c.get_luminance() < 0.36: continue
			if posmod(x + y * 2, 8) < 2 or posmod(x - y * 2, 8) < 2: pl.img.set_pixel(x, y, Palet.MINT[1] if c.get_luminance() > 0.5 else Palet.MINT[2])
	return pl

## Meerpaal met een touw eromheen. hoog, touw (true).
static func meerpaal(p := {}) -> Array:
	var v: Array = []
	var hoog: int = p.get("hoog", 12)
	Vorm.cil(v, 0, 0, 0, 3.0, hoog, HOUT[3])
	Vorm.cil(v, 0, hoog, 0, 3.4, 1, HOUT[1])
	for q in v:
		if q["k"] == HOUT[3] and (int(q["x"]) - int(q["z"]) + 40) % 3 == 0: q["k"] = HOUT[4]
	if p.get("touw", true):
		for y in [4, 5, 7]: Vorm.cil(v, 0, y, 0, 3.7, 1, Palet.ZAND[1 if y != 5 else 3])
	return v

## Een doorhangend touw, dunner dan een voxel. van, naar: [px, py] vanaf het voetpunt; zak: zoveel pixels hangt het door.
static func tros(p := {}) -> Art.Plaat:
	var a := Vector2(p.van[0], p.van[1])
	var b := Vector2(p.naar[0], p.naar[1])
	var links := mini(p.van[0], p.naar[0])
	var boven := mini(p.van[1], p.naar[1])
	var zak: float = p.get("zak", 6.0)
	var img := Image.create_empty(absi(p.van[0] - p.naar[0]) + 3, absi(p.van[1] - p.naar[1]) + int(zak) + 4, false, Image.FORMAT_RGBA8)
	var n := ceili(a.distance_to(b)) * 2
	for i in n + 1:
		var t := float(i) / n
		var q := (a.lerp(b, t) + Vector2(0, sin(PI * t) * zak)).round() - Vector2(links, boven)
		img.set_pixel(int(q.x), int(q.y), Palet.ZAND[1 if i / 3 % 2 else 3])
		img.set_pixel(int(q.x), int(q.y) + 1, HOUT[4])
	return Art.Plaat.new(img, links, boven)

## Plank met latjes van de kade (x = 0) naar de boot (-x), loopt iets op.
static func loopplank(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 14)
	for x in lang:
		for z in 7: v.append({"x": -x, "y": roundi(x * float(p.get("op", 5)) / lang), "z": z, "k": HOUT[4] if x % 4 == 2 else HOUT[1 if z in [0, 6] else 2]})
	return v

## Lage krat met visjes.
static func viskrat(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -8, 0, -6, 17, 6, 13, HOUT[2])
	for q in v:
		var rand: bool = q["x"] in [-8, 8] or q["z"] in [-6, 6]
		if q["y"] == 3: q["k"] = HOUT[4]
		elif q["y"] == 5: q["k"] = HOUT[1] if rand else Palet.SNEEUW[1 if (int(q["x"]) + int(q["z"]) * 3) % 4 else 3]
	# drie visjes naast elkaar op het ijs, de koppen naar rechts
	for i in 3:
		var r: Array = [Palet.BLAUW, Palet.HERFST, Palet.BLAUW][i]
		var z := -4 + i * 4
		for q in [[-4, 1, 1], [-3, 3, 1], [-1, 6, 2], [5, 1, 1]]: Vorm.bx(v, q[0] + i % 2, 6, z + (0 if q[2] == 2 else 0), q[1], 1, q[2], r[2])
		Vorm.bx(v, -6 + i % 2, 6, z - 1, 2, 1, 3, r[3])
		Vorm.verf(v, 0 + i % 2, 3 + i % 2, 6, 6, z + 1, z + 1, r[0])
		Vorm.verf(v, 4 + i % 2, 4 + i % 2, 6, 6, z, z, OOG)
	return v

# ------------------------------------------------------------------ op het water

## Een eilandje. Of toch niet? 0 eiland, 1 spuit een beetje, 2 spuit hoog, 3 komt omhoog, 4 lacht en zwaait met zijn staart.
static func walvis(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0)) + 1
	var v: Array = []
	var hoog: int = [0, 0, 0, 1, 5, 7][k]
	var r: Array = Palet.BLAUW
	Vorm.ell(v, 0, hoog - 4.0, 0, 10.0 + hoog * 0.2, 7.4, 6.6 + hoog * 0.15, r[3], {"e": 2.4, "ymin": 0})
	for q in v:
		var schil: float = q["y"] - hoog
		if k < 4: q["k"] = Palet.ROTS[2 if (int(q["x"]) * 3 + int(q["z"]) * 5 + int(q["y"])) % 7 else 3]      # het lijkt op steen
		elif q["y"] < hoog - 3 and q["x"] > 2: q["k"] = Palet.WITHOUT[0] if posmod(int(q["z"]), 3) else r[0]
		if schil > 1.5: q["k"] = Palet.GRAS[2 if (int(q["x"]) + int(q["z"]) * 2) % 5 else 1]
		elif schil > 0.5 and k < 4: q["k"] = Palet.ZAND[2]
	# een boompje en wat bloemen boven op zijn rug
	Vorm.bx(v, 2, hoog + 2, -2, 1, 6, 1, HOUT[4])
	Vorm.loof(v, 2, hoog + 9, -2, 3.2, 3.0, 3.2, Palet.LOOF, {"zaad": 4, "ruw": 0.4})
	Vorm.bx(v, -4, hoog + 3, 1, 1, 1, 1, Palet.ROZE[1])
	Vorm.bx(v, -2, hoog + 3, 3, 1, 1, 1, Palet.GEEL[1])
	if k >= 4:
		for z in [-5, 3]:
			for y in ([hoog - 3, hoog - 2, hoog - 1] if k == 4 else [hoog - 2, hoog - 1]):
				_erop(v, y, z, OOG)
				_erop(v, y, z + 1, OOG if y != hoog - 1 else Palet.WITHOUT[0])
		for z in range(-3, 4): _erop(v, hoog - 5 + (1 if absi(z) == 3 else 0), z, Palet.BLAUW[5] if k == 4 else Palet.ROZE[3])
	if k == 5:
		# de staart
		Vorm.tak(v, Vector3(-11, 0, 1), Vector3(-14, 7, 1), 1.4, r[3])
		for z in range(-5, 6): Vorm.bx(v, -15 + absi(z) / 3, 8 + absi(z) / 2, z + 1, 2, 2, 1, r[3 if absi(z) < 4 else 4])
	var pl := Art.bak(Vorm.draai(v))                                      # met zijn kop naar ons toe
	if not k in [2, 3, 5]: return pl
	var bij := 10 if k == 2 else 26
	var img := Image.create_empty(pl.img.get_width(), pl.img.get_height() + bij, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(0, bij))
	var mx := 7 - pl.dx                                                    # het spuitgat, rechts van het boompje
	var my := img.get_height() - (pl.img.get_height() + pl.dy) - hoog * 2 - 8
	var straal := 12 if k == 2 else 34
	for y in straal:
		var t := float(y) / straal
		var half := 1 if t < 0.55 else 1 + int((t - 0.55) * 9.0)
		for x in range(-half, half + 1):
			if t > 0.55 and absi(x) < half - 1 and (x + y) % 2: continue
			if my - y >= 0 and mx + x >= 0 and mx + x < img.get_width(): img.set_pixel(mx + x, my - y, Palet.WITHOUT[0] if (x + y) % 3 else Palet.ZEE[1])
	for s: int in ([] if k == 2 else [-1, 1]):
		for i in 9:
			var x := mx + s * (4 + i)
			var y := my - straal + 2 + i * i / 5
			if x >= 0 and x < img.get_width() and y >= 0: img.set_pixel(x, y, Palet.ZEE[0] if i % 2 else Palet.WITHOUT[0])
	return Art.Plaat.new(img, pl.dx, pl.dy - bij)

## Boei die op en neer dobbert.
static func boei(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 5.4, 4, Palet.ROOD[2])
	Vorm.cil(v, 0, 4, 0, 5.0, 1, Palet.WITHOUT[0])
	Vorm.cil(v, 0, 5, 0, 3.6, 10, Palet.ROOD[2], 1.6)
	Vorm.verf(v, -4, 4, 8, 10, -4, 4, Palet.WITHOUT[0])
	Vorm.ell(v, 0, 17, 0, 2.2, 2.2, 2.2, Palet.GEEL[2], {"e": 2.4})
	return v

## Het licht van de vuurtoren: 0 een glimpje, 1 naar links, 2 rondom, 3 naar rechts. In 2 en 3 staat er iemand op het balkon te zwaaien.
## Voetpunt: het midden van de lamp.
static func vuurlicht(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(121, 45, false, Image.FORMAT_RGBA8)
	for kant in [-1, 1]:
		if k == 0 or (k == 1 and kant == 1) or (k == 3 and kant == -1): continue
		for i in range(4, 60):
			var half := 1.5 + i * 0.22
			for y in range(-22, 23):
				if absf(y) > half: continue
				var a := (0.98 if absf(y) < half * 0.5 else 0.7) * (1.0 - i / 72.0)
				img.set_pixel(60 + kant * i, 22 + y, Color(Palet.GEEL[1], snappedf(a, 0.14)))
	if k > 0:
		for y in range(-3, 4):
			for x in range(-5, 6):
				if Vector2(x, y * 1.4).length() < 5.0: img.set_pixel(60 + x, 22 + y, Color("#FFFBE8"))
	else: img.set_pixel(61, 21, Color("#FFFBE8"))
	if k >= 2:
		var poes := Teken.vel(["q.q...", "qqq..q" if k == 2 else "qqq...", "eqe.q." if k == 2 else "eqe.qq", "qqqq..", "qqq...", "qqq..."], {"q": Palet.STEEN[4], "e": Palet.GEEL[1]})
		img.blit_rect(poes.img, Rect2i(0, 0, 6, 6), Vector2i(66, 22))
	return Art.Plaat.new(img, -60, -22)

## Een meeuw die ver weg rondjes zweeft; `t` 0..1 is waar hij in het rondje is.
static func vogel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var a := k * TAU / 12.0
	var pl: Art.Plaat
	match k % 4:
		0: pl = Teken.vel(["ww.....ww", "..ww.ww..", "....s...."])
		1: pl = Teken.vel([".........", "wwwwswwww", "....w...."])
		2: pl = Teken.vel(["....w....", "..wwsww..", "ww.....ww"])
		_: pl = Teken.vel([".........", "wwwwswwww", "....w...."])
	return Art.Plaat.new(pl.img, pl.dx + roundi(cos(a) * 17.0), pl.dy + roundi(sin(a) * 6.0))

