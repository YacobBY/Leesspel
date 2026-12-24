# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De tasplaatjes: 32 x 32, recht van voren, voor alles wat je kunt oppakken. `VONDSTEN` is de lijst: naam -> het woord voor
## het kind. Dezelfde naam is ook een model (voorwerpen/vondst.gd of een andere groep), zo ligt het in de wereld.
## Iets nieuws om op te pakken: een regel in VONDSTEN, hier een functie met die naam, en een model met die naam.
const Penseel := preload("res://tas/penseel.gd")
const Palet := preload("res://kern/palet.gd")

const VONDSTEN := {
	# eten
	"taart": "de taart", "taart_hap": "de taart met een hap eruit", "taartpunt": "het stuk taart", "leeg_bord": "het lege bord",
	"koek": "de koek", "brood": "het brood", "appel": "de appel", "wortel": "de wortel", "honingpot": "de honing", "kaas": "de kaas",
	"chocomunt": "de munt van chocola",
	# speuren en op pad
	"vergrootglas": "het vergrootglas", "sleutel_goud": "de gouden sleutel", "sleutel_roest": "de oude sleutel", "sleutel_klein": "de kleine sleutel",
	"brief": "de brief", "brief_open": "de open brief", "kaartstuk1": "een stuk van de kaart", "kaartstuk2": "een stuk van de kaart",
	"kaartstuk3": "een stuk van de kaart", "kaart_heel": "de hele kaart", "treinkaartje": "het treinkaartje", "verrekijker": "de verrekijker",
	"kompas": "het kompas", "flessenpost": "de fles met een brief", "zaklamp": "de zaklamp", "zaklamp_aan": "de zaklamp", "handlantaarn": "de lantaarn",
	"handlantaarn_aan": "de lantaarn", "kaars": "de kaars", "kaars_aan": "de kaars",
	# gereedschap
	"touw": "het touw", "emmer_leeg": "de lege emmer", "emmer_vol": "de emmer met water", "schep": "de schep", "tandwiel": "het tandwiel",
	"hamer": "de hamer", "verfpot": "de pot verf", "kwast": "de kwast", "laddertje": "de kleine ladder", "visnet": "het net", "hengel": "de hengel",
	"gieter": "de gieter", "zaadjes": "de zaadjes", "zwengel": "de zwengel", "meel": "de zak meel",
	# gevonden in de natuur
	"veer": "de veer", "schelp": "de schelp", "parel": "de parel", "glinster_blauw": "de blauwe steen", "glinster_roze": "de roze steen",
	"glinster_groen": "de groene steen", "bloem": "de bloem",
	# van iemand
	"paraplu": "de paraplu", "ballon": "de ballon", "fluit": "de fluit", "belletje": "de bel", "muziekblad": "het blad met muziek", "hoed": "de hoed",
	"sjaal": "de sjaal", "bril": "de bril", "bal": "de bal", "vlieger": "de vlieger", "medaille": "de medaille", "knoop": "de knoop",
	"bolwol": "de bol wol", "kussen": "het kussen", "kroon": "de kroon", "lint": "het lintje",
	# aflevering 2
	"kaartje": "het kaartje van Dons", "stopbord": "het bord van Tinus", "steen_door": "de steen met door", "steen_buiten": "de steen met buiten",
	"blikje": "het blikje",
	# aflevering 3 (tas/afl3.gd)
	"doek": "de doek van Krul", "borden": "de borden van Krul", "schoormuts": "de muts van de schoorsteen", "brood_warm": "het hete brood", "slee": "de slee",
	"steen_binnen": "de steen met binnen",
	# aflevering 4 (tas/afl4.gd)
	"vos": "de knuffel Vos", "glas": "het glas van de kijker", "steen_later": "de steen met later", "kussen_ster": "het kussen van Tuur",
	# aflevering 5 (tas/afl5.gd)
	"steen_bericht": "de steen met bericht", "steen_bericht_thee": "de steen met bericht", "emmer_boem": "de emmer met Boem",
	"emmer_hik": "de emmer met Hik", "emmer_koor": "de emmer met twee kikkers", "brief_s": "de brief voor S", "draad": "de wol",
	"peper": "een snuf peper", "tulp": "de tulp", "brieven3": "drie brieven", "brieven2": "twee brieven",
	# aflevering 6 (tas/afl6.gd)
	"groetstenen": "de drie stenen", "lade": "de la", "postbrief": "de brief van Stoer",
}

## Waar het model anders heet dan de vondst (de naam was al van iets anders).
const MODEL := {"bal": "strandbal", "gieter": "tuingieter", "slee": "slee_klein"}

const GOUD: Array = Palet.GEEL
const IJZER: Array = Palet.STEEN
const HOUT: Array = Palet.HOUT
const PAPIER := [Color("#FFFDF6"), Color("#FFF8E8"), Color("#F9EAD2"), Color("#E6D3B8"), Color("#CDB599")]
const GLAS := [Color("#F4FCFB"), Color("#E2F6F4"), Color("#C2E9EE"), Color("#A4DAE8"), Color("#88C8DF")]
const ROEST := [Color("#E8B592"), Color("#D3936F"), Color("#B87656"), Color("#975D4B"), Color("#774B44")]
const CHOCO := [Color("#C99A78"), Color("#AD7A5C"), Color("#8E6049"), Color("#734C3F"), Color("#5B3D37")]
const INKT := Color("#5B4A55")
const WIT := Color("#FFFDF6")

static func beeld(naam: String) -> Image:
	var t := Penseel.new()
	var ik = load("res://tas/tas.gd")
	for f in ["afl3", "afl5"]:                         # een aflevering met een eigen bestand
		if naam in load("res://tas/%s.gd" % f).get_script_method_list().map(func(m: Dictionary) -> String: return m["name"]): ik = load("res://tas/%s.gd" % f)
	ik.call(naam, t)
	return t.klaar()

static func alle() -> Dictionary:
	var uit := {}
	for n: String in VONDSTEN: uit[n] = beeld(n)
	return uit

# ------------------------------------------------------------------ eten

static func _taart(t: Penseel) -> void:
	t.ov(16, 25.5, 14.5, 4.2, Palet.WITHOUT, {"toon": 1})
	t.vh([[4, 13], [28, 13], [28, 23], [25, 25.5], [20, 27], [12, 27], [7, 25.5], [4, 23]], Palet.GEEL, {"toon": 1})
	t.vh([[4, 17.5], [8, 19.5], [16, 20.5], [24, 19.5], [28, 17.5], [28, 20], [24, 22], [16, 23], [8, 22], [4, 20]], Palet.ROZE, {"toon": 0, "lijn": false, "glad": true})
	for q in [[6, 17], [10.5, 19.5], [15.5, 18.5], [20.5, 20], [25.5, 17.5]]: t.bk(q[0] - 2, 11, q[0] + 2, q[1], Palet.ROZE, {"rond": 2, "lijn": false})
	t.ov(16, 12, 12.2, 5, Palet.ROZE, {"toon": 1, "lijn": false})
	for q in [[9, 11.5], [16, 14], [23, 11.5], [16, 9]]:
		t.ov(q[0], q[1], 2.9, 2.0, Palet.WITHOUT, {"toon": 0})
		t.ov(q[0], q[1] - 2.2, 2.0, 2.0, Palet.ROOD, {"bol": true})

static func taart(t: Penseel) -> void:
	_taart(t)
	t.ov(16, 6.4, 2.6, 2.6, Palet.ROOD, {"bol": true})
	t.st([[16.5, 4.5], [18.5, 1.8]], 1.2, Palet.LOOF, {"toon": 4})

static func taart_hap(t: Penseel) -> void:
	_taart(t)
	# de hap: een punt eruit, met de snijvlakken in cake en room
	t.vh([[15.6, 11.6], [28.8, 8.6], [29.4, 21], [22.4, 28], [15.6, 20]], Palet.GEEL, {"toon": 3, "op": true, "glad": true})
	for q in [[27.6, 9.4, 4.0], [30, 13, 3.4], [23.6, 6.6, 2.6]]: t.gum(q[0], q[1], q[2])
	t.vh([[15.4, 12], [29.6, 9], [31, 24.6], [26, 27], [21.4, 25.8]], Palet.WITHOUT, {"toon": 1, "op": true, "glad": true})
	t.vh([[15.4, 12], [20.6, 16.6], [20.6, 26.6], [15.4, 21.4]], Palet.GEEL, {"toon": 2, "lijn": false, "glad": true})
	t.vh([[15.4, 12], [20.6, 16.6], [20.6, 18.8], [15.4, 14.2]], Palet.ROZE, {"toon": 2, "lijn": false, "glad": true})
	t.vh([[15.4, 16.4], [20.6, 21], [20.6, 23], [15.4, 18.4]], Palet.ROZE, {"toon": 0, "lijn": false, "glad": true})
	t.gum(29, 13, 6.2)
	t.gum(24, 9, 3.6)
	t.gum(24.6, 15.6, 4.0)
	t.gum(27.4, 18.4, 4.2)
	t.ov(23.6, 24.6, 7, 2.2, Palet.WITHOUT, {"toon": 0, "lijn": false, "glad": true})
	t.stip([[24, 24], [26, 25], [22, 25], [27, 23], [25, 23]], Palet.GEEL[3])

static func taartpunt(t: Penseel) -> void:
	t.ov(16, 25.5, 14.5, 4.2, Palet.WITHOUT, {"toon": 1})
	t.vh([[4, 15], [27, 11], [27, 22], [4, 26.5]], Palet.GEEL, {"toon": 1})
	t.vh([[4, 19], [27, 15], [27, 17.5], [4, 21.8]], Palet.ROZE, {"toon": 0, "lijn": false, "glad": true})
	t.vh([[4, 15.5], [13, 6.5], [23, 6], [27.5, 11]], Palet.ROZE, {"toon": 1})
	t.vh([[4, 15.5], [27.5, 11], [27.5, 13], [4, 17.8]], Palet.ROZE, {"toon": 2, "lijn": false, "glad": true})
	t.ov(20, 9, 3.4, 2.2, Palet.WITHOUT, {"toon": 0})
	t.ov(20, 6, 2.8, 2.8, Palet.ROOD, {"bol": true})

