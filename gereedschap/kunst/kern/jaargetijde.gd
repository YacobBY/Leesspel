# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Jaargetijden: dezelfde plek in herfst, winter en lente. Een schakelaar voor het hele bakproces: `Jaar.nu`.
## "" = zomer: dan doet niets hier mee en verandert er geen pixel.
##
## plekbouw.gd vraagt hier drie dingen; een plek of model hoeft er niets van te weten:
##   lucht()   de rij kleuren van de hemel, en hoe laag de zon staat
##   stof()    hoe een textuur zich gedraagt (gras wordt sneeuw, een plein raakt half bedekt, een beek krijgt ijsranden)
##   stempel() wat er gestrooid wordt: klaprozen worden blad, paddenstoelen, tulpen of niets
## Modellen (blad, bloesem, sneeuw, ijspegels) doet kern/jaarmodel.gd, met de kleuren van hier.
## Wat per plek anders moet staat in plekken/<id>/jaargetijden.gd (mag ontbreken), zie LEESMIJ.md.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Gras := preload("res://texturen/gras.gd")
const Sneeuw := preload("res://texturen/sneeuw.gd")

const ALLE := ["herfst", "winter", "lente"]
static var nu := ""
static var regels := {}          ## REGELS van de plek voor dit jaargetijde ("alle" en het jaargetijde samen)
static var bezig: Array = []     ## [naam, instellingen] van het model dat nu gemaakt wordt (zie plekbouw._model_nu)
static var binnen := false       ## een plek met een dak: alleen het uitzicht verandert
static var levend := {}          ## modellen waar geen sneeuw op blijft liggen: LEVEND in modellen.gd van de plek en in voorwerpen/*.gd
static var plek = null           ## het script plekken/<id>/jaargetijden.gd, of null

## Zet het jaargetijde om. `map` = de map van de plek; daar mag jaargetijden.gd staan.
static func zet(jaar: String, map: String, dak := false) -> void:
	nu = jaar
	load("res://kern/jaarmodel.gd").leeg()
	levend = {}
	if jaar != "":
		for g in DirAccess.get_files_at("res://voorwerpen"): if g.ends_with(".gd"): _levend("res://voorwerpen/" + g)
		if FileAccess.file_exists(map + "/modellen.gd"): _levend(map + "/modellen.gd")
	binnen = dak and jaar != ""
	regels = {}
	plek = null
	if jaar == "" or not FileAccess.file_exists(map + "/jaargetijden.gd"): return
	plek = load(map + "/jaargetijden.gd")
	var r: Dictionary = plek.get_script_constant_map().get("REGELS", {})
	regels = r.get("alle", {}).duplicate(true)
	for k in r.get(jaar, {}):
		var w = r[jaar][k]
		if w is Dictionary and regels.has(k): regels[k].merge(w, true)
		elif w is Array and regels.has(k): regels[k] = regels[k] + w
		else: regels[k] = w

static func _levend(pad: String) -> void:
	for naam in load(pad).get_script_constant_map().get("LEVEND", []): levend[naam] = true

# ------------------------------------------------------------------ kleuren

