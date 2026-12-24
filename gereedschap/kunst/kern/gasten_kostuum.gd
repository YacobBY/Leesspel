# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kostuums van het avonturendorp, een keer beschreven voor het dier in de wereld (hieronder) en voor het portret
## (portret_kleren.gd). Een kostuum is een lijst stukken [naam, opties]; elk stuk past op elk dier. De oude kostuums van het
## rekenspel (personeel.gd) blijven werken; staat een naam hier ook, dan geldt deze.
## Kostuum erbij: een regel in PAK. Stuk erbij: een tak in `kleed` hier, en een in `teken` van portret_kleren.gd.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const JsGetal := preload("res://kern/jsgetal.gd")
const Personeel := preload("res://kern/personeel.gd")

const Kang := preload("res://kern/gasten_kangoeroe.gd")

const WIT := Color("#FFFBF4")
const CREME := Color("#F6EAD2")
const MARINE := Color("#4F6CA6")
const MARINE_D := Color("#3E5688")
const ROOD := Color("#DB6A62")
const ROOD_D := Color("#B9524F")
const GOUD := Color("#F4CB58")
const GROEN := Color("#74AE76")
const GROEN_D := Color("#528A62")
const OLIJF := Color("#8E9A62")
const OLIJF_D := Color("#6E7A50")
const KAKI := Color("#D9BE8E")
const KAKI_D := Color("#B99868")
const LEER := Color("#A9744C")
const LEER_D := Color("#8A5C3A")
const NACHT := Color("#55609E")
const NACHT_D := Color("#424C82")
const LILA := Color("#A98CCB")
const HEMEL := Color("#9CC8E8")
const STRO := Color("#EFD08A")
const MINT := Color("#6FC2AE")
const GEEL := Color("#F6CE62")

