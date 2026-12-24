# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De markt als slaapzaal: de langste nacht van de winter. Iedereen nam zijn bed mee naar buiten. Twee rijen dezelfde bedden staan met het hoofd tegen de huizen,
## elk met een andere deken; ertussen de put, die ook een deken om heeft. Van de oude markt bleven de put, de haan (kop onder zijn muts) en de gevels.
## Van de weg naar het veld (achter, tussen de huizen) loopt een geveegd pad van blauwe leien om de put heen naar het gangpad en naar huis (links voor).
## Twee standen: de gewone plaat is de nacht (avond.png; achter.png is hetzelfde als de zon er net is), jaargetijde "winter" de dag erna (jaargetijden.gd).
const Mod := preload("res://plekken/markt_zaal/modellen.gd")

const PUT := [57, 63]
const PAAL := [106, 63]                 ## de paal van de waslijn
const STOEL := [59, 92]
const MAND := [20, 72]
const TENT := [45, 99]
const KAR := [149, 105]
const BOOT := [122, 74]
const DIER := [111, 53]                ## jouw dier van sneeuw
const BEDLAMP := [29, 58]
const S_: Array = Palet.SNEEUW
const WIT_: Array = Palet.WITHOUT
const SOORTEN := {"lijf": ["rond", "lang", "vleugels", "bal"], "kop": ["oren", "slurf", "snavel"], "hoed": ["muts", "hoog", "pan"], "buik": ["zaadje", "bel", "koek"]}

