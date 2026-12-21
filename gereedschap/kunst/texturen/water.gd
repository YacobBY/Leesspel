# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "grond"
const WAT := "stil water met glans (gebruik water(), niet vlak()); zee = golfjes, moeras = groen, grot = donker, beek = stroomt, kroos = sloot met eendenkroos, ijs. Laat het bewegen met Water.beweeg(self): glinstering, golfjes en schuim langs de rand in 4 beeldjes, zie boven die functie"
const SOORTEN := ["", "zee", "moeras", "grot", "beek", "ijs", "kroos"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var rij: Array = {"": Palet.WATER, "zee": Palet.ZEE, "moeras": Palet.MOERAS, "grot": Palet.BLAUW, "beek": Palet.WATER, "ijs": Palet.SNEEUW, "kroos": Palet.MOERAS}[soort]
	if soort == "kroos":
		var c := _kroos(px, zaad)
		if c.a > 0.0: return c
	# brede, platte vlekken: water spiegelt langs het scherm, niet langs het rooster
	var sx := px.x + Ruis.vlek(px.x, px.y * 3.0, 21.0, zaad + 6) * 26.0 + px.y * 0.6
	var v := Ruis.vlek(sx, px.y * 3.2, 46.0, zaad) * 0.65 + Ruis.vlek(sx, px.y * 4.0, 19.0, zaad + 5) * 0.35
	var i := 2 + (0 if v > 0.62 else (1 if v > 0.36 else 2))
	if soort == "grot": i += 1
	if soort == "ijs":
		if Ruis.heel(px.x >> 1, px.y + (px.x >> 1), 3) % 90 == 0: return rij[4]
		return rij[1 if v > 0.55 else (2 if v > 0.35 else 3)]
	if soort == "zee":
		var g := _golfje(px, zaad, 1, 4)
		if g == 1: return rij[0]
		if g == 2: return rij[clampi(i + 1, 0, 5)]
	# glansstreepjes van een paar pixels breed
	var lang := 7 if soort != "zee" else 11
	var stap := Ruis.heel(floori((px.x + Ruis.heel(0, px.y, zaad) % 40) / float(lang)), px.y, zaad + 8) % 100
	var in_streep := posmod(px.x + Ruis.heel(0, px.y, zaad) % 40, lang)
	if stap < (9 if soort != "zee" else 15) and px.y % 3 == 0 and in_streep < 2 + stap % 5: i -= 1 if stap % 3 else 2
	elif stap > 93 and px.y % 2 == 0 and in_streep < 4: i += 1
	return rij[clampi(i, 0, rij.size() - 1)]

## Eendenkroos: dichte velden met een rafelrand en losse blaadjes eromheen.
static func _kroos(px: Vector2i, zaad: int) -> Color:
	var v := Ruis.wolk(px.x, px.y * 2.1, 40.0, zaad + 60)
	var los := Ruis.heel(px.x >> 1, px.y, zaad + 61) % 100
	if v > 0.56 or (v > 0.50 and los < 38) or (v > 0.40 and los < 5):
		return Palet.GRAS[1 if los % 7 == 0 else (2 if Ruis.vlek(px.x, px.y * 2.0, 7.0, zaad) > 0.42 else 3)].lerp(Palet.MOS[2], 0.4)
	return Color(0, 0, 0, 0)

## Een golfje als een boogje: 1 = kam, 2 = schaduw eronder. Het groeit, zakt een pixel en verdwijnt.
static func _golfje(px: Vector2i, zaad: int, beeld: int, beelden: int) -> int:
	var r := floori(px.y / 11.0)
	var x := px.x + Ruis.heel(r, 4, zaad + 70) % 34
	var k := floori(x / 34.0)
	var h := Ruis.heel(k, r, zaad + 71)
	if h % 100 > 62: return 0
	var fase := posmod(beeld + (h >> 7), beelden) * 4 / beelden
	var half: int = [3, 6, 7, 4][fase] + (h >> 11) % 3
	var u := x - k * 34 - 10 - (h >> 13) % 14
	if absi(u) > half: return 0
	var y: int = px.y - r * 11 - 3 - (h >> 17) % 4 - [0, 0, 1, 2][fase] - u * u * 3 / (half * half + 1)
	if fase == 3 and (u & 3) == 1: return 0
	return 1 if y == 0 else (2 if y == 1 and absi(u) < half - 1 else 0)

## Een glinstering: een streepje dat groeit, schuift en weer krimpt. `stroom` = pixels opzij per rondje (beek).
static func _glans(px: Vector2i, zaad: int, beeld: int, beelden: int, dicht: int, stroom: int) -> bool:
	var r := floori(px.y / 5.0)
	if posmod(px.y, 5) != Ruis.heel(r, 8, zaad) % 5: return false
	var x := px.x + Ruis.heel(r, 9, zaad) % 26 - stroom * beeld * 26 / beelden
	var k := floori(x / 26.0)
	# stroomt het water, dan moet na een rondje alles een vak verder precies op zijn plaats liggen: elk vak gelijk
	var h := Ruis.heel(k if stroom == 0 else 0, r, zaad + 81)
	if h % 100 >= dicht: return false
	var fase := posmod(beeld + (h >> 7), beelden) * 4 / beelden
	var u: int = x - k * 26 - (h >> 10) % 16 - fase
	return u >= 0 and u < (6 + h % 4 if stroom != 0 else [2, 6, 8, 3][fase])

## Laat al het water op de plek bewegen. Aanroepen in bouw(), na water():
##   const Water := preload("res://texturen/water.gd")
##   Water.beweeg(self, {"soort": "zee"})
## Maakt een los ding (achter alles, over de achtergrond) van `beelden` plaatjes met alleen de bewegende pixels: klein.
## `opties`: soort (zoals bij water(): "", zee, moeras, grot, beek, kroos), beelden (4; 3 mag ook), ms (380), dicht (0..100,
## hoeveel glinstering), schuim (true = golfjes die tegen de oever lopen; vanzelf bij zee), stroom (-1 of 1: welke kant een
## beek op loopt), vak (Rect2i in pixels: alleen daar), zaad, id (bij meer dan een keer).
static func beweeg(plek, opties := {}) -> void:
	if plek.avond: return                          # het spel kleurt losse dingen 's avonds zelf
	var zwak: WeakRef = weakref(plek)                     # niet vasthouden: anders ruimt Godot de plek nooit op
	plek.na_grond(func() -> void: _maak_beweging(zwak.get_ref(), opties))

static func _maak_beweging(plek, op: Dictionary) -> void:
	var soort: String = op.get("soort", "")
	var n: int = op.get("beelden", 4)
	var zaad: int = op.get("zaad", plek.zaad)
	var schuim: bool = op.get("schuim", soort == "zee")
	var stroom: int = op.get("stroom", 1) if soort == "beek" else 0
	var dicht: int = op.get("dicht", {"": 34, "zee": 22, "moeras": 16, "grot": 20, "beek": 46, "kroos": 14}.get(soort, 30))
	var vak: Rect2i = op.get("vak", Rect2i(0, 0, plek.b, plek.h))
	var rij: Array = {"zee": Palet.ZEE, "moeras": Palet.MOERAS, "kroos": Palet.MOERAS, "grot": Palet.BLAUW}.get(soort, Palet.WATER)
	var bezet := _bezet(plek)
	var bij: Array = []
	for k in n: bij.append({})
	for y in range(maxi(0, vak.position.y), mini(plek.h, vak.end.y)):
		for x in range(maxi(0, vak.position.x), mini(plek.b, vak.end.x)):
			var q: int = y * plek.b + x
			if plek._laag[q] != plek.WATER or bezet[q]: continue
			var px := Vector2i(x - plek.o.x, y - plek.o.y)
			if soort == "kroos" and _kroos(px, zaad).a > 0.0: continue
			var d: int = plek._oev[plek._cel[q]]
			for k in n:
				if schuim and d < 34:
					# de schuimrand loopt op en trekt terug; langs de oever niet overal even ver
					var rand: float = [4.0, 11.0, 19.0, 13.0][k * 4 / n] + (Ruis.vlek(px.x, px.y * 2.0, 17.0, zaad + 90) - 0.5) * 9.0
					if d < rand and d > rand - 6.0:
						bij[k][Vector2i(x, y)] = Color("#F8FFFC")
						continue
					if k * 4 / n == 3 and d < rand + 5.0 and d >= rand and (x + y * 2) % 5 < 2:
						bij[k][Vector2i(x, y)] = rij[0]
						continue
				if soort == "zee" and d > 16 and _golfje(px + Vector2i(17, 5), zaad + 3, k, n) == 1: bij[k][Vector2i(x, y)] = rij[0]
				elif d > 7 and _glans(px, zaad, k, n, dicht, stroom): bij[k][Vector2i(x, y)] = rij[0 if d % 3 else 1]
	los_ding(plek, op.get("id", "water_beweegt"), bij, op.get("ms", 380))

## Pixels waar straks iets vasts overheen staat (waterlelies, stenen, een brug): daar geen glans overheen.
static func _bezet(plek) -> PackedByteArray:
	var uit := PackedByteArray()
	uit.resize(plek.b * plek.h)
	for s in plek._spullen:
		var pl = plek._plaat(s[0], s[3].get("p", {}))
		var p: Vector2i = plek.pixel(s[1], s[2], s[3].get("y", 0.0)) + Vector2i(pl.dx, pl.dy)
		var img: Image = pl.img
		for y in range(maxi(0, -p.y), mini(img.get_height(), plek.h - p.y)):
			for x in range(maxi(0, -p.x), mini(img.get_width(), plek.b - p.x)):
				if img.get_pixel(x, y).a > 0.5: uit[(p.y + y) * plek.b + p.x + x] = 1
	return uit

## Maakt van `bij` (per beeldje een Dictionary pixel -> kleur) een los ding dat vlak op de achtergrond ligt.
static func los_ding(plek, id: String, bij: Array, ms: int) -> void:
	var kader := Rect2i()
	var leeg := true
	for d: Dictionary in bij:
		for q: Vector2i in d:
			kader = Rect2i(q, Vector2i.ONE) if leeg else kader.merge(Rect2i(q, Vector2i.ONE))
			leeg = false
	if leeg: return
	var namen: Array = []
	for k in bij.size():
		var img := Image.create_empty(kader.size.x, kader.size.y, false, Image.FORMAT_RGBA8)
		for q: Vector2i in bij[k]: img.set_pixelv(q - kader.position, bij[k][q])
		var naam := "%s#%d" % [id, k]
		plek.platen[naam] = plek.Art.Plaat.new(img, kader.position.x - plek.o.x, kader.position.y - plek.o.y)
		namen.append(naam)
	plek.dingen.append({"id": id, "plaat": namen[0], "x": 0, "z": 0, "y": 0, "d": 0, "ver": true, "beeld": namen, "ms": ms, "lus": true})
