# Kleren

Wat het kind kan verdienen en aantrekken: 71 stukken voor de vier spelersdieren en voor Komma, bijna allemaal in een paar kleuren.

```bash
cd gereedschap/kunst/kleren
./kleren.sh kijk ../../../tmp/keur/proef.png 0 hond,muis rust/0,rust/1,juichA/0 strohoed,cape+sjaal 3 1   # alleen kijken (paar seconden)
./kleren.sh bak strohoed cape                       # deze stukken naar spel/beeld/kleren (rond 20 s)
./kleren.sh bak                                     # alles; KLEREN_OP=<machine> ./kleren.sh bak = op een machine met veel kernen, 3 minuten
python3 overzicht.py                                # vellen in tmp/keur/kleren: per dier, portret, kast, kleuren en combinaties
```

| bestand | wat |
|---|---|
| `lijst.gd` | wat er is: naam (E4), soort, voor wie, grap, de verf per kleur, en als je wilt een `wenk`: hoe je eraan komt (E4), voor wie in de kast op het lege vak tikt |
| `stukken.gd` | hoe elk stuk gebouwd is, een keer voor alle dieren; bovenin staat wat `d`, `k` en `m` zijn; `stukken3.gd`, `stukken5.gd` en `stukken6.gd` zijn die van aflevering 3, 5 en 6 |
| `dieren/<dier>.gd` | het dier uit `kern/gast/`, met waar hoed, hals en rug zitten in elke houding |
| `naald.gd` | haalt het stuk als losse laag van het dier af, en maakt de lijst van kleur naar kleur |
| `muts_los.gd` | de bontmuts (`wolmuts`) zonder dier, voor de slapers en de gasten: `gereedschap/spel/dracht.py` roept het aan |
| `pop.gd`, `plaatje.gd`, `komma_portret.gd` | het plaatje voor de kast en het stuk op het portret van Komma |

**Een nieuw stuk**: een regel in `lijst.gd`, een functie in `stukken.gd` en een tak in `_doe`. Gebruik alleen de verf uit `k`, nooit `darkened()`: anders kan
een andere kleur niet. Geen twee dezelfde kleuren verf in een stuk. Bekijk het op alle vijf de dieren, ook van achteren, slapend en juichend, en op het portret.
Wat aan zijn hals hangt gaat door `_past()`, anders sleept het over de grond; wat alleen van voren te zien is begint met `if _achter(d): return`. Kies een eerste kleur
die op alle vijf de vachten afsteekt (bruin, oranje, lichtbruin, wit, grijs); rood is er al genoeg. De eerste kleur heeft in het spel geen achtervoegsel: "strohoed".
Verandert een dier in `kern/gast/`, bak dan ook alle kleren opnieuw.

**Hoe het werkt.** Een stuk wordt samen met het dier getekend, dus oren, poten en staart zitten er vanzelf voor of achter. Alleen wat er anders is dan bij het blote
dier wordt bewaard: de stof dekkend, en vacht die in de schaduw komt als doorzichtig paars. Die lagen kunnen op elkaar. Een andere kleur is dezelfde laag met `verf.json`.

`spel/beeld/kleren/`: `bloot/<dier>` (het dier zonder kleren) en `<stuk>/<dier>`, elk `.png` + `.json`: `vlak` = [x, y, b, h] in het vel, `platen` = houding -> per
richting [vlak, dx, dy] vanaf het voetpunt, of 0 = niets te zien, `ook` = andere namen voor een houding. `<stuk>/portret` heeft per gevoel de monden 0, 1, 2 en dicht.
`kast.png` heeft de plaatjes. De `.png.import` zegt `image`: het spel verft en stapelt ze op de processor en haalt niets terug van de videokaart. In het spel: `spel/kern/kleren.gd`.