static func leeg_bord(t: Penseel) -> void:
	t.ov(16, 17, 14.6, 10.6, Palet.WITHOUT, {"toon": 1})
	t.ring(16, 17, 12.6, 8.8, 1.2, Palet.BLAUW, {"toon": 1, "lijn": false, "glad": true})
	t.ov(16, 17.4, 9, 5.8, Palet.WITHOUT, {"toon": 2, "lijn": false, "glad": true})
	t.ov(16, 18.2, 8.4, 5.0, Palet.WITHOUT, {"toon": 0, "lijn": false, "glad": true})
	t.zet(10, 14, ["..a......", ".aaZ...a.", "..Z......", "......aa.", "..a...aaZ", ".....a...", ".......a."])

static func koek(t: Penseel) -> void:
	t.ov(16, 16, 13.4, 13, Palet.HOUT, {"toon": 2, "bol": true})
	for q in [[10, 10, 2.3], [19, 8, 2.0], [23, 15, 2.4], [15, 16, 2.5], [9, 19, 2.0], [19, 23, 2.4], [12.5, 25, 1.6]]: t.ov(q[0], q[1], q[2], q[2] * 0.85, CHOCO, {"toon": 2})
	t.stip([[14, 6], [6, 15], [25, 21], [20, 18], [14, 21], [23, 10]], Palet.HOUT[4])

static func brood(t: Penseel) -> void:
	t.ov(16, 17.6, 14.8, 8.8, Palet.HOUT, {"toon": 2, "bol": true, "hoek": -14})
	t.vh([[2, 21], [30, 14], [31, 22], [22, 30], [4, 30]], Palet.HOUT, {"toon": 3, "op": true, "glad": true})
	t.slinger([[2.6, 22.6], [10, 24.4], [19, 22.6], [29.4, 15.4]], 1.6, [Palet.HOUT[2]], {"op": true, "glad": true})
	for x in [7.6, 14, 20.4]:
		t.st([[x, 18.4 - (x - 7) * 0.24], [x + 4, 11.4 - (x - 7) * 0.24]], 3.0, Palet.PLEISTER, {"toon": 1})

static func appel(t: Penseel) -> void:
	t.st([[16, 11], [16.5, 6], [18, 3]], 2.0, HOUT, {"toon": 4})
	t.ov(11.8, 18.5, 8.6, 10, Palet.ROOD, {"bol": true})
	t.ov(20.2, 18.5, 8.6, 10, Palet.ROOD, {"bol": true, "lijn": false, "toon": 1})
	t.ov(16, 9.8, 4, 1.8, Palet.ROOD, {"toon": 3, "op": true, "glad": true})
	t.st([[16, 10], [16.5, 6]], 2.0, HOUT, {"toon": 4, "lijn": false})
	t.ov(22.5, 5.6, 4.6, 2.3, Palet.LOOF, {"hoek": -22, "toon": 2})
	t.bk(22, 13, 25, 16, [WIT], {"rond": 1, "lijn": false})

static func wortel(t: Penseel) -> void:
	for q in [[17, 2], [23, 1.8], [28, 5], [29, 11]]: t.st([[21, 11], [q[0], q[1]]], 3.0, Palet.LOOF, {"toon": 2})
	t.vh([[16, 8.5], [20, 8], [24, 12], [23.5, 16], [16, 23], [8, 28.5], [3.5, 29], [3.5, 25], [9, 16.5]], [Color("#FFD3A0"), Color("#FBB877"), Color("#F2A05F"), Color("#DB8450"), Color("#BC6F58")], {"toon": 2})
	for q in [[14, 13, 17, 15], [19, 18, 16.5, 17], [10, 19, 13, 21], [8, 24, 10, 25.5]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.1, [Color("#DB8450")], {"lijn": false})

static func honingpot(t: Penseel) -> void:
	t.ov(16, 20, 12.5, 10.5, Palet.GEEL, {"toon": 3, "bol": true})
	t.bk(7, 7, 25, 11.5, Palet.HOUT, {"rond": 2, "toon": 2})
	t.vh([[8, 11], [24, 11], [23.6, 16], [21.6, 16], [21, 13.5], [18, 13.5], [17, 19], [14.4, 19], [13.6, 14], [11, 14], [10.4, 17], [8.4, 17]], Palet.GEEL, {"toon": 1})
	t.bk(9, 19.5, 23, 27, PAPIER, {"rond": 1.5, "toon": 1})
	t.ov(16, 23.5, 3.6, 2.6, Palet.GEEL, {"toon": 2, "glad": true})
	t.stip([[14, 22], [14, 23], [14, 24], [17, 22], [17, 23], [17, 24]], INKT)
	t.stip([[14, 20], [15, 20], [17, 20], [18, 20]], Palet.BLAUW[1])
	t.st([[19, 7], [26, 1.8]], 2, HOUT, {"toon": 3})

static func kaas(t: Penseel) -> void:
	t.vh([[2.5, 16], [20, 6], [29, 10.5], [29, 16]], Palet.GEEL, {"toon": 0})
	t.vh([[2.5, 16], [29, 16], [29, 26.5], [2.5, 26.5]], Palet.GEEL, {"toon": 2, "lijn": false})
	t.st([[3, 15.8], [29, 15.8]], 1.0, [Palet.GEEL[0]], {"lijn": false})
	for q in [[9, 21, 2.6], [17.5, 23, 2.0], [23.5, 19.8, 2.4], [15, 18.6, 1.3]]: t.ov(q[0], q[1], q[2], q[2] * 0.9, Palet.GEEL, {"toon": 4, "lijn": false, "glad": true})
	for q in [[20, 10, 2.6, 1.3], [24.5, 13, 1.8, 1.0], [13.5, 13.2, 1.6, 0.9]]: t.ov(q[0], q[1], q[2], q[3], Palet.GEEL, {"toon": 2, "lijn": false, "glad": true})

static func chocomunt(t: Penseel) -> void:
	t.ov(16, 16, 13.4, 13.4, Palet.GEEL, {"toon": 2})
	t.ring(16, 16, 11.4, 11.4, 1.4, Palet.GEEL, {"toon": 4, "lijn": false, "glad": true})
	# een pootje als stempel
	t.ov(16, 20, 4.4, 3.4, Palet.GEEL, {"toon": 4, "lijn": false, "glad": true})
	for q in [[10.6, 15.6], [14, 12], [18.6, 12], [21.6, 15.6]]: t.ov(q[0], q[1], 1.7, 2.1, Palet.GEEL, {"toon": 4, "lijn": false, "glad": true})
	# het papiertje is open: chocola
	t.gum(27.5, 27, 6.5)
	t.ov(23.5, 23.5, 5.5, 5.5, CHOCO, {"toon": 2, "bol": true})
	t.vh([[18, 28], [19.5, 22.5], [24, 18.5], [28.6, 18.6], [25.5, 21], [23, 23], [21, 27]], Palet.GEEL, {"toon": 1})

# ------------------------------------------------------------------ speuren en op pad

static func vergrootglas(t: Penseel) -> void:
	t.st([[19, 19], [27, 27]], 5, HOUT, {"toon": 3})
	t.st([[18.5, 18.5], [21, 21]], 3.4, GOUD, {"toon": 3})
	t.ov(12.5, 12.5, 10.6, 10.6, GOUD, {"toon": 2})
	t.ov(12.5, 12.5, 7.8, 7.8, GLAS, {"toon": 2})
	t.st([[8, 13], [13, 8]], 2, [WIT], {"lijn": false})
	t.st([[11, 15.5], [15.5, 11]], 1.0, [WIT], {"lijn": false})

static func _sleutel(t: Penseel, rij: Array) -> void:
	t.st([[13, 19], [27, 5]], 3.4, rij, {"toon": 2})
	t.st([[24, 8], [28, 12]], 3.2, rij, {"toon": 2, "lijn": false})
	t.st([[20.5, 11.5], [23.5, 14.5]], 3.2, rij, {"toon": 2, "lijn": false})
	t.ring(9.5, 22.5, 7.6, 7.6, 3.4, rij, {"toon": 2, "lijn": false})

static func sleutel_goud(t: Penseel) -> void:
	_sleutel(t, GOUD)
	t.zet(23, 20, [".w.", "wlw", ".w."])

static func sleutel_roest(t: Penseel) -> void:
	_sleutel(t, ROEST)
	t.stip([[5, 21], [6, 20], [12, 27], [16, 17], [17, 16], [22, 9], [26, 6], [26, 11], [9, 16], [14, 23]], ROEST[4])
	t.stip([[8, 28], [19, 13], [13, 18], [4, 24]], ROEST[0])

static func sleutel_klein(t: Penseel) -> void:
	t.st([[13, 18], [22.6, 8.4]], 2.6, IJZER, {"toon": 1})
	t.st([[20.8, 10.2], [23.4, 12.8]], 2.4, IJZER, {"toon": 2, "lijn": false})
	t.st([[17.4, 13.6], [19.6, 15.8]], 2.4, IJZER, {"toon": 2, "lijn": false})
	t.ov(10.4, 20.6, 5.6, 5.6, IJZER, {"toon": 1, "lijn": false})
	t.ov(10.4, 20.6, 2.9, 2.9, Palet.ROZE, {"toon": 2})
	t.stip([[11, 19]], WIT)

