# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Past elke zin van elke aflevering in beeld, op het smalste scherm (360 breed)? Gemeten met de echte letters: een zin die het
## kind leest hoogstens twee regels (ook met grote letters), een ballon hoogstens drie. In groep 5 (`niveau` in het verhaal) is dat meer, met kleinere letters: REGELS.
## Of het goed Nederlands van dat niveau is kijkt toets_inhoud.mjs na; een zin met een zelfgekozen naam ("{wagon} rijdt.") wordt met elke waarde gemeten; of het verhaal uit te spelen is toets_puzzels.js.

const LeesDing := preload("res://schermen/leesding/leesding.gd")
const BREED := 360.0 - 24.0
## Hoogstens zoveel regels: [een zin van het kind, dezelfde met grote letters, een ballon]. Zelfde getallen als maxRegels in toets_e4.mjs.
const REGELS := {"E4": [2, 2, 3], "B5": [3, 3, 3], "M5": [3, 4, 4], "E5": [3, 4, 4]}

func test_elke_zin_past() -> void:
	var n := {"kind": 0, "dier": 0}
	for a: Dictionary in _lees("res://verhaal/index.json")["afleveringen"]:
		var afl := _lees("res://verhaal/%s/aflevering.json" % a["id"])
		waar(not afl.is_empty(), "%s laadt" % a["id"])
		Stijl.niveau = str(afl.get("niveau", "E4"))
		_loop(afl, afl.get("figuren", {}), n)
		Stijl.niveau = "E4"
	waar(n["kind"] > 50 and n["dier"] > 100, "zinnen gevonden: %s" % [n])

func test_elke_zin_van_een_grapje_past() -> void:
	for map in DirAccess.get_directories_at("res://plekken"):
		if not FileAccess.file_exists("res://plekken/%s/plek.json" % map): continue
		for g: Dictionary in _lees("res://plekken/%s/plek.json" % map).get("grapjes", []):
			if g.has("zin"): _letters(g["zin"], "%s/%s" % [map, g["id"]])

func _lees(pad: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(pad))
	return d if d is Dictionary else {}

## Zoekt alle zinnen in het verhaal: [id, tekst] leest het kind, [id, figuur, gevoel, tekst] zegt een dier.
func _loop(v: Variant, figuren: Dictionary, n: Dictionary) -> void:
	if v is Dictionary:
		for k: String in v:
			if k == "regels" and v.has("soort"): _bord(v)
			if k in ["zin", "regels"]:
				if v[k] is String:                                 # een klikgrapje met een andere zin
					_dier(k, v[k], n)
					continue
				for z: Array in ([v[k]] if k == "zin" else v[k]): if z[1] is String: _kind(z[0], z[1], n)      # `afgeleid` heeft ook een "regels"
			else: _loop(v[k], figuren, n)
	elif v is Array:
		if v.size() == 4 and v.all(func(x: Variant) -> bool: return x is String) and figuren.has(v[1]) and " " in v[3]: _dier(v[0], v[3], n)
		else: for x: Variant in v: _loop(x, figuren, n)

## Een zin met elke naam die erin kan staan.
func _vormen(tekst: String) -> Array[String]:
	var uit: Array[String] = [tekst]
	for naam: String in Dal.namen():
		if not tekst.contains("{" + naam): continue
		var d: Dictionary = Dal.lijst()["waarden"][naam]
		var alle: Array = d.get("uit", [])
		if d.has("delen"):
			alle = [""]
			for deel: Dictionary in d["delen"]:
				var langer := []
				for w: String in alle: for x: String in deel: langer.append((w + "_" + x).trim_prefix("_"))
				alle = langer
		var nieuw: Array[String] = []
		for t in uit: for w: String in alle:
			Dal.dwing = {naam: w}
			nieuw.append(t.replace("{%s}" % naam, Dal.tekst(naam, 99)).replace("{%s.1}" % naam, Dal.tekst(naam + ".1", 99) if d.has("delen") else "").replace("{%s.2}" % naam, Dal.tekst(naam + ".2", 99) if d.has("delen") else ""))
		uit = nieuw
	Dal.dwing = {}
	return uit

func _kind(id: String, tekst: String, n: Dictionary) -> void:
	if tekst.contains("{"):
		for t in _vormen(tekst): _kind(id, t, n)
		return
	n["kind"] += 1
	_letters(tekst, id)
	for i in 2:
		var maat := _maat(i)
		var binnen := BREED - 2.0 * LeesKaart.marge(false).x
		var regels: int = REGELS[Stijl.niveau][i]
		waar(LeesZin.hoogte(tekst, maat, binnen) <= regels * ceilf(Stijl.LEES.get_height(maat)), "%s past op %d regels van %d px: %s" % [id, regels, maat, tekst])

## De letters van een zin van het kind: 0 = gewoon, 1 = grote letters.
func _maat(i: int) -> int:
	return Stijl.MATEN[Stijl.niveau][i] if Stijl.niveau != "E4" else [Stijl.MAAT_KIND, Stijl.MAAT_KIND_GROOT][i]

## Op een bord is het vlak smaller; samen moeten de regels op de hoogste plaat passen, ook met grote letters.
func _bord(d: Dictionary) -> void:
	if d["soort"] == "lied" or not _lees("res://beeld/leesding.json")["vlak"].has(d["soort"] + "#3"): return      # dat krijgt de hele breedte, zonder plaat
	if Stijl.niveau != "E4" and d["soort"] in LeesDing.BLADEREN and not d.get("laag", false):      # het spel verdeelt de regels over bladen; een regel alleen moet er altijd op passen
		for z: Array in d["regels"]: for t in _vormen(z[1]): waar(LeesBord.hoogte_van(d["soort"], "", [t], _maat(1)) < INF, "%s: een regel past op een blad: %s" % [d["titel"], t])
		return
	for i in 2:
		var maat := _maat(i) if Stijl.niveau == "E4" or i == 0 else Stijl.KLEINST      # in groep 5 worden grote letters op zo'n bord kleiner (LeesBord.krimp)
		var hoog := 0.0
		for z: Array in d["regels"]: hoog += LeesZin.hoogte(z[1], maat, LeesBord.tekstbreed(d["soort"]) - 2.0 * LeesKaart.marge(true).x) + 4.0
		waar(hoog <= LeesBord._vlak(d["soort"] + "#3")[3] * LeesBord.PX, "%s past op een bord met letters van %d px: %d hoog" % [d["titel"], maat, hoog])

func _dier(id: String, tekst: String, n: Dictionary) -> void:
	if tekst.contains("{"):
		for t in _vormen(tekst): _dier(id, t, n)
		return
	n["dier"] += 1
	_letters(tekst, id)
	var regels: int = REGELS[Stijl.niveau][2]
	var hoogst := Stijl.LEES.get_multiline_string_size("\n".join("abcd".left(regels).split("")), HORIZONTAL_ALIGNMENT_LEFT, -1, Stijl.maat_dier()).y
	waar(Stijl.LEES.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, BREED - 28.0, Stijl.maat_dier()).y <= hoogst + 0.5, "%s past op %d regels: %s" % [id, regels, tekst])

func _letters(tekst: String, waar_: String) -> void:
	for i in tekst.length(): waar(Stijl.LEES.has_char(tekst.unicode_at(i)), "%s: de letter '%s' bestaat niet in ons lettertype" % [waar_, tekst[i]])
