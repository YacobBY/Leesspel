# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het perron in aflevering 3: in de wachtkamer sneeuwt het, de bank staat buiten (als Ebbe sjouwt), en Rem stuurde een kaart van de zee.
const N := preload("res://erbij3/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const S: Array = Palet.SNEEUW
const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const LEVEND := ["wachtkamer", "kaart"]
const REGELS := {"alle": {"laat": ["wachtkamer", "kaart"]}}
const TOT := ["niet", "sneeuw_buiten"]

static func tabel() -> Dictionary: return {"wachtkamer": wachtkamer, "bank3": bank3, "kaart": kaart}

static func bouw(e) -> void:
	var l: Array = []
	for i in 3: l.append(["wachtkamer#%d" % i, "wachtkamer", {"beeld": i}])
	e.ding("wachtkamer", l, 12, 40, {"ver": true, "lus": 3, "ms": 360, "schaduw": false, "wanneer": TOT})
	e.ding("bank", [["bank", "bank3", {}], ["bank#1", "bank3", {"beeld": 1}]], 61, 42, {"als": ["en", ["dal", "baan", "sjouwer"], TOT]})
	e.ding("kaart", [["kaart", "kaart", {}], ["kaart#1", "kaart", {"beeld": 1}]], 98, 47, {"d": 0.5, "schaduw": false})

static func gegevens() -> Dictionary: return {"grapjes": [
	{"id": "bank", "ding": "bank", "geluid": "piep", "zin": "Hoera, frisse lucht! Ga maar zitten.", "doet": [{"schud": 1}, {"beeld": "bank#1", "ms": 700}, {"geluid": "piep"}, {"beeld": "bank", "ms": 100}]}]}

const STANDEN := [
	{"naam": "wachten doe je buiten", "kleur": "goud", "met": ["bank"], "beeld": {"hoorn": "hoorn_recht", "boom": "boom_staat", "boom_voor": "leeg"}, "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast"], ["olifant", "gast2"]]},
	{"naam": "zonder bank", "kleur": "rood", "beeld": {"hoorn": "hoorn_recht", "boom": "boom_staat", "boom_voor": "leeg"}, "dieren": [["poes@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast"], ["olifant", "gast2"]]},
	{"naam": "avond", "kleur": "goud", "avond": true, "met": ["bank"], "beeld": {"hoorn": "hoorn_recht", "boom": "boom_staat", "boom_voor": "leeg"}, "dieren": [["hond@speler", "speler"], ["muis@komma", "maatje"]]},
	{"naam": "winterochtend", "jaar": "winter", "weg": ["wachtkamer"], "beeld": {"hoorn": "hoorn_recht", "boom": "boom_staat", "boom_voor": "leeg"}, "dieren": [["konijn@speler", "speler"], ["muis@komma", "maatje"], ["wasbeer", "gast"], ["olifant", "gast2"]]}]