static func brief(t: Penseel) -> void:
	t.bk(2.5, 7, 29.5, 26, PAPIER, {"rond": 1.5, "toon": 1})
	t.st([[3.5, 25], [13, 16]], 1.2, [PAPIER[4]], {"lijn": false})
	t.st([[28.5, 25], [19, 16]], 1.2, [PAPIER[4]], {"lijn": false})
	t.vh([[3, 7.4], [29, 7.4], [16, 19]], PAPIER, {"toon": 2})
	t.ov(16, 17, 4.2, 4.2, Palet.ROOD, {"toon": 2, "bol": true})
	t.zet(14, 15, ["r..r", "rrrr", ".rr."], {"r": Palet.ROOD[0]})

static func brief_open(t: Penseel) -> void:
	t.vh([[2.5, 14], [16, 3], [29.5, 14]], PAPIER, {"toon": 4})
	t.bk(6, 3, 26, 24, PAPIER, {"rond": 1, "toon": 1})
	for q in [[9, 6.5, 20], [9, 9.5, 23], [9, 12.5, 18]]: t.st([[q[0], q[1]], [q[2], q[1]]], 1.2, [Palet.BLAUW[4]], {"lijn": false})
	t.vh([[2.5, 13], [16, 22], [29.5, 13], [29.5, 28.5], [2.5, 28.5]], PAPIER, {"toon": 2})
	t.st([[3.5, 28], [13, 20.5]], 1.2, [PAPIER[4]], {"lijn": false})
	t.st([[28.5, 28], [19, 20.5]], 1.2, [PAPIER[4]], {"lijn": false})

## De kaart is 24 x 24; stuk 1 = links, 2 = midden, 3 = rechts met het kruis. Samen vormen ze kaart_heel.
static func _kaart(t: Penseel, x0: float, x1: float, dx: float) -> void:
	var rand := func(x: float, zaad: int) -> Array:
		var uit: Array = []
		for i in 9: uit.append([x + dx + ([0.0, 1.3, -0.8, 0.9, -1.4, 0.6, 1.4, -1.0, 0.0][(i + zaad) % 9] if x > 2.0 and x < 30.0 else (i % 2) * 0.6), 4.0 + i * 3.0])
		return uit
	var links: Array = rand.call(x0, 0)
	var rechts: Array = rand.call(x1, 0)
	rechts.reverse()
	t.vh(links + rechts, Palet.ZAND, {"toon": 1})
	var o := {"op": true, "glad": true, "lijn": false}
	t.vh([[1 + dx, 3], [11 + dx, 3], [9 + dx, 8], [5 + dx, 11], [1 + dx, 11]], Palet.WATER, o.merged({"toon": 2}))
	t.st([[1 + dx, 11.5], [5.4 + dx, 11.4], [9.6 + dx, 8], [11.6 + dx, 3]], 1.0, [Palet.WATER[4]], o)
	t.vh([[12 + dx, 15], [16 + dx, 7], [18 + dx, 11], [19.6 + dx, 9], [22 + dx, 15]], Palet.LOOF, o.merged({"toon": 2}))
	t.st([[12 + dx, 15], [16 + dx, 7], [18 + dx, 11], [19.6 + dx, 9], [22 + dx, 15]], 1.0, [Palet.LOOF[4]], o)
	for q in [[4, 23], [6, 21.5], [8.4, 21], [10.8, 21.6], [13, 22.6], [15.4, 22.6], [17.6, 21.4], [19.6, 20], [21.8, 19.2], [24, 18.6]]: t.ov(q[0] + dx, q[1], 1.0, 1.0, [Palet.AARDE[4]], o)
	t.st([[25 + dx, 15.5], [29 + dx, 20]], 1.8, [Palet.ROOD[3]], o)
	t.st([[29 + dx, 15.5], [25 + dx, 20]], 1.8, [Palet.ROOD[3]], o)

static func kaartstuk1(t: Penseel) -> void: _kaart(t, 2, 11, 9.5)
static func kaartstuk2(t: Penseel) -> void: _kaart(t, 11, 21, 0)
static func kaartstuk3(t: Penseel) -> void: _kaart(t, 21, 30, -9.5)
static func kaart_heel(t: Penseel) -> void:
	_kaart(t, 2, 30, 0)
	for x in [11, 21]: t.st([[x, 4], [x + 0.6, 12], [x - 0.6, 20], [x, 28]], 1.0, [Palet.ZAND[4]], {"op": true, "glad": true, "lijn": false})

static func treinkaartje(t: Penseel) -> void:
	t.bk(1.8, 9, 30.2, 24, Palet.GEEL, {"rond": 1.5, "toon": 1})
	for y in [10, 13, 16, 19, 22]: t.stip([[23, y], [23, y + 1]], Palet.GEEL[4])
	t.gum(1.5, 16.5, 2.2)
	t.gum(30.5, 16.5, 2.2)
	# een locomotief
	var i := [Palet.BLAUW[4]]
	t.bk(6, 11, 11, 19, i, {"lijn": false})
	t.bk(10, 14, 19, 19, i, {"lijn": false})
	t.bk(15.5, 11, 18, 15, i, {"lijn": false})
	t.bk(7, 12, 10, 15, [Palet.GEEL[0]], {"lijn": false})
	for x in [8, 13, 18]: t.ov(x, 20, 1.9, 1.9, [Palet.ROOD[3]], {"lijn": false})
	t.stip([[25, 12], [26, 12], [27, 12], [25, 14], [26, 14], [25, 20], [26, 20], [27, 20]], Palet.GEEL[4])

static func verrekijker(t: Penseel) -> void:
	for s in [-1, 1]:
		t.vh([[16 + s * 3, 5], [16 + s * 8, 5], [16 + s * 13.6, 23], [16 + s * 3, 23]], Palet.BLAUW, {"toon": 4})
		t.bk(16 + (3 if s > 0 else -8.6), 2.5, 16 + (8.6 if s > 0 else -3), 7, Palet.STEEN, {"rond": 1, "toon": 4})
		t.ov(16 + s * 8, 23.5, 6.6, 5.6, Palet.BLAUW, {"toon": 3})
		t.ov(16 + s * 8, 24, 4.4, 3.6, GLAS, {"toon": 3, "glad": true})
		t.stip([[16 + s * 8, 22], [17 + s * 8, 22], [18 + s * 8, 23]], WIT)
	t.bk(13, 10, 19, 15, Palet.GEEL, {"rond": 1, "toon": 3})

static func kompas(t: Penseel) -> void:
	t.ring(16, 4.2, 3.4, 3.2, 1.6, GOUD, {"toon": 3})
	t.ov(16, 18, 12.6, 12.6, GOUD, {"toon": 2})
	t.ov(16, 18, 9.8, 9.8, PAPIER, {"toon": 1})
	t.stip([[15, 9], [16, 9], [15, 26], [16, 26], [7, 17], [7, 18], [24, 17], [24, 18]], INKT)
	t.vh([[22, 11.6], [18.4, 20], [14, 16]], Palet.ROOD, {"toon": 2, "glad": true, "lijn": false})
	t.vh([[10, 24.4], [18.4, 20], [14, 16]], Palet.BLAUW, {"toon": 4, "glad": true, "lijn": false})
	t.ov(16.2, 18, 1.3, 1.3, [Palet.GEEL[3]], {"lijn": false})

static func flessenpost(t: Penseel) -> void:
	t.bk(12.5, 1.6, 19.5, 6, HOUT, {"rond": 1, "toon": 2, "hoek": 0})
	t.vh([[12, 5], [20, 5], [20, 11], [25, 15.5], [25, 29], [23.5, 30.4], [8.5, 30.4], [7, 29], [7, 15.5], [12, 11]], Palet.MINT, {"toon": 1})
	t.bk(11, 5, 21, 7.6, Palet.MINT, {"rond": 1, "toon": 2})
	t.bk(11, 14.5, 21, 28, PAPIER, {"rond": 1, "toon": 2, "hoek": 8})
	t.bk(9.6, 18.6, 22, 22, Palet.ROOD, {"toon": 2, "hoek": 8})
	t.st([[9.4, 17], [9.4, 26]], 1.4, [WIT], {"lijn": false})
	t.st([[14, 8.4], [14, 11]], 1.2, [WIT], {"lijn": false})

static func zaklamp(t: Penseel) -> void:
	t.st([[7, 25], [18, 14]], 7.4, Palet.ROOD, {"toon": 2})
	t.vh([[14, 12], [19, 4.6], [27.4, 13], [20, 18]], Palet.ROOD, {"toon": 1})
	t.ov(23.2, 8.8, 6.4, 3.4, IJZER, {"hoek": 45, "toon": 1})
	t.ov(23.6, 8.4, 4.4, 2.0, GLAS, {"hoek": 45, "toon": 3, "lijn": false, "glad": true})
	t.st([[10, 20], [12, 18]], 2.2, Palet.GEEL, {"toon": 2})
	t.st([[4.4, 24], [8, 27.6]], 1.6, IJZER, {"toon": 2, "lijn": false})

static func zaklamp_aan(t: Penseel) -> void:
	t.vh([[13.4, 11], [20, 1.2], [31, 1.2], [31, 12.4], [21, 18]], [Palet.LICHT.lightened(0.45)], {"glad": true})
	t.vh([[15, 11], [25.6, 1.2], [31, 1.2], [31, 6.8], [21, 17]], [Palet.LICHT], {"glad": true, "lijn": false})
	t.schuif = Vector2(-2, 2)
	zaklamp(t)
	t.ov(23.6, 8.4, 4.4, 2.0, [WIT], {"hoek": 45, "lijn": false, "glad": true})