func gegevens() -> Dictionary:
	return {
		"naam": "De markt", "gebied": "dorp", "geluid": "slaapzaal", "avond": true,
		"vloer": [[6, 4], [14, 4], [24, 22], [60, 24], [84, 24], [124, 60], [140, 84], [152, 108], [134, 142], [112, 148], [84, 150], [70, 128], [50, 116], [24, 88], [24, 24], [6, 24]],
		"staan": {"speler": [115, 126, 2], "maatje": [95, 138, 3], "bij_bank": [83, 104, 3], "bij_waslijn": [88, 67, 2], "bij_plas": [97, 94, 0], "bij_mand": [28, 62, 1], "bij_raam": [13, 14, 1], "bij_tent": [69, 101, 1], "bij_sla": [84, 114, 2], "gast2": [103, 90, 0],
			"bij_bank_na": [104, 112, 2], "bij_waslijn_na": [80, 44, 0], "bij_plas_na": [119, 104, 0],      # waar een slaper uitkomt: voor de bank, achter de lijn, onder de plas
			"kijk": [103, 141, 3], "kijk_maatje": [120, 132, 3],
			"gast": [STOEL[0], STOEL[1], 0], "kar": [KAR[0], KAR[1], 0, 10, 0], "boot": [BOOT[0], BOOT[1], 0, 9, -6], "mand": [MAND[0], MAND[1], 0, 4, -8], "tent": [TENT[0] + 9, TENT[1] + 3, 0]},
		"eigen_zit": ["gast", "kar", "boot", "mand", "tent", "kijk", "kijk_maatje", "bij_bank", "bij_waslijn", "bij_plas", "bij_bank_na", "bij_waslijn_na", "bij_plas_na", "bij_sla", "bij_tent", "gast2"],
		"uitgangen": [
			{"id": "veld", "naar": "sporenveld", "vlak": [112, 70, 46, 46], "loop": [9, 9], "richting": "achter"},
			{"id": "thuis", "naar": "wagon", "vlak": [0, 288, 36, 56], "loop": [92, 146], "richting": "links"}],
		"grapjes": [
			{"id": "put", "ding": "put", "geluid": "snurk", "zin": "Zzz. Golven. Dit is de zee. Niet wakker maken.",
				"doet": [{"beeld": "put#1", "ms": 260}, {"beeld": "put#0", "ms": 260}, {"beeld": "put#1", "ms": 260}, {"beeld": "put#3", "ms": 400}, {"beeld": "put#2", "ms": 1500}, {"beeld": "put#3", "ms": 300}, {"beeld": "put#0", "ms": 100}]},
			{"id": "haan", "ding": "haan", "geluid": "gaap", "zin": "Sst! Ik kraai pas als de zon er is.",
				"doet": [{"beeld": "haan#1", "ms": 1100}, {"beeld": "haan#0", "ms": 100}],
				"derde_zin": "Zzz. Mijn kraai zit klaar. Hij wacht ook.", "derde": [{"schud": 1}, {"beeld": "haan#2", "ms": 900}, {"beeld": "haan#0", "ms": 500}, {"deeltjes": "noot"}]},
			{"id": "vliegers", "ding": "vliegers", "geluid": "snurk", "zin": "Zzz. Wij sliepen het eerst. Ja ja.",
				"doet": [{"beeld": "vliegers_slaap#1", "ms": 700}, {"hop": 1}, {"beeld": "vliegers_slaap#0", "ms": 500}, {"geluid": "tjilp"}, {"beeld": "vliegers_slaap#1", "ms": 500}, {"beeld": "vliegers_slaap#0", "ms": 100}]},
			{"id": "klok", "ding": "klok", "geluid": "tiktak", "zin": "Koek.", "doet": [{"beeld": "klok#2", "ms": 500}, {"beeld": "klok#3", "ms": 1000}, {"beeld": "klok#2", "ms": 400}, {"beeld": "klok#0", "ms": 100}],
				"derde_zin": "Sst. De bakker slaapt. Koek.", "derde": [{"beeld": "klok#2", "ms": 700}, {"beeld": "klok#3", "ms": 1500}, {"beeld": "klok#2", "ms": 600}, {"beeld": "klok#0", "ms": 100}]},
			{"id": "kar", "ding": "kar", "geluid": "krak", "zin": "Vannacht ben ik een bed, en nog op wielen ook.", "doet": [{"schud": 2}, {"hop": 2}, {"geluid": "gaap"}, {"schud": 1}],
				"derde_zin": "Welterusten. Kies maar een hoed als kussen.", "derde": [{"schud": 1}, {"geluid": "rommel"}, {"hop": 4}, {"schud": 2}, {"geluid": "snurk"}]},
			{"id": "boot", "ding": "boot", "geluid": "krak", "zin": "Ik dobber niet. Ik droom dat ik vaar.", "doet": [{"hop": 1}, {"wacht": 260}, {"schud": 1}, {"hop": 1}, {"geluid": "plons"}, {"wacht": 300}, {"hop": 1}]},
			{"id": "waslijn", "ding": "waslijn", "vlak": [142, 152, 84, 54], "geluid": "krak", "zin": "Pas op! Wij zijn bevroren tot planken.", "doet": [{"schud": 2}, {"geluid": "rinkel"}, {"schud": 1}, {"deeltjes": "sneeuw"}]},
			{"id": "bank", "ding": "bank", "geluid": "krak", "zin": "Zij zitten allemaal en ik sta. Zo is het eerlijk verdeeld.", "doet": [{"schud": 1}, {"geluid": "tjilp"}, {"wacht": 300}, {"schud": 1}]},
			{"id": "plas", "ding": "plas", "geluid": "tinkel", "zin": "Ik ben de maan. Ik lig even plat.", "doet": [{"beeld": "plas#1", "ms": 300}, {"beeld": "plas#0", "ms": 300}, {"beeld": "plas#1", "ms": 700}, {"beeld": "plas#0", "ms": 100}, {"deeltjes": "ster"}]},
			{"id": "sneeuwplek", "ding": "sneeuwplek", "geluid": "tinkel", "zin": "Wees gegroet, ster. En jij. En jij daar ook.", "doet": [{"beeld": "sneeuwplek_kast#1", "ms": 500}, {"beeld": "sneeuwplek_kast#0", "ms": 400}, {"deeltjes": "ster"}, {"beeld": "sneeuwplek_kast#1", "ms": 500}, {"beeld": "sneeuwplek_kast#0", "ms": 400}]}],
		"verstop": [
			{"id": "achter_stoel", "x": 42, "z": 91, "y": 0, "achter": ""},
			{"id": "bij_mand", "x": 38, "z": 66, "y": 0, "achter": ""},
			{"id": "onder_boot", "x": 104, "z": 82, "y": 0, "achter": ""},
			{"id": "bij_sneeuwdier", "x": 92, "z": 38, "y": 0, "achter": ""},
			{"id": "achter_put", "x": 48, "z": 38, "y": 0, "achter": ""},
			{"id": "bij_bed_tuur", "x": 36, "z": 27, "y": 0, "achter": ""}],
	}

