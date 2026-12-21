# Een plek maken

Jouw plek is een map: `plekken/<id>/`. Raak alleen die map aan. `kern/`, `texturen/` en `voorwerpen/` zijn van iedereen: alleen
lezen. Mis je iets, maak het in je eigen `modellen.gd` of `texturen.gd`.

```bash
cd gereedschap/kunst
cp -r sjabloon plekken/<id>      # een kale kamer die al goedgekeurd wordt; voor buiten: kijk in plekken/vijver/
./keur.sh <id>                   # bakt (2 a 5 s), keurt, en maakt tmp/keur/<id>.png en <id>-telefoon.png
```

**Bekijk beide plaatjes echt**, verbeter, en herhaal tot `keur.sh` GOED zegt en je er zelf in zou willen rondlopen. Alles mag
tegelijk met anderen draaien. `bak.sh alles` en `keur.sh alles` doen alle plekken. Wat gedeeld is staat in **`LIJST.md`**, met
plaatjes in `lijst/` (gemaakt door `bak.sh lijst`): kijk daar eerst in `texturen.png`, `voorwerpen-natuur.png`,
`voorwerpen-hout.png` en `voorwerpen-gebouwen.png`.

## Maten

- Het beeld is 270 x 360 kunstpixels (breed: 405 of 540). Op de telefoon is elke pixel 4 x 4 echte pixels.
- Voxel (x, y, z): x gaat naar rechtsonder, z naar linksonder, y omhoog. Pixel = `o + ((x - z) * 2, x + z - 2y)`.
- Terug: voor een pixel (px, py) op de grond is `s = py - o.y`, `d = (px - o.x) / 2`, en dan `x = (s + d) / 2`, `z = (s - d) / 2`.
- Een dier is op het scherm ongeveer 50 x 48 px (22 x 12 voxels, 19 hoog), een maatje 38 x 40. Die maat staat op een plek: `MAAT` in
  `kern/gasten_maat.gd` (0,75). Een deur is 14 tot 16 breed en 28 tot 30 hoog, een boom 45 tot 60 hoog.
- Hoogten van de grond zijn in pixels (2 px = 1 voxel). **De loopvloer blijft op hoogte 0.**

## plek.gd

`gegevens()` geeft wat in `plek.json` komt (zie het sjabloon). `bouw()` tekent, van ver naar dichtbij:

```gdscript
maat(270, 360, Vector2i(135, 96))                       # altijd eerst; het punt is de pixel van voxel (0, 0, 0)

lucht("dag", 112, {"zon": Vector2i(86, 34), "wolken": 3})   # dag ochtend avond nacht mist winter, tot rij 112
verte("bergen", 100, 44, {"nevel": 0.4})                # (textuur, voet op rij 100, 44 hoog); ver weg = meer nevel
verte("bos", 114, 15)

grond("gras", 106, {"golf": 3})                         # vanaf rij 106 tot alle randen; begin hoger dan de voet van de verte
verhoog(ovaal(4, -34, 60, 40), 22, 34)                  # heuvel van 22 px met 34 voxels glooiing
verhoog(vak(90, 0, 140, 40), 30, 0, {"zij": "rots"})    # steile rand: een klif
water(ovaal(34, 55, 40, 40).ruw(4), {"diep": 6})        # soort: "water/zee" "water/beek" ...; oever: "zand", "" = geen
pad([[40, 142], [72, 118], [170, 52]], 13)              # punten en breedte
vlak(vak(90, 100, 130, 140), "aarde/akker", {"rand": "gras/kort", "rafel": 0.3})
strooi(["madelief", "klaproos"], overal(), 30, {"op": ["gras"], "groep": 4})

zet("loofboom", 66, -4, {"p": {"zaad": 3, "kleur": "herfst", "maat": 0.9}})    # vast
ding("eend", "eend", 14, 44, 4, {"y": -3, "lus": false})                       # los: 4 beeldjes, alleen het eerste staat er
ding("riet", "riet", 4, 30, 4, {"ms": 260})                                    # los: 4 beeldjes achter elkaar
ding("bootje", "roeiboot", 40, 58, 1, {"y": -5, "deint": 1})                   # los: dobbert
vooraan("gras_voor", -14, 366, {"breed": 24})                                  # over de dieren heen, in pixels
lichtje(97, 62, 33, 70)                                                        # gloed in de avondversie: x, z, y, straal
```

Gebieden: `ovaal(x, z, rx, rz)`, `vak(x0, z0, x1, z1)`, `veelhoek([[x, z], ...])`, `strook(punten, breed)`, `overal()`,
`samen(a, b)`, `zonder(a, b)`; `.ruw(4)` geeft een grillige rand. Elke textuur neemt `{"kleur": Color}` aan.

Binnen:

```gdscript
maat(270, 360, Vector2i(128, 150))                      # het punt is de hoek van de kamer
lucht("dag", 150); verte("heuvels", 150, 40); verte("veld", 200, 50)     # wat je door de gaten ziet
kamer("pleister", "planken", {"kleur": Palet.MINT[1], "lambri": "planken/wit", "plint": Palet.HOUT[3]})
gat("x", 23, 0, 16, 30, {"vorm": "boog"})               # deur links (muur "x" loopt langs z): plek, onderkant, breed, hoog
gat("z", 13, 20, 24, 20, {"ruit": [2, 2]})              # raam rechts; vorm: recht boog rond grillig; achter: Color = dichte nis
```

Aan de muur: `zet("schilderij", 40, 1, {"y": 24, "ver": true})`. Op een tafel: `{"y": 12, "d": 20}` (d telt op bij de diepte x + z).

**Beeldjes van een grapje.** Je model krijgt `p["beeld"]` = 0, 1, 2 ...; de platen heten dan `naam#0`, `naam#1` (met `"als"` kies
je zelf de naam). Een model geeft voxels terug, of een tekening met `Teken.vel([".ww.", "wyyw"])` (letters in `kern/palet.gd`).
`beeldje("luik#1", "luik", {"open": true})` maakt een los beeldje erbij. Alle uitleg staat boven de functies in `kern/plekbouw.gd`;
bouwstenen voor modellen in `kern/vorm.gd` (`bx` blok, `ell` bol, `cil` zuil, `tak` staaf, `loof` bladerbol, `oog` oogje, `verf`).

**Eigen textuur.** `texturen.gd`: `SOORTEN` en `static func kleur(p, px, zaad, soort) -> Color`; gebruik haar als `"eigen/<soort>"`.
p = de voxel, px = de pixel. Zelfde invoer, zelfde kleur: neem `Ruis.punt`, `Ruis.vlek` of `Ruis.wolk`, nooit `randf()`.

**Avond.** Zet `"avond": true` in `gegevens()`. `bouw()` draait dan twee keer; `avond` is de tweede keer waar. De lucht kleurt zelf
om. Wat licht geeft maak je met `Palet.LICHT`, `LICHT_D` of `VUUR` (die blijven helder), plus een `lichtje()`.

## Stijl

- **Palet:** alleen kleuren uit `kern/palet.gd`, zachte pasteltinten. Geen zwart, geen felle kleur; donker is een donkerder tint uit dezelfde rij.
- **Licht van rechtsboven**, net als op de dieren: de +x-kant is licht, de +z-kant lila schaduw, slagschaduw valt naar links. Dat gaat vanzelf.
- **Drie dieptes:** ver (licht, nevelig, klein), midden (hier gebeurt het) en vooraan (een tak, hoog gras; alleen langs de rand).
  Buiten altijd lucht en iets in de verte. Laat een pad, beek of rij bomen het oog naar achteren leiden.
- **Een blikvanger** (de wilg, de molen, de oven), de rest is kleiner en rustiger. Zet hem uit het midden.
- **Laat ruimte:** midden vooraan een open stuk van ongeveer 40 x 40 voxels, want daar staan twee dieren en het maatje te praten. Meer
  zijn er in het spel nooit tegelijk. Zet kleine spullen aan de randen, niet in het midden.
- **Rond en rommelig is mooier dan recht:** `.ruw()`, verschillende `zaad` en `maat`, spullen in groepjes van drie, half over elkaar.
- **Beweging:** drie tot acht dingen die zachtjes bewegen (water, blad, rook, een vlinder), 200 tot 500 ms per beeldje.
- **Grapjes:** een kleine verrassing met 3 tot 7 beeldjes: iets gaat open, iemand kijkt eruit, iets springt weg. Lief, nooit eng.
- **Oogjes** van een of twee pixels. Tekst in beeld bestaat niet: borden krijgen streepjes.
- Eigen werk: geen figuren, plekken of grappen uit een bestaand spel, boek of film.

## Veelgemaakte fouten

- **Een kamer op een leeg vlak.** Lucht, grond of muren lopen tot elke rand; `keur.sh` meldt onbeschilderde pixels.
- **Te vol.** Kijk in het vel naar "met dieren" (de speler, een ander dier en een maatje): zie je de vloer nog, en valt je oog op de
  dieren? Maak spullen kleiner of haal ze weg.
- **Drijft, zakt of zweeft.** In water geef je zelf `y` (`diep` 6 is y -3). Op een heuvel gaat het vanzelf, als de grond eerst gemaakt is.
- **Een dier zakt achter de vloer van een brug of steiger.** Geef zo'n ding `"blok": false, "los": false`; de voorste leuning is een
  apart `ding()` met `d` (zie de vijver). Loopt de vloer over water, zet dan `"vloer_op_water": true` in `gegevens()`.
