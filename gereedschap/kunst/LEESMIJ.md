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
- **Een verrassing:** zet in een grapje ook `"derde": [stappen]` en eventueel `"derde_zin"`. Die spelen bij elke derde tik in plaats van `doet` en
  `zin`; na de tweede tik wiebelt het ding vanzelf. Het kijkvel toont ze op een eigen rij en `keur.sh` keurt ze net zo streng.
- **Oogjes** van een of twee pixels. Tekst in beeld bestaat niet: borden krijgen streepjes.
- Eigen werk: geen figuren, plekken of grappen uit een bestaand spel, boek of film.
- **Geen kerst, ook niet in de winter** (wens van de eigenaar, 24 december 2026): geen kerstmutsen (rood met wit, een witte rand, een witte bol; ook niet in een andere kleur), geen kerstboom, geen kerstman, geen
  zuurstokstrepen. **De wintermuts is een bontmuts met oorflappen**: een ronde kap in de kleur van wie hem draagt, vooraan een omgeslagen klep van bont, aan twee kanten een oorflap van hetzelfde bont, met een koordje
  en een kwastje in de kleur van de kap. Nooit een punt met een bol, en ook geen ronde muts met een bol. Het bont is overal warm bruin (`Palet.GEEL[4]`, licht `#E2AB55`, donker `GEEL[5]`, rand `HOUT[5]`), nooit wit,
  creme of grijs. Op een dier: `kern/bontmuts.gd`; als ding (schoorsteen, molen, sneeuwdier, aan een haak, in de tas): `voorwerpen/bontmuts.gd`. Dot is paars met lila, Vries geel, de molen nachtblauw met gele sterren.
  De theepotmuts (de reuzenmuts in het moeras, de theemuts) is geen wintermuts en blijft een theemuts. Sneeuw op een muts mag.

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

## De mol, en los beeld per aflevering

- De mol heeft overal dezelfde helm: blauw, een deuk, geen lamp. `kern/mol_helm.gd`: `Helm.vox()` voor een model, `Helm.px()` voor een tekening. In een vermomming zit de andere hoed er bovenop. Geen bril.
- Hij is één figuur: `mol` (Stoer, wakker, aflevering 6), `mol@slaap` (hetzelfde lijf, met een bontmuts over zijn helm en een nachthemd, ogen dicht: aflevering 4) en `mol@lamp` (onder de kap). Zijn portret `mol` heeft
  alle gevoelens; `slaap` is dat van aflevering 4. Verander je iets aan `kern/dieren/mol.gd` of `mol_portret.gd`, bak ze dan alle drie. Wat hij opheeft staat in `kern/mol_dracht.gd`.
- `kern/figuren2.gd` tot `figuren6.gd`: per aflevering wat er los getekend is (Rem in het raam van de loc, het kuiken met de rugzak, de knuffel Vos, de kikkers, de stoet). Wat erin zit staat bovenaan.
  Doe in een plek `.merged(Fig.tabel())`. Zo ook `tas/afl2.gd` tot `afl6.gd` (atlas `gemeen`) en `voorwerpen/afl3.gd`.

## Vondsten, sporen en deeltjes (atlas `gemeen`)

- Wat je kunt oppakken staat in `tas/tas.gd` (`VONDSTEN`, plaatjes in `lijst/tas.png`). **Leg een vondst niet zelf neer**: geef verstopplekken,
  het spel zet haar daar. Wil je er een als versiering, dan mag `zet("taart", ...)` wel: elke vondst is ook een model.
- Een nieuwe vondst: een regel in `VONDSTEN`, een functie met die naam in `tas/tas.gd` (tekenen met `tas/penseel.gd`) en een model in `voorwerpen/vondst.gd` (behalve `lint`: dat is plat, zie `strikje`).
- Sporen legt het spel (`spoor/poot/0` ...). Vast in de achtergrond kan ook: zie boven in `tas/sporen.gd`.
- Een kleed of een spoor: `zet("kleed", x, z, {"ver": true})`, dan staat alles erop. Wat aan de muur hoort of ertegen staat kijkt van de rechter
  achterwand weg; voor de linker muur geef je `"p": {"draai": 1}`.
- Met beeldjes, dus goed voor een grapje: `schatkist` (3), `hekpoort` (3), `vogelhuisje` (3), `vogelverschrikker` (2), `fontein` (4), `kampvuur` (4),
  `waslijn` (4), `kachel` (3), `molenwiek` (6), `vlaggenmast` (4), `bijenkast` (3), `staande_klok` (2), `waterpomp` (2), `wereldbol` (4). `brievenbus`, `tent`, `luik`
  en `gordijn` hebben `"open": true`: gebruik `beeldje()`.