var na := false

func bouw() -> void:
	if Jaar.nu == "":                                                                    # de gewone plaat is ook winter, met een merkje: dit is de nacht
		Jaar.zet("winter", map)
		Jaar.regels = Jaar.regels.merged({"nachtstand": true})
	na = Mod.na()
	_voxels.clear()                                                                       # de voorraad kent alleen het jaargetijde, niet welke van de twee standen
	_platen.clear()
	maat(270, 360, Vector2i(135, 96))
	tint = Vector3(0.80, 0.85, 0.90)                                                    # meer blauw dan 0,90 loopt over op witte sneeuw
	_ver_weg()
	# --- de grond: sneeuw, een geveegd pad van leien om de put heen en over het gangpad, een stoep langs de huizen
	grond("sneeuw", 92)
	pad([[-6, -8], [4, 4], [18, 18], [32, 34]], 17, "eigen/keien", {"rafel": 0.25, "ruw": 1.5})
	vlak(ovaal(57, 63, 25, 25).ruw(2.0), "eigen/keien", {"rafel": 0.25})
	pad([[48, 52], [62, 66], [84, 82], [108, 104], [104, 128], [92, 150], [84, 172]], 40, "eigen/keien", {"rafel": 0.25, "ruw": 3.0})
	pad([[84, 60], [100, 76], [128, 88]], 26, "eigen/keien", {"rafel": 0.25, "ruw": 3.0})
	_gevels()
	_rij()
	_midden()
	_links()
	_rechts()
	_licht()
	if not avond: _avondplaten()
	# wie maar een beeldje heeft, heet in het verhaal zonder nummer: mus_slaapt_1, was_kleed_1, botbord, sneeuwlantaarn ...
	for n: String in platen.keys():
		if n.ends_with("#0") and not platen.has(n.trim_suffix("#0")) and (not platen.has(n.trim_suffix("0") + "1") or n in ["botbord#0", "brilbord#0", "zaalbord#0", "hoopje#0"]): verschoven(n.trim_suffix("#0"), n, Vector2i.ZERO)

func _gevels() -> void:
	var g := {"los": false}
	zet("gevel", 0, 48, g.merged({"p": {"om": true, "breed": 27, "hoog": 21, "top": "tuit", "muur": Palet.LILA, "dak": Palet.DAKPAN, "luik": Palet.MINT, "zaad": 4, "deur": -1, "ramen": [[8, 8, 10, 9]]}}))
	zet("gevel", 0, 27, g.merged({"p": {"om": true, "breed": 21, "hoog": 27, "top": "klok", "muur": Palet.MINT, "dak": Palet.BLAUW, "luik": Palet.BLAUW, "zaad": 3, "schoorsteen": true, "ramen": [[6, 15, 9, 9]]}}))
	zet("gevel", 0, 11, g.merged({"p": {"om": true, "breed": 16, "hoog": 28, "top": "trap", "muur": [Palet.GEEL[0], Palet.GEEL[0], Palet.PLEISTER[2]], "dak": Palet.DAKPAN, "zaad": 2, "krakeling": true}}))
	zet("gevel", 17, 0, g.merged({"p": {"breed": 28, "hoog": 27, "top": "trap", "muur": Palet.BAKSTEEN, "dak": Palet.LILA, "luik": Palet.BLAUW, "zaad": 5, "ramen": [[9, 15, 10, 9]]}}))
	zet("gevel", 45, 0, g.merged({"p": {"breed": 22, "hoog": 23, "top": "klok", "muur": Palet.PLEISTER, "dak": Palet.DAKPAN, "luik": Palet.MINT, "zaad": 6, "ramen": [[6, 14, 9, 8]]}}))
	zet("gevel", 67, 0, g.merged({"p": {"breed": 26, "hoog": 21, "top": "tuit", "muur": Palet.MINT, "dak": Palet.LILA, "luik": Palet.LILA, "zaad": 8, "schoorsteen": true, "ramen": [[4, 9, 9, 8]]}}))
	ding("raamlicht", "raamlicht", 1, 19, 2, {"y": 11, "ver": true, "ms": 700, "schaduw": false})

