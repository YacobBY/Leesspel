# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const GEBRUIK := "verte"
const WAT := "zee tot de einder, met golfjes en glinstering; rustig = een meer, zeilen = met zeilbootjes aan de einder, eiland = met een eilandje en een baken. Laat haar bewegen met Zee.beweeg(self, voet, hoog, opties): zie boven die functie"
const SOORTEN := ["", "rustig", "zeilen", "eiland"]
const LEEG := Color(0, 0, 0, 0)

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var hoog := px.y
	var plat := maxi(4, hoog - (9 if soort in ["zeilen", "eiland"] else 0))        # boven de einder is plaats voor zeilen
	if p.y >= plat - (2 if soort in ["zeilen", "eiland"] else 0):
		var c := _boven(p, plat, zaad, soort)
		if c.a > 0.0 or p.y >= plat: return c
	var ver := (p.y + 0.5) / plat                 # 1 = de einder
	# ver weg licht en stil, dichterbij dieper van kleur; de overgang rafelt in liggende streepjes
	var t := (1.0 - ver) * 3.4 + (Ruis.vlek(p.x, p.y * 5.0, 34.0, zaad) - 0.5) * 1.1
	var i := clampi(int(t) + 1, 1, 4)
	var g := _golf(p, ver, zaad, 0)
	if g == 1: i -= 1
	elif g == 2: i -= 2
	elif g == 3: i += 1
	if soort == "rustig" and g != 1: i = clampi(int(t) + 1, 1, 4)
	if p.y == plat - 1: return Palet.ZEE[1]
	return Palet.ZEE[clampi(i, 0, 5)]

## Golfjes: 1 = licht streepje, 2 = schuimkopje, 3 = schaduw eronder. Hoe dichterbij, hoe breder en verder uit elkaar.
static func _golf(p: Vector2i, ver: float, zaad: int, beeld: int, beelden := 4) -> int:
	var stap := 2 if ver > 0.7 else (3 if ver > 0.4 else 4)
	var r := floori(p.y / float(stap))
	var y := posmod(p.y, stap)
	var lang := 5 + int((1.0 - ver) * 12.0)
	var x := p.x + Ruis.heel(r, 1, zaad) % 97
	var k := floori(x / float(lang * 3))
	var h := Ruis.heel(k, r, zaad + 2)
	if h % 100 > 46: return 0
	var fase := posmod(beeld + (h >> 7), beelden)
	var u := x - k * lang * 3 - (h >> 10) % (lang * 2)
	var half: float = lang * [0.35, 0.75, 1.0, 0.6][fase * 4 / beelden] * 0.5
	var af := absf(u - lang * 0.5)
	if af > half: return 0
	if y == 1: return 2 if h % 5 == 0 and af < half * 0.6 else 1
	return 3 if y == 0 and stap > 2 and af < half * 0.7 else 0

static func _boven(p: Vector2i, plat: int, zaad: int, soort: String) -> Color:
	var y := p.y - plat + 1
	if soort == "zeilen":
		var k := floori(p.x / 58.0)
		var h := Ruis.heel(k, 3, zaad)
		if h % 3 == 0: return LEEG
		var x := p.x - k * 58 - 8 - (h >> 4) % 38
		if y in [0, 1] and x >= -3 + y * -1 + 1 and x <= 3 + y: return [Palet.ROOD[2], Palet.BLAUW[4], Palet.HOUT[4]][(h >> 9) % 3]
		if y > 1 and y < 9 and x > 0 and x <= (9 - y) * 0.6: return [Palet.GEEL[1], Palet.WITHOUT[0], Palet.ROZE[1]][(h >> 12) % 3]
		if y > 1 and y < 8 and x < 0 and -x <= (8 - y) * 0.45: return [Palet.GEEL[2], Palet.WITHOUT[2], Palet.ROZE[2]][(h >> 12) % 3]
		if y > 1 and y < 9 and x == 0: return Palet.HOUT[4]
		return LEEG
	var x := posmod(p.x, 340) - 196
	# het baken
	if absi(x - 8) <= 1 and y > 2 and y < 10: return Palet.LICHT if y == 8 else (Palet.ROOD[2] if y in [5, 9] else Palet.WITHOUT[0 if x > 7 else 2])
	var land := 4.2 - absf(x) * 0.17 + (Ruis.vlek(p.x, 1.0, 6.0, zaad) - 0.5) * 2.0
	if y >= 0 and y < land: return Palet.GRAS[3] if y >= 2 else Palet.ZAND[2]
	return LEEG

## Laat een strook zee bewegen: glinsterende golfjes in `beelden` beeldjes (los ding, achter alles).
##   const Zee := preload("res://texturen/zee.gd")
##   verte("zee", 130, 40, {"zaad": 3}); Zee.beweeg(self, 130, 40, {"zaad": 3})     # precies dezelfde getallen als verte()
## `opties` verder: soort ("" of "zeilen" ...), beelden (4), ms (420), id.
static func beweeg(plek, voet: int, hoog: int, opties := {}) -> void:
	if plek.avond: return
	var zaad: int = opties.get("zaad", plek.zaad)
	var schuif: int = opties.get("schuif", 0)
	var nevel: float = opties.get("nevel", 0.0)
	var nk: Color = opties.get("nevelkleur", Color("#DDEBF2"))
	var n: int = opties.get("beelden", 4)
	var plat := maxi(4, hoog - (9 if opties.get("soort", "") in ["zeilen", "eiland"] else 0))
	var zwak: WeakRef = weakref(plek)
	plek.na_grond(func() -> void:
		var hier = zwak.get_ref()
		var bij: Array = []
		for k in n: bij.append({})
		for y in plat - 1:
			var py: int = voet - 1 - y
			if py < 0 or py >= hier.h: continue
			var ver := (y + 0.5) / plat
			for x: int in hier.b:
				if hier._laag[py * hier.b + x] != hier.VERTE: continue
				for k in n:
					var g := _golf(Vector2i(x + schuif + 31, y), ver, zaad + 50, k, n)
					if g in [1, 2]: bij[k][Vector2i(x, py)] = Palet.ZEE[0].lerp(nk, nevel) if g == 2 else Palet.ZEE[0 if ver > 0.55 else 1].lerp(nk, nevel)
		Water.los_ding(hier, opties.get("id", "zee_beweegt"), bij, opties.get("ms", 420)))

const Water := preload("res://texturen/water.gd")
