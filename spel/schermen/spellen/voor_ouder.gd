# SPDX-License-Identifier: GPL-3.0-or-later
extends VBoxContainer
## Het vak "Spellen" op het blad voor grote mensen: alle spellen, naar een bestand en terug, en de bak met wat weggegooid is.
## Knoppen: spellen, naar_bestand, uit_bestand, bak_<id>, bak_leeg (de tweede keer heet hij bak_leeg_ja).

var _ouder: Scherm                   ## ouder.gd: voor zijn _tekst en _knop
var _leeg: Button

func _init(ouder: Scherm) -> void:
	_ouder = ouder
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_theme_constant_override("separation", 8)

func _ready() -> void:
	Brug.bericht.connect(_op_bericht)
	Spellen.sein.vol.connect(_vul)
	_vul()

func _exit_tree() -> void:
	Brug.bericht.disconnect(_op_bericht)
	Spellen.sein.vol.disconnect(_vul)

func _vul(_vol := false) -> void:
	for k in get_children():
		remove_child(k)
		k.queue_free()
	if Spellen.vol: _ouder._tekst(self, "Let op: dit toestel kan nu niets bewaren. Meestal is het vol, of is dit een privévenster. Het spel gaat door, maar wat er nu gespeeld wordt is weg als je de pagina sluit. Maak ruimte op het toestel, of zet de spellen in een bestand.").add_theme_color_override("font_color", Stijl.LET_OP)
	_ouder._tekst(self, "Elk kind kan zijn eigen spel hebben, hoogstens %d. Alles wordt vanzelf bewaard, op dit toestel." % Spellen.HOOGSTENS)
	_ouder._knop(self, "spellen", "Mijn spellen", func() -> void:
		var u: Dictionary = await Hoofd.nu.vraag("spellen")
		if not is_inside_tree(): return
		if u.get("speel", false): _ouder.klaar.emit({"speel": true})
		else: _vul())
	_ouder._tekst(self, "Spelen op een ander toestel, of voor de zekerheid een kopie? In het bestand staan de naam, het verhaal en wat er gelezen is; geen geluid. Er gaat niets naar internet.")
	_ouder._knop(self, "naar_bestand", "Zet in een bestand", func() -> void: Hoofd.nu.leg_op("bestand", {"wat": "heen"}))
	_ouder._knop(self, "uit_bestand", "Haal uit een bestand", func() -> void: Brug.stuur("uit_bestand"))
	var bak := Spellen.bak()
	if bak.is_empty(): return
	_ouder._tekst(self, "Weggegooid, maar nog te halen:")
	for r in bak: _ouder._knop(self, "bak_" + r["id"], "Zet %s terug (weg: %s)" % [Spellen.naam_van(r), Spellen.dag_van(r["weg"])], func() -> void:
		if Spellen.zet_terug(r["id"]): _vul()
		else: _ouder._tekst(self, "Er staan al %d spellen. Gooi er eerst een weg." % Spellen.HOOGSTENS))
	_leeg = _ouder._knop(self, "bak_leeg", "Gooi ze echt weg", _op_leeg)

func _op_leeg() -> void:
	if not NogEens.mag(_leeg, "bak_leeg_ja", "Zeker weten? Tik nog eens.", Stijl.LET_OP): return
	Spellen.leeg_bak()
	_vul()

## Er is een bestand gekozen: laat zien wat erin zit.
func _op_bericht(soort: String, b: Dictionary) -> void:
	if soort != "bestand" or not is_visible_in_tree(): return
	await Hoofd.nu.vraag("bestand", b.merged({"wat": "terug"}))
	if is_inside_tree(): _vul()
