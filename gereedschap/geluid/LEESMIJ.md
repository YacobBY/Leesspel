# Het geluid van het spel

Hier wordt alles gemaakt wat klinkt, behalve de losse woorden (`gereedschap/stemmen/`). De geluidjes, de sfeer en de muziek zijn uitgerekend: geen opnames,
geen samples, geen muziek van anderen. De dierentaal komt uit echte dieropnames; zie hieronder. Nodig: Python 3 met numpy, scipy en matplotlib, en ffmpeg
met libvorbis.

    gereedschap/geluid/maak.sh               # alles opnieuw, en nameten; twee minuten
    gereedschap/geluid/maak.py plop bos      # alleen deze -> spel/geluid/; twee keer maken geeft dezelfde bestanden
    gereedschap/geluid/keur.py               # meet de gemaakte bestanden na en tekent ze (tmp/geluid/vel/)
    gereedschap/geluid/taal.py dons          # de dierentaal, hier alleen die van Oma Dons -> spel/geluid/taal.bin en taal.json
    gereedschap/geluid/taalkeur.py           # meet de dierentaal na en tekent haar
    gereedschap/geluid/taalvoorbeeld.py      # tmp/luister/dierentaal.ogg en dierentaal-gesprek.ogg, met een lijstje wat wanneer klinkt
    gereedschap/geluid/pakluister.py 3       # tmp/luister/aflevering3.ogg, met een lijstje wat wanneer klinkt; zonder nummer aflevering 2 tot en met 6
    gereedschap/geluid/luister.html          # openen in een browser: een mens luistert naar de geluidjes en geeft een oordeel
    gereedschap/geluid/voorbeeld.py <map>    # zes plekken, acht tellen elk

| bestand | wat |
|---|---|
| `klank.py` | de bouwstenen: toon, geruis, dierenstem, snaar, bel, galm, luidheid, wegschrijven |
| `effecten.py` | de korte geluidjes. **Alle namen staan hier**: `@klank("plop", "grap", "uitleg")` |
| `sfeer.py` | de lagen die rondlopen: het geluid van een plek |
| `plekken.py` | **wat je waar hoort**, en hoe hard: per plek de laag, de losse geluidjes, iets eigens, de voetstap |
| `muziek.py` | de muziek in notenschrift, de instrumenten en de korte deuntjes |
| `dal.py` | wat meer dan een latere aflevering nodig heeft (pakket `dal`): de regen, de lampjes, de wagon |
| `afl2.py` | aflevering 2: de praatlijn, de grote hoorn, de laag `herfst` en de `stoomwals` |
| `afl3.py` | aflevering 3: de slee, de brul, het ijs, `sleebellen` en sneeuw in huis |
| `afl4.py` | aflevering 4: de slapers, de kijker, de zon, het voetlicht, en hoe een plek klinkt als iedereen slaapt (`nacht` bij een plek: zo klinkt hij in het donker, wat voor weer het ook is) |
| `afl5.py` | aflevering 5: de drie noten van het kikkerkoor, de muziek `koor`, de geluidjes van post en regen, de zee die terugkomt, de wolk die loskomt, en de lagen `kas`, `papier_wind` en `dakregen`. `als=[V, {...}]` bij een plek: zo klinkt hij zolang dat waar is, ook als hij luw is (de regen op het dak) |
| `afl6.py` | aflevering 6: de woordstenen, de vliegers en de lijn omlaag, de paal die draait, de beek, de tunnel, het hol, de zak en de zwerm, de slaapsteen, het bed in het koren en de wind; de laag `hoog`. Het lege perron leent de laag `klok` van het postkantoor |
| `spelletjes.py` | de losse spelletjes: `hinnik` en `juich` van de race |
| `knip.py` | haalt dieropnames op, knipt er roepjes uit en schrijft op van wie ze zijn: `opname/`, met `opname/HERKOMST.md` |
| `taal.py` | maakt van de roepjes zinnetjes. **Hoe een figuur praat staat hier**: `FIGUUR` |

## Dierentaal

Geen dier zegt iets verstaanbaars; het kind leest de ballon zelf. Een zinnetje is een paar echte roepjes van hetzelfde soort dier achter elkaar, in het ritme en de
melodie van een zin. Het gevoel kiest de melodie: blij is hoog en vlot en gaat omhoog, sip is laag en traag en zakt, een vraag eindigt omhoog, schrik is een hoge korte. Een
roepje krijgt zijn toon door het sneller of trager af te spelen, met een buiging erin; er komt dus geen kunststem aan te pas.

- **Een zin in het verhaal** krijgt vanzelf een zinnetje: `Geluid.stem("<zin-id>")` zoekt op wie hem zegt, met welk gevoel en hoeveel woorden, en neemt om de beurt een ander
  zinnetje van die soort. Dezelfde zin klinkt altijd hetzelfde. Er hoeft niets gemaakt te worden als er een zin bij komt of verandert.
