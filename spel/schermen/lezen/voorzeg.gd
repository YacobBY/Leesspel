# SPDX-License-Identifier: GPL-3.0-or-later
class_name Voorzeg
extends PanelContainer
## Hulp bij een woord: het woord staat groot in stukjes boven de zin (vlie-ger-feest) en de stukjes lichten een voor een op.
## Klinkt met Geluid.woord(zin-id, nr) als dat er is, anders met de stem "woord/<woord>", anders met een Nederlandse stem van de
## telefoon zelf. Is er niets van dat alles, dan helpen de stukjes nog steeds.

const PER_STUK := 0.32
const BLIJFT := 1.3
const KLANKEN: Array[String] = ["aai", "ooi", "oei", "eeu", "ieu", "aa", "ee", "oo", "uu", "ie", "oe", "eu", "ui", "ei", "ij", "ou", "au", "a", "e", "i", "o", "u", "y",
	"é", "è", "ë", "ï", "ö", "ü"]
## Hiermee mag een stukje beginnen als er meer medeklinkers op een rij staan.
const BEGIN: Array[String] = ["schr", "spr", "str", "spl", "sch", "bl", "br", "dr", "dw", "fl", "fr", "gl", "gr", "kl", "kn", "kr", "kw", "pl", "pr", "sl", "sm", "sn", "sp",
	"st", "sj", "tj", "tr", "tw", "vl", "vr", "wr", "zw", "ch", "th", "ph"]

## "Vlieger," -> "vlieger"
static func kaal(woord: String) -> String:
	var uit := ""
	for t in woord.to_lower():
		if t.to_upper() != t.to_lower(): uit += t
	return uit

## In stukjes, met de leestekens eraf. Geen woordenboek: een vaste regel die voor gewone woorden klopt.
static func stukjes(woord: String) -> PackedStringArray:
	var schoon := woord
	while schoon != "" and kaal(schoon[0]) == "": schoon = schoon.substr(1)
	while schoon != "" and kaal(schoon[-1]) == "": schoon = schoon.left(-1)
	var l := schoon.to_lower()
	var klank := []                       # [begin, eind] van elke klinkergroep
	var i := 0
	while i < l.length():
		var n := 1
		for k in KLANKEN:
			if l.substr(i, k.length()) == k:
				klank.append([i, i + k.length()])
				n = k.length()
				break
		i += n
	var uit := PackedStringArray()
	var van := 0
	for j in maxi(klank.size() - 1, 0):
		var a: int = klank[j][1]
		var b: int = klank[j + 1][0]
		var midden := l.substr(a, b - a)
		var knip := b
		if midden.length() == 1 or midden in ["ch", "sj", "th", "ph"]: knip = a
		elif midden.length() > 1:
			knip = b - 1
			for s in BEGIN:
				if midden.length() > s.length() and midden.ends_with(s) and s.length() > b - knip: knip = b - s.length()
		uit.append(schoon.substr(van, knip - van))
		van = knip
	uit.append(schoon.substr(van))
	return uit

## Zet het woord boven `vlak` (in het scherm) en ruimt zichzelf op.
static func toon(ouder: Control, woord: String, vlak: Rect2, zin_id := "", nr := 0) -> Voorzeg:
	var v := Voorzeg.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_stylebox_override("panel", PixelVak.maak(Stijl.PAPIER, Stijl.RAND, Vector2(14, 6), 3))
	var rij := HBoxContainer.new()
	rij.add_theme_constant_override("separation", 0)
	rij.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(rij)
	var delen: Array[Label] = []
	var st := stukjes(woord)
	for i in st.size():
		var l := Label.new()
		l.text = st[i]
		l.add_theme_font_size_override("font_size", 34)
		if i > 0:
			var punt := Label.new()
			punt.text = "·"
			punt.add_theme_font_size_override("font_size", 34)
			punt.add_theme_color_override("font_color", Color(Stijl.RAND, 0.6))
			rij.add_child(punt)
		rij.add_child(l)
		delen.append(l)
	ouder.add_child(v)
	v.reset_size()
	var m := v.get_combined_minimum_size()
	v.position = Vector2(clampf(vlak.get_center().x - m.x * 0.5, 6.0, maxf(6.0, ouder.size.x - m.x - 6.0)), maxf(6.0, vlak.position.y - m.y - 8.0))
	klink(kaal(woord), zin_id, nr)
	v._speel(delen)
	return v

## Terwijl het oor luistert is het spel stil; wie dit roept zet het oor dus eerst even uit.
static func klink(w: String, zin_id: String, nr: int) -> void:
	if zin_id != "" and Geluid.woord(zin_id, nr): return
	if not Geluid.stem("woord/" + w): Brug.stuur("zeg", {"tekst": w})

func _speel(delen: Array[Label]) -> void:
	for l in delen:
		l.add_theme_color_override("font_color", Stijl.GELEZEN)
		await get_tree().create_timer(PER_STUK).timeout
	await get_tree().create_timer(BLIJFT).timeout
	queue_free()
