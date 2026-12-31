# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Voor grote mensen: wat er gelezen is en de instellingen. Geen toets: geen score, geen percentage, en nooit een woord dat het oor
## niet hoorde. Alleen woorden die het kind ZELF liet voorzeggen staan er, als leuk om samen te lezen.
##   begin({})   klaar({})
## Knoppen: dicht, praat_dier, praat_stem, geluid, dierengeluiden, achtergrond, muziek, grote_letters, microfoon_opnieuw, wis (twee keer tikken; de tweede keer heet hij wis_ja),
## liever_tikken (helemaal onderaan, en alleen als Oor.tikken_mag aan staat: het spel is voorlezen) en die van het vak Spellen (schermen/spellen/voor_ouder.gd). klaar({"speel": true}): daar is een ander spel gekozen, en dat gaat nu verder.

const DAGNAAM := ["zo", "ma", "di", "wo", "do", "vr", "za"]
const LANG_GENOEG := 300                ## woorden, voor het tempo iets zegt
const SCHAKELS := [["geluid", "Geluid", true], ["dierengeluiden", "Dierengeluiden", true], ["achtergrond", "Achtergrondgeluid", true], ["muziek", "Muziek", true],
		 ["grote_letters", "Grote letters", false]]
const MAAT := 16
## Wie een dier opnam en vraagt om genoemd te worden (gereedschap/geluid/opname/HERKOMST.md, onderaan de tabel).
const OPNAMES := "18hiltc, arundasstp, be-steele, Benchill, blimp66, CGEffex, ConnorM94, dobroide, InspectorJ, Kyster, Piink_Aces, rubekolo, soundbytez, SquaredGlasses, tberger2168"
const VakSpellen := preload("res://schermen/spellen/voor_ouder.gd")
## Als app op het toestel: hoe dat gaat verschilt per browser (zie hoeThuis in web/brug.js). Staat het er al, of kan het hier niet, dan staat het vak er niet.
const THUIS := {"chromium": "Zet het spel als app op dit toestel. Het opent dan in zijn eigen venster, en het toestel gooit het niet zomaar weg.",
	"menu": "Zet het spel als app op dit toestel: kies in het menu van de browser \"App installeren\" of \"Toevoegen aan startscherm\". Het opent dan in zijn eigen venster.",
	"ios": "Zet het spel op het beginscherm: tik op het deel-knopje en kies \"Zet op beginscherm\". Anders kan een iPhone of iPad het na een paar weken wissen.",
	"firefox": "Zet het spel op het beginscherm: open het menu met de drie puntjes en kies \"Toevoegen aan startscherm\"."}

var _kolom := VBoxContainer.new()
var _wis: Button
var _mic_tekst: Label
var _praat_tekst: Label
var _thuis: VBoxContainer               ## het vak "Als app op dit toestel"; pas te zien als de pagina zegt hoe het hier kan

func begin(_gegevens: Dictionary) -> void:
	if OS.has_feature("web") and Pakket.alle.is_empty(): Pakket.vraag_kas()      # welke stemmen er zijn, voor stem_uitleg()
	var fond := ColorRect.new()
	fond.color = Stijl.ROOM
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	Boek.fond(self, fond)
	var v := veilig()
	var kop := Label.new()
	kop.text = "Voor grote mensen"
	kop.theme_type_variation = "Kop"
	kop.add_theme_font_size_override("font_size", 24)
	kop.position = Vector2(_zij(), v.position.y + 14.0)
	add_child(kop)
	var dicht := Button.new()
	dicht.name = "dicht"
	dicht.text = "Klaar"
	dicht.theme_type_variation = "Zacht"
	dicht.size = Vector2(84.0, 48.0)
	dicht.position = Vector2(size.x - _zij() - 84.0, v.position.y + 8.0)
	dicht.pressed.connect(func() -> void:
		Geluid.speel("tik")
		terug())
	add_child(dicht)
	var rol := ScrollContainer.new()
	rol.position = Vector2(0.0, v.position.y + 64.0)
	rol.size = Vector2(size.x, v.end.y - rol.position.y)
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rol.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(rol)
	var marge := MarginContainer.new()
	marge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	marge.mouse_filter = Control.MOUSE_FILTER_PASS
	for k: String in ["left", "right"]: marge.add_theme_constant_override("margin_" + k, int(_zij()))
	marge.add_theme_constant_override("margin_bottom", 28)
	rol.add_child(marge)
	_kolom.add_theme_constant_override("separation", 12)
	_kolom.mouse_filter = Control.MOUSE_FILTER_PASS
	marge.add_child(_kolom)
	_vul()