const PAK := {
	"bakker": [["jas", {"kl": WIT, "knoop": HEMEL}], ["halsdoek", {"kl": ROOD, "stip": WIT}], ["koksmuts", {"kl": WIT}], ["gerei", {}]],
	"postbode": [["jas", {"kl": MARINE, "bies": GOUD, "knoop": GOUD}], ["riem", {"kl": LEER}],
		["pet", {"kl": MARINE, "klep": MARINE_D, "teken": "brief"}], ["posttas", {}]],
	"schipper": [["trui", {"kl": WIT, "streep": MARINE}], ["sjaal", {"kl": ROOD, "streep": CREME}], ["pet", {"kl": WIT, "band": MARINE, "klep": MARINE_D, "teken": "anker"}]],
	"molenaar": [["jas", {"kl": HEMEL, "knoop": WIT}], ["halsdoek", {"kl": ROOD}], ["slappepet", {"kl": CREME}], ["meel", {}]],
	"tuinier": [["trui", {"kl": Color("#F2B7A6"), "streep": Color("#E89A8C")}], ["tuinbroek", {"kl": GROEN}], ["strohoed", {"lint": GROEN_D, "bloem": ROOD}]],
	"boswachter": [["jas", {"kl": OLIJF, "bies": OLIJF_D, "knoop": GOUD}], ["halsdoek", {"kl": GEEL}],
		["randhoed", {"kl": Color("#9A7A52"), "band": OLIJF_D, "veer": ROOD}], ["speld", {"kl": GOUD}]],
	"sterrenkijker": [["jas", {"kl": NACHT, "ster": GOUD}], ["slaapmuts", {"kl": NACHT, "ster": GOUD}]],
	"kermisbaas": [["jas", {"kl": ROOD, "bies": GOUD, "knoop": GOUD}], ["strikje", {"kl": GOUD}], ["hogehoed", {"kl": ROOD, "band": WIT, "band2": GOUD}]],
	"stationschef": [["jas", {"kl": MARINE_D, "bies": ROOD, "knoop": GOUD}], ["fluitje", {}], ["kepi", {"kl": ROOD, "band": GOUD, "klep": MARINE_D}]],
	"schatzoeker": [["jas", {"kl": KAKI, "knoop": LEER_D}], ["riem", {"kl": Color("#E8D9B4"), "touw": KAKI_D}], ["halsdoek", {"kl": MINT}], ["tropenhelm", {"kl": Color("#EAD7AC"), "band": LEER}]],
	"imker": [["jas", {"kl": WIT, "knoop": GEEL}], ["sluier", {}], ["imkerhoed", {"kl": STRO, "lint": Color("#7A5B45")}]],
	"oma": [["jas", {"kl": Color("#C9B4DE")}], ["omslagdoek", {"kl": LILA, "franje": Color("#E9DDF6")}], ["knotje", {"kl": Color("#E7E3E8"), "speld": ROOD}], ["bril", {"kl": Color("#8A6BA8")}]],
	"opa": [["trui", {"kl": Color("#B7A07C"), "streep": Color("#A78E68")}], ["sjaal", {"kl": ROOD, "streep": CREME}], ["plattepet", {"kl": Color("#8E94A3"), "ruit": Color("#757C8E")}], ["bril", {"kl": Color("#6E5B52")}]],
	# aflevering 1
	"komma": [["halsdoek", {"kl": GEEL}], ["riem", {"kl": LEER}], ["knapzak", {}], ["potlood", {}]],
	"dons": [["omslagdoek", {"kl": LILA, "franje": Color("#E9DDF6")}], ["parels", {}], ["bril_op", {"kl": Color("#8A6BA8")}]],
	"dons_bril": [["omslagdoek", {"kl": LILA, "franje": Color("#E9DDF6")}], ["parels", {}], ["bril", {"kl": Color("#8A6BA8")}]],
	"dommel": [["sjaal", {"kl": MINT, "streep": CREME}], ["wolmuts", {"kl": MARINE, "boord": HEMEL, "bol": GOUD}]],
	"knol": [["trui", {"kl": Color("#BFE0A6"), "streep": Color("#A3CE8A")}], ["tuinbroek", {"kl": Color("#7C9CCB")}], ["strohoed", {"lint": GROEN_D, "bloem": Color("#F0966A")}]],
	"speler": [["halsdoek", {"kl": Color("#6E9BDC"), "stip": WIT}], ["riem", {"kl": LEER}], ["reistas", {}]],
	"speur": [["halsdoek", {"kl": Color("#5FB8A6")}], ["speurpet", {"kl": Color("#D9B27C"), "ruit": Color("#A97C50")}]],
}
## Wat de maatjes altijd dragen, ook zonder kostuum.
const EIGEN := {
	"egel": [["sjaal", {"kl": MINT, "streep": Color("#D3EFE2")}]],
	"muis": [["halsdoek", {"kl": GEEL}], ["riem", {"kl": LEER}], ["knapzak", {}]],
	"vogel": [["papierhoed", {}]],
	"uil": [["halsdoek", {"kl": ROOD, "stip": WIT}]],
}
const HOEDEN := ["koksmuts", "pet", "kepi", "slappepet", "plattepet", "strohoed", "imkerhoed", "randhoed", "tropenhelm", "hogehoed", "slaapmuts", "speurpet",
	"sluier", "knotje", "potlood", "wolmuts", "papierhoed"]
## Deze hangen tegen de huid van het dier NA zitten of liggen.
const NA := ["posttas", "knapzak", "reistas"]

static func stukken(kind: String, pak: String) -> Array:
	if PAK.has(pak): return PAK[pak]
	if Personeel.PAK.has(pak): return Personeel.PAK[pak]
	return EIGEN.get(kind, []) if pak == "" else []

## De bril in dit kostuum: [kleur, op het hoofd geschoven?], of leeg.
static func bril(kind: String, pak: String) -> Array:
	for s in stukken(kind, pak):
		if s[0] in ["bril", "bril_op"]: return [s[1]["kl"], s[0] == "bril_op"]
	return []

## Steekt er iets uit de buidel?
static func gerei(kind: String, pak: String) -> bool:
	return kind == "kangoeroe" and stukken(kind, pak).any(func(s): return s[0] == "gerei")

static func heeft(pak: String) -> bool: return PAK.has(pak)

# ------------------------------------------------------------------ op het dier in de wereld