const LUCHT := {
	"herfst": [Color("#9CC3E6"), Color("#B3CFE8"), Color("#CBDAE6"), Color("#E3DFDF"), Color("#F5E2D0"), Color("#FFE1BC"), Color("#FFD9A8")],
	"winter": [Color("#A5CBEA"), Color("#B9D7EF"), Color("#CDE3F3"), Color("#DFEAF4"), Color("#EEEDF2"), Color("#F9EBE8"), Color("#FFEBDD")],
	"lente": [Color("#6FC4F4"), Color("#8AD1F7"), Color("#A7DEF9"), Color("#C4EBFA"), Color("#DEF5F6"), Color("#F6F4F2"), Color("#FFECEE")],
}
## Rijen van licht naar donker, net als in het palet.
const RIJP := [Color("#FFFFFF"), Color("#F6F9FD"), Color("#E6EEF8"), Color("#CFD9EC"), Color("#AEB9D8"), Color("#8D92B8"), Color("#73719A")]
## Een bos in de verte: wit van boven, met de kale takken eronder.
const TAKKEN := [Color("#FFFFFF"), Color("#FAFCFE"), Color("#EDF2F9"), Color("#C9C6DA"), Color("#A9A2C0"), Color("#918AAB"), Color("#7F7899")]
const STRO := [Color("#FFFDF6"), Color("#F3E8D2"), Color("#E3D0B0"), Color("#CDB491"), Color("#AF9678"), Color("#8F7968"), Color("#75635D")]
const DENWIT := [Color("#FFFFFF"), Color("#EDF4F6"), Color("#8DB3A2"), Color("#64938A"), Color("#4D7A7A"), Color("#406770")]
const GRAS_H := [Color("#EFE8A6"), Color("#DEDB8E"), Color("#C9CF7E"), Color("#B0BF72"), Color("#94A96A"), Color("#778F63"), Color("#5D745B")]
static var GOUD := [Color("#FFF0B4"), Color("#FBDE8C"), Color("#F4C76C"), Color("#E3AA58"), Color("#C38A50"), Color("#9C6C4C"), Color("#7A5548")]
static var ORANJE := [Color("#FFE2A0"), Color("#FBC67C"), Color("#F0A666"), Color("#DB855A"), Color("#BC6A55"), Color("#985553"), Color("#77474E")]
static var ROOD := [Color("#FFCFA6"), Color("#F6AB84"), Color("#E6866C"), Color("#CB665A"), Color("#A75154"), Color("#844450"), Color("#693B4B")]
static var GEELGROEN := [Color("#F0EDA6"), Color("#DFDD8C"), Color("#C8CA7A"), Color("#AEB56E"), Color("#909E68"), Color("#738561"), Color("#5B6D5B")]
## De vier rijen hierboven zijn blad: gereedschap/kunst/erbij/masker.gd bakt een plek nog eens met een andere kleur erin en ziet zo waar blad zit.
const PLANT := [Color("#F0EDA6"), Color("#DFDD8C"), Color("#C8CA7A"), Color("#AEB56E"), Color("#909E68"), Color("#738561"), Color("#5B6D5B")]      ## sla en wortels: dezelfde kleuren als GEELGROEN, maar geen blad van een boom
static var BLADHOOP := [Palet.HERFST[1], Palet.HERFST[2], Palet.HERFST[3], Palet.GEEL[2], Palet.GEEL[3], Palet.ROOD[2]]
const GRAS_L := [Color("#EAF9A8"), Color("#D6F191"), Color("#C2E983"), Color("#AADC78"), Color("#8DCB70"), Color("#6FB069"), Color("#559364")]
const RIET_H := [Color("#FBE9B4"), Color("#EFD596"), Color("#DDBC7C"), Color("#C4A06A"), Color("#A3845C"), Color("#826A54"), Color("#69574E")]
const BLAD_L := [Color("#F1F8BA"), Color("#DEF09E"), Color("#C6E48B"), Color("#A9D47D"), Color("#8ABE74"), Color("#6DA46C"), Color("#568965")]
const WITBLOEI := [Color("#FFFFFF"), Color("#FFF9F4"), Color("#FBEDEC"), Color("#EFDCE4"), Color("#D9C3D6"), Color("#B9A5C2"), Color("#998AAE")]
const ROZEBLOEI := [Color("#FFF6F7"), Color("#FFE6EC"), Color("#FBCEDA"), Color("#F0B3C8"), Color("#DB97B5"), Color("#BB7EA2"), Color("#9A6B90")]
## Pad in de sneeuw: platgetrapt, je ziet de aarde er een beetje door.
const SCHADUW_WINTER := Vector3(0.78, 0.83, 0.95)
## Laag licht in de herfst: de zonkant wordt warm. Geldt voor de grond (LAAG[0]) en voor de boven- en rechterkant van een voxel (LAAG[1], [2]).
const LAAG := [Vector3(1.0, 0.975, 0.92), Vector3(1.0, 0.972, 0.905), Vector3(1.0, 0.94, 0.835)]
## De diepte van een winterbos: blauwe schemer met warm licht aan het eind.
const SCHEMER := [Color("#6A668F"), Color("#7C79A2"), Color("#928FB5"), Color("#ABA9C9"), Color("#C6C2D8"), Color("#E3D3D3"), Color("#F9E3C4"), Color("#FFF1CF")]
const PLAT := [Color("#F1ECEA"), Color("#E4DEE0"), Color("#D5CFD6"), Color("#C2BBC7")]

## Elke groene kleur uit het palet: rgb -> [familie, trap].
static var _fam := {}
static func familie(c: Color) -> Array:
	if _fam.is_empty():
		for f: Array in [["mos", Palet.MOS], ["wei", Palet.WEI], ["wilg", Palet.WILG], ["naald", Palet.NAALD], ["gras", Palet.GRAS], ["loof", Palet.LOOF], ["herfst", Palet.HERFST],
			["bloesem", Palet.BLOESEM]]:
			for i in f[1].size(): _fam[(f[1][i] as Color).to_rgba32()] = [f[0], i]
	return _fam.get(c.to_rgba32(), [])