## Op een tablet staat alles in een kolom in het midden: anders worden de regels te lang.
func _zij() -> float: return maxf(16.0, roundf((size.x - 520.0) * 0.5))

func _vul() -> void:
	var o := overzicht(Staat.boek)
	var a := _vak("Wat er gelezen is" if str(Staat.wie.get("naam", "")) == "" else "Wat %s las" % Staat.wie["naam"])
	if o["ooit"] == 0:
		_tekst(a, "Nog niets. Lees samen het begin van het verhaal; daarna staat hier hoeveel er hardop gelezen is.")
	else:
		var staven := _Staven.new()
		staven.dagen = o["week"]
		a.add_child(staven)
		for r: String in o["regels"]: _tekst(a, r)
		if o["tempo"].size() >= 2:
			var lijn := _Lijn.new()
			lijn.punten = o["tempo"]
			_tekst(a, "Woorden per minuut, per week. Alleen om je kind met zichzelf te vergelijken:")
			a.add_child(lijn)
	var geoefend := Oefening.regels()
	if not geoefend.is_empty():
		var q := _vak("Wat er geoefend is")
		for r: String in geoefend: _tekst(q, r)
		_tekst(q, "Dit is geen toets. Het spel kiest hiermee wat er de volgende keer komt.")
	var w := _vak("Wat is dit voor spel?")
	_tekst(w, "Verhalen om hardop voor te lezen, voor kinderen van eind groep 4 en groep 5, en iedereen die dat ongeveer leest.")
	var hoger := voor_wie(Hoofd.verhalen())
	if hoger != "": _tekst(w, hoger)
	_tekst(w, "Een verhaal duurt ongeveer een half uur tot een uur. Stoppen mag altijd: het spel bewaart vanzelf en gaat verder waar je was.")
	_vak("Spellen").add_child(VakSpellen.new(self))
	_thuis = _vak("Als app op dit toestel")
	_thuis.get_parent().hide()
	if not Brug.bericht.is_connected(_op_bericht): Brug.bericht.connect(_op_bericht)
	Brug.stuur("thuis")
	var e := _vak("Instellingen")
	_praten(e)
	for s: Array in SCHAKELS: _schakel(e, s[0], s[1], s[2])
	var f := _vak("De microfoon")
	_tekst(f, "Je kind leest hardop voor, en het spel luistert mee.")
	_mic_tekst = _tekst(f, mic_uitleg())
	_tekst(f, "Hoort het spel je kind niet goed? Een stille kamer helpt, en het toestel op een armlengte. Na twee keer gaat het verhaal vanzelf door." + (" Hoort het spel helemaal niets, dan helpt de knop Klaar." if Oor.tikken_mag else " Hoort het helemaal niets, dan wacht het verhaal tot de microfoon het weer doet."))
	_tekst(f, "Is een woord moeilijk? Een tik op het woord en het spel spelt het, letter voor letter.")
	_knop(f, "microfoon_opnieuw", "Vraag het opnieuw", _mic_opnieuw)
	if not o["woorden"].is_empty():
		var b := _vak("Leuk om samen te lezen")
		_tekst(b, "Deze woorden liet je kind zelf voorzeggen: %s." % ", ".join(o["woorden"]))
	var c := _vak("Praat er eens over")
	_tekst(c, o["vraag"])
	var d := _vak("Goed om te weten")
	_tekst(d, "Dit is geen toets. Het spel volgt waar je kind is; het beoordeelt niet hoe goed het leest.")
	_tekst(d, "Er wordt geen opname bewaard. Het geluid blijft op dit toestel.")
	if Hoofd.verhalen().size() > 1:
		_tekst(d, "Een volgend verhaal komt van internet als je kind het kiest (2 tot 7 MB). Daarna werkt het ook zonder.")
	if Pakket.vol: _tekst(d, "Dit toestel is bijna vol. Het volgende verhaal past er niet op en moet elke keer opnieuw van internet komen.")
	var g := _vak("Opnieuw beginnen")
	_tekst(g, "Wist in dit spel het verhaal, de lintjes en wat hierboven staat. De naam en de instellingen blijven, en andere spellen ook. Bij \"Spellen\" ligt er dan nog een kopie, tot je die ook weggooit.")
	_wis = _knop(g, "wis", "Wis dit spel", _tik_wis)
	if Oor.tikken_mag:
		var t := _vak("Als voorlezen niet kan")
		_tekst(t, "Dit spel is gemaakt om hardop voor te lezen. Kan dat echt niet, dan leest je kind de zinnen zelf en tikt het ze aan. Dat blijft zo tot je het hier weer uitzet.")
		_schakel(t, "liever_tikken", "Liever tikken dan voorlezen", false)
	_tekst(_kolom, "%s %s. Vrije software onder de GPL, versie 3 of later. Letters: Andika en Nunito (OFL). Spraakherkenning: tinyasr (GPL). Dierengeluiden: echte dieren, opgenomen door %s (CC BY 3.0, bewerkt) en anderen (CC0 en publiek domein). De hele lijst: licenties/Dierengeluiden.txt. De gewone stem en de losse woorden: VoxCPM2 (Apache-2.0), door een computer."
		% [ProjectSettings.get_setting("application/config/name"), ProjectSettings.get_setting("application/config/version"), OPNAMES])