## De rij bedden langs de huizen, van links naar rechts.
func _rij() -> void:
	var los := {"lus": false, "schaduw": true}
	_bed("bed_tinus", 1, 32, {"naam": "tinus", "wie": ["tinus"]}, 2)
	beeldje("bed_tinus_rinkel", "bed", {"naam": "tinus", "wie": ["tinus"], "rinkel": true})
	ding("bed_soes", "kussens", 3, 46, 2, {"als": "bed_soes", "ms": 1100, "blok": [2, 41, 20, 51], "schaduw": false})
	for s in ["leeg", "op"]: beeldje("bed_soes_" + s, "kussens", {"stand": s})
	_bed("bed_wol", 1, 59, {"naam": "wol", "b": 17, "wie": ["wolle", "dot"]}, 2)
	beeldje("bed_wol_dot", "bed", {"naam": "wol", "b": 17, "wie": ["dot"]})                  # Wolle is bij jou op bezoek
	_bed("bed_tuur", 32, 1, {"naam": "tuur", "om": true, "stand": "leeg", "brief": true}, 1)
	beeldje("bed_tuur_kaal", "bed", {"naam": "tuur", "om": true, "stand": "leeg", "brief": true, "kussen": false})
	for k in 2: beeldje("bed_tuur_slaapt#%d" % k, "bed", {"naam": "tuur", "om": true, "wie": ["uil"], "beeld": k, "altijd": true})
	_bed("bed_kluit", 45, 1, {"naam": "kluit", "om": true, "wie": ["kluit"]}, 2)
	_bed("bed_brom", 60, 1, {"naam": "brom", "om": true, "b": 17, "stand": "leeg"}, 1)
	for k in 2: beeldje("bed_brom_bult#%d" % k, "bed", {"naam": "brom", "om": true, "b": 17, "wie": ["beer"], "kort": true, "beeld": k})
	beeldje("bed_brom_op", "bed", {"naam": "brom", "om": true, "b": 17, "wie": ["beer"], "stand": "op"})
	ding("ebbe", "ebbe", 77, 17, 2, {"ms": 1300, "blok": [70, 8, 86, 24]})
	beeldje("ebbe_op", "ebbe", {"stand": "op"})
	ding("sneeuwplek", "sneeuwplek", 20, 6, 2, {"als": "sneeuwplek_kast", "ms": 900, "p": {"soort": "kast"}})
	for s: Array in [["stoel", "stoel"], ["ballon", "ballonnen"]]: for k in 2: beeldje("ebbe_%s#%d" % [s[0], k], "ebbe", {"baan": s[1], "beeld": k})
	for s in ["tent", "kist"]: for k in 2: beeldje("sneeuwplek_%s#%d" % [s, k], "sneeuwplek", {"soort": s, "beeld": k})

func _bed(id_: String, x: float, z: float, p: Dictionary, n: int) -> void:
	var half: int = int(p.get("b", 11)) / 2
	ding(id_, "bed", x, z, n, {"als": id_, "ms": 1000 + int(x + z) * 3, "p": p, "schaduw": false, "d": 10,
		"blok": [x - half, z, x + half + 1, z + 22] if p.get("om", false) else [x, z - half, x + 22, z + half + 1]})
	if p.has("wie"):
		beeldje(id_ + "_leeg", "bed", p.merged({"stand": "leeg"}, true))
		beeldje(id_ + "_op", "bed", p.merged({"stand": "op"}, true))

