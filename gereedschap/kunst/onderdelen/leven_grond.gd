# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar kan klein leven zitten: spel/beeld/leven_grond.json, voor spel/schermen/wereld/leven.gd. Per plek:
##   "grond": rijen letters, een letter per vakje van VAK x VAK kunstpixels (linksboven = pixel 0, 0): waar je in dat vakje op kijkt.
##            g gras, b bloemenveld, p pad, m modder, a akker, z zand, n nat zand, w water, i ijs, s sneeuw, t steen, h hout, k kleed, r rails.
##            Een hoofdletter = op een heuvel of een verhoging. "," = daar staat iets los: een beestje kan er achterlangs. "." = van
##            alles wat, een muur, of een plant helemaal vooraan die alles bedekt.
##   "lucht": per kolom van STAP pixels hoe ver de lucht van boven doorloopt. Een ballon of regenboog blijft daarboven, dan gaat hij achter de
##            daken en bomen langs. Weg = er is hier bijna geen lucht te zien.
##   "sneeuw": rijen als bij grond, "s" waar op de winterplaat (spel/jaargetijden/winter/<plek>/achter.png) echt sneeuw ligt: alleen daar komt een afdruk.
## Draai `bak.sh leven_grond` als een plek veranderd is (anderhalve minuut); het leest dezelfde plek.gd als het beeld. Eerst `bak.sh jaar <plek>`, en met KUNST_HIER=ja: de
## winterplaten staan niet op de andere machine.
const Jaar := preload("res://kern/jaargetijde.gd")
const VAK := 9
const STAP := 2
const PLAT := 1                    ## zoveel pixels hoog telt nog als vlak

## textuurfamilie (of familie/soort) -> letter
const SOORT := {
	"gras": "g", "mos": "g", "hooi": "g", "veld": "g", "aarde": "m", "aarde/pad": "p", "aarde/bospad": "p", "aarde/akker": "a", "aarde/kiem": "a",
	"zand": "z", "zand/nat": "n", "zand/vloed": "n", "water": "w", "zee": "w", "water/ijs": "i", "sneeuw": "s", "sneeuw/ijs": "i",
	"steen": "t", "natuursteen": "t", "tegel": "t", "baksteen": "t", "rots": "t", "spoor": "r", "spoor/grind": "t", "planken": "h", "schors": "h", "tapijt": "k",
}
## de eigen texturen van een plek, op naam of <plek>/<naam>; wat hier niet staat wordt "e", en bak.sh meldt het
const EIGEN := {"wolk/gras": "g", "weide": "g", "plaggen": "g", "lavendel": "b", "bloemzee": "b", "klaproos": "b", "meer": "w", "thee": "w", "zand": "z", "sneeuw": "s", "sneeuwtop/pad": "s", "pad": "p",
	"ijs": "i", "dek": "h", "kade": "h", "ringen": "h", "loper": "k", "plein": "t", "kermis/plein": "p", "stoep": "t", "zaal": "t", "perron": "t", "terras": "t", "spoor": "r",
	"hutvloer": "h", "haven_kade/nat": "h", "plas": "w", "keien": "t", "markt_tafel/nat": "t", "blad": "g", "buiten": "t",
	"vloer": "h", "bakkerij/vloer": "t", "post/vloer": "t", "grot/vloer": "t", "putbodem/bodem": "w", "kas_oerwoud/vloer": "g", "kas_oerwoud/land": "m", "tunnel/vloer": "m", "leem": "m", "kleed": "k", "molen_feest/stoppel": "g", "molen_feest/graan": "."}

static func bak(uit: String) -> void:
	var alles := {}
	for id in DirAccess.get_directories_at("res://plekken"):
		if not FileAccess.file_exists("res://plekken/%s/plek.gd" % id): continue
		Jaar.zet("", "")                                         # een plek die alleen in de herfst bestaat zet die zelf aan; de volgende begint weer gewoon
		var p = load("res://plekken/%s/plek.gd" % id).new()
		p.id = id
		p.map = "res://plekken/" + id
		p.bouw()
		if p._kl.is_empty(): continue
		p.maak_af()
		p.naar_voren(p.gegevens().get("vloer", []))
		alles[id] = _plek(p)
		if not p.gegevens().get("binnen", false): alles[id]["sneeuw"] = _sneeuw(_winter(id))
	load("res://kern/bak.gd")._schrijf(uit + "/leven_grond.json", {"vak": VAK, "stap": STAP, "plekken": alles})

