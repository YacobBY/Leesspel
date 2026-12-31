# Het oor

Het kind leest een van de zinnen op het scherm voor; het oor zegt welke woorden het hoorde en welke zin het was. Het draait helemaal in
de browser. Het geluid verlaat het toestel nooit, en de verstane tekst is alleen voor proeven. Gebruikt door het spel (`spel/`) en de
proefpagina (`proef/`).

## Gebruik

    import { Oor } from './oor/oor.js';                     // zet ook window.Oor

    await Oor.laad({ voortgang(binnen, totaal) {} });       // 41 MB, de eerste keer. -> { draden, uitOpslag }. Mag vaker, doet het werk een keer
    await Oor.open();                                       // de microfoon; vanuit een tik
    const nr = Oor.luister(['Zin een.', 'Zin twee.'], {     // 1 tot 3 zinnen; samen hoogstens 128 woorden
      opTussen(stand) {},                                   // tien keer per seconde
      opKlaar(uitslag) {},                                  // precies een keer
      stilteS, maxS, vanaf });                              // mag weg, zie onder
    Oor.klaar();                                            // het kind drukt op "Klaar": er komt een uitslag
    Oor.stop();                                             // breek af, zonder uitslag
    Oor.sluit();                                            // laat de microfoon los

    stand   = { nr, zinnen: [{ raak: boolean[], anders: boolean[], komt: boolean[], doorgelezen, aantal, totaal }], praat, sterkte: 0..1, gehoord }
    uitslag = stand + { keuze: index | -1, zeker: 0..1, reden, meting }

- `raak` loopt gelijk met `zin.split(' ')`. Een woord dat eenmaal `true` is blijft dat, de hele beurt.
- `anders` loopt ook gelijk: daar klonk een ander lidwoord dan er staat ("het" voor "de"). Zo'n woord kleurt niet, en kleur het dan ook niet vanzelf bij.
  De zin is gewoon goed. Leest het kind het nog eens, dan kleurt het alsnog. Zeg er nooit iets van.
- `komt` loopt ook gelijk: dat woord is gehoord, maar het oor wacht nog even of het blijft staan (een lidwoord 0,6 s, het laatste woord 0,4 s, een woord
  na een sprong 0,8 s). Daarna staat het in `raak`, of het is weer weg. Het spel laat het bij het laatste woord zien met een gele laadbalk, zodat een kind
  dat uitgelezen is niet naar een zin kijkt waar niets gebeurt. Het telt nergens voor mee.
- `doorgelezen`: klonk er na het laatst gehoorde woord nog genoeg om de rest van de zin te zijn, of schreef de herkenner daar een ander woord ("wat" voor
  "wel")? `false` = het is daarna stil gebleven: het kind denkt na.
- `vanaf` = per zin hoeveel woorden het kind al las voor deze beurt. Zo hoort het laatste woord van een zin er ook bij als het alleen dat nog leest.
- `gehoord` is wat de herkenner verstond. Alleen voor proeven; laat het nooit aan het kind zien.
- Een extra zin mag, als laatste: wat er in de ballon staat, voor een kind dat dat hardop meeleest. Voor het oor is het een gewone zin; het spel haalt
  hem er zelf weer af, en zet er een woord achter dat niemand zegt, anders sluit de beurt zodra de ballon uit is (`spel/schermen/lezen/meelezer.gd`).
- `reden`: `alles` (de zin is echt uit), `stilte`, `knop`, `te lang`, of `fout` (de microfoon of de herkenner viel weg; dat is geen
  poging van het kind). Na een `fout` van de herkenner moet `Oor.laad()` opnieuw; dat gaat uit de opslag. Met `gedempt: true` erbij gaf het toestel de microfoon
  weg (een telefoongesprek): er is niets stuk, wacht tot `Oor.hoort()` weer geluid geeft.
