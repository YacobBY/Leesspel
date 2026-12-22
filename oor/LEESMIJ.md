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
      stilteS, maxS });                                     // mag weg, zie onder
    Oor.klaar();                                            // het kind drukt op "Klaar": er komt een uitslag
    Oor.stop();                                             // breek af, zonder uitslag
    Oor.sluit();                                            // laat de microfoon los

    stand   = { nr, zinnen: [{ raak: boolean[], aantal, totaal }], praat, sterkte: 0..1, gehoord }
    uitslag = stand + { keuze: index | -1, zeker: 0..1, reden, meting }

- `raak` loopt gelijk met `zin.split(' ')`. Een woord dat eenmaal `true` is blijft dat, de hele beurt.
- `gehoord` is wat de herkenner verstond. Alleen voor proeven; laat het nooit aan het kind zien.
- `reden`: `alles` (de zin is echt uit), `stilte`, `knop`, `te lang`, of `fout` (de microfoon of de herkenner viel weg; dat is geen
  poging van het kind). Na een `fout` van de herkenner moet `Oor.laad()` opnieuw; dat gaat uit de opslag.
- `Oor.open()` mislukt met een fout met `soort`: `geweigerd`, `geen microfoon`, `bezet` of `kan niet`.
- `await Oor.meet()` rekent een vaste som uit en geeft `{ stroomMsPerS, volMsPerS, draden }`: hoe snel is dit toestel los? Duurt twee tot
  tien tellen, niet tijdens een beurt.

## Wanneer is het kind klaar?

De regels staan in `beurt.js`, de drempels bovenaan.

| wat | na |
|---|---|
| alle woorden gehoord, en dat blijft zo of het kind is stil | 0,3 s -> `alles` |
| genoeg woorden, met het laatste erbij | 1 s stil, of 2,5 s zonder nieuw woord in een rumoerige kamer -> `stilte` |
| de zin is nog niet af: het kind denkt na | `stilteS`, standaard 3 s stil -> `stilte` |
| het kind zegt niets, of blijft bezig | `maxS`, standaard 20 s of meer bij lange zinnen -> `te lang` |

Geef je zelf een `stilteS` mee, dan geldt die alleen voor een zin die niet af is.
`keuze` = de zin waarvan minstens de helft van de woorden (en minstens twee) gekleurd is, met een voorsprong van 15 % op de andere.

## Wat er mis kan gaan

| wat | wat het oor doet |
|---|---|
| de browser geeft geen 16 kHz (Firefox, sommige telefoons) | neemt het tempo van de browser en rekent zelf om (`omreken.js`) |
| de app gaat naar de achtergrond | laat de microfoon los, de beurt staat stil; komt de app terug, dan gaat hij verder |
| de AudioContext is opgeschort, of er komt geen geluid | na 2 s wekken, na 4 s de microfoon opnieuw openen, na 8 s `fout` |
| geen COOP/COEP-koppen | rekent met een draad in plaats van vier: het werkt, maar kleurt later |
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

Deze code met deze rekenkern, in node met een nagebootste klok (rekentijd x 0,6 van een draad op een Ryzen 7 7800X3D).

| | kinderen, afstellen (171 opnames) | kinderen, keuring (149) | keuzezinnen van aflevering 1, iets anders te horen (363) |
|---|---|---|---|
| gelezen woorden die kleuren | 92,0 % | 92,7 % | |
| goede zin uit drie / verkeerde | 94,7 % / 0 | 97,3 % / 0 | |
| het kind leest iets anders of mompelt: toch een zin gekozen | 0,6 % | 2,0 % | 2,8 % (gemompel 4 van 75) |
| ... en `alles`, of een zin helemaal vol | 0 | 0 | 0 |
| uitslag na het laatste woord, midden / 90 % | 0,65 / 3,5 s | 0,8 / 3,7 s | |

De lange staart (3,5 s) komt van zinnen waarvan het laatste woord niet verstaan is: dan wacht het oor alsof het kind nadenkt. De grens
"de helft" is vergevend gekozen. Met 55 % kiest hij bij iets anders lezen bijna nooit meer (0 tot 1,1 %), maar op de afstelset 4 punten
minder vaak de goede zin.

Snelheid, een korte zin in Chromium, rekendraad nagebootst trager dan de ontwikkelcomputer (Ryzen 9 5900X):

| | eerste kleur na het eerste woord | uitslag na het laatste woord |
|---|---|---|
| vier draden: gewoon / 4x / 6x trager | 0,5 / 1,0 / 1,8 s | 0,3 / 1,0 / 1,6 s |
| een draad: gewoon / 4x trager | 0,5 / 1,9 s | 0,3 / 2,3 s |

Een gewone Firefox 162 rekent met vier draden 0,4 keer de tijd van het geluid (stroompas), WebKit op een M1 0,13, Chromium 0,12 tot 0,3.
Niet gemeten: een echte telefoon. Zwak punt: drie heel korte zinnen (2 tot 4 woorden) bij elkaar; zet die niet samen
op het scherm. Zinnen die maar een woord schelen zijn ook niet te kiezen.

## Licentie

GPL-3.0-or-later, net als tinyasr. Bronvermelding: `tinyasr/BRON.txt`. De proefopnames: `proef/wav/BRONNEN.md`.