## Kleedt de voxels `v` aan. `a` = ArtGasten.ankers, `oog` = ArtGasten._ogen_van, `y0` = laagste laag voor een hoed.
static func kleed(v: Array, kind: String, p: Dictionary, a: Dictionary, lijst: Array, y0: int, na := false) -> void:
	var G = load("res://kern/gasten.gd")
	var k: Array = a["kop"].duplicate()
	if not kind in G.MAATJES:                 # een laag hoger en iets naar achteren: dan blijven de ogen vrij van de rand
		y0 += 1
		k[0] = float(k[0]) - 0.6
	var h: Array = a["hals"]
	var hoed_van := -1                        # wat op de kop zit gaat met de kop mee, zie buig() in gast/_deel.gd
	for stuk in lijst + [["", {}]]:
		if hoed_van >= 0:
			for i in range(hoed_van, v.size()): v[i]["deel"] = "kop"
			hoed_van = -1
		var o: Dictionary = stuk[1]
		if (stuk[0] in NA) != na: continue
		if G.GAST.has(kind) and stuk[0] in HOEDEN: hoed_van = v.size()
		if G.GAST.has(kind) and G.gast(kind).has_method("kleed") and G.gast(kind).kleed(stuk[0], v, p, a, o, y0): continue
		match stuk[0]:
			"gerei": pass                         # deegroller en lepel in de buidel, in pixels (gasten_kangoeroe.gd)
			"jas", "trui" when kind == "kangoeroe": Kang.jas(v, p, o, not lijst.any(func(s): return s[0] == "gerei"))
			"koksmuts" when kind == "kangoeroe": Kang.koksmuts(v, k, y0)
			"halsdoek" when kind == "kangoeroe": Kang.doek(v, p, o)
			"strikje" when kind == "kangoeroe": Kang.strikje(v, p, o["kl"])
			"jas": _jas(v, h, o, kind, a.get("romp", []))
			"trui": _trui(v, h, o, kind, a.get("romp", []))
			"tuinbroek": _tuinbroek(v, h, o, a.get("romp", []))
			"halsdoek", "sjaal", "omslagdoek" when kind in ["egel", "muis", "uil", "vogel"]: _dasje(v, kind, p, o)
			"halsdoek", "sjaal", "omslagdoek":
				var m: Dictionary = G.sjaal_maat(kind).duplicate()
				m["kl"] = o["kl"]
				m["fr"] = o.get("franje", o.get("streep", o["kl"]))
				if stuk[0] == "halsdoek": m["slip"] = 3; m["breed"] = 2
				if stuk[0] == "omslagdoek":
					m["band"] = float(m.get("band", 1.8)) + 1.2
					m["slip"] = int(m.get("slip", 7)) + 1
				G.sjaaltje(v, h, m)
				if o.has("streep"):                       # brede banen, geen ruis
					for q in v:
						if q["k"] == o["kl"] and posmod(int(q["y"]) + (int(q["x"]) >> 1), 4) == 0: q["k"] = o["streep"]
				if stuk[0] == "omslagdoek":               # de doek ligt over de rug
					var hx := JsGetal.rond(float(h[0]))
					for q in v:
						var x := int(q["x"])
						var onder := roundi(float(h[1])) - 2 - (1 if x > hx - 5 else 0)
						if q.get("deel", "") in ["kop", "poot", "staart"]: continue
						if x > hx - 9 and x < hx + 2 and int(q["y"]) >= onder and int(q["y"]) <= int(h[1]) + 4:
							q["k"] = o["franje"] if int(q["y"]) == onder and (x + int(q["z"])) % 2 == 0 else o["kl"]
				if o.has("stip"):
					for q in v:
						if q["k"] == o["kl"] and (int(q["x"]) * 2 + int(q["y"]) * 3 + int(q["z"])) % 5 == 0: q["k"] = o["stip"]
			"strikje": Personeel.strikje(v, h, o["kl"])
			"fluitje": Personeel.fluitje(v, h)
			"riem": _riem(v, h, o)
			"speld": _speld(v, h, o["kl"])
			"meel": _meel(v)
			"koksmuts": Personeel.koksmuts(v, k, y0)
			"pet": _pet(v, k, y0, o)
			"kepi": _kepi(v, k, y0, o)
			"slappepet", "plattepet": _plattepet(v, k, y0, o)
			"strohoed", "imkerhoed": _strohoed(v, k, y0, o)
			"randhoed": _randhoed(v, k, y0, o)
			"tropenhelm": _tropenhelm(v, k, y0, o)
			"hogehoed": _hogehoed(v, k, y0, o)
			"slaapmuts": _slaapmuts(v, k, y0, o)
			"speurpet": Personeel.speurpet(v, k, y0, o["kl"], o["ruit"])
			"sluier": _sluier(v, k, y0)
			"knotje":
				Vorm.ell(v, float(k[0]) - 1.0, y0 + 2.4, 7.5, 2.3, 2.2, 2.3, o["kl"], {"e": 2.2, "ymin": y0})
				Vorm.bx(v, JsGetal.rond(float(k[0])) - 1, y0 + 3, 4, 1, 1, 1, o["speld"])
				Vorm.bx(v, JsGetal.rond(float(k[0])) - 1, y0 + 3, 10, 1, 1, 1, o["speld"])
			"bril": pass                          # die komt met de ogen, in pixels (gasten_oog.gd)
			"posttas": _posttas(v, h, a.get("romp", []))
			"reistas": _reistas(v, h, a.get("romp", []))
			"parels": G.parels(v, h)
			"potlood":
				var px := JsGetal.rond(float(k[0]))
				for i in 7: Vorm.bx(v, px - 5 + i, y0 + 4 - i / 3, 14, 1, 1, 1, ROOD if i == 0 else (Color("#F6E3C4") if i == 6 else Color("#F4CB58")))
			"bril_op": pass
			"wolmuts":
				var wr := _r(k, 0.6, 1.8)
				var wx := float(k[0]) - 0.4
				Vorm.ell(v, wx, y0, 7.5, wr + 0.5, 1.2, wr + 0.5, o["boord"], {"e": 2.8, "ymin": y0})
				Vorm.ell(v, wx - 0.4, y0 + 2, 7.5, wr, 2.8, wr, o["kl"], {"e": 2.4, "ymin": y0 + 2})
				Vorm.ell(v, wx - 0.6, y0 + 5.6, 7.5, 1.3, 1.2, 1.4, o.get("bol", o["boord"]), {"e": 2.0})
			"papierhoed":
				var hx := JsGetal.rond(float(k[0]))
				var grijs := Color("#E4DDD4")
				for i in 7: Vorm.bx(v, hx - 1, y0 + i, 8 - (7 - i) * 5 / 6, 3, 1, (7 - i) * 5 / 6 * 2, WIT if i < 6 else grijs)
				for kant: int in [-1, 1]:                 # de omgeslagen rand, voor en achter
					Vorm.bx(v, hx + kant * 3, y0, 3, 1, 2, 10, WIT)
					Vorm.bx(v, hx + kant * 2, y0 + 1, 2, 1, 2, 12, WIT if kant > 0 else grijs)
				Vorm.verf(v, hx + 2, hx + 3, y0 + 1, y0 + 1, 5, 6, Color("#B9B2BC"))
				Vorm.verf(v, hx + 2, hx + 3, y0 + 1, y0 + 1, 9, 10, Color("#B9B2BC"))
			"knapzak": _knapzak(v, h)