static func _helder(c: Color) -> float: return c.r * 0.30 + c.g * 0.59 + c.b * 0.11

static func uit(rij: Array, t: float) -> Color: return rij[clampi(roundi(t), 0, rij.size() - 1)]

## Hoe groen is een willekeurige (gemengde) kleur? Geeft de trap 0 (licht) .. 6 (donker), of -1.
static func groen(c: Color) -> float:
	if c.s < 0.10 or c.h < 0.150 or c.h > 0.462 or (c.h > 0.40 and c.s < 0.16): return -1.0
	return clampf(remap(_helder(c), 0.88, 0.38, 0.0, 6.0), 0.0, 6.0)

## De rij blad van dit jaargetijde. `welk` = een getal per boom, `v` = ruis 0..1 binnen de kruin.
static func blad(welk: int, v := 0.5) -> Array:
	match nu:
		"winter": return RIJP
		"lente": return BLAD_L
	var a: Array = [GOUD, ORANJE, ROOD, ORANJE, GOUD, GEELGROEN][welk % 6]
	var b: Array = [ORANJE, GOUD, ORANJE, ROOD, GEELGROEN, GOUD][welk % 6]
	return b if v > 0.62 else a

## Riet, halmen en alles wat groen is maar geen boom.
static func riet(i: float) -> Color:
	match nu:
		"winter": return uit(STRO, i)
		"lente": return uit(BLAD_L, i)
	return uit(RIET_H, i)

static func gras(i: float) -> Color:
	match nu:
		"winter": return uit(STRO, i)
		"lente": return uit(GRAS_L, i)
	return uit(GRAS_H, i)

## Een losse kleur, zonder te weten waar ze bij hoort (punt(), stempels, getekende plaatjes).
static func kleur(c: Color) -> Color:
	if nu == "" or binnen or c.a < 0.5: return c
	var f := familie(c)
	if f.is_empty() or f[0] in ["herfst", "bloesem"]: return c
	if f[0] == "naald" and nu != "winter": return c
	return gras(f[1])

# ------------------------------------------------------------------ lucht

static func lucht(soort, rij: Array) -> Array:
	if nu == "" or (soort is String and soort in ["nacht", "avond"]) or _helder(rij[0]) < 0.55: return rij     # een nacht blijft een nacht
	if not soort is String or not soort in ["mist", "ochtend"]: return LUCHT[nu]
	var uit_ := []                                            # een ochtend of nevel houdt iets van zichzelf
	for i in rij.size(): uit_.append((rij[i] as Color).lerp(LUCHT[nu][i * LUCHT[nu].size() / rij.size()], 0.6))
	return uit_

## In de herfst staat de zon een stuk lager, in de winter iets.
static func zon(p: Vector2i, tot: int) -> Vector2i:
	return Vector2i(p.x, p.y + int((tot - p.y) * {"herfst": 0.34, "winter": 0.16}.get(nu, 0.0)))

## Slagschaduw: zoveel keer zo lang als in de zomer.
static func schaduw() -> float: return 1.7 if nu == "herfst" and not binnen else 1.0
static func warm() -> bool: return nu == "herfst" and not binnen

# ------------------------------------------------------------------ texturen

## Andere textuur in dit jaargetijde; de rest gaat met stofkleur().
const RUIL := {
	"herfst": {"veld/koren": "hooi/stoppel", "veld/tulpen": "veld/akker", "bos/bloesem": "bos/herfst", "aarde/kiem": "aarde/akker"},
	"winter": {"bos/bloesem": "bos", "bos/herfst": "bos", "heuvels": "heuvels/sneeuw", "veld": "veld/sneeuw", "veld/bloemen": "veld/sneeuw", "veld/koren": "veld/sneeuw",
		"veld/tulpen": "veld/akker", "aarde/kiem": "aarde/akker"},
	"lente": {"bos/herfst": "bos/bloesem", "aarde/akker": "aarde/kiem"},
}
static func stofnaam(naam: String) -> String:
	if nu == "": return naam
	return regels.get("stof", {}).get(naam, RUIL[nu].get(naam, naam))