- Komt `oor.js` of een van zijn delen niet binnen, dan vraagt een browser hem nooit meer op. Importeer hem bij een nieuwe poging met iets achter het adres: `oor.js?keer=2`.
- `Oor.open()` mislukt met een fout met `soort`: `geweigerd`, `geen microfoon`, `bezet` of `kan niet`. Hij mag daarna gewoon nog eens; na `Oor.sluit()` wacht een nieuwe poging niet op
  een oude die nog hangt.
- `await Oor.meet()` rekent een vaste som uit en geeft `{ stroomMsPerS, volMsPerS, draden }`: hoe snel is dit toestel los? Duurt twee tot
  tien tellen, niet tijdens een beurt.

## Wanneer is het kind klaar?

De regels staan in `beurt.js`, de drempels bovenaan.

| wat | na |
|---|---|
| alle woorden gehoord, en dat blijft zo | 0,4 s -> `alles` |
| genoeg woorden, met het laatste erbij | 1 s stil, of 2,5 s zonder nieuw woord in een rumoerige kamer -> `stilte` |
| de zin is nog niet af, en het kind las wel door (het eind was niet te verstaan), of er was geen woord van ons bij | `stilteS`, standaard 3 s stil -> `stilte` |
| de zin is nog niet af, en na het laatst gehoorde woord bleef het stil: het kind denkt na | `stilteS`, standaard 5,5 s stil -> `stilte` |
| het kind zegt niets, of blijft bezig | `maxS`, standaard 20 s of meer bij lange zinnen -> `te lang` |

Geef je zelf een `stilteS` mee, dan geldt die alleen voor een zin die niet af is. Het spel rondt zelf eerder af (`ronde.gd`): bij een kaartje na 4,5 s
nadenken, bij een bord na 5,5 s. Een bord waarvan nog niets van de laatste regel klonk is niet af: dan vraagt het dier "Lees jij de rest ook voor?".
`keuze` = de zin waarvan minstens de helft van de woorden (en minstens twee) gekleurd is, met een voorsprong van 15 % op de andere.

## Welk woord kleurt er?

Een kind leest op volgorde, en een tekst van een paar regels heeft bijna altijd woorden die er twee keer in staan. De regels staan in `volg.js`:

- Bij gelijke stand telt de eerste plek. Drie ongelezen woorden overslaan mag. Verder vooruit, of over een punt heen, telt een woord pas met steun: het woord
  erna klonk ook, of het is lang (vijf letters). Zo kan een kind een regel overslaan, maar zegt een los "het" niet dat het al onderaan is.
- Een woord dat het net las en nog eens zegt ("de... de wind") is een herhaling, geen "de" verderop. Beginnen twee regels gelijk ("Ik heb een ..."), dan
  is het kind na een sprong pas bij de tweede als het verder leest dan de eerste ook past: tot dan leest het de eerste nog eens.
- Na zo'n sprong kleurt een woord pas als de herkenner het vastlegt of het 0,8 s blijft staan: zijn eerste gok is er nog wel eens naast. Een lidwoord
  wacht om dezelfde reden 0,6 s; komt het woord erna eerder, dan kleurt het spel het toch al mee. Het laatste woord van de zin wacht 0,4 s.
- De herkenner krijgt de tekst om op te letten, en leest daardoor makkelijk zelf verder. Een woord dat hij in een stilte zet telt daarom niet, tot er
  vanaf dat moment iets klinkt (`beurt.js`). Waar een lidwoord staat krijgen ze allemaal evenveel steun (`tinyasr/LEESMIJ.md`).

## Wat er mis kan gaan