## Een sjaaltje voor een maatje: een kraag die net buiten het lijf uitsteekt, met een punt of slip aan de kant die je ziet.
static func _dasje(v: Array, kind: String, p: Dictionary, o: Dictionary) -> void:
	var n := v.size()
	var hx: int = p["hx"]
	var hy := clampi(int(p["hy"]), -4, 2)
	match kind:
		"egel":
			Vorm.ell(v, 14.8 + hx * 0.5, 6.8 + hy * 0.5, 7.5, 2.0, 6.2, 7.6, o["kl"], {"e": 2.6})
			Vorm.bx(v, 14, 1, 14, 3, 3, 2, o["kl"])
		"muis":
			Vorm.ell(v, 14.4 + hx * 0.5, 7.0 + hy * 0.5, 7.5, 1.7, 4.8, 5.2, o["kl"], {"e": 2.5})
			Vorm.bx(v, 14, 3, 12, 3, 3, 1, o["kl"])
			Vorm.bx(v, 15, 2, 12, 1, 1, 1, o["kl"])
		"uil", "vogel":
			Vorm.ell(v, 12.6, 9.6 + hy * 0.5, 7.5, 6.0, 1.0, 6.4, o["kl"], {"e": 2.4})
			Vorm.bx(v, 17, 7, 9, 2, 2, 3, o["kl"])
			Vorm.bx(v, 17, 6, 10, 2, 1, 1, o["kl"])
	for i in range(n, v.size()):
		var q: Dictionary = v[i]
		if o.has("streep") and posmod(int(q["y"]) + int(q["z"]), 4) == 0: q["k"] = o["streep"]
		if o.has("stip") and posmod(int(q["x"]) + int(q["z"]) * 2 + int(q["y"]) * 3, 5) == 0: q["k"] = o["stip"]