## Kaart, boekje, leesdingen en knoppen (atlassen voor wie schermen bouwt)

Alles op 1 kunstpixel, te laden met `Platen.plaat(<atlas>, <naam>)`. De volledige uitleg staat boven in het genoemde bestand; de maten
hieronder zijn kunstpixels (1 kunstpixel = 4/3 css-px). `vlak`, `plekken` en `maat` zijn extra sleutels in de `.json` naast `platen`.

| atlas | wat erin zit | bron |
|---|---|---|
| `gemeen` | `knop/<naam>` (24 x 24): boekje kaart tas huis oor microfoon hand oog weg sluit hint verder meer nogeens klaar groot lied sporen doelen lintjes geluid stil nieuw slot; `klein/<naam>` (16 x 16): oor hand laadt#0..3 vink open noot slot ster | `tas/knoppen.gd` |
| `gemeen` | `molentje#0..3`, `kop/komma#0..3`, `vraagteken`, `bewijs/<spoor>_<dader>`, `einde/vlieger`, `strik/0..5`, `lint` | `tas/verhaal.gd` |
| `kaart` | `dal` (het blad, 270 x 465), `wolk/0..2`, `wolk/weg#0..2`, `hier#0..1`, `gloed`, `plek/<id>` (46 x 46); in `plekken` per id het midden, het tikvlak en het wolkje | `onderdelen/kaart.gd`, `tas/plekjes.gd` |
| `kaart_afl<nr>` | hetzelfde voor een verhaal met eigen plekken; op `dal` staat dan geen plek, `_<jaar>` is een ander jaargetijde en `.blad` waar blad zit | `onderdelen/kaarten.gd` |
| `wolkrand` | `rand` (270 x 300, de rug rond rij 26) en `pluim#0..1`: de wolk van brieven waar Soes op zit als haar spelletje in papier speelt; geschilderd met `plekken/wolk/papier.gd` | `onderdelen/wolkrand.gd` |
| `boekje` | `blad` (270 x 465), `tab/<naam>#0` dicht en `#1` open, `foto`, `foto_leeg`, `strik_leeg`, `streepjes`, `kopje/<naam>`; in `vlak` waar alles komt | `onderdelen/boekje.gd` |
| `leven` | klein leven en weer: beestjes als `mus/pik/0` (0 = rechts, 3 = links), dingen als `hoed#0`, `plas#0..2`, `regenboog`, witte `spoor/<soort>/<r>`; regels in `spel/leven/LEESMIJ.md`. `leven_grond.json` (`bak.sh leven_grond`, een minuut): per plek waarop je kijkt en hoe ver de lucht loopt | `onderdelen/leven.gd`, `kern/klein/leven.gd`, `kern/klein/leven_plat.gd`, `onderdelen/leven_grond.gd` |
| `leesding` | `<soort>#<n>`, n = 1, 2 of 3 regels, 252 breed; in `vlak` het lichte stuk voor de tekst. Soorten: bord brief koek steen vlag lied korf hoorn rijm4 pot brief_nat steenrij donker rug zak maan. `rijm4` is voor een rijm van vier regels (tekstvlak 126, 194 of 262 hoog); op `donker` zijn de letters licht; bij `steenrij` staat in `stenen` waar elk woord komt en ligt `steen_licht#0..2` over een gelezen woord. `woordsteen#0..4` een losse steen achter het laatste woord, `woordijs#0..4` ijs eroverheen | `onderdelen/leesding.gd`, `leesding5/`, `leesding6/` |
| `plakboek`, `plakboek_beestjes`, `plakboek_platen` | het tabje "Mijn jaar": vijf smalle tabjes, fotolijst, vakjes, losse letters, per plek een beestje in potlood en in kleur, en de vaste foto per aflevering | `onderdelen/plakboek.gd`, `plakboek_platen.gd` |
| `kijkrond` | wat je door de kijker van Tuur ziet, 96 x 96 rond (de zon zit op de bank van `plekken/zonhalte`; de sterrenbeelden staan ook in `spel/ui/sterrenbeeld.gd`: verander ze samen): `sterren sok pan oma zon_wacht zon_klopt zon_binnen`, `rand`, `klein/*`; onder `sterrenbeeld` de stippen en lijnen op 48 x 40 | `onderdelen/kijkrond.gd` |
| `kikkers` | het kikkerkoor in alle standen (`boem/zit#0`, `@r` = naar rechts) en de bloempot met de helm | `onderdelen/kikkers.gd` |
| `dek` | `dal_dek.json` (`DEK="markt molen" KUNST_HIER=ja bak.sh dek` = alleen die, en zo hoort het: alles in een keer duurt vijf minuten en rekent `boomhut` en `bosrand` verkeerd uit): per plek en jaargetijde precies waar hemel is, ook onder een slinger of tussen takken; voor het wolkendek bij grijs weer, regen en sneeuw (`Weer.dek`) | `onderdelen/dek.gd` |
| `lijn`, `slee`, `slaap`, `koor`, `stenen` | het beeld van de speelvormen van aflevering 2 tot 6; van wie de speelvorm bouwt | `onderdelen/<naam>.gd` met de map `<naam>/` |
| `dal`, `dal3` .. `dal6` en `afl2` .. `afl6` | wat er per aflevering op de plekken bij komt: zie onder | `erbij*.sh` |