static func handlantaarn(t: Penseel, aan := false) -> void:
	var m: Array = Palet.MINT
	t.ring(16, 8, 7.4, 6.6, 1.8, IJZER, {"toon": 3, "van": 180.0, "tot": 360.0})
	t.vh([[13, 6.5], [19, 6.5], [24.5, 12], [7.5, 12]], m, {"toon": 3})
	t.bk(9, 12, 23, 26, GLAS if not aan else [WIT, Palet.LICHT, Palet.LICHT, Palet.LICHT_D], {"toon": 3 if not aan else 1})
	if aan:
		t.ov(16, 20, 3.4, 5, [Palet.LICHT_D, Palet.VUUR, Palet.VUUR], {"toon": 1, "lijn": false, "glad": true})
		t.ov(16, 21.6, 1.8, 2.8, [WIT], {"lijn": false})
	else:
		t.bk(14.4, 20, 17.6, 26, PAPIER, {"toon": 1, "lijn": false})
		t.st([[16, 18.4], [16, 20]], 1.0, [INKT], {"lijn": false})
		t.st([[20, 14], [20, 18]], 1.4, [WIT], {"lijn": false})
	for x in [8.6, 21.6]: t.bk(x, 12, x + 1.8, 26, m, {"toon": 4, "lijn": false})
	t.bk(7, 25.6, 25, 29.6, m, {"rond": 1, "toon": 3})

static func handlantaarn_aan(t: Penseel) -> void: handlantaarn(t, true)

static func kaars(t: Penseel, aan := false) -> void:
	t.ring(25, 24, 4.6, 3.8, 1.8, GOUD, {"toon": 3})
	t.ov(15, 26, 12, 4, GOUD, {"toon": 2})
	t.bk(11, 11, 19, 25.5, PAPIER, {"rond": 1.4, "toon": 1})
	t.vh([[11, 11], [19, 11], [19, 17], [17.4, 17], [16.6, 14], [14.4, 14], [13.8, 19], [12, 19], [11, 16]], Palet.WITHOUT, {"toon": 0, "lijn": false})
	t.st([[15, 8], [15, 11]], 1.2, [INKT], {"lijn": false})
	if aan:
		t.vh([[15.4, 0.8], [18.6, 5.6], [18, 8.8], [15, 10], [12, 8.6], [11.8, 5.6]], [Palet.LICHT_D, Palet.VUUR, Color("#F2935A")], {"toon": 1})
		t.ov(15.2, 7.2, 1.6, 2.4, [Palet.LICHT], {"lijn": false})

static func kaars_aan(t: Penseel) -> void: kaars(t, true)

# ------------------------------------------------------------------ gereedschap

static func touw(t: Penseel) -> void:
	var r: Array = Palet.ZAND
	t.slinger([[10, 23], [6, 27], [8, 30], [14, 29.6]], 3.2, r, {"toon": 3})
	t.ring(16.4, 14, 13.6, 12.2, 7.4, r, {"toon": 2})
	for q in [[11.2, 9.8], [8.8, 7.4]]: t.ring(16.4, 14, q[0], q[1], 1.0, [r[5]], {"op": true, "glad": true})
	# de slag van het touw
	for i in 14:
		var h := TAU * i / 14.0
		for s in [12.4, 10.0, 7.6]:
			var a := Vector2(16.4 + cos(h + s) * s, 14 + sin(h + s) * (s - 1.4))
			t.st([[a.x - 0.7, a.y - 0.7], [a.x + 0.7, a.y + 0.7]], 0.9, [r[4]], {"op": true, "glad": true, "lijn": false})
	t.bk(19, 18, 25, 28.4, r, {"rond": 1.6, "toon": 1, "hoek": -38})
	for q in [[18.6, 22.6, 23.4, 26.6], [20.4, 20.2, 25.4, 24.4]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.0, [r[4]], {"lijn": false})

static func emmer_leeg(t: Penseel, vol := false) -> void:
	t.ring(16, 12, 12.4, 10.4, 1.6, IJZER, {"toon": 3, "van": 180.0, "tot": 360.0})
	t.vh([[4, 12], [28, 12], [25, 28], [22, 30], [10, 30], [7, 28]], Palet.BLAUW, {"toon": 2})
	t.vh([[5, 18], [27, 18], [26.5, 20.4], [5.5, 20.4]], Palet.BLAUW, {"toon": 1, "lijn": false, "glad": true})
	t.ov(16, 12, 12.4, 4.0, Palet.BLAUW, {"toon": 1, "lijn": false})
	t.ov(16, 12.4, 10.2, 2.7, Palet.BLAUW if not vol else GLAS, {"toon": 4, "glad": true})
	if vol:
		t.st([[10, 12], [15, 11.6]], 1.2, [WIT], {"lijn": false})
		t.ov(24, 7, 1.8, 2.4, Palet.WATER, {"toon": 2})
		t.ov(19, 4.6, 1.4, 1.9, Palet.WATER, {"toon": 2})
		t.vh([[21, 13], [25, 13], [24.6, 20], [23, 21.4], [21.6, 19]], GLAS, {"toon": 3, "lijn": false})

static func emmer_vol(t: Penseel) -> void: emmer_leeg(t, true)

static func schep(t: Penseel) -> void:
	t.st([[13, 19], [25, 7]], 3.2, HOUT, {"toon": 2})
	t.st([[22.4, 3.6], [28.4, 9.6]], 3.4, HOUT, {"toon": 3})
	t.vh([[8.5, 14.5], [17.5, 23.5], [13, 28.4], [6.5, 29.6], [2.6, 26], [3.4, 19]], IJZER, {"toon": 2})
	t.st([[7, 25], [12, 20]], 1.4, [IJZER[4]], {"lijn": false})
	t.st([[9.6, 15.8], [16.4, 22.6]], 2, IJZER, {"toon": 1, "lijn": false})

static func tandwiel(t: Penseel) -> void:
	for i in 8:
		var h := TAU * i / 8.0 + 0.2
		t.st([[16 + cos(h) * 8, 16 + sin(h) * 8], [16 + cos(h) * 12.4, 16 + sin(h) * 12.4]], 5.0, GOUD, {"toon": 3, "lijn": false})
	t.ov(16, 16, 10.4, 10.4, GOUD, {"toon": 2, "lijn": false})
	t.ring(16, 16, 8.0, 8.0, 1.2, GOUD, {"toon": 3, "lijn": false, "glad": true})
	t.ov(16, 16, 4.0, 4.0, GOUD, {"toon": 5, "lijn": false, "glad": true})
	t.gum(16, 16, 3.0)

static func hamer(t: Penseel) -> void:
	t.st([[5.6, 27.4], [20, 12]], 4.4, HOUT, {"toon": 2})
	t.st([[5, 28], [10, 22.6]], 5.2, Palet.ROOD, {"toon": 2})
	t.vh([[15.6, 9.4], [19.4, 4.8], [12, 1.8], [7.4, 4.4], [11.6, 6]], IJZER, {"toon": 2})
	t.vh([[14.6, 8], [18.8, 3.4], [27.2, 11.2], [22.8, 16]], IJZER, {"toon": 1, "lijn": false})
	t.vh([[21.4, 16.2], [27.4, 9.8], [30.6, 12.8], [24.6, 19.2]], IJZER, {"toon": 3})

static func verfpot(t: Penseel) -> void:
	t.ring(16, 11, 11.6, 9.4, 1.6, IJZER, {"toon": 3, "van": 180.0, "tot": 360.0})
	t.vh([[4.6, 11], [27.4, 11], [27.4, 27], [24, 29.6], [8, 29.6], [4.6, 27]], IJZER, {"toon": 1})
	t.vh([[4.6, 17], [27.4, 17], [27.4, 25], [4.6, 25]], PAPIER, {"toon": 1, "lijn": false, "glad": true})
	t.ov(16, 21, 4, 3, Palet.ROOD, {"toon": 3, "lijn": false, "glad": true})
	t.ov(16, 11, 11.6, 3.8, IJZER, {"toon": 0, "lijn": false})
	t.ov(16, 11.2, 9.6, 2.7, Palet.ROOD, {"toon": 2, "glad": true})
	t.vh([[6.4, 12.4], [12.6, 13.6], [12.6, 18], [11, 19.8], [9.6, 17.6], [8.6, 22], [7, 22], [6.2, 18]], Palet.ROOD, {"toon": 3})

static func kwast(t: Penseel) -> void:
	t.st([[16, 16], [27, 4.6]], 4.2, HOUT, {"toon": 2})
	t.ov(26, 5.6, 0.9, 0.9, [HOUT[5]], {"lijn": false})
	t.st([[11.4, 13.4], [18.6, 20.6]], 4.6, IJZER, {"toon": 2})
	t.vh([[9.4, 14.6], [17.4, 22.6], [13.6, 27.4], [8, 27.8], [3, 30], [3.4, 24], [4.8, 18.8]], Palet.ROOD, {"toon": 2})
	t.vh([[9.4, 14.6], [17.4, 22.6], [15.6, 24.6], [7.6, 16.6]], Palet.ZAND, {"toon": 2, "lijn": false, "glad": true})
	t.st([[6, 24], [9, 21]], 1.1, [Palet.ROOD[1]], {"lijn": false})
	t.st([[10, 26], [13, 23.4]], 1.1, [Palet.ROOD[4]], {"lijn": false})

static func laddertje(t: Penseel) -> void:
	for y in [7, 13, 19, 25]: t.st([[9, y], [23, y]], 3, HOUT, {"toon": 1})
	for x in [[9.4, 7.4], [22.6, 24.6]]: t.st([[x[0], 2.8], [x[1], 29.4]], 3.8, HOUT, {"toon": 3})

