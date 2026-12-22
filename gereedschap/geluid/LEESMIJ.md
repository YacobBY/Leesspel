# Het geluid van het spel

Alles wat klinkt (behalve de stemmen) wordt hier uitgerekend: geen opnames, geen samples, geen muziek van anderen. Nodig: Python 3
met numpy, scipy en matplotlib, en ffmpeg met libvorbis.

    gereedschap/geluid/maak.sh               # alles opnieuw, en nameten; een minuut
    gereedschap/geluid/maak.py plop bos      # alleen deze -> spel/geluid/; twee keer maken geeft dezelfde bestanden
    gereedschap/geluid/keur.py               # meet de gemaakte bestanden na en tekent ze (tmp/geluid/vel/)
    gereedschap/geluid/luister.html          # openen in een browser: een mens luistert en geeft een oordeel
    gereedschap/geluid/voorbeeld.py <map>    # zes plekken, acht tellen elk

| bestand | wat |
|---|---|
| `klank.py` | de bouwstenen: toon, geruis, dierenstem, snaar, bel, galm, luidheid, wegschrijven |
| `effecten.py` | de korte geluidjes. **Alle namen staan hier**: `@klank("plop", "grap", "uitleg")` |
| `sfeer.py` | de lagen die rondlopen: het geluid van een plek |
| `plekken.py` | **wat je waar hoort**, en hoe hard: per plek de laag, de losse geluidjes, iets eigens, de voetstap |
| `muziek.py` | de muziek in notenschrift, de instrumenten en de korte deuntjes |

## De regels (keur.py meet ze)

- **Op een plek is geen muziek.** Alleen een zachte laag (15 dB of meer onder een dierenstem), na een halve minuut eens iets kleins,
  en op vijf plekken iets eigens. Muziek is er op de titel en bij het slotfeest; een deuntje bij een vondst duurt hoogstens
  twee tellen. De stukken per gebied staan nog in `muziek.py`; `THUIS` in `maak.py` houdt ze uit het spel (dat scheelt 0,85 MB).
- **In een laag zit geen ritme, geen toon en geen uitschieter.** Alleen de klok in het postkantoor tikt.
- **Niets is schel:** `tem` in `effecten.py` haalt van elk geluidje het deel tussen 2,5 en 6 kHz terug.
- **Luistert het oor, dan is alles stil.** De hoofdkraan gaat in 0,3 s dicht, `brug.js` laat de microfoon pas na 0,45 s tellen
  (`Geluid.STIL_MS`), en daarna komt de laag in een seconde terug. Dat moet echt op nul: zie de meting hieronder.
- **Samen onder 2,2 MB.** Elk Ogg-bestand heeft een kop van 3,5 kB; een kort geluidje is dus nooit kleiner.

## Verder

- **Een geluid erbij:** een recept in `effecten.py`, `maak.py <naam>`, `keur.py`. Meer hoeft niet; `spel/geluid/lijst.json` volgt vanzelf.
- **Een andere naam voor hetzelfde geluid:** `OOK` in `spel/kern/geluid.gd`.
- **Een nieuwe plek:** een regel in `plekken.py`. Zonder regel klinkt de laag die in `plek.json` staat, zonder losse geluidjes.
- **Rondlopen doet het spel, niet het bestand.** Een deel klinkt langer dan zijn ronde; het volgende begint terwijl het nog
  uitklinkt. Een gewone `loop` geeft in de browser een gat (zie boven in `spel/kern/geluid.gd`).
- **Welke geluiden vragen de plekken die er niet zijn?** `gereedschap/spel/test.sh geluid`.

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