- **Een nieuwe figuur:** een regel in `FIGUUR`, `taal.py <naam>`, en in `PAREN` in `taalkeur.py` op wie hij niet mag lijken. Zonder regel klinkt een dier van dezelfde soort; is dat er ook niet, dan is er alleen tekst
  (`toets_inhoud.mjs` meldt het). **Een nieuw dier:** eerst roepjes in `STUKKEN` in `knip.py`. Alleen CC0, publiek domein of CC BY; `knip.py` weigert iets anders. Wie CC BY gaf staat
  in `HERKOMST.md`, dat met het spel meegaat (`licenties/Dierengeluiden.txt`), en in de aftiteling (`ouder.gd`): komt er een maker bij, zet hem ook daar.
- **Welk dier welke opname?** Waar geen goede vrije opname van was: konijn is een cavia, wasbeer een palmeekhoorn en een zachte kip, kangoeroe een klokkende kip en een berenzucht,
  schildpad een heel traag afgespeeld piepend hondje, beer zijn berenjongen. Bij de olifant zit naast een echte ook een hoorn die een neushoorn nadoet.
- **Niets te verstaan:** `gereedschap/stemmen/taaloor.py` laat Whisper en tinyasr naar elk zinnetje luisteren. Hoort er een een woord, dan gooit `OPNIEUW` in `taal.py` dat zinnetje
  opnieuw. Schapen die "mee" blaten zonder te trillen klinken als "nee"; die zitten er dus niet in.
- **Een bestand:** elk Ogg-bestand heeft dezelfde kop van 3,5 kB. In `taal.bin` staat die een keer, met alle zinnetjes erachter; `taal.json` weet waar. Los waren het 353 bestanden en
  2,5 MB, nu 1,3 MB.

Waarom deze manier (gemeten 22 december met vier figuren op vier manieren; AST en CLAP, twee modellen die geluiden herkennen, luisterden mee):

| manier | wat de luisteraars ervan maakten |
|---|---|
| een spraakmodel (VoxCPM2) dat een dier nadoet | een mens die zucht, kreunt of praat; bijna nooit het goede dier, en soms 20 s lang |
| uitgerekend (`klank.py`) | "muziek", "geluidseffect", "elektronisch"; een eend voor elke gans |
| echte opnames, alleen achter elkaar gezet | het goede dier, maar zonder melodie: blij en sip klinken gelijk |
| **echte opnames met een melodie** | het goede soort dier (vogel, hond, kat, schaap, gans), nooit spraak; dit is het geworden |

## De regels (keur.py meet ze)

- **Op een plek is geen muziek.** Alleen een zachte laag (15 dB of meer onder een pratend dier), na een halve minuut eens iets kleins,
  en op vijf plekken iets eigens. Muziek is er op de titel en bij het slotfeest; een deuntje bij een vondst duurt hoogstens
  twee tellen. De stukken per gebied staan nog in `muziek.py`; `THUIS` in `maak.py` houdt ze uit het spel (dat scheelt 0,85 MB).
- **In een laag zit geen ritme, geen toon en geen uitschieter.** Alleen de klok tikt: in het postkantoor, en op het lege perron van aflevering 6.
- **Niets is schel:** `tem` in `effecten.py` haalt van elk geluidje, en van elk zinnetje dierentaal, het deel tussen 2,5 en 6 kHz terug.
- **Luistert het oor, dan is alles stil.** De hoofdkraan gaat in 0,3 s dicht, `brug.js` laat de microfoon pas na 0,45 s tellen
  (`Geluid.STIL_MS`), en daarna komt de laag in een seconde terug. Dat moet echt op nul: zie de meting hieronder.
- **Zonder de dierentaal samen onder 2,2 MB.** Elk Ogg-bestand heeft een kop van 3,5 kB; een kort geluidje is dus nooit kleiner.

## Verder

- **Een geluid erbij:** een recept in `effecten.py`, `maak.py <naam>`, `keur.py`. Meer hoeft niet; `spel/geluid/lijst.json` volgt vanzelf.
- **Een andere naam voor hetzelfde geluid:** `OOK` in `spel/kern/geluid.gd`.
- **Een nieuwe plek:** een regel in `plekken.py`. Zonder regel klinkt de laag die in `plek.json` staat, zonder losse geluidjes.
- **Rondlopen doet het spel, niet het bestand.** Een deel klinkt langer dan zijn ronde; het volgende begint terwijl het nog
  uitklinkt. Een gewone `loop` geeft in de browser een gat (zie boven in `spel/kern/geluid.gd`).
- **Welke geluiden vragen de plekken die er niet zijn?** `gereedschap/spel/test.sh geluid`.

## Een later pakket