static func visnet(t: Penseel) -> void:
	t.st([[16, 18], [29, 30]], 2.8, HOUT, {"toon": 2})
	t.vh([[2.6, 10], [18.6, 8], [17, 18], [12, 25], [7.4, 27.4], [3.4, 21]], PAPIER, {"toon": 2, "glad": true})
	for i in 6:
		t.st([[-1 + i * 4, 8], [7 + i * 4, 28]], 1.0, [PAPIER[4]], {"op": true, "glad": true})
		t.st([[23 - i * 4, 8], [13 - i * 4, 28]], 1.0, [PAPIER[4]], {"op": true, "glad": true})
	t.st([[17, 18.4], [29, 30]], 2.8, HOUT, {"toon": 2})
	t.ring(11.4, 9.4, 9.6, 6.6, 2.0, Palet.BLAUW, {"toon": 3, "hoek": 0})

static func hengel(t: Penseel) -> void:
	t.slinger([[4, 29], [13, 15], [21, 5.4], [27.4, 2.6]], 2.2, HOUT, {"toon": 3})
	t.st([[3.8, 29], [8, 22.6]], 4, HOUT, {"toon": 2})
	t.ov(12.4, 21.4, 3.2, 3.2, IJZER, {"toon": 2})
	t.stip([[12, 21]], IJZER[4])
	t.st([[27.4, 3], [27.4, 18]], 0.9, [IJZER[3]], {"lijn": false})
	t.ov(27.2, 20, 3.0, 3.6, Palet.ROOD, {"toon": 2})
	t.vh([[24, 20], [30.4, 20], [29, 23.6], [25.6, 23.6]], Palet.WITHOUT, {"toon": 0, "lijn": false, "glad": true})
	t.ring(25.6, 27, 2.6, 3.0, 1.2, [IJZER[4]], {"lijn": false, "van": 0.0, "tot": 180.0})
	t.st([[27.4, 24], [27.4, 27]], 1.0, [IJZER[4]], {"lijn": false})

static func gieter(t: Penseel) -> void:
	var m: Array = Palet.MINT
	t.ring(9, 17, 7.6, 8.4, 2.2, m, {"toon": 4})
	t.st([[19, 23], [26, 11]], 3.6, m, {"toon": 3})
	t.vh([[8.6, 12.6], [21, 12.6], [22.6, 27.6], [7, 27.6]], m, {"toon": 2})
	t.ring(15, 12.4, 6.4, 7.4, 2.0, m, {"toon": 3, "van": 180.0, "tot": 360.0})
	t.ov(15, 12.6, 6.6, 1.9, m, {"toon": 4, "glad": true})
	t.st([[22.6, 8.4], [29.4, 12.4]], 3.4, m, {"toon": 1})
	t.vh([[8, 19], [21.8, 19], [22, 21.4], [7.8, 21.4]], m, {"toon": 0, "lijn": false, "glad": true})
	t.stip([[27, 4], [29, 6], [30, 3], [25, 5], [30, 8]], Palet.WATER[4])

static func zaadjes(t: Penseel) -> void:
	t.vh([[5, 5.4], [7.4, 3.4], [21.6, 3.4], [24, 5.4], [24, 28], [5, 28]], PAPIER, {"toon": 1})
	t.vh([[5, 5.4], [24, 5.4], [24, 9], [5, 9]], Palet.LOOF, {"toon": 2, "lijn": false, "glad": true})
	t.st([[14.5, 26], [14.5, 17]], 1.8, [Palet.LOOF[4]], {"lijn": false})
	t.ov(11.4, 23, 2.6, 1.4, Palet.LOOF, {"toon": 3, "lijn": false, "hoek": 25})
	t.ov(17.6, 21.6, 2.6, 1.4, Palet.LOOF, {"toon": 3, "lijn": false, "hoek": -25})
	for i in 6: t.ov(14.5 + cos(TAU * i / 6) * 3.0, 14.6 + sin(TAU * i / 6) * 3.0, 1.8, 1.8, Palet.ROZE, {"toon": 2, "lijn": false, "glad": true})
	t.ov(14.5, 14.6, 1.7, 1.7, [Palet.GEEL[2]], {"lijn": false})
	for q in [[24.4, 27.6], [28, 24.4], [28.4, 29], [21, 29.4]]: t.ov(q[0], q[1], 1.9, 1.3, CHOCO, {"toon": 1, "hoek": -35})

# ------------------------------------------------------------------ uit de natuur

static func veer(t: Penseel) -> void:
	t.vh([[28.6, 2.4], [29, 8], [26, 15], [20, 21.6], [12.6, 25.4], [8.4, 24.8], [8, 20], [11, 13], [17, 6.6], [23, 3]], Palet.BLAUW, {"toon": 1})
	t.vh([[28.6, 2.4], [29, 8], [26, 15], [20, 21.6], [12.6, 25.4], [8.8, 24.4]], Palet.BLAUW, {"toon": 2, "lijn": false})
	t.st([[3, 29.4], [9, 23.4], [18, 13.8], [26.6, 4.6]], 1.6, PAPIER, {"toon": 0, "lijn": false})
	for q in [[21.4, 20.6, 17, 18], [27.4, 12, 22, 11.4], [9, 17, 12.4, 18.4]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.0, [Palet.BLAUW[4]], {"op": true, "glad": true})

static func schelp(t: Penseel) -> void:
	t.vh([[12, 24], [20, 24], [22, 29], [10, 29]], Palet.ROZE, {"toon": 2})
	t.vh([[16, 27.4], [6, 23], [2.4, 16.4], [3.4, 10], [7.4, 5.4], [12.4, 3.4], [16, 4.4], [19.6, 3.4], [24.6, 5.4], [28.6, 10], [29.6, 16.4], [26, 23]], Palet.ROZE, {"toon": 1})
	for q in [[5.4, 13], [10.4, 7], [16, 6], [21.6, 7], [26.6, 13]]: t.st([[16, 26], [q[0], q[1]]], 1.3, [Palet.ROZE[3]], {"op": true, "glad": true})
	for q in [[8.4, 11], [13.4, 7.4], [18.6, 7.4], [23.6, 11]]: t.st([[q[0] * 0.75 + 4, q[1] * 0.75 + 6], [q[0], q[1]]], 1.2, [Palet.ROZE[0]], {"op": true, "glad": true})

static func parel(t: Penseel) -> void:
	var s: Array = Palet.LILA
	t.vh([[16, 19], [4.4, 14.6], [3.6, 9.4], [7.4, 4.6], [12, 2.6], [16, 3.4], [20, 2.6], [24.6, 4.6], [28.4, 9.4], [27.6, 14.6]], s, {"toon": 1})
	for q in [[6.6, 9.6], [11, 5], [16, 4.8], [21, 5], [25.4, 9.6]]: t.st([[16, 19], [q[0], q[1]]], 1.2, [s[3]], {"op": true, "glad": true})
	t.vh([[2.6, 18], [29.4, 18], [27, 25.6], [20.6, 29.6], [11.4, 29.6], [5, 25.6]], s, {"toon": 3})
	t.ov(16, 19, 13.6, 4.6, s, {"toon": 0, "lijn": false})
	t.ov(16, 19.4, 11, 3.2, Palet.ROZE, {"toon": 1, "glad": true})
	for q in [[8, 27], [16, 29], [24, 27]]: t.st([[(q[0] + 16) / 2.0, 24.6], [q[0], q[1]]], 1.0, [s[4]], {"op": true, "glad": true})
	t.ov(16, 15.6, 6.4, 6.4, [Color("#FFFFFF"), Color("#FFFDFB"), Color("#F6EEF3"), Color("#E3D7E8"), Color("#CBBEDA")], {"toon": 1, "bol": true})
	t.bk(17.4, 11.4, 20, 14, [Color.WHITE], {"rond": 1, "lijn": false})
	t.zet(26, 1, [".w.", "wlw", ".w."])

static func _glinster(t: Penseel, rij: Array) -> void:
	var g := {"glad": true, "lijn": false}
	t.vh([[9.4, 4.6], [22.6, 4.6], [29.4, 12.6], [16, 29.6], [2.6, 12.6]], rij, {"toon": 2})
	t.vh([[2.6, 12.6], [9.4, 4.6], [11, 12.6]], rij, g.merged({"toon": 2}))
	t.vh([[9.4, 4.6], [22.6, 4.6], [21, 12.6], [11, 12.6]], rij, g.merged({"toon": 1}))
	t.vh([[22.6, 4.6], [29.4, 12.6], [21, 12.6]], rij, g.merged({"toon": 0}))
	t.vh([[2.6, 12.6], [11, 12.6], [16, 29.6]], rij, g.merged({"toon": 4}))
	t.vh([[11, 12.6], [21, 12.6], [16, 29.6]], rij, g.merged({"toon": 3}))
	t.vh([[21, 12.6], [29.4, 12.6], [16, 29.6]], rij, g.merged({"toon": 2}))
	t.zet(12, 6, ["w.", "ww", "w."])
	t.zet(25, 20, ["..w..", "..w..", "wwlww", "..w..", "..w.."])

static func glinster_blauw(t: Penseel) -> void: _glinster(t, Palet.BLAUW)