# ------------------------------------------------------------------ wat er staat (los te proeven)

## Uit Staat.boek: {"ooit": zinnen, "week": [{dag, zinnen, vandaag}] x 7, "regels", "woorden", "tempo": [per week], "vraag"}.
static func overzicht(boek: Dictionary, vandaag := Time.get_date_string_from_system()) -> Dictionary:
	var dagen: Dictionary = boek.get("dagen", {})
	var nu := Time.get_unix_time_from_datetime_string(vandaag + "T12:00:00")
	var week: Array[Dictionary] = []
	var in_week := {"gelezen": 0, "s": 0}
	for i in range(6, -1, -1):
		var datum := Time.get_date_string_from_unix_time(nu - i * 86400)
		var d: Dictionary = dagen.get(datum, {})
		week.append({"dag": DAGNAAM[int(Time.get_datetime_dict_from_unix_time(nu - i * 86400)["weekday"])], "zinnen": int(d.get("gelezen", 0)), "vandaag": i == 0})
		for k: String in in_week: in_week[k] += int(d.get(k, 0))
	var som := {"gelezen": 0, "getikt": 0, "vanzelf": 0, "hulp": 0, "s": 0}
	for d: Dictionary in dagen.values(): for k: String in som: som[k] += int(d.get(k, 0))
	var dag_nu: Dictionary = dagen.get(vandaag, {})
	var regels: Array[String] = ["Vandaag hardop gelezen: %s." % _zoveel(int(dag_nu.get("gelezen", 0)), int(dag_nu.get("s", 0))),
		"De laatste zeven dagen: %s." % _zoveel(in_week["gelezen"], in_week["s"])]
	if som["getikt"] > 0: regels.append("Zelf gelezen en aangetikt: %s." % _zinnen(som["getikt"]))
	if som["hulp"] > 0: regels.append("Zelf om hulp bij een woord gevraagd: %d keer." % som["hulp"])
	var klaar: Dictionary = boek.get("klaar", {})
	for a: Dictionary in Aflevering.lijst():
		var keer := int(klaar.get(a["id"], {}).get("keer", 0))
		if keer > 0: regels.append("\"%s\" is %d keer uitgespeeld." % [a["titel"], keer])
	var hulp: Dictionary = boek.get("hulpwoorden", {})
	var woorden: Array = hulp.keys()
	woorden.sort_custom(func(a: String, b: String) -> bool: return int(hulp[a]) > int(hulp[b]) if int(hulp[a]) != int(hulp[b]) else a < b)
	return {"ooit": som["gelezen"] + som["getikt"] + som["vanzelf"], "week": week, "regels": regels, "woorden": woorden.slice(0, 8), "tempo": _tempo(dagen),
		"vraag": _vraag_over(klaar, som["gelezen"] + som["getikt"] > 0)}