func _midden() -> void:
	ding("put", "put", PUT[0], PUT[1], 4, {"lus": false, "blok": [46, 52, 68, 74]})
	dingen[-1]["vlak"] = [86, 172, 74, 64]                     # de stenen rand: op het dak zitten de vliegers en de haan
	ding("haan", "haan", PUT[0], PUT[1], 3, {"y": 36, "d": 14, "lus": false, "blok": false, "schaduw": false})
	ding("vliegers", "vliegers", PUT[0] + 9, PUT[1] + 9, 2, {"als": "vliegers_slaap", "y": 27, "d": 16, "ms": 1100, "blok": false, "schaduw": false})
	dingen[-1]["vlak"] = [95, 160, 58, 34]                     # met het derde vogeltje in het midden: ernaast zit de put
	for k in 2: beeldje("haan_kraait#%d" % k, "haan", {"beeld": 3 + k})
	beeldje("vliegers_leeg", "vliegers", {"leeg": true})
	ding("kopje", "kopje", PUT[0] + 5, PUT[1] + 6, 3, {"y": 13, "d": 12, "ms": 380, "blok": false, "schaduw": false})
	ding("sporen", "sporen", 78, 82, 1, {"ver": true, "schaduw": false})
	# --- de was
	ding("waslijn", "waspaal", PAAL[0], PAAL[1], 1, {"als": "waslijn", "blok": [105, 62, 108, 65]})
	var t := 0.115
	for q: Array in [["kleed_1", "was_kleed", {"scheef": 1}], ["broek_1", "was_broek", {"kleur": "blauw"}], ["kleed_2", "was_kleed", {"scheef": -1}], ["broek_2", "was_broek", {"kleur": "mint", "schop": true}], ["kleed_3", "was_kleed", {"scheef": 0}]]:
		var dx := roundi(Mod.LIJN[0] * t)
		var dy: int = Mod.TOP + roundi(Mod.LIJN[1] * t + sin(PI * t) * Mod.LIJN[2])
		ding(q[0], q[1] if not na else "niets", PAAL[0], PAAL[1], 1, {"als": "was_" + q[0], "d": 1 + t, "schaduw": false, "blok": false, "p": q[2].merged({"dx": dx, "dy": dy})})
		t += 0.152
	ding("zaalbord", "zaalbord", PAAL[0], PAAL[1], 1, {"y": 24, "d": 4, "als": "zaalbord", "blok": false, "schaduw": false})
	beeldje("zaalbord#1", "zaalbord", {"beeld": 1})
	# --- de bank met de mussen, en de plas
	ding("bank", "bank", 89, 115, 1, {})
	for q: Array in [["mus_1", -7, {"kleur": "bruin", "bel": 1}], ["mus_2", 0, {"kleur": "grijs", "om": true}], ["mus_3", 6, {"kleur": "rood"}]]:
		ding(q[0], "mus" if not na else "niets", 89 + q[1], 115, 1, {"als": "mus_slaapt_" + q[0].right(1), "p": q[2], "y": 8, "d": 14, "blok": false, "schaduw": false})
		beeldje("mus_kijkt_" + q[0].right(1), "mus", q[2].merged({"kijk": true}))
	ding("plas", "plas", 112, 92, 2, {"ver": true, "ms": 900, "schaduw": false})
	for k in 2: beeldje("plas_nacht#%d" % k, "plas", {"beeld": k, "diep": true, "nacht": true})
	ding("stoeltje", "stoeltje", 70, 82, 1, {})
	ding("hoopje", "hoopje", 78, 73, 5, {"lus": false})
	beeldje("hoopje_slaap", "hoopje_slaap")