Wat pas bij een latere aflevering hoort zit niet in `lijst.json` en `taal.bin`, maar in `geluid_<pakket>.json`, `taal_<pakket>.json` en `taal_<pakket>.bin` (`Geluid.erbij`). Zet het recept in `afl<nr>.py`, of
`pak='afl<nr>'` bij een figuur (`FIGUUR` in `taal.py`); `maak.py`, `taal.py`, `keur.py` en `taalkeur.py` doen de rest. `maak.py afl2` maakt alleen dat pakket. Een pakket blijft met de dierentaal onder 400 kB en heeft
hoogstens een stuk muziek. In `geluid_<pakket>.json` staat onder `bestanden` wat erin moet; `weer` en `zonder_trein` zeggen welke laag dan klinkt.

Heeft een andere aflevering het ook nodig, dan hoort het in `dal`: een regel in `dal.py`, of `pak='dal'` bij de figuur (en de naam onder `dal` in `OOK`). `dal` gaat altijd voor het pakket van de aflevering open; een
aflevering kan niet bij wat in het pakket van een andere zit. `keur.py` let daarop bij de plekken en het weer; wat het verhaal zelf noemt keurt `gereedschap/spel/toets_pakketten.mjs`.

| wie | pakket | waarvan |
|---|---|---|
| Kluit | `dal` | een cavia met de tanden van een rat die op een beschuit knaagt |
| Dot | `dal` | Wolle, lager, trager en vlakker, met tikkende naalden na elke zin; `taalkeur.py` meet haar toon zonder die tikken |
| de molenaar | `dal` | dezelfde poes als Soes met een rollende r erin, boven een echte spinnende kat (`spin`); de nies is uitgerekend |
| Tuur | `dal` | een echte uil, met een gaap die van een lange roep gemaakt is |
| de draak | `dal` | een gekko onder het zachte blazen van een kat; zijn kuchje is dezelfde gekko |
| het kleintje | `dal` | snuffelt als een hond en snurkt als een hamster; het tikje tegen zijn helm is uitgerekend. Wie altijd slaapt heeft alleen het gevoel `slaap`; `taal.py` zet dat ook onder `neutraal` |
| Boem | `dal` | een Thaise pad met een ribbel erin |
| Rem | `afl2` | een malamute die moppert, trager afgespeeld, met een uitgerekend pufje stoom. Een echte das met een vrije licentie is niet gevonden, en een grommende hond klonk voor CLAP als een varken |
| Hik, Piep | `afl5` | een boomkikker een octaaf lager (`octaaf`) met een eind dat omhoog schiet (`schiet`); een fluitkikkertje |
| de imker | `afl6` | dezelfde poes als Soes, lager, boven een spinnende kat, met een vliegende bij na elke zin (`zoem`) |
| Stoer | `afl6` | het kleintje, maar wakker: vlotter. `mol@lamp` is hem nog eens, gedempt en lager |
| Haast, Vlug, Draf | `spelletjes` | Haast is een muis die er heel lang over doet, Vlug een loom poesje, een stuk lager, Draf een vos die trilt als een hinnik, met het pufje van Rem als snuif. Een vrije opname van een paard is niet gezocht |

Stoer heet in `taal.py` `mol@wakker`, want `mol` is het slapende kleintje; `HEET` geeft hem in `taal_afl6.json` de naam `mol`, en dat gaat voor zodra dat pakket open is.

`noot_l`, `noot_m` en `noot_h` zijn precies g, b en d; de muziek `koor` blijft op G en Em, dus elk wijsje past er op elk moment overheen.

## Waarom het stil moet zijn als het kind leest (gemeten 22 december)

320 zinnen van kinderen, met het geluid van de plekken (lagen en losse geluidjes, door een telefoonfilter) erdoorheen, door tinyasr.
Zonder spelgeluid kleurt 70 % van de woorden (twee keer gemeten: 70,0 en 70,2). De luidspreker van een telefoon zit vlak bij de eigen
microfoon; naar schatting komt een laag van nu daar ongeveer even hard aan als de stem van het kind. Dat laatste is NIET op een telefoon gemeten.

| het kind is aan de microfoon ... dan het spel | woorden gekleurd, geluid van nu | hoe het was: harder, met muziek |
|---|---|---|
| 20 dB harder | 67,5 % | |
| 10 dB harder | 63,3 % | |
| 5 dB harder | 57,8 % | |
| even hard | 47,9 % | 33,0 % |
| 10 dB zachter | 17,3 % | 0,8 % |

Op dezelfde volumeknop was het oude geluid 11 dB harder: waar nu 47,9 % overblijft bleef toen 0,8 % over. Dus zachter maken helpt,
maar alleen stilte is goed genoeg. Van het spelgeluid alleen kleurt nooit een woord.

Het spel zelf, opgenomen in Chromium tijdens een voorleesronde: exact nul vanaf 0,28 tot 0,34 s na de tik, en de microfoon telt vanaf
0,47 s. Die opname, 10 dB harder dan het kind en met nagalm van een kamer, door dezelfde zinnen: 69,7 %. Klinkt de luidspreker 0,2 s
te laat, dan 68,4 %; 0,45 s te laat 67,9 %.
