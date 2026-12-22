# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De rommelzolder boven het postkantoor. Links loopt het dak schuin omhoog tot buiten beeld, rechts staat de topgevel met het
## grote ronde raam. Het licht dat daar door valt is de blikvanger: een bundel met stofjes en een ronde plas op de planken.
## Verhaal (tmp/plan/PLAN.md): uitstapje zonder bewoner, uitgang naar post, het ding "zolderbrief" is een briefje om voor te lezen.
## Een grapje met "derde" doet bij elke derde tik die stappen in plaats van "doet" (en zegt dan "derde_zin").
const HK := 12.0                 ## zo hoog is het lage muurtje links (voxels)
const T := 1.75                  ## het dak stijgt zoveel voxels per voxel naar rechts
const SPAR := 5.0                ## dikte van de daksparren ...
const SPAR_OM := 30.0            ## ... en om de zoveel voxels een
const RAAM := Vector2(54, 47)    ## midden van het ronde raam op de gevel: x en hoogte
const R := 19.0
const LICHT_X := 0.08            ## waar het licht heen valt, per voxel naar voren: opzij ...
const LICHT_Y := 0.96            ## ... en omlaag

func gegevens() -> Dictionary:
	return {
		"naam": "De rommelzolder", "gebied": "dorp", "binnen": true, "geluid": "binnen", "avond": true,
		"vloer": [[50, 40], [64, 30], [82, 28], [100, 34], [124, 56], [84, 106], [66, 92], [66, 71], [43, 71], [43, 60]],
		"staan": {"speler": [80, 79, 1], "maatje": [105, 68, 3], "gast": [87, 41, 3], "gast2": [60, 58, 0]},
		"uitgangen": [{"id": "trap", "naar": "post", "vlak": [0, 268, 72, 70], "loop": [52, 69], "richting": "links"}],
		"grapjes": [
			{"id": "kist", "ding": "kist", "geluid": "klop",
				"doet": [{"schud": 2}, {"beeld": "kist#1", "ms": 700}, {"beeld": "kist#2", "ms": 160}, {"beeld": "kist#1", "ms": 500}, {"geluid": "bonk"}, {"beeld": "kist#0", "ms": 100}, {"deeltjes": "stof"}],
				"derde_zin": "Boe! Ik ben maar een sok.",
				"derde": [{"schud": 3}, {"geluid": "boing"}, {"beeld": "kist#3", "ms": 260}, {"deeltjes": "ster"}, {"beeld": "kist#4", "ms": 200}, {"beeld": "kist#5", "ms": 200}, {"beeld": "kist#4", "ms": 180}, {"beeld": "kist#5", "ms": 180}, {"beeld": "kist#3", "ms": 1200}, {"beeld": "kist#6", "ms": 200}, {"geluid": "bonk"}, {"beeld": "kist#0", "ms": 100}]},
			{"id": "spiegel", "ding": "spiegel", "vlak": [100, 130, 52, 80], "geluid": "zucht",
				"doet": [{"beeld": "spiegel#1", "ms": 350}, {"beeld": "spiegel#2", "ms": 450}, {"beeld": "spiegel#3", "ms": 700}, {"geluid": "giechel"}, {"beeld": "spiegel#4", "ms": 800}, {"beeld": "spiegel#3", "ms": 300}, {"geluid": "veeg"}, {"beeld": "spiegel#5", "ms": 260}, {"beeld": "spiegel#0", "ms": 100}]},
			{"id": "paspop", "ding": "paspop", "geluid": "zwiep",
				"doet": [{"beeld": "paspop#1", "ms": 130}, {"beeld": "paspop#2", "ms": 130}, {"beeld": "paspop#3", "ms": 130}, {"beeld": "paspop#0", "ms": 130}, {"beeld": "paspop#1", "ms": 130}, {"beeld": "paspop#2", "ms": 130}, {"beeld": "paspop#3", "ms": 130}, {"beeld": "paspop#0", "ms": 250}, {"beeld": "paspop#4", "ms": 700}, {"deeltjes": "noot"}, {"beeld": "paspop#0", "ms": 100}],
				"derde_zin": "Piep! Doe die hoed weer dicht!",
				"derde": [{"geluid": "tjilp"}, {"schud": 1}, {"beeld": "paspop#5", "ms": 600}, {"geluid": "tjilp"}, {"beeld": "paspop#6", "ms": 260}, {"beeld": "paspop#7", "ms": 200}, {"beeld": "paspop#6", "ms": 260}, {"beeld": "paspop#7", "ms": 200}, {"beeld": "paspop#6", "ms": 500}, {"beeld": "paspop#5", "ms": 300}, {"geluid": "plop"}, {"beeld": "paspop#0", "ms": 100}]},
			{"id": "paard", "ding": "paard", "geluid": "hoeven",
				"doet": [{"beeld": "paard#1", "ms": 170}, {"beeld": "paard#0", "ms": 110}, {"beeld": "paard#2", "ms": 170}, {"beeld": "paard#0", "ms": 110}, {"beeld": "paard#4", "ms": 190}, {"beeld": "paard#0", "ms": 110}, {"geluid": "hee"}, {"beeld": "paard#3", "ms": 900}, {"beeld": "paard#0", "ms": 110}, {"beeld": "paard#1", "ms": 170}, {"beeld": "paard#0", "ms": 100}]},
			{"id": "spin", "ding": "spin", "vlak": [64, 98, 42, 38], "geluid": "touw", "zin": "Dag! Ik brei acht sokken.",
				"doet": [{"beeld": "spin#4", "ms": 300}, {"beeld": "spin#5", "ms": 160}, {"beeld": "spin#6", "ms": 380}, {"beeld": "spin#7", "ms": 380}, {"beeld": "spin#6", "ms": 380}, {"beeld": "spin#7", "ms": 500}, {"beeld": "spin#5", "ms": 180}, {"beeld": "spin#4", "ms": 160}, {"beeld": "spin#0", "ms": 100}]},
			{"id": "muizen", "ding": "muizen", "geluid": "klop", "zin": "Sst! Mijn kind slaapt net.",
				"doet": [{"wacht": 200}, {"beeld": "muizen#1", "ms": 350}, {"beeld": "muizen#2", "ms": 600}, {"beeld": "muizen#3", "ms": 1300}, {"beeld": "muizen#2", "ms": 250}, {"beeld": "muizen#1", "ms": 160}, {"geluid": "deur_dicht"}, {"beeld": "muizen#0", "ms": 100}]},
			{"id": "vlieger", "ding": "vlieger", "geluid": "vlieger",
				"doet": [{"beeld": "dakvlieger#1", "ms": 260}, {"beeld": "dakvlieger#2", "ms": 260}, {"geluid": "giechel"}, {"beeld": "dakvlieger#3", "ms": 800}, {"beeld": "dakvlieger#4", "ms": 350}, {"beeld": "dakvlieger#3", "ms": 600}, {"deeltjes": "stof"}, {"beeld": "dakvlieger#1", "ms": 260}, {"beeld": "dakvlieger#0", "ms": 100}]},
			{"id": "raam", "ding": "duif", "vlak": [162, 92, 84, 92], "geluid": "vleugels",
				"doet": [{"beeld": "duif#1", "ms": 150}, {"beeld": "duif#2", "ms": 150}, {"beeld": "duif#3", "ms": 800}, {"geluid": "bonk"}, {"beeld": "duif#4", "ms": 900}, {"geluid": "schuiffluit_neer"}, {"beeld": "duif#5", "ms": 500}, {"beeld": "duif#6", "ms": 1100}, {"beeld": "duif#0", "ms": 100}]}],
		"verstop": [
			{"id": "onder_paard", "x": 44, "z": 50, "y": 0, "achter": ""},
			{"id": "bij_spiegel", "x": 41, "z": 29, "y": 0, "achter": ""},
			{"id": "voor_kist", "x": 62, "z": 28, "y": 0, "achter": ""},
			{"id": "in_licht", "x": 58, "z": 48, "y": 0, "achter": ""},
			{"id": "bij_paspop", "x": 96, "z": 30, "y": 0, "achter": ""},
			{"id": "bij_tapijt", "x": 111, "z": 50, "y": 0, "achter": ""}]}