const _SOORT := {"gras": "gras", "mos": "gras", "hooi": "gras", "aarde": "pad", "steen": "steen", "natuursteen": "steen", "baksteen": "steen", "tapijt": "steen", "tegel": "steen",
	"planken": "hout", "zand": "zand",
	"rots": "steen", "spoor": "steen", "sneeuw": "", "water": "water", "bos": "verte", "bergen": "verte", "heuvels": "verte", "veld": "verte", "huizen": "huizen", "zee": "", "wolken": "", "lucht": "", "licht": ""}

## Hoe een textuur meedoet: gras pad akker steen hout zand water verte huizen, of "" (blijft zoals ze is).
## Eigen texturen van een plek: naar hun kleur, of zoals de plek het zegt in REGELS.grond.
static func stof(naam: String, gemiddeld: Color) -> String:
	if nu == "": return ""
	var r: Dictionary = regels.get("grond", {})
	if r.has(naam): return _dek_uit(r[naam])
	var d := naam.split("/")
	if naam in ["aarde/akker", "aarde/kiem"]: return "akker"
	if naam in ["gras/bos", "gras/nat"]: return "grasdiep"
	if _SOORT.has(d[0]): return _SOORT[d[0]]
	return "gras" if groen(gemiddeld) >= 0.0 else "steen"

## "steen:0.3" = steen waarvan maar 0,3 onder de sneeuw ligt.
static var _dek := {}
static func _dek_uit(hoe: String) -> String:
	if hoe.contains(":"): _dek[hoe] = [hoe.get_slice(":", 0), float(hoe.get_slice(":", 1))]
	return hoe

## De kleur van een grond- of verte-pixel. `boven` = kijkt naar de lucht (grond), anders een zijkant of iets in de verte.
static func stofkleur(hoe: String, p: Vector2i, px: Vector2i, zaad: int, c: Color, boven := true) -> Color:
	match hoe:
		"": return c
		"verte": return _verte(p, zaad, c)
		"kruin": return _kruin(p, zaad, c)
		"schemer": return SCHEMER[clampi(int(remap(_helder(c), 0.36, 0.97, 0.0, 7.99)), 0, 7)] if nu == "winter" else _kruin(p, zaad, c)
		"wilg": return c if groen(c) < 0.0 else uit(RIJP if nu == "winter" else (GOUD if nu == "herfst" else BLAD_L), groen(c))
		"plein": return c if nu != "winter" or not c in Palet.PLEISTER else Palet.SNEEUW[Palet.PLEISTER.find(c) % 3]
		"velden": return _velden(p, zaad, c)
		"bollen": return _bollen(p, px, zaad, c)
		"dorpje": return _dorpje(p, zaad, c)
		"dooi": return _dooi(p, px, zaad, c)
		"huizen": return c
		"water": return c
	var dek := -1.0
	if _dek.has(hoe):
		dek = _dek[hoe][1]
		hoe = _dek[hoe][0]
	if not boven: return _zijkant(px, zaad, c)
	match nu:
		"winter": return _sneeuwgrond(hoe, p, px, zaad, c, dek)
		"herfst": return _herfstgrond(hoe, p, px, zaad, c)
	return _lentegrond(hoe, p, px, zaad, c)

## De nevel voor een verre strook: in de zomer vaak een tikje groen of geel, dat past niet bij sneeuw of herfst.
static func nevel(c: Color) -> Color:
	if nu == "winter": return c.lerp(Color("#E6ECF7"), 0.75)
	return c.lerp(Color("#F8E3C6"), 0.45) if nu == "herfst" else c

## Hetzelfde voor een strook die met verte() getekend wordt (dat werkt ook binnen: het uitzicht door een raam).
static func stof_ver(s: Dictionary) -> String:
	var r: Dictionary = regels.get("grond", {})
	if r.has("%s/%s" % [s.naam, s.soort]): return r["%s/%s" % [s.naam, s.soort]]
	return _SOORT.get(s.naam, "verte") if _SOORT.get(s.naam, "verte") in ["", "huizen"] else "verte"

## IJs, met sneeuw langs de kant en een dik wit randje om een wak. `af` = afstand tot de oever x 4.
static func ijskleur(p: Vector2i, px: Vector2i, zaad: int, soort: int, af: int) -> Color:
	if soort == 2: return Palet.SNEEUW[0]
	var v := Ruis.wolk(p.x, p.y, 9.0, zaad + 72)
	if af < 5: return Palet.SNEEUW[5]                                       # een blauwe lijn langs de kant: daar houdt het land op
	var c: Color = Palet.SNEEUW[1 if v > 0.45 else 2] if af < 5 + int(v * 13.0) or v > 0.72 else Sneeuw._ijs(p, px, zaad)
	return c.lerp(regels.ijs, 0.36) if regels.get("ijs") is Color and v <= 0.72 else c