func _links() -> void:
	ding("leunstoel", "zetel", STOEL[0], STOEL[1], 1, {"als": "leunstoel", "d": -8, "p": {"kant": 0}})
	ding("leunstoel_voor", "zetel", STOEL[0], STOEL[1], 1, {"als": "leunstoel_voor", "d": 8, "p": {"kant": 1}, "schaduw": false})
	ding("brilbord", "brilbord", 51, 99, 1, {"als": "brilbord", "blok": false})
	for k in 2: beeldje("brilbord#%d" % (k + 1), "brilbord", {"glans": k + 1})
	beeldje("brilbord_r", "brilbord", {"r": true})
	ding("mand_achter", "mand", MAND[0], MAND[1], 1, {"als": "mand_achter", "d": -14, "p": {"kant": 0}, "blok": [9, 61, 31, 83]})
	for k in 2: beeldje("mand_bult#%d" % k, "mand", {"kant": 0, "bult": true, "beeld": k})
	beeldje("mand_op", "mand", {"kant": 0, "op": true})
	ding("mand", "mand", MAND[0], MAND[1], 1, {"als": "mand", "d": -4, "p": {"kant": 1}, "schaduw": false, "blok": false})
	beeldje("mand_leunt", "mand", {"kant": 1, "leunt": true})
	ding("klok", "klok", MAND[0] - 9, MAND[1] - 7, 2, {"y": 4, "d": 0, "ms": 700, "blok": false, "schaduw": false})
	for k in [2, 3]: beeldje("klok#%d" % k, "klok", {"beeld": k})
	ding("tent", "tentje", TENT[0], TENT[1], 1, {"als": "tent", "d": 17, "blok": [34, 91, 53, 108]})
	for k in 2: beeldje("tent_bult#%d" % k, "tentje", {"bult": true, "beeld": k})
	beeldje("tent_op", "tentje", {"op": true})
	beeldje("tent_leunt", "tentje", {"leunt": true})
	ding("sla", "sla", 66, 124, 4, {"lus": false})
	ding("bedlamp", "lantaarn", BEDLAMP[0], BEDLAMP[1], 1, {"p": {"klein": true, "aan": not na}, "blok": false})      # een nachtlampje bij de linkerrij: daar was het te donker
	ding("lamppaal", "lamppaal", 81, 142, 1, {"blok": [80, 141, 83, 144]})

func _rechts() -> void:
	ding("kar_achter", "karbed", KAR[0], KAR[1], 1, {"als": "kar_achter", "d": -30, "p": {"kant": 0}, "schaduw": false, "blok": false})
	for k in 2: beeldje("kar_bult#%d" % k, "karbed", {"kant": 0, "bult": true, "beeld": k})
	beeldje("kar_op", "karbed", {"kant": 0, "op": true})
	ding("kar", "karbed", KAR[0], KAR[1], 1, {"als": "kar", "p": {"kant": 1}, "blok": [138, 95, 170, 112]})
	ding("boot_achter", "boot", BOOT[0], BOOT[1], 1, {"als": "boot_achter", "d": -14, "p": {"kant": 0}, "schaduw": false, "blok": false})
	for k in 2: beeldje("boot_bult#%d" % k, "boot", {"kant": 0, "bult": true, "beeld": k})
	beeldje("boot_op", "boot", {"kant": 0, "op": true})
	ding("boot", "boot", BOOT[0], BOOT[1], 1, {"als": "boot", "p": {"kant": 1}, "blok": [107, 66, 140, 83]})
	ding("botbord", "botbord", BOOT[0], BOOT[1], 1, {"als": "botbord", "d": 14, "blok": false})
	beeldje("botbord_hoed", "botbord", {"hoed": true})
	beeldje("bootbord", "botbord", {"o": true})
	for k in 2: beeldje("botbord#%d" % (k + 1), "botbord", {"glans": k + 1})
	# --- jouw dier van sneeuw, met de stallantaarn
	var hoog := {"lijf": 0.0, "kop": 0.2, "buik": 0.3, "hoed": 0.4}
	var eerst := {"lijf": "rond", "kop": "oren", "buik": "zaadje", "hoed": "muts"}
	for deel: String in hoog:
		ding("sneeuwdier" if deel == "lijf" else "sneeuwdier_" + deel, "dier_" + deel, DIER[0], DIER[1], 1, {"als": "%s_%s" % [deel, eerst[deel]], "p": {"soort": eerst[deel]}, "d": hoog[deel], "schaduw": deel == "lijf", "blok": deel == "lijf"})
		for soort: String in SOORTEN[deel]: if soort != eerst[deel]: beeldje("%s_%s" % [deel, soort], "dier_" + deel, {"soort": soort})
	ding("sneeuwlantaarn", "lantaarn", DIER[0] - 2, DIER[1] + 7, 1, {"als": "sneeuwlantaarn", "y": 11, "p": {"klein": true, "aan": not na}, "blok": false, "schaduw": false})
	beeldje("sneeuwlantaarn_uit", "lantaarn", {"klein": true, "aan": false})

