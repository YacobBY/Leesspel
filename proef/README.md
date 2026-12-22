# Leesproef

Eén testpagina, geen spel. Ze meet op het toestel van het kind of de
spraakherkenning goed genoeg is voor het leesspel. Het geluid blijft op het
toestel; alleen getallen worden bewaard (in de browser, tot "Wis alles").

## Draaien

```
proef/bouw.sh            # bundelt de code, haalt op wat nodig is en zet het oor van het spel (../oor) klaar
node proef/server.js     # http://localhost:8791/
```

**Online: https://yacobby.github.io/Leesspel/proef/** (GitHub Pages, tak
`gh-pages`). Bijwerken na een wijziging: `proef/zet-op-pages.sh` (`--droog` om
eerst te kijken). Dat bouwt de pagina, vervangt `/proef/` op die tak en laat het
spel onder `/spel/` staan; er is geen workflow, omdat de inlog
op de ontwikkelcomputer geen workflows mag pushen.

De microfoon en WebGPU werken alleen op `localhost` of op een https-adres.
Pages kan geen koppen zetten; `sw.js` zet daarom de twee koppen waarmee de
browser met meerdere draden mag rekenen, en de pagina laadt dan één keer
opnieuw.

## Wat de pagina doet

1. **Dit toestel**: WebGPU, f16, geheugen, kernen, draden, vrije opslag.
2. **Kies een herkenner** (`src/herkenners.js`):
   | herkenner | download | waar het rekent |
   |---|---|---|
   | tinyasr (`dkaraush/tinyasr`, GPL-3.0-or-later, met onze wijziging) | 41 MB | processor, stroomt echt, kent de zinnen op het scherm |
   | Parakeet v3, fp16 | 1,3 GB | grafische chip (WebGPU) |
   | Parakeet Ultra, 8 bits (`vyach-g/asr-onnx-web-builds`) | 0,67 GB | grafische chip (WebGPU) |
   | Parakeet v3, int8 | 0,67 GB | processor |
   | Vosk klein Nederlands | 39 MB | processor, alleen de woorden van de zin |
3. **Zinnen voorlezen**: twintig zinnen op AVI E4 (`src/zinnen.js`). Woorden
   kleuren mee; de pagina stopt bij stilte, als alles gehoord is of op "Klaar".
4. **Kiezen door te lezen**: vijf rondes van drie zinnen. De pagina zegt welke
   zin ze hoorde; daarna tik je aan welke je echt las.
5. **Uitslag**: per herkenner download, laadtijd, geheugen, gevolgde woorden,
   wachttijd na de zin, rekentijd per seconde geluid (onder de 1 = het model
   houdt het bij) en goede keuzes. "Kopieer de uitslag" geeft alles als tekst.

Parakeet kan niet stromen: tijdens het lezen gaat de hele opname tot dan toe
steeds opnieuw door het model (`parakeetSessie`). Bij korte zinnen is dat
goedkoop genoeg en het meet meteen of live meekleuren haalbaar is.

tinyasr draait in **het oor van het spel** (`../oor`, zie `oor/LEESMIJ.md`): dezelfde
microfoon, hetzelfde volgen en kiezen, dezelfde regels voor stilte als in het
spel. De andere herkenners gebruiken de eenvoudige microfoon en vergelijking van
deze pagina (`src/microfoon.js`, `src/vergelijk.js`), dus hun uitslagen zijn niet
een op een te vergelijken.

**Hoe snel is het toestel?** "Rekentijd tijdens het lezen" zegt bij tinyasr niets
over de marge, want het past zijn werk aan het toestel aan. Daarom rekent de
pagina na het laden een vaste som uit, in ms per seconde geluid: *meelopen* (de
stroompas; boven de 550 zet tinyasr hem uit en kleuren de woorden in grotere
stappen) en *overlezen* (de volledige pas, een paar keer per zin). Ter
vergelijking: de ontwikkelcomputer doet 220-260 en 40-60 met vier draden, en 620
en 80 met een draad.

## Nog niet in de pagina

**Nemotron 3.5 streaming.** De browserbestanden bestaan
(`vyach-g/asr-onnx-web-builds`), maar er is geen kant-en-klare JavaScript om
ze te draaien: de lus met de tussenstanden van de encoder en de RNN-T-decoder
moet zelf geschreven worden. Eerst kijken wat de telefoon met Parakeet doet.

## De eigen test

`?test=<zin>` zet een andere eerste zin neer. Daarmee is de pagina getest met
een nepmicrofoon in Chromium (een Nederlandse opname uit FLEURS).
