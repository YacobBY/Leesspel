# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vloer van de troonzaal en het uitzicht vanaf de kasteelberg.
##   vlak(..., "eigen/zaal")           tegels van een zaal zonder dak: hier en daar is er een weg en groeit er gras
##   vlak(..., "eigen/loper")          een versleten rode loper langs x (het midden ligt op z = zaad)
##   verte("eigen/sneeuwberg", ...)    de sneeuwtop, met een hutje waar licht brandt
##   verte("eigen/sterrenberg", ...)   een blauwe berg met de koepel van de sterrenwacht
##   verte("eigen/wolkenzee", ...)     wolken van bovenaf: zo hoog sta je hier
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Gras := preload("res://texturen/gras.gd")
const SOORTEN := ["zaal", "loper", "sneeuwberg", "sterrenberg", "wolkenzee"]
const LEEG := Color(0, 0, 0, 0)
const STEMPELS := {
	"hei": [".v.p.", "vVvpv", ".VvV.", "..H.."],
	"hei_klein": [".v.", "vVv", ".H."],
	"hei_licht": ["p.v.", "vpVv", ".VH."],
	"gruis": ["s.t", ".S."],
	"brok": [".tt.", "tssS", "sSS."],
}

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"loper": return _loper(p, px, zaad)
		"sneeuwberg": return _berg(p, px.y, zaad, SNEEUWBERG, true)
		"sterrenberg": return _sterrenberg(p, px.y, zaad)
		"wolkenzee": return _wolkenzee(p, px.y, zaad)
	return _zaal(p, px, zaad)

# ------------------------------------------------------------------ de vloer

const TEGEL := 11