func _licht() -> void:
	lichtje(4, 19, 12, 78)
	lichtje(DIER[0] + 1, DIER[1] + 9, 12, 84)
	lichtje(90, 142, 16, 86)
	lichtje(BEDLAMP[0], BEDLAMP[1], 5, 62)
	# twee grote plassen manlicht, blauw en zacht: over de rij bedden en over het gangpad. Zo zie je alles, en blijft het nacht.
	var maan := Color(0.0, 0.20, 1.0)
	lichtje(36, 34, 8, 132, Color(0.16, 0.32, 1.0))
	lichtje(108, 88, 0, 104, maan)
	lichtje(20, 84, 6, 84, Color(0.16, 0.32, 1.0))

func _ver_weg() -> void:
	var nacht: Array = [Color("#45559F"), Color("#4F61AD"), Color("#5D71BC"), Color("#7086CA"), Color("#8A9FD8"), Color("#A9BBE6")]
	lucht("winter", 96, {"zon": Vector2i(166, 27)} if not avond else {"maan": Vector2i(166, 27), "avond": nacht})      # links naast de maan blijft de lucht leeg: daar komt het sterrenbeeld van het kind
	verte("heuvels/sneeuw", 98, 26, {"nevel": 0.2, "zaad": 6, "schuif": 60})
	verte("bos/den", 100, 9, {"zaad": 8, "schuif": 30, "nevel": 0.2})
	na_grond(_kasteel)

func _ver_punt(x: int, y: int, k: Color) -> void:
	if x < 0 or x >= b or y < 0: return
	punt(x, y, k)

## Het oude kasteel in de verte, met de ronde koepel van de sterrenwacht erachter op de heuvel. (x, y) = midden van de voet.
func _kasteel() -> void:
	var m := Vector2i(141, 92)
	var steen: Array = Palet.STEEN
	for x in range(-34, 35):                                                             # de heuvel eronder
		for y in range(roundi(m.y - 7.0 + x * x * 0.011), m.y + 6): _ver_punt(m.x + x, y, S_[1] if x > 4 else S_[2])
	for x in range(-9, 10):                                                              # de koepel, met een spleet
		for y in range(-9, 1):
			if Vector2(x, y * 1.05).length() < 9.2: _ver_punt(m.x + 13 + x, m.y - 14 + y, (Palet.BLAUW[2] if x > 2 else Palet.BLAUW[3]) if not (x in [2, 3] and y < -1) else Palet.LICHT_D)
		for y in range(1, 9): _ver_punt(m.x + 13 + x, m.y - 14 + y, WIT_[0] if x > 2 else WIT_[2])
	for q: Array in [[-20, -8, -10, true], [-9, 1, -16, true], [-24, -17, -20, true], [0, 9, -28, false]]:
		for x in range(q[0], q[1]):
			for y in range(int(q[2]) - (2 if q[3] and posmod(x - int(q[0]), 4) < 2 else 0), 3):
				var t: float = float(x - q[0]) / (q[1] - q[0])
				var kl: Color = steen[1] if t > 0.6 else (steen[2] if t > 0.25 else steen[3])
				_ver_punt(m.x + x, m.y + y, S_[0] if y <= int(q[2]) and q[3] else kl)
	for y in 10: for x in range(-1 - y / 2, 2 + y / 2): _ver_punt(m.x + 4 + x, m.y - 38 + y, S_[0] if y < 6 else Palet.DAKPAN[2 if x > 0 else 3])
	for q in [[3, -22], [-5, -10], [-21, -14]]: for y in 4: for x in 2: _ver_punt(m.x + q[0] + x, m.y + q[1] + y, Palet.GROT[3])

## Wat in het licht staat, en wat groot in beeld komt, krijgt een nachtplaat.
func _avondplaten() -> void:
	for d in dingen:
		if not d.id in ["raamlicht", "sneeuwlantaarn", "lamppaal"]: continue
		var naam: String = d.beeld[0]
		platen[naam + "@avond"] = uitsnede(platen[naam], pixel(d.x, d.z, d.y))
		d["avond"] = naam + "@avond"
