# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het palet van alle plekken. Elke rij loopt van licht naar donker; in het licht wat geler, in de schaduw wat blauwer.
## Neem kleuren hieruit (of een tint ertussen); dan horen alle plekken bij elkaar.

const GRAS := [Color("#D3EBAC"), Color("#BDE09A"), Color("#ABD48C"), Color("#97C680"), Color("#80B477"), Color("#679C6C"), Color("#508264")]
const WEI := [Color("#E6EDA8"), Color("#D3E294"), Color("#BFD486"), Color("#A7C379"), Color("#8DAE6E"), Color("#739766")]
const LOOF := [Color("#DDEEA0"), Color("#C2E08E"), Color("#A3CE7E"), Color("#84B974"), Color("#68A06C"), Color("#4F8566"), Color("#3E6B5E")]
const NAALD := [Color("#B9DDA6"), Color("#97C795"), Color("#77AE87"), Color("#5A947A"), Color("#467B70"), Color("#386464")]
const WILG := [Color("#E9F0A6"), Color("#D3E38F"), Color("#B9D27F"), Color("#9CBE74"), Color("#7FA76C"), Color("#648D64")]
const HERFST := [Color("#FFE2A0"), Color("#FBC97F"), Color("#F0AA69"), Color("#DB8A5E"), Color("#BC6F58"), Color("#985A55")]
const BLOESEM := [Color("#FFF0F2"), Color("#FDDCE4"), Color("#F8C2D1"), Color("#EBA6BD"), Color("#D48BAA"), Color("#B47496")]
const MOS := [Color("#DCE79A"), Color("#C3D683"), Color("#A7C073"), Color("#8AA769"), Color("#6E8D60"), Color("#567459")]
const ZAND := [Color("#FDF0D2"), Color("#F8E4BD"), Color("#EFD5A6"), Color("#E2C290"), Color("#CDA87B"), Color("#B18C69")]
const AARDE := [Color("#E2C09A"), Color("#D0A982"), Color("#BA8F6C"), Color("#9F765B"), Color("#83604F"), Color("#684C46")]
const WATER := [Color("#E2F6F4"), Color("#C2E9EE"), Color("#A4DAE8"), Color("#88C8DF"), Color("#6EB2D2"), Color("#589AC2"), Color("#4A82AE")]
const ZEE := [Color("#D6F2EC"), Color("#AEE2E0"), Color("#86CDD6"), Color("#66B4CB"), Color("#5099BC"), Color("#437EA8")]
const MOERAS := [Color("#DDE8BE"), Color("#BFD3A8"), Color("#9DBA97"), Color("#7DA08A"), Color("#62867E"), Color("#4F6E72")]
const STEEN := [Color("#F4EFEA"), Color("#E2DBDA"), Color("#CBC4CA"), Color("#B0A9B6"), Color("#938CA0"), Color("#766F88")]
const ROTS := [Color("#EFE2D2"), Color("#DACABA"), Color("#C0AEA3"), Color("#A3928E"), Color("#85777B"), Color("#695F69")]
const GROT := [Color("#B9B2CC"), Color("#9E96B8"), Color("#837BA2"), Color("#6A638A"), Color("#544E72"), Color("#413C5B")]
const SNEEUW := [Color("#FFFFFF"), Color("#F4F8FC"), Color("#E5EEF7"), Color("#D0DFEE"), Color("#B7CBE2"), Color("#9BB2D2")]
const HOUT := [Color("#F1D6AA"), Color("#E2C094"), Color("#D0A87A"), Color("#B98F62"), Color("#9A7450"), Color("#7A5B45"), Color("#5F473D")]
const WITHOUT := [Color("#FFFDF6"), Color("#F5EFE4"), Color("#E4DCD4"), Color("#CBC2C2"), Color("#ABA2AC")]
const PLEISTER := [Color("#FFF6E6"), Color("#F9EAD2"), Color("#EFDBBE"), Color("#DEC5A6"), Color("#C4A78E")]
const BAKSTEEN := [Color("#F2C0A4"), Color("#E5A78C"), Color("#D38E78"), Color("#B87468"), Color("#97605C")]
const DAKPAN := [Color("#F7B79A"), Color("#EC9E82"), Color("#DB836E"), Color("#BE6A61"), Color("#9B5658")]
const BLAUW := [Color("#D9ECFA"), Color("#B5D8F2"), Color("#8DBCE4"), Color("#6A9CCF"), Color("#527EB2"), Color("#44658F")]
const LILA := [Color("#F0E6FA"), Color("#DACBF0"), Color("#BEAADF"), Color("#9F8AC8"), Color("#806EAB"), Color("#66588C")]
const ROZE := [Color("#FFE6EA"), Color("#FBCBD5"), Color("#F3A9BA"), Color("#E0879E"), Color("#C06A86"), Color("#985572")]
const ROOD := [Color("#F9B9A8"), Color("#EF937F"), Color("#DE6F62"), Color("#BE5555"), Color("#964650")]
const GEEL := [Color("#FFF6CC"), Color("#FFE9A0"), Color("#FBD673"), Color("#EDB952"), Color("#D0964A"), Color("#A97648")]
const MINT := [Color("#E2F6EA"), Color("#C2E8D6"), Color("#9DD5BF"), Color("#7ABCA6"), Color("#5D9E8D"), Color("#4B7F77")]