static func _r(k: Array, af: float, minimum: float) -> float:
	return maxf(minimum, minf(float(k[2]), float(k[3])) - af)

## De romp in een kleur, van de hals tot de heup. knoop = knopen op de borst, bies = kraag en zoom, ster = sterren.
static func _jas(v: Array, h: Array, o: Dictionary, kind: String, romp := []) -> void:
	var x1 := JsGetal.rond(float(h[0])) + (1 if not kind in ["muis", "egel", "uil", "vogel"] else 2)
	var x0 := x1 - 10
	var y0 := 7 if not kind in ["muis", "egel", "uil", "vogel"] else 2
	var y1 := JsGetal.rond(float(h[1])) + 2
	if not romp.is_empty():
		x0 = romp[0]; x1 = romp[1]; y0 = romp[2]; y1 = romp[3]
	var voor := {}
	for q in v:
		var x := int(q["x"])
		var y := int(q["y"])
		if x < x0 or x > x1 or y < y0 or (y > y1 and x > x1 - 3): continue
		if q.get("deel", "") in ["kop", "poot", "staart"]: continue
		q["k"] = o["kl"]
		if o.has("ster") and (x * 5 + y * 3 + int(q["z"]) * 2) % 13 == 0: q["k"] = o["ster"]
		if o.has("bies") and (x == x0 or x == x1 - 1): q["k"] = o["bies"]
		if int(q["z"]) in [7, 8]:
			if not voor.has(y) or x > int(voor[y]["x"]): voor[y] = q
	if o.has("knoop"):
		for y in voor:
			if (y1 - y) % 3 == 1: voor[y]["k"] = o["knoop"]

static func _trui(v: Array, h: Array, o: Dictionary, kind: String, romp := []) -> void:
	_jas(v, h, {"kl": o["kl"]}, kind, romp)
	for q in v:
		if q["k"] == o["kl"] and int(q["y"]) % 3 == 0: q["k"] = o["streep"]

static func _tuinbroek(v: Array, h: Array, o: Dictionary, romp := []) -> void:
	var hx := JsGetal.rond(float(h[0]))
	var y1 := JsGetal.rond(float(h[1]))
	var y0 := 5
	var taille := 10
	if not romp.is_empty():
		y0 = mini(5, romp[2])
		taille = roundi(lerpf(romp[2], romp[3], 0.45))
	for q in v:
		var x := int(q["x"])
		var y := int(q["y"])
		if x > hx + 2 or x < hx - 12 or y < y0 or q.get("deel", "") in ["kop", "poot", "staart"]: continue
		if y < taille or (y <= y1 + 1 and int(q["z"]) in [3, 4, 11, 12]): q["k"] = o["kl"]

static func _riem(v: Array, h: Array, o: Dictionary) -> void:
	var sx := JsGetal.rond(float(h[0])) - 4
	for q in v:
		var x := int(q["x"])
		if q.get("deel", "") in ["kop", "poot", "staart"]: continue
		if int(q["y"]) >= 6 and (x == sx or (x == sx + 1 and o.has("touw"))):
			q["k"] = o["kl"] if not o.has("touw") or (int(q["y"]) + int(q["z"])) % 2 == 0 else o["touw"]

