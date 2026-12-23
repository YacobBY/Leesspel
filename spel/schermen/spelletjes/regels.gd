# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat het blad Spelletjes weet, zonder beeld: zijn zinnen en wat er half ligt.

const UIT := [["sp_blad_uit", "komma", "blij", "Dat was het. Nog een keer, of iets anders?"]]
const NOG_EENS := [{"id": "nog", "zin": ["sp_blad_nog", "Ja, wij doen het nog een keer!"]}, {"id": "ander", "zin": ["sp_blad_ander", "Nee, ik kies een ander spel."]}]

## Voor de E4-toets, zoals Speelvorm.teksten().
static func teksten() -> Array:
	return UIT.map(func(z: Array) -> Array: return ["dier", z[3]]) + [["dier", Oefening.NOG_NIET]] + NOG_EENS.map(func(k: Dictionary) -> Array: return ["kind", k["zin"][1]])

static func dier() -> String:
	var d := str(Staat.boek.get("speler", Staat.verhaal.get("speler", "")))
	return d if d != "" else "hond"

## Het plaatje bij `kop` in los.json: "konijn@knol", een plaat uit een eigen vel ("race:draf"), of iets uit beeld/spelletjes. null zolang dat er niet is.
static func kop(naam: String) -> Platen.Plaat:
	if naam.contains(":"): return Platen.plaat(naam.get_slice(":", 0), naam.get_slice(":", 1)) if Platen.heeft(naam.get_slice(":", 0), naam.get_slice(":", 1)) else null
	if Platen.heeft("spelletjes", "kop/" + naam): return Platen.plaat("spelletjes", "kop/" + naam)
	return Platen.dier(naam.get_slice("@", 0), "rust", 0, naam.get_slice("@", 1) if naam.contains("@") else "")

## Ligt er nog een cadeau klaar voor wie dit spel uitspeelt?
static func pakje(s: Dictionary) -> Platen.Plaat:
	var stuk := str(s["cadeau"].get("kleed", ""))
	return Platen.plaat("spelletjes", "pakje") if stuk != "" and not Kleren.heeft(stuk) and Platen.heeft("spelletjes", "pakje") else null

## Een woord dat het kind op een wolk schreef; null als die plaat er (nog) niet is.
static func wolk(woord: String) -> Platen.Plaat: return Platen.plaat("wolken", "wolk/klein/" + woord) if Platen.heeft("wolken", "wolk/klein/" + woord) else null

## Het spel dat half bleef liggen, als het dit spel is.
static func half(id: String) -> Dictionary:
	var h = Staat.boek.get("spelletje")
	return h if h is Dictionary and h.get("id") is String and h["id"] == id and h.get("in") is Dictionary and h.get("stand") is Dictionary and h.get("hint", 0) is int else {}

static func leg_weg(h: Dictionary) -> void:
	if h.is_empty(): Staat.boek.erase("spelletje")
	else: Staat.boek["spelletje"] = h
	Staat.boek = Staat.boek                                 # alleen een toewijzing bewaart