## Over het verhaal waar het kind in zit, en anders over het laatste dat uit is: [halverwege, als het uit is].
const VRAGEN := {"aflevering1": ["Vraag eens waarom de molen stilstaat.", "Vraag eens wie de wind liet slapen, en waarom."],
	"aflevering2": ["Vraag eens waarom er uit elke zin een woord valt.", "Vraag eens hoe de grote hoorn weer beter werd."],
	"aflevering3": ["Vraag eens waarom het binnen sneeuwt en buiten niet.", "Vraag eens hoe de sneeuw weer buiten kwam."],
	"aflevering4": ["Vraag eens waarom de zon niet opkomt.", "Vraag eens hoe het dal de zon weer wakker kreeg."],
	"aflevering5": ["Vraag eens waarom er post uit de lucht valt.", "Vraag eens hoe het dal weer regen kreeg."],
	"aflevering6": ["Vraag eens wat er met alle woorden gebeurd is.", "Vraag eens wie Stoer is, en wat hij met de letters deed."]}
static func _vraag_over(klaar: Dictionary, las: bool) -> String:
	var nu := str(Staat.verhaal.get("aflevering", ""))
	if las and VRAGEN.has(nu) and Staat.bezig(): return VRAGEN[nu][1 if Staat.is_uit() else 0]
	var uit := klaar.keys().filter(func(id: String) -> bool: return VRAGEN.has(id) and int(klaar[id].get("keer", 0)) > 0)
	uit.sort()
	return VRAGEN[uit[-1]][1] if not uit.is_empty() else VRAGEN["aflevering1"][0] if las else "Vraag straks eens wat Komma allemaal in zijn tas bewaart."

static func _zinnen(n: int) -> String:
	return "1 zin" if n == 1 else "%d zinnen" % n

static func _zoveel(zinnen: int, s: int) -> String:
	if zinnen == 0: return "nog niets"
	return _zinnen(zinnen) + (", samen %d minuten voorlezen" % roundi(s / 60.0) if s >= 90 else ", ongeveer een minuut voorlezen" if s >= 30 else "")

## Woorden per minuut per week, oud naar nieuw. Leeg zolang er nog te weinig gelezen is om iets te zeggen.
static func _tempo(dagen: Dictionary) -> Array[int]:
	var per := {}
	for datum: String in dagen:
		var d: Dictionary = dagen[datum]
		if int(d.get("woorden", 0)) <= 0 or int(d.get("s", 0)) <= 0: continue
		var w := int(Time.get_unix_time_from_datetime_string(datum + "T12:00:00") / 604800.0 + 3.0 / 7.0)      # weken beginnen op maandag
		var q: Array = per.get_or_add(w, [0, 0])
		q[0] += int(d["woorden"])
		q[1] += int(d["s"])
	var uit: Array[int] = []
	var weken: Array = per.keys()
	weken.sort()
	for w: int in weken: if per[w][0] >= LANG_GENOEG: uit.append(roundi(per[w][0] * 60.0 / per[w][1]))
	return uit.slice(-10)