## Roze is een hart van steen, groen een hoge kristal: ook zonder kleur uit elkaar te houden.
static func glinster_roze(t: Penseel) -> void:
	var r: Array = Palet.ROZE
	var g := {"glad": true, "lijn": false, "op": true}
	t.vh([[9.4, 4], [14, 5], [16, 8], [18, 5], [22.6, 4], [27.4, 7], [29, 12.6], [26, 19], [16, 29], [6, 19], [3, 12.6], [4.6, 7]], r, {"toon": 2})
	t.vh([[3, 12.6], [9, 12], [16, 22], [16, 29], [6, 19]], r, g.merged({"toon": 4}))
	t.vh([[16, 22], [23, 12], [29, 12.6], [26, 19], [16, 29]], r, g.merged({"toon": 3}))
	t.vh([[3, 12.6], [4.6, 7], [9.4, 4], [11, 9], [9, 12]], r, g.merged({"toon": 3}))
	t.vh([[22.6, 4], [27.4, 7], [29, 12.6], [23, 12], [21, 9]], r, g.merged({"toon": 1}))
	t.vh([[9, 12], [11, 9], [16, 11.6], [21, 9], [23, 12], [16, 22]], r, g.merged({"toon": 1}))
	t.vh([[11, 9], [9.4, 4], [14, 5], [16, 8], [16, 11.6]], r, g.merged({"toon": 2}))
	t.vh([[21, 9], [22.6, 4], [18, 5], [16, 8], [16, 11.6]], r, g.merged({"toon": 0}))
	t.zet(12, 12, ["w.", "ww", "w."])
	t.zet(25, 22, ["..w..", "..w..", "wwlww", "..w..", "..w.."])

static func glinster_groen(t: Penseel) -> void:
	var r: Array = Palet.MINT
	var g := {"glad": true, "lijn": false}
	for q in [[7.4, 13, 4.0, 0.0], [25, 16, 3.6, 0.0], [16, 2, 6.0, 0.0]]:
		var x: float = q[0]
		var y: float = q[1]
		var h: float = q[2]
		t.vh([[x, y], [x + h, y + h], [x + h * 0.8, 29], [x - h * 0.8, 29], [x - h, y + h]], r, {"toon": 2})
		t.vh([[x, y], [x - h * 0.3, y + h * 1.3], [x - h * 0.3, 29], [x - h * 0.8, 29], [x - h, y + h]], r, g.merged({"toon": 4, "op": true}))
		t.vh([[x, y], [x + h, y + h], [x + h * 0.45, y + h * 1.3], [x - h * 0.3, y + h * 1.3]], r, g.merged({"toon": 0, "op": true}))
		t.vh([[x + h * 0.45, y + h * 1.3], [x + h, y + h], [x + h * 0.8, 29], [x + h * 0.4, 29]], r, g.merged({"toon": 1, "op": true}))
	t.ov(16, 28.6, 13, 2.4, IJZER, {"toon": 3})
	t.zet(24, 6, ["..w..", "..w..", "wwlww", "..w..", "..w.."])

static func bloem(t: Penseel) -> void:
	t.slinger([[16, 14], [15.4, 22], [16.4, 30]], 2.4, Palet.LOOF, {"toon": 4})
	t.ov(21, 24, 5.2, 2.2, Palet.LOOF, {"toon": 3, "hoek": -28})
	t.ov(10.6, 26, 4.8, 2.1, Palet.LOOF, {"toon": 3, "hoek": 28})
	for i in 6:
		var h := TAU * i / 6.0 + 0.5
		t.ov(16 + cos(h) * 6.4, 10.8 + sin(h) * 6.0, 4.4, 4.2, Palet.ROZE, {"toon": 1 if cos(h) - sin(h) > 0 else 2})
	t.ov(16, 10.8, 4.4, 4.2, Palet.GEEL, {"toon": 2, "bol": true})

# ------------------------------------------------------------------ van iemand

static func paraplu(t: Penseel) -> void:
	t.st([[16, 4], [16, 26]], 2.4, HOUT, {"toon": 3})
	t.ring(12.6, 25.6, 4.6, 4.6, 2.4, HOUT, {"toon": 3, "van": 0.0, "tot": 180.0, "lijn": false})
	t.st([[16, 2], [16, 6]], 1.8, HOUT, {"toon": 3})
	var r: Array = Palet.ROOD
	t.vh([[2, 18], [3.4, 11.6], [8, 6.6], [16, 4], [24, 6.6], [28.6, 11.6], [30, 18], [27, 16], [23.6, 16], [20.6, 18.4], [18, 16.2], [14, 16.2], [11.4, 18.4], [8.4, 16], [5, 16]], r, {"toon": 1})
	t.vh([[11.4, 18.4], [12.4, 10], [16, 4], [19.6, 10], [20.6, 18.4], [18, 16.2], [14, 16.2]], Palet.WITHOUT, {"toon": 1, "lijn": false, "glad": true})
	t.vh([[2, 18], [3.4, 11.6], [8, 6.6], [6, 11], [5, 16]], r, {"toon": 2, "lijn": false, "glad": true})

static func ballon(t: Penseel) -> void:
	t.slinger([[16, 22], [18, 25], [14.6, 28], [16.4, 31]], 1.0, [Palet.STEEN[4]], {"lijn": false})
	t.vh([[16, 20], [18.8, 24.4], [13.2, 24.4]], Palet.ROZE, {"toon": 3})
	t.ov(16, 11.8, 9.8, 10.8, Palet.ROZE, {"toon": 2, "bol": true, "lijn": false})
	t.ov(20, 7, 1.8, 2.6, [WIT], {"lijn": false, "hoek": -25})

static func fluit(t: Penseel) -> void:
	t.st([[6, 26], [25, 7]], 6.0, HOUT, {"toon": 1})
	t.st([[24, 8], [27.6, 4.4]], 4.4, HOUT, {"toon": 3})
	t.st([[20.6, 11.4], [22, 10]], 7.0, Palet.ROOD, {"toon": 2})
	t.st([[6, 26], [7, 25]], 7.6, Palet.ROOD, {"toon": 2})
	for i in 4: t.ov(17.6 - i * 2.9, 14.4 + i * 2.9, 1.05, 1.05, [HOUT[6]], {"lijn": false})
	t.zet(3, 4, ["..BBBB", "..B..B", "..B..B", "BBB.BB", "BB..BB"])

static func belletje(t: Penseel) -> void:
	t.st([[16, 2.6], [16, 10]], 4.6, HOUT, {"toon": 3})
	t.ov(16, 26.6, 3.4, 3.4, GOUD, {"toon": 4})
	t.vh([[12, 9], [20, 9], [22.6, 13], [23.4, 20], [27, 24.6], [27, 26.6], [5, 26.6], [5, 24.6], [8.6, 20], [9.4, 13]], GOUD, {"toon": 2})
	t.st([[5.6, 25], [26.6, 25]], 2.4, GOUD, {"toon": 3, "lijn": false})
	t.st([[19, 12], [20, 20]], 2.0, [GOUD[0]], {"lijn": false})
	t.st([[11.6, 13], [10.8, 21]], 1.6, [GOUD[3]], {"lijn": false})

static func muziekblad(t: Penseel) -> void:
	t.vh([[4, 4], [26, 2.6], [28, 26.6], [6, 29]], PAPIER, {"toon": 1})
	for i in 5: t.st([[7, 11 + i * 3.0], [25.6, 9.6 + i * 3.0]], 0.9, [PAPIER[4]], {"lijn": false})
	var k := [INKT]
	t.ov(11, 21.6, 2.8, 2.2, k, {"lijn": false, "hoek": -15})
	t.ov(20.4, 19.4, 2.8, 2.2, k, {"lijn": false, "hoek": -15})
	t.st([[12.8, 21], [12.8, 10]], 1.4, k, {"lijn": false})
	t.st([[22.4, 19], [22.4, 8]], 1.4, k, {"lijn": false})
	t.vh([[12.2, 8.6], [23, 6.4], [23, 10], [12.2, 12.4]], k, {"lijn": false})

static func hoed(t: Penseel) -> void:
	t.ov(16, 23.6, 14.6, 5.6, Palet.LILA, {"toon": 3})
	t.ov(16, 22.4, 13, 3.8, Palet.LILA, {"toon": 2, "lijn": false, "glad": true})
	t.vh([[7.4, 22], [8, 10], [9.6, 6.6], [13, 5], [16, 6.4], [19, 5], [22.4, 6.6], [24, 10], [24.6, 22], [20, 24], [12, 24]], Palet.LILA, {"toon": 2})
	t.vh([[9.4, 7.4], [13, 5.8], [12, 9], [12, 17], [8.4, 16]], Palet.LILA, {"toon": 3, "op": true, "glad": true})
	t.vh([[7.6, 17], [12, 18.8], [20, 18.8], [24.4, 17], [24.6, 22], [20, 24], [12, 24], [7.4, 22]], Palet.GEEL, {"toon": 2, "glad": true})
	t.slinger([[21, 19], [24, 10], [28.4, 4.4]], 3.4, Palet.MINT, {"toon": 2})
	t.st([[21.6, 18], [26, 7.4]], 0.9, [Palet.MINT[4]], {"lijn": false})

static func sjaal(t: Penseel) -> void:
	var r: Array = Palet.ROOD
	var g := {"op": true, "glad": true}
	for q in [[[18, 14], [24.6, 13], [28.6, 27.4], [21.6, 29.4]], [[15, 14], [21, 15], [18.4, 29.4], [11.4, 28.4]]]: t.vh(q, r, {"toon": 2})
	for q in [[11.4, 23.6, 19.6, 25], [12.6, 18.6, 20, 20], [21.4, 24.6, 28, 23], [20.4, 19.4, 26.6, 17.6]]: t.st([[q[0], q[1]], [q[2], q[3]]], 2.0, [WIT], g)
	for q in [[12.4, 28.6], [14.6, 29], [17, 29.4], [22.4, 29.4], [24.8, 28.8], [27.2, 28]]: t.st([[q[0], q[1]], [q[0], q[1] + 1.6]], 1.0, [WIT], {"lijn": false})
	t.ring(15.6, 9.6, 13.4, 7.8, 5.0, r, {"toon": 2})
	for q in [[4, 3, 6.6, 7.4], [12, 0, 12.4, 5.6], [20, 0, 19, 5.6], [28, 3.4, 24.6, 7.4], [2, 14.4, 6.6, 11.4], [9.6, 18, 11, 12.6]]: t.st([[q[0], q[1]], [q[2], q[3]]], 2.0, [WIT], g)
	t.bk(15, 11, 24.6, 19, r, {"rond": 3.4, "toon": 1})

