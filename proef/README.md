# Leesproef

Eén testpagina, geen spel. Ze meet op het toestel van het kind of de
spraakherkenning goed genoeg is voor het leesspel. Het geluid blijft op het
toestel; alleen getallen worden bewaard (in de browser, tot "Wis alles").

## Draaien

```
proef/bouw.sh            # bundelt de code, haalt de rekenkernen en de modellen van Vosk en tinyasr op
node proef/server.js     # http://localhost:8791/
```

**Online: https://yacobby.github.io/Leesspel/proef/** (GitHub Pages, tak
`gh-pages`). Bijwerken na een wijziging: `proef/zet-op-pages.sh`. Dat bouwt de
pagina en pusht de uitkomst naar die tak; er is geen workflow, omdat de inlog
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
   | tinyasr (`dkaraush/tinyasr`, GPL-3.0-or-later) | 40 MB | processor, stroomt echt, kent de zinnen op het scherm |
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

## Nog niet in de pagina

**Nemotron 3.5 streaming.** De browserbestanden bestaan
(`vyach-g/asr-onnx-web-builds`), maar er is geen kant-en-klare JavaScript om
ze te draaien: de lus met de tussenstanden van de encoder en de RNN-T-decoder
moet zelf geschreven worden. Eerst kijken wat de telefoon met Parakeet doet.

## De eigen test

`?test=<zin>` zet een andere eerste zin neer. Daarmee is de pagina getest met
een nepmicrofoon in Chromium (een Nederlandse opname uit FLEURS).