- **Kaart:** teken `dal`, dan per plek waar het kind nog niet was `wolk` op (x, y), dan de speld `hier#0` op `top`. Tikken gaat op `vlak`:
  die overlappen nergens. Zet je een plek te dicht op een ander, dan geeft `bak.sh kaart` een fout.
- **Een nieuwe plek op de gewone kaart:** een functie in `tas/plekjes.gd`, een regel in `PLEKKEN` en in `WEGEN`.
- **Een verhaal met eigen plekken heeft zijn eigen kaart**, met alleen zijn plekken en wegen. Dat zijn gegevens in `onderdelen/kaarten.gd`; het spel pakt hem vanzelf zodra `beeld/kaart_afl<nr>.json` er is.
  1. In `wereld` van het script staan `plekken`, `wegen`, `dicht` en eventueel `thuis` (`gereedschap/spel/SCHRIJVEN.md`, "De kaart"). Draai `schrijf.mjs`: het bakken leest `aflevering.json`.
  2. Een plaatje van 46 x 46 per nieuwe plek: een functie in `tas/plekjes.gd` die heet als de plek. Een `thuis` die eerst dicht is heeft ook `<plek>_vol`.
  3. In `KAARTEN` (speelt het in de nacht: `nacht` en `licht` geven er een nachtvel bij, `beeld/kaart_afl<nr>_nacht.png`; een weg die pas laat opengaat: `stippel`): `jaren`, en `plek` = {plek: [x, y]} in honderdsten van het blad; wat op de gewone kaart staat ligt al ergens. Loopt een weg niet recht: `via`. Verder `later`, `onder` en `blad`, uitleg bovenin.
     Verandert een plaatje in het verhaal (de haven loopt vol, de raket is weg)? `wissel`: {plek: [[als, functie], ...]}. Een ander plaatje dan de naam van de plek: `plaatje`.
  4. `bak.sh kaarten && gereedschap/spel/kaartblad.py`, en `"beeld/kaart_afl<nr>*"` in het pakket van die aflevering (`spel/pakketten.json`). Elk plaatje is los, zodat een plek ook van de kaart kan verdwijnen.
  Verandert er later een plek of een weg in het script, bak dan opnieuw: `test_kaart.gd` ziet het als je het vergeet.
- **Meer voor zo'n kaart:** `koren` (rijpe akkers), `ruim` (bomen blijven van de paden af), `lijn` (een draad in het plaatje van een plek, zoals de vliegerlijn van je bed). Is het script er nog niet, dan slaat het bakken dat
  verhaal over; `KAART_WERELD=<map> BAK_UIT=<map> KUNST_HIER=ja ./bak.sh kaarten` leest `<map>/aflevering<nr>.json` met alleen `{"wereld": {...}}`.
- **Een plek die maar in een jaargetijde bestaat** (`plekken/heg`, `loc`, `tent`, `markt_tafel`, `boomhut_lijn`, `haven_kade`): `plek.gd` zet dat jaargetijde zelf aan (`if Jaar.nu == "": Jaar.zet(...)`) en `jaargetijden.gd` zegt
  overal `gelijk`. Dan is de plaat zelf al herfst en komt er niets in `jaargetijden/herfst/`. Wel een bladmasker: `erbij.sh masker <plek>`; daarna `bak.sh dek` en `bak.sh leven_grond`.
- **Staat iemand achter een tafel**, zet dan `"bij": {"gast": [x, z]}` in `gegevens()`: daar gaat het kind staan als het met hem praat (`markt_tafel`). Een ding met draden of takken krijgt met `dingen[-1]["vlak"]`
  een eigen tikvlak, anders vangt het tikken op wat ernaast ligt.
- **Leesding kiezen:** neem van een soort de kleinste `#n` waarvan het `vlak` hoog genoeg is voor je tekst (n is alleen een maat: 70, 138 of 206 hoog).
- **Een nieuw leesding:** een functie in `onderdelen/leesding.gd` die `[penseel, tekstvlak]` geeft, en de naam in `SOORTEN` (en in `SOORTEN` van `spel/schermen/leesding/leesbord.gd`). Het komt in `dal_leesding` (pakket `p-dal`); alleen wat in `EERST` staat zit in `leesding`, dat elk kind bij het eerste bezoek ophaalt. Hou het tekstvlak
  licht en stil: `INKT` en `GELEZEN` moeten er 4,5 : 1 op halen.