static func mic_uitleg() -> String:
	if Oor.liever_tikken(): return "Het spel luistert nu niet; alles gaat met tikken. Hieronder kan het weer aan."
	if Oor.mic_nee == "geweigerd" or Oor.nu == "geen" and Oor.reden == "microfoon":
		return "De browser geeft de microfoon niet. Tik op het slotje naast het adres, zet de microfoon aan, en tik dan hieronder."
	if Oor.nu == "geen" and not Oor.tikken_mag: return "Luisteren lukt nu niet. Het verhaal wacht, en het spel probeert het zelf steeds opnieuw. Blijft het zo, probeer dan Chrome."
	if Oor.nu == "geen": return "Luisteren lukt nu niet. Tot het weer gaat tikt je kind de zinnen aan; bij elk verhaal probeert het spel het opnieuw."
	return "Het spel luistert alleen als er een zin om voor te lezen in beeld is. Een halve minuut na de laatste zin gaat de microfoon vanzelf uit."

## De pagina zegt of het spel als app op dit toestel kan, en hoe. Alleen in Chromium kan het met een knop; anders staat er hoe het in het menu gaat.
func _op_bericht(soort: String, b: Dictionary) -> void:
	if soort != "thuis" or not is_instance_valid(_thuis): return
	for k in _thuis.get_children().slice(1):
		_thuis.remove_child(k)
		k.queue_free()
	var hoe := str(b.get("hoe", ""))
	var kan := hoe == "chromium" and bool(b.get("kan", false))
	_thuis.get_parent().visible = hoe in THUIS
	if not hoe in THUIS: return
	_tekst(_thuis, THUIS[hoe if kan or hoe != "chromium" else "menu"])
	if kan: _knop(_thuis, "zet_thuis", "Zet op dit toestel", func() -> void: Brug.stuur("zet_thuis"))

func _exit_tree() -> void:
	if Brug.bericht.is_connected(_op_bericht): Brug.bericht.disconnect(_op_bericht)

# ------------------------------------------------------------------ onderdelen

func _vak(titel: String) -> VBoxContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	_kolom.add_child(p)
	var k := VBoxContainer.new()
	k.add_theme_constant_override("separation", 8)
	k.mouse_filter = Control.MOUSE_FILTER_PASS
	p.add_child(k)
	var l := Label.new()
	l.text = titel
	l.theme_type_variation = "Kop"
	l.add_theme_font_size_override("font_size", 18)
	k.add_child(l)
	return k

func _tekst(waar: Control, tekst: String) -> Label:
	var l := Label.new()
	l.text = tekst
	l.theme_type_variation = "Klein"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 290.0
	waar.add_child(l)
	return l

func _knop(waar: Control, id: String, tekst: String, doe: Callable) -> Button:
	var b := Button.new()
	b.name = id
	b.text = tekst
	b.theme_type_variation = "Zacht"
	b.add_theme_font_size_override("font_size", MAAT)
	b.custom_minimum_size.y = 48.0
	b.mouse_filter = Control.MOUSE_FILTER_PASS          # anders kun je niet schuiven als je vinger op een knop begint
	b.pressed.connect(func() -> void:
		Geluid.speel("tik")
		doe.call())
	waar.add_child(b)
	return b

## Dierentaal of een gewone stem. Wie kiest hoort meteen hoe het klinkt.
func _praten(waar: Control) -> void:
	_tekst(waar, "Hoe praten de dieren?")
	var rij := HBoxContainer.new()
	rij.add_theme_constant_override("separation", 8)
	rij.mouse_filter = Control.MOUSE_FILTER_PASS
	waar.add_child(rij)
	for k: Array in [["praat_dier", "Dierentaal", false], ["praat_stem", "Gewone stem", true]]:
		_knop(rij, k[0], k[1], _kies_stem.bind(k[2])).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_praat_tekst = _tekst(waar, "")
	_toon_stem()

