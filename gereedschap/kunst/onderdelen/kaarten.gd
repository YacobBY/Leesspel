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
##   stippel ["van-naar", ...]: een weg die pas laat in het verhaal opengaat, als een rij stippen
##   ruim    true: ook de kruin van een boom blijft van de paden af, niet alleen zijn voet
##   koren   [[x, y, rx, ry], ...]: rijpe akkers op het blad, in pixels
##   spoor   [[x, y], ...]: een eigen treinspoor, in pixels
##   lijn    {plek: [van, naar]}: een draad in het plaatje van die plek, van een punt op het plaatje (vanaf het midden) naar een punt op het blad; zet die weg in `via` op false
##   nacht   true: ook hetzelfde vel in de nacht, beeld/kaart_afl<nr>_nacht.png. Het spel pakt dat zolang het licht in het dal (`wereld.tijd` zonder plek) nacht of avond is
##   licht   {plek: straal}: in de nacht ligt er op het blad een rondje lamplicht om die plek
##   blad    plekken met blad in hun plaatje: een boom kleurt mee
##   plaatje {plek: functie}: een ander plaatje dan dat met de naam van de plek (in dit verhaal staat de theepot in het moeras)
##   wissel  {plek: [[als, functie], ...]}: het plaatje dat er staat zodra `als` klopt; de eerste die klopt telt. Het spel kijkt ernaar bij het openen van de kaart
## Staat het script van een verhaal er nog niet (geen enkele plek uit `plek` in `wereld`), dan slaat het bakken dat verhaal over. Met KAART_WERELD=<map> leest het <map>/<verhaal>.json, met daarin {"wereld": {...}}.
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
	"aflevering4": {
		"jaren": ["winter"], "nacht": true, "licht": {"sporenveld": 40, "kristalgang": 26, "sterrenwacht": 24, "koepel": 24, "markt_zaal": 26, "ruine_toneel": 24, "molen_deken": 24, "zonhalte": 30, "wagon": 24},
		"plek": {"kristalgang": [61, 75], "sporenveld": [56, 50], "markt_zaal": [27, 64], "molen_deken": [24, 42], "ruine_toneel": [25, 25], "sterrenwacht": [40, 12], "koepel": [57, 10], "zonhalte": [74, 7]},
		"via": {"kristalgang-sporenveld": [[168, 326], [146, 290]], "sporenveld-markt_zaal": [[128, 274], [104, 298]], "sporenveld-molen_deken": [[122, 226], [96, 222]], "sporenveld-ruine_toneel": [[140, 196], [104, 172], [84, 146]],
			"ruine_toneel-sterrenwacht": [[92, 92]], "sterrenwacht-zonhalte": [[126, 86], [168, 84], [192, 64]], "markt_zaal-wagon": [[52, 336]]},
		"stippel": ["sterrenwacht-zonhalte"],
	},
	"aflevering5": {
		"jaren": ["lente"], "ruim": true,
		"plek": {"markt_papier": [27, 60], "putbodem": [10, 57], "busbuik": [37, 75], "kas_oerwoud": [45, 43], "haven_leeg": [80, 59], "wolk": [62, 73], "wagon": [10, 80]},
		"via": {"busbuik-markt_papier": [[86, 330]], "markt_papier-putbodem": [[50, 296]], "markt_papier-kas_oerwoud": [[94, 262], [108, 232]], "markt_papier-haven_leeg": [[104, 294], [150, 288], [190, 290]],
			"markt_papier-wolk": [[104, 302], [130, 320]], "kas_oerwoud-moeras": [[156, 196], [174, 162], [168, 116]], "haven_leeg-wolk": [[198, 292], [174, 290], [160, 302], [160, 326]], "markt_papier-wagon": [[62, 330], [44, 364]]},
		"plaatje": {"moeras": "moeras_pot"},
		"wissel": {"haven_leeg": [[["of", "kade_klaar", "dag_klaar"], "haven"]], "wolk": [["maan_klaar", "wolk_leeg"], [["of", "wolk_klaar", "dag_klaar"], "wolk_hoog"]]},
	},
	"aflevering6": {
		"jaren": [""], "ruim": true, "koren": [[150, 236, 62, 42], [80, 214, 66, 44], [190, 176, 46, 36]],
		"plek": {"vliegers": [65, 32], "markt_wit": [27, 63], "viersprong": [58, 52.4], "beek": [62, 71], "station_tijd": [53, 89.5], "tunnel": [30, 89.5], "hol": [30, 76], "molen_feest": [23, 42], "wagon": [9, 80]},
		"via": {"vliegers-markt_wit": false, "markt_wit-viersprong": [[104, 300], [132, 276]], "viersprong-molen_feest": [[118, 232], [92, 222]], "viersprong-beek": [[162, 290]], "beek-station_tijd": [[170, 372], [160, 398]],
			"station_tijd-tunnel": [], "tunnel-hol": [], "station_tijd-wagon": [[134, 446], [100, 451], [50, 448], [32, 430]]},
		"stippel": ["beek-station_tijd", "station_tijd-tunnel", "tunnel-hol", "station_tijd-wagon"], "lijn": {"vliegers": [[-2, 16], [80, 281]]},
	},
}

static func bak(uit: String) -> void:
	for verhaal: String in KAARTEN: _een(uit, verhaal, KAARTEN[verhaal])