static func _speld(v: Array, h: Array, kl: Color) -> void:
	var voor := -1
	var y := JsGetal.rond(float(h[1])) - 3
	for i in v.size():
		if v[i]["y"] == y and v[i]["z"] == 11 and float(v[i]["x"]) < float(h[0]) + 6 and (voor < 0 or v[i]["x"] > v[voor]["x"]): voor = i
	if voor >= 0: Vorm.bx(v, int(v[voor]["x"]) + 1, y, 10, 1, 2, 2, kl)

## Meelstof: hier en daar een wit plekje op rug en kop.
static func _meel(v: Array) -> void:
	for q in v:
		if (int(q["x"]) * 7 + int(q["y"]) * 5 + int(q["z"]) * 11) % 23 == 0 and int(q["y"]) > 5 and int(q["x"]) < 20: q["k"] = WIT

static func _pet(v: Array, k: Array, y0: int, o: Dictionary) -> void:
	var cx := float(k[0]) - 0.4
	var rx := maxf(1.6, float(k[2]) - 0.6)
	var rz := maxf(1.8, float(k[3]) - 0.6)
	Vorm.ell(v, cx, y0, 7.5, rx - 0.3, 1.2, rz - 0.3, o.get("band", (o["kl"] as Color).darkened(0.12)), {"e": 2.6, "ymin": y0})
	Vorm.ell(v, cx - 0.2, y0 + 2, 7.5, rx + 0.5, 1.6, rz + 0.4, o["kl"], {"e": 2.6, "ymin": y0 + 1})
	Vorm.ell(v, cx + rx + 0.8, y0, 7.5, 2.0, 0.5, maxf(1.4, rz - 0.8), o["klep"], {"e": 2.4})
	Vorm.bx(v, JsGetal.rond(cx + rx), y0 + 1, 7, 1, 2, 2, GOUD)

static func _kepi(v: Array, k: Array, y0: int, o: Dictionary) -> void:
	var cx := float(k[0]) - 0.4
	var r := _r(k, 1.0, 1.8)
	Vorm.ell(v, cx, y0 + 2, 7.5, r, 2.4, r, o["kl"], {"e": 6.0, "ymin": y0})
	for q in v:
		if q["k"] == o["kl"] and int(q["y"]) == y0: q["k"] = o["band"]
	Vorm.ell(v, cx + r + 0.8, y0, 7.5, 1.9, 0.5, maxf(1.4, r - 0.4), o["klep"], {"e": 2.4})
	Vorm.bx(v, JsGetal.rond(cx + r), y0 + 2, 7, 1, 1, 2, GOUD)

static func _plattepet(v: Array, k: Array, y0: int, o: Dictionary) -> void:
	var cx := float(k[0]) - 0.4
	var rx := maxf(1.8, float(k[2]) - 0.4)
	var rz := maxf(1.8, float(k[3]) - 0.3)
	var n := v.size()
	Vorm.ell(v, cx, y0, 7.5, rx, 2.3, rz, o["kl"], {"e": 2.4, "ymin": y0})
	Vorm.ell(v, cx + rx + 0.2, y0, 7.5, 1.7, 0.5, maxf(1.4, rz - 1.0), (o["kl"] as Color).darkened(0.14), {"e": 2.4})
	if o.has("ruit"):
		for i in range(n, v.size()):
			if (int(v[i]["x"]) % 3 == 0) != (int(v[i]["z"]) % 3 == 0): v[i]["k"] = o["ruit"]
	Vorm.bx(v, JsGetal.rond(cx), y0 + 2, 7, 1, 1, 2, (o["kl"] as Color).darkened(0.14))

