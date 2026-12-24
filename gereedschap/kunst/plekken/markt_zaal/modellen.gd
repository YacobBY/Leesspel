# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De slaapzaal op de markt: de bedden, wie erin ligt, de put, de gevels en alles op wielen. Wie slaapt komt uit de gebakken dieren (beeld/dieren), zodat hij precies is zoals overal.
## Een bed heeft drie lagen: het bed zelf, het dier, en de deken die eroverheen ligt. `na` (Jaar.nu == "winter", zie plek.gd) is de dag erna: iedereen is op.
const Slaap := preload("res://slaap/platen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Jaar := preload("res://kern/jaargetijde.gd")
const Oud := preload("res://plekken/markt_kamer/oud.gd")          ## stoel van Dons, stoeltje, bord van Dons, hoopje, het dier van sneeuw
const Klein := preload("res://plekken/markt_zaal/klein.gd")       ## de haan, en jouw dier van sneeuw
const Markt := preload("res://plekken/markt/modellen.gd")         ## hoeden, tekst op een vlak
const Vier := preload("res://erbij4/markt.gd")                    ## de was
const N := preload("res://erbij4/_modellen.gd")                   ## mussen, lantaarn, plas, muts van Vries
const M := preload("res://erbij/_modellen.gd")
const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const H: Array = Palet.HOUT
const S: Array = Palet.SNEEUW
const LEVEND := []

static func tabel() -> Dictionary:
	return {"gevel": gevel, "put": put, "haan": Klein.haan, "vliegers": vliegers, "bed": bed, "kussens": kussens, "ebbe": ebbe, "sneeuwplek": sneeuwplek, "niets": Oud.niets, "zetel": Oud.zetel,
		"karbed": karbed, "boot": boot, "botbord": botbord, "mand": mand, "klok": klok, "tentje": tentje, "sla": sla, "waspaal": waspaal, "was_kleed": Vier.was_kleed, "was_broek": Vier.was_broek,
		"bank": Vier.bank, "mus": N.mus, "plas": plas, "stoeltje": Oud.stoeltje, "hoopje": Oud.hoopje, "hoopje_slaap": Vier.hoopje_slaap, "brilbord": brilbord, "zaalbord": zaalbord, "dier_lijf": Klein.dier_lijf, "dier_kop": Klein.dier_kop,
		"dier_hoed": Klein.dier_hoed, "dier_buik": Klein.dier_buik, "lantaarn": N.lantaarn, "lamppaal": lamppaal, "sporen": sporen, "kopje": kopje, "raamlicht": raamlicht}

static func na() -> bool: return Jaar.nu == "winter" and not Jaar.regels.has("nachtstand")

# ------------------------------------------------------------------ hulp

## Een dier uit de gebakken vellen; `uit` = [x, y, b, h] is het stuk dat je wilt (weg = alles).
static func dier(wie: String, houding: String, r := 0, uit: Array = []) -> Art.Plaat:
	var pl := Oud._dier(wie, houding, r)
	if uit.is_empty(): return pl
	return Art.Plaat.new(pl.img.get_region(Rect2i(uit[0], uit[1], uit[2], uit[3])), pl.dx + int(uit[0]), pl.dy + int(uit[1]))

## Zet een plaat met zijn midden op (x, y), in pixels vanaf het voetpunt.
static func midden(pl: Art.Plaat, x: int, y: int) -> Array: return [Art.Plaat.new(pl.img, 0, 0), x - pl.img.get_width() / 2, y - pl.img.get_height() / 2]

static func spiegel(pl: Art.Plaat) -> Art.Plaat:
	var img: Image = pl.img.duplicate()
	img.flip_x()
	return Art.Plaat.new(img, 1 - pl.dx - img.get_width(), pl.dy)

## Ruimte om een plaat: [x0, y0, b, h] vanaf het voetpunt. Zo past de andere stand in dezelfde rechthoek.
static func ruim(pl: Art.Plaat, k: Array) -> Art.Plaat:
	return Oud.samen([[Art.Plaat.new(Image.create_empty(k[2], k[3], false, Image.FORMAT_RGBA8), k[0], k[1]), 0, 0], [pl, 0, 0]])

## Een deken: de kleur op plek (a, c) in voxels. soort: ruit streep ster stip golf lap.
static func dek(soort: String, rij: Array, a: int, c: int) -> Color:
	match soort:
		"ruit":
			var x := posmod(a, 6) < 2
			var y := posmod(c + 1, 6) < 2
			return rij[3] if x and y else (rij[2] if x or y else rij[1])
		"streep": return WIT[0] if posmod(a, 5) == 0 else (rij[1] if posmod(a, 5) in [1, 4] else rij[2])
		"ster":
			var q := Vector2i(posmod(a + (4 if posmod(floori(c / 5.0), 2) else 0), 8), posmod(c, 5))
			return Palet.GEEL[1] if q == Vector2i(3, 2) else (rij[2] if Ruis.punt(a >> 1, c >> 1, 3) > 0.3 else rij[3])
		"stip": return WIT[0] if posmod(a, 4) == 1 and posmod(c + (2 if posmod(a, 8) > 3 else 0), 4) == 1 else rij[1]
		"golf": return rij[2] if posmod(a + absi(posmod(c, 6) - 3), 5) < 2 else rij[0]
		"lap": return [rij[1], rij[2], Palet.GEEL[1], Palet.ROZE[1], Palet.MINT[1], Palet.BLAUW[1]][posmod(floori(a / 4.0) * 2 + floori(c / 4.0) * 3, 6)]
	return rij[1]

const DEK := {"tinus": ["ruit", Palet.ROOD], "soes": ["stip", Palet.LILA], "wol": ["lap", Palet.ROZE], "tuur": ["ster", Palet.BLAUW], "kluit": ["streep", Palet.HERFST], "brom": ["golf", Palet.MINT]}

# ------------------------------------------------------------------ de bedden

const LANG := 21
## Wie er in het bed ligt: [dier, houding, het stuk (naar rechts), houding rechtop, het stuk rechtop].
const WIE := {
	"tinus": ["wasbeer", "slaaptA", [31, 1, 35, 36], "blijA", [12, 0, 45, 40]],
	"kluit": ["konijn@schatzoeker", "knipper", [15, 0, 34, 38], "juichA", [0, 0, 60, 44]],
	"wolle": ["schaap", "slaaptA", [22, 0, 31, 39], "blijA", [16, 0, 42, 38]],
	"dot": ["schaap@dot", "slaaptA", [22, 0, 33, 40], "blijA", [14, 0, 42, 38]],
	"uil": ["uil@sterrenkijker", "slaaptA", [0, 0, 45, 34], "blij", [0, 0, 45, 36]],
	"beer": ["beer", "slaaptA", [27, 2, 34, 34], "blijA", [6, 0, 52, 48]]}

## Een bed met het hoofd tegen de muur, langs x (`om`: langs z). naam = welke deken; wie = wie erin ligt; b = breed (11 gewoon, 17 dubbel); stand: bult (hij slaapt), op (hij zit rechtop), leeg (opgemaakt), kaal (de deken hangt aan de lijn).
## beeld 1: de bult is een tikje hoger. briefje, kussen: van Tuur. teen: er steekt een teen onder de deken uit; kort: de deken haalt de voeten niet.
static func bed(p := {}) -> Art.Plaat:
	var naam: String = p.get("naam", "tinus")
	var b: int = p.get("b", 11)
	var om: bool = p.get("om", false)
	var stand: String = p.get("stand", "bult")
	if na(): stand = "op" if stand == "op" else ("bult" if p.get("altijd", false) else "kaal")
	var wie: Array = p.get("wie", [])
	if wie.is_empty() and stand in ["bult", "op"]: stand = "leeg"
	var half := b / 2
	var kind := func(v: Array) -> Array: return Vorm.draai(v) if om else v
	# --- het bed: een hoofdbord met een ronde top, een witte matras, een voetbord met een naambordje
	var v: Array = []
	for z in range(-half, half + 1):
		var top := 13 - (2 if absi(z) == half else (1 if absi(z) > half - 3 else 0))
		Vorm.bx(v, 0, 0, z, 1, top, 1, H[3])
		Vorm.bx(v, 0, top, z, 1, 1, 1, H[1])
		if absi(z) == half: Vorm.bx(v, 0, 0, z, 2, 13, 1, H[4])
		Vorm.bx(v, LANG, 0, z, 1, 7, 1, H[3])
		Vorm.bx(v, LANG, 7, z, 1, 1, 1, H[1])
		if absi(z) == half: Vorm.bx(v, LANG, 0, z, 1, 9, 1, H[4])
	Vorm.bx(v, 1, 2, -half, LANG - 1, 2, b, H[3])
	Vorm.bx(v, 1, 4, -half, LANG - 1, 3, b, WIT[0])
	Vorm.verf(v, 1, LANG - 1, 4, 4, half, half, WIT[2])
	for x in range(2, LANG): if posmod(x, 5) == 0: Vorm.verf(v, x, x, 5, 6, half, half, Palet.BLAUW[1])
	var kussens_: Array = [0.0] if b < 14 or wie.size() < 2 and naam != "wol" else [-4.5, 4.5]
	if p.get("kussen", true): for z: float in kussens_: Vorm.ell(v, 4.4, 8.0, z, 3.0, 1.9, 4.2 if kussens_.size() == 1 and b < 14 else 3.8, WIT[0], {"e": 2.8})
	if b > 14 and kussens_.size() == 1 and p.get("kussen", true): Vorm.ell(v, 4.4, 8.0, 0, 3.0, 1.9, 6.4, WIT[0], {"e": 3.0})
	var lijst: Array = [[Art.bak(kind.call(v)), 0, 0]]
	# --- wie erin ligt
	var kant := -1 if om else 1
	for i in wie.size():
		var w: Array = WIE[wie[i]]
		var z: float = 0.0 if wie.size() == 1 else [-4.5, 4.5][i]
		var hx := roundi((4.0 - z) * 2.0) * kant
		var hy := roundi(4.0 + z - 26.0)
		if stand == "bult":
			var pl := dier(w[0], w[1], 0, w[2])
			lijst.append(midden(spiegel(pl) if om else pl, hx + 7 * kant, hy + 5 - (8 if w[0].begins_with("konijn") else 0)))
		elif stand == "op":
			var pl := dier(w[0], w[3], 0, w[4])
			lijst.append(midden(spiegel(pl) if om else pl, hx + (10 if w[0] == "beer" else 7) * kant, hy - (5 if w[0] != "beer" else -4)))
	# --- de deken
	if stand != "kaal":
		var d: Array = DEK[naam]
		var v2: Array = []
		var van := 9 if stand == "bult" else (8 if stand == "op" else 8)
		var tot := LANG - (4 if p.get("kort", false) else 0)
		for x in range(van, tot):
			for z in range(-half, half + 1):
				var bol := 0.0
				if stand != "leeg":
					var t := clampf((x - van + 2.0) / (tot - van + 1.0), 0.0, 1.0)
					var hart := 0.0 if wie.size() < 2 else (4.5 if z > 0 else -4.5)
					var breed := half + 0.6 if wie.size() < 2 else 5.2
					bol = (5.6 if b < 14 or wie.size() > 1 else 7.4) * sqrt(maxf(0.0, 1.0 - pow((z - hart) / breed, 2.0))) * pow(sin(clampf(t * 0.86 + 0.10, 0.0, 1.0) * PI), 0.6)
					bol += int(p.get("beeld", 0)) * 0.9 * (1.0 if bol > 2.4 else 0.0)
				var y := 7 + roundi(bol)
				Vorm.bx(v2, x, y - (2 if bol > 0 else 0), z, 1, 3 if bol > 0 else 1, 1, dek(d[0], d[1], x, z))
				if x < van + 2: Vorm.verf(v2, x, x, y, y, z, z, WIT[0])                 # het laken, omgeslagen
			for q in [half + 1]:                                                        # hij hangt over de rand, met een golfje
				var laag := 3 + int(sin(x * 1.1) > 0.3)
				Vorm.bx(v2, x, laag, q, 1, 8 - laag, 1, WIT[1] if x < van + 2 else dek(d[0], d[1], x, half + 8 - laag))
		if p.get("kort", false) and stand == "bult":
			for q in [[-2.4, 0], [2.4, 1]]:                                             # twee voeten met tenen
				Vorm.ell(v2, tot + 1.4, 9.4, q[0], 1.7, 2.6, 2.0, Color("#A87B5C"), {"e": 2.3})
				for a in [-1, 0, 1]: Vorm.bx(v2, tot + 3, 10 + (1 if a == 0 else 0), roundi(q[0]) + a, 1, 1, 1, Color("#7C5746"))
		lijst.append([Art.bak(kind.call(v2)), 0, 0])
	# --- het naambordje aan het voeteneind
	var bord: Array = []
	Vorm.bx(bord, LANG + 1, 3, -2, 1, 4, 5, WIT[0])
	Vorm.verf(bord, LANG + 1, LANG + 1, 5, 5, -1, 1, d_inkt(naam))
	lijst.append([Art.bak(kind.call(bord)), 0, 0])
	if naam == "kluit" and p.get("vlag", true): lijst.append([_vlagje(int(p.get("beeld", 0))), roundi((0 - half) * 2.0 * -1) * kant, -half - 26 + 2])
	if naam == "tinus": lijst.append([_wekker(int(p.get("beeld", 0)), p.get("rinkel", false)), -9, -20])
	if p.get("brief", false): lijst.append([Teken.vel(["wwwwwww", "wrwwwrw", "wwrrrww", "wsssssw", "wwwwwww"], {"w": WIT[0], "r": Palet.LILA[3], "s": Palet.STEEN[4]}, -3, -4), -8 * 1, 2 - 8])
	if naam == "wol" and stand == "bult": lijst.append([_breidraad(int(p.get("beeld", 0))), 18, -2])
	if naam == "brom" and stand == "bult" and wie.size() == 1:                          # de knuffel Vos naast zijn kop
		lijst.append([Teken.vel(["d...d", "dodod", "ooooo", "okoko", "wokow", ".www."], {"o": Palet.HERFST[3], "d": Palet.HERFST[5], "w": WIT[0], "k": OOG}, -2, -5), 13 * kant, -6])
	return ruim(Oud.samen(lijst), p.get("ruim", [-60, -54, 122, 92]))

static func d_inkt(naam: String) -> Color: return DEK[naam][1][3] if DEK[naam][1].size() > 3 else Palet.STEEN[4]

static func _vlagje(k: int) -> Art.Plaat:
	return Teken.vel([["h.....", "hrr...", "hrrrr.", "hrrrrr", "hrr...", "h.....", "h.....", "h....."], ["h.....", "hrrrr.", "hrrrrr", "hrrr..", "h.....", "h.....", "h.....", "h....."]][k % 2], {"h": H[4], "r": Palet.ROOD[2]}, 0, -7)

static func _wekker(k: int, rinkel: bool) -> Art.Plaat:
	return Teken.vel([".y.y.", "yyyyy", "ywwwy", "ywkky" if k == 0 else "ywkwy", "ywwwy", ".yyy.", "y...y"] if not rinkel else ["y...y", ".yyy.", "yyyyy", "ywkwy", "ywkky", "yyyyy", ".y.y."], {"y": Palet.GEEL[3], "w": WIT[0], "k": OOG}, -2, -6)

## Een rode draad van de een naar de ander, met een lapje in het midden.
static func _breidraad(k: int) -> Art.Plaat:
	return Teken.vel(["r.......r", ".r..n..r.", "..rwrwr..", "..rrwrr..", "..rwrwr..", "...r.r..."] if k == 0 else ["..........", "rr..n..rr", "..rwrwr..", "..rrwrr..", "..rwrwr..", "..r.r...."], {"r": Palet.ROOD[2], "w": Palet.ROZE[0], "n": Palet.GEEL[3]}, -4, -3)

## De kussens van Soes: een stapel, met haar staart eruit. stand: bult, op, leeg. beeld 1: de staart krult om.
static func kussens(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "bult")
	if na(): stand = "leeg" if stand != "op" else "op"
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for q: Array in [[9, 2.2, 0, 7.6, 2.4, 6.4, Palet.LILA[2]], [7.4, 6.2, 0.6, 6.8, 2.4, 5.8, Palet.BLAUW[1]], [10, 9.6, -0.4, 6.2, 2.2, 5.4, Palet.ROZE[1]]]:
		if stand == "leeg" and q[1] > 9 and not na(): q[0] = 9.0
		Vorm.ell(v, q[0], q[1], q[2], q[3], q[4], q[5], q[6], {"e": 3.2, "ymin": 0})
		for a in [-1, 1]: for c in [-1, 1]: Vorm.bx(v, roundi(q[0] + a * (q[3] - 0.4)), roundi(q[1]), roundi(q[2] + c * (q[5] - 0.6)), 1, 1, 1, WIT[0])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if stand == "bult":
		var d: Array = DEK.soes
		lijst.append(midden(dier("poes@dommel", "slaaptA", 0), 20, -14 - k))
		var v2: Array = []
		for x in range(2, 14):
			for z in range(-1, 6):
				var y := 11 + k + roundi(3.4 * sqrt(maxf(0.0, 1.0 - pow((x - 7.5) / 6.5, 2.0))) * (1.0 if z < 3 else 0.6))
				Vorm.bx(v2, x, y - 2, z, 1, 3, 1, dek(d[0], d[1], x, z))
			Vorm.bx(v2, x, 6, 6, 1, 6, 1, dek(d[0], d[1], x, 9))
		lijst.append([Art.bak(v2), 0, 0])
	elif stand == "op": lijst.append(midden(dier("poes@dommel", "juichA", 0), 14, -22))
	return ruim(Oud.samen(lijst), [-22, -58, 64, 74])

## Ebbe slaapt staand, onder een deken als een tent. beeld 0, 1: hij ademt. stand op: de deken op de grond, hij juicht. baan: "stoel" of "ballonnen" in zijn slurf.
static func ebbe(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var stand: String = p.get("stand", "bult")
	if na(): stand = "leeg" if stand != "op" else "op"
	if stand == "leeg":                                   # zijn deken, opgevouwen op een krukje
		var v: Array = []
		for q in [[-5, -4], [4, -4], [-5, 3], [4, 3]]: Vorm.bx(v, q[0], 0, q[1], 1, 6, 1, H[4])
		Vorm.bx(v, -6, 6, -5, 12, 2, 10, H[2])
		for y in 3: for x in range(-5, 5 - y % 2): for z in range(-4, 4): Vorm.bx(v, x, 8 + y, z, 1, 1, 1, WIT[0] if y == 1 else dek("golf", Palet.BLAUW, x, z + y * 3))
		return ruim(Art.bak(v), [-50, -78, 94, 98])
	if stand == "op": return ruim(Oud.samen([[dier("olifant", "blijA", 3), 6, 4]]), [-50, -78, 94, 98])
	var pl := dier("olifant", "knipper", 3)
	var img: Image = pl.img.duplicate()
	var b := img.get_width()
	var h := img.get_height()
	for x in b:                                           # de deken: alles achter zijn kop, met een zoom die golft
		for y in h:
			var c := img.get_pixel(x, y)
			var grens := b * 0.40 + maxf(0.0, (h * 0.34 - y)) * 0.30
			if c.a < 0.5 or x < grens or y < 17 and x < b * 0.62: continue
			if y > h - 9 + roundi(1.4 * sin(x * 0.55)): continue
			var licht := (c.r * 0.3 + c.g * 0.59 + c.b * 0.11) / 0.68
			var kl := dek("golf", Palet.BLAUW, x / 2, y / 2 + x / 4)
			if y > h - 12 + roundi(1.4 * sin(x * 0.55)) or x < grens + 2: kl = WIT[0]
			img.set_pixel(x, y, Color(minf(1.0, kl.r * clampf(licht, 0.55, 1.08)), minf(1.0, kl.g * clampf(licht, 0.55, 1.08)), minf(1.0, kl.b * clampf(licht, 0.62, 1.05)), 1.0))
	var lijst: Array = [[Art.Plaat.new(img, pl.dx, pl.dy + (1 if k == 1 else 0)), 0, 0]]
	if p.get("baan", "") == "stoel": lijst.append([_uit("slaap", "dracht/stoel"), -28, -30 + k])
	if p.get("baan", "") == "ballonnen": lijst.append([_uit("slaap", "dracht/ballonnen#%d" % k), -27, -6 + k])
	return ruim(Oud.samen(lijst), [-50, -78, 94, 98])

## Een plaat uit een vel van het spel.
static func _uit(vel: String, naam: String) -> Art.Plaat:
	var pad := "res://../../spel/beeld/" + vel
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json")).platen[naam]
	var img := Image.new()
	img.load_png_from_buffer(FileAccess.get_file_as_bytes(pad + ".png"))
	img.convert(Image.FORMAT_RGBA8)
	return Art.Plaat.new(img.get_region(Rect2i(q.x, q.y, q.b, q.h)), q.dx, q.dy)

## Waar Vries slaapt: zijn kast, tent of kist (naar de keuze van het kind), met een lichtje en de punt van een gele muts.
static func sneeuwplek(p := {}) -> Art.Plaat:
	var v: Array = []
	var soort: String = p.get("soort", "kast")
	match soort:
		"kast":
			Vorm.bx(v, -5, 0, -3, 10, 15, 6, H[2])
			Vorm.bx(v, -6, 15, -4, 12, 1, 8, H[1])
			Vorm.bx(v, -4, 1, 2, 8, 13, 1, Palet.BLAUW[5])
			Vorm.bx(v, 4, 1, 3, 1, 13, 5, H[3])
			for y in [4, 10]: Vorm.bx(v, 4, y, 7, 1, 1, 1, Palet.GEEL[2])
			Vorm.ell(v, 0, 2, 4, 5.0, 3.4, 3.4, S[0], {"ymin": 0})
		"tent":
			for y in 14:
				var hf := roundi((13 - y) * 0.55) + 1
				for z in range(-6, 6):
					for x in [-hf, hf]: Vorm.bx(v, x, y, z, 1, 1, 1, Palet.BLAUW[2] if posmod(z, 4) < 2 else WIT[0])
				for x in range(-hf + 1, hf): Vorm.bx(v, x, y, 3 if absi(x) < hf - 2 and y < 9 else 5, 1, 1, 1, Palet.BLAUW[5] if absi(x) < hf - 2 and y < 9 else Palet.BLAUW[1])
			Vorm.ell(v, 0, 1, 7, 6.0, 2.4, 3.0, S[0], {"ymin": 0})
		_:
			Vorm.bx(v, -8, 0, -5, 16, 9, 10, H[3])
			for x in [-8, 7]: Vorm.bx(v, x, 0, 5, 1, 9, 1, H[5])
			Vorm.bx(v, -8, 8, -7, 16, 8, 2, H[2])
			Vorm.ell(v, 0, 9, 0, 7.4, 3.0, 4.6, S[0], {"ymin": 8})
	return ruim(Oud.samen([[Art.bak(v), 0, 0], [N.vriesmuts({"beeld": p.get("beeld", 0)}), -6 if soort != "kist" else 0, -9 if soort != "kist" else -20]]), [-26, -44, 52, 64])

# ------------------------------------------------------------------ links voor: de mand en het tentje

const RIET := [Palet.HERFST[1], Palet.HOUT[2], Palet.HOUT[3]]
## Waar hij van droomt, in een wolkje rechts boven zijn kop: het midden op (x, y). Zoals bij wie rondloopt (slaap/platen.gd).
static func _droomt(wat: String, x: int, y: int) -> Array:
	return [[Slaap.belletje(1), x - 17, y + 15], [Slaap.wolk(0, 0), x, y], [Art.Plaat.new(Slaap._droom(wat), -9, -9), x, y]]

## De broodmand van Bol. kant 0 = achterrand, bodem en stokbroden; 1 = de voorrand met een geruite doek. bult: Bol slaapt erin (kant 0); leunt: hij staat er te slapen, ertegenaan.
static func mand(p := {}) -> Art.Plaat:
	var v: Array = []
	var voor: bool = p.get("kant", 0) == 1
	for x in range(-11, 12):
		for z in range(-11, 12):
			var d := Vector2(x, z).length()
			if d > 10.6: continue
			if d < 8.9:
				if not voor: v.append({"x": x, "y": 3, "z": z, "k": Palet.ROOD[1] if (floori(x / 3.0) + floori(z / 3.0)) % 2 == 0 else WIT[0]})
				continue
			if (x + z > 1) != voor: continue
			var a := roundi(atan2(z, x) * 9.0)
			for y in 9:
				var k: Color = RIET[0] if y >= 7 else (RIET[1] if (a + y / 2) % 2 else RIET[2])
				if y == 0 or y == 4: k = H[4]
				v.append({"x": x, "y": y, "z": z, "k": k})
	if voor:
		for a in range(8, 64, 2):
			var h := deg_to_rad(a + 12)
			for r in [9, 10, 11]:
				for y in (range(5 + (a / 6) % 2, 10) if r == 11 else [9]): Vorm.bx(v, cos(h) * r, y, sin(h) * r, 1, 1, 1, Palet.ROOD[1] if (a / 6 + y / 2) % 2 else WIT[0])
		var l1: Array = [[Art.bak(v), 0, 0]]
		if p.get("leunt", false) and not na(): l1 += [[dier("kangoeroe@bakker", "knipper", 0), 30, 10]] + _droomt("brood", 58, -54)
		return ruim(Oud.samen(l1), [-32, -72, 110, 106])
	for q: Array in [[-8, 0, 16, -2.0], [-7, -4, 18, -1.0], [-4, -8, 15, 1.0]]:
		var n: int = q[2]
		for y in range(4, n):
			var t: float = float(y) / float(n)
			var r: float = 2.1 * sqrt(clampf((n + 0.6 - y) / 4.0, 0.12, 1.0))
			var m := v.size()
			Vorm.cil(v, q[0] + q[3] * t * 1.6, y, q[1] - t * 1.5, r, 1, Palet.HERFST[2])
			for i in range(m, v.size()):
				var s := posmod(y + int(v[i]["x"]) - int(v[i]["z"]), 7)
				if s == 0: v[i]["k"] = Palet.PLEISTER[0]
				elif s == 6: v[i]["k"] = Palet.HERFST[3]
				elif s < 3: v[i]["k"] = Palet.HERFST[1]
	Vorm.ell(v, -2, 5, 4, 4.0, 2.4, 4.2, Palet.HERFST[2], {"e": 2.4})
	Vorm.ell(v, -2, 6, 4, 3.2, 2.2, 3.4, Palet.HERFST[1], {"e": 2.4})
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if p.get("bult", false) and not na(): lijst.append(midden(dier("kangoeroe@bakker", "slaaptA", 3), 3, -12 - int(p.get("beeld", 0))))
	if p.get("op", false): lijst.append(midden(dier("kangoeroe@bakker", "blijA", 0, [0, 0, 50, 46]), 4, -26))
	return ruim(Oud.samen(lijst), [-40, -58, 82, 80])

## Zijn koekoeksklok, op een stok aan de rand van de mand. 0 dicht, 1 de slinger, 2 het luikje open, 3 een koekje kijkt eruit.
static func klok(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 1, 24, 1, H[4])
	var kl := {"h": Color("#BC8152"), "H": Color("#9C6845"), "w": WIT[0], "p": Palet.ROZE[2], "k": OOG, "d": Color("#6B4A45"), "o": Palet.HERFST[1], "O": Palet.HERFST[3], "y": Palet.GEEL[3]}
	var luik: Array = [["hhhhh", "hhHhh", "hhHhh"], ["hhhhh", "hhHhh", "hhHhh"], ["ddddd", "ddddd", "ddddd"], ["dooOd", "okoko", "dooOd"]][k]
	var rij: Array = [".......w.......", "......www......", ".....wwHww.....", "....wwhhhww....", "...ww" + luik[0] + "ww...", "..wwh" + luik[1] + "hww..", ".wwhh" + luik[2] + "hhww.", "..Hhhpppppphh..".substr(0, 15), "..Hhpwwkwwph...", "..Hhpwwkwwph...", "..Hhpwwkkwph...", "..Hhpwwwwwph...", "..Hhhppppphh...", "..HHHHHHHHHH..."]
	rij.append("......" + ("y" if k != 1 else ".y") + "........")
	rij.append("....." + ("yyy" if k != 1 else ".yyy") + "......")
	return ruim(Oud.samen([[Art.bak(v), 0, 0], [Teken.vel(rij.map(func(r: String) -> String: return r.substr(0, 15)), kl, -7, -36), 0, -14]]), [-10, -54, 22, 56])

## Het gestreepte tentje van Knol, open naar rechts voor. leeg: een kussen in de opening; bult: Knol ligt half in de opening; leunt: zij staat ertegen te slapen.
static func tentje(p := {}) -> Art.Plaat:
	var v: Array = []
	var r: Array = Palet.ROOD
	const HG := 15
	for y in HG:
		var half := roundi((HG - 1 - y) * 0.60) + 1
		for x in range(-9, 8):
			for z in [-half, half]:
				var c: Color = r[2] if posmod(x + 9, 6) < 4 else WIT[0]
				if y < 2: c = r[3]
				Vorm.bx(v, x, y, z if z > 0 else z - 1, 1, 1, 2, c)
		var gat := half * 0.72
		for z in range(-half + 1, half):
			if absf(z) < gat and y < 11: Vorm.bx(v, 2, y, z, 1, 1, 1, Color("#7A5560") if y > 1 else H[2])
			else: Vorm.bx(v, 6, y, z, 1, 1, 1, r[1] if y > 1 else r[3])
	Vorm.bx(v, -10, HG, -1, 20, 1, 2, H[3])
	Vorm.bx(v, 8, HG, -1, 1, 8, 1, H[3])
	Vorm.ell(v, 8, HG + 8, -1, 1.0, 1.0, 1.0, Palet.GEEL[2])
	for x in range(5, 13): for z in range(-6, 7):                                  # het kleedje, uit de tent getrokken (niet tot onder de leunstoel)
		var rand := x == 12 or absi(z) == 6
		Vorm.bx(v, x, 0, z, 1, 1, 1, r[3] if rand and (x + z) % 2 == 0 else (r[1] if posmod(x, 5) == 0 or posmod(z, 5) == 0 else WIT[0]))
	Vorm.ell(v, 7, 2, 0, 2.6, 2.0, 4.0, Palet.BLAUW[1], {"e": 2.8, "ymin": 0})
	Vorm.bx(v, 9, HG - 4, 8, 1, 7, 6, H[1])                                       # het kaartje aan de stok
	Vorm.bx(v, 9, 0, 11, 1, HG - 3, 1, H[4])
	for q in [[HG, 9, 3], [HG - 2, 9, 4]]: Vorm.verf(v, 9, 9, q[0], q[0], q[1], q[1] + q[2] - 1, H[5])
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if not na():
		if p.get("bult", false): lijst.append([dier("konijn@knol", "slaaptA", 0), 12, 6 - int(p.get("beeld", 0))])
		if p.get("leunt", false): lijst += [[dier("konijn@knol", "knipper", 0), 30, 18]] + _droomt("schaap", 58, -28)
		if p.get("op", false): lijst.append([dier("konijn@knol", "juichA", 0), 20, 12])
	return ruim(Oud.samen(lijst), [-46, -56, 124, 88])

## Een bak sla met een laken erover. 1: een krop kijkt eronderuit.
static func sla(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	Vorm.bx(v, -8, 0, -4, 16, 5, 9, H[3])
	Vorm.verf(v, -8, 7, 2, 2, -4, 4, H[5])
	Vorm.bx(v, -7, 5, -3, 14, 1, 7, Palet.AARDE[4])
	for i in 3:
		var x := -5.0 + i * 5.0
		Vorm.ell(v, x, 7.0 + (1.6 if k == i + 1 else 0.0), 0.4, 2.8, 2.6, 3.0, Palet.LOOF[1], {"ymin": 5})
		for q in [[-2, 1], [2, -1], [0, 3], [1, -3]]: Vorm.bx(v, roundi(x) + q[0], 7, q[1], 1, 2, 1, Palet.LOOF[3])
	if not na(): for x in range(-8, 9): for z in range(-1, 6):
		if k == 0 or absf(x + 5.0 - (k - 1) * 5.0) > 3.0: Vorm.bx(v, x, 9 - (1 if posmod(x, 5) == 0 else 0) if z < 5 else 5, z, 1, 1 if z < 5 else 4, 1, dek("stip", Palet.BLAUW, x, z))
	return v

# ------------------------------------------------------------------ rechts voor: de kar en de boot

## De hoedenkar als bed. kant 0 = binnenkant en verste rand (bult: Flap slaapt erin), 1 = de voorste planken met de deken, de wielen en de bomen.
static func karbed(p := {}) -> Art.Plaat:
	var v := Vier.karbed({"kant": p.get("kant", 0)})
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if p.get("kant", 0) == 0:
		if p.get("bult", false) and not na(): lijst.append([dier("hond@postbode", "slaaptA", 0), -4, -19 - int(p.get("beeld", 0))])
		if p.get("op", false): lijst.append([dier("hond@postbode", "juichA", 0), -2, -12])
		return ruim(Oud.samen(lijst), [-46, -84, 88, 102])
	return Oud.samen(lijst)

static func _bootbreed(x: int) -> float: return 7.4 * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, x + 0.0) / 17.5, 2.6)))
## De boot van Roest op een karretje. De boeg wijst naar rechts voor. kant 0 = verste boord, bodem met een kussen; 1 = het voorste boord, de deken en de wielen. bult: Roest slaapt erin.
static func boot(p := {}) -> Art.Plaat:
	var v: Array = []
	var voor: bool = p.get("kant", 0) == 1
	for x in range(-14, 18):
		var br := roundi(_bootbreed(x))
		for z in range(-br, br + 1):
			var rand := absi(z) == br or x == -14 or absi(z) > roundi(_bootbreed(x + 1))
			var deel := z > 0 or (x > 12)
			if rand:
				if deel != voor: continue
				for y in range(5, 15 + (1 if x > 12 else 0)):
					var k: Color = Palet.ROOD[2] if y >= 14 else (WIT[0] if y in [11, 12] else (Palet.BLAUW[3] if y > 7 else Palet.BLAUW[4]))
					if y == 13: k = H[2]
					Vorm.bx(v, x, y, z, 1, 1, 1, k)
			elif not voor: Vorm.bx(v, x, 6, z, 1, 2, 1, H[2] if posmod(z, 3) else H[3])
	if voor:
		for x in range(1, 11):                                                         # de deken over het boord
			var br := roundi(_bootbreed(x)) + 1
			var laag := 8 + int(posmod(x, 4) == 0)
			Vorm.bx(v, x, laag, br, 1, 16 - laag, 1, dek("streep", Palet.ROOD, x, 0))
			Vorm.bx(v, x, 15, br - 1, 1, 1, 1, dek("streep", Palet.ROOD, x, 0))
		for wx in [-8, 7]:                                                             # wielen met spaken
			for x in range(-4, 5):
				for y in range(-4, 5):
					var d := Vector2(x, y).length()
					if d > 4.4: continue
					Vorm.bx(v, wx + x, y + 4, 6, 1, 1, 2, H[5] if d > 3.3 else (H[1] if d < 1.2 or x == 0 or y == 0 else H[4]))
		Vorm.bx(v, -12, 4, 4, 24, 1, 2, H[3])
		return ruim(Art.bak(v), [-52, -46, 100, 78])
	for wx in [-8, 7]: for x in range(-4, 5): for y in range(-4, 5): if Vector2(x, y).length() < 4.4: Vorm.bx(v, wx + x, y + 4, -7, 1, 1, 2, H[5])
	Vorm.bx(v, -12, 4, -5, 24, 1, 2, H[4])
	Vorm.bx(v, -12, 8, -5, 24, 1, 10, WIT[0])
	if na(): for x in range(-6, 9): for z in range(-6, 7): if absi(z) < roundi(_bootbreed(x)): Vorm.bx(v, x, 9, z, 1, 1, 1, dek("streep", Palet.ROOD, x, z))
	Vorm.ell(v, -9.4, 10, 0, 2.8, 1.9, 4.6, WIT[0], {"e": 2.8})
	var lijst: Array = [[Art.bak(v), 0, 0]]
	if p.get("bult", false) and not na(): lijst.append([dier("vos@schipper", "slaaptA", 0), 2, -18 - int(p.get("beeld", 0))])
	if p.get("op", false): lijst.append([dier("vos@schipper", "juichA", 0), 2, -12])
	return ruim(Oud.samen(lijst), [-46, -88, 96, 112])