func bouw() -> void:
	maat(270, 360, Vector2i(96, 172))
	# --- wat je door het raam ziet
	lucht("dag", 190, {"maan": Vector2i(214, 118)} if avond else {})
	if not avond: wolk(192, 122, 26, 4)
	verte("huizen/daken", 190, 52, {"zaad": 3})
	# --- het huis
	kamer("eigen/gevel", "eigen/vloer", {"lambri": "eigen/muurtje", "lambrihoog": 0, "zij": "eigen/kant"})
	gat("z", RAAM.x - R, RAAM.y - R, R * 2, R * 2, {"vorm": "rond", "lijst": Palet.WITHOUT[1], "ruit": [2, 2], "dik": 3.0})
	for i in 4: verhoog(vak(42.5, 74.5 + i * 5, 62.5, 79.5 + i * 5), -8 - i * 9, 0.0, {"zij": "eigen/kant"})
	na_grond(_dak)
	na_grond(_raamlijst)
	na_grond(_lichtplas)
	na_grond(_trapgat)
	na_grond(_spinrag)
	zet("balk", 24, 0, {"y": 43, "d": -500, "p": {"as": "z", "lang": 120, "zaad": 2}, "schaduw": false, "blok": false, "los": false})
	zet("balk", 41, 1, {"y": 82, "d": -400, "p": {"as": "x", "lang": 60, "zaad": 3, "donker": 0.12}, "schaduw": false, "blok": false, "los": false})
	zet("balk", 24, 62, {"p": {"as": "y", "lang": 43, "zaad": 5}})
	for q in [[57, 4.0, 7, Palet.ROZE], [68, 3.2, 5, Palet.MINT]]: zet("hoedendoos", q[0], 4, {"y": 87, "d": -390, "p": {"r": q[1], "hoog": q[2], "rij": q[3]}, "schaduw": false, "blok": false, "los": false})
	zet("luikrand", 43, 75, {"p": {"b": 20, "d": 20}, "schaduw": false, "blok": false, "los": false})
	zet("trapleuning", 40, 77, {"p": {"lang": 26}, "schaduw": false})
	# --- links: de muizen, het paard, de paal met het briefje
	ding("muizen", "muizendeur", 0, 7, 4, {"als": "muizen", "lus": false, "schaduw": false})
	ding("sokjes", "sokkenlijn", 0, 17, 4, {"ms": 420, "schaduw": false})
	ding("paard", "hobbelpaard", 31, 42, 5, {"als": "paard", "lus": false})
	ding("zolderbrief", "zolderbrief", 29, 60, 1, {"y": 22, "schaduw": false, "blok": false, "d": 6})
	# --- tegen de gevel
	ding("spiegel", "passpiegel", 23, 9, 6, {"als": "spiegel", "lus": false})
	ding("kist", "reiskist", 55, 12, 7, {"als": "kist", "lus": false})
	ding("paspop", "paspop", 85, 13, 8, {"als": "paspop", "lus": false})
	ding("duif", "duif", RAAM.x, 0, 7, {"y": RAAM.y, "ver": true, "lus": false, "p": {"straal": R}})
	# --- wat hangt en zweeft
	ding("vlieger", "dakvlieger", 60, 90, 5, {"als": "dakvlieger", "y": 142, "ver": true, "lus": false, "blok": false})
	ding("spin", "spin", 56, 62, 4, {"y": 147, "ms": 300, "p": {"draad": 108}, "schaduw": false, "blok": false})
	for i in range(4, 8): beeldje("spin#%d" % i, "spin", {"draad": 108, "beeld": i})
	for i in 4: ding("stof%d" % i, "stof", [52, 56, 50, 58][i], [18, 36, 50, 26][i], 8, {"y": [30, 14, 8, 8][i], "d": 905, "p": {"zaad": i + 1}, "als": "stof%d" % (i + 1), "ms": [260, 310, 290, 340][i], "schaduw": false, "blok": false})
	_bundel()
	# --- helemaal vooraan
	vooraan("tapijtrol", 261, 384, {"hoog": 34})
	lichtje(52, 84, -4, 74)
	lichtje(2, 7, 7, 30)
	_gloeit("muizen")