- **Tekenen** gaat met `tas/penseel.gd`: `Penseel.new(breed, hoog)`, vormen met een rij uit het palet, `verf()` voor nerf en vlekken.

## Jaargetijden

```bash
./keur.sh jaar <id>              # bakt herfst, winter en lente (15 tot 20 s), keurt, en maakt tmp/keur/jaargetijden/<id>.png (vier naast elkaar op telefoonmaat) en <id>-avond.png
./keur.sh jaar alles             # alle plekken, de titel en de kaart (rond 1,5 minuut), met een groot vel alles.png
./keur.sh jaar sjabloon          # proef: naar tmp/kunst/jaargetijden/, niet in het spel
```

Een plek hoeft er **niets** voor te doen. `kern/jaargetijde.gd` is de schakelaar (`Jaar.nu`: "" = zomer) en weet hoe lucht, grond, verte en stempels eruitzien; `kern/jaarmodel.gd` doet de modellen: blad,
bloesem, sneeuw en pegels. `plekbouw.gd` bouwt je `bouw()` gewoon nog een keer en vraagt het onderweg. Daarom:

- **Kleuren uit het palet, letterlijk.** Wat `Palet.LOOF`, `WILG`, `GRAS`, `MOS`, `WEI` of `NAALD` is verkleurt vanzelf. Een zelf gemengde groene tint in een model niet (zet het model dan in `groen`).
- **Gras, paden, water, bos en bergen** gaan vanzelf goed: gras wordt sneeuw, een pad blijft als platgetrapt spoor te zien, op steen, hout en zand ligt sneeuw in vlekken, stil water vriest dicht
  (met een wak om alles wat drijft), een beek alleen langs de kant, de zee niet. Een eigen textuur krijgt een soort naar haar kleur; klopt die niet, zeg het dan in `grond`.
- **Modellen** krijgen sneeuw op wat de lucht ziet, een randje over de kant, en pegels onder een dakrand. Op een schuin dak ligt ze bovenaan en langs de goot. Losse plukjes ruimt de kern op.
- **Beesten en alles wat vliegt of brandt** zet je in `modellen.gd` in `const LEVEND := ["eend", "rook"]`, boven `tabel()`: daar blijft geen sneeuw op liggen.
- **Grapjes:** wat stilstaat houdt in elk beeldje precies dezelfde sneeuw, wat verschuift neemt haar mee, en een nieuwkomer (een rups uit de pompoen) komt kaal tevoorschijn. Daarvoor moet het model
  `p["beeld"]` gebruiken. `keur.sh jaar` meldt sneeuw die knippert.
- **Gedeelde bomen en bloemen** weten hun weg: loofbomen worden goud, rood, wit of kaal, of staan in bloei; tulpen worden paddenstoelen of een hoopje sneeuw. In `voorwerpen/jaargetijden.gd` staan dingen
  om zelf neer te zetten: `narcissen krokussen bloemkrans lentebak tulpenkisten bloesemkuip bloesemboom`, `pompoenhoop bladerhoop asterpol heide`, `sneeuwpol sneeuwhoop`.
- **Herfst** heeft laag, warm licht: de zon staat lager, de schaduw is langer en de zonkant van alles is geler. Dat gaat vanzelf.
- **De zomer verandert nooit**: alles hangt aan `Jaar.nu != ""`. Verander je iets in `kern/`, bak dan een paar plekken met `BAK_UIT` en vergelijk.

**Een kind moet het in een oogopslag zien.** Kijk op het vel of de lente niet op de zomer lijkt: heeft je plek weinig bomen, geef haar dan een groot ding dat erbij hoort (bloembakken aan de kraam, een
bloesemboom, kisten vol tulpen). Wit op wit is de valkuil van de winter: leg op lichte steen of een ding met veel kleine stukjes minder sneeuw (`dun`, `bedekt`).

Wat er bij jouw plek anders moet staat in `plekken/<id>/jaargetijden.gd` (mag ontbreken; niets eruit is verplicht). Sleutels onder `alle`, `herfst`, `winter` en `lente`:

