# SPDX-License-Identifier: GPL-3.0-or-later
class_name Dal
extends RefCounted
## Het geheugen van het dal: keuzes die over afleveringen heen blijven. Welke er zijn staat in verhaal/dal.json, en nergens anders.
##   Dal.waarde("kleur")            "roze"; koos het kind niets, dan het gewone geval; "" als je dit pas in een latere aflevering kiest
##   Dal.waarde("wagon")            "stille_sok"; een deel: Dal.waarde("wagon.2") = "sok"
##   Dal.zet("wagon.2", "sok")      false = die naam of waarde bestaat niet (dan verandert er niets)
##   Dal.vul("{wagon} rijdt.")      "De Stille Sok rijdt."   {wagon.2} = "Sok"   {kleur#} = de waarde zelf, voor de naam van een plaat
##   Dal.bladzij("aflevering2")     de zinnen van die bladzij, met de keuzes erin: [{id, tekst}]
## Lezen gaat in deze volgorde: `dwing` (een proef), het klad (dit verhaal speelt het kind opnieuw), het boek, het gewone geval. Onzin telt niet.
## Aan het eind van een verhaal:  if Dal.verschil().is_empty(): Dal.rond_af()   anders het blad `blijft`, en dan Dal.rond_af("oud" of "nieuw").

const PAD := "res://verhaal/dal.json"
const NOTEN := "lmh"
const NOTEN_LANG := 5

static var dwing := {}                                   ## ?dal=kleur:roze,wagon:stille_sok (alleen in een proef)
static var _lijst := {}

## Alles uit dal.json: "waarden", "erbij", "bladen", "regels", "stenen", "letters", "laatste", "kleedpraat", "dingen" (wat een tik op iets dat blijft doet: van aflevering `van` af, behalve waar een aflevering het zelf zegt).
static func lijst() -> Dictionary:
	if _lijst.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string(PAD)) if FileAccess.file_exists(PAD) else null
		_lijst = d if d is Dictionary else {"waarden": {}}
	return _lijst

static func namen() -> Array: return lijst()["waarden"].keys()

# ------------------------------------------------------------------ lezen

## `tot`: alsof deze aflevering loopt (een nummer); 0 = die nu loopt, en zonder verhaal telt alles.
static func waarde(naam: String, tot := 0) -> String:
	var d := _van(naam)
	if d.is_empty() or int(d["van"]) > (tot if tot > 0 else nummer()): return ""
	var delen := _gelezen(naam, d)
	return delen[_nr(naam)] if naam.contains(".") else "_".join(delen)

## Koos het kind dit echt (of een deel ervan)?
static func gekozen(naam: String) -> bool:
	var d := _van(naam)
	if d.is_empty() or int(d["van"]) > nummer(): return false
	for laag in _lagen(naam):
		var w := _knip(laag, d)
		for i in w.size(): if (not naam.contains(".") or i == _nr(naam)) and _geldig(d, i, w[i]): return true
	return false

## Zoals het in een zin staat: "De Stille Sok", "Soes", "goud".
static func tekst(naam: String, tot := 0) -> String:
	var w := waarde(naam, tot)
	var d := _van(naam)
	if w == "" or not d.has("delen"): return str(d.get("tekst", {}).get(w, w))
	if naam.contains("."): return str(d["delen"][_nr(naam)][w])
	var delen := w.split("_")
	var uit := str(d.get("tekst", " ".join(range(1, delen.size() + 1).map(func(i: int) -> String: return "{%d}" % i))))
	for i in delen.size(): uit = uit.replace("{%d}" % (i + 1), str(d["delen"][i][delen[i]]))
	return uit

static func vul(zin: String, tot := 0) -> String:
	var i := zin.find("{")
	while i >= 0:
		var j := zin.find("}", i)
		if j < 0: break
		var naam := zin.substr(i + 1, j - i - 1)
		var w := waarde(naam.trim_suffix("#"), tot) if naam.ends_with("#") else tekst(naam, tot)
		zin = zin.substr(0, i) + w + zin.substr(j + 1)
		i = zin.find("{", i + w.length())
	return zin

## Hetzelfde voor alle tekst in een lijst of rijtje; wat erin ging blijft zoals het was.
static func vul_alles(x: Variant, tot := 0) -> Variant:
	if x is String: return vul(x, tot) if x.contains("{") else x
	if x is Array: return x.map(func(y: Variant) -> Variant: return vul_alles(y, tot))
	if x is Dictionary:
		var uit := {}
		for k in x: uit[k] = vul_alles(x[k], tot)
		return uit
	return x

