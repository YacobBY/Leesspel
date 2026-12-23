# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kaart van een verhaal met eigen plekken: hetzelfde dal, met alleen zijn plekken en zijn wegen. Is hij er, dan gebruikt het spel hem vanzelf (schermen/kaart/kaart.gd).
##   bak.sh kaarten && gereedschap/spel/kaartblad.py
##   beeld/kaart_afl<nr>.json + .png    het blad in het eerste jaargetijde van `jaren`, en elk plaatje los
##   beeld/kaart_afl<nr>_<jaar>.png     hetzelfde vel in een ander jaargetijde
##   beeld/kaart_afl<nr>.blad.png       waar blad zit, voor de kleur van de herfst (kaartblad.py)
## Welke plekken en wegen erop staan, en of er een "Thuis" is, komt uit `wereld` van zijn aflevering.json: verandert daar iets, bak dan opnieuw. Hier staat alleen de rest:
##   jaren   welke jaargetijden het buiten wordt in dit verhaal, het eerste is waar het mee begint
##   plek    {plek: [x, y]}: het midden, in honderdsten van het blad. Een plek die op de gewone kaart staat (PLEKKEN en LATER in kaart.gd) hoeft er niet bij, die ligt al ergens. Wat hier staat maar niet in
##           `wereld` doet niet mee
##   via     {"van-naar": [[x, y], ...]}: de tussenpunten van een weg, in pixels van het blad; false = die weg niet tekenen. Zonder: zoals op de gewone kaart, en anders recht
##   later   plekken die er pas op staan als er een open weg heen is (al het andere hangt er eerst onder een wolkje)
##   onder   {plek: plaatje}: wat er op het blad te zien is als die plek er niet meer is (`"weg": true` in `dicht`)
##   blad    plekken met blad in hun plaatje: een boom kleurt mee
## Het plaatje van een plek is de functie met dezelfde naam in tas/plekjes.gd; van een "Thuis" die eerst dicht is ook nog <plek>_vol.
const Kaart := preload("res://onderdelen/kaart.gd")
const Plekjes := preload("res://tas/plekjes.gd")
const Jaar := preload("res://kern/jaargetijde.gd")

const KAARTEN := {
	"aflevering2": {
		"jaren": ["herfst"],
		"plek": {"boomhut_lijn": [91, 34], "markt_tafel": [27, 63], "haven_kade": [79, 59], "tent": [28, 78], "heg": [54, 88], "station": [15, 91], "loc": [33, 94], "wagon": [9, 77]},
		"via": {"markt_tafel-tent": [], "markt_tafel-haven_kade": [[112, 306], [160, 309], [190, 311], [206, 300]], "markt_tafel-boomhut_lijn": [[112, 306], [150, 306], [178, 274], [196, 228], [222, 190]],
			"tent-station": [[60, 392]], "heg-tent": [[122, 400], [100, 384]], "heg-markt_tafel": [[132, 398], [128, 366], [104, 334]], "station-loc": false, "station-wagon": false},
		"later": ["wagon"], "onder": {"heg": "heg_kaal"}, "blad": ["boomhut_lijn"],
	},
	"aflevering3": {
		"jaren": ["herfst", "winter"],
		"plek": {"kas": [45, 43], "drakentoren": [39, 24], "markt_kamer": [27, 64], "bakkerij_winter": [12, 55], "zolder_helling": [31, 52], "vlokken": [9, 19]},
		"via": {"kas-markt_kamer": [[118, 240], [100, 284]], "markt_kamer-zolder_helling": [[86, 282]],
			"markt_kamer-ruine": [[52, 276], [50, 232], [58, 176]], "markt_kamer-wagon": false},
	},
}

static func bak(uit: String) -> void:
	for verhaal: String in KAARTEN: _een(uit, verhaal, KAARTEN[verhaal])

static func _een(uit: String, verhaal: String, k: Dictionary) -> void:
	var w: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../../spel/verhaal/%s/aflevering.json" % verhaal)))["wereld"]
	var plek := {}
	Kaart.thuis = str(w.get("thuis", ""))
	Kaart.onder = k.get("onder", {})
	Kaart.los = true
	Kaart.plekken = {}
	for id: String in w["plekken"] + w["uitstapjes"]: Kaart.plekken[id] = k.get("plek", {}).get(id, Kaart.PLEKKEN.get(id, Kaart.LATER.get(id)))
	for id: String in Kaart.plekken: if Kaart.plekken[id] == null: push_error("kaarten: waar staat %s op de kaart van %s? Zet hem in `plek`" % [id, verhaal])
	Kaart.wegen = w["wegen"].filter(func(q: Array) -> bool: return Kaart.plekken.has(q[0]) and Kaart.plekken.has(q[1]) and not _via(k, q) is bool).map(func(q: Array) -> Array: return [q[0], q[1], _via(k, q)])
	var vol: bool = w.get("dicht", []).any(func(d: Dictionary) -> bool: return d["naar"] == Kaart.thuis)
	var vlakken := Kaart.tikvlakken()
	for id: String in Kaart.plekken:
		plek[id] = Kaart.gegevens(id, plek.size(), vlakken[id])
		for wat: String in ["later", "blad"]: if id in k.get(wat, []): plek[id][wat] = true
	for i: int in range(k["jaren"].size() - 1, -1, -1):                # het eerste jaargetijde als laatste: daar hoort het json-bestand bij
		Jaar.zet(k["jaren"][i], "", false)
		var platen := Kaart.vel()
		for id: String in Kaart.plekken: platen["plek/" + id] = Kaart.met_schaduw(Plekjes.teken(id))
		if vol: platen["plek/%s_vol" % Kaart.thuis] = Kaart.met_schaduw(Plekjes.teken(Kaart.thuis + "_vol"))
		var pad := "%s/kaart_afl%s" % [uit, verhaal.trim_prefix("aflevering")]
		if i == 0: Kaart.bewaar(pad, platen, plek, {"jaren": k["jaren"]})
		else: Kaart.Teken.bewaar(Kaart.Teken.atlas(platen, 512)[0], "%s_%s.png" % [pad, k["jaren"][i]])

## De tussenpunten van een weg; false = niet tekenen.
static func _via(k: Dictionary, q: Array) -> Variant:
	if k.get("via", {}).has("%s-%s" % q): return k["via"]["%s-%s" % q]
	for o: Array in Kaart.WEGEN:
		if [o[0], o[1]] == q: return o[2]
		if [o[1], o[0]] == q:
			var om: Array = o[2].duplicate()
			om.reverse()
			return om
	return []