| sleutel | wat |
|---|---|
| `uit` | ids van dingen die er dan niet zijn (vlinders, een kikker). Hun plaat, schaduw en spiegelbeeld blijven leeg, en ze komen in `spel/jaargetijden/uit.json` |
| `grond` | `{"eigen/plein": "steen"}`: gras grasdiep pad akker steen hout zand water; in de verte: verte kruin (bos van dichtbij) schemer (bos met licht erachter) wilg velden bollen (tulpenveld in de lente) dorpje; dooi (altijd sneeuw, met plekken gras in herfst en lente); "" = blijft zo. `"steen:0.3"` = maar 0,3 onder de sneeuw |
| `stof` | `{"hooi/stoppel": "gras/wei"}`: een andere textuur op die plek |
| `bomen`, `bloei` | modellen waarvan het groen een boom is (vlammend in de herfst, bloesem in de lente; ander groen, zoals sla, blijft rustig); `{"toren": "roze"}`: roze, wit of geen bloesem |
| `model` | `{"tulpen": ["sneeuwpol", {"hoog": 5}]}`: een ander model op die plek, met andere instellingen; `["", {}]` = niets. Het moet in de rechthoek van het oude passen: `let op` zegt het als het niet past |
| `kaal`, `laat` | modellen zonder sneeuw; modellen die helemaal blijven zoals ze zijn. `*` achteraan mag |
| `spaar`, `vrucht`, `wissel` | kleuren waar geen sneeuw op komt (een kraai); vruchtkleuren die buiten de herfst blad worden; `{model: [[van, naar]]}` met kleuren of hele rijen uit het palet |
| `dak`, `dun`, `bedekt` | hoeveel van een schuin dak bloot blijft (0,40); alleen vlekken sneeuw op een model, op zoveel van de bovenkant (`{"loco": 0.5}`), zonder randje en pegels; hoeveel van steen, hout of zand bedekt is (rond 0,5) |
| `vast` | modellen die in een grapje zelf bewegen of van kleur verschieten en hun sneeuw toch moeten houden (een schildpad die opstaat, een kas) |
| `wak`, `ijs` | `[[x, z, straal]]`: hier blijft het water open; een kleur die door het ijs schemert |
| `strooi`, `blad`, `extra` | andere stempels (`{"klaproos": ["blad_rood"]}`); hoeveel blad er ligt (1,0); hoeveel bloemen en paddenstoelen er vanzelf bij komen (1,0) |
| `gelijk` | true: dit jaargetijde is precies de gewone plek |

`static func erbij(plek, jaar)` draait na `bouw()`. Met `const Model := preload("res://kern/jaarmodel.gd")` zet je er iets bij: `Model.neer(plek, "bladerhoop", px, py, {"maat": 0.8})` op een pixel,
`Model.bed(plek, ["narcis"], px, py, rx, rz, aantal)` een bed bloemen, `Model.rook(plek, x, z, y)`, `Model.ganzen(plek, px, py)`. Het komt in de achtergrond, dus een dier loopt er altijd voorlangs: zet het
naast de loopvloer. Staat het erop, dan zegt `let op` waar.

**Uitkomst:** `spel/jaargetijden/<jaargetijde>/<plek>/{achter,voor,dingen,avond}.png`, alleen wat van de zomer verschilt. Zelfde maten, zelfde namen en dezelfde rechthoeken: `plek.json` en `dingen.json` van de zomer
blijven gelden. `index.json` zegt welke plaatjes er zijn, `zomer.json` op welke zomer ze passen. Ook `kaart/kaart.png` staat erbij. De titel (dal, heuvel, dingen, nacht, film) ligt apart, in `spel/jaargetijden/titel/<jaargetijde>/`: dat zit in het eerste pakket, want het beginscherm wisselt meteen van jaargetijde. **Bak je een plek opnieuw, bak
dan ook `bak.sh jaar <id>`**: anders kloppen de rechthoeken niet meer. `keur.sh jaar <id>` geeft dan een fout.

## Wat er in een latere aflevering bij komt (`erbij/` tot `erbij6/`)

```bash
./erbij.sh markt station         # bakt die plekken (30 s), maakt de atlassen, keurt met keur.mjs, en maakt tmp/keur/aflevering2/<plek>.png (met wie er dan zijn) en <plek>-vel.png
ERBIJ_SNEL=ja ./erbij.sh markt   # alleen de herfst, zonder blad-masker: om snel te kijken
./erbij.sh masker alles          # waar blad zit, voor de kleur van de herfst: na elke `bak.sh jaar <plek>` opnieuw
```

De plek zelf blijft zoals ze is. In `erbij/<plek>.gd` staat wat erbij komt; boven in `erbij/_bouw.gd` staat hoe. De platen gaan naar `spel/beeld/dal.png` (blijft; ook `dal_herfst`, `dal_winter`,
`dal_lente`, zelfde rechthoeken) en `spel/beeld/afl2.png` (alleen herfst). `erbij/erbij.json` is de uitkomst in het formaat van `dal.json` en `wereld.erbij`. Een ander beeld van iets dat al op de plek
staat (een lege stokkenbak, een wagon die 6 pixels terug staat) is een `beeldje()` of `verschoven()` in de plek zelf. Schaduw zit doorschijnend in de plaat; waar iets wegging ligt een `lapje_<plek>`.