## De zinnen van een bladzij in het plakboek: [{id, tekst}], met wat het kind koos of anders het gewone geval. [] = daar is geen bladzij van.
static func bladzij(aflevering: String) -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	for b: Dictionary in lijst().get("bladen", []): if b["afl"] == aflevering: _regels(b["zinnen"], _nummer_van(aflevering), uit)
	return uit

## De allerlaatste bladzij ("laatste"): de borden van het jaar. [] zolang dat verhaal niet uit is.
static func laatste() -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	var l: Dictionary = lijst().get("laatste", {})
	if not l.is_empty() and is_er(l): _regels(l["zinnen"], _nummer_van(l["afl"]), uit)
	return uit

## Staat dit ({"afl", "vlag"?}) al in het plakboek? Als dat verhaal uit is, of als het nu loopt en die vlag er al is.
static func is_er(r: Dictionary) -> bool:
	return not Staat.klaar_met(r["afl"]).is_empty() or Staat.verhaal.get("aflevering", "") == r["afl"] and r.has("vlag") and Staat.heeft(r["vlag"])

static func _regels(l: Array, tot: int, uit: Array[Dictionary]) -> void:
	for z: Variant in l:
		if z is Array: uit.append({"id": z[0], "tekst": vul(z[1], tot)})
		else: _regels(z.get(waarde(str(z["per"]).trim_prefix("dal."), tot), z.get("anders", [])), tot, uit)

# ------------------------------------------------------------------ schrijven

## "wagon" in een keer, of een deel: "wagon.2". Speelt het kind deze aflevering voor het eerst, dan staat het meteen in het boek; anders in het klad.
static func zet(naam: String, w: String) -> bool:
	var d := _van(naam)
	if d.is_empty(): return false
	var delen := _knip(w, d)
	if naam.contains("."):
		var nieuw := w
		delen = _knip(_eerste(naam), d)
		delen[_nr(naam)] = nieuw
	for i in delen.size():
		if (not naam.contains(".") or i == _nr(naam)) and not _geldig(d, i, delen[i]):
			push_warning("Dal: %s kent de waarde '%s' niet" % [naam, w])
			return false
	naam = naam.get_slice(".", 0)
	dwing.erase(naam)
	var doel := _rij(Staat.verhaal, "dal") if bool(Staat.verhaal.get("opnieuw", false)) else _rij(Staat.boek, "dal")
	doel[naam] = "_".join(delen)
	_bewaar()
	return true

## Wat er door opnieuw spelen anders zou worden, om aan het kind te vragen: [{naam, oud, nieuw}], als tekst.
static func verschil() -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	var klad := _rij(Staat.verhaal, "dal")
	for naam: String in klad:
		if _van(naam).is_empty() or _van(naam).get("opnieuw", "") == "laatste": continue
		var nieuw := tekst(naam, 99)
		Staat.verhaal["dal"] = {}
		var oud := tekst(naam, 99)
		Staat.verhaal["dal"] = klad
		if oud != nieuw: uit.append({"naam": naam, "oud": oud, "nieuw": nieuw})
	return uit

## Ziet het kind op de bladzij van dit verhaal dat het anders ging? Zo niet, dan valt er niets te kiezen en telt de laatste keer.
static func anders_op_de_bladzij(afl: String) -> bool:
	if verschil().any(func(v: Dictionary) -> bool: return v["naam"] == "vlok"): return true      # die staat er getekend
	var klad := _rij(Staat.verhaal, "dal")
	var nieuw := str(bladzij(afl))
	Staat.verhaal["dal"] = {}
	var oud := str(bladzij(afl))
	Staat.verhaal["dal"] = klad
	return oud != nieuw

## Vlaggen die naast een dalwaarde staan (een puzzel mag niet naar het dal kijken): blijft het oude, dan gaan ze mee terug.
const VLAGGEN := {"bord5": "regel_", "sneeuw": "kies_"}

## Het verhaal is uit: het klad gaat in het boek, of weg. Wat "de laatste keer telt" is gaat er altijd in.
static func rond_af(blijft := "nieuw") -> void:
	var klad := _rij(Staat.verhaal, "dal")
	for naam: String in klad:
		var d := _van(naam)
		if not d.is_empty() and (blijft != "oud" or d.get("opnieuw", "") == "laatste"): _rij(Staat.boek, "dal")[naam] = "_".join(_gelezen(naam, d))
	Staat.verhaal["dal"] = {}
	Staat.verhaal["opnieuw"] = false
	if blijft == "oud":
		for naam: String in VLAGGEN:
			if klad.has(naam): for w: String in _van(naam)["uit"]: Staat.zet(VLAGGEN[naam] + w, w == waarde(naam))
	_een_blad()
	_bewaar()

