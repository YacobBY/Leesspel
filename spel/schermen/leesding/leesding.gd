# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://schermen/gesprek/gesprek.gd"
## Zelf lezen: het kind leest een bord, briefje, steen, koek, vlag, lied of raadsel voor aan het maatje. De regels zijn samen een tekst;
## het kind leest ze achter elkaar, het oor luistert door. Zonder oor: een tik per regel.
##   begin({"id": "feestbord", "soort": "bord", "titel": "Het bord op de markt",
##          "regels": [[stem, tekst] of {"id", "tekst"} of tekst, ...], "voor": [regel, ...], "na": [regel, ...], "wie": "komma"})
##   klaar({"hoe": ["gelezen" | "getikt" | "vanzelf", per regel]})        {} als het kind weggaat voor alles gelezen is
## Een stuk uit "leesdingen" van een aflevering past hier zo in.
## Het lied is anders: een laag blad zonder dier en zonder schaduw, zodat de molen in beeld blijft en meewaait terwijl het kind leest. Daar
## leest het kind eerst de ballon uit (Verder), en gaat die dan weg.

const PER_KEER := 4                 ## meer regels passen niet op een bord

var _na: Array = []
var _hoe := []
var _teksten: Array = []
var _lied := false

func _lees_in(g: Dictionary) -> void:
	if g.has("figuren"): PratendPortret.figuren.merge(g["figuren"], true)
	var stemmen := []
	for r in g.get("regels", []):
		stemmen.append(str(r[0]) if r is Array and r.size() > 1 else str(r.get("id", "")) if r is Dictionary else "")
		_teksten.append(str(r[1]) if r is Array and r.size() > 1 else str(r.get("tekst", "")) if r is Dictionary else str(r))
	if _teksten.size() > PER_KEER:
		push_warning("leesding: %d regels, er passen er %d" % [_teksten.size(), PER_KEER])
		_teksten.resize(PER_KEER)
	var wie := str(g.get("wie", ""))
	if wie == "": for f: String in PratendPortret.figuren: if _is_maatje(f): wie = f
	if wie == "": wie = "muis"
	var voor: Array = g.get("voor", [])
	if voor.is_empty():
		var z := LeesRonde.vaste("leesvoor")
		voor = [[z[0], z[1] if z[1] != "" else wie, z[2], z[3]]]
	_na = g.get("na", [])
	super._lees_in({"zeg": voor, "met": wie})
	ronde = LeesRonde.new()
	ronde.stemmen = stemmen
	ronde.maak(_teksten, true)
	_lied = str(g.get("soort", "")) == "lied"
	if not _lied: _bord = LeesBord.maak(str(g.get("soort", "bord")), str(g.get("titel", "")), ronde.kaarten, _teksten)

func _bouw() -> void:
	super._bouw()
	_weg.name = "dicht"
	ronde.doek = _alles
	ronde.af.connect(_op_af)
	ronde.gebeurt.connect(_op_gebeurt)
	if _lied:
		_sluier.hide()
		ronde.kaarten.size_flags_vertical = Control.SIZE_SHRINK_END
		ronde.kaarten.hide()             # eerst de ballon; het lied komt na Verder
		_inhoud.add_child(ronde.kaarten)
	_inhoud.add_child(ronde)

## Bij het lied staat er geen groot dier voor de molen.
func _portret(wie: String, gevoel: String) -> void:
	if not _lied: super(wie, gevoel)

func _vanzelf_verder() -> bool:
	return not _lied

func _na_regels() -> void:
	if _lied and not _in_ronde: _ballonrand.hide()              # nu is het lied aan de beurt
	super()

func _vraag_terug() -> void:
	super()
	if not _lied: return
	_ballonrand.hide()
	ronde.zet_mee(null)

func _op_gebeurt(wat: String) -> void:
	super(wat)
	if not _lied: return
	if wat in ["begint", "woord", "tikken"] and _ballonrand.visible:        # het maatje vroeg nog iets, en het kind leest alweer
		_ballonrand.hide()
		ronde.zet_mee(null)
	if wat == "regel" and Verhaal.nu != null: Verhaal.nu.wind(0.35 + 0.15 * ronde.begonnen_regels())      # wie tikt krijgt ook wind

func _op_af(_keuze: int, hoe: String) -> void:
	_hoe = ronde.hoe_per_regel(hoe)
	if _na.is_empty():
		_sluit({})
		return
	_wissel.hide()
	ronde.hide()                     # eerst zegt het maatje er nog iets over; het bord blijft staan
	_regels.clear()
	for r in _na: _regels.append(regel(r))
	_na = []
	_kies_pixel()
	_volgende(0)

## Weggaan na het lezen telt als gelezen.
func _stop() -> void:
	if _hoe.is_empty() and fase == "af": return
	Oor.stop()
	_sluit({})

func _sluit(_uitkomst: Dictionary) -> void:
	super._sluit({"hoe": _hoe} if not _hoe.is_empty() else {})