static func _zijkant(_px: Vector2i, _zaad: int, c: Color) -> Color:
	var g := groen(c)
	if g < 0.0: return c
	return gras(g) if nu != "winter" else Palet.SNEEUW[2]

static func _sneeuw(p: Vector2i, px: Vector2i, zaad: int) -> int:
	var v := Ruis.wolk(p.x, p.y, 20.0, zaad) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.1
	if Ruis.heel(px.x, px.y, zaad + 3) % 170 == 0: return 0 if v <= 0.6 else 3
	return 0 if v > 0.56 else (1 if v > 0.32 else 2)

static func _sneeuwgrond(hoe: String, p: Vector2i, px: Vector2i, zaad: int, c: Color, dek := -1.0) -> Color:
	var i := _sneeuw(p, px, zaad)
	var wit: Color = Palet.SNEEUW[i]
	var h := _helder(c)
	match hoe:
		"gras", "grasdiep":
			if hoe == "grasdiep": wit = Palet.SNEEUW[mini(i + 1, 3)]       # onder de bomen en langs het water: in de schaduw
			var s := Stempels.strooi(px, Vector2i(37, 23), 0.30, ["dor", "dor_klein", "dor_klein"], zaad + 41)
			return wit if s.a == 0.0 else s
		"pad":
			var v := Ruis.wolk(p.x, p.y, 11.0, zaad + 5) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad + 6) - 0.5) * 0.3
			if v > 0.70: return wit
			return uit(PLAT, (0.72 - v) * 4.0 + (0.8 if h < 0.60 else 0.0)).lerp(c, 0.12)
		"akker": return wit if h > 0.60 else (Palet.SNEEUW[3] if h > 0.52 else c.lerp(Palet.SNEEUW[4], 0.25))
	# hard: de sneeuw ligt in ronde vlekken met een schaduwrandje aan de voorkant; ertussen zie je de stenen, de planken of het zand
	var bedekt: float = dek if dek >= 0.0 else regels.get("bedekt", {}).get(hoe, {"steen": 0.50, "hout": 0.52, "zand": 0.56}.get(hoe, 0.5))
	if _laagje(p.x, p.y, zaad) < bedekt: return wit
	if _laagje(p.x - 1, p.y - 1, zaad) < bedekt: return Palet.SNEEUW[4]
	var g := groen(c)
	if g >= 0.0: c = uit(STRO, g + 0.6)                                     # gras tussen de voegen is dor
	return c.lerp(Color("#C9C4DE"), 0.30) if h > 0.62 else c.lerp(Palet.SNEEUW[2], 0.12)

static func _laagje(x: int, z: int, zaad: int) -> float:
	return Ruis.vlek(x, z, 17.0, zaad + 11) * 0.80 + Ruis.vlek(x, z, 6.5, zaad + 12) * 0.20

static func _herfstgrond(hoe: String, p: Vector2i, px: Vector2i, zaad: int, c: Color) -> Color:
	var veel := smoothstep(0.50, 0.76, Ruis.wolk(p.x, p.y, 21.0, zaad + 51))
	var kans: float = {"gras": 0.07 + 0.88 * veel, "grasdiep": 0.12 + 0.88 * veel, "pad": 0.05 + 0.55 * veel, "akker": 0.05 + 0.2 * veel, "steen": 0.04 + 0.40 * veel,
		"hout": 0.05 + 0.40 * veel, "zand": 0.02 + 0.14 * veel}.get(hoe, 0.0)
	var s := Stempels.strooi(px, Vector2i(8, 6), kans * regels.get("blad", 1.0), ["blad_groot", "blad_goud", "blad_rood", "blad_groot_y", "blad_oranje", "blad_om", "blad_groot",
		"blad_geel"], zaad + 52)
	if s.a > 0.0: return s
	var g := groen(c)
	if g < 0.0: return c
	return uit(GRAS_H, g)