## Aan de vliegerstaart hangt een blad, in de kleur die in het boek staat.
static func _een_blad() -> void:
	if not Staat.boek.get("staart") is Array or not gekozen("kleur"): return
	var staart: Array = Staat.boek["staart"]
	var plek := -1
	for i in staart.size(): if plek < 0 and str(staart[i]).begins_with("blad_"): plek = i
	if plek < 0: return
	staart[plek] = "blad_" + waarde("kleur")
	for i in range(staart.size() - 1, plek, -1): if str(staart[i]).begins_with("blad_"): staart.remove_at(i)

## Een opslag van voor het geheugen aanvullen; loopt bij elk laden, en als aflevering 1 net uit is (`vers`: die loting telt, ook als er al een stond).
static func neem_over(s: Node, vers := false) -> void:
	var k: Dictionary = s.klaar_met("aflevering1")
	for dier in [s.verhaal.get("speler"), k.get("speler")]:      # je dier: dat van het verhaal dat nu loopt gaat voor dat van de vorige keer
		if str(s.boek.get("speler", "")) == "" and dier is String and dier != "": s.boek["speler"] = dier
	if not k.is_empty():
		var dal: Dictionary = s.boek["dal"] if s.boek.get("dal") is Dictionary else {}
		var laatste: Dictionary = k["laatste"] if k.get("laatste") is Dictionary else {}
		var dader := str(laatste.get("dader", k.get("dader", "")))
		if (vers or not dal.has("dader")) and _geldig(_van("dader"), 0, dader): dal["dader"] = dader
		# lid van de Vliegers: wie de kant van de hut speelde kwam zeker bij Tjilp; anders weet het lopende verhaal het nog
		if laatste.get("bos", "") == "hut" or s.verhaal.get("aflevering", "") == "aflevering1" and s.heeft("zag:tjilp.hallo"): dal["lid"] = "ja"
		if not dal.is_empty(): s.boek["dal"] = dal
	if bool(s.verhaal.get("klaar", false)) and not s.verhaal.get("dal", {}).is_empty() and s == Staat:      # de pagina ging dicht bij de vraag
		Bladzij.rond_af(str(s.verhaal.get("aflevering", "")), "oud")
		rond_af("oud")

# ------------------------------------------------------------------ van binnen

## Het nummer van het verhaal dat loopt; zonder verhaal 99: dan telt alles wat er is.
static func nummer() -> int:
	return _nummer_van(str(Staat.verhaal.get("aflevering", "")))

static func _nummer_van(id: String) -> int:
	if id == "": return 99
	for a: Dictionary in Aflevering.lijst(true): if a["id"] == id: return int(a["nummer"])
	return 99

static func _van(naam: String) -> Dictionary:
	var d: Dictionary = lijst()["waarden"].get(naam.get_slice(".", 0), {})
	if d.is_empty() or naam.contains(".") and (not d.has("delen") or _nr(naam) < 0 or _nr(naam) >= d["delen"].size()):
		push_error("Dal: '%s' staat niet in dal.json" % naam)
		return {}
	return d

static func _nr(naam: String) -> int: return naam.get_slice(".", 1).to_int() - 1

static func _knip(w: String, d: Dictionary) -> PackedStringArray:
	if not d.has("delen"): return PackedStringArray([w])
	var uit := w.split("_")
	uit.resize(d["delen"].size())
	return uit

static func _geldig(d: Dictionary, i: int, w: String) -> bool:
	if d.has("delen"): return d["delen"][i].has(w)
	if d.get("vorm", "") == "noten": return w.length() == NOTEN_LANG and w.lstrip(NOTEN) == ""
	return d["uit"].has(w)

## Wat er over deze naam staat, van wat het eerst telt tot het laatst; zonder het gewone geval.
static func _lagen(naam: String) -> Array[String]:
	var uit: Array[String] = []
	naam = naam.get_slice(".", 0)
	for bron: Variant in [dwing, Staat.verhaal.get("dal"), Staat.boek.get("dal")]:
		if bron is Dictionary and bron.get(naam) is String: uit.append(bron[naam])
	return uit

static func _eerste(naam: String) -> String:
	var l := _lagen(naam)
	return l[0] if not l.is_empty() else ""

static func _gelezen(naam: String, d: Dictionary) -> PackedStringArray:
	var uit := _knip(str(d["gewoon"]), d)
	var lagen := _lagen(naam)
	for i in uit.size():
		for laag in lagen:
			var w := _knip(laag, d)[i]
			if not _geldig(d, i, w): continue
			uit[i] = w
			break
	return uit

static func _rij(waar: Dictionary, naam: String) -> Dictionary:
	if not waar.get(naam) is Dictionary: waar[naam] = {}
	return waar[naam]

static func _bewaar() -> void:
	Staat.verhaal = Staat.verhaal                        # alleen een toewijzing bewaart
