# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wie er in het spel rondloopt. Elke regel wordt gebakken naar spel/beeld/dieren/ en spel/beeld/portretten/, een vel per <dier> of
## <dier>@<pak>. Een bijfiguur erbij: een regel hier, dan `bak.sh dieren` en `bak.sh portretten`.
## pak = kostuum (gasten_kostuum.gd, of een oud kostuum uit personeel.gd), vacht = kleuren (personeel.gd VACHT),
## trek = eigen gezicht: vlek bles sproet blos wimper wenkbrauw grijs baard snor krulsnor tand tong effen slaperig.
## doet = welke houdingen (speler, maatje, weinig; anders BIJ).
const HOOFD := ["hond", "poes", "konijn", "gans", "vos", "kangoeroe"]
const MAATJE := ["muis", "vogel", "egel", "uil"]

const ROLLEN := {
	# aflevering 1 (tmp/plan/aflevering1.json): de speler kiest een van vier, muis Komma loopt mee
	"hond@speler": {"vacht": "hond_bruin", "doet": "speler"},
	"poes@speler": {"vacht": "poes_rood", "doet": "speler"},
	"konijn@speler": {"vacht": "konijn_bruin", "doet": "speler"},
	"vos@speler": {"vacht": "vos_pool", "doet": "speler"},
	"muis@komma": {"doet": "maatje"},
	"gans@dons": {"trek": ["wimper", "blos"]},
	"gans@dons_bril": {"trek": ["wimper", "blos"]},                          # aflevering 6, de ochtend erna: haar bril op haar neus
	"kangoeroe@bakker": {"trek": ["blos"], "doet": "bakker"},
	"hond@postbode": {"trek": ["vlek", "sproet", "tong"]},
	"vos@schipper": {"trek": ["baard", "wenkbrauw", "grijs"]},
	"poes@dommel": {"trek": ["slaperig"]},
	"konijn@knol": {"trek": ["wimper", "sproet"]},
	# voor de andere plekken: elk een eigen vacht en gezicht
	"poes@molenaar": {"vacht": "poes_wit", "trek": ["wenkbrauw", "effen"], "doet": "weinig"},
	"vos@boswachter": {"vacht": "vos_zilver", "trek": ["wenkbrauw", "bles"], "doet": "weinig"},
	"uil@sterrenkijker": {"doet": "dut"},
	"kangoeroe@kermisbaas": {"vacht": "kangoeroe_grijs", "trek": ["krulsnor"], "doet": "weinig"},
	"hond@stationschef": {"vacht": "hond_zwart", "trek": ["snor", "bles"], "doet": "weinig"},
	"konijn@schatzoeker": {"vacht": "konijn_grijs", "trek": ["vlek", "tand"], "doet": "weinig"},
	"poes@imker": {"vacht": "poes_bruin", "trek": ["sproet", "blos"], "doet": "weinig"},
	"gans@opa": {"vacht": "gans_grijs", "trek": ["wenkbrauw", "grijs"], "doet": "weinig"},
}

## Houdingen per soort figuur (zie ArtGasten.HOUDINGEN).
const VOL := ["rust", "knipper", "loopA", "loopM", "loopB", "kwispelA", "kwispelB", "kijk", "praatA", "praatB", "wijs", "wuifA", "wuifB",
	"blijA", "blijB", "juichA", "juichB", "schrikA", "schrikB", "sip", "sjokA", "sjokB", "draagt", "draagtA", "draagtM", "draagtB",
	"sjouw", "sjouwA", "sjouwM", "sjouwB", "slaaptA", "slaaptB", "zit", "snuif", "hap1", "hap2", "sluipA", "sluipB", "strek", "tril", "zitsip"]
const BIJ := ["rust", "knipper", "loopA", "loopM", "loopB", "kijk", "praatA", "praatB", "wijs", "wuifA", "wuifB", "juichA", "juichB",
	"schrikA", "schrikB", "sip", "draagt", "slaaptA", "slaaptB", "zit"]