## 's Avonds blijven de raampjes van dit ding branden: geef er een plaat bij die al avondkleurig is.
func _gloeit(wat: String) -> void:
	for d in dingen:
		if d.id == wat:
			platen[wat + "@avond"] = uitsnede(platen[d.plaat], pixel(d.x, d.z, d.y))
			d["avond"] = wat + "@avond"

# ------------------------------------------------------------------ het dak

func _dak() -> void:
	for py in h:
		for px in b:
			var i := py * b + px
			if _laag[i] == GROND: continue
			var u := (px - o.x) / 2.0
			var uv := (u + py - o.y) / 2.0
			var xo := -(HK + uv) / (T - 1.0)            # waar de kijklijn de dakplanken raakt ...
			var xi := -(HK - SPAR + uv) / (T - 1.0)     # ... en waar hij het vlak van de sparren raakt
			var zo := xo - u
			var zi := xi - u
			var c := Color(0, 0, 0, 0)
			var x := xi
			var z := zi
			var nr := floori(zi / SPAR_OM)
			var in_spar := zi - nr * SPAR_OM
			if xi > 0.0 and zi >= 0.0 and in_spar < 5.0 and xi - uv > HK - 1.0:
				c = Palet.HOUT[3].lerp(Palet.HOUT[4], 0.35 + 0.4 * Ruis.punt(nr, int(xi) >> 4, 4))
				if in_spar < 0.8: c = c.lerp(Palet.HOUT[1], 0.35)
				elif Ruis.punt(int(xi) >> 2, int(zi), 5) < 0.08: c = c.lerp(Palet.HOUT[5], 0.35)
			else:
				var ze := nr * SPAR_OM + 5.0
				var xe := ze + u
				if ze >= maxf(0.0, zo) and ze <= zi and xe > 0.0 and xe - uv > HK - 1.0:
					c = Palet.HOUT[5].lerp(Palet.GROT[4], 0.2)
					x = xe
					z = ze
				elif xo >= 0.0 and zo >= 0.0:
					x = xo
					z = zo
					var s := x * sqrt(1.0 + T * T)
					var pl := floori(s / 13.0)
					c = Palet.HOUT[4].lerp(Palet.HOUT[5], 0.10 + 0.40 * Ruis.punt(pl, floori((z + pl * 17) / 40.0), 3)).lerp(Palet.GROT[2], 0.20)
					var rest := s - pl * 13.0
					if rest < 1.6: c = c.lerp(Palet.GROT[4], 0.40)
					elif Ruis.punt(int(rest) + pl * 9, int(z) >> 3, 8) < 0.05: c = c.lerp(Palet.HOUT[3], 0.3)
			if c.a > 0.0:
				_laag[i] = MUUR
				_kl[i] = Art.rgb(c)
			else:
				x = maxf(0.0, u)
				z = maxf(0.0, -u)
			if _laag[i] != MUUR: continue
			# hoe hoger hoe donkerder, in trapjes
			var y := x - uv
			var d := (y - 70.0) / 20.0 + (0.5 if (px + py) % 2 else 0.0)
			if d > 0.0: _kl[i] = Art._donker(_kl[i], Vector3(0.92, 0.90, 0.95).lerp(Vector3(0.70, 0.66, 0.80), clampf(floorf(d) / 4.0, 0.0, 1.0)))