static func _strohoed(v: Array, k: Array, y0: int, o: Dictionary) -> void:
	var kl: Color = o.get("kl", STRO)
	var cx: float = k[0]
	var rx: float = k[2]
	var rz: float = k[3]
	Vorm.ell(v, cx, y0, 7.5, rx * 1.32 + 0.4, 0.5, rz * 1.22 + 0.4, kl, {"e": 2.4})
	Vorm.ell(v, cx, y0 + 1, 7.5, maxf(1.5, rx - 1.0), 0.5, maxf(1.7, rz - 1.0), o.get("lint", ROOD), {"e": 2.8})
	Vorm.ell(v, cx, y0 + 2, 7.5, maxf(1.5, rx - 1.0), 0.5, maxf(1.7, rz - 1.0), o.get("lint", ROOD), {"e": 2.8})
	Vorm.ell(v, cx, y0 + 3, 7.5, maxf(1.5, rx - 1.2), 1.7, maxf(1.7, rz - 1.2), kl, {"e": 2.8, "ymin": y0 + 3})
	if o.has("bloem"):
		var z := JsGetal.rond(7.5 + maxf(1.7, rz - 1.2))
		Vorm.bx(v, JsGetal.rond(cx), y0 + 1, z, 2, 2, 1, o["bloem"])
		Vorm.bx(v, JsGetal.rond(cx + rx - 1.0), y0 + 1, 9, 1, 2, 2, o["bloem"])

static func _randhoed(v: Array, k: Array, y0: int, o: Dictionary) -> void:
	var cx := float(k[0]) - 0.2
	var r := _r(k, 1.3, 1.6)
	Vorm.ell(v, cx, y0, 7.5, r + 2.2, 0.5, r + 2.2, o["kl"], {"e": 2.3})
	Vorm.ell(v, cx, y0 + 1, 7.5, r, 0.5, r, o["band"], {"e": 3.0})
	Vorm.ell(v, cx, y0 + 2, 7.5, r, 2.6, r, o["kl"], {"e": 3.4, "ymin": y0 + 2})
	if o.has("veer"):
		var z := JsGetal.rond(7.5 + r) + 1
		Vorm.bx(v, JsGetal.rond(cx) - 1, y0 + 1, z, 1, 2, 1, o["veer"])
		Vorm.bx(v, JsGetal.rond(cx) - 2, y0 + 3, z, 1, 3, 1, o["veer"])

static func _tropenhelm(v: Array, k: Array, y0: int, o: Dictionary) -> void:
	var cx := float(k[0]) - 0.2
	var rx := maxf(1.8, float(k[2]) - 0.6)
	var rz := maxf(1.8, float(k[3]) - 0.8)
	Vorm.ell(v, cx, y0, 7.5, rx + 1.5, 0.5, rz + 1.0, (o["kl"] as Color).darkened(0.07), {"e": 2.3})
	Vorm.ell(v, cx, y0 + 1, 7.5, rx, 0.5, rz, o["band"], {"e": 2.4})
	Vorm.ell(v, cx, y0 + 1, 7.5, rx, 3.4, rz, o["kl"], {"e": 2.2, "ymin": y0 + 2})
	Vorm.bx(v, JsGetal.rond(cx), y0 + 4, 7, 1, 2, 2, (o["kl"] as Color).darkened(0.12))

static func _hogehoed(v: Array, k: Array, y0: int, o: Dictionary) -> void:
	var cx := float(k[0]) - 0.3
	var r := _r(k, 1.4, 1.6)
	Vorm.ell(v, cx, y0, 7.5, r + 1.7, 0.5, r + 1.7, o["kl"], {"e": 2.6})
	for i in 7: Vorm.ell(v, cx, y0 + 1 + i, 7.5, r, 0.5, r, (o["band"] if i == 0 else (o.get("band2", o["kl"]) if i == 1 else o["kl"])), {"e": 4.0})

static func _slaapmuts(v: Array, k: Array, y0: int, o: Dictionary) -> void:
	var cx := float(k[0]) - 0.4
	var r := _r(k, 0.8, 1.8)
	Vorm.ell(v, cx, y0, 7.5, r + 0.4, 0.9, r + 0.4, (o["kl"] as Color).lightened(0.35), {"e": 2.8, "ymin": y0})
	var n := v.size()
	for i in 6:
		var t := i / 6.0
		Vorm.ell(v, cx - i * i * 0.26, y0 + 1 + i - (2 if i == 5 else 0), 7.5 + i * 0.5, maxf(0.9, r * (1.0 - t)), 0.9, maxf(0.9, r * (1.0 - t)), o["kl"], {"e": 2.4})
	for i in range(n, v.size()):
		if (int(v[i]["x"]) * 3 + int(v[i]["z"]) + int(v[i]["y"]) * 2) % 8 == 0: v[i]["k"] = o["ster"]
	Vorm.ell(v, cx - 7.4, y0 + 3.0, 10.4, 1.4, 1.4, 1.4, o["ster"], {"e": 2.0})