static func _een(uit: String, verhaal: String, k: Dictionary) -> void:
	var bron := ProjectSettings.globalize_path("res://").path_join("../../spel/verhaal/%s/aflevering.json" % verhaal)
	var klad := "%s/%s.json" % [OS.get_environment("KAART_WERELD"), verhaal]
	if OS.get_environment("KAART_WERELD") != "" and FileAccess.file_exists(klad): bron = klad
	var w: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(bron))["wereld"]
	if not w["plekken"].any(func(id: String) -> bool: return k["plek"].has(id)):
		print("MELDING kaarten: %s overgeslagen, zijn plekken staan nog niet in het script" % verhaal)
		return
	var plek := {}
	Kaart.thuis = str(w.get("thuis", ""))
	Kaart.onder = k.get("onder", {})
	Kaart.los = true
	Kaart.stippel = k.get("stippel", [])
	Kaart.ruim = k.get("ruim", false)
	Kaart.koren = k.get("koren", [])
	Kaart.spoor = k.get("spoor", [])
	Kaart.plekken = {}
	for id: String in w["plekken"] + w["uitstapjes"]: Kaart.plekken[id] = k.get("plek", {}).get(id, Kaart.PLEKKEN.get(id, Kaart.LATER.get(id)))
	for id: String in Kaart.plekken: if Kaart.plekken[id] == null: push_error("kaarten: waar staat %s op de kaart van %s? Zet hem in `plek`" % [id, verhaal])
	Kaart.wegen = w["wegen"].filter(func(q: Array) -> bool: return Kaart.plekken.has(q[0]) and Kaart.plekken.has(q[1]) and not _via(k, q) is bool).map(func(q: Array) -> Array: return [q[0], q[1], _via(k, q)])
	var vol: bool = w.get("dicht", []).any(func(d: Dictionary) -> bool: return d["naar"] == Kaart.thuis)
	var vlakken := Kaart.tikvlakken()
	for id: String in Kaart.plekken:
		plek[id] = Kaart.gegevens(id, plek.size(), vlakken[id])
		for wat: String in ["later", "blad"]: if id in k.get(wat, []): plek[id][wat] = true
		if k.get("wissel", {}).has(id): plek[id]["wissel"] = k["wissel"][id].map(func(q: Array) -> Array: return [q[0], "plek/%s_%s" % [id, q[1]]])
	for i: int in range(k["jaren"].size() - 1, -1, -1):                # het eerste jaargetijde als laatste: daar hoort het json-bestand bij
		Jaar.zet(k["jaren"][i], "", false)
		var platen := Kaart.vel()
		for id: String in Kaart.plekken:
			platen["plek/" + id] = Kaart.met_schaduw(Plekjes.teken(k.get("plaatje", {}).get(id, id)))
			for q: Array in k.get("wissel", {}).get(id, []): platen["plek/%s_%s" % [id, q[1]]] = Kaart.met_schaduw(Plekjes.teken(q[1]))
		for id: String in k.get("lijn", {}): platen["plek/" + id] = Kaart.met_lijn(platen["plek/" + id], id, k["lijn"][id][0], k["lijn"][id][1])
		if vol: platen["plek/%s_vol" % Kaart.thuis] = Kaart.met_schaduw(Plekjes.teken(Kaart.thuis + "_vol"))
		var pad := "%s/kaart_afl%s" % [uit, verhaal.trim_prefix("aflevering")]
		if i == 0: Kaart.bewaar(pad, platen, plek, {"jaren": k["jaren"]})
		else: Kaart.Teken.bewaar(Kaart.Teken.atlas(platen, 512)[0], "%s_%s.png" % [pad, k["jaren"][i]])
		if i == 0 and k.get("nacht", false):
			for n: String in platen: platen[n] = _nacht(platen[n], n, k.get("licht", {}))
			Kaart.Teken.bewaar(Kaart.Teken.atlas(platen, 512)[0], pad + "_nacht.png")
	Kaart.stippel = []
	Kaart.ruim = false
	Kaart.koren = []
	Kaart.spoor = []

## Hetzelfde plaatje in de nacht. Het land wordt nachtblauw, de paden blijven licht en rond elke plek brandt een lampje; de plaatjes zelf blijven bijna zoals ze zijn, zodat een kind ze op een telefoon in de zon ook ziet.
static func _nacht(pl: Kaart.Art.Plaat, naam: String, licht: Dictionary) -> Kaart.Art.Plaat:
	if naam.begins_with("hier") or naam == "gloed": return pl
	var img: Image = pl.img.duplicate()
	var land := naam == "dal"
	var wegen: Array = Kaart.paden() if land else []
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.02 or c in Kaart.Palet.GLOEI: continue
			var m := Vector3(0.86, 0.88, 0.99) if not naam.begins_with("wolk") else Vector3(0.74, 0.80, 0.98)
			if land:
				m = Vector3(0.37, 0.45, 0.74)
				for i: int in wegen.size():
					var smal := "%s-%s" % [Kaart.wegen[i][0], Kaart.wegen[i][1]] in Kaart.stippel and c.r < c.b + 0.12      # tussen de stippen ligt gewoon sneeuw
					if not smal and absf(Kaart._ver_van(Vector2(x + 0.5, y + 0.5), wegen[i], false)) < 3.4: m = Vector3(0.88, 0.86, 0.94)
				for id: String in licht:
					if not Kaart.plekken.has(id): continue
					var d := (Vector2(x, y) - Kaart.midden(id) - Vector2(0, 10)).length() / float(licht[id])
					if d < 1.0: m = m.lerp(Vector3(1.0, 0.93, 0.72), [0.85, 0.66, 0.42, 0.2][mini(3, int(d * 4.0 + (0.5 if (x + y) % 2 else 0.0)))])
			img.set_pixel(x, y, Color(c.r * m.x, c.g * m.y, c.b * m.z, c.a))
	return Kaart.Art.Plaat.new(img, pl.dx, pl.dy)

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