func _kies_stem(gewoon: bool) -> void:
	if gewoon != Geluid.gewone_stem(): Staat.stel_in("gewone_stem", gewoon)
	_toon_stem()
	var is_er := gewoon and await Stemmen.hallo()
	if gewoon != Geluid.gewone_stem(): return                      # intussen koos iemand de andere
	if not is_er: Geluid.dier("komma", "blij", 8)
	if gewoon and not is_er and is_inside_tree(): _praat_tekst.text = "De stemmen zijn er nog niet: ze komen van internet, en dat lukt nu niet. Tot dan praten de dieren in dierentaal."

func _toon_stem() -> void:
	var gewoon := Geluid.gewone_stem()
	_toon_keus(_kolom.find_child("praat_dier", true, false), not gewoon)
	_toon_keus(_kolom.find_child("praat_stem", true, false), gewoon)
	_praat_tekst.text = stem_uitleg(Pakket.alle, Hoofd.verhalen().map(func(a: Dictionary) -> String: return a["id"])) if gewoon \
		else "Je hoort wie er praat en hoe hij zich voelt. Wat hij zegt leest je kind zelf."

## De verhalen worden langzaam moeilijker. Alleen wat er te spelen is staat erbij; "" = er is nog niets van groep 5.
const MOMENT := {4: "begin groep 5", 5: "midden groep 5", 6: "eind groep 5"}
static func voor_wie(verhalen: Array) -> String:
	var hoger: Array = verhalen.map(func(a: Dictionary) -> int: return int(a.get("nummer", 0))).filter(func(n: int) -> bool: return MOMENT.has(n))
	hoger.sort()
	if hoger.is_empty(): return ""
	var rij := hoger.map(func(n: int) -> String: return ("%d is voor %s" if n == hoger[0] else "%d voor %s") % [n, MOMENT[n]])
	return "De verhalen worden langzaam moeilijker. Verhaal 1 tot en met 3 zijn voor eind groep 4, verhaal %s. Je kind mag met elk verhaal beginnen." % ", ".join(rij)

## In welke verhalen de gewone stem klinkt: die waar een pakket met opnames van is (`alle`: elk pakket van deze uitgave).
static func stem_uitleg(alle: Array, verhalen: Array) -> String:
	var n := maxi(1, verhalen.filter(func(v: String) -> bool: return alle.any(func(p: String) -> bool: return p.begins_with(Stemmen.SOORT + v + "-"))).size())
	var waar_ := "Dat kan in elk verhaal." if n >= verhalen.size() \
		else "Dat kan nu alleen in %s; in de andere klinkt dierentaal." % ("het eerste verhaal" if n == 1 else "de eerste %s verhalen" % ["twee", "drie", "vier", "vijf"][mini(n, 5) - 2])
	return "Je kind hoort ook wat de dieren zeggen. %s De stemmen komen van internet, zo'n 10 MB per verhaal; daarna werken ze ook zonder." % waar_

func _toon_keus(b: Button, gekozen: bool) -> void:
	b.theme_type_variation = "" if gekozen else "Zacht"

func _schakel(waar: Control, id: String, tekst: String, anders: bool) -> void:
	var rij := HBoxContainer.new()
	rij.mouse_filter = Control.MOUSE_FILTER_PASS
	waar.add_child(rij)
	var l := _tekst(rij, tekst)
	l.custom_minimum_size.x = 200.0
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if id == "dierengeluiden": anders = bool(Staat.instelling("stemmen", anders))        # zo heette de schakelaar eerst
	var b := _knop(rij, id, "", func() -> void: Staat.stel_in(id, not bool(Staat.instelling(id, anders))))
	b.pressed.connect(func() -> void:
		_toon_schakel(b, bool(Staat.instelling(id, anders)))
		_mic_tekst.text = mic_uitleg())
	b.custom_minimum_size.x = 84.0
	_toon_schakel(b, bool(Staat.instelling(id, anders)))