## Luchten, van boven (rij 0) naar de einder.
const LUCHT := {
	"dag": [Color("#8CC6EE"), Color("#9FD1F1"), Color("#B4DDF4"), Color("#CAE8F4"), Color("#DFF0EE"), Color("#F1F3E2"), Color("#FCF0D8")],
	"ochtend": [Color("#A9C9EC"), Color("#C2D3EE"), Color("#DBDCEC"), Color("#F0DFE2"), Color("#FBE2D2"), Color("#FFE9C6")],
	"avond": [Color("#5E62A6"), Color("#7C73B5"), Color("#9C85BF"), Color("#C097C2"), Color("#E0A8B8"), Color("#F5BEA6"), Color("#FFD9A2")],
	"nacht": [Color("#232A58"), Color("#2C3568"), Color("#374379"), Color("#465489"), Color("#5A6999"), Color("#7281A8")],
	"mist": [Color("#C9D6DE"), Color("#D3DEE2"), Color("#DEE5E4"), Color("#E8EAE3"), Color("#F1EEE2")],
	"winter": [Color("#A5CBEA"), Color("#B9D7EF"), Color("#CDE3F3"), Color("#E0ECF5"), Color("#F0F3F5"), Color("#FBF5EE")],
}

## Kleuren die licht geven: ze blijven 's avonds helder (ramen, lampen, vuur). Gebruik ze alleen daarvoor.
const LICHT := Color("#FFEBAA")
const LICHT_D := Color("#FFD27A")
const VUUR := Color("#FFAE54")
const GLOEI := [LICHT, LICHT_D, VUUR]

## Letters voor pixeltekeningen (kern/teken.gd en stempels). Punt of spatie = doorzichtig.
const LETTERS := {
	"w": Color("#FFFDF6"), "W": Color("#E4DCE4"), "k": Color("#5B4A55"), "K": Color("#7E6C76"),
	"g": Color("#ABD48C"), "G": Color("#80B477"), "h": Color("#D3EBAC"), "H": Color("#508264"),
	"y": Color("#FBD673"), "Y": Color("#EDB952"), "l": Color("#FFF6CC"), "o": Color("#F0AA69"), "O": Color("#DB8A5E"),
	"r": Color("#EF937F"), "R": Color("#BE5555"), "p": Color("#F8C2D1"), "P": Color("#E0879E"),
	"v": Color("#BEAADF"), "V": Color("#806EAB"), "b": Color("#8DBCE4"), "B": Color("#527EB2"), "c": Color("#C2E9EE"), "C": Color("#88C8DF"),
	"z": Color("#EFD5A6"), "Z": Color("#CDA87B"), "a": Color("#BA8F6C"), "A": Color("#83604F"),
	"s": Color("#CBC4CA"), "S": Color("#938CA0"), "t": Color("#F4EFEA"), "e": Color("#D0A87A"), "E": Color("#9A7450"),
	"m": Color("#9DD5BF"), "M": Color("#5D9E8D"),
}

## Kleur uit een rij: 0 = lichtste, 1 = donkerste (afgerond op een van de tinten, dus geen verloop).
static func tint(rij: Array, t: float) -> Color:
	return rij[clampi(int(t * rij.size()), 0, rij.size() - 1)]
