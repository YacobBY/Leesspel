# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Het plakboek, op het tabje `jaar` van het boekje: een bladzij per verhaal, en daarna wat Komma bijhoudt: zijn regels, de vijf stenen, de losse letters
## en de beestjes: een per plek, in kleur zodra het kind daar een grapje vond (plaat `<plek>#0` en `#1` in beeld/plakboek_beestjes). Achterin, als het jaar om is:
## de borden (ui/slotblad.gd). En waar de slee uitkwam: acht vakjes, van wat een speelvorm meldde (Staat.vondst).
## Alles staat in verhaal/dal.json. Hangt in de bladzijde van boekje.gd. Knoppen: blad_terug, blad_verder, lees_blad, letter1 tot letter5.

signal voorlezen(zinnen: Array)

const PX := PixelVak.PX
const KRABBEL := "Hier waren wij nog niet."

static var _laatst := ""              ## waar het boek de vorige keer openlag
static var _bij := ""                 ## en in welk verhaal dat was
var _bladen: Array[Dictionary] = []   ## {"soort": "blad" | "regels" | "stenen" | "letters" | "slee" | "beestjes" | "laatste", "afl"?}
var _nr := 0
var _inhoud := Control.new()
var _bladzij: Bladzij
var _letters: Array[String] = []
var _vast := -1                       ## de letter die het kind vastheeft
var _zin := Label.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inhoud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_inhoud)
	_inhoud.size = size
	_bladen = bladen()
	var hier := str(Staat.verhaal.get("aflevering", ""))
	if hier != _bij: _laatst = ""
	_bij = hier
	for i in _bladen.size(): if str(_bladen[i]) == _laatst: _nr = i
	if _laatst == "":                 # de eerste keer in dit verhaal: zijn eigen bladzij, of de laatste die er is
		for i in _bladen.size(): if _bladen[i].get("klaar", false): _nr = i
		for i in _bladen.size(): if _bladen[i].get("klaar", false) and _bladen[i]["afl"] == hier: _nr = i
	for q: Array in [["blad_terug", -1], ["blad_verder", 1]]:
		var k := Button.new()
		k.name = q[0]
		k.theme_type_variation = "Rond"
		k.size = Vector2(48, 48)
		k.position = Vector2(0.0 if q[1] < 0 else 56.0, size.y + 4.0)
		PixelIcoon.op(k, "vorige" if q[1] < 0 else "verder")
		k.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		k.pressed.connect(func() -> void:
			Geluid.speel("blad")
			_nr = posmod(_nr + int(q[1]), _bladen.size())
			_vul())
		k.visible = _bladen.size() > 1
		add_child(k)
	_vul()

## Wat er in het boek zit. Een verhaal dat het kind oversloeg heeft een lege bladzij, tot het laatste dat het wel speelde.
static func bladen() -> Array[Dictionary]:
	var uit: Array[Dictionary] = []
	var klaar := func(id: String) -> bool: return not Staat.klaar_met(id).is_empty()
	var alle := Hoofd.verhalen()
	var tot := 0
	for a in alle: if klaar.call(a["id"]): tot = maxi(tot, int(a["nummer"]))
	for a in alle: if int(a["nummer"]) <= tot and not Dal.bladzij(a["id"]).is_empty(): uit.append({"soort": "blad", "afl": a["id"], "klaar": klaar.call(a["id"])})
	if uit.is_empty(): uit.append({"soort": "blad", "afl": "", "klaar": false})
	for soort: String in ["regels", "stenen"]: if (Dal.lijst().get(soort, []) as Array).any(Dal.is_er): uit.append({"soort": soort})
	if letters().size() > 1: uit.append({"soort": "letters"})
	if Platen.namen("plakboek_slee").any(_kwam): uit.append({"soort": "slee"})
	if tot > 0 and not Platen.namen("plakboek_beestjes").is_empty(): uit.append({"soort": "beestjes"})
	if not Dal.laatste().is_empty(): uit.append({"soort": "laatste"})
	return uit

## De letters die tot nu toe van de borden verdwenen.
static func letters() -> Array[String]:
	var uit: Array[String] = []
	for l: Dictionary in Dal.lijst().get("letters", {}).get("van", []):
		if not Staat.klaar_met(l["afl"]).is_empty(): for c: String in l["letters"]: uit.append(c)
	return uit