## De deur van de wachtkamer wijd open: binnen is het blauw en het sneeuwt er, op de drempel ligt een richel, en naast de deur hangt een kaartje.
## Voetpunt = midden onder de deur (de deur staat in het vlak x = 0; rechts in beeld is -z). beeld 0 tot 2: de vlokken vallen.
static func wachtkamer(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for z in range(-5, 6):
		var boog := 13.0 + sqrt(maxf(0.0, 30.0 - z * z))
		for y in range(1, int(boog) + 1):
			var c: Color = Palet.BLAUW[4] if y < 12 else Palet.BLAUW[5]
			if y in [13, 14] and z in [-3, -2]: c = Palet.LICHT if y == 14 else Palet.LICHT_D             # een lampje binnen
			if posmod(y * 2 + k * 3 + Ruis.heel(z, 3, 2) * 5, 9) < 2 and posmod(z + y / 3 + k, 2) == 0: c = S[0]
			if y > boog - 1.5: c = S[0]                                                           # een kraagje aan de boog
			if y < 9 + roundi(Ruis.vlek(z, 7, 3.0, 2) * 3.0): c = S[0 if y > 6 else 1]                 # zo hoog ligt het al
			v.append({"x": 1, "y": y, "z": z, "k": c})
	for z in range(-6, 7):                                                                       # het pak op de drempel
		var h := 6 + roundi(Ruis.vlek(z, 1, 4.0, 4) * 4.0)
		Vorm.bx(v, 1, 0, z, 2, h, 1, S[1])
		Vorm.bx(v, 1, h, z, 2, 1, 1, S[0])
		Vorm.bx(v, 3, 0, z, 2, maxi(1, h - 3), 1, S[0])
	for z in [-7, 6]:                                                                            # de deuren staan naar buiten
		for y in range(1, 18):
			for x in range(2, 7):
				var c: Color = Palet.MINT[3] if x < 6 else Palet.MINT[2]
				if y > 11 and x in [3, 4] or (y > 5 and y < 10 and x in [3, 4]): c = Palet.BLAUW[1]
				v.append({"x": x, "y": y, "z": z, "k": c})
	return N.M.samen([[Art.bak(v), 0, 0], [N.kaartje({"b": 9, "h": 9}), 20, -28]])

## De bank uit de wachtkamer: groene latten, gietijzeren poten, een leuning. beeld 1: hij wipt.
static func bank3(p := {}) -> Array:
	var v: Array = []
	var op: int = 1 if p.get("beeld", 0) == 1 else 0
	for z in [-9, 8]:
		Vorm.bx(v, 3, 0, z, 1, 6 + op, 1, Palet.GROT[3])
		Vorm.bx(v, -3, 0, z, 1, 15 + op, 1, Palet.GROT[3])
		Vorm.bx(v, -3, 9 + op, z, 7, 1, 1, Palet.GROT[2])
	for x in [-1, 1, 3]: Vorm.bx(v, x, 6 + op, -10, 1, 1, 21, Palet.MINT[2] if x != 3 else Palet.MINT[1])
	for x in [0, 2]: Vorm.bx(v, x, 6 + op, -10, 1, 1, 21, Palet.MINT[3])
	for y in [10, 11, 13, 14]: Vorm.bx(v, -2, y + op, -10, 1, 1, 21, Palet.MINT[2] if y % 3 else Palet.MINT[1])
	Vorm.bx(v, -1, 7 + op, 4, 4, 1, 4, Palet.BLAUW[1])                                      # een vergeten krant
	Vorm.verf(v, 0, 1, 7 + op, 7 + op, 5, 6, Palet.BLAUW[4])
	return v

## Een kaart uit een ver land, met een punaise op het bord: de zee, een zon, en iets wat er met een lange hals in staat. beeld 1: hij waait op.
static func kaart(p := {}) -> Art.Plaat:
	var img := N.leeg_beeld(24, 26)
	for x in 18:
		var o := x / 2
		for y in 13:
			var c: Color = Palet.LUCHT.dag[1 + y / 3] if y < 7 else Palet.ZEE[1 + (y - 6) / 2]
			if y == 7 and x % 4 < 2: c = Palet.ZEE[0]
			if y > 10 and x < 7: c = Palet.ZAND[1]
			if Vector2(x - 13.5, y - 3.5).length() < 2.2: c = Palet.GEEL[1]
			if x in [6, 7] and y > 2 and y < 9: c = Palet.GEEL[2] if (x + y) % 3 else Palet.HERFST[3]
			if y == 2 and x in [6, 7, 8]: c = Palet.GEEL[2]
			if x == 0 or x == 17 or y == 0 or y == 12: c = WIT[0]
			N.stip(img, x + 2, y + o + 2, c)
	img = N.omlijn(img, HOUT[5])
	for q in [[10, 5], [11, 5], [10, 6], [11, 6]]: N.stip(img, q[0], q[1], Palet.ROOD[2 if q[1] == 5 else 3])
	return Art.Plaat.new(img, -7 + (1 if p.get("beeld", 0) == 1 else 0), -41 - (2 if p.get("beeld", 0) == 1 else 0))