static func _zaal(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var i := floori(p.x / float(TEGEL))
	var j := floori(p.y / float(TEGEL))
	var u := posmod(p.x, TEGEL)
	var w := posmod(p.y, TEGEL)
	var t := Ruis.punt(i, j, zaad)
	var weg := Ruis.wolk(i * 7.0, j * 7.0, 12.0, zaad + 4)
	# een tegel is weg, of er is een hoek af
	if weg > 0.66 or (weg > 0.56 and u + w * (1 if t < 0.5 else -1) + (0 if t < 0.5 else TEGEL) < 7 + Ruis.heel(p.x >> 1, p.y >> 1, zaad) % 3): return Gras.kleur(p, px, zaad, "")
	if u == 0 or w == 0:
		return Palet.GRAS[3].lerp(Palet.ROTS[2], 0.45) if Ruis.vlek(p.x, p.y, 7.0, zaad + 2) > 0.62 else Palet.ROTS[1].lerp(Palet.STEEN[2], 0.6)
	var c: Color = Palet.ROTS[0].lerp(Palet.STEEN[1], 0.35 + 0.5 * t)
	if t > 0.8: c = Palet.ROTS[1].lerp(Palet.ROTS[0], 0.45)
	if u == 1 or w == 1: return c.lerp(Color.WHITE, 0.22)
	# een enkele barst
	if t < 0.16 and absi(u - w + int(3.0 * sin(u * 0.9 + t * 40.0))) < 1: return Palet.ROTS[1].lerp(Palet.STEEN[3], 0.35)
	if Ruis.punt(px.x >> 1, px.y, zaad + 6) < 0.035: return c.lerp(Palet.ROTS[2], 0.4)
	return c

static func _loper(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var a := absi(p.y - zaad)
	var r := Ruis.vlek(p.x, p.y, 6.0, 3)
	if a >= 5: return Palet.GEEL[3].lerp(Palet.ROOD[2], 0.25) if posmod(p.x, 3) else Palet.GEEL[2]
	if r > 0.76: return Palet.ROZE[2].lerp(Palet.ROTS[1], 0.4)
	return Palet.ROOD[2].lerp(Palet.ROOD[1], 0.6) if posmod(px.x + px.y * 2, 9) == 0 else Palet.ROOD[2].lerp(Palet.ROOD[1], 0.15 + 0.3 * r)

# ------------------------------------------------------------------ het uitzicht (p.x = pixel in beeld, p.y = hoogte)

## Toppen: [midden, hoog (deel van de strook), schuin links, schuin rechts], de voorste eerst.
const SNEEUWBERG := [[-6.0, 0.52, 0.9, 0.95], [96.0, 0.40, 0.75, 0.7], [44.0, 1.0, 1.05, 0.98]]

static func _berg(p: Vector2i, hoog: int, zaad: int, toppen: Array, hut: bool) -> Color:
	for n in toppen.size():
		var q: Array = toppen[n]
		var top: float = hoog * q[1]
		var dx: float = p.x - q[0]
		var lijn: float = top - absf(dx) * (q[3] if dx > 0.0 else q[2]) + (Ruis.vlek(p.x, n * 9.0, 7.0, zaad) - 0.5) * 11.0 * clampf(absf(dx) / 10.0, 0.0, 1.0)
		if p.y >= lijn: continue
		var diep := top - p.y
		if hut and n == 2: 
			var h := _hut(p.x - 55, p.y - int(top * 0.58))
			if h.a > 0.0: return h
		var kam: float = q[0] - diep * 0.18 + (Ruis.vlek(p.y, q[0], 11.0, zaad + 1) - 0.5) * 17.0 * clampf(diep / 9.0, 0.0, 1.0)
		var licht := p.x > kam
		var u := (p.x - kam) if licht else (kam - p.x)
		var rib := fposmod(u - diep * 0.45 + Ruis.vlek(p.x, p.y, 13.0, zaad + 2) * 10.0, 23.0)
		var i := (0 if rib > 9.0 else 1) if licht else (4 if rib < 8.0 else 3)
		var grens: float = top * (0.40 if n == 2 else 0.62) + (7.0 if rib < 9.0 else 0.0) - absf(fposmod(p.x + 40.0, 13.0) - 6.5) * 1.3 - Ruis.vlek(p.x, 3.0, 6.0, zaad) * 6.0
		if p.y > grens: return Palet.SNEEUW[[0, 1, 2, 3, 4][i]]
		return Palet.LILA[[1, 2, 2, 3, 4][i]]
	return LEEG

## De hut van de sneeuwtop, klein: een punt met sneeuw op het dak, een rode deur, en de schoorsteen met zijn muts.
const HUTJE := [
	"..p..........",
	".ppp.........",
	".qqq..d......",
	"..g..dwdd....",
	"..g.dwwnnd...",
	"..gdwwnhhn...",
	"..dwwwnhhhn..",
	".dwwwnhllhn..",
	".dwwwnhllhhn.",
	"dwwwnhhhhhhn.",
	"dwwwnhhrrhhhn",
	"wwwnhhhrrhhhn"]

static func _hut(x: int, y: int) -> Color:
	if y == -1 and x >= -1 and x <= 13: return Palet.SNEEUW[3]
	if y < 0 or y >= HUTJE.size() or x < 0 or x > 12: return LEEG
	match HUTJE[HUTJE.size() - 1 - y][x]:
		"r": return Palet.ROOD[2]
		"p": return Palet.LILA[4]
		"q": return Palet.LILA[2]
		"w": return Palet.SNEEUW[2]
		"d": return Palet.LILA[3]
		"g": return Palet.STEEN[4]
		"n": return Palet.HOUT[5]
		"h": return Palet.HOUT[2]
		"l": return Palet.LICHT
	return LEEG

## De sterrenwacht, klein: witte muur met een blauwe deur, een gouden rand, een witte koepel, en de blauwe kijker die eruit steekt.
const WACHTJE := [
	".yy..............",
	"yybb.............",
	".ybbb...ddd......",
	"..bbbBddwwwdd....",
	"...bbbBowwwwwd...",
	"....bbbBowwwwd...",
	"...dssbbowwwwwd..",
	"...dssooowwwwwd..",
	"..yyyyyyyyyyyyyy.",
	"...dppppqqqqqqd..",
	"...dpBBpqqllqqd..",
	"...dpBBpqqllqqd..",
	"...dpBBpqqqqqqd..",
	"...dpBBpqqqqqqd.."]

static func _wachtje(x: int, y: int) -> Color:
	if y < 0 or y >= WACHTJE.size() or x < 0 or x > 16: return LEEG
	match WACHTJE[WACHTJE.size() - 1 - y][x]:
		"w": return Palet.WITHOUT[0]
		"s": return Palet.LILA[1]
		"d": return Palet.LILA[3]
		"y": return Palet.GEEL[3]
		"o": return Palet.LICHT
		"b": return Palet.BLAUW[3]
		"B": return Palet.BLAUW[4]
		"p": return Palet.LILA[2]
		"q": return Palet.PLEISTER[1]
		"l": return Palet.LICHT
	return LEEG

static func _sterrenberg(p: Vector2i, hoog: int, zaad: int) -> Color:
	# het gebouwtje staat op de top
	var w := _wachtje(p.x - 134, p.y - int(hoog * 0.62))
	if w.a > 0.0: return w
	return _berg(p, hoog, zaad, [[142.0, 0.70, 0.42, 0.5], [110.0, 0.5, 0.6, 0.5], [206.0, 0.86, 0.6, 0.7]], false).lerp(Palet.MINT[2], 0.42) if _berg(p, hoog, zaad, [[142.0, 0.70, 0.42, 0.5], [110.0, 0.5, 0.6, 0.5], [206.0, 0.86, 0.6, 0.7]], false).a > 0.0 else LEEG

static func _wolkenzee(p: Vector2i, hoog: int, zaad: int) -> Color:
	const RIJ := [Color("#FFFDF8"), Color("#FFF0E8"), Color("#F9DDE0"), Color("#E6CBE2"), Color("#CDBBE0")]
	# rijen bollen, de laagste en grootste vooraan
	for r in 5:
		var stap := lerpf(30.0, 11.0, r / 4.0)
		var voet := hoog * [0.0, 0.26, 0.50, 0.70, 0.84][r] as float
		var beste := -1.0
		var kant := 0.0
		var c0 := floori(p.x / stap)
		for c in range(c0 - 1, c0 + 3):
			var h := Ruis.heel(c, r, zaad)
			var straal := stap * (0.62 + (h % 8) * 0.045)
			var q := Vector2(p.x - (c + (h >> 6) % 10 * 0.06) * stap, (p.y - voet) * 1.7) / straal
			var d := 1.0 - q.length()
			if d > beste and d > 0.0:
				beste = d
				kant = q.x * 0.30 + q.y
		if beste < 0.0 and p.y > voet: continue
		if beste < 0.0: return RIJ[3] if r > 0 else RIJ[2]
		var vaag := (p.x + p.y) % 2 * 0.10
		var t := 0 if kant + vaag > 0.52 else (1 if kant + vaag > 0.18 else (2 if kant + vaag > -0.15 else 3))
		return RIJ[clampi(t, 0, 4)]
	return LEEG
