# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Voor grote mensen: spellen naar een bestand, of uit een bestand erbij. Uit een bestand komt nooit iets over een ander spel heen, en er verandert
## niets voor er op een knop getikt is.
##   begin({"wat": "heen"})      begin({"wat": "terug", "tekst": inhoud} of {"wat": "terug", "fout": "groot" | "vreemd"})      klaar({})
## Knoppen: dicht; heen: alles, zet_<id>; terug: erbij_alles, erbij_<nummer>.

const Speldier := preload("res://schermen/spellen/speldier.gd")
const FOUT := {"vreemd": "Dit is geen bestand van het Leesspel, of het is stuk. Er is niets veranderd.", "groot": "Dit bestand is te groot. Er is niets veranderd.",
	"nieuwer": "Dit bestand komt uit een nieuwere versie van het spel. Open het Leesspel eerst een keer met internet, en probeer het dan nog eens.", "leeg": "In dit bestand zit geen spel dat te lezen is. Er is niets veranderd."}
const UITSLAG := {"er al": "Dit spel staat er al.", "vol": "Er passen hoogstens acht spellen in. Gooi er eerst een weg bij \"Mijn spellen\".", "": "Dit toestel is vol. Het spel is er niet bij gezet; de andere spellen zijn er nog."}
const EERLIJK := "In het bestand staan de naam, het verhaal en wat er gelezen is. Er zit geen geluid in, en er gaat niets naar internet: jij kiest waar het bestand heen gaat."

var _kolom := VBoxContainer.new()
var _uit: Label
var _bezig := false

