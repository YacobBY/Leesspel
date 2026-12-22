# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "verte"
const WAT := "licht. Mooiste vorm, in bouw() met const Licht := preload(\"res://texturen/licht.gd\"): Licht.vlekjes(self, gebied) = zon door de bladeren op de grond, Licht.schijn(self, x, z, straal) = lichtplas van een lantaarn, raam of vuur, Licht.stralen(self, x, y) = zonnestralen over alles heen; instellingen staan boven die functies. Als strook over de lucht: stralen, vlekjes, schijn (om en om pixels)"
const SOORTEN := ["stralen", "vlekjes", "schijn"]
const LEEG := Color(0, 0, 0, 0)
const WARM := Color("#FFF3C4")

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var t := 0.0
	match soort:
		"stralen": t = _straal(Vector2(p.x - 48, px.y - p.y), 0.45, 0.30, 5, px.y * 1.1, zaad)
		"vlekjes": t = _vlek(Vector2i(p.x, p.y), zaad, 0.5)
		"schijn": t = 1.0 - Vector2(p.x - 48, p.y - px.y * 0.5).length() / (px.y * 0.5)
	if t > 0.66 or (t > 0.33 and (p.x + p.y) % 2 == 0) or (t > 0.05 and p.y % 2 == 0 and (p.x + p.y) % 4 == 0): return WARM
	return LEEG

## 0..1: hoe hard de zon hier door het bladerdak schijnt. Ronde vlekken, half over elkaar, in groepjes.
static func _vlek(px: Vector2i, zaad: int, dicht: float) -> float:
	var groep := Ruis.wolk(px.x, px.y * 2.0, 44.0, zaad + 40)
	var beste := 0.0
	var ky := floori(px.y / 7.0)
	for j in range(ky - 1, ky + 2):
		var kx := floori(px.x / 13.0)
		for i in range(kx - 1, kx + 2):
			var h := Ruis.heel(i, j, zaad + 41)
			if h % 100 / 100.0 > dicht * smoothstep(0.42, 0.72, groep) * 2.2: continue
			var r := 3.0 + (h >> 8) % 7
			var q := Vector2(px.x - i * 13 - 3 - (h >> 11) % 8, (px.y - j * 7 - 1 - (h >> 14) % 5) * 2.0)
			beste = maxf(beste, minf(1.0, (1.0 - q.length() / r) * 2.6))
	return beste

## Lichtvlekjes door de bladeren op de grond (ook op een pad), in twee trapjes.
##   Licht.vlekjes(self, ovaal(60, 60, 50, 40))
## `opties`: dicht (0..1, standaard 0.5), sterk (0..1, 0.34), kleur, zaad.
static func vlekjes(plek, gebied, opties := {}) -> void:
	if plek.avond or plek.Jaar.nu == "winter": return            # kale takken: geen vlekjes, en op sneeuw worden ze geel
	var z: int = opties.get("zaad", plek.zaad)
	var dicht: float = opties.get("dicht", 0.5)
	var sterk: float = opties.get("sterk", 0.34)
	var k: Color = opties.get("kleur", WARM)
	var zwak: WeakRef = weakref(plek)
	plek.na_grond(func() -> void:
		var hier = zwak.get_ref()
		for y: int in hier.h:
			for x: int in hier.b:
				var q: int = y * hier.b + x
				if hier._laag[q] != hier.GROND: continue
				var v: Vector2 = hier.voxel(x, y)
				var rand: float = gebied.af(v.x, v.y)
				if rand > 0.0: continue
				var t := _vlek(Vector2i(x, y) - hier.o, z, dicht * clampf(-rand / 8.0, 0.2, 1.0))
				if t > 0.0: hier.punt(x, y, k, sterk if t > 0.45 else sterk * 0.5))