| wat | wat het oor doet |
|---|---|
| de browser geeft geen 16 kHz (Firefox, sommige telefoons) | neemt het tempo van de browser en rekent zelf om (`omreken.js`) |
| de app gaat naar de achtergrond | laat de microfoon los, de beurt staat stil; komt de app terug, dan gaat hij verder |
| de AudioContext is opgeschort, of er komt geen geluid | na 2 s wekken, na 4 s de microfoon opnieuw openen, na 8 s `fout` |
| iets anders heeft de microfoon | na 0,4 s nog een keer; dan pas `bezet` |
| de browser opent hem niet zonder tik, of blijft hangen | dat zegt `open()` of dat duurt; het spel zet dan de knop "Ik lees voor" neer, en die tik vraagt het opnieuw |
| geen COOP/COEP-koppen | rekent met een draad in plaats van vier: het werkt, maar kleurt later |
| het toestel is te traag voor de stroompas van tinyasr | de eerste beurt merkt de herkenner dat zelf, na een tel; de volgende beginnen zonder, en elke zesde kijkt of het nu wel gaat (`STROOM_DUUR` in `tinyasr-werker.js`) |
| de lijn valt weg tijdens het ophalen | probeert het nog drie keer en gaat verder waar hij was |
| een bestand komt beschadigd of oud binnen | controleert sha256, haalt het nog een keer op, en meldt het anders |

## Bouwen en toetsen

    oor/haal-modellen.sh            # haalt het model (40 MB, niet in git), vaste versie, met controle
    oor/zet-klaar.sh <map>          # zet in <map> wat de browser nodig heeft; proef/bouw.sh en export.sh gebruiken dit
    node oor/proef/proef.mjs        # de proeven in Chromium met een nepmicrofoon, 3 minuten; nodig: Playwright
    node oor/proef/los.mjs          # alleen de losse proeven, zonder browser, een tel
    node oor/proef/proef.mjs --open # zelf voorlezen op http://localhost:8792/proef/proef.html?laad

Niemand heeft Rust nodig: de rekenkern staat gebouwd in `lib/`. Hoe die gemaakt is staat in `tinyasr/LEESMIJ.md`.

| bestand | wat |
|---|---|
| `oor.js` | de aansluiting: laden, een beurt, de microfoon in de gaten houden |
| `beurt.js` | wat kleurt er, is het kind klaar, welke zin was het. Zonder browser |
| `volg.js` | woorden vergelijken en kiezen. Zonder browser |
| `microfoon.js`, `opname-worklet.js`, `omreken.js` | geluid, 16 kHz |
| `tinyasr-werker.js` | de herkenner in een eigen draad, met hulpdraden; ophalen, bewaren, meten |
| `bestanden.js` | gemaakt: grootte en sha256 van wat er opgehaald wordt |

De bestanden worden bewaard in de cache `leesspel-oor`, op naam en inhoud: de proefpagina en het spel op hetzelfde adres delen een kopie.

## Gemeten (22 december 2026)

Wat het kind op het scherm ziet: deze code met deze rekenkern en de regels van `spel/schermen/lezen/ronde.gd` erachter, in node met een nagebootste klok. "Eerst" = zoals
echte kinderen het die ochtend speelden. De keuringsopnames (12 andere kinderen) zijn niet gebruikt om iets af te stellen.