## Het bord van Roest, plat op de romp: twee regels streepjes, met een kale plek waar een letter zat, en een krasje ernaast: een poot en een hart. Eronder, voor de boot, een rond hoopje.
## hoed: er ligt een groene hoed op; o: het kind schreef de letter erbij; glans 1, 2.
static func botbord(p := {}) -> Art.Plaat:
	var v: Array = []
	Vorm.bx(v, -14, 6, 9, 14, 11, 1, H[1])
	Vorm.verf(v, -14, -1, 6, 6, 9, 9, H[3])
	Vorm.verf(v, -14, -1, 16, 16, 9, 9, H[0])
	Vorm.verf(v, -14, -1, 11, 11, 9, 9, H[2])
	for q in [[-14, 16], [-1, 16], [-14, 6], [-1, 6]]: Vorm.verf(v, q[0], q[0], q[1], q[1], 9, 9, H[5])
	var img := Image.create_empty(80, 80, false, Image.FORMAT_RGBA8)
	var glans: int = p.get("glans", 0)
	var zet := func(c: int, rij: int, dy: int, k: Color) -> void: img.set_pixel(c + 32, 40 - 3 + (c - 1) / 2 + 28 - rij * 2 + dy - 28 + 0, k)
	for r: Array in [[15, [[2, 5], [9, 4], [21, 4]]], [10, [[2, 9], [13, 6], [21, 4]]]]:
		for w: Array in r[1]:
			for i in int(w[1]):
				var licht := posmod(i * 5 + int(r[0]) * 3 + glans * 4, 11)
				for dy in 3: zet.call(w[0] + i, r[0], dy, Palet.GEEL[0] if licht == 0 and dy < 2 else (Palet.GEEL[3] if licht in [1, 10] else H[5]))
	for i in 5: for dy in 4: zet.call(14 + i, 15, dy, H[0])                         # de kale plek
	if p.get("o", false): for q in [[1, 0], [2, 0], [0, 1], [3, 1], [0, 2], [3, 2], [1, 3], [2, 3]]: zet.call(14 + q[0], 15, q[1], Palet.GROT[4])
	var hoop: Array = []
	for x in range(-6, 7):
		for z in range(-5, 6):
			var d := Vector2(x / 6.0, z / 5.0).length()
			if d > 1.0: continue
			var h := maxi(1, roundi((1.0 - d * d) * 4.8 + Ruis.punt(x, z, 3) - 0.4))
			for y in range(maxi(0, h - 2), h): hoop.append({"x": x, "y": y, "z": z, "k": Palet.AARDE[1 + Ruis.heel(x >> 1, (z >> 1) + y * 3, 5) % 3]})
	var lijst: Array = [[Art.bak(v), 0, 0], [Art.Plaat.new(img, -80, -40), 0, 0], [Teken.vel(["a.a.a", ".aaa.", ".aaa.", ".....", ".a.a.", ".aaa.", "..a.."], {"a": WIT[0]}, 0, 0), -14, 3], [Art.bak(hoop), -24, 15]]
	if p.get("hoed", false): lijst.append([Art.bak(_kijkhoed()), -24, 10])
	return ruim(Oud.samen(lijst), [-54, -40, 60, 72])