## Een plas licht op de grond (en op de muur erachter), in drie trapjes: onder een lantaarn, voor een raam of een vuur.
##   Licht.schijn(self, 97, 62, 40)
## `opties`: sterk (0..1, 0.38), kleur (Palet.LICHT), y (voxels hoog: dan een ronde schijn tegen de muur).
## Voor de avondversie gebruik je lichtje(); dit is voor een plek die altijd schemerig is (grot, tunnel, kelder).
static func schijn(plek, x: float, z: float, straal: int, opties := {}) -> void:
	var y0: float = opties.get("y", 0.0)
	var m: Vector2i = plek.pixel(x, z, y0)
	var plat := 2.0 if y0 <= 0.0 else 1.0
	var sterk: float = opties.get("sterk", 0.38)
	var k: Color = opties.get("kleur", Palet.LICHT)
	var zwak: WeakRef = weakref(plek)
	plek.na_grond(func() -> void:
		var hier = zwak.get_ref()
		for y in range(maxi(0, m.y - straal), mini(hier.h, m.y + straal + 1)):
			for px in range(maxi(0, m.x - straal), mini(hier.b, m.x + straal + 1)):
				if hier._laag[y * hier.b + px] <= hier.VERTE: continue
				var t := 1.0 - Vector2(px - m.x, (y - m.y) * plat).length() / straal
				if t <= 0.0: continue
				var trap := ceilf(t * 3.0 + (0.3 if (px + y) % 2 else 0.0) - 0.15) / 3.0
				hier.punt(px, y, k, sterk * clampf(trap, 0.0, 1.0)))

static func _straal(q: Vector2, hoek: float, open: float, aantal: int, lang: float, zaad: int) -> float:
	# q vanaf het punt waar de zon staat; hoek vanaf recht omlaag, plus = naar links
	if q.y <= 0.0: return 0.0
	var a := (atan2(-q.x, q.y) - hoek) / open * 0.5 + 0.5
	if a < 0.0 or a >= 1.0: return 0.0
	var nr := int(a * aantal)
	var u := a * aantal - nr
	var breed := 0.45 + 0.40 * Ruis.punt(nr, 1, zaad)
	if u > breed: return 0.0
	var eind := lang * (0.72 + 0.28 * Ruis.punt(nr, 2, zaad))
	return clampf((eind - q.length()) / (eind * 0.75), 0.0, 1.0)

## Zonnestralen die schuin door het beeld vallen, half doorzichtig en over dieren en spullen heen.
## (x, y) = de pixel waar ze vandaan komen (mag buiten beeld liggen, liefst rechtsboven).
##   Licht.stralen(self, 250, -20, {"hoek": 0.5, "lang": 300})
## `opties`: hoek (0.5 = schuin naar links onder), open (hoe breed de waaier is, 0.62), aantal (6), lang (px, 430),
## sterk (0..1, 0.30), kleur, over (false = alleen op de achtergrond), zaad, id. Niet bij een plek met avond: true, of zet over op false.
static func stralen(plek, x: int, y: int, opties := {}) -> void:
	if plek.avond: return
	var z: int = opties.get("zaad", plek.zaad)
	var hoek: float = opties.get("hoek", 0.5)
	var open: float = opties.get("open", 0.62)
	var n: int = opties.get("aantal", 6)
	var lang: float = opties.get("lang", 430.0)
	var sterk: float = opties.get("sterk", 0.30)
	var k: Color = opties.get("kleur", WARM)
	if not opties.get("over", true):
		var zwak: WeakRef = weakref(plek)
		plek.na_grond(func() -> void:
			var hier = zwak.get_ref()
			for py: int in hier.h:
				for px: int in hier.b:
					var t := _straal(Vector2(px - x, py - y), hoek, open, n, lang, z)
					if t > 0.0: hier.punt(px, py, k, sterk * _trap(t, px, py)))
		return
	var img := Image.create_empty(plek.b, plek.h, false, Image.FORMAT_RGBA8)
	for py: int in plek.h:
		for px: int in plek.b:
			var t := _straal(Vector2(px - x, py - y), hoek, open, n, lang, z)
			if t > 0.0: img.set_pixel(px, py, Color(k, sterk * _trap(t, px, py)))
	var vak := img.get_used_rect()
	if vak.size.x < 1: return
	var naam: String = opties.get("id", "zonnestralen")
	plek.platen[naam] = plek.Art.Plaat.new(img.get_region(vak), vak.position.x - plek.o.x, vak.position.y - plek.o.y)
	plek.dingen.append({"id": naam, "plaat": naam, "x": 0, "z": 0, "y": 0, "d": 900, "ver": false, "beeld": [naam], "ms": 0, "lus": false})

static func _trap(t: float, x: int, y: int) -> float:
	return clampf(ceilf(t * 4.0 + (0.4 if (x + y) % 2 else 0.0) - 0.2) / 4.0, 0.25, 1.0)