| | eerst | nu |
|---|---|---|
| **Een bord, het kind leest alleen het begin, regel 1, of regel 1 en 3.** Er kleurt een woord verderop dat het niet las: echte kinderen, afstellen / keuring | 65 / 67 % | 3 / 1 % |
| ... de borden van aflevering 1, kunstmatige stemmen | 47 % | 2 van 154 |
| ... het hele bord gelezen: afgerond voor het laatste woord, keuring | 31 % | 3 % |
| **2, 3 of 4 s stil voor het laatste woord:** afgerond voor het dat las. Echte kinderen, keuring | 73 / 87 / 100 % | 8 / 11 / 18 % |
| ... keuzezinnen van aflevering 1, kunstmatige stemmen | 79 / 100 / 100 % | 8 / 13 / 16 % |
| ... het laatste woord komt nooit, en kleurt toch: keuring / kunstmatig | 15 / 11 % | 1 / 1 % |
| **"het" gelezen waar "de" staat** (en zo voort): kleurt toch. Echte kinderen, afstellen / keuring | 88 / 93 % | 15 / 10 % |
| ... keuzezinnen van aflevering 1, kunstmatige stemmen | 100 % | 9 % |
| **Gewoon gelezen:** woorden die kleuren, afstellen / keuring | 93,9 / 95,3 % | 94,8 / 95,0 % |
| ... alleen de lidwoorden | 93 / 98,5 % | 91 / 93 % |
| ... goede zin uit drie (verkeerde), afstellen / keuring | 95,9 (0) / 97,3 % (0) | 95,9 (0) / 96,6 % (1 van 149) |
| ... woorden die al kleuren voor ze gezegd zijn, afstellen / keuring | 6 / 5 % | 1,2 / 0,5 % |
| ... uitslag na het laatste woord, keuring: midden / 90 % | 0,75 / 2,2 s | 0,9 / 3,3 s |
| **Het kind leest iets anders:** toch een zin gekozen, afstellen / keuring | 2,0 / 2,7 % | 0,9 / 1,3 % |
| ... keuzezinnen van aflevering 1, iets anders, gemompel, geruis of tv (363) | 2,8 % | 2,2 % |

Met een tweede, eigen meting (herkenner, beurt en ronde samen, beurt na beurt; 320 opnames van 24 kinderen, geknipt en geplakt):

| | eerst | nu |
|---|---|---|
| goede zin in een keer: gewoon, haperend, opnieuw begonnen, zacht, met een ouder erdoor, met de ballon erbij (1757) | 1601 | 1677 |
| ... woord voor woord, 0,5 tot 1,5 s ertussen (110) | 82 | 79 |
| ... woord voor woord, en ergens 3,5 s nadenken (110) | 46 | 77 |
| een woord te ver gekleurd op een bord (513) | 341 | 21 |
| langer dan 5 s wachten na het laatste woord | 0 % | 4 % |

De lange staart komt van zinnen waarvan het laatste woord niet verstaan is, terwijl het ook niet lang genoeg klonk om als doorlezen te tellen: dan wacht het spel alsof het
kind nadenkt. Wat er bij een denkpauze nog te vroeg afrondt is voor een deel de proef zelf: de knip valt soms midden in een klank, en dan klonk het begin van
het laatste woord al. Een lidwoord dat de herkenner helemaal niet hoorde kleurt nog steeds vanzelf mee: dat is vergevend, en meestal klopt het.

De grens "de helft" om een zin te kiezen is vergevend gekozen. Met 55 % kiest hij bij iets anders lezen bijna nooit meer (0 tot 1,1 %), maar op de afstelset 4 punten
minder vaak de goede zin.

Snelheid, een korte zin in Chromium, rekendraad nagebootst trager dan de ontwikkelcomputer (Ryzen 9 5900X):

| | eerste kleur na het eerste woord | uitslag na het laatste woord |
|---|---|---|
| vier draden: gewoon / 4x / 6x trager | 0,4 / 1,3 / 1,9 s | 0,3 / 0,8 / 1,3 s |
| een draad: gewoon / 4x trager | 0,6 / 1,9 s | 0,7 / 2,3 s |

Een gewone Firefox 162 rekent met vier draden 0,4 keer de tijd van het geluid (stroompas), WebKit op een M1 0,13, Chromium 0,12 tot 0,3.
Niet gemeten: een echte telefoon. Zwak punt: drie heel korte zinnen (2 tot 4 woorden) bij elkaar; zet die niet samen
op het scherm. Zinnen die maar een woord schelen zijn ook niet te kiezen.

## Gemeten (27 december 2026): kan het sneller?