static func _letter(s: Dictionary, id: String) -> String:
	var n: String = "%s/%s" % [s.naam, s.soort]
	if s.naam == "eigen": return EIGEN.get(id + "/" + s.soort, EIGEN.get(s.soort, "e"))
	return SOORT.get(n, SOORT.get(s.naam, "e"))

static func _plek(p) -> Dictionary:
	var lucht: Array = []
	for x in range(0, p.b, STAP):
		var y := 0
		while y < p.h and p._laag[y * p.b + x] == p.LUCHT and p._laag[y * p.b + mini(p.b - 1, x + STAP - 1)] == p.LUCHT: y += 1
		lucht.append(y)
	var rijen: Array = []
	var namen := {}
	var los := PackedByteArray()                         # 1 = daar staat een los ding, 2 = daar hangt iets van voor.png overheen
	los.resize(p.b * p.h)
	for d: Dictionary in p.dingen:
		if d.ver: continue
		if not p.platen.has(d.beeld[0]): continue
		var pl = p.platen[d.beeld[0]]
		var van: Vector2i = p.pixel(d.x, d.z, d.y) + Vector2i(pl.dx, pl.dy)
		for y in pl.img.get_height():
			for x in pl.img.get_width():
				var q := van + Vector2i(x, y)
				if q.x >= 0 and q.y >= 0 and q.x < p.b and q.y < p.h and pl.img.get_pixel(x, y).a > 0.5: los[q.y * p.b + q.x] = 1
	if p._voor != null: for q in p.b * p.h: if p._voor.get_pixel(q % p.b, q / p.b).a > 0.5: los[q] = 2
	for vy in p.h / VAK:
		var rij := ""
		for vx in p.b / VAK:
			var tel := {}
			for y in VAK:
				for x in VAK:
					var q: int = (vy * VAK + y) * p.b + vx * VAK + x
					var l := "."
					var c: int = p._cel[q]
					if los[q] == 1: l = ","
					elif los[q] == 0 and p._laag[q] in [p.GROND, p.WATER] and c >= 0 and p._mt[c] >= 0:
						l = _letter(p._stoffen[p._mt[c]], p.id)
						if l == "e": namen[p._stoffen[p._mt[c]].naam + "/" + p._stoffen[p._mt[c]].soort] = true
						if p._hg[c] > PLAT and l != "w": l = l.to_upper()
					tel[l] = int(tel.get(l, 0)) + 1
			var beste := "."
			var vast := 0                                # gras en pad door elkaar is ook gewoon grond
			for l: String in tel: if not l in ".,wW": vast += tel[l]
			for l: String in tel: if tel[l] >= VAK * VAK * 8 / 10 or vast >= VAK * VAK * 8 / 10 and not l in ".,wW" and tel[l] > tel.get(beste, 0) * int(beste != "."): beste = l
			rij += beste
		rijen.append(rij)
	var uit := {"grond": rijen}
	if lucht.count(0) < lucht.size() * 2 / 3 and not p.gegevens().get("binnen", false): uit["lucht"] = lucht
	if not namen.is_empty(): print("MELDING %s: eigen texturen zonder letter: %s" % [p.id, namen.keys()])
	return uit

## Het winterbeeld; een plek die in de winter niet verandert (de sneeuwtop) houdt haar gewone.
static func _winter(id: String) -> Image:
	var spel := ProjectSettings.globalize_path("res://").path_join("../../spel")
	var er = JSON.parse_string(FileAccess.get_file_as_string(spel + "/jaargetijden/index.json"))
	if not er is Dictionary: push_error("leven_grond: spel/jaargetijden is er niet; draai dit hier, niet op een andere machine")
	return Image.load_from_file(spel + ("/jaargetijden/winter/%s/achter.png" if "achter" in er.get("winter", {}).get(id, []) else "/plekken/%s/achter.png") % id)

## Een vakje telt als sneeuw als bijna alles er licht en koel is.
static func _sneeuw(img: Image) -> Array:
	var rijen: Array = []
	for vy in img.get_height() / VAK:
		var rij := ""
		for vx in img.get_width() / VAK:
			var wit := 0
			for y in VAK: for x in VAK:
				var k := img.get_pixel(vx * VAK + x, vy * VAK + y)
				if k.r > 0.74 and k.g > 0.78 and k.b > 0.84 and k.b >= k.r: wit += 1
			rij += "s" if wit > VAK * VAK * 0.72 else "."
		rijen.append(rij)
	return rijen