static func bril(t: Penseel) -> void:
	var r: Array = Palet.ROOD
	t.st([[4, 14], [6.6, 7.4], [9.6, 6]], 2.0, r, {"toon": 3})
	t.st([[28, 14], [25.4, 7.4], [22.4, 6]], 2.0, r, {"toon": 3})
	for x in [8.6, 23.4]:
		t.ov(x, 17.6, 7.4, 7.4, r, {"toon": 2, "lijn": false})
		t.ov(x, 17.6, 5.0, 5.0, GLAS, {"toon": 2, "lijn": false, "glad": true})
		t.st([[x - 1.6, 18.6], [x + 2, 15]], 1.4, [WIT], {"lijn": false})
	t.st([[14.6, 16], [16, 15.2], [17.4, 16]], 2.2, r, {"toon": 2, "lijn": false})

static func bal(t: Penseel) -> void:
	t.ov(16, 16, 13.2, 13.2, Palet.WITHOUT, {"toon": 1, "bol": true})
	var g := {"op": true, "glad": true}
	t.vh([[16, 8], [6, 1], [0, 10], [1, 17]], Palet.ROZE, g.merged({"toon": 2}))
	t.vh([[16, 8], [27, 0], [32, 8], [31, 18]], Palet.GEEL, g.merged({"toon": 2}))
	t.vh([[16, 8], [8, 29], [16, 32], [23, 29]], Palet.BLAUW, g.merged({"toon": 2}))
	t.ov(16, 8.4, 2.6, 2.0, [WIT], {"lijn": false})
	t.ring(16, 16, 13.2, 13.2, 1.4, [Color(Palet.LILA[3])], {"op": true, "glad": true, "van": 60.0, "tot": 200.0})

static func vlieger(t: Penseel) -> void:
	t.slinger([[13, 21], [9, 24], [12, 27], [7, 30]], 1.2, [Palet.STEEN[4]], {"lijn": false})
	for q in [[10, 23.6, Palet.ROZE], [11.4, 27.4, Palet.GEEL]]:
		t.ov(q[0] - 2.2, q[1], 1.9, 1.5, q[2], {"toon": 2})
		t.ov(q[0] + 2.2, q[1], 1.9, 1.5, q[2], {"toon": 2, "lijn": false})
	t.vh([[23, 1.6], [28.4, 11.4], [13, 22], [9.4, 7.4]], Palet.BLAUW, {"toon": 2})
	t.vh([[23, 1.6], [28.4, 11.4], [18.8, 9.4]], Palet.GEEL, {"toon": 1, "lijn": false, "glad": true})
	t.vh([[13, 22], [9.4, 7.4], [18.8, 9.4]], Palet.ROZE, {"toon": 2, "lijn": false, "glad": true})
	t.st([[23, 2], [13, 21.4]], 1.2, HOUT, {"toon": 4, "op": true, "glad": true})
	t.st([[9.8, 7.6], [28, 11.4]], 1.2, HOUT, {"toon": 4, "op": true, "glad": true})

static func medaille(t: Penseel) -> void:
	t.vh([[7, 1.6], [13.4, 1.6], [18.6, 14], [13, 16]], Palet.BLAUW, {"toon": 2})
	t.vh([[25, 1.6], [18.6, 1.6], [13.4, 14], [19, 16]], Palet.ROZE, {"toon": 2})
	t.ov(16, 21, 9.4, 9.4, GOUD, {"toon": 2})
	t.ring(16, 21, 7.8, 7.8, 1.0, GOUD, {"toon": 3, "lijn": false, "glad": true})
	var ster: Array = []
	for i in 10:
		var h := -PI / 2 + TAU * i / 10.0
		var r := 5.8 if i % 2 == 0 else 2.6
		ster.append([16 + cos(h) * r, 21.2 + sin(h) * r])
	t.vh(ster, [GOUD[0], WIT, GOUD[0]], {"toon": 1})

static func knoop(t: Penseel) -> void:
	t.ov(16, 16, 13.2, 13.2, Palet.ROOD, {"toon": 2})
	t.ring(16, 16, 10.8, 10.8, 1.4, Palet.ROOD, {"toon": 3, "lijn": false, "glad": true})
	t.ov(16, 16, 9.4, 9.4, Palet.ROOD, {"toon": 1, "lijn": false, "glad": true})
	for q in [[12.6, 12.6], [19.4, 12.6], [12.6, 19.4], [19.4, 19.4]]: t.ov(q[0], q[1], 2.0, 2.0, [Palet.ROOD[4]], {"lijn": false})
	t.st([[21, 5.4], [25.6, 9.4]], 1.4, [WIT], {"lijn": false})

static func bolwol(t: Penseel) -> void:
	var r: Array = Palet.LILA
	t.slinger([[22, 26], [27, 25], [28, 28.6], [23, 30], [14, 29.6], [4, 30]], 1.8, r, {"toon": 2})
	t.ov(15.4, 15, 12.8, 12.4, r, {"toon": 2, "bol": true})
	for i in 5:
		t.ring(15.4 - 9 + i * 3, 15 + 12 - i * 2.4, 14, 14, 1.0, [r[4]], {"op": true, "glad": true, "van": 230.0, "tot": 350.0})
	for i in 3: t.ring(24 + i * 2.6, 4 - i * 2.4, 13, 13, 1.0, [r[4]], {"op": true, "glad": true, "van": 90.0, "tot": 200.0})
	t.st([[17, 7], [21, 9.4]], 1.4, [r[0]], {"lijn": false})

static func kussen(t: Penseel) -> void:
	t.vh([[2.4, 7], [6, 5], [16, 7], [26, 5], [29.6, 7], [28, 16], [29.6, 25.6], [26, 27.6], [16, 25.6], [6, 27.6], [2.4, 25.6], [4, 16]], Palet.ROZE, {"toon": 1})
	t.vh([[4, 16], [28, 16], [29.6, 25.6], [26, 27.6], [16, 25.6], [6, 27.6], [2.4, 25.6]], Palet.ROZE, {"toon": 2, "lijn": false, "glad": true, "op": true})
	for q in [[3.4, 6.4], [28.6, 6.4], [3.4, 26.4], [28.6, 26.4]]: t.ov(q[0], q[1], 2.2, 2.2, Palet.GEEL, {"toon": 2})
	t.zet(12, 12, [".ww.ww.", "wwwwwww", "wwwwwww", ".wwwww.", "..www..", "...w..."])

static func kroon(t: Penseel) -> void:
	t.vh([[3.6, 9], [9.6, 16], [16, 5.4], [22.4, 16], [28.4, 9], [26.6, 27], [5.4, 27]], GOUD, {"toon": 2})
	t.bk(5, 22.4, 27, 28, GOUD, {"rond": 1, "toon": 3, "lijn": false})
	for q in [[3.8, 7.6], [16, 4.4], [28.2, 7.6]]: t.ov(q[0], q[1], 2.4, 2.4, Palet.ROOD, {"toon": 1, "bol": true})
	t.ov(16, 19, 2.6, 2.8, Palet.BLAUW, {"toon": 2})
	for x in [9.4, 22.6]: t.ov(x, 20.6, 1.7, 1.7, Palet.ROZE, {"toon": 2})
	t.stip([[8, 25], [12, 25], [16, 25], [20, 25], [24, 25]], GOUD[0])

# ------------------------------------------------------------------ voor het verhaal

static func zwengel(t: Penseel) -> void:
	# links de bus met het vierkante gat, een lange arm, en rechts het rode handvat dat rechtop staat
	t.st([[8, 24], [25, 24]], 4.6, IJZER, {"toon": 2})
	t.bk(22.4, 17, 26.4, 26.4, IJZER, {"rond": 1, "toon": 3})
	t.bk(20.4, 3, 28.6, 18.6, Palet.ROOD, {"rond": 2.6, "toon": 2})
	t.st([[21, 6.4], [28, 6.4]], 1.3, [Palet.ROOD[4]], {"lijn": false})
	t.st([[21, 15], [28, 15]], 1.3, [Palet.ROOD[4]], {"lijn": false})
	t.ov(8, 23.6, 6.6, 6.6, IJZER, {"bol": true, "toon": 1})
	t.bk(5.6, 21.2, 10.4, 26, [IJZER[5]])

static func meel(t: Penseel) -> void:
	var r: Array = Palet.ZAND
	t.vh([[11, 8.6], [21, 8.6], [27, 14], [28.6, 22], [26.4, 29], [21, 30.4], [11, 30.4], [5.6, 29], [3.4, 22], [5, 14]], r, {"bol": true, "toon": 1})
	t.vh([[8.4, 2.4], [12, 3.8], [16, 2.2], [20, 3.8], [23.6, 2.4], [21, 9], [11, 9]], r, {"toon": 1})
	t.bk(10.4, 7.6, 21.6, 10.4, Palet.ROOD, {"rond": 1.2, "toon": 2})
	# een aar op de voorkant, en wat meel dat eruit stuift
	t.st([[16, 14.6], [16, 27]], 1.4, [Palet.GEEL[4]], {"lijn": false})
	for y in [16, 19, 22]:
		t.ov(13.2, y, 2.4, 1.4, Palet.GEEL, {"toon": 3, "hoek": 34, "lijn": false, "glad": true})
		t.ov(18.8, y, 2.4, 1.4, Palet.GEEL, {"toon": 3, "hoek": -34, "lijn": false, "glad": true})
	t.stip([[5, 5], [27, 7], [3, 9]], Palet.WITHOUT[1])