static func _kijkhoed() -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 6.2, 1, Palet.NAALD[3])
	Vorm.ell(v, 0, 1, 0, 4.0, 5.6, 4.0, Palet.NAALD[2], {"e": 2.3, "ymin": 1})
	Vorm.cil(v, 0, 1, 0, 4.1, 1, Palet.GEEL[3])
	Vorm.tak(v, Vector3(3, 2, 4), Vector3(9, 4, 4), 0.9, M.KOPER[2])
	Vorm.bx(v, 9, 3, 3, 1, 3, 3, M.KOPER[1])
	Vorm.bx(v, 10, 4, 4, 1, 1, 1, Palet.WATER[1])
	return v

# ------------------------------------------------------------------ midden: de put, de was, het bord

const DAKHOOG := 24
## De put slaapt ook: een deken om zijn muurtje, een plankje erop, de emmer op de rand. beeld 0 stil, 1 de emmer wiebelt, 2 er komt een inktvis met een slaapmuts onder het plankje uit, 3 hij zakt weer.
static func put(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.cil(v, 0, 0, 0, 12.4, 1, Palet.STEEN[2])
	for x in range(-10, 11):
		for z in range(-10, 11):
			var d := Vector2(x, z).length()
			if d > 9.6: continue
			var a := rad_to_deg(Vector2(x, z).angle()) + 360.0
			if d < 7.0:
				Vorm.bx(v, x, 6, z, 1, 1, 1, S[3] if (x + z * 2 + 40) % 9 > 1 else S[0])
				continue
			for y in range(1, 12):
				var laag := (y - 1) / 4
				var voeg := (y - 1) % 4 == 3 or fposmod(a + laag * 17.0, 34.0) < 5.0
				v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[4] if voeg else [Palet.STEEN[2], Palet.ROTS[1], Palet.STEEN[1]][Ruis.heel(int((a + laag * 17.0) / 34.0), laag, 5) % 3]})
			Vorm.bx(v, x, 12, z, 1, 1, 1, Palet.STEEN[0] if int(a) % 36 > 5 else Palet.STEEN[2])
	if not na():                                                                       # zijn deken, een kwartslag om de voorkant
		for g in range(-22, 113, 2):
			var h := deg_to_rad(g)
			for y in range(5 + int(posmod(g, 12) < 6), 14): Vorm.bx(v, roundi(cos(h) * 10.4), y, roundi(sin(h) * 10.4), 1, 1, 1, WIT[0] if y > 11 else dek("ruit", Palet.LILA, g / 5, y))
			for r in [9, 8]: Vorm.bx(v, roundi(cos(h) * r), 13, roundi(sin(h) * r), 1, 1, 1, WIT[0])
	for q in [[-8, -1], [7, -1], [-1, -8], [-1, 7]]: Vorm.bx(v, q[0], 12, q[1], 2, DAKHOOG - 11, 2, H[3])
	Vorm.bx(v, -7, DAKHOOG - 2, -1, 15, 2, 2, H[4])
	for j in 11:
		var r := 11.6 - j * 1.02
		for x in range(-13, 14):
			for z in range(-13, 14):
				var d := Vector2(x, z).length()
				if d > r or d < r - 2.6: continue
				var a := rad_to_deg(Vector2(x, z).angle()) + 360.0 + (j / 2 % 2) * 11.0
				var naad := fposmod(a, 22.0) < 3.0 or (j % 2 == 0 and d > r - 0.6)
				Vorm.bx(v, x, DAKHOOG + j, z, 1, 1, 1, Palet.DAKPAN[3] if naad else Palet.DAKPAN[1 if Ruis.heel(int(a / 22.0), j / 2, 4) % 4 == 0 else 2])
	Vorm.cil(v, 0, DAKHOOG + 11, 0, 1.4, 2, Palet.GEEL[3])
	if k < 2:
		Vorm.bx(v, 0, 18, 0, 1, DAKHOOG - 19, 1, Palet.ZAND[3])
		var s := k
		Vorm.cil(v, s, 13, 0, 3.2, 5, H[2])
		Vorm.cil(v, s, 15, 0, 3.4, 1, Palet.STEEN[3])
	else:                                                                             # de inktvis met zijn muts, ogen dicht
		var y := 13 if k == 2 else 10
		Vorm.ell(v, 3, y + 3, 3, 5.0, 5.4, 5.0, Palet.LILA[2], {"e": 2.4, "ymin": 11})
		for z in [1, 2, 5, 6]: Vorm.verf(v, 7, 8, y + 3, y + 3, z, z, OOG)
		for x in [1, 2, 5, 6]: Vorm.verf(v, x, x, y + 3, y + 3, 7, 8, OOG)
		Vorm.cil(v, 3, y + 7, 3, 4.0, 2, Palet.GEEL[2])
		for j in 5: Vorm.cil(v, 3 - j * 0.6, y + 9 + j / 2, 3 + j * 0.6, 3.2 - j * 0.5, 1, Palet.BLAUW[3])
	return v