func _vul() -> void:
	for k in _inhoud.get_children():
		_inhoud.remove_child(k)
		k.queue_free()
	_bladzij = null
	var b := _bladen[_nr]
	_laatst = str(b)
	match str(b["soort"]):
		"blad": _verhaal(b)
		"regels": _lijst("Regels van Komma", Dal.lijst()["regels"])
		"stenen": _stenen()
		"letters": _letterblad()
		"slee": _slee()
		"beestjes": _beestjes()
		"laatste":
			var s := Slotblad.maak(size.x)
			s.position.y = maxf(0.0, (size.y - s.size.y) * 0.4)
			_inhoud.add_child(s)

func _label(tekst: String, y: float, maat := 20, soort := "Dier", midden := false) -> float:
	var l := Label.new()
	l.theme_type_variation = soort
	l.add_theme_font_size_override("font_size", maat)
	l.text = tekst
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if midden else HORIZONTAL_ALIGNMENT_LEFT
	_inhoud.add_child(l)
	l.position = Vector2(0.0, y)
	l.set_deferred("size", Vector2(size.x, 0.0))
	l.custom_minimum_size.x = size.x
	var f := Stijl.KNOP if soort == "Kop" else Stijl.LEES
	return y + ceilf(f.get_multiline_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, size.x, maat).y)

func _verhaal(b: Dictionary) -> void:
	if not b["klaar"]:
		_label(KRABBEL, size.y * 0.3, 22, "Dier", true)
		var k := Control.new()
		k.position = Vector2(size.x * 0.5 - 40.0, size.y * 0.3 + 50.0)
		k.size = Vector2(80, 60)
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k.draw.connect(func() -> void: Paneel.teken(k, "kop/komma#0", k.size * 0.5, Color(1, 1, 1, 0.55)))
		_inhoud.add_child(k)
		return
	var titel := ""
	for a in Aflevering.lijst(true): if a["id"] == b["afl"]: titel = str(a["titel"])
	var y := _label(titel, 0.0, 22, "Kop", true) + 6.0
	_bladzij = Bladzij.maak(b["afl"], size.x)
	_bladzij.position = Vector2(0.0, y)
	_inhoud.add_child(_bladzij)
	var k := Button.new()
	k.name = "lees_blad"
	k.text = "Ik lees voor"
	k.theme_type_variation = "Zacht"
	k.position = Vector2(112.0 if _bladen.size() > 1 else size.x * 0.5 - 66.0, size.y + 4.0)      # in de rij van de pijlen: onder een lange bladzij is geen plaats
	k.size = Vector2(132, 48)
	k.pressed.connect(func() -> void: voorlezen.emit(_bladzij.zinnen))
	_inhoud.add_child(k)

## De regels die Komma opschreef, met een stiksel eronder; waar nog niets staat wacht een lege lijn. Komma zelf zit onderaan met zijn potlood.
func _lijst(kop: String, regels: Array) -> void:
	var y := _label(kop, 0.0, 26, "Kop", true) + 14.0
	var doek := Control.new()
	doek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	doek.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	doek.size = size
	_inhoud.add_child(doek)
	var lijnen: Array[float] = []
	for r: Dictionary in regels:
		if Dal.is_er(r): y = _label(r["tekst"], y)
		else: y += 27.0
		lijnen.append(y + 3.0)
		y += 17.0
	var voet := size.y - 8.0
	doek.draw.connect(func() -> void:
		for l in lijnen: if l < size.y - 6.0: Paneel.stiksel(doek, Vector2(2.0, roundf(l / PX) * PX), size.x - 4.0, Stijl.RAND.lerp(Color("e6d3b8"), 0.6))
		if y + 76.0 > voet: return
		var p := Platen.dier("muis", "zit", 0, "komma")
		if p != null: doek.draw_texture_rect(p.tex, Rect2(((Vector2(size.x - 52.0, voet) + p.schuif * PX * 2.0) / PX).round() * PX, p.maat() * PX * 2.0), false))

