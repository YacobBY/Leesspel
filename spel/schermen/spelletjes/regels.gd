# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat het blad Spelletjes weet, zonder beeld: zijn zinnen en wat er half ligt.

const UIT := [["sp_blad_uit", "komma", "blij", "Dat was het. Nog een keer, of iets anders?"]]
const NOG_EENS := [{"id": "nog", "zin": ["sp_blad_nog", "Ja, wij doen het nog een keer!"]}, {"id": "ander", "zin": ["sp_blad_ander", "Nee, ik kies een ander spel."]}]

## De spelletjes die in een verhaal wonen. Los gespeeld draait dat verhaal er even omheen (Verhaal.speel_los): `spel` staat in zijn aflevering.json onder "spelen",
## `plek`, `vlaggen` en `lot` zeggen hoe het dal er dan bij staat; `rij` = een loting die elke keer een verder gaat, zodat je eerst alles ziet voor er iets terugkomt. Ze gaan open zodra het kind in het verhaal zover kwam (`als`), of als het uit is.
const UIT_VERHAAL: Array[Dictionary] = [
	{"id": "lijn", "verhaal": "aflevering2", "nr": "twee", "spel": "lijn_vrij", "plek": "boomhut_lijn", "als": "lijn_geleerd", "vlaggen": ["lijn_geleerd"],
		"naam": "De praatlijn", "regel": "Stuur Tjilp een gekke zin.", "kop": "vogel"},
	{"id": "slee", "verhaal": "aflevering3", "nr": "drie", "spel": "slee_vrij", "plek": "sneeuwtop", "als": "slee_geleerd", "vlaggen": ["slee_geleerd"],
		"naam": "De slee van Dot", "regel": "Kies een bord en glij omlaag.", "kop": "dot"},
	{"id": "droom", "verhaal": "aflevering4", "nr": "vier", "spel": "droom_bol", "plek": "sporenveld", "als": "droom_klaar", "vlaggen": ["begin_klaar"], "lot": {"droom": "bol"},
		"anders": {"thuis_bol": {"slot": [["a4_slaap_bol_los", "komma", "blij", "Hij ligt erin. Slaap lekker, Bol!"]]}},      # in het verhaal gaat het daarna over een touw
		"naam": "De droom van de bakker", "regel": "Breng hem slapend naar bed.", "kop": "kangoeroe@bakker"},
	{"id": "schaap", "verhaal": "aflevering4", "nr": "vier", "spel": "droom_knol", "plek": "sporenveld", "als": "droom_klaar", "vlaggen": ["begin_klaar"], "lot": {"droom": "knol"},
		"anders": {"thuis_knol": {"slot": [["a4_slaap_knol_los", "komma", "blij", "Zij ligt erin. Slaap lekker, Knol!"]]}},
		"naam": "De droom van Knol", "regel": "Zij droomt dat zij een schaap is.", "kop": "konijn@knol"},
	{"id": "kring", "verhaal": "aflevering4", "nr": "vier", "spel": "kring_{tweede}_{loop}", "plek": "markt_zaal", "als": "kring_klaar", "vlaggen": ["begin_klaar", "droom_klaar", "touw_los"],
		"rij": {"tweede": ["flap", "roest"], "loop": ["bank", "waslijn", "plas"]},
		"naam": "Slapers op de markt", "regel": "Breng er twee tegelijk naar bed.", "kop": "gans@dons"},
	{"id": "koor", "verhaal": "aflevering5", "nr": "vijf", "spel": "koor_vrij", "plek": "moeras", "als": "proef_klaar", "vlaggen": ["boem_thuis", "hik_thuis", "vraag_klaar", "piep_geland", "wijsje_klaar", "proef_klaar"],
		"naam": "Het koor", "regel": "Kies wat de kikkers zingen.", "kop": "kikker"},
	{"id": "stenen", "verhaal": "aflevering6", "nr": "zes", "spel": "stenen_markt_vrij", "plek": "markt_wit", "als": "gelegd", "vlaggen": ["st_a", "beek_door", "beek_val", "st_p", "gelegd", "lade_er"],
		"naam": "De stenen", "regel": "Leg een zin. Dan gebeurt het.", "kop": "muis@komma"}]
const EERST := "Speel eerst verhaal %s."

static func mag(s: Dictionary) -> bool: return Staat.kwam_tot(s["verhaal"], s["als"])

## De spelletjes uit de verhalen die er zijn. Alleen vanaf de titel: loopt er een verhaal, dan staat dat in de weg.
static func uit_verhalen() -> Array[Dictionary]:
	if Verhaal.nu != null: return []
	return UIT_VERHAAL.filter(func(s: Dictionary) -> bool: return Hoofd.verhalen().any(func(a: Dictionary) -> bool: return a["id"] == s["verhaal"]))

## Voor de E4-toets, zoals Speelvorm.teksten().
static func teksten() -> Array:
	var meer := []
	for id: String in Oefening.MEER: for c: Array in Oefening.MEER[id]: meer.append(["dier", c[2][3]])
	return meer + UIT_VERHAAL.map(func(s: Dictionary) -> Array: return ["dier", s["regel"]]) + [["dier", "Hij ligt erin. Slaap lekker, Bol!"], ["dier", "Zij ligt erin. Slaap lekker, Knol!"]] + [["dier", EERST % "vier"]] + UIT.map(func(z: Array) -> Array: return ["dier", z[3]]) + [["dier", Oefening.NOG_NIET]] + NOG_EENS.map(func(k: Dictionary) -> Array: return ["kind", k["zin"][1]])

## Er is meer dan er past: dan steekt er onderaan een halve kaart uit, zodat je ziet dat je kunt schuiven. `los` = zoveel kaarten komen er voor het tussenkopje.
const KOPJE := 34.0
static func kaarthoogte(ruimte: float, tussen: float, los: int) -> float:
	var heel := floorf(ruimte / (76.0 + tussen) - 0.5)
	if heel >= los:                                         # het kopje staat dan ook in beeld
		ruimte -= KOPJE + tussen
		heel = maxf(los, floorf(ruimte / (76.0 + tussen) - 0.5))
	return clampf(floorf(ruimte / (heel + 0.5) - tussen), 74.0, 100.0)

static func dier() -> String:
	var d := str(Staat.boek.get("speler", Staat.verhaal.get("speler", "")))
	return d if d != "" else "hond"

## Het plaatje bij `kop` in los.json: "konijn@knol", een plaat uit een eigen vel ("race:draf"), of iets uit beeld/spelletjes. null zolang dat er niet is.
static func kop(naam: String) -> Platen.Plaat:
	if naam.contains(":"): return Platen.plaat(naam.get_slice(":", 0), naam.get_slice(":", 1)) if Platen.heeft(naam.get_slice(":", 0), naam.get_slice(":", 1)) else null
	if Platen.heeft("spelletjes", "kop/" + naam): return Platen.plaat("spelletjes", "kop/" + naam)
	return Platen.dier(naam.get_slice("@", 0), "rust", 0, naam.get_slice("@", 1) if naam.contains("@") else "")

## Ligt er nog een cadeau klaar voor wie dit spel (nog eens) uitspeelt?
static func pakje(s: Dictionary) -> Platen.Plaat:
	if s.has("verhaal") and not mag(s) or not Platen.heeft("spelletjes", "pakje"): return null
	return Platen.plaat("spelletjes", "pakje") if Oefening.cadeaus(s["id"]).any(func(c: Dictionary) -> bool: return not Kleren.heeft(c["kleed"])) else null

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