static func _lentegrond(hoe: String, p: Vector2i, px: Vector2i, zaad: int, c: Color) -> Color:
	var g := groen(c)
	if not hoe.begins_with("gras"):
		var kans := 0.16 * smoothstep(0.55, 0.85, Ruis.wolk(p.x, p.y, 24.0, zaad + 53))
		var s := Stempels.strooi(px, Vector2i(7, 5), kans, ["blaadje_roze", "blaadje_wit"], zaad + 54)
		return s if s.a > 0.0 else (c if g < 0.0 else uit(GRAS_L, g))
	var s := Stempels.strooi(px, Vector2i(9, 8), 0.04 + 0.72 * smoothstep(0.50, 0.78, Ruis.wolk(p.x, p.y, 19.0, zaad + 55)), [["narcis", "madelief_klein"], ["krokus", "krokus_wit"],
		["madelief", "madelief_klein"]][Ruis.heel(floori(p.x / 34.0), floori(p.y / 34.0), zaad) % 3], zaad + 56)
	if s.a > 0.0: return s
	return c if g < 0.0 else uit(GRAS_L, g)

## Stroken in de verte: bos, heuvels, bergen, velden.
static func _verte(p: Vector2i, zaad: int, c: Color) -> Color:
	var f := familie(c)
	var g: float = f[1] if not f.is_empty() else groen(c)
	var fam: String = f[0] if not f.is_empty() else ""
	if g < 0.0: return c
	var bosje := Ruis.vlek(p.x, p.y * 0.8, 9.0, zaad + 61)
	match nu:
		"winter":
			if fam == "naald": return uit(DENWIT, g)
			if fam in ["loof", "herfst", "bloesem", "wilg"]: return uit(TAKKEN, g + 0.4)
			return Palet.SNEEUW[clampi(roundi(g * 0.8 - 1.0), 0, 4)]
		"lente":
			if fam in ["loof", "herfst", "bloesem"]: return uit(ROZEBLOEI if bosje > 0.72 else (WITBLOEI if bosje < 0.22 else BLAD_L), g)
			return c if fam == "naald" else uit(GRAS_L, g)
	if fam in ["loof", "herfst", "bloesem", "wilg"]: return uit(GOUD if bosje > 0.60 else (ORANJE if bosje > 0.42 else (ROOD if bosje > 0.28 else GEELGROEN)), g)
	return c if fam == "naald" else uit(GRAS_H, g)

## Bos van dichtbij: alles wat groen is hoort bij de bomen, ook gemengde kleuren.
static func _kruin(p: Vector2i, zaad: int, c: Color) -> Color:
	var g := groen(c)
	if g < 0.0 and c.h > 0.40 and c.h < 0.52 and _helder(c) < 0.45: g = 6.0          # de donkere diepte tussen de stammen
	if g < 0.0: return c
	var v := Ruis.vlek(p.x, p.y * 0.8, 17.0, zaad + 62) if g > 1.7 else 0.5       # in de nevel een kleur, anders worden het vlekken
	match nu:
		"winter": return uit(RIJP, g + 0.4)
		"lente": return uit((ROZEBLOEI if v > 0.5 else WITBLOEI) if g < 3.6 and absf(v - 0.5) > 0.2 and Ruis.punt(p.x >> 1, p.y >> 1, zaad + 63) < 0.45 else BLAD_L, g)
	return uit(GOUD if v > 0.56 or g <= 1.7 else (ORANJE if v > 0.34 else ROOD), g)

## Een lappendeken van bloemenvelden in de verte. Het groen en de weg gaan gewoon mee; de kleur van een veld wordt stoppel, akker of sneeuw.
static func _velden(p: Vector2i, zaad: int, c: Color) -> Color:
	if nu == "lente" or groen(c) >= 0.0: return _verte(p, zaad, c)
	var h := _helder(c)
	if nu == "winter": return Palet.SNEEUW[clampi(roundi((0.92 - h) * 9.0), 0, 3)]
	if c in Palet.ZAND: return c
	if c.h > 0.08 and c.h < 0.17: return Palet.ZAND[2] if h > 0.80 else Palet.ZAND[3]                    # koren wordt stoppel
	if c.h > 0.6 and c.h < 0.8: return GRAS_H[4] if h > 0.72 else GRAS_H[5]                             # lavendel is gemaaid
	return Palet.AARDE[1] if h > 0.76 else Palet.AARDE[2]                                               # de rest is omgeploegd

## Een bloemenveld dat in de lente een bollenveld is: banen tulpen, elke baan een kleur. Verder gewoon gras.
static func _bollen(p: Vector2i, px: Vector2i, zaad: int, c: Color) -> Color:
	if nu != "lente": return stofkleur("gras", p, px, zaad, c)
	var baan := posmod(p.y, 6)
	if baan >= 4: return GRAS_L[3 if baan == 4 else 4]
	var rij: Array = [Palet.ROOD, Palet.GEEL, Palet.ROZE, Palet.WITHOUT, Palet.LILA][posmod(floori(p.y / 6.0), 5)]
	return rij[Ruis.heel(px.x >> 1, px.y, zaad) % 3 + (0 if baan < 2 else 1)] if Ruis.heel(px.x >> 1, px.y >> 1, zaad + 1) % 6 else GRAS_L[2]