## Vijf stenen; het woord zit erin als het kind het terugzette. De letters zijn zo groot als op de andere bladen, tot er te veel rijm bij komt.
func _stenen() -> void:
	var y := _label("De vijf stenen", 0.0, 26, "Kop", true) + 10.0
	var alle: Array = Dal.lijst()["stenen"]
	var heb: Array = alle.filter(func(s: Dictionary) -> bool: return Dal.is_er(s))
	var leeg := alle.size() - heb.size()
	var onder := 84.0 if leeg > 0 else 0.0                          # wat er nog bij komt ligt eronder, op een rij
	var maat := 20
	while maat > 14 and y + _rijm_hoog(heb, maat) + onder > size.y: maat -= 1
	for s: Dictionary in heb:
		for r: String in s["regels"]: y = _label(Dal.vul(r), y, maat) - 1.0
		var t := _Steen.new()
		t.woord = str(s["woord"])
		t.maat = mini(18, maat)
		t.size = Vector2(_steen_breed(s, maat), maat + 8.0)
		var x := _na_de_regel(s, maat)                              # de steen past achter de laatste regel, zoals op het rijm zelf
		t.position = Vector2(x, y - maat - 7.0) if x >= 0.0 else Vector2(0.0, y + 2.0)
		_inhoud.add_child(t)
		y += 12.0 if x >= 0.0 else maat + 24.0
	if leeg == 0 or y + onder > size.y + 6.0: return
	y = maxf(y + 6.0, size.y * 0.42)
	y = _label("Hier komt er nog één bij." if leeg == 1 else "Hier komen er nog %s bij." % ["", "", "twee", "drie", "vier", "vijf"][mini(leeg, 5)], y, mini(20, maat + 2), "Dier", true) + 10.0
	var stap := size.x / leeg
	for i in leeg:
		var t := _Steen.new()
		t.size = Vector2(minf(56.0, stap - 8.0), 34.0)
		t.position = Vector2(stap * (i + 0.5) - t.size.x * 0.5, y + (4.0 if i % 2 == 1 else 0.0))
		_inhoud.add_child(t)

func _steen_breed(s: Dictionary, maat: int) -> float:
	return Stijl.LEES_VET.get_string_size(str(s["woord"]), HORIZONTAL_ALIGNMENT_LEFT, -1, mini(18, maat)).x + 16.0