func _toon_schakel(b: Button, aan: bool) -> void:
	b.text = "aan" if aan else "uit"
	_toon_keus(b, aan)

func _mic_opnieuw() -> void:
	Staat.stel_in("liever_tikken", false)
	Staat.stel_in("mic_gevraagd", false)
	Oor.mag = false
	Oor.probeer()
	if Oor.tikken_mag: _toon_schakel(_kolom.find_child("liever_tikken", true, false), false)
	_mic_tekst.text = "Goed. Voor het verhaal weer begint vraagt Komma het nog eens."

func _tik_wis() -> void:
	if not NogEens.mag(_wis, "wis_ja", "Zeker weten? Tik nog eens.", Stijl.LET_OP): return
	Spellen.naar_bak()
	Spellen.wis_bijlagen()
	Staat.wis_alles()
	Hoofd.nu.stop_verhaal()
	Hoofd.nu.ga("titel")

func terug() -> bool:
	klaar.emit({})
	return true

func stand() -> Dictionary:
	var t: Array[String] = []
	for l: Label in _kolom.find_children("*", "Label", true, false): t.append(l.text)
	return {"tekst": " ".join(t)}

## Zinnen per dag, de laatste zeven dagen.
class _Staven extends Control:
	var dagen: Array = []
	func _init() -> void:
		custom_minimum_size = Vector2(280.0, 104.0)
		mouse_filter = Control.MOUSE_FILTER_PASS
	func _draw() -> void:
		var meest := 1
		for d: Dictionary in dagen: meest = maxi(meest, d["zinnen"])
		var stap := size.x / maxf(1.0, dagen.size())
		var letter := Stijl.LEES
		for i in dagen.size():
			var d: Dictionary = dagen[i]
			var x := i * stap
			var h := roundf(60.0 * d["zinnen"] / meest / PixelVak.PX) * PixelVak.PX
			var breed := minf(26.0, stap - 8.0)
			var r := Rect2(x + (stap - breed) * 0.5, 82.0 - h, breed, h)
			if h > 0.0:
				draw_rect(r, Stijl.RAND)
				draw_rect(r.grow_individual(-2.0, -2.0, -2.0, 0.0), Stijl.PAARS if d["vandaag"] else Stijl.GROEN)
				draw_string(letter, Vector2(x, r.position.y - 4.0), str(d["zinnen"]), HORIZONTAL_ALIGNMENT_CENTER, stap, 14, Stijl.INKT)
			draw_string(letter, Vector2(x, 100.0), d["dag"], HORIZONTAL_ALIGNMENT_CENTER, stap, 14, Stijl.INKT)
		draw_rect(Rect2(0.0, 82.0, size.x, 2.0), Stijl.RAND)

## Tempo over de weken, zonder norm of doel erbij.
class _Lijn extends Control:
	var punten: Array = []
	func _init() -> void:
		custom_minimum_size = Vector2(280.0, 84.0)
		mouse_filter = Control.MOUSE_FILTER_PASS
	func _draw() -> void:
		var laag: int = punten.min()
		var hoog: int = maxi(punten.max(), laag + 10)
		var p := PackedVector2Array()
		for i in punten.size():
			p.append(Vector2(18.0 + (size.x - 36.0) * i / maxf(1.0, punten.size() - 1), 66.0 - 38.0 * (punten[i] - laag) / float(hoog - laag)))
		draw_polyline(p, Stijl.RAND, 2.0)
		for i in p.size():
			draw_rect(Rect2(p[i] - Vector2(4, 4), Vector2(8, 8)), Stijl.RAND)
			draw_rect(Rect2(p[i] - Vector2(2, 2), Vector2(4, 4)), Stijl.PAARS)
			if i in [0, p.size() - 1]: draw_string(Stijl.LEES, p[i] + Vector2(-20.0, -9.0), str(punten[i]), HORIZONTAL_ALIGNMENT_CENTER, 40.0, 14, Stijl.INKT)