## De bevroren plas met de maan: groot, met een brede lichte ijsrand, zodat je hem ook in het donker ziet liggen.
static func plas(p := {}) -> Art.Plaat:
	var diep: bool = p.get("diep", false)
	var pl := N.plas(p.merged({"b": 60, "h": 29}, true))
	var img: Image = pl.img
	var b := img.get_width()
	var h := img.get_height()
	for y in h: for x in b:
		var d := Vector2((x - b / 2.0 + 0.5) / (b / 2.0 - 1), (y - h / 2.0 + 0.5) / (h / 2.0 - 1)).length()
		if img.get_pixel(x, y).a > 0.5 and d > 0.76 and d < 0.93 and (d > 0.80 or (x + y) % 2 == 0): img.set_pixel(x, y, Color("#E9F6FF") if not diep else Color("#C9E3FA"))
	return pl

## Vijf Vliegers op een rij op de rand van het dakje, elk met een papieren hoed, en een bordje. leeg: alleen het bordje.
static func vliegers(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var lijst: Array = [[Teken.vel(["d...........d", "hhhhhhhhhhhhh", "hnsssnssnsnnH", "hnnnnnnnnnnnH", "hnssnsssnssnH", "HHHHHHHHHHHHH"], {"d": H[5], "h": H[4], "H": H[5], "n": H[1], "s": H[5]}, -6, 0), 1, 3]]
	if not (p.get("leeg", false) or na()):
		for q: Array in [[-20, -4, {"kleur": "bruin", "klein": 0, "papier": Palet.GEEL}], [-10, 0, {"kleur": "rood", "klein": 1, "papier": Palet.BLAUW}], [0, 1, {"kleur": "grijs", "klein": 1, "papier": Palet.ROZE}], [9, 0, {"kleur": "grijs", "klein": 2, "papier": Palet.MINT}], [17, -3, {"kleur": "bruin", "klein": 2, "papier": Palet.GEEL}]]:
			var inst: Dictionary = q[2].merged({"hoed": true})
			if (int(q[0]) + k) % 2 == 0: inst["bel"] = 1 + k
			lijst.append([N.mus(inst), q[0], q[1] + (1 if (int(q[0]) / 2 + k) % 2 else 0)])
	return ruim(Oud.samen(lijst), [-30, -22, 58, 32])

const LIJN := [-88, -44, 5.0]       ## van de paal naar het dakje van de put, in pixels
const TOP := -72
## De paal van de waslijn met het touw. De dag erna hangen er de dekens.
static func waspaal(_p := {}) -> Art.Plaat:
	var lijst: Array = [[M.draad(0, TOP, LIJN[0], TOP + LIJN[1], LIJN[2], H[4]), 0, 0], [Art.bak(_paal()), 0, 0]]
	if na():
		var i := 0
		for q: Array in [["brom", 0.70, 25], ["tinus", 0.51, 27], ["kluit", 0.32, 25], ["wol", 0.13, 28]]:
			var t: float = q[1]
			lijst.append([_deken(q[0], 13, q[2]), roundi(LIJN[0] * t), TOP + roundi(LIJN[1] * t + sin(PI * t) * LIJN[2])])
			i += 1
	return ruim(Oud.samen(lijst), [-94, -124, 106, 132])

static func _paal() -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 2, 37, 2, H[3])
	Vorm.spikkel(v, 0, [H[2], H[4]], 0.24, 4)
	Vorm.bx(v, -2, 33, 0, 6, 1, 2, H[4])
	Vorm.bx(v, 0, 37, 0, 2, 1, 2, H[1])
	Vorm.ell(v, 0.5, 0.8, 0.5, 3.6, 2.2, 3.6, S[1], {"ymin": 0})
	return v

