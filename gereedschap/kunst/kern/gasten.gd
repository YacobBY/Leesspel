# SPDX-License-Identifier: GPL-3.0-or-later
# Herkomst: art/gasten.gd van het rekenspel (Dierenhotel Kwispelsteeg, zelfde eigenaar). Erbij: houdingen schrik, juich, praat, wijs; dezelfde modelcode maakt ook de kop van het portret.
# Hier onder GPL-3.0-or-later, zie LICENSE in de projectwortel.
extends RefCounted
const ArtVorm := preload("res://kern/vorm.gd")
const JsGetal := preload("res://kern/jsgetal.gd")
const ArtPersoneel := preload("res://kern/personeel.gd")
const Klein := preload("res://kern/gasten_klein.gd")
const Kostuum := preload("res://kern/gasten_kostuum.gd")
const Ogen := preload("res://kern/gasten_oog.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const Kang := preload("res://kern/gasten_kangoeroe.gd")
const Maat := preload("res://kern/gasten_maat.gd")   ## hoe groot ze in de wereld zijn: Maat.MAAT
const Art := preload("res://kern/art.gd")
## The four guests, their fifteen poses, the three accessories and the feeding
## bowl — a one-to-one port of `demos/dierenhotel/art.js` (art-sound-rules.md
## §4, §5, §6, §7).  Pure: same arguments, same voxel list, always.
##
## Grid: x = length (0 = tail, ~29 = nose), y = height (0 = ground), z = depth
## 0..15 with the heart at 7.5.  The feeding bowl sits at x 26..33.

const INK := Color("#4A3B33")
const WIT := Color("#FFF7EC")
const OOG := Color("#5B4840")   ## soft dark brown, never black
const NEUS := Color("#7E6255")  ## nose / mouth line, one step softer still
const MOND := Color("#8C4650")
const TONG := Color("#EE93A0")
const BAND := Color("#6BC5A4")  ## the dog's collar

const SOORTEN := ["hond", "poes", "konijn", "gans", "vos", "kangoeroe"]   ## de kangoeroe staat in gasten_kangoeroe.gd

const MAATJES := ["egel", "muis", "uil", "vogel"]   ## lopen met de speler mee, zie Klein

const PAL := {          ## hond poes konijn gans vos muis: PAL in kern/gast/<dier>.gd, zie palet()
	# the two of 2026-10-07 (owner: "maak nog twee extra dieren"): no HTML original,
	# no golden plate in tests/gouden; the pixel goldens are the game's own
	# t = tenen, p = buidel, r = de rand van de buidel
	"kangoeroe": {"b": Color("#CB8461"), "d": Color("#A5654A"), "e": Color("#F2B3A6"), "l": Color("#FBE7D0"), "t": Color("#7F4B3A"), "p": Color("#EBC3A0"), "r": Color("#BE7F5C")},
	# de maatjes van het leesspel (gasten_klein.gd)
	"egel": {"b": Color("#A9866B"), "d": Color("#86654F"), "e": Color("#F2B9A6"), "l": Color("#FBE6CC")},
	"vogel": {"b": Color("#8DB9E2"), "d": Color("#6C98C8"), "e": Color("#F2A63C"), "l": Color("#FCE8CC")},
	"uil": {"b": Color("#B79BCB"), "d": Color("#937AB0"), "e": Color("#F4B45A"), "l": Color("#FBF0E2"), "i": Color("#FFD36B")},
}
const KOM := {
	"schaal": Color("#DFC6D6"), "rand": Color("#F8E7F1"),
	"brok": Color("#BC8149"), "brok2": Color("#97663A"),
}

## Accessories, in the fixed order that makes a list into one cache key.  The
## HTML's three come first and keep their places, so every key and every golden
## plate they had stays exactly what it was; the wardrobe of the shops follows
## (owner, 2026-09-24, see `KLEDING`).
const ACC_NAMEN := ["hoedje", "sjaaltje", "bal",
	"pet", "strohoed", "strik", "kroon",
	"streepsjaal", "das", "parels",
	"gympjes", "laarsjes", "sokjes", "slofjes",
	"zonnebril",
	# the extra goods of 2026-10-07 (owner: "nog extra accessoires om te kopen
	# bij de kraampjes"), after everything that was there, so no key changes
	"feestmuts", "bloem", "bandana", "belletjes",
	"zwemvliezen", "pantoffels", "regenlaarsjes",
	"tiara", "sterrenbril", "pompoen", "goudbal"]
const HOED := BAND
const HOED_LINT := WIT
const SJAAL := Color("#F6A957")      ## PAL.gans.e
const SJAAL_FR := WIT
const BAL_KL := Color("#F4C8D5")     ## PAL.poes.e
const BAL_BAND := WIT

## THE WARDROBE (owner, 2026-09-24: "meer aanpassingsmogelijkheden in de
## minigames, zoals kleding of andere outfit-opties" — "Maak ze niet te groot
## op het dier wanneer ze gedragen worden, het dier moet wel een beetje
## herkenbaar blijven").  Every piece has a SLOT, and an animal wears at most
## one piece per slot (`World.accessoire` takes the old one off).  Every piece
## stays small on purpose:
##   hoofd  at most three layers over the head, and never lower than the top
##          of the eyes (`_kop_vrij`), so the face always stays in view;
##   nek    at most one voxel off the skin;
##   poten  only repaints the paws (the bottom layers), nothing is added;
##   ogen   one voxel in front of the face, the eyes' own size;
##   speel  the ball of the HTML, held against the chest.
## `naam` and `lid` are what a card says ("de pet", "de gympjes"); `veel` marks
## a pair of things — shoes are sold per shoe, one per paw (`poten_van`).
## Only the shoe stall counts paws: elsewhere a pair (the souvenir stall's
## flippers and slippers, the luxury slippers) is one thing at one price.
const KLEDING := {
	"hoedje": {"slot": "hoofd", "icoon": "🎩", "naam": "hoedje", "lid": "het"},
	"sjaaltje": {"slot": "nek", "icoon": "🧣", "naam": "sjaaltje", "lid": "het"},
	"bal": {"slot": "speel", "icoon": "⚽", "naam": "bal", "lid": "de"},
	"pet": {"slot": "hoofd", "icoon": "🧢", "naam": "pet", "lid": "de"},
	"strohoed": {"slot": "hoofd", "icoon": "👒", "naam": "strohoed", "lid": "de"},
	"strik": {"slot": "hoofd", "icoon": "🎀", "naam": "strik", "lid": "de"},
	"kroon": {"slot": "hoofd", "icoon": "👑", "naam": "kroon", "lid": "de"},
	"streepsjaal": {"slot": "nek", "icoon": "🧣", "naam": "streepsjaal", "lid": "de"},
	"das": {"slot": "nek", "icoon": "👔", "naam": "das", "lid": "de"},
	"parels": {"slot": "nek", "icoon": "📿", "naam": "parelketting", "lid": "de"},
	"gympjes": {"slot": "poten", "icoon": "👟", "naam": "gympjes", "lid": "de", "veel": true},
	"laarsjes": {"slot": "poten", "icoon": "👢", "naam": "laarsjes", "lid": "de", "veel": true},
	"sokjes": {"slot": "poten", "icoon": "🧦", "naam": "sokjes", "lid": "de", "veel": true},
	"slofjes": {"slot": "poten", "icoon": "🥿", "naam": "gouden slofjes", "lid": "de", "veel": true},
	"zonnebril": {"slot": "ogen", "icoon": "🕶️", "naam": "zonnebril", "lid": "de"},
	# 2026-10-07: more to buy at the stalls.  Every icon is in fonts/tekens.txt;
	# every name keeps "<gast> draagt nu de <naam>!" under 40 characters.
	"feestmuts": {"slot": "hoofd", "icoon": "🥳", "naam": "feestmuts", "lid": "de"},
	"bloem": {"slot": "hoofd", "icoon": "🌸", "naam": "bloem", "lid": "de"},
	"bandana": {"slot": "nek", "icoon": "💙", "naam": "bandana", "lid": "de"},
	"belletjes": {"slot": "nek", "icoon": "🔔", "naam": "belletjes", "lid": "de"},
	"zwemvliezen": {"slot": "poten", "icoon": "🦆", "naam": "zwemvliezen", "lid": "de", "veel": true},
	"pantoffels": {"slot": "poten", "icoon": "🩰", "naam": "pantoffels", "lid": "de", "veel": true},
	"regenlaarsjes": {"slot": "poten", "icoon": "💙", "naam": "regenlaarsjes", "lid": "de", "veel": true},
	"tiara": {"slot": "hoofd", "icoon": "✨", "naam": "tiara", "lid": "de"},
	"sterrenbril": {"slot": "ogen", "icoon": "👓", "naam": "sterrenbril", "lid": "de"},
	"pompoen": {"slot": "speel", "icoon": "🎃", "naam": "pompoen", "lid": "de"},
	"goudbal": {"slot": "speel", "icoon": "🎾", "naam": "goudbal", "lid": "de"},
}
const SLOTEN := ["hoofd", "nek", "poten", "ogen", "speel"]

const PET_KL := Color("#6FA8DC")
const PET_KLEP := Color("#5A92C8")
const STRO := Color("#EFD08A")
const STRO_LINT := Color("#E97B8E")
const STRIK_KL := Color("#F28BB0")
const STRIK_KNOOP := Color("#D9709A")
const GOUD := Color("#F2C94C")
const GOUD_D := Color("#D9A93A")
const ROBIJN := Color("#E4574B")
const STREEP_KL := Color("#7FB3E0")
const DAS_KL := Color("#D96A6A")
const DAS_KNOOP := Color("#B85454")
const PAREL := Color("#FBF4E8")
const PAREL_D := Color("#E6D8C6")
const GYMP := Color("#E86A5E")
const LAARS := Color("#F2C94C")
const LAARS_RAND := Color("#E0B23A")
const SOK := Color("#F4A6C0")
const MONTUUR := Color("#4A3B45")
const GLAS := Color("#5E5470")
## the goods of 2026-10-07
const FEEST := Color("#F28BB0")
const BANDANA := Color("#5B8FD6")
const ZWEMVLIES := Color("#3FB59B")    ## sea green: orange vanished on the goose's own feet
const PANTOFFEL := Color("#B98BC4")
const PANTOFFEL_L := Color("#D9B8E0")
const REGEN := Color("#4F86C6")
const REGEN_RAND := Color("#8FBCE8")
const ZILVER_D := Color("#C4CBD6")
const SAFFIER := Color("#4F7BE0")
const STER_GLAS := Color("#BFE3F2")
const POMPOEN := Color("#F08A3C")
const POMPOEN_STEEL := Color("#4E8A4A")
## the tiara: silver a shade darker than white fur on a gold band, so it shows
## on the rabbit and the goose too (a near-white silver vanished against them)
const TIARA_KL := Color("#AEB8CC")
const TIARA_BAND := GOUD_D

## How many paws a guest stands on — shoes are sold one per paw.
static func poten_van(kind: String) -> int:
	return 2 if kind == "gans" else 4

## The slot a piece goes in ("" for a name the wardrobe does not know).
static func slot_van(naam: String) -> String:
	return str((KLEDING.get(naam, {}) as Dictionary).get("slot", ""))

## The fifteen poses (art-sound-rules.md §5).  All frame poses: real geometry,
## never a transform.
const POSE := {
	"rust":   {"hx": 0, "hy": 0, "oor": "rust", "staart": "mid", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0},
	"tril":   {"hx": 0, "hy": 0, "oor": "perk", "staart": "r", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0},
	"hap1":   {"hx": 1, "hy": -4, "oor": "vooruit", "staart": "l", "mond": 1, "oog": -1, "stap": 0, "zit": 0, "lig": 0},
	"hap2":   {"hx": 2, "hy": -7, "oor": "vooruit", "staart": "r", "mond": 1, "oog": -1, "stap": 0, "zit": 0, "lig": 0},
	"blijA":  {"hx": 0, "hy": 0, "oor": "perk", "staart": "l", "mond": 1, "oog": 1, "stap": 0, "zit": 0, "lig": 0},
	"blijB":  {"hx": 0, "hy": 2, "oor": "perk", "staart": "r", "mond": 1, "oog": 1, "stap": 0, "zit": 0, "lig": 0},
	"sip":    {"hx": 0, "hy": -1, "oor": "hang", "staart": "laag", "mond": 2, "oog": 2, "stap": 0, "zit": 0, "lig": 0},
	"zwaai":  {"hx": 0, "hy": 0, "oor": "rust", "staart": "l", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0},
	"kijk":   {"hx": -1, "hy": 1, "oor": "perk", "staart": "l", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0},
	"loopA":  {"hx": 1, "hy": 0, "oor": "rust", "staart": "l", "mond": 0, "oog": 0, "stap": 1, "zit": 0, "lig": 0},
	"loopB":  {"hx": 1, "hy": 0, "oor": "rust", "staart": "r", "mond": 0, "oog": 0, "stap": 2, "zit": 0, "lig": 0},
	"zit":    {"hx": 0, "hy": 1, "oor": "rust", "staart": "laag", "mond": 0, "oog": 0, "stap": 0, "zit": 1, "lig": 0},
	"zitsip": {"hx": 0, "hy": 0, "oor": "hang", "staart": "laag", "mond": 2, "oog": 2, "stap": 0, "zit": 1, "lig": 0},
	"lig":    {"hx": 0, "hy": -1, "oor": "hang", "staart": "laag", "mond": 0, "oog": 3, "stap": 0, "zit": 0, "lig": 1},
	"snuif":  {"hx": 1, "hy": -6, "oor": "vooruit", "staart": "mid", "mond": 0, "oog": -1, "stap": 0, "zit": 0, "lig": 0},
}
## Only these nine decide the canvas size of a card sprite.
const POSE_NAMEN := ["rust", "tril", "hap1", "hap2", "blijA", "blijB", "sip", "snuif", "loopA"]

## The frames of the arrival through the front door (owner, 2026-09-23: "een
## leuke animatie wanneer ze binnenkomen dat per dier anders is";
## art-sound-rules.md §5.2).  The cat slinks in low and stretches at the desk,
## the goose waddles in flapping its wings.  They are NOT in `POSE`: the
## fifteen there are the HTML's, each held against its golden plate, and these
## have no HTML original.  Same keys, plus two that only they use:
##   `buk`     the front sinks this many voxels at the nose while the rear
##             stays up (`bukken`, the mirror of `zitten`) — a stretch;
##   `vleugel` the goose's wings: 1 half raised, 2 raised high over the back.
const POSE_EXTRA := {
	"sluipA":   {"hx": 1, "hy": -2, "oor": "vooruit", "staart": "laag", "mond": 0, "oog": -1, "stap": 1, "zit": 0, "lig": 0, "buk": 2},
	"sluipB":   {"hx": 1, "hy": -2, "oor": "vooruit", "staart": "laag", "mond": 0, "oog": -1, "stap": 2, "zit": 0, "lig": 0, "buk": 2},
	"strek":    {"hx": 2, "hy": -2, "oor": "rust", "staart": "l", "mond": 1, "oog": 1, "stap": 0, "zit": 0, "lig": 0, "buk": 6},
	"fladder":  {"hx": 0, "hy": 1, "oor": "perk", "staart": "r", "mond": 1, "oog": 0, "stap": 0, "zit": 0, "lig": 0, "vleugel": 2},
	"fladderA": {"hx": 1, "hy": 0, "oor": "rust", "staart": "l", "mond": 0, "oog": 0, "stap": 1, "zit": 0, "lig": 0, "vleugel": 2},
	"fladderB": {"hx": 1, "hy": 0, "oor": "rust", "staart": "r", "mond": 0, "oog": 0, "stap": 2, "zit": 0, "lig": 0, "vleugel": 1},
	# The review of 2026-09-24 (owner: "Kun je alle animaties en personages
	# nakijken en verbeteren?").  These are DRAWN frames only: `World` shows
	# them in place of a plain `rust` or walking frame (`Dier.beeld`), while
	# the logical pose every game and test reads stays `rust` / `loopA` /
	# `loopB`.
	#   knipper   a blink: the eyes shut for two ticks now and then;
	#   loopM     the passing step between loopA and loopB, so a walk is a
	#             four-beat cycle (A, M, B, M) instead of two stiff stances;
	#   kwispelA/B  the tail swings left and right while a guest waits for you;
	#   sjokA/B   the sad walk out of a shop (owner, 2026-09-24: "het dier
	#             teleurgesteld de winkel uit ... en langzaam wegloopt"): head
	#             low, ears down, tail low, the corners of the mouth down.
	"knipper":  {"hx": 0, "hy": 0, "oor": "rust", "staart": "mid", "mond": 0, "oog": 3, "stap": 0, "zit": 0, "lig": 0},
	"loopM":    {"zweef": 1, "hx": 1, "hy": 1, "oor": "rust", "staart": "mid", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0},
	"kwispelA": {"hx": 0, "hy": 0, "oor": "perk", "staart": "l", "mond": 1, "oog": 0, "stap": 0, "zit": 0, "lig": 0},
	"kwispelB": {"hx": 0, "hy": 1, "oor": "perk", "staart": "r", "mond": 1, "oog": 0, "stap": 0, "zit": 0, "lig": 0},
	"sjokA":    {"hx": 1, "hy": -2, "oor": "hang", "staart": "laag", "mond": 2, "oog": 2, "stap": 1, "zit": 0, "lig": 0},
	"sjokB":    {"hx": 1, "hy": -2, "oor": "hang", "staart": "laag", "mond": 2, "oog": 2, "stap": 2, "zit": 0, "lig": 0},
	# Van het leesspel (2026-12-21). `zweef` = midden in de pas (de kangoeroe strekt dan zijn voeten); `steiger` tilt de voorkant zoveel voxels op (na de kleding, zoals `buk` hem laat zakken);
	# `hop` tilt alles op; `poot` 1 = wijst, 2 en 3 = zwaait (de gans en de uil doen het met een vleugel); `vleugel` 1 of 2 =
	# half of hoog; `adem` = de rug rijst; `mand` = een mandje in de bek; `last` = een pak op de rug; mond 3 = praten; oog 4 = grote ogen.
	"schrikA":  {"hx": -2, "hy": 2, "oor": "perk", "staart": "r", "mond": 3, "oog": 4, "stap": 0, "zit": 0, "lig": 0, "steiger": 5, "hop": 3, "vleugel": 2},
	"schrikB":  {"hx": -2, "hy": 1, "oor": "perk", "staart": "l", "mond": 3, "oog": 4, "stap": 0, "zit": 0, "lig": 0, "steiger": 2, "vleugel": 1},
	"juichA":   {"hx": 0, "hy": 2, "oor": "perk", "staart": "l", "mond": 3, "oog": 1, "stap": 0, "zit": 0, "lig": 0, "steiger": 6, "hop": 4, "poot": 2, "vleugel": 2},
	"juichB":   {"hx": 0, "hy": 0, "oor": "perk", "staart": "r", "mond": 1, "oog": 1, "stap": 0, "zit": 0, "lig": 0, "steiger": 2, "poot": 3, "vleugel": 1},
	"praatA":   {"hx": 1, "hy": 1, "oor": "perk", "staart": "l", "mond": 3, "oog": 0, "stap": 0, "zit": 0, "lig": 0},
	"praatB":   {"hx": 0, "hy": -1, "oor": "rust", "staart": "mid", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0},
	"wijs":     {"hx": 1, "hy": 1, "oor": "vooruit", "staart": "r", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0, "poot": 1},
	"wuifA":    {"hx": 0, "hy": 1, "oor": "perk", "staart": "l", "mond": 1, "oog": 0, "stap": 0, "zit": 0, "lig": 0, "poot": 2},
	"wuifB":    {"hx": 0, "hy": 1, "oor": "perk", "staart": "r", "mond": 1, "oog": 0, "stap": 0, "zit": 0, "lig": 0, "poot": 3},
	"draagt":   {"hx": 0, "hy": 2, "oor": "perk", "staart": "mid", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0, "mand": 1},
	"draagtA":  {"hx": 0, "hy": 2, "oor": "rust", "staart": "l", "mond": 0, "oog": 0, "stap": 1, "zit": 0, "lig": 0, "mand": 1},
	"draagtM":  {"zweef": 1, "hx": 0, "hy": 3, "oor": "rust", "staart": "mid", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0, "mand": 1},
	"draagtB":  {"hx": 0, "hy": 2, "oor": "rust", "staart": "r", "mond": 0, "oog": 0, "stap": 2, "zit": 0, "lig": 0, "mand": 1},
	"sjouw":    {"hx": 0, "hy": 0, "oor": "rust", "staart": "mid", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0, "last": 1},
	"sjouwA":   {"hx": 1, "hy": -1, "oor": "rust", "staart": "l", "mond": 0, "oog": 0, "stap": 1, "zit": 0, "lig": 0, "last": 1},
	"sjouwM":   {"zweef": 1, "hx": 1, "hy": 0, "oor": "rust", "staart": "mid", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0, "last": 1},
	"sjouwB":   {"hx": 1, "hy": -1, "oor": "rust", "staart": "r", "mond": 0, "oog": 0, "stap": 2, "zit": 0, "lig": 0, "last": 1},
	"dutA":     {"hx": 0, "hy": -2, "oor": "hang", "staart": "laag", "mond": 0, "oog": 3, "stap": 0, "zit": 0, "lig": 0, "dut": 1},
	"dutB":     {"hx": 1, "hy": -4, "oor": "hang", "staart": "laag", "mond": 0, "oog": 3, "stap": 0, "zit": 0, "lig": 0, "dut": 2},
	"slaaptA":  {"hx": 0, "hy": -3, "oor": "hang", "staart": "laag", "mond": 0, "oog": 3, "stap": 0, "zit": 0, "lig": 1},
	"slaaptB":  {"hx": 0, "hy": -3, "oor": "hang", "staart": "laag", "mond": 0, "oog": 3, "stap": 0, "zit": 0, "lig": 1, "adem": 1},
	# alleen de kangoeroe: iets uit de buidel halen en er weer in stoppen (A M B M A)
	"buidelA":  {"hx": 1, "hy": -2, "oor": "vooruit", "staart": "mid", "mond": 0, "oog": -1, "stap": 0, "zit": 0, "lig": 0, "buidel": 0},
	"buidelM":  {"hx": 1, "hy": -1, "oor": "vooruit", "staart": "l", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0, "buidel": 1},
	"buidelB":  {"hx": 0, "hy": 1, "oor": "perk", "staart": "r", "mond": 1, "oog": 1, "stap": 0, "zit": 0, "lig": 0, "buidel": 2},
	# alleen de uil: vliegen
	"vliegA":   {"hx": 1, "hy": 0, "oor": "rust", "staart": "mid", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0, "hop": 8, "vleugel": 2, "vlieg": 1},
	"vliegB":   {"hx": 1, "hy": 0, "oor": "rust", "staart": "mid", "mond": 0, "oog": 0, "stap": 0, "zit": 0, "lig": 0, "hop": 10, "vleugel": 1, "vlieg": 1},
}

## De houdingen van het leesspel, in de volgorde van het contactvel.
const HOUDINGEN := ["rust", "knipper", "loopA", "loopM", "loopB", "kwispelA", "kwispelB", "kijk", "tril",
	"praatA", "praatB", "wijs", "wuifA", "wuifB", "blijA", "blijB", "juichA", "juichB", "schrikA", "schrikB", "sip", "sjokA", "sjokB",
	"draagt", "draagtA", "draagtM", "draagtB", "sjouw", "sjouwA", "sjouwM", "sjouwB", "slaaptA", "slaaptB",
	"zit", "zitsip", "lig", "snuif", "hap1", "hap2", "sluipA", "sluipB", "strek", "fladderA", "fladderB", "vliegA", "vliegB", "buidelA", "buidelM", "buidelB"]

## One pose by name: the HTML's fifteen first, then the arrival's; an unknown
## name is `rust`, as it always was.
## Met een dier erbij: zoals dat dier het doet (kern/gast/); `achter` = van achteren gezien.
static func pose_van(naam: String, kind := "", achter := false) -> Dictionary:
	var p: Dictionary = POSE.get(naam, POSE_EXTRA.get(naam, POSE["rust"]))
	return Deel.houding(naam, p, gast(kind), achter) if GAST.has(kind) else p

const POOT := 7                     ## the bottom layers that `liggen` squashes
const KOM_CX := 29.5
const KOM_CZ := 7.5
const KOM_R := 3.9
const KOM_H := 4
const KOM_VOOR := 38

# --------------------------------------------------------------- de dieren zelf

## Elk van deze zes heeft een eigen bestand in kern/gast/ met zijn lijf, oren, staart, kleuren, houdingen en kleren. De afspraken staan
## boven in kern/gast/_deel.gd.
const GAST := ["hond", "poes", "konijn", "gans", "vos", "muis"]
static var _gast := {}

## Het bestand van een van de zes. Pas geladen als het nodig is: een halve zin in vos.gd houdt wie aan de poes werkt niet op.
static func gast(kind: String) -> GDScript:
	if not _gast.has(kind): _gast[kind] = load("res://kern/gast/%s.gd" % kind)
	return _gast[kind]

const Deel := preload("res://kern/gast/_deel.gd")

static func ogen(v: Array, p: Dictionary, x: int, y: int, z1: int, z2: int, o: Dictionary) -> void: Deel.ogen(v, p, x, y, z1, z2, o)
static func mond(v: Array, p: Dictionary, x: int, y: int, z1: int, z2: int, zacht: Color) -> void: Deel.mond(v, p, x, y, z1, z2, zacht)
static func duwen(stap: int) -> Array: return Deel.duwen(stap)

static func soort(kind: String, p: Dictionary) -> Array:
	if GAST.has(kind): return gast(kind).maak(p)
	if kind == "kangoeroe": return Kang.maak(p)
	if kind in MAATJES:
		if not p.has("pal"):
			p = p.duplicate()
			p["pal"] = PAL[kind]
		return Klein.maak(kind, p)
	return gast("hond").maak(p)

# ------------------------------------------------------------- zitten / liggen

## Sitting: the rear sinks, the head stays up.  No second model per species.
static func zitten(v: Array) -> Array:
	var x0 := 1 << 30
	var x1 := -(1 << 30)
	for p in v:
		x0 = mini(x0, p["x"])
		x1 = maxi(x1, p["x"])
	var sp := maxi(1, x1 - x0)
	for p in v:
		var t := float(p["x"] - x0) / float(sp)
		var zak := JsGetal.rond((1.0 - t) * (1.0 - t) * 5.0)
		p["y"] = maxi(0, p["y"] - zak)
	return v

## Lying: the bottom POOT layers are squashed to 30 %, everything above shifts
## down with them.  Light is baked AFTER this step, so no shadow falls wrong.
static func liggen(v: Array) -> Array:
	var plat := JsGetal.rond(POOT * 0.3)
	for p in v:
		var y: int = p["y"]
		p["y"] = JsGetal.rond(y * 0.3) if y <= POOT else y - POOT + plat
	return v

## Stretching (the arrival's `buk`, POSE_EXTRA): the mirror of `zitten` — the
## FRONT sinks, up to `buk` voxels at the nose, and the rear stays where it is,
## so the front paws flatten on the floor and the back slopes up to the tail.
static func bukken(v: Array, buk: float) -> Array:
	var x0 := 1 << 30
	var x1 := -(1 << 30)
	for p in v:
		x0 = mini(x0, p["x"])
		x1 = maxi(x1, p["x"])
	var sp := maxi(1, x1 - x0)
	for p in v:
		var t := float(p["x"] - x0) / float(sp)
		var zak := JsGetal.rond(t * t * buk)
		p["y"] = maxi(0, p["y"] - zak)
	return v

## Steigeren (schrikken, juichen): alles voor de achterpoten gaat omhoog, tot `hoog` voxels bij de neus.
static func steigeren(v: Array, hoog: float) -> Array:
	for p in v:
		p["y"] += roundi(hoog * clampf((float(p["x"]) - 9.0) / 12.0, 0.0, 1.0))
	return v

## De houding na het aankleden: zakken, liggen, bukken of steigeren.
static func _buig(v: Array, p: Dictionary, kind := "") -> Array:
	if p.get("hop", 0) and not GAST.has(kind):
		for q in v: q["y"] += int(p["hop"])
	if kind == "kangoeroe": return v          # die staat al in zijn houding
	if GAST.has(kind): Deel.buig(v, p)
	if p["lig"]:
		if p.get("adem", 0):
			for q in v:
				if int(q["y"]) > POOT + 1 and int(q["x"]) < 15: q["y"] += 1
		return liggen(v)
	if p["zit"]:
		return zitten(v)
	if p.get("buk", 0):
		return bukken(v, float(p["buk"]))
	if p.get("steiger", 0):
		return steigeren(v, float(p["steiger"]))
	return v

# ----------------------------------------------------------------- accessoires

## Where the head `[mid-x, top-y, rx, rz]` and the neck `[x0, y0, x1, y1,
## radius, depth, place on the neck axis, extra thickness]` of this species sit
## in this pose — exactly the numbers of the model functions above, the goose's
## hx/hy rewrite included, so the outfit moves with biting and sniffing.
static func ankers(kind: String, p: Dictionary) -> Dictionary:
	if GAST.has(kind): return gast(kind).ankers(p)
	if kind in MAATJES: return Klein.ankers(kind, p)
	if kind == "kangoeroe": return Kang.ankers(p)
	return gast("hond").ankers(p)

## A flat brim sunk one layer into the head plus a rounded crown, three layers
## high: a cap, not a box.  Rabbit ears are higher than the crown and stick out.
##
## `til` lifts it and `krimp` narrows brim and crown (the review of 2026-09-24):
## on the goose's small head the HTML's cap sat over the eyes and was wider than
## the head, so a goose in a hat was a hat on a beak.  0 and 0 is the HTML's
## cap exactly (the golden plate `gast_hond_rust_g4_hoedje`).
static func hoedje(v: Array, k: Array, til := 0, krimp := 0.0, B = ArtVorm) -> void:
	var cx: float = k[0]
	var y := JsGetal.vloer(k[1]) + til
	var rx: float = float(k[2]) - krimp
	var rz: float = float(k[3]) - krimp
	B.ell(v, cx, y - 0.2, 7.5, rx + 0.7, 0.9, rz + 0.7, HOED, {"e": 3.0})
	var bol: Array = []
	B.ell(bol, cx, y, 7.5, rx - 0.8, 3.2, rz - 0.8, HOED, {"e": 3.0, "ymin": y})
	B.verf(bol, -99, 99, y + 1, y + 1, -99, 99, HOED_LINT)
	v.append_array(bol)

## A disc across the neck axis — a ring, not a thicker neck.  `dak` holds the
## highest y of the animal per x-column; the collar never rises above it.
static func ring(v: Array, x0: float, y0: float, x1: float, y1: float, cz: float,
		r: float, rz: float, c: Color, tm: float, halfdik: float, dak: Dictionary) -> void:
	var dx := x1 - x0
	var dy := y1 - y0
	var l := sqrt(dx * dx + dy * dy)
	if l == 0.0:
		l = 1.0
	var ta := tm - halfdik / l
	var tb := tm + halfdik / l
	for x in range(JsGetal.vloer(minf(x0, x1) - r), JsGetal.plafond(maxf(x0, x1) + r) + 1):
		if not dak.is_empty() and not dak.has(x):
			continue
		for y in range(JsGetal.vloer(minf(y0, y1) - r), JsGetal.plafond(maxf(y0, y1) + r) + 1):
			if not dak.is_empty() and y > int(dak[x]):
				continue
			var t := ((x - x0) * dx + (y - y0) * dy) / (l * l)
			if t < ta or t > tb:
				continue
			var qx := x0 + dx * t
			var qy := y0 + dy * t
			var d2 := (x - qx) * (x - qx) + (y - qy) * (y - qy)
			if d2 > r * r:
				continue
			var zr := rz * (0.55 + 0.45 * sqrt(1.0 - d2 / (r * r)))
			for z in range(JsGetal.plafond(cz - zr), JsGetal.vloer(cz + zr) + 1):
				v.append({"x": x, "y": y, "z": z, "k": c})

## The same disc, but repainting EXISTING voxels only, so the scarf always runs
## over the outermost face of chin, neck and chest.  `plafond` keeps the paint
## under the neckline: ears laid along the back stay their own colour.
static func ring_verf(v: Array, x0: float, y0: float, x1: float, y1: float, cz: float,
		r: float, rz: float, c: Color, tm: float, halfdik: float, plafond: float) -> void:
	var dx := x1 - x0
	var dy := y1 - y0
	var l := sqrt(dx * dx + dy * dy)
	if l == 0.0:
		l = 1.0
	var ta := tm - halfdik / l
	var tb := tm + halfdik / l
	for p in v:
		if p["y"] > plafond:
			continue
		var t: float = ((p["x"] - x0) * dx + (p["y"] - y0) * dy) / (l * l)
		if t < ta or t > tb:
			continue
		var qx: float = x0 + dx * t
		var qy: float = y0 + dy * t
		var d2: float = (p["x"] - qx) * (p["x"] - qx) + (p["y"] - qy) * (p["y"] - qy)
		if d2 > r * r:
			continue
		var zr := rz * (0.55 + 0.45 * sqrt(1.0 - d2 / (r * r)))
		if absf(p["z"] - cz) <= zr:
			p["k"] = c

## Where does the model stop in a column, on the viewer's side?  The viewer
## sees the +x, +y and +z faces, so the highest z is the skin facing him.
## Returns [z, lowest y, highest y] of the columns x0..x1, or [] for nothing.
static func huid(v: Array, x0: int, x1: int, y0: int, y1: int) -> Array:
	var z := -(1 << 30)
	var ya := 1 << 30
	var yb := -(1 << 30)
	for p in v:
		if p["x"] < x0 or p["x"] > x1 or p["y"] < y0 or p["y"] > y1:
			continue
		z = maxi(z, p["z"])
		ya = mini(ya, p["y"])
		yb = maxi(yb, p["y"])
	return [] if z == -(1 << 30) else [z, ya, yb]

## The same skin in one pass: per column the highest z.  Key = x * 4096 + y.
static func huid_kaart(v: Array) -> Dictionary:
	var m := {}
	for p in v:
		var k: int = int(p["x"]) * 4096 + int(p["y"])
		if not m.has(k) or p["z"] > m[k]:
			m[k] = p["z"]
	return m

## The lowest point ON SCREEN of the voxels v[van..tot) — the same formula the
## bake uses, so it shows whether something hangs out under the animal.
static func py_max(v: Array, van: int, tot: int) -> float:
	var m := -1e9
	for i in range(van, tot):
		var p: Dictionary = v[i]
		var q: float = (p["x"] + p["z"]) * (ArtVorm.S / 2.0) - (p["y"] + 1) * ArtVorm.HG
		if q > m:
			m = q
	return m

## Per x-column the highest y of the model: the roof the collar stays under.
static func dak_van(v: Array) -> Dictionary:
	var m := {}
	for p in v:
		var x: int = p["x"]
		if not m.has(x) or p["y"] > m[x]:
			m[x] = p["y"]
	return m

## A thick collar around the neck plus a slip hanging over the chest toward the
## viewer, with a white fringe at the bottom.
##
## `o` sizes and colours it; empty is the HTML's scarf exactly (the golden
## plate `gast_hond_rust_g4_sjaaltje`):
##   kl, fr      the cloth and the fringe (SJAAL, SJAAL_FR)
##   streep      a second colour in diagonal stripes (none)
##   band        half the width of the painted band along the neck (1.8)
##   ring, ringdik  how far the collar stands off the neck, and its width (1.2, 2.2)
##   slip, breed    how many layers the slip hangs down, and its width (7, 4)
## `sjaal_maat(kind)` gives the smaller animals a smaller scarf (review of
## 2026-09-24): on the goose the HTML's scarf coloured the whole neck from the
## body up to the beak, and on the cat and the rabbit its slip covered the
## chest.
static func sjaaltje(v: Array, h: Array, o: Dictionary = {}) -> void:
	var kl: Color = o.get("kl", SJAAL)
	var fr: Color = o.get("fr", SJAAL_FR)
	var band: float = o.get("band", 1.8)
	var uit: float = o.get("ring", 1.2)
	var ringdik: float = o.get("ringdik", 2.2)
	var slip: int = o.get("slip", 7)
	var breed: int = o.get("breed", 4)
	var tm: float = h[6]
	var dik: float = h[7]
	var r: float = float(h[4]) + dik
	var rz: float = float(h[5]) + dik
	var x0: float = h[0]
	var y0: float = h[1]
	var x1: float = h[2]
	var y1: float = h[3]
	var dak := dak_van(v)
	var sy := JsGetal.rond(y0)
	var plafond := float(JsGetal.rond(maxf(y0, y1)))
	for x in dak.keys():
		if dak[x] > plafond:
			dak[x] = plafond
	ring_verf(v, x0, y0, x1, y1, 7.5, r + band, rz + band, kl, tm, band, plafond)
	ring(v, x0, y0, x1, y1, 7.5, r + uit, rz + uit, kl, tm, ringdik, dak)
	# First measure every place, then put them down: otherwise layer 2 measures
	# the slip of layer 1.
	var kaart := huid_kaart(v)
	var lagen: Array = []
	var basis := JsGetal.rond(x0)
	for y in slip:
		var yy := sy - y
		var xm := basis + 2
		while xm > basis - 3:
			if kaart.has(xm * 4096 + yy):
				break
			xm -= 1
		for i in breed:
			var k := (xm - i) * 4096 + yy
			if kaart.has(k):
				lagen.append([xm - i, yy, int(kaart[k]) + 1, fr if y == slip - 1 else kl])
	for l in lagen:
		ArtVorm.bx(v, l[0], l[1], l[2], 1, 1, 2, l[3])
	if o.has("streep"):
		# diagonal stripes over everything the scarf painted or added — the
		# animal's own colours never equal the cloth, so only the scarf changes
		var streep: Color = o["streep"]
		for p in v:
			if p["k"] == kl and (int(p["x"]) + int(p["y"])) % 3 == 0:
				p["k"] = streep

## The scarf's size per species (see `sjaaltje`); the dog keeps the HTML's.
static func sjaal_maat(kind: String) -> Dictionary:
	if GAST.has(kind): return gast(kind).SJAAL
	match kind:
		"egel", "vogel": return {"band": 0.8, "ring": 0.6, "ringdik": 1.0, "slip": 3, "breed": 2}
		"uil": return {"band": 0.5, "ring": 0.7, "ringdik": 0.8, "slip": 3, "breed": 2}
	return {}

## A ball with a white equator against the chest, fixed to the SKIN of the
## already-posed model, so it stays a round ball even lying in bed.
static func bal(v: Array, h: Array, kl: Color = BAL_KL, band: Color = BAL_BAND) -> void:
	var sx := JsGetal.rond(h[0])
	var k := huid(v, sx - 2, sx, -(1 << 30), 1 << 30)
	if k.is_empty():
		return
	var r := 2.7
	var cy := JsGetal.rond(k[1] + (k[2] - k[1]) * 0.45)
	var n0 := v.size()
	var onder := py_max(v, 0, n0)
	ArtVorm.ell(v, sx + 1.5, cy, k[0] + 1.4, r, r, r, kl, {"e": 2.2})
	# The ball may not sink below the animal: lying down it would stick out
	# exactly in the strip where a bed passes.
	var zak := JsGetal.plafond((py_max(v, n0, v.size()) - onder + 1) / float(ArtVorm.HG))
	if zak > 0:
		for i in range(n0, v.size()):
			v[i]["y"] = int(v[i]["y"]) + zak
		cy += zak
	for i in range(n0, v.size()):
		if v[i]["y"] == cy:
			v[i]["k"] = band

# ----------------------------------------------------------- de garderobe

## The lowest layer a hat may use: the one over the top of the eyes (the rows
## `ogen()` paints in each model), so a hat never covers the face.
static func _kop_vrij(kind: String, p: Dictionary) -> int:
	if GAST.has(kind): return gast(kind).kop_vrij(p)
	if kind in MAATJES: return Klein.kop_vrij(kind, p)
	return Kang.kop_vrij(p) if kind == "kangoeroe" else 20 + int(p["hy"])

## Where the eyes of this species sit in this pose — the numbers of its
## `ogen()` call: [x, y, rows, width, z of the left eye, z of the right eye].
static func _ogen_van(kind: String, p: Dictionary) -> Array:
	if GAST.has(kind): return gast(kind).ogen_van(p)
	if kind in MAATJES: return Klein.ogen_van(kind, p)
	return Kang.ogen_van(p) if kind == "kangoeroe" else gast("hond").ogen_van(p)

## A cap: a low dome on the head, a flat peak over the face and a button on
## top.  Three layers, and the peak stays over the eyes, not on them.
static func pet(v: Array, k: Array, y0: int, B = ArtVorm) -> void:
	var cx := float(k[0]) - 0.4
	var rx := maxf(1.6, float(k[2]) - 0.7)
	var rz := maxf(1.8, float(k[3]) - 0.8)
	B.ell(v, cx, y0, 7.5, rx, 2.4, rz, PET_KL, {"e": 2.6, "ymin": y0})
	B.ell(v, cx + rx + 0.6, y0, 7.5, 1.9, 0.5, maxf(1.2, rz - 1.0), PET_KLEP, {"e": 2.4})
	B.bx(v, JsGetal.rond(cx), y0 + 3, 7, 1, 1, 2, WIT)

## A straw hat: a brim one layer thick, a little wider than the head, and a
## low crown with a pink ribbon round it.
static func strohoed(v: Array, k: Array, y0: int, B = ArtVorm) -> void:
	var cx: float = k[0]
	var rx: float = k[2]
	var rz: float = k[3]
	B.ell(v, cx, y0, 7.5, rx * 1.18, 0.5, rz * 1.12, STRO, {"e": 2.6})
	var bol: Array = []
	B.ell(bol, cx, y0 + 1, 7.5, maxf(1.4, rx - 1.4), 1.9, maxf(1.6, rz - 1.4), STRO,
		{"e": 3.0, "ymin": y0 + 1})
	B.verf(bol, -99, 99, y0 + 1, y0 + 1, -99, 99, STRO_LINT)
	v.append_array(bol)

## A bow on top of the head: a knot in the middle and a loop to each side that
## rises outward.  In front of the cat's and the rabbit's ears, not in them.
static func strik(v: Array, k: Array, y0: int, B = ArtVorm) -> void:
	var x := JsGetal.rond(float(k[0]))
	var lus := 2 if float(k[3]) < 4.0 else 3
	B.bx(v, x, y0, 7, 2, 2, 2, STRIK_KNOOP)
	for i in lus:
		var h := 2 if i == 0 else 3
		B.bx(v, x, y0, 6 - i, 2, h, 1, STRIK_KL)
		B.bx(v, x, y0, 9 + i, 2, h, 1, STRIK_KL)

## A little crown: a gold ring on the head with every other cell a point, and
## a ruby at the front.  Smaller than the head, so the ears stay out of it.
static func kroon(v: Array, k: Array, y0: int, kl: Color = GOUD, kl_d: Color = GOUD_D,
		steen: Color = ROBIJN) -> void:
	var cx: float = k[0]
	var r := maxf(1.5, minf(float(k[2]), float(k[3])) - 1.5)
	var voor := Vector2i(-(1 << 20), 0)
	for x in range(JsGetal.vloer(cx - r - 1.0), JsGetal.plafond(cx + r + 1.0) + 1):
		for z in range(JsGetal.vloer(7.5 - r - 1.0), JsGetal.plafond(7.5 + r + 1.0) + 1):
			var d := Vector2(float(x) - cx, float(z) - 7.5).length()
			if d > r + 0.5 or d < r - 0.8:
				continue
			v.append({"x": x, "y": y0, "z": z, "k": kl_d})
			v.append({"x": x, "y": y0 + 1, "z": z, "k": kl})
			if (x + z) % 2 == 0:
				v.append({"x": x, "y": y0 + 2, "z": z, "k": kl})
			if x > voor.x or (x == voor.x and absf(float(z) - 7.5) < absf(float(voor.y) - 7.5)):
				voor = Vector2i(x, z)
	if voor.x > -(1 << 20):
		v.append({"x": voor.x, "y": y0 + 1, "z": voor.y, "k": steen})

## A tie: a knot at the throat and a blade down the chest, one voxel in front
## of the skin all the way, so it follows the animal's own shape.  Only skin
## under the neck's front edge counts — the chin and the muzzle stick out
## further and the tie must not float in front of them.
static func das(v: Array, h: Array) -> void:
	var grens := float(h[0]) + float(h[4]) + 1.5
	var voor := {}
	for p in v:
		if float(p["x"]) > grens:
			continue
		var key := int(p["y"]) * 64 + int(p["z"])
		if not voor.has(key) or int(p["x"]) > int(voor[key]):
			voor[key] = int(p["x"])
	# under the head: the throat itself hides behind the chin from where the
	# camera looks, so the knot sits on the chest just below it
	var top := JsGetal.rond(float(h[1])) - 2
	for i in 5:
		var y := top - i
		for z in [7, 8]:
			var key: int = y * 64 + int(z)
			if voor.has(key):
				v.append({"x": int(voor[key]) + 1, "y": y, "z": z,
					"k": DAS_KNOOP if i == 0 or i == 4 else DAS_KL})

## A string of pearls round the neck where it leaves the body — where the
## dog wears its collar, the one stretch of neck the head and the ears do not
## hide — a thin ring just off the skin, pearls alternating with gold beads,
## so it shows on the white goose as well as on the sand-coloured dog.
static func parels(v: Array, h: Array, kl: Color = PAREL, kraal: Color = GOUD) -> void:
	var dak := dak_van(v)
	var n0 := v.size()
	ring(v, h[0], h[1], h[2], h[3], 7.5, float(h[4]) + float(h[7]) * 0.8,
		float(h[5]) + float(h[7]) * 0.8, kl, 0.12, 0.7, dak)
	for i in range(n0, v.size()):
		if (int(v[i]["x"]) + int(v[i]["y"]) + int(v[i]["z"])) % 2 == 1:
			v[i]["k"] = kraal

## Shoes only repaint the paws — nothing is added, so the animal keeps its
## shape.  Measured from the bottom of every column, so a lifted paw in the
## walk wears its shoe too; columns that do not reach the floor (the body,
## the tail) are never touched.
static func schoenen(v: Array, naam: String, kind: String) -> void:
	var hoog := 1 if naam in ["gympjes", "slofjes", "zwemvliezen", "pantoffels"] else 3
	if kind == "konijn":
		hoog = 1                     # its hind feet sit under the haunch
	var bodem := {}
	for p in v:
		var key := int(p["x"]) * 4096 + int(p["z"])
		if not bodem.has(key) or int(p["y"]) < int(bodem[key]):
			bodem[key] = int(p["y"])
	for p in v:
		var b := int(bodem[int(p["x"]) * 4096 + int(p["z"])])
		var y := int(p["y"]) - b
		if b > 1 or y > hoog or int(p["y"]) > 4:
			continue
		match naam:
			"gympjes":
				p["k"] = WIT if y == 0 and kind != "gans" else GYMP
			"slofjes":
				p["k"] = GOUD_D if y == 0 else GOUD
			"laarsjes":
				p["k"] = LAARS_RAND if y == hoog else LAARS
			"zwemvliezen":
				p["k"] = ZWEMVLIES
			"pantoffels":
				p["k"] = PANTOFFEL if y == 0 else PANTOFFEL_L
			"regenlaarsjes":
				p["k"] = REGEN_RAND if y == hoog else REGEN
			_:
				p["k"] = SOK if y % 2 == 0 else WIT

## Sunglasses: a dark lens over each eye, a rim over and beside it, and a
## bridge over the nose — one voxel in front of the face, the eyes' own size.
static func zonnebril(v: Array, kind: String, p: Dictionary, montuur: Color = MONTUUR,
		glas: Color = GLAS) -> void:
	var e := _ogen_van(kind, p)
	var ex: int = e[0]
	var ey: int = e[1]
	var eh: int = e[2]
	var ew: int = e[3]
	var z1: int = e[4]
	var z2: int = e[5]
	var voor := {}
	for q in v:
		var y := int(q["y"])
		if int(q["x"]) < ex - 1 or y < ey or y > ey + eh:
			continue
		var key := y * 64 + int(q["z"])
		if not voor.has(key) or int(q["x"]) > int(voor[key]):
			voor[key] = int(q["x"])
	var cellen: Array = []
	for zs in [[z1, z1 + ew - 1], [z2 - ew + 1, z2]]:
		for y in range(ey, ey + eh + 1):
			for z in range(int(zs[0]) - 1, int(zs[1]) + 2):
				var rand: bool = y == ey + eh or z == int(zs[0]) - 1 or z == int(zs[1]) + 1
				cellen.append([y, z, montuur if rand else glas])
	for z in range(z1 + ew + 1, z2 - ew):
		cellen.append([ey + eh, z, montuur])
	for c in cellen:
		var key: int = int(c[0]) * 64 + int(c[1])
		if voor.has(key):
			v.append({"x": int(voor[key]) + 1, "y": c[0], "z": c[1], "k": c[2]})

## Little bells (2026-10-07): the pearls' ring in gold with red beads, and a
## gold bell hanging from its front under the chin — on the dog the ears hide
## the ring itself, the bell still shows.
static func belletjes(v: Array, h: Array) -> void:
	var n0 := v.size()
	parels(v, h, GOUD, ROBIJN)
	var voor := {}
	for i in range(n0, v.size()):
		var p: Dictionary = v[i]
		if voor.is_empty() or int(p["x"]) > int(voor["x"]) \
				or (int(p["x"]) == int(voor["x"]) and int(p["z"]) > int(voor["z"])) \
				or (int(p["x"]) == int(voor["x"]) and int(p["z"]) == int(voor["z"])
					and int(p["y"]) < int(voor["y"])):
			voor = p
	if voor.is_empty():
		return
	var x := int(voor["x"])
	var y := int(voor["y"])
	var z := int(voor["z"])
	v.append({"x": x, "y": y - 1, "z": z, "k": GOUD})
	v.append({"x": x, "y": y - 1, "z": z - 1, "k": GOUD})
	v.append({"x": x, "y": y - 2, "z": z, "k": GOUD_D})

## A party hat (2026-10-07): two narrowing discs, pink then white, and a gold
## pompon on top — three layers, smaller than the head, so the ears stay out.
static func feestmuts(v: Array, k: Array, y0: int, B = ArtVorm) -> void:
	var cx: float = k[0]
	var r := maxf(1.4, minf(float(k[2]), float(k[3])) - 1.6)
	B.ell(v, cx, y0, 7.5, r, 0.6, r, FEEST, {"e": 2.6})
	B.ell(v, cx, y0 + 1, 7.5, maxf(0.9, r - 0.9), 0.6, maxf(0.9, r - 0.9), WIT, {"e": 2.6})
	B.bx(v, JsGetal.rond(cx), y0 + 2, 7, 1, 1, 2, GOUD)

## A flower on the head (2026-10-07): a yellow heart with four pink petals, one
## layer, in the middle of the crown.
static func bloem(v: Array, k: Array, y0: int, B = ArtVorm) -> void:
	var x := JsGetal.rond(float(k[0]))
	B.bx(v, x, y0, 7, 1, 1, 2, GOUD)
	B.bx(v, x - 1, y0, 7, 1, 1, 2, FEEST)
	B.bx(v, x + 1, y0, 7, 1, 1, 2, FEEST)
	B.bx(v, x, y0, 6, 1, 1, 1, FEEST)
	B.bx(v, x, y0, 9, 1, 1, 1, FEEST)

## The fixed order turns a list into one cache key; unknown names drop out.
static func acc_sleutel(lijst) -> String:
	if lijst == null:
		return ""
	var lst: Array = []
	if typeof(lijst) == TYPE_STRING:
		if (lijst as String).is_empty():
			return ""
		lst = Array((lijst as String).split(","))
	elif typeof(lijst) == TYPE_ARRAY or typeof(lijst) == TYPE_PACKED_STRING_ARRAY:
		lst = Array(lijst)
	else:
		return ""
	var uit: Array[String] = []
	for naam in ACC_NAMEN:
		if lst.has(naam):
			uit.append(naam)
	return ",".join(uit)

## The finished voxel list of one guest: species, pose and outfit.
##
## `pak` and `vacht` are the STAFF's (`ArtPersoneel`, 2026-12-20): a costume
## over the outfit and another coat.  Both empty = a guest, exactly as before.
static func bouw(kind: String, pose: String, sleutel: String, pak := "", vacht := "", trek: Array = [], stempel := false, achter := false) -> Array:
	var p: Dictionary = pose_van(pose, kind, achter)
	if stempel:
		p = p.duplicate()
		p["stempel"] = true
		p["pak"] = pak
	var pal := palet(kind, vacht) if vacht != "" else {}
	if not pal.is_empty():
		p = p.duplicate()
		p["pal"] = pal
	var v := soort(kind, p)
	var acc := sleutel.split(",") if not sleutel.is_empty() else PackedStringArray()
	var stukken := Kostuum.stukken(kind, pak)     # van het leesspel; die gaan voor
	if not stukken.is_empty() or not ArtPersoneel.heeft_pak(pak):
		if not stukken.is_empty() and not Kostuum.heeft(pak) and pak != "": stukken = []
		else: pak = ""
	if not trek.is_empty(): _trekken(v, kind, p, trek)
	if acc.is_empty() and pak.is_empty() and stukken.is_empty():
		return _vracht(_buig(v, p, kind), kind, p)
	var a := ankers(kind, p)
	# the neck first, then paws and eyes, and the hat last: it sits over all
	# of it.  With only the HTML's pieces this is the HTML's order exactly.
	var maat := sjaal_maat(kind)
	if acc.has("sjaaltje"):
		sjaaltje(v, a["hals"], maat)
	if acc.has("streepsjaal"):
		var o := maat.duplicate()
		o["kl"] = STREEP_KL
		o["fr"] = WIT
		o["streep"] = WIT
		sjaaltje(v, a["hals"], o)
	if acc.has("parels"):
		parels(v, a["hals"])
	if acc.has("das"):
		das(v, a["hals"])
	if acc.has("bandana"):
		var ob := maat.duplicate()
		ob["kl"] = BANDANA
		ob["fr"] = BANDANA
		ob["slip"] = 3
		ob["breed"] = 2
		sjaaltje(v, a["hals"], ob)
	if acc.has("belletjes"):
		belletjes(v, a["hals"])
	for naam in ["gympjes", "laarsjes", "sokjes", "slofjes",
			"zwemvliezen", "pantoffels", "regenlaarsjes"]:
		if acc.has(naam):
			schoenen(v, naam, kind)
	if acc.has("zonnebril"):
		zonnebril(v, kind, p)
	if acc.has("sterrenbril"):
		zonnebril(v, kind, p, GOUD, STER_GLAS)
	if acc.has("hoedje"):
		if kind == "gans":
			hoedje(v, a["kop"], 1, 0.6)
		else:
			hoedje(v, a["kop"])
	var hoed_y := maxi(_kop_vrij(kind, p), JsGetal.vloer(float(a["kop"][1])) - 1)
	if acc.has("pet"):
		pet(v, a["kop"], hoed_y)
	if acc.has("strohoed"):
		strohoed(v, a["kop"], hoed_y)
	if acc.has("strik"):
		strik(v, a["kop"], hoed_y + 1)
	if acc.has("kroon"):
		kroon(v, a["kop"], hoed_y + 1)
	if acc.has("feestmuts"):
		feestmuts(v, a["kop"], hoed_y + 1)
	if acc.has("bloem"):
		bloem(v, a["kop"], hoed_y + 1)
	if acc.has("tiara"):
		kroon(v, a["kop"], hoed_y + 1, TIARA_KL, TIARA_BAND, SAFFIER)
	if not pak.is_empty():
		ArtPersoneel.kleed(v, kind, p, a, pak, hoed_y)
	if not stukken.is_empty():
		Kostuum.kleed(v, kind, p, a, stukken, hoed_y)
	# Hat and scarf sit on the animal and sink with the pose; the ball goes on
	# AFTER, against the skin of the already-squashed model.
	v = _buig(v, p, kind)
	if not pak.is_empty():
		ArtPersoneel.kleed(v, kind, p, a, pak, hoed_y, true)
	if not stukken.is_empty():
		Kostuum.kleed(v, kind, p, a, stukken, hoed_y, true)
	if acc.has("bal"):
		bal(v, a["hals"], BAL_KL)
	if acc.has("pompoen"):
		bal(v, a["hals"], POMPOEN, POMPOEN_STEEL)
	if acc.has("goudbal"):
		bal(v, a["hals"], GOUD, WIT)
	return _vracht(v, kind, p)

# ------------------------------------------------------------------- voerbakje

## The round dish around (KOM_CX, KOM_CZ).  `groot` is the world size; the card
## size is the small one.  Voxels of the FRONT wall carry `voor = 1`: they are
## drawn after the animal, so it can bite into the bowl.
static func kom_vox(niv: int, groot: bool) -> Array:
	var v: Array = []
	var cel: Array = []
	var R := 6.3 if groot else KOM_R
	var HH := 6 if groot else KOM_H
	var BOD := 3 if groot else 2
	var grens := (KOM_CX + KOM_CZ + R * 0.72) if groot else float(KOM_VOOR)
	var x0 := JsGetal.vloer(KOM_CX - R)
	var x1 := JsGetal.plafond(KOM_CX + R)
	var z0 := JsGetal.vloer(KOM_CZ - R)
	var z1 := JsGetal.plafond(KOM_CZ + R)
	var tel := 0
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var q := pow(absf((x - KOM_CX) / R), 2.5) + pow(absf((z - KOM_CZ) / R), 2.5)
			if q > 1.0:
				continue
			var mid := q < (0.36 if groot else 0.30)
			var voor := 1 if (not mid and (x + z) >= grens) else 0
			if mid:
				ArtVorm.bx(v, x, 0, z, 1, BOD, 1, KOM["schaal"])
				cel.append([x, z, q, tel])
				tel += 1
			else:
				ArtVorm.bx(v, x, 0, z, 1, HH, 1, KOM["schaal"])
				ArtVorm.verf(v, x, x, HH - 1, HH - 1, z, z, KOM["rand"])
				if voor == 1:
					for i in range(v.size() - HH, v.size()):
						v[i]["voor"] = 1
	# kibble: fill from the centre outward (a stable sort, as in the browser)
	cel.sort_custom(func(a, b): return a[2] < b[2] if a[2] != b[2] else a[3] < b[3])
	var trap := [0, 10, 21, 34, 50] if groot else [0, 3, 6, 10, 15]
	var n: int = trap[niv] if niv >= 0 and niv < trap.size() else 0
	var j := 0
	while j < n and j < cel.size() * 2:
		var c: Array = cel[j % cel.size()]
		var laag := BOD + (0 if j < cel.size() else 1)
		v.append({"x": c[0], "y": laag, "z": c[1],
			"k": KOM["brok2"] if j % 3 == 2 else KOM["brok"]})
		j += 1
	return v

# --------------------------------------------------------------------- van het leesspel

## Vachten erbij; de rest staat in ArtPersoneel.VACHT.
const VACHT := {
	"poes_bruin": {"b": Color("#CFA780"), "d": Color("#AB8260"), "e": Color("#F4C8D5"), "l": Color("#F9EAD4")},
}

static func palet(kind: String, naam := "") -> Dictionary:
	if VACHT.has(naam): return VACHT[naam]
	var pal := ArtPersoneel.vacht(naam)
	if not pal.is_empty(): return pal
	return PAL[kind] if PAL.has(kind) else gast(kind if kind in GAST else "hond").PAL

## Een dier als plaat op de maat van de wereld (Maat.MAAT), ten opzichte van het voetpunt; `rot` zoals bij Art.dier. Het dier wordt in
## richting 2 en 3 gespiegeld, zodat de zwaaiende poot, de tas en de punt van de sjaal altijd aan de kant zitten die je ziet.
static func plaat(kind: String, houding: String, rot := 0, pak := "", vacht := "", trek: Array = [], acc := "") -> Art.Plaat:
	if Beestjes.is_beest(kind): return Beestjes.plaat(kind, houding, rot)
	if tekent_zelf(kind): return _zelf(kind, "plaat", [houding, rot, pak, vacht, trek, acc])   # tekent zichzelf helemaal (dier_rond.gd)
	var m := op_maat(kind, houding, pak, vacht, trek, acc, rot in [1, 2])
	var p := draai(m, rot)
	if kind == "kangoeroe": Kang.bolling(p["plaat"].img, pose_van(houding), _laatst[1]["v"], rot, p["dx"], p["dy"], Maat.punt(Vector3(0, 0, Art.DIER_ANKER.y)).z, palet(kind, vacht))
	if p.has("ogen"): Ogen.teken(p["plaat"].img, kind, pose_van(houding, kind), palet(kind, vacht), p["ogen"], Kostuum.bril(kind, pak), Deel.ogen_tabel(gast(kind), {"gans": "gans", "muis": "groot"}.get(kind, "gewoon")) if GAST.has(kind) else ({4: Deel.SCHRIK["groot"]} if kind in ["vogel", "egel"] else {}))
	if GAST.has(kind) and gast(kind).has_method("pixels"):
		for t: Dictionary in gast(kind).pixels(pose_van(houding, kind, rot in [1, 2]), palet(kind, vacht), pak):
			if rot in ([1, 2] if t.get("achter", false) else [0, 3]) and m["merken"].has(t["op"]): _stempel(p["plaat"].img, t, naar_pixel(m["merken"][t["op"]], rot) - Vector2i(p["dx"], p["dy"]), rot in [1, 3])
	if kind == "kangoeroe":
		var mz: float = Maat.punt(Vector3(0, 0, Art.DIER_ANKER.y)).z
		Kang.neus(p["plaat"].img, pose_van(houding), rot, p["dx"], p["dy"], mz)
		if Kostuum.gerei(kind, pak): Kang.gerei(p["plaat"].img, pose_van(houding), _laatst[1]["v"], rot, p["dx"], p["dy"], mz)
	return p["plaat"]

## Heeft dit dier (ook een maatje, zoals de vogel) een eigen bestand kern/gast/<dier>.gd met een functie plaat()?
static func tekent_zelf(kind: String) -> bool:
	return (GAST.has(kind) or FileAccess.file_exists("res://kern/gast/%s.gd" % kind)) and gast(kind).has_method("plaat")

## Roept een functie van kern/gast/<dier>.gd aan met zoveel gegevens als die functie vraagt.
static func _zelf(kind: String, functie: String, gegevens: Array) -> Variant:
	for m: Dictionary in gast(kind).get_script_method_list():
		if m["name"] == functie: return Callable(gast(kind), functie).callv(gegevens.slice(0, m["args"].size()))
	return null

static var _laatst := ["", {}]           ## vier richtingen achter elkaar: een keer bouwen

## {v: voxels op Maat.MAAT, ogen: [ver, dichtbij]}, nog niet gedraaid.
static func op_maat(kind: String, houding: String, pak := "", vacht := "", trek: Array = [], acc := "", achter := false) -> Dictionary:
	achter = achter and GAST.has(kind)
	var sl := "/".join([kind, houding, pak, vacht, ",".join(trek), acc, achter])
	if _laatst[0] != sl:
		ArtVorm.fijn = true
		var v := bouw(kind, houding, acc, pak, vacht, trek, true, achter)
		ArtVorm.fijn = false
		var n := Maat.bouw(v)
		var merken := {}
		for q in v:
			for w: String in q.get("merk", []): merken[w] = Maat.punt(Vector3(q["x"], q["y"], q["z"]))
		_laatst = [sl, {"v": n, "ogen": Maat.ogen(v, n), "merken": merken, "plooi": GAST.has(kind)}]
	return _laatst[1]

## Draait en bakt; geeft {plaat} en, als het dier merktekens voor de ogen heeft en we het gezicht zien, {ogen: [[x, y] ver, [x, y] dichtbij]}.
static func draai(d: Dictionary, rot: int) -> Dictionary:
	var v: Array = d["v"]
	var m := Maat.punt(Vector3(Art.DIER_ANKER.x, 0.0, Art.DIER_ANKER.y))
	var a := Vector2(m.x, m.z)
	if rot >= 2:
		var s := roundi(2.0 * m.z)
		v = v.map(func(q): return {"x": q["x"], "y": q["y"], "z": s - int(q["z"]), "k": q["k"]})
	for _i in rot:
		v = Art.kwartslag(v)
		a = Vector2(a.y, -a.x)
	var p := Art.bak(v)
	if d.get("plooi", false): Deel.plooi(p.img, v, p.dx, p.dy)
	var uit := {"plaat": p, "dx": p.dx, "dy": p.dy}      # dx, dy: nog zonder het voetpunt
	var oog: Array = d["ogen"]
	if oog[0] != null and rot in [0, 3]:
		var l := []
		for i in 2:
			var q: Vector3 = oog[i]
			if rot == 3: q = Vector3(q.z - 2.0 * m.z, q.y, q.x)      # gespiegeld en drie kwartslagen
			l.append([roundi((q.x - q.z) * Art.S) + (1 if rot == 0 else -1) - p.dx, roundi(q.x + q.z - q.y * Art.HG) - p.dy])
		uit["ogen"] = l
	p.dx -= roundi((a.x - a.y) * Art.S)
	p.dy -= roundi(a.x + a.y)
	return uit

## Punt (op Maat.MAAT) naar pixel, voordat het voetpunt eraf gaat; zelfde draaien als `draai`.
static func naar_pixel(w: Vector3, rot: int) -> Vector2i:
	if rot >= 2: w.z = roundf(2.0 * Maat.punt(Vector3(0, 0, Art.DIER_ANKER.y)).z) - w.z
	for _i in rot: w = Vector3(w.z, w.y, -w.x)
	return Vector2i(roundi((w.x - w.z) * Art.S), roundi(w.x + w.z - w.y * Art.HG))

## Losse pixels over een plaat, zie pixels() in kern/gast/_deel.gd.
static func _stempel(img: Image, t: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var rijen: Array = t["rijen"]
	var s: Array = t.get("schuif", [0, 0])
	for j in rijen.size():
		var b := (rijen[j] as String).length()
		for i in b:
			if rijen[j][i] == ".": continue
			var u: int = i - b / 2 + int(s[0])
			var q := Vector2i(o.x + (-u - 1 if spiegel else u), o.y + j - rijen.size() / 2 + int(s[1]))
			if q.x > 0 and q.y > 0 and q.x < img.get_width() - 1 and q.y < img.get_height() - 1 and img.get_pixelv(q).a > 0.0: img.set_pixelv(q, t["kl"][rijen[j][i]])

## De punt van de bek in voxels, in deze houding (voor zitten en liggen is het een benadering).
static func bek(kind: String, p: Dictionary) -> Vector3i:
	if GAST.has(kind): return gast(kind).bek(p)
	if kind in MAATJES: return Klein.bek(kind, p)
	return Kang.bek(p) if kind == "kangoeroe" else gast("hond").bek(p)

## Een mandje in de bek of een pak op de rug.
static func _vracht(v: Array, kind: String, p: Dictionary) -> Array:
	var klein: bool = kind in MAATJES
	if p.get("mand", 0):
		var q := bek(kind, p) if kind != "kangoeroe" else Kang.handen(p)
		var riet := Color("#D9AE72")
		var donker := Color("#B98A54")
		var b := 2 if klein else 3
		var h := 3 if klein else 5
		var beugel := 1 if klein else 3
		var y := q.y - beugel - h
		for i in 2 * b + 1:                       # de beugel
			var t := absf(float(i) - b) / b
			ArtVorm.bx(v, q.x, y + h + roundi((1.0 - t * t) * beugel) - 1, q.z - b + i + (0 if klein else 0), 1, 2 if t > 0.5 else 1, 1, donker)
		ArtVorm.bx(v, q.x - b + 1, y, q.z - b, 2 * b, h, 2 * b + 1, riet)
		for w in v:
			if w["k"] == riet and posmod(int(w["y"]) - y + (int(w["x"]) + int(w["z"])) / 2, 2) == 0: w["k"] = donker.lightened(0.18)
		ArtVorm.bx(v, q.x - b + 1, y + h - 1, q.z - b, 2 * b, 1, 2 * b + 1, donker)
		ArtVorm.ell(v, q.x + 0.5, y + h, q.z, b - 0.3, 1.2, b - 0.2, Color("#F3A9BA"), {"e": 2.4, "ymin": y + h})
	if p.get("last", 0):
		var x := 10
		var top := -99
		for w in v:
			if int(w["x"]) in [x, x + 1] and int(w["z"]) in [7, 8]: top = maxi(top, int(w["y"]))
		var r := 3.0 if klein else 4.6
		var kl := Color("#8DBCE4")
		var n := v.size()
		if kind in ["uil", "vogel"]:
			x = 4
			top = 6
		if kind == "kangoeroe":            # als een rugzak
			x = Kang.rug(p)[0]
			top = Kang.rug(p)[1] - 4
		ArtVorm.ell(v, x + 0.5, top + r * 0.8, 7.5, r, r * 0.9, r + 0.4, kl, {"e": 2.8, "ymin": top + 1})
		for i in range(n, v.size()):
			var w: Dictionary = v[i]
			if posmod(int(w["x"]) + int(w["z"]) * 2, 5) == 0 and posmod(int(w["y"]), 3) == 0: w["k"] = Color("#C9E1F6")
		var yt := roundi(top + r * 1.7)
		ArtVorm.bx(v, x, yt, 6, 2, 1, 4, Color("#6A9CCF"))
		ArtVorm.bx(v, x, yt + 1, 5, 2, 2, 2, kl)
		ArtVorm.bx(v, x, yt + 1, 9, 2, 2, 2, kl)
	return v

## Wat dit dier eigen maakt, zelfde namen als in het portret: vlek, bles, baard, snor, krulsnor, kuif, wenkbrauw.
static func _trekken(v: Array, kind: String, p: Dictionary, trek: Array) -> void:
	var C: Dictionary = p.get("pal", palet(kind))
	if GAST.has(kind) and gast(kind).has_method("trek"): trek = trek.filter(func(t): return not gast(kind).trek(t, v, p, C))
	var e := _ogen_van(kind, p)
	var b := bek(kind, p)
	var wit := Color("#FBF7F0")
	if "vlek" in trek:
		for q in v:
			if int(q["x"]) >= int(e[0]) - 3 and absi(int(q["y"]) - int(e[1]) - 1) <= 2 and int(q["z"]) >= int(e[5]) - 3 and q["k"] == C["b"]:
				q["k"] = C["e"] if kind == "hond" else C["d"]
	if "bles" in trek: ArtVorm.verf(v, int(e[0]) - 5, 40, int(e[1]), 40, 7, 8, C["l"])
	if "baard" in trek:
		ArtVorm.ell(v, b.x - 2.6, b.y - 1.6, 7.5, 2.4, 3.2, 3.9, wit, {"e": 2.5})
		ArtVorm.ell(v, b.x - 5.0, b.y + 0.4, 7.5, 2.4, 2.8, 5.6, wit, {"e": 2.6})
		ArtVorm.verf(v, b.x - 1, b.x + 1, b.y, b.y, 6, 9, MOND.lerp(wit, 0.35))
	if "snor" in trek or "krulsnor" in trek:
		var donker: bool = (C["b"] as Color).get_luminance() < 0.45
		var kl: Color = wit.darkened(0.08) if "grijs" in trek or donker else Color("#5E463E")
		# alleen geverfd op de snuit: een snor die uitsteekt lijkt in dit klein op slagtanden
		var y := b.y
		for z in range(4, 12):
			if z in [7, 8]: continue
			Klein.voor(v, y, z, kl)
			if z in [5, 6, 9, 10]: Klein.voor(v, y - 1, z, kl)
	if "kuif" in trek:
		var k: Array = ankers(kind, p)["kop"]
		for i in 3: ArtVorm.bx(v, roundi(float(k[0])) + i - 1, roundi(float(k[1])), 7, 1, 2 + i % 2, 2, C["d"])

## Waar iets in de bek of op de rug komt: {bek: [[x, y] per richting], rug: [...]}, in kunstpixels vanaf het voetpunt.
static func ankerpunten(kind: String, houding: String) -> Dictionary:
	for f: String in ["ankerpunten", "punten"]:
		if tekent_zelf(kind) and gast(kind).has_method(f): return _zelf(kind, f, [houding])
	var p := pose_van(houding, kind)
	var b := bek(kind, p) if kind != "kangoeroe" else Kang.handen(p)
	var b_achter := bek(kind, pose_van(houding, kind, true)) if GAST.has(kind) else b
	var top := 0
	var x := 10 if not kind in ["uil", "vogel"] else 5
	for q in bouw(kind, houding.replace("draagt", "kijk") if houding == "draagt" else houding.replace("sjouw", "rust"), ""):
		if int(q["x"]) == x and int(q["z"]) in [7, 8] and not (kind in ["uil", "vogel"] and int(q["y"]) > 9): top = maxi(top, int(q["y"]) + 1)
	if kind == "kangoeroe":
		x = Kang.rug(p)[0]
		top = Kang.rug(p)[1]
	var uit := {"bek": [], "rug": []}
	for w in [["bek", b.x, b.y], ["rug", x, top]]:
		var u: float = (float(w[1]) + 0.5 - Art.DIER_ANKER.x) * Maat.MAAT
		var y := 2.0 * float(w[2]) * Maat.MAAT
		uit[w[0]] = [[roundi(2 * u), roundi(u - y)], [roundi(2 * u), roundi(-u - y)], [roundi(-2 * u), roundi(-u - y)], [roundi(-2 * u), roundi(u - y)]]
		if w[0] == "bek" and b_achter != b:
			u = (float(b_achter.x) + 0.5 - Art.DIER_ANKER.x) * Maat.MAAT
			y = 2.0 * float(b_achter.y) * Maat.MAAT
			uit["bek"][1] = [roundi(2 * u), roundi(-u - y)]
			uit["bek"][2] = [roundi(-2 * u), roundi(-u - y)]
	return uit