## Een stevige witte ring om het raam, in stukken, met een lichte bovenkant.
func _raamlijst() -> void:
	for px in range(o.x, b):
		for py in h:
			var i := py * b + px
			if _laag[i] != MUUR and _laag[i] != VERTE and _laag[i] != LUCHT: continue
			var a := (px - o.x) / 2.0
			var q := Vector2(a, (a - (py - o.y)) / 2.0) - RAAM
			var d := q.length()
			if d < R or d > R + 5.6: continue
			var hoek := fposmod(q.angle() + 0.2, TAU / 10.0) * d
			var c: Color = Palet.WITHOUT[1]
			if d > R + 4.8: c = Palet.HOUT[5]
			elif hoek < 0.9: c = Palet.WITHOUT[4]
			elif d > R + 3.8: c = Palet.WITHOUT[0] if q.y > 0.0 else Palet.WITHOUT[3]
			elif d < R + 1.0: c = Palet.WITHOUT[3]
			elif q.y < -6.0: c = Palet.WITHOUT[2]
			_kl[i] = Art.rgb(c)
			_laag[i] = MUUR

## Een groot web in de hoek linksboven, waar de draad van de spin vandaan komt; en hier en daar een kiertje licht tussen de dakpannen.
func _spinrag() -> void:
	var hoek := Vector2(-6, -8)
	var k: Color = Palet.LILA[0]
	for i in 6:
		var a := hoek + Vector2.from_angle(0.12 + i * 0.27) * 62.0
		for j in 62: punt(roundi(lerpf(hoek.x, a.x, j / 62.0)), roundi(lerpf(hoek.y, a.y, j / 62.0)), k, 0.42)
	for r: float in [20.0, 31.0, 43.0, 56.0]:
		for i in 5:
			var a := hoek + Vector2.from_angle(0.12 + i * 0.27) * r
			var c := hoek + Vector2.from_angle(0.12 + (i + 1) * 0.27) * r
			for j in 20:
				var p: Vector2 = a.lerp(c, j / 20.0)
				p = p.lerp(hoek, 0.10 * sin(PI * j / 20.0))
				punt(roundi(p.x), roundi(p.y), k, 0.30)
	for q: Vector2i in [Vector2i(108, 22), Vector2i(146, 40), Vector2i(64, 106), Vector2i(118, 78), Vector2i(12, 118), Vector2i(150, 8), Vector2i(76, 40)]:
		punt(q.x, q.y, Palet.GEEL[0])
		punt(q.x + 1, q.y, Palet.GEEL[0])
		for d: Vector2i in [Vector2i(-1, 0), Vector2i(2, 0), Vector2i(0, -1), Vector2i(1, -1), Vector2i(0, 1), Vector2i(1, 1)]: punt(q.x + d.x, q.y + d.y, Palet.GEEL[1], 0.40)