Zo ook `erbij3.sh` tot `erbij6.sh`, elk met een eigen map, een vel dat blijft (`dal3` .. `dal6`, vier jaargetijden) en een vel voor nu (`afl3` .. `afl6`); hun `_bouw.gd` bouwt voort op `erbij/_bouw.gd` en
zegt wat er anders is. De uitkomst staat in `erbij3/erbij3.json`, `erbij4/erbij.json`, `erbij5/erbij5.json` en `erbij6/erbij.json`. Een kijkvel toont ook wat uit eerdere afleveringen blijft staan, en
aflevering 6 krast in borden van aflevering 2 tot 5: verander je iets in een, draai dan ook de latere (`alles` duurt een paar minuten per aflevering). `erbij3.sh sneeuw alles` bakt de sneeuw binnen,
`erbij5.sh bloesem alles` waar bloesem zit. **Aflevering 4** speelt op eigen plekken: `erbij4/` doet alleen nog de sterrenwacht en de wagon, en wat er na dat verhaal blijft (het bord in de haven, het kopje op de markt,
het lege bed van de draak). In `erbij4/markt.gd` en `ruine.gd` staan verder modellen die `markt_zaal` en `ruine_toneel` gebruiken. **Aflevering 5** net zo: `erbij5/` doet het moeras (de krul onder de muts, de muts op de wilg,
het blad van Komma) en de wagon (`bedzegel`: je bed met de postzegel, ook in `busbuik`), en wat er op de markt en in de moestuin blijft; `prent/blad`, `prent/stuk` en `prent/heel` in `afl5` zijn de tekening en de steen groot in beeld.

**Aflevering 6** ook: `erbij6/` doet de tunnel, het hol, jouw wagon in de ochtend erna (`bed_twee`: je bed met twee krasjes), wat er op de gewone markt blijft, en op de viersprong en bij de beek de vracht van wie
daar staat (`_vracht.gd`: een ding `vracht` met zeven beelden, elk met zijn `als`). De vijf letters van zijn naam zitten elk nog in het hout van hun bord: `tas/afl6.gd`, `bordstuk()` en `letterstuk()`; die gebruiken het
plankje in het hol, de bladzij Letters en de la (`lettertegel_S` .. `lettertegel_r` in `stenen`).

## Een dier maken

Een nieuw dier is twee bestanden, en verder raak je niets aan: er is geen lijst. Zeven tekenaars kunnen dus naast elkaar werken.

```bash
cd gereedschap/kunst/kern/dieren
cp _sjabloon.gd <id>.gd; cp _sjabloon_portret.gd <id>_portret.gd
../../keur.sh dier <id>        # bakt dier en portret (rond 10 s) en maakt tmp/keur/dier-<id>.png: bekijk dat vel echt
```

`bak.sh dier <id>` en `bak.sh portret <id>` bakken een van de twee, naar `spel/beeld/dieren/<id>.png + .json` en `spel/beeld/portretten/<id>.png + .json`.
Het spel vindt het dier op zijn id (`"plaat": "<id>"`, `"portret": "<id>"`) en laadt het vel pas als hij in beeld komt.

- **Het lijf** (`<id>.gd`): `gegevens()` = kleuren, looptempo, ogen, kleding, eigen grapje; `model()` bouwt het lijf op het raster van de hond: x van staart naar
  neus (0 tot 29), y omhoog, z opzij (hart 7,5), voetpunt (13, 0, 7,5). Bouwstenen: `ell` (bol), `bx` (blok), `staaf`, `blad` (oor, vleugel), `hals`, `poten`,
  `verf`. Alles staat uitgelegd boven in `kern/dier.gd`. Tel `hx` en `hy` op bij alles van de kop, dan kijkt, hapt en praat hij vanzelf.
- **Houdingen** (23, plus je grapje): `rust knipper kijk zit slaaptA/B blijA/B sip schrikA/B juichA/B praatA/B wijs wuifA/B loopA/M/B hap1/2`. Wat ze doen staat in
  `p`: `oor staart mond oog stap zweef poot steiger hop zit lig adem` (zie `POSE` in `gasten.gd`). Een viervoeter hoeft alleen naar `oor` en `staart` te kijken; `poten()`,
  zitten, liggen en steigeren gaan vanzelf. Staat hij rechtop, zet dan `"staat": "twee"` en teken `zit`, `lig`, `adem`, `stap`, `zweef`, `poot` en `steiger` zelf:
  kijk hoe `kern/gasten_kangoeroe.gd` dat doet (`bot()` rekent uit waar heup, borst en kop zitten).