func begin(g: Dictionary) -> void:
	var fond := ColorRect.new()
	fond.color = Stijl.ROOM
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond)
	Boek.fond(self, fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var heen := str(g.get("wat", "heen")) == "heen"
	var v := veilig()
	var zij := maxf(16.0, roundf((size.x - 520.0) * 0.5))      # op een tablet een kolom in het midden
	var kop := Label.new()
	kop.text = "Naar een bestand" if heen else "Uit een bestand"
	kop.theme_type_variation = "Kop"
	kop.add_theme_font_size_override("font_size", 24)
	kop.position = Vector2(zij, v.position.y + 14.0)
	add_child(kop)
	var dicht := Button.new()
	dicht.name = "dicht"
	dicht.text = "Klaar"
	dicht.theme_type_variation = "Zacht"
	dicht.size = Vector2(84.0, 48.0)
	dicht.position = Vector2(size.x - zij - 84.0, v.position.y + 8.0)
	dicht.pressed.connect(func() -> void:
		Geluid.speel("tik")
		terug())
	add_child(dicht)
	var rol := ScrollContainer.new()
	rol.position = Vector2(zij, v.position.y + 68.0)
	rol.size = Vector2(size.x - 2.0 * zij, v.end.y - rol.position.y)
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rol.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(rol)
	_kolom.add_theme_constant_override("separation", 12)
	_kolom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kolom.mouse_filter = Control.MOUSE_FILTER_PASS
	rol.add_child(_kolom)
	if heen: _heen()
	else: _terug(Spellen.uit_bestand(g["tekst"]) if g.get("tekst") is String else {"fout": str(g.get("fout", "vreemd")), "spellen": []})

# ------------------------------------------------------------------ heen

func _heen() -> void:
	Brug.bericht.connect(_op_bericht)
	var alle := Spellen.lijst().filter(func(r: Dictionary) -> bool: return not r["stuk"] and not r["leeg"])
	_tekst(EERLIJK)
	if alle.is_empty():
		_tekst("Er is nog geen spel om mee te nemen.")
		return
	_uit = _tekst("")
	_uit.hide()
	if alle.size() > 1: _knop(_kolom, "alles", "Alle %d spellen" % alle.size(), "", func() -> void: _zet(alle.map(func(r: Dictionary) -> String: return r["id"])))
	for r: Dictionary in alle: _rij(r, "zet_" + r["id"], "In een bestand" if alle.size() == 1 else "Alleen dit", func() -> void: _zet([r["id"]]))
	_tekst("Op een ander toestel: open daar het Leesspel, ga naar \"Voor grote mensen\" en kies \"Haal uit een bestand\". De spellen komen er daar bij.")

func _zet(ids: Array) -> void:
	Brug.stuur("naar_bestand", {"naam": Spellen.bestandsnaam(), "tekst": Spellen.als_bestand(ids)})

func _op_bericht(soort: String, b: Dictionary) -> void:
	if soort != "naar_bestand" or not is_inside_tree() or is_queued_for_deletion(): return
	_zeg({"gedeeld": "Klaar. Het bestand is doorgegeven.", "gedownload": "Klaar. Het bestand %s staat bij de downloads van dit toestel." % Spellen.bestandsnaam(), "fout": "Het bestand maken lukt niet op dit toestel."}.get(str(b.get("hoe", "")), ""))

# ------------------------------------------------------------------ terug

func _terug(u: Dictionary) -> void:
	if u["fout"] != "":
		_tekst(FOUT.get(u["fout"], FOUT["vreemd"]))
		return
	var n: int = u["spellen"].size()
	_tekst("In dit bestand %s. Wat je kiest komt erbij; de spellen die hier al zijn blijven zoals ze zijn." % ["zit een spel" if n == 1 else "zitten %d spellen" % n])
	_uit = _tekst("")
	_uit.hide()
	var knoppen: Array[Button] = []
	if n > 1: _knop(_kolom, "erbij_alles", "Zet ze er allemaal bij", "", func() -> void:
		for i in n:
			if not knoppen[i].disabled and not await _erbij(u["spellen"][i], knoppen[i]): break
		(_kolom.get_node("erbij_alles") as Button).disabled = knoppen.all(func(k: Button) -> bool: return k.disabled))
	for i in n: knoppen.append(_rij(u["spellen"][i], "erbij_%d" % (i + 1), "Zet erbij", func() -> void: await _erbij(u["spellen"][i], knoppen[i])))

## true = de volgende mag ook.
func _erbij(r: Dictionary, knop: Button) -> bool:
	if _bezig: return false
	_bezig = true
	_zeg("Even wachten.")
	var id := Spellen.zet_erbij(r)
	if not id in UITSLAG and not await Spellen.zeker(id):
		Spellen.maak_ongedaan(id)
		id = ""
	_bezig = false
	if not is_inside_tree(): return false
	if id in UITSLAG:
		_zeg(UITSLAG[id])
		if id == "er al":
			knop.text = "Staat er al"
			knop.disabled = true
		return id == "er al"
	knop.text = "Staat erbij"
	knop.disabled = true
	_zeg("Klaar. Je vindt het bij \"Mijn spellen\".")
	return true

# ------------------------------------------------------------------ onderdelen

func _zeg(t: String) -> void:
	_uit.text = t
	_uit.visible = t != ""

func _tekst(t: String) -> Label:
	var l := Label.new()
	l.text = t
	l.theme_type_variation = "Klein"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 300.0
	_kolom.add_child(l)
	return l

func _knop(waar: Control, id: String, tekst: String, soort: String, doe: Callable) -> Button:
	var k := Button.new()
	k.name = id
	k.text = tekst
	k.theme_type_variation = soort
	k.add_theme_font_size_override("font_size", 18)
	k.custom_minimum_size.y = 50.0
	k.mouse_filter = Control.MOUSE_FILTER_PASS
	k.pressed.connect(func() -> void:
		Geluid.speel("tik")
		doe.call())
	waar.add_child(k)
	return k

func _rij(r: Dictionary, id: String, tekst: String, doe: Callable) -> Button:
	var vak := PanelContainer.new()
	vak.mouse_filter = Control.MOUSE_FILTER_PASS
	_kolom.add_child(vak)
	var rij := HBoxContainer.new()
	rij.mouse_filter = Control.MOUSE_FILTER_PASS
	rij.add_theme_constant_override("separation", 10)
	vak.add_child(rij)
	rij.add_child(Speldier.new(r))
	var kolom := VBoxContainer.new()
	kolom.mouse_filter = Control.MOUSE_FILTER_PASS
	kolom.add_theme_constant_override("separation", 0)
	kolom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rij.add_child(kolom)
	for t: Array in [[Spellen.naam_van(r), Stijl.LEES_VET, 20], ["%s, %s." % [Spellen.waar(r).trim_suffix("."), Spellen.dag_van(r["wanneer"])] if r["wanneer"] > 0 else Spellen.waar(r), Stijl.LEES, 16]]:
		var l := Label.new()
		l.text = t[0]
		l.add_theme_font_override("font", t[1])
		l.add_theme_font_size_override("font_size", t[2])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 200.0
		kolom.add_child(l)
	return _knop(kolom, id, tekst, "Zacht", doe)

func _exit_tree() -> void:
	if Brug.bericht.is_connected(_op_bericht): Brug.bericht.disconnect(_op_bericht)

func terug() -> bool:
	if not _bezig: klaar.emit({})
	return true

func stand() -> Dictionary:
	var t: Array[String] = []
	for l: Label in _kolom.find_children("*", "Label", true, false): if l.visible: t.append(l.text)
	return {"tekst": " ".join(t)}