static func _deken(naam: String, b: int, h: int) -> Art.Plaat:
	var img := Image.create_empty(b + 2, h + 3, false, Image.FORMAT_RGBA8)
	var d: Array = DEK[naam]
	for x in b + 2:
		for y in h + 2:
			var onder := h + int(sin(x * 0.9) > 0.2)
			if y > onder: continue
			var rand := x == 0 or x == b + 1 or y == onder
			var c := dek(d[0], d[1], x, y + 1)
			if y < 3: c = WIT[0]
			if posmod(x, 5) == 4: c = c.darkened(0.08)
			img.set_pixel(x, y, (d[1][4] as Color) if rand else c)
	return Art.Plaat.new(img, -b / 2 - 1, -1)

## Het bord van de zaal, aan de paal van de waslijn: twee regels en een maantje. 1: het zwaait.
static func zaalbord(p := {}) -> Art.Plaat:
	var pl := Teken.vel(["..d.............d..", ".hhhhhhhhhhhhhhhhh.", "hnnnnnnnnnnnnnnnnnH", "hnsssnssnnnnnnyynnH", "hnnnnnnnnnnnnynnnnH", "hnssnsssnssnnynnnnH", "hnnnnnnnnnnnnnyynnH", "hnsssnsssnsnnnnnnnH", "hnnnnnnnnnnnnnnnnnH", ".HHHHHHHHHHHHHHHHH."],
		{"d": H[5], "h": H[3], "H": H[5], "n": H[0], "s": H[5], "y": Palet.GEEL[3]}, -9, 0)
	return ruim(Art.Plaat.new(pl.img, pl.dx + (1 if p.get("beeld", 0) == 1 else 0), pl.dy), [-11, -1, 22, 12])