- **Rond dier**: wordt je dier in voxels een doos met treden, laat het dan erven van `kern/dier_rond.gd` in plaats van `kern/dier.gd`. Je bouwt het lijf uit gladde
  vormen (`_bol _staf _blad _bus`, kleurvlekken met `_kleur`) die per pixel getekend worden, met hetzelfde licht en dezelfde rand. Draai de kop een beetje naar de kijker
  (`_stelsel(..., draai)` rond 0,35), dan zie je beide ogen. Voorbeelden: `dieren/beer.gd`, `dieren/olifant.gd`, `dieren/wasbeer.gd`. `groot` zet de maat; ogen blijven even groot.
- **Een eigen grapje**: twee houdingen `<naam>A` en `<naam>B` in `"eigen"`. Het spel speelt ze met `doe("<naam>")`.
- **Kleding**: stukken uit `gasten_kostuum.gd` in `"kleding"` (hoeden, sjaals, brillen, jasjes; komen ook op het portret), geplaatst met `ankers()`. Iets heel
  eigens (krulspelden, een schild) teken je in `model()` of `erbij()`, en nog eens in het portret.
- **Kleine dingen** (neus, horloge, breipennen) worden in voxels een vlek. Zet in `model()` een `merk("naam", z, y)` en teken ze in `pixels()`: ze gaan mee met elke
  houding. Ze komen boven op alles, dus kies een plek waar niets voor zit. `merk("bek", ...)` en `merk("rug", ...)` komen als `anker` in de `.json`.
- **Portret** (`<id>_portret.gd`): 88 x 97, van voren. `maten()` = waar ogen, mond, hoed en hals zitten, `kop(m)` tekent oren, kop, `_ogen(m)`, snuit, neus,
  `_mond(m)`; `voor(m)` wat over de hoed hangt. De zeven gevoelens, praten en knipperen komen vanzelf; laat de oren meedoen met `oor`. Voor een snavel of slurf: kijk
  naar `_snavel` en `_vogel` in `kern/portret.gd`, en maak zelf `_mond` en `_poot`.
- **Maat**: een dier is ongeveer 50 x 47 px in rust, rechtop hoogstens 70 hoog. Groot of klein maak je door het model groter of kleiner te bouwen, niet met een schaal.
- **Kijk op het vel**: is hij in een oogopslag een ander dier dan zijn buren; zie je de ogen in elke houding; komen de voeten op dezelfde hoogte als die van de vos;
  is hij van achteren ook herkenbaar; past het portret bij het lijf? `LET OP` in de uitvoer noemt gelijke beeldjes en voeten naast het voetpunt.
- `"plek"` in `gegevens()` kiest de plek op het vel. Namen met een `_` ervoor (het sjabloon) komen niet in het spel maar in `tmp/kunst/beeld/`.

## Een van de zes verbeteren (hond, poes, konijn, gans, vos, muis)

Elk heeft een eigen bestand, `kern/gast/<dier>.gd`: kleuren, lijf, kop, oren, staart en wat er met zijn kleren gebeurt. Raak alleen dat bestand aan, dan
kunnen zes tekenaars tegelijk werken: een fout in `vos.gd` houdt de poes niet op.

```bash
cd gereedschap/kunst
./keur.sh dier hond                          # rond 10 s, het spel blijft zoals het is. Bekijk in tmp/keur/:
                                             #   dier-hond.png         portretten (het voorbeeld), alle houdingen op telefoonmaat en op 1x
                                             #   dier-hond-3x-1.png    alle houdingen in vier richtingen op 3x (en -2, -3)
                                             #   dier-hond-rollen.png  twaalf platen van elke rol, in kostuum
./keur.sh dier hond schrikA sip              # alleen deze houdingen (5 s)
./keur.sh dier hond@postbode                 # een rol, alle houdingen
./bak.sh dieren                              # als het goed is: naar het spel (rond 8 minuten)
```

- **Het portret is het voorbeeld**: zelfde oren, snuit, tekening en kleuren. Portretten zelf niet veranderen. Zelfde maat (hond 50 x 48 px) en zelfde licht.
- **Standen** (`p.stand`): `vier`, `zit` (ook wijzen en zwaaien), `op` (juichen) en `lig` (opgerold). `D.lijf()` bouwt het lijf in die stand; `STAND` zegt waar de
  kop dan zit, `HOUDING` wat er bij dit dier anders is dan bij de rest. Tel bij alles van de kop `hx` en `hy` op (`D.hx(p)`, `D.hy(p)`).