## Waar de steen achter de laatste regel komt; -1 = daar is geen plaats, dan komt hij eronder.
func _na_de_regel(s: Dictionary, maat: int) -> float:
	var x := Stijl.LEES.get_string_size(str(s["regels"][-1]), HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x + 5.0
	return x if x + _steen_breed(s, maat) <= size.x else -1.0

func _rijm_hoog(heb: Array, maat: int) -> float:
	var h := 0.0
	for s: Dictionary in heb:
		for r: String in s["regels"]: h += ceilf(Stijl.LEES.get_multiline_string_size(Dal.vul(r), HORIZONTAL_ALIGNMENT_LEFT, size.x, maat).y) - 1.0
		h += 12.0 if _na_de_regel(s, maat) >= 0.0 else maat + 24.0
	return h

## Kwam het kind met de slee ooit bij dit einde uit?
static func _kwam(einde: String) -> bool: return (Staat.boek.get("gevonden", []) as Array).has("slee/" + einde)

## Acht vakjes, voor elk einde van de helling een. Waar het kind nog niet was is het vakje leeg.
func _slee() -> void:
	var alle := Platen.namen("plakboek_slee")
	var y := _label("Met de slee", 0.0, 26, "Kop", true) + 10.0
	y = _label("%d van de %d" % [alle.filter(_kwam).size(), alle.size()], y, 20, "Dier", true) + 16.0
	var doek := Control.new()
	doek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	doek.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	doek.position.y = y
	_inhoud.add_child(doek)
	doek.draw.connect(func() -> void:
		for i in alle.size():
			var q := Platen.plaat("plakboek_slee", alle[i])
			var rij := mini(3, alle.size() - i / 3 * 3)              # de laatste rij staat in het midden
			var r := Rect2(((Vector2(size.x * 0.5 + (i % 3 - rij * 0.5) * 96.0 + 8.0, i / 3 * 84.0)) / PX).round() * PX, q.maat() * 2.0)
			if _kwam(alle[i]): doek.draw_texture_rect(q.tex, r, false)
			else:
				PixelVak._vorm(doek.get_canvas_item(), r, Color("f6efe2"), 2)
				var k := Stijl.RAND.lerp(Color("e6d3b8"), 0.5)
				for kant: float in [r.position.y, r.end.y - PX]: Paneel.stiksel(doek, Vector2(r.position.x + 5.0, kant), r.size.x - 6.0, k)
				for kant: float in [r.position.x, r.end.x - PX]: Paneel.stiksel(doek, Vector2(kant, r.position.y + 5.0), r.size.y - 6.0, k, true))

func _beestjes() -> void:
	var y := _label("Wie zag ik al?", 0.0, 26, "Kop", true) + 10.0
	var gevonden := {}
	for g: String in Staat.boek.get("grapjes", []):
		gevonden[g.get_slice("/", 0)] = true
		gevonden[g.get_slice("/", 0).get_slice("_", 0)] = true      # een oude plek met een ander thema (markt_kamer) is nog steeds de markt
	var plekken := Platen.namen("plakboek_beestjes").filter(func(n: String) -> bool: return n.ends_with("#0")).map(func(n: String) -> String: return n.trim_suffix("#0"))
	y = _label("%d van de %d" % [plekken.filter(func(p: String) -> bool: return gevonden.has(p)).size(), plekken.size()], y, 20, "Dier", true) + 10.0
	var rij := 5
	var doek := Control.new()
	doek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	doek.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	doek.position.y = y
	_inhoud.add_child(doek)
	doek.draw.connect(func() -> void:
		for i in plekken.size():
			var q := Platen.plaat("plakboek_beestjes", "%s#%d" % [plekken[i], int(gevonden.has(plekken[i]))])
			var m := q.maat() * PX
			doek.draw_texture_rect(q.tex, Rect2(((Vector2((i % rij + 0.5) * size.x / rij - m.x * 0.5, floorf(i / float(rij)) * (m.y + 6.0)) / PX).round() * PX), m), false, Color.WHITE if gevonden.has(plekken[i]) else Color("bfa98f")))      # wie je nog niet zag is een donkere schim

## Vijf losse letters om mee te schuiven, tot ze thuis zijn: dan staat het woord er.
func _letterblad() -> void:
	var thuis: Dictionary = Dal.lijst()["letters"].get("thuis", {})
	if not thuis.is_empty() and Dal.is_er(thuis):
		_label("De letters", 0.0, 26, "Kop", true)
		_label(thuis["woord"], size.y * 0.3, 56, "Dier", true)
		return
	_letters = letters()
	_vast = -1
	_label("De letters", 0.0, 26, "Kop", true)
	var b := minf(56.0, size.x / _letters.size())
	for i in _letters.size():
		var k := Button.new()
		k.name = "letter%d" % (i + 1)
		k.theme_type_variation = "Rond"
		k.add_theme_font_override("font", Stijl.LEES_VET)
		k.add_theme_font_size_override("font_size", 32)
		k.size = Vector2(b - 4.0, 64.0)
		k.position = Vector2((size.x - b * _letters.size()) * 0.5 + i * b, 110.0)
		k.pressed.connect(_op_letter.bind(i))
		_inhoud.add_child(k)
	_zin = Label.new()
	_zin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_zin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_zin.position = Vector2(0.0, 210.0)
	_zin.custom_minimum_size.x = size.x
	_inhoud.add_child(_zin)
	_toon_letters()

## Tik een letter en dan een andere: ze ruilen.
func _op_letter(i: int) -> void:
	Geluid.speel("tik")
	if _vast < 0: _vast = i
	else:
		var l := _letters[_vast]
		_letters[_vast] = _letters[i]
		_letters[i] = l
		_vast = -1
	_toon_letters()

func _toon_letters() -> void:
	for i in _letters.size():
		var k: Button = _inhoud.get_node("letter%d" % (i + 1))
		k.text = _letters[i]
		k.position.y = 98.0 if i == _vast else 110.0
	var z: Variant = Dal.lijst()["letters"].get("zinnen", {}).get("".join(_letters))
	_zin.text = str(z[1]) if z is Array else "Tik op twee letters. Dan ruilen ze."
	if z is Array: Geluid.stem(str(z[0]))

func stand() -> Dictionary:
	return {"plakboek": _bladen[_nr], "bladzij": _bladzij.stand() if _bladzij != null else {}}

class _Steen extends Control:
	var woord := ""
	var maat := 18
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var ci := get_canvas_item()
		var r := Rect2(Vector2.ZERO, size)
		PixelVak._vorm(ci, r, Stijl.RAND if woord != "" else Color(Stijl.RAND, 0.35), 4)
		PixelVak._vorm(ci, r.grow(-PX), Color("dcdce6") if woord != "" else Color("f3e9d8"), 3)
		if woord != "": draw_string(Stijl.LEES_VET, Vector2(0.0, maat + 2.0), woord, HORIZONTAL_ALIGNMENT_CENTER, size.x, maat, Stijl.INKT)