## De maatjes: alles behalve wat alleen de grote dieren doen.
const MAAT := ["rust", "knipper", "loopA", "loopM", "loopB", "kwispelA", "kwispelB", "kijk", "praatA", "praatB", "wijs", "wuifA", "wuifB",
	"blijA", "blijB", "juichA", "juichB", "schrikA", "schrikB", "sip", "sjokA", "sjokB", "draagt", "draagtA", "draagtM", "draagtB",
	"sjouw", "sjouwA", "sjouwM", "sjouwB", "slaaptA", "slaaptB", "zit", "snuif"]
const SPELER := ["rust", "knipper", "loopA", "loopM", "loopB", "kijk", "praatA", "praatB", "wijs", "wuifA", "wuifB", "blijA", "blijB",
	"juichA", "juichB", "schrikA", "schrikB", "sip", "sjokA", "sjokB", "draagt", "draagtA", "draagtM", "draagtB", "slaaptA", "slaaptB", "zit", "snuif"]
const WEINIG := ["rust", "knipper", "loopA", "loopM", "loopB", "praatA", "wuifA", "wuifB", "wijs", "sip", "schrikA", "juichA"]
## Bakker Bol woont in het verhaal: hij doet ook wat er in BIJ ontbreekt.
const BAKKER := ["kwispelA", "kwispelB", "blijA", "blijB", "sjokA", "sjokB", "draagtA", "draagtM", "draagtB", "snuif", "hap1", "hap2"]
## Een bijfiguur heeft van achteren (richting 1 en 2) alleen deze; Platen.dier pakt bij de rest vanzelf `rust`.
const ACHTER := ["rust", "knipper", "loopA", "loopM", "loopB", "kijk", "praatA", "draagt"]
## Tuur valt midden in een zin in slaap: doe("dut").
const DUT := ["dutA", "dutB"]
const BUIDEL := ["buidelA", "buidelM", "buidelB"]
const EXTRA := {"kangoeroe": BUIDEL, "gans": ["fladderA", "fladderB"], "uil": ["fladderA", "fladderB", "vliegA", "vliegB"], "vogel": ["fladderA", "fladderB", "vliegA", "vliegB"]}
## Andere namen voor dezelfde plaat.
const OOK := {"slaapt": "slaaptA", "blij": "blijA", "juich": "juichA", "schrik": "schrikA", "praat": "praatA", "wuif": "wuifA", "lig": "slaaptA"}

## Tempo van lopen, voor het spel: snelheid in voxels per tik (15 tikken per seconde), stap = lengte, wip = kunstpixels omhoog.
## Voor een dier op de oude maat (66 px); Maat.loop rekent ze om naar de maat van de wereld.
const LOOP := {
	"hond": [1.3, 0.46, 2.1], "poes": [1.3, 0.46, 2.1], "konijn": [1.5, 0.26, 5.0], "gans": [1.0, 0.60, 1.4], "vos": [1.4, 0.54, 1.6],
	"kangoeroe": [1.2, 0.42, 6.0], "egel": [1.2, 0.30, 1.2], "muis": [1.5, 0.28, 1.8], "uil": [1.2, 0.34, 3.0], "vogel": [1.4, 0.28, 3.0],
}

## [naam, dier, pak, vacht, trek, houdingen, houdingen van achteren] van iedereen.
static func alles() -> Array:
	var uit: Array = []
	for d in HOOFD: uit.append([d, d, "", "", [], VOL + EXTRA.get(d, []), VOL + EXTRA.get(d, [])])
	for d in MAATJE:
		var h: Array = (MAAT if d in ["muis", "vogel"] else BIJ) + EXTRA.get(d, [])
		uit.append([d, d, "", "", [], h, h if d in ["muis", "vogel"] else ACHTER + EXTRA.get(d, [])])
	for n: String in ROLLEN:
		var r: Dictionary = ROLLEN[n]
		var q := n.split("@")
		var h: Array = {"speler": SPELER, "maatje": MAAT, "weinig": WEINIG, "bakker": BIJ + BAKKER + BUIDEL, "dut": BIJ + DUT}.get(r.get("doet", ""), BIJ)
		uit.append([n, q[0], q[1], r.get("vacht", ""), r.get("trek", []), h, h if r.get("doet", "") in ["speler", "maatje"] else ACHTER])
	return uit