- **Van achteren** (`p.achter`) staat de kop dichterbij en lager (`"achter"` in `STAND`), anders wordt de nek een lamanek. Daar kun je ook iets tekenen wat je alleen van
  achteren ziet.
- **Oren** hebben vijf standen: `rust perk vooruit hang schrik`; slapend (`lig`) liggen ze weer anders. Je moet ze in elke houding en van twee kanten zien.
- **Kleine dingen** (snorharen, strepen, een neus): `D.merk(v, "neus", y, z)` in `maak()` en `static func pixels(p, C, pak)`. Eigen ogen: `const OGEN`.
- **Een hoed, das of tas die niet past**: `static func kleed(stuk, v, p, a, o, y0) -> bool` maakt hem zelf (zie `muis.gd`); baard, vlek of snor: `trek()`.
- **Delen**: geef voxels van kop, poten en staart hun naam met `D.deel(v, vanaf, "kop")`: een jas kleurt die niet en de kop leunt in zijn geheel mee.
- Tussen kop en lijf, en waar een poot of staart voor het lijf langs gaat, komt na het bakken vanzelf een zacht lijntje (`plooi` in `kern/gast/_deel.gd`).
- `kern/gast/_deel.gd` en `kern/gasten.gd` zijn van iedereen: verander daar niets terwijl anderen aan hun dier werken.

## Uitkomst (voor wie het spel bouwt)

`spel/plekken/<id>/`: `achter.png`, soms `voor.png` en `avond.png`, `dingen.png` + `.json`, `plek.json`; `spel/plekken/index.json`
somt ze op. Laden gaat met `spel/kern/platen.gd`. Naast de afspraken staat er in `plek.json`:

- `blok`: `[x0, z0, x1, z1]` van wat op de loopvloer staat; laat dieren eromheen lopen (3 voxels ruimte).
- `avond`: `tint` en `lichtjes` `[px, py, straal]`, met een kleur `"#rrggbb"` erachter als het licht niet gewoon geel is. Het spel kleurt alles wat los
  staat met dezelfde som als hier (`spel/schermen/wereld/avond.gdshader` = `_avondkleur` in `kern/plekbouw.gd`; verander ze samen). Een eigen
  avondplaat is dus alleen nodig als er 's avonds iets anders te zien is, zoals licht achter de raampjes.
- een ding met `avond`: die plaat is al avondkleurig; teken haar 's avonds zonder tint in plaats van `beeld[0]`. Op de andere beeldjes neemt het spel
  uit die plaat over wat hetzelfde bleef. Is `avond` gelijk aan `beeld[0]`, dan geeft het ding zelf licht en blijven alle beeldjes helder.
- een grapje met `ding` en `vlak`: `vlak` is het tikvlak, `ding` wat er beweegt. `{"terug": true}` zet alles terug na `schuif` of `weg`.

Wie er rondloopt staat in `kern/gasten_rollen.gd`. Dieren worden getekend op het raster van `kern/gasten.gd` (hond 66 x 62 px) en daarna door
`kern/gasten_maat.gd` opnieuw opgebouwd op `MAAT`, dus een pixel van een dier is even groot als een van het decor. Voetpunt, `anker` en
`loop` in de `.json` van het dier rekenen mee; portretten niet. Andere maat? Verander `MAAT`, draai `bak.sh dieren`, en kijk naar de ogen: die
zijn in pixels getekend in `kern/gasten_oog.gd`. Een eigen beestje even klein maken: `Maat.bouw(voxels, Maat.om_nul())`, zie de eend van de vijver.
De kangoeroe (`kern/gast/kangoeroe_rond.gd`, gladde vormen; `kern/gasten_kangoeroe.gd` is zijn oude lijf van voxels) staat rechtop en is met zijn oren of koksmuts ongeveer 70 px hoog: laat boven zijn staplek ruimte. Hij draagt
dingen in zijn voorpootjes (`anker` "bek"), en heeft een eigen grapje: `buidelA buidelM buidelB buidelM` achter elkaar haalt een koekje uit de buidel en stopt
het terug. Bakker Bol heeft een deegroller en een lepel in de buidel (kostuumstuk `gerei`).
Kleine bewoners (kikker, krab, slak, eekhoorn, vlinder ...) staan klaar in `kern/gasten_beestjes.gd`; bovenin staat hoe je er een neerzet.

Een nieuw gedeeld onderdeel (dieren, portretten, gemeen) is een bestand `onderdelen/<naam>.gd` met `static func bak(uit: String)`;
`bak.sh <naam>` zet wat het in `uit` schrijft in `spel/beeld/`. `Teken.atlas` en `Teken.bewaar` maken het vel. Schrijf in
geen enkel script naar `res://`: dan storen processen elkaar.
