# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Past elke zin van elke aflevering in beeld, op het smalste scherm (360 breed)? Gemeten met de echte letters: een zin die het
## kind leest hoogstens twee regels (ook met grote letters), een ballon hoogstens drie. Of het goed Nederlands van AVI E4 is
## kijkt toets_inhoud.mjs na; of het verhaal uit te spelen is toets_puzzels.js.

const BREED := 360.0 - 24.0

func test_elke_zin_past() -> void:
	var n := {"kind": 0, "dier": 0}
	for a: Dictionary in _lees("res://verhaal/index.json")["afleveringen"]:
		var afl := _lees("res://verhaal/%s/aflevering.json" % a["id"])
		waar(not afl.is_empty(), "%s laadt" % a["id"])
		_loop(afl, afl.get("figuren", {}), n)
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
				for z: Array in ([v[k]] if k == "zin" else v[k]): if z[1] is String: _kind(z[0], z[1], n)      # `afgeleid` heeft ook een "regels"
			else: _loop(v[k], figuren, n)
	elif v is Array:
		if v.size() == 4 and v.all(func(x: Variant) -> bool: return x is String) and figuren.has(v[1]) and " " in v[3]: _dier(v[0], v[3], n)
		else: for x: Variant in v: _loop(x, figuren, n)

func _kind(id: String, tekst: String, n: Dictionary) -> void:
	n["kind"] += 1
	_letters(tekst, id)
	for maat: int in [Stijl.MAAT_KIND, Stijl.MAAT_KIND_GROOT]:
		var binnen := BREED - 2.0 * LeesKaart.marge(false).x
		waar(LeesZin.hoogte(tekst, maat, binnen) <= 2.0 * ceilf(Stijl.LEES.get_height(maat)), "%s past op twee regels van %d px: %s" % [id, maat, tekst])

## Op een bord is het vlak smaller; samen moeten de regels op de hoogste plaat passen, ook met grote letters.
func _bord(d: Dictionary) -> void:
	if d["soort"] == "lied": return                          # dat krijgt de hele breedte, zonder plaat
	for maat: int in [Stijl.MAAT_KIND, Stijl.MAAT_KIND_GROOT]:
		var hoog := 0.0
		for z: Array in d["regels"]: hoog += LeesZin.hoogte(z[1], maat, LeesBord.tekstbreed(d["soort"]) - 2.0 * LeesKaart.marge(true).x) + 4.0
		waar(hoog <= LeesBord._vlak(d["soort"] + "#3")[3] * LeesBord.PX, "%s past op een bord met letters van %d px: %d hoog" % [d["titel"], maat, hoog])

func _dier(id: String, tekst: String, n: Dictionary) -> void:
	n["dier"] += 1
	_letters(tekst, id)
	var drie := Stijl.LEES.get_multiline_string_size("a\nb\nc", HORIZONTAL_ALIGNMENT_LEFT, -1, Stijl.MAAT_DIER).y
	waar(Stijl.LEES.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, BREED - 28.0, Stijl.MAAT_DIER).y <= drie + 0.5, "%s past op drie regels: %s" % [id, tekst])

func _letters(tekst: String, waar_: String) -> void:
	for i in tekst.length(): waar(Stijl.LEES.has_char(tekst.unicode_at(i)), "%s: de letter '%s' bestaat niet in ons lettertype" % [waar_, tekst[i]])