## De trap naar het postkantoor, met dezelfde rode loper als beneden. Eerst wordt het donkerder, dan warm: beneden brandt licht.
func _trapgat() -> void:
	for py in range(o.y, h):
		for px in range(0, 90):
			var i := py * b + px
			if _cel[i] < 0: continue
			var x := _cel[i] / _nz + _x0
			var z := _cel[i] % _nz + _z0
			if x < 42 or z < 74 or x > 62 or z > 94: continue
			var g := _hg[_cel[i]]
			var r := py - (o.y + x + z - g)              # rij onder de bovenkant van dit stukje
			if g == 0 and r < 2: continue
			var diep := r - g
			var k := _kl[i]
			if g < 0:
				var a := x - 43
				var c: Color = Palet.HOUT[1]
				if a >= 4 and a <= 15: c = Palet.GEEL[2] if a in [4, 15] else Palet.ROOD[1]
				k = Art.rgb(c)
				if r >= 2: k = Art._donker(k, Vector3(0.70, 0.60, 0.70))
				elif (z - 75) % 5 == 3 or r < 0: k = Art._licht(k, 0.15)
			var t := clampf(diep / 44.0, 0.0, 1.0)
			k = Art._donker(k, Vector3.ONE.lerp(Vector3(0.66, 0.56, 0.62), t))
			if diep + (px + py) % 2 * 3 > 34: k = _meng(k, Art.rgb(Palet.GEEL[2]), 0.35)
			_kl[i] = k

# ------------------------------------------------------------------ het licht

## Waar het licht door dit punt vandaan komt, op het vlak van het raam; ten opzichte van het midden.
func _terug(x: float, y: float, z: float) -> Vector2:
	return Vector2(x - LICHT_X * z, y + LICHT_Y * z) - RAAM

func _lichtplas() -> void:
	for py in range(o.y, h):
		for px in b:
			var i := py * b + px
			if _laag[i] != GROND: continue
			var v := voxel(px, py)
			var q := _terug(v.x, 0.0, v.y)
			var d := q.length()
			var ruit := absf(q.x) < 1.0 or absf(q.y) < 1.0
			if d < R - 0.6 and not ruit: punt(px, py, Palet.GEEL[0], 0.62)
			elif d < R + 1.6 and (px + py) % 2 == 0: punt(px, py, Palet.GEEL[0], 0.40)
			elif d < R + 9.0: punt(px, py, Palet.GEEL[1], 0.16 if d < R + 5.0 or (px + py) % 2 == 0 else 0.0)

## De bundel zelf: een los, half doorzichtig ding dat over alles heen ligt. Hoe dikker de laag licht waar je doorheen kijkt, hoe feller.
## 's Avonds maakt het spel er vanzelf maanlicht van.
func _bundel() -> void:
	if avond: return
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var a := Vector2(1.0 - LICHT_X, 1.0 + LICHT_Y)
	for py in h:
		for px in b:
			var u := (px - o.x) / 2.0
			var y0 := -(u + py - o.y) / 2.0
			var k0 := maxf(-minf(0.0, y0), maxf(0.0, u))     # het punt op de kijklijn: x = k, y = k + y0, z = k - u
			var q := _terug(k0, k0 + y0, k0 - u)
			var bb := q.dot(a)
			var cc := q.length_squared() - R * R
			var aa := a.length_squared()
			var disc := bb * bb - aa * cc
			if disc <= 0.0: continue
			var k2 := (-bb + sqrt(disc)) / aa
			var k1 := maxf(0.0, (-bb - sqrt(disc)) / aa)
			if k2 <= k1: continue
			var ver := (k0 + (k1 + k2) / 2.0) - u
			var t := (k2 - k1) / (2.0 * R / sqrt(aa)) * clampf(1.2 - ver / 62.0, 0.42, 1.0)
			var trap := ceilf(t * 4.0 + (0.5 if (px + py) % 2 else 0.0) - 0.4) / 4.0
			if trap > 0.0: img.set_pixel(px, py, Color(Palet.GEEL[0], 0.38 * clampf(trap, 0.0, 1.0)))
	var r := img.get_used_rect()
	platen["bundel"] = Art.Plaat.new(img.get_region(r), r.position.x - o.x, r.position.y - o.y)
	dingen.append({"id": "bundel", "plaat": "bundel", "x": 0, "z": 0, "y": 0, "d": 900, "ver": false, "beeld": ["bundel"], "ms": 0, "lus": false})