## Het bord van Dons, klein, op een poot naast haar stoel; met een kale plek voor een letter en een krasje. glans 1, 2.
static func brilbord(p := {}) -> Art.Plaat:
	var g: int = p.get("glans", 0)
	var rij: Array = [".hhhhhhhhhhhhhhhhhhhh.", "hnnnnnnnnnnnnnnnnnnnnH", "hnsssnssssnssnnnnnnnnH", "hnnnnnnnnnnnnnnnnnnnnH", "hnssnwwwssssnsssnnnnnH", "hnnnnwwwnnnnnnnnnnnnnH", "hnsssssnnnsssssnnnnnnH", "hnnnnnnnnnnnnnnnnnnnnH", ".HHHHHHHHHHHHHHHHHHHH."]
	rij = range(rij.size()).map(func(y: int) -> String:
		var uit := ""
		for x in (rij[y] as String).length(): uit += "y" if rij[y][x] == "s" and posmod(x + y * 3 - g * 5, 11) == 0 else rij[y][x]
		return uit)
	if p.get("r", false):                                                               # het kind schreef de r erbij, met potlood
		rij[3] = rij[3].substr(0, 5) + "kk" + rij[3].substr(7)
		rij[4] = rij[4].substr(0, 5) + "k" + rij[4].substr(6)
		rij[5] = rij[5].substr(0, 5) + "k" + rij[5].substr(6)
	for i in 9: rij.append("..........dd.........." if i != 4 else "..........wd..........")
	rij.append(".......aaAAAaa........")
	rij.append(".....aAAAAAAAAa.......")
	return Teken.vel(rij, {"h": H[3], "H": H[5], "n": H[1], "s": H[5], "y": Palet.GEEL[2], "w": H[0], "d": H[4], "a": Palet.AARDE[1], "A": Palet.AARDE[3], "k": Palet.GROT[4]}, -11, -19)