De vraag van de eigenaar: sneller, maar niet slechter verstaan. tinyasr luistert op twee manieren tegelijk: een stroompas die elk stukje geluid meteen verstaat,
en om de 0,32 s een volledige pas over alles. De stroompas kost vijf keer zoveel (in Chromium op de ontwikkelcomputer 0,21 s per seconde geluid tegen 0,04).
Gemeten is wat het kind ziet (deze code, deze rekenkern, de regels van `ronde.gd` erachter, een nagebootste klok) op de keuringsopnames van echte kinderen
(596 beurten van 149 opnames, niet gebruikt bij het afstellen); "telefoon" en "traag" zijn een toestel dat 2,3 en 4 keer zo traag rekent als de
ontwikkelcomputer. Twee keer dezelfde meting scheelt hooguit 0,3 punt in de woorden en een zin in de keuze.

| altijd zonder stroompas, tegen nu | vlug toestel | telefoon | traag (hij valt nu na een tel vanzelf weg) |
|---|---|---|---|
| gelezen woorden die kleuren | 95,0 -> 94,8 % | 94,9 -> 94,5 % | 94,4 -> 94,5 % |
| goede zin gekozen | 97,0 -> 97,0 % | 96,7 -> 97,0 % | 97,0 -> 97,0 % |
| woorden die kleuren terwijl het kind iets anders leest | 5,3 -> 4,9 % | 5,0 -> 4,3 % | 4,9 -> 4,7 % |
| een woord kleurt na (midden) | 0,45 -> 0,44 s | 0,65 -> 0,58 s | 1,05 -> 0,86 s |
| uitslag na het laatste woord (midden) | 0,81 -> 0,79 s | 1,15 -> 1,06 s | 1,71 -> 1,40 s |
| rekenwerk per seconde geluid | 0,35 -> 0,18 s | 0,72 -> 0,35 s | 0,72 -> 0,48 s |

Zonder stroompas is de herkenner dus iets voorzichtiger: er kleurt een half punt minder van wat het kind las, en iets minder van wat het niet las. Bij een heel
zachte stem (het geluid 28 dB zachter) scheelt het een punt (92,3 -> 91,3 %), en bij denkpauzes kiest hij een tot twee op de honderd zinnen minder. De stroompas hoort
ook wat de spraakmelder mist, en is een tweede gok naast de volledige pas. Op een vlug toestel levert weglaten niets op, op een telefoon 0,07 s per woord.
**Dat is het niet waard: de stroompas blijft, zolang het toestel hem bijhoudt.**

Wat wel veranderd is: een toestel dat hem niet bijhoudt (hij kost meer dan 0,55 s per seconde geluid) liet hem al vallen, maar pas na een tel geluid en bij elke
beurt opnieuw. Het oor onthoudt dat nu, en de volgende beurt begint zonder. In een echte Chromium met een zes keer tragere rekendraad, vier opnames, twee keer:
woorden kleuren gemiddeld 0,17 s eerder, de uitslag komt 0,18 s eerder, 48 van de 48 woorden tegen 47. Op de meetbank, bijna zes keer trager: 0,3 s eerder per woord,
en een opname die net niet meer verstaan werd (94,7 -> 94,3 % van de woorden; twee keer gemeten; het is een zachte zin van vier woorden die de volledige pas net wel of net niet verstaat). Met een draad (geen
COOP/COEP-koppen) scheelt het niets. Elke zesde beurt loopt weer met de stroompas, om te zien of het toestel het intussen wel bijhoudt.

Ook geprobeerd, en niet gedaan: de volledige pas vaker (om de 0,16 s in plaats van 0,32). Woorden kleuren dan 0,1 s eerder, maar er kleurt een punt meer
van wat het kind niet las (4,9 -> 5,8 %). Wat er nog aan wachten over is zit in de regels hierboven: een lidwoord wacht 0,6 s, het laatste woord 0,4 s. Die
tijden zijn op 22 december juist langer gemaakt, omdat er anders woorden kleurden die het kind nog niet gezegd had.

