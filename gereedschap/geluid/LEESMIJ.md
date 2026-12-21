# Het geluid van het spel

Alles wat klinkt (behalve de stemmen) wordt hier uitgerekend: geen opnames, geen samples, geen muziek van anderen. Nodig: Python 3
met numpy, scipy en matplotlib, en ffmpeg met libvorbis.

    gereedschap/geluid/maak.sh               # alles opnieuw, en nameten; twee minuten
    gereedschap/geluid/maak.py               # alles, een halve minuut -> spel/geluid/; twee keer maken geeft dezelfde bestanden
    gereedschap/geluid/maak.py plop bos      # alleen deze
    gereedschap/geluid/keur.py               # meet de gemaakte bestanden na en tekent ze (tmp/geluid/vel/)
    gereedschap/geluid/luister.html          # openen in een browser: een mens luistert en geeft een oordeel

| bestand | wat |
|---|---|
| `klank.py` | de bouwstenen: toon, geruis, dierenstem, snaar, bel, galm, luidheid, wegschrijven |
| `effecten.py` | de korte geluidjes. **Alle namen staan hier**: `@klank("plop", "grap", "uitleg")` |
| `sfeer.py` | de lagen die rondlopen: het geluid van een plek |
| `muziek.py` | de muziek in notenschrift, de instrumenten en de korte deuntjes |

- **Een geluid erbij:** een recept in `effecten.py`, `maak.py <naam>`, `keur.py`. Meer hoeft niet; `spel/geluid/lijst.json` volgt vanzelf.
- **Een andere naam voor hetzelfde geluid:** `OOK` in `spel/kern/geluid.gd`. Vogels, druppels en meeuwen over de sfeer heen: `STROOI`.
- **Samen onder 2,5 MB.** Elk Ogg-bestand heeft een kop van 3,5 kB; een kort geluidje is dus nooit kleiner.
- **Rondlopen doet het spel, niet het bestand.** Een deel klinkt langer dan zijn ronde; het volgende begint terwijl het nog
  uitklinkt. Een gewone `loop` geeft in de browser een gat (zie boven in `spel/kern/geluid.gd`).
- **Welke geluiden vragen de plekken die er niet zijn?** `gereedschap/spel/test.sh geluid`, regels met LET OP.