# ------------------------------------------------------------------ licht en klein goed

## Een paal met een stallantaarn eraan, bij de weg naar huis. nacht: met zijn gloed.
static func lamppaal(p := {}) -> Art.Plaat:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 2, 32, 2, H[4])
	Vorm.bx(v, 0, 32, 0, 2, 1, 2, H[1])
	Vorm.bx(v, 0, 29, 0, 9, 1, 1, H[3])
	var l: Array = []
	for q in N.lantaarn({"klein": true, "aan": p.get("aan", true)}): l.append({"x": q["x"] + 7, "y": q["y"] + 16, "z": q["z"], "k": q["k"]})
	return Art.bak(v + l)

## Platte poten van een gans, in een ring om de bedden heen.
static func sporen(p := {}) -> Art.Plaat:
	var img := Image.create_empty(int(p.get("b", 160)), int(p.get("h", 96)), false, Image.FORMAT_RGBA8)
	if na(): return Art.Plaat.new(img, -img.get_width() / 2, -img.get_height() / 2)
	var m := Vector2(img.get_width(), img.get_height()) / 2.0
	for i in 34:
		var a := TAU * i / 34.0
		var kant := 3.4 if i % 2 else -3.4
		var q := m + Vector2(cos(a) * (m.x - 8.0 + kant), sin(a) * (m.y - 7.0 + kant * 0.6))
		var r := Vector2(-sin(a), cos(a) * 0.6).normalized()
		for s: Array in [[0.0, 0.0], [1.4, 0.0], [2.8, 0.0], [2.4, 1.7], [2.4, -1.7], [3.6, 2.2], [3.6, -2.2], [4.0, 0.0]]:
			var w: Vector2 = q + r * float(s[0]) + Vector2(-r.y, r.x) * float(s[1])
			if Rect2(1, 1, m.x * 2 - 2, m.y * 2 - 2).has_point(w): img.set_pixelv(Vector2i(w), Palet.LILA[4])
	return Art.Plaat.new(img, -img.get_width() / 2, -img.get_height() / 2)