- **Verkeerde diepte.** Gesorteerd wordt op x + z van het voetpunt. Bij lange dingen helpt `d`. Spullen waar een dier achterlangs kan
  worden vanzelf ook los meegegeven (`vast_<nr>` in `plek.json`), ook als je `zet()` gebruikt.
- **Staplekken te dicht op elkaar**: minstens 27 voxels (anderhalf dier), en 20 van en naar `maatje`; `keur.sh` keurt het anders af.
- **Een dier achter een paal, leuning of boom**: er mag hoogstens 15 % van een dier bedekt zijn op een staplek. `keur.sh` noemt het ding
  dat ervoor staat. Zet de staplek naast de brug of voor de leuning, of schuif de lantaarn op.
- **Een staplek tegen een voorwerp** (paars op het vel). `"blok": false` maakt iets beloopbaar.
- **`class_name` in een plek**, of een sleutel in `p` die het model niet kent (die wordt stil genegeerd: kijk boven de functie).
- **Bakken geeft FOUT**: de eerste regels van de melding noemen bestand en regel. Er is dan niets overschreven.
- `maat` onder 0,5 of boven 1,3 maakt een model korrelig of traag.

## Vondsten, sporen en deeltjes (atlas `gemeen`)

- Wat je kunt oppakken staat in `tas/tas.gd` (`VONDSTEN`, plaatjes in `lijst/tas.png`). **Leg een vondst niet zelf neer**: geef verstopplekken,
  het spel zet haar daar. Wil je er een als versiering, dan mag `zet("taart", ...)` wel: elke vondst is ook een model.
- Een nieuwe vondst: een regel in `VONDSTEN`, een functie met die naam in `tas/tas.gd` (tekenen met `tas/penseel.gd`) en een model in `voorwerpen/vondst.gd`.
- Sporen legt het spel (`spoor/poot/0` ...). Vast in de achtergrond kan ook: zie boven in `tas/sporen.gd`.
- Een kleed of een spoor: `zet("kleed", x, z, {"ver": true})`, dan staat alles erop. Wat aan de muur hoort of ertegen staat kijkt van de rechter
  achterwand weg; voor de linker muur geef je `"p": {"draai": 1}`.
- Met beeldjes, dus goed voor een grapje: `schatkist` (3), `hekpoort` (3), `vogelhuisje` (3), `vogelverschrikker` (2), `fontein` (4), `kampvuur` (4),
  `waslijn` (4), `kachel` (3), `molenwiek` (6), `vlaggenmast` (4), `bijenkast` (3), `staande_klok` (2), `waterpomp` (2), `wereldbol` (4). `brievenbus`, `tent`, `luik`
  en `gordijn` hebben `"open": true`: gebruik `beeldje()`.

## Uitkomst (voor wie het spel bouwt)

`spel/plekken/<id>/`: `achter.png`, soms `voor.png` en `avond.png`, `dingen.png` + `.json`, `plek.json`; `spel/plekken/index.json`
somt ze op. Laden gaat met `spel/kern/platen.gd`. Naast de afspraken staat er in `plek.json`:

- `blok`: `[x0, z0, x1, z1]` van wat op de loopvloer staat; laat dieren eromheen lopen (3 voxels ruimte).
- `avond`: `tint` (vermenigvuldig dieren, `voor.png` en dingen ermee, tel er (0,04 0,03 0,09) bij op) en `lichtjes` `[px, py, straal]`.
- een ding met `avond`: die plaat is al avondkleurig; teken haar 's avonds zonder tint in plaats van `beeld[0]`.
- een grapje met `ding` en `vlak`: `vlak` is het tikvlak, `ding` wat er beweegt. `{"terug": true}` zet alles terug na `schuif` of `weg`.

Wie er rondloopt staat in `kern/gasten_rollen.gd`. Dieren worden getekend op het raster van `kern/gasten.gd` (hond 66 x 62 px) en daarna door
`kern/gasten_maat.gd` opnieuw opgebouwd op `MAAT`, dus een pixel van een dier is even groot als een van het decor. Voetpunt, `anker` en
`loop` in `dieren.json` rekenen mee; portretten niet. Andere maat? Verander `MAAT`, draai `bak.sh dieren`, en kijk naar de ogen: die
zijn in pixels getekend in `kern/gasten_oog.gd`. Een eigen beestje even klein maken: `Maat.bouw(voxels, Maat.om_nul())`, zie de eend van de vijver.
Kleine bewoners (kikker, krab, slak, eekhoorn, vlinder ...) staan klaar in `kern/gasten_beestjes.gd`; bovenin staat hoe je er een neerzet.

Een nieuw gedeeld onderdeel (dieren, portretten, gemeen) is een bestand `onderdelen/<naam>.gd` met `static func bak(uit: String)`;
`bak.sh <naam>` zet wat het in `uit` schrijft in `spel/beeld/`. `Teken.atlas` en `Teken.bewaar` maken het vel. Schrijf in
geen enkel script naar `res://`: dan storen processen elkaar.