static func lint(t: Penseel) -> void:
	var r: Array = Palet.ROZE
	t.vh([[14, 16], [18, 17], [12.6, 30], [9.4, 26.4], [5.6, 28]], r, {"toon": 3})
	t.vh([[14, 17], [18, 16], [26.4, 28], [22.6, 26.4], [19.4, 30]], r, {"toon": 3})
	t.vh([[15, 14], [5, 5.4], [2.2, 8], [2, 18], [4.6, 20.6]], r, {"toon": 2})
	t.vh([[17, 14], [27, 5.4], [29.8, 8], [30, 18], [27.4, 20.6]], r, {"toon": 2})
	t.vh([[12.4, 14], [6, 10.6], [6, 16]], r, {"toon": 4, "lijn": false, "glad": true})
	t.vh([[19.6, 14], [26, 10.6], [26, 16]], r, {"toon": 4, "lijn": false, "glad": true})
	t.bk(12.6, 10.4, 19.4, 17.8, r, {"rond": 2, "toon": 1})
	t.stip([[24, 8], [25, 7], [7, 8]], r[0])

# ------------------------------------------------------------------ aflevering 2

## Wit kaartje met een gouden rand, scheef, met een veertje van Dons eraan.
static func kaartje(t: Penseel) -> void:
	t.bk(2.4, 7.4, 25.6, 24.6, GOUD, {"rond": 2, "toon": 3, "hoek": -7})
	t.bk(4.0, 9.0, 24.0, 23.0, PAPIER, {"rond": 1, "toon": 0, "hoek": -7, "lijn": false})
	for q in [[6.6, 13.8, 20.6], [6.9, 17.0, 17.4], [7.2, 20.2, 14.0]]: t.st([[q[0], q[1]], [q[2], q[1] - (q[2] - q[0]) * 0.123]], 1.2, [Palet.LILA[4]], {"lijn": false})
	# het veertje
	t.vh([[29.6, 8.6], [30.4, 14], [28.4, 21], [23.6, 27.4], [19.6, 28.6], [19.4, 24.4], [21.4, 17.6], [25.4, 11.6]], Palet.WITHOUT, {"toon": 1})
	t.vh([[29.6, 8.6], [30.4, 14], [28.4, 21], [23.6, 27.4], [20, 28.4]], Palet.WITHOUT, {"toon": 3, "lijn": false})
	t.st([[17, 31], [21, 25.6], [28.6, 11]], 1.4, [Palet.WITHOUT[0]], {"lijn": false})
	for q in [[28.6, 18.4, 25.8, 17.6], [26.4, 23, 23.6, 21.8], [22, 16.8, 24.4, 18.6]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.0, [Palet.WITHOUT[4]], {"op": true, "glad": true})
	t.ov(20.6, 22.6, 2.2, 2.2, GOUD, {"toon": 2, "bol": true})

## Rond rood bord met een witte rand, op een korte steel.
static func stopbord(t: Penseel) -> void:
	t.bk(14.2, 20, 18.0, 31, HOUT, {"rond": 1, "toon": 2})
	t.ov(16, 13.2, 12.8, 12.6, Palet.WITHOUT, {"toon": 0})
	t.ov(16, 13.2, 10.8, 10.6, Palet.ROOD, {"toon": 2, "lijn": false})
	t.ov(18.4, 10.6, 6.0, 5.4, [Palet.ROOD[1].lerp(Palet.ROOD[2], 0.5)], {"lijn": false})
	for q in [[9.6, 10.4, 22.4], [11.6, 14.0, 20.4], [9.6, 17.4, 16.6]]: t.st([[q[0], q[1]], [q[2], q[1]]], 1.8, [WIT], {"lijn": false})

## De letters van een woordsteen, 5 hoog (de d, b en t steken uit, de p en g hangen).
const KRAS := {
	"b": ["x..", "x..", "xx.", "x.x", "xx."], "c": ["...", "...", ".xx", "x..", ".xx"], "d": ["..x", "..x", ".xx", "x.x", ".xx"], "e": ["...", ".x.", "x.x", "xx.", ".xx"],
	"h": ["x..", "x..", "xx.", "x.x", "x.x"], "i": ["x", ".", "x", "x", "x"], "l": ["x", "x", "x", "x", "x"], "n": ["...", "...", "xx.", "x.x", "x.x"], "o": ["...", "...", ".x.", "x.x", ".x."],
	"r": ["..", "..", "xx", "x.", "x."], "t": [".x.", "xxx", ".x.", ".x.", ".xx"], "u": ["...", "...", "x.x", "x.x", ".xx"], "a": ["...", ".xx", "x.x", "x.x", ".xx"],
}

## Een platte steen, zo groot als een koek, met een woord erin gekrast. Voor elke steen van het jaar.
static func woordsteen(t: Penseel, woord: String, zaad := 0) -> void:
	var r: Array = IJZER
	t.vh([[3.4, 12], [8, 6.6], [16, 5], [24.4, 6.4], [29.4, 12], [30, 19], [26.4, 25.4], [18, 28.4], [9, 27.4], [2.8, 22]], r, {"toon": 4})
	t.vh([[3.4, 11], [8, 5.6], [16, 4], [24.4, 5.4], [29.4, 11], [29.8, 16.6], [26, 22.4], [18, 25], [9, 24.2], [3, 18.6]], r, {"toon": 2})
	t.vh([[5.4, 11.6], [9.4, 7.6], [16, 6.2], [23.4, 7.4], [27.4, 11.8], [27.6, 16], [24.4, 20.6], [17.4, 22.8], [9.8, 22], [5, 17.8]], [r[1]], {"lijn": false})
	var plek: Array = [[[8, 8], [9, 8], [23, 9], [22, 21], [10, 21], [11, 21]], [[20, 8], [21, 8], [7, 18], [8, 19], [24, 19], [14, 7]]][zaad % 2]
	t.stip(plek, r[3])
	t.st([[25.4, 8.6], [23.6, 10.4], [24.4, 12]] if zaad % 2 == 0 else [[6.4, 11], [8.6, 10.4], [9, 9]], 1.0, [r[4]], {"lijn": false})
	var b := -1
	for c in woord: b += (KRAS[c][0] as String).length() + 1
	var x := 16 - (b + 1) / 2
	for c in woord:
		t.zet(x, 12, KRAS[c], {"x": Color("#5C5570")})
		for j in 5:                                    # een licht randje onder elke kras
			for i in (KRAS[c][j] as String).length():
				if KRAS[c][j][i] == "x" and (j == 4 or KRAS[c][j + 1][i] != "x"): t.stip([[x + i, 13 + j]], r[0])
		x += (KRAS[c][0] as String).length() + 1

static func steen_door(t: Penseel) -> void: woordsteen(t, "door", 0)
static func steen_buiten(t: Penseel) -> void: woordsteen(t, "buiten", 1)
static func steen_later(t: Penseel) -> void: woordsteen(t, "later", 1)

# aflevering 4: tas/afl4.gd
static func vos(t: Penseel) -> void: load("res://tas/afl4.gd").vos(t)
static func glas(t: Penseel) -> void: load("res://tas/afl4.gd").glas(t)
static func kussen_ster(t: Penseel) -> void: load("res://tas/afl4.gd").kussen_ster(t)

## Een blikje aan een draad: hierin praat je.
static func blikje(t: Penseel) -> void:
	t.slinger([[15, 17], [22, 21], [28, 17], [26, 9], [30, 3]], 1.4, Palet.ZAND, {"toon": 2})
	t.vh([[3.4, 8], [20.6, 8], [20.6, 26], [16, 28.6], [8, 28.6], [3.4, 26]], IJZER, {"toon": 2})
	t.vh([[3.4, 12.4], [8, 14.4], [16, 14.4], [20.6, 12.4], [20.6, 22.4], [16, 24.6], [8, 24.6], [3.4, 22.4]], Palet.ROZE, {"toon": 2, "lijn": false})
	t.vh([[3.4, 16.4], [8, 18.4], [16, 18.4], [20.6, 16.4], [20.6, 19], [16, 21], [8, 21], [3.4, 19]], [WIT], {"lijn": false})
	t.ov(12, 8, 8.8, 3.6, IJZER, {"toon": 1})
	t.ov(12, 8.3, 6.8, 2.4, [IJZER[5]], {"lijn": false})
	t.ov(12, 9.4, 5.2, 1.2, [Palet.GROT[3]], {"lijn": false})
	t.st([[18, 11], [18, 26]], 1.4, [IJZER[0]], {"op": true, "glad": true})

## Een klein strikje, plat van voren: zo hangt een lintje in een plek (20 x 17) en aan de staart van de vlieger.
static func strikje(r: Array) -> Image:
	var t := Penseel.new(21, 18)
	t.vh([[9, 9], [11.6, 10], [8, 17], [6, 14.6], [3, 15.6]], r, {"toon": 3})
	t.vh([[9.4, 10], [12, 9], [18, 15.6], [15, 14.6], [13, 17]], r, {"toon": 3})
	t.vh([[9.6, 8.4], [3.4, 2], [1.2, 3.6], [1.2, 11], [3.4, 12.6]], r, {"toon": 2})
	t.vh([[11.4, 8.4], [17.6, 2], [19.8, 3.6], [19.8, 11], [17.6, 12.6]], r, {"toon": 2})
	t.stip([[4, 6], [4, 7], [5, 7], [4, 8], [16, 6], [16, 7], [15, 7], [16, 8]], r[4])
	t.bk(8, 5.6, 13, 11, r, {"rond": 1.4, "toon": 1})
	return t.klaar()

# aflevering 6: tas/afl6.gd
static func groetstenen(t: Penseel) -> void: load("res://tas/afl6.gd").groetstenen(t)
static func lade(t: Penseel) -> void: load("res://tas/afl6.gd").lade(t)
static func postbrief(t: Penseel) -> void: load("res://tas/afl6.gd").postbrief(t)