## Een tweede kopje op de rand van de put, met een dampje. 3 beeldjes.
static func kopje(p := {}) -> Art.Plaat:
	var kop: Array = []
	Vorm.cil(kop, 0, 0, 0, 2.2, 1, WIT[1])
	Vorm.cil(kop, 0, 1, 0, 1.4, 3, Palet.MINT[2])
	Vorm.verf(kop, -9, 9, 3, 3, -9, 9, Palet.MINT[0])
	Vorm.bx(kop, 0, 1, 2, 1, 2, 1, Palet.MINT[3])
	return Oud.samen([[Art.bak(kop), 0, 0], [N.damp(int(p.get("beeld", 0)), 11), 0, -8]])

## Het nachtlampje achter het raam van de bakkerij. 0 aan, 1 het flakkert.
static func raamlicht(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for z in 9:
		for y in 11:
			var d := Vector2(z - 4, (y - 4) * 0.9).length() + (0.6 if k else 0.0)
			var c: Color = Palet.LICHT if d < 3.0 else (Palet.LICHT_D if d < 5.2 else Palet.VUUR)
			if na(): c = Palet.BLAUW[0] if posmod(z - y, 7) in [0, 1] else Palet.BLAUW[1]
			elif y == 7 or z == 4: c = WIT[0]
			Vorm.bx(v, 0, y, z - 4, 1, 1, 1, c)
	if not na():
		Vorm.bx(v, 1, 0, -1, 1, 1, 3, H[4])
		Vorm.bx(v, 1, 1, 0, 1, 2, 1, WIT[0])
		Vorm.bx(v, 1, 3, 0, 1, 1, 1, Palet.VUUR)
	return v

# ------------------------------------------------------------------ de gevels

## Een lage gevel met zijn top, naar +z (`om`: naar +x). breed, hoog, top (klok trap tuit), muur, dak, luik, deur: x van de deur of -1, ramen: [[x, y, breed, hoog], ...] met luiken: dicht in de nacht, open de dag erna; krakeling; schoorsteen.
static func gevel(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("breed", 26)
	var h: int = p.get("hoog", 22)
	var muur: Array = p.get("muur", Palet.PLEISTER)
	var dak: Array = p.get("dak", Palet.DAKPAN)
	var luik: Array = p.get("luik", Palet.MINT)
	var vorm: String = p.get("top", "tuit")
	var zaad: int = p.get("zaad", 1)
	var c := (b - 1) / 2.0
	var tops := PackedInt32Array()
	var hoogst := h
	for x in b:
		tops.append(h + Oud._top(vorm, x, b))
		hoogst = maxi(hoogst, tops[x])
	var nok := hoogst - 3
	for z in range(-15, 0):
		for x in b:
			var t := 1.0 - absf(x - c) / (c + 0.5)
			var y := h - 3 + roundi(t * (nok - h + 3))
			Vorm.bx(v, x, y - 2, z, 1, 3, 1, dak[3] if posmod(z, 4) == 0 else dak[1 + Ruis.heel(x / 3, floori(z / 4.0), zaad) % 2])
		Vorm.bx(v, b - 1, 0 if z > -3 else h - 14, z, 1, h - 4 if z > -3 else 10, 1, muur[2])
	for x in b:
		for y in tops[x]:
			var k: Color = muur[1]
			if y < 3: k = Palet.STEEN[3 if (x + zaad) % 6 == 0 or y == 2 else 2]
			elif Ruis.vlek(x + zaad * 40, y, 10.0, zaad) < 0.30: k = muur[1].lerp(muur[2], 0.55)
			v.append({"x": x, "y": y, "z": 0, "k": k})
		var buur := mini(tops[maxi(0, x - 1)], tops[mini(b - 1, x + 1)])
		Vorm.bx(v, x, mini(tops[x] - 2, buur - 1), 1, 1, tops[x] - mini(tops[x] - 2, buur - 1) + 1, 1, WIT[1])
		v.append({"x": x, "y": tops[x], "z": 0, "k": WIT[0]})
	if int(p.get("deur", -1)) >= 0:
		var x: int = p.deur
		Vorm.bx(v, x, 0, 1, 11, 21, 1, WIT[0])
		Vorm.bx(v, x + 1, 0, 1, 9, 19, 1, luik[4])
		for i in range(1, 8): for j in range(2, 17): if not j in [8, 9] and i != 4: Vorm.bx(v, x + 1 + i, j, 1, 1, 1, 1, luik[3])
		Vorm.bx(v, x + 8, 9, 2, 1, 2, 1, Palet.GEEL[2])
		Vorm.bx(v, x - 1, 0, 1, 13, 1, 4, Palet.STEEN[1])
	for r: Array in p.get("ramen", []):
		var x: int = r[0]
		var y: int = r[1]
		Vorm.bx(v, x - 1, y - 1, 1, int(r[2]) + 2, int(r[3]) + 2, 1, WIT[0])
		Vorm.bx(v, x - 1, y - 2, 1, int(r[2]) + 2, 1, 2, WIT[1])
		if na():
			for i in int(r[2]): for j in int(r[3]): if i != int(r[2]) / 2: Vorm.bx(v, x + i, y + j, 1, 1, 1, 1, Palet.BLAUW[0] if posmod(x + i - j, 7) in [0, 1] else Palet.BLAUW[1])
			for x0 in [x - 5, x + int(r[2]) + 1]: Oud._luik(v, x0, y - 1, 4, int(r[3]) + 2, luik)
		else:
			var half: int = int(r[2]) / 2
			Oud._luik(v, x, y, half, r[3], luik)
			Oud._luik(v, x + half, y, int(r[2]) - half, r[3], luik)
			Vorm.bx(v, x + half - 1, y + int(r[3]) / 2, 2, 2, 1, 1, Palet.GEEL[3])
	if hoogst - h > 7:
		for x in b: for y in range(h, hoogst):
			var d := Vector2(x - c, y - h - 3.0).length()
			if d < 2.0: Vorm.bx(v, x, y, 1, 1, 1, 1, Palet.BLAUW[4] if not na() else Palet.BLAUW[1])
			elif d < 3.1: Vorm.bx(v, x, y, 1, 1, 1, 1, WIT[0])
	if p.get("krakeling", false): Oud._plat(v, ["..ooo...ooo..", ".oOOOo.oOOOo.", "oOO.OOoOO.OOo", "oO...OOO...Oo", "oO..OO.OO..Oo", "oOOOO...OOOOo", ".oOO.....OOo.", "..OOO...OOO..", "...oOOOOOo..."], roundi(c) - 6, h - 1, 1, {"o": Palet.GEEL[2], "O": Palet.GEEL[3]})
	if p.get("schoorsteen", false):
		Vorm.bx(v, b - 7, h - 2, -10, 5, 12, 5, Palet.BAKSTEEN[2])
		Vorm.bx(v, b - 8, h + 10, -11, 7, 2, 7, Palet.STEEN[2])
	return Vorm.draai(v) if p.get("om", false) else v