## Een getekend dorpje in de verte: in de winter wit op de zonkant van de daken; de schaduwkant houdt zijn kleur, anders zie je geen dorp meer.
static func _dorpje(p: Vector2i, zaad: int, c: Color) -> Color:
	if nu == "winter":
		for rij: Array in [Palet.DAKPAN, Palet.BLAUW, Palet.BAKSTEEN]:
			if c == rij[1]: return Palet.SNEEUW[0]
			if c == rij[2]: return rij[2]
	return _verte(p, zaad, c)

## Voor een plek waar altijd sneeuw ligt: in de lente dooit ze, in de herfst is het de eerste sneeuw. Er komen plekken gras door.
static func _dooi(p: Vector2i, px: Vector2i, zaad: int, c: Color) -> Color:
	if nu == "winter": return c
	var v := Ruis.wolk(p.x, p.y, 15.0, zaad + 81) + (Ruis.punt(p.x >> 1, p.y >> 1, zaad + 82) - 0.5) * 0.08
	var grens := 0.42 if nu == "lente" else 0.38
	if v > grens + 0.03: return c
	if v > grens: return Palet.SNEEUW[3]
	return stofkleur("gras", p, px, zaad, Gras.kleur(p, px, zaad, ""))

# ------------------------------------------------------------------ gestrooide stempels

const Stempels := preload("res://texturen/stempels.gd")
## Extra stempels; ze staan ook in texturen/stempels.gd, zodat elke plek ze mag gebruiken.
const _STROOI := {
	"herfst": {"madelief": ["blad_goud", "blad_oranje"], "madelief_klein": ["blad_geel", "madelief_klein"], "boterbloem": ["blad_geel", "paddo_bruin"], "klaproos": ["blad_rood",
		"paddo"], "korenbloem": ["blad_om", "takje"],
		"klokje": ["paddo_bruin", "blad_rood"], "tulp_roze": ["paddo", "blad_oranje"], "tulp_geel": ["blad_geel"], "klaver": ["klaver",
			"blad_oranje"], "hartjesblad": ["blad_goud"], "paardenbloem": ["pluis", "blad_geel"]},
	"winter": {"spriet": ["", "dor_klein", ""], "spriet_hoog": ["dor", "", "", ""], "pol": ["dor", "sneeuwpol", "", ""], "graspluim": ["dor", ""], "kiezel": ["sneeuwpol", "kiezel"],
		"kiezels": ["sneeuwpol", "kiezels", ""], "helm": ["dor"], "helm_kort": ["dor_klein", ""],
		"paddo": ["sneeuwpol"], "paddo_bruin": ["sneeuwpol"], "takje": ["takje", ""], "blad_geel": [""], "kei": ["kei_sneeuw"], "stro": ["dor_klein"]},
	"lente": {"klaproos": ["tulp_rood", "tulp_geel"], "korenbloem": ["druifje", "krokus"], "boterbloem": ["narcis", "boterbloem"], "klokje": ["krokus", "druifje"],
		"madelief": ["madelief", "narcis"], "blad_geel": ["blaadje_roze"], "paddo": ["krokus"], "paddo_bruin": ["krokus_wit"], "blad_oranje": ["blaadje_wit"]},
}
const _BLOEM := ["madelief", "madelief_klein", "boterbloem", "klaproos", "korenbloem", "klokje", "tulp_roze", "tulp_geel", "klaver", "hartjesblad", "paardenbloem"]

## Welke stempel ligt er nu? "" = geen. `nr` = een vast getal per stempel.
static func stempel(naam: String, nr: int) -> String:
	if nu == "" or binnen: return naam
	var r: Dictionary = _STROOI[nu].merged(regels.get("strooi", {}), true)
	if r.has(naam): return r[naam][(nr >> 5) % r[naam].size()]
	if nu == "winter" and naam in _BLOEM: return ""
	return naam