De meetbank en alle uitvoer: `tmp/snel/` (alleen op de machine van de eigenaar: het zijn opnames van kinderen).

## Gemeten (28 december 2026): het laatste woord

De vraag van de eigenaar: het laatste woord blijft lang staan. Gemeten met de herkenner zelf en de regels van het spel erachter, op de keuringsset
(596 beurten van kinderen; 149 daarvan zijn een kind dat een zin leest en ook echt met het laatste woord eindigt). Tijden in s na het eind van het
laatste woord, mediaan / 90 %.

| wat er gebeurt | deel | eerste teken, was | eerste teken, nu | beurt af |
|---|---|---|---|---|
| het oor hoort het laatste woord | 77 % | 0,58 / 0,94 (blauw) | 0,24 / 0,55 (geel) | 0,6 / 1,2 |
| ... op een telefoon (2,3 keer zo traag) | 76 % | 0,94 / 1,55 | 0,59 / 1,19 | 1,0 / 1,4 |
| niet verstaan, het kind las wel door | 11 % | niets | 0,30 / 1,20 (geel) | 1,6 / 2,1 |
| niet verstaan, het oor denkt: het kind denkt na | 12 % | roze gloed na 2 s | roze gloed na 2 s | 5,0 / 5,7 |

- Het eerste geel is `komt` uit de stand: het woord is gehoord en wacht nog (VAST_S). Het tweede geel maakt het spel zelf (`_kleur_rest` in
  `spel/schermen/lezen/ronde.gd`): er mist alleen nog het eind, `doorgelezen` is waar, de zin is genoeg gelezen, en het is 0,4 s stil.
- Fout geel. Het eerste geel kwam bij 1,3 % van de beurten voor het woord begon, en ging bij 1 % weer weg na een derde tel. Las het kind een heel
  andere zin, dan kwam het bij 0,3 %. Het tweede geel kwam bij 3 % voor het laatste woord gezegd was. Dat zijn beurten die het spel dan toch al
  afrondt: het geel laat alleen zien wat er gebeurt. Op de set met een lange pauze voor het laatste woord (`denk_k`, 745 beurten) is dat 14 %; die
  beurt was daar ook zonder geel al bij 11 tot 20 % te vroeg uit.
- Het verstaan is niet veranderd: op de keuringsset en op `denk_k` zijn alle maten gelijk aan die van 27 december, op het verschil tussen twee
  runs na.
- De laatste rij is niet aangepakt. Daar zegt het kind het laatste woord kort en vlak achter het vorige, de herkenner schrijft niets, en wat er klonk
  valt binnen de naklank van het vorige woord (NAKLANK_S). Korter wachten kost daar een kind dat echt nadenkt zijn beurt.
- Nog eens nagezocht op 30 december 2026: is te horen of het kind het laatste woord al zei, of nog nadenkt? Gemeten op het moment dat het 1,5 s stil is:
  28 keer het eerste, 166 keer het tweede (dezelfde kinderen en zinnen, met een pauze van 2 of 3 s voor het laatste woord). Hoeveel stem er na het
  begin van het laatst gehoorde woord nog klonk, per letter, is het beste kenmerk (AUC 0,72). Wie daarmee 5 % van de nadenkers afkapt, haalt 18 % van
  de lange wachttijden weg. Dat is de ruil niet waard: niets veranderd. Ook niet door minder klank te vragen bij een laatste woord dat er wel staat
  (KLONK_NA): "vroeger opstaan" (echt gezegd) en "onze knecht" (door de herkenner verzonnen) klinken even lang. Een deel van die 28 is bovendien een
  opname die midden in de volgende zin is afgeknipt; in het spel komt dat minder vaak voor.

## Licentie

GPL-3.0-or-later, net als tinyasr. Bronvermelding: `tinyasr/BRON.txt`. De proefopnames: `proef/wav/BRONNEN.md`.