## De bijensluier: een open netje onder de rand van de hoed, het gezicht blijft vrij.
static func _sluier(v: Array, k: Array, y0: int) -> void:
	var cx := float(k[0])
	var rx := float(k[2]) * 1.2
	var rz := float(k[3]) * 1.15
	for x in range(floori(cx - rx), ceili(cx + rx) + 1):
		for z in range(floori(7.5 - rz), ceili(7.5 + rz) + 1):
			var d := pow((x - cx) / rx, 2) + pow((z - 7.5) / rz, 2)
			if d > 1.0 or d < 0.72 or x > cx + rx * 0.25: continue
			for y in range(y0 - 9, y0):
				if (x + y + z) % 2 == 0 or y == y0 - 9: v.append({"x": x, "y": y, "z": z, "k": Color("#EDE7DC")})

## De flank waar een tas tegenaan hangt, zonder poten, staart en kop: zie Gasten.huid.
static func _flank(v: Array, x0: int, x1: int, y0: int) -> Array:
	return load("res://kern/gasten.gd").huid(v.filter(func(q): return not q.has("deel")), x0, x1, y0, 1 << 30)

## Waar een tas begint: achter de voorpoot, of op de heup als hij zit of staat.
static func _tasplek(h: Array, romp: Array, terug: int) -> int:
	return JsGetal.rond(float(h[0])) - terug if romp.is_empty() else maxi(int(romp[0]), (int(romp[0]) + int(romp[1])) / 2 - 3)

## De posttas, met een brief die eruit steekt en een riem over de rug.
static func _posttas(v: Array, h: Array, romp: Array) -> void:
	var sx := _tasplek(h, romp, 6)
	var k := _flank(v, sx, sx + 4, 7)
	if k.is_empty(): return
	var z: int = int(k[0]) + 1
	var y := clampi(int(k[1]), 4, 7)
	for q in v:
		if int(q["x"]) == sx + 2 and int(q["y"]) >= y + 2 and not q.get("deel", "") in ["kop", "poot", "staart"]: q["k"] = LEER_D
	Vorm.bx(v, sx, y, z, 6, 4, 2, LEER)
	Vorm.bx(v, sx, y + 3, z, 6, 1, 2, LEER_D)
	Vorm.bx(v, sx + 1, y + 4, z, 3, 2, 1, WIT)

## De tas van de speler, aan de kant die je ziet; daar woont de muis in.
static func _reistas(v: Array, h: Array, romp: Array) -> void:
	var sx := _tasplek(h, romp, 7)
	var k := _flank(v, sx, sx + 5, 5)
	if k.is_empty(): return
	var z: int = int(k[0]) + 1
	var y := clampi(int(k[1]), 5, 7)
	Vorm.bx(v, sx, y, z, 6, 5, 2, Color("#C98A5C"))
	Vorm.bx(v, sx, y + 3, z, 6, 2, 3, LEER_D.lightened(0.12))
	Vorm.bx(v, sx + 2, y + 2, z + 2, 2, 2, 1, GOUD)

## Het knapzakje van de muis: een rolletje op de rug.
static func _knapzak(v: Array, h: Array) -> void:
	var sx := JsGetal.rond(float(h[0])) - 5
	var top := -99
	for q in v:
		if int(q["x"]) in [sx, sx + 1] and int(q["z"]) in [7, 8]: top = maxi(top, int(q["y"]))
	if top < 0: return
	Vorm.ell(v, sx, top + 1.4, 7.5, 2.0, 1.8, 3.4, Color("#C98A5C"), {"e": 2.8})
	Vorm.bx(v, sx - 2, top, 6, 5, 3, 1, LEER_D)
	Vorm.bx(v, sx - 2, top, 9, 5, 3, 1, LEER_D)