## Wat er op het gras van elke plek vanzelf bij komt (REGELS.extra: hoeveel keer zoveel, 0 = niets).
static func strooi(plek_) -> void:
	var n: float = regels.get("extra", 1.0) * plek_.b * plek_.h / 97200.0
	if n <= 0.0: return
	var op := {"op": ["gras", "mos", "@gras"]}
	if nu == "herfst":
		plek_.strooi(["paddo", "paddo_bruin", "paddo_bruin"], plek_.overal(), int(9 * n), op.merged({"groep": 3, "zaad": 501}))
	elif nu == "lente":
		plek_.strooi(["tulp_rood", "tulp_geel", "tulp_roze"], plek_.overal(), int(9 * n), op.merged({"groep": 4, "zaad": 503}))
		plek_.strooi(["narcis"], plek_.overal(), int(10 * n), op.merged({"groep": 4, "zaad": 504}))
		plek_.strooi(["krokus", "krokus", "krokus_wit"], plek_.overal(), int(10 * n), op.merged({"groep": 5, "zaad": 505}))

# ------------------------------------------------------------------ de kaart en andere tekeningen met tas/penseel.gd

## Een los plaatje uit het penseel, voor de omlijning erom komt (kl = Color of null, b breed, h hoog): het blad verkleurt, en in de winter
## ligt er sneeuw op alles wat de lucht ziet.
static func tekening(kl: Array, b: int, h: int) -> Array:
	var uit_ := kl.duplicate()
	var soort := b
	for i in range(0, kl.size(), 7): if kl[i] != null: soort += i * (1 + int(kl[i].g8))
	soort = Ruis.heel(soort, h, 4) >> 3
	for x in b:
		var onder := 0
		var dik := 3 + int(Ruis.vlek(x, 3.0, 4.0, 27) * 3.0)
		for y in h:
			var c = kl[y * b + x]
			if c == null: continue
			var f := familie(c)
			if f.is_empty() and groen(c) >= 0.0 and (c as Color).h < 0.41 and (c as Color).s > 0.30: f = ["lijn", groen(c)]        # de donkere lijntjes tussen twee vormen
			if not f.is_empty() and not f[0] in ["herfst", "bloesem"]:
				var v := Ruis.vlek(x, y, 7.0, soort % 91)
				if f[0] in ["loof", "wilg", "lijn"]: c = uit(blad(soort, v), f[1]) if nu != "lente" or v < 0.5 or soort % 3 == 0 else uit(ROZEBLOEI if soort % 3 == 1 else WITBLOEI, f[1])
				elif f[0] == "naald": c = uit(DENWIT, maxf(2.0, f[1])) if nu == "winter" else c
				elif nu == "winter": c = Palet.SNEEUW[clampi(int(f[1]) - 1, 0, 4)]
				else: c = gras(f[1])
			onder += 1
			if nu == "winter" and onder <= dik and not c in Palet.GLOEI: c = Palet.SNEEUW[0 if onder < dik else 2]
			uit_[y * b + x] = c
	return uit_

## Het land op de kaart, voor er iets op staat: gras, wei, paden en stil water.
static func kaartgrond(x: int, y: int, c: Color) -> Color:
	if nu == "": return c
	var f := familie(c)
	var p := Vector2i(x, y)
	if not f.is_empty():
		if nu == "winter": return Palet.SNEEUW[clampi(int(f[1]) - 1 + (1 if Ruis.wolk(x, y, 19.0, 28) < 0.40 else 0), 0, 4)]
		var s := Stempels.strooi(p, Vector2i(9, 8), 0.55 * smoothstep(0.52, 0.72, Ruis.wolk(x, y, 17.0, 29)), ["blad_oranje", "blad_goud", "blad_rood",
			"blad_geel"] if nu == "herfst" else ["narcis", "krokus", "madelief_klein", "tulp_roze"], 30)
		return s if s.a > 0.0 else gras(f[1])
	if nu == "winter":
		if c in Palet.ROTS or c == Palet.STEEN[1]: return Palet.SNEEUW[1 + Palet.ROTS.find(c) % 3] if Ruis.wolk(x, y, 9.0, 31) < 0.62 else c
		if c in Palet.ZAND: return Palet.SNEEUW[1] if Ruis.wolk(x, y, 8.0, 32) < 0.5 else c.lerp(Palet.SNEEUW[2], 0.4)
		if c in Palet.MOERAS: return Sneeuw._ijs(p, p, 7)
		if c in Palet.WATER and x < 186: return Sneeuw._ijs(p, p, 7)              # de beken en het meertje, niet de zee
	return c

static func kaartpad(c: Color) -> Color:
	return c if nu != "winter" or not c in Palet.ZAND else uit(PLAT, Palet.ZAND.find(c) * 0.8).lerp(c, 0.25)
