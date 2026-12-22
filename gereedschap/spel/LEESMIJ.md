# Het spel bouwen, testen en spelen

Nodig: Godot 4.7.2 met de webexport-sjablonen, Node, Python 3, en Playwright met Chromium (zet `PLAYWRIGHT_PAD` als het niet op
de standaardplek staat). De eerste export haalt het model van het oor op (40 MB).

    gereedschap/spel/test.sh                 # alle proeven, ongeveer een minuut; `test.sh lezen` = alleen test_lezen.gd
    gereedschap/spel/export.sh debug         # -> tmp/spel/debug: om te spelen en te testen, meldt fouten in de console
    gereedschap/spel/export.sh               # -> tmp/spel/gewoon: voor het kind, zwijgt over fouten
    node gereedschap/spel/serveer.js         # http://localhost:8655/
    node gereedschap/spel/speel.js --vraag "verhaal=proef" --doe "speel; verder; ding:eend; tot blad=lezen; lees; stil; lees 3"
    gereedschap/spel/verhaal.sh --streng     # keurt de verhalen; noemt ook wat er aan plekken en platen nog mist

Speel na elke wijziging zelf en **bekijk de foto's** (`tmp/spel/fotos/`; `vel.py` zet ze naast elkaar). Groene proeven zeggen niet
dat een kind erdoorheen komt. Alle stappen en opties staan boven in `speel.js`. Handig:

    --doe 'open lezen {"zinnen":["Ik zie een vis."]}'    een scherm of blad los bekijken, zonder verhaal
    --toestel tabblad                                    dezelfde telefoon met de adresbalk erbij (360 x 660)
    --oor echt --wav opname.wav   --oor geen   --geenmic   --rem 1100000   --opslag stand.json

    --vraag "zaad=5&lot=dader:knol,meel:ruil"            een vaste loting (in een debug-export, of met `proef=1` erbij); `stand().verhaal` zegt waar het verhaal is

Op de pagina zelf (ook voor een kind of een telefoon): `?meet=1` toont laadtijden, beeldtijd, rekentijd van het oor en geheugen in een
hoek, `?scherp=2` tekent met minder pixels, `?oor=geen` is alles met tikken.

**De automatische speler** speelt een hele aflevering uit, met tikken en het nep-oor, en vergelijkt na elke zet de vlaggen en de tas met het
puzzelscript. Alle opties staan boven in elk script; `--mac` rekent op de MacBook (echte grafische kaart), `--gl gpu` op de kaart van deze pc.

    node gereedschap/spel/speler.js --map tmp/x/web --uit tmp/x/speler --runs alles --weinig      # 13 runs: elke dader, tikken, doof, storen ...
    node gereedschap/spel/speler.js --map tmp/x/web --uit tmp/x/ronde --echt --mooi               # een ronde op gewone snelheid, met nette foto's
    node gereedschap/spel/speler.js ... --oor echt --stemmen MAP     # het echte oor, met opnames van de kindzinnen in de microfoon
    node gereedschap/spel/meet.js --map tmp/x/web                    # laadtijd, plekwissels, beeldtijd en geheugen naast de grenzen
    node gereedschap/spel/versie.js --map tmp/x/web                  # een nieuwe versie, met een lijn die wegvalt, en zonder internet

`test.sh` en `export.sh` draaien `verhaal.sh` zelf: die bakt `spel/verhaal/index.json` en keurt elke aflevering (`toets_e4.mjs`,
`toets_inhoud.mjs`, `toets_puzzels.js`; dat laatste kost anderhalve minuut, maar alleen als het verhaal veranderde). Verandert er iets aan
de zetten, maak dan `spel/tests/paden/` opnieuw met `paden.mjs`. `test.sh <filter>` slaat het keuren over; een debug-export gaat door als het verhaal niet goed is.

Werk je met meer agents tegelijk: geef export een eigen map en speel daaruit (`export.sh debug tmp/x/web`, `speel.js --map tmp/x/web
--uit tmp/x/fotos`). Import en export wachten vanzelf op elkaar.

## Hoe het in elkaar zit

| waar | wat |
|---|---|
| `spel/hoofd.gd` | `Hoofd.nu.ga(naam, gegevens)`, `await Hoofd.nu.vraag(blad, gegevens)`, terugknop, stand voor speel.js |
| `spel/kern/` | autoloads `Brug`, `Staat`, `Geluid`, `Oor`; verder `Scherm` (basis), `LeesRegels` (alle drempels), `Platen` (beeld), `Aflevering` (de gegevens van een verhaal bevragen), `Verhaal` (de regie) |
| `spel/ui/` | `Stijl` (kleuren, letters, thema), `PixelVak`, `Ballon`, `LeesZin` (woorden die mee kleuren) |
| `spel/schermen/gesprek/`, `lezen/`, `leesding/` | praten, een zin kiezen door te lezen, een bord voorlezen. Alle drie draaien op `lezen/ronde.gd` (luisteren, hulp, vergeven); de gegevens staan boven in elk bestand |
| `spel/schermen/<naam>/` | een scherm of blad per map. Een nieuwe map is genoeg, er is geen lijst |
| `spel/verhaal/<id>/` | een aflevering: `aflevering.json` en `stemmen/`; geen code. `proef/` is een proefje van een minuut |
| `spel/kern/stemmen.gd` | haalt na de start de delen `stemmen-<id>-<deel>.pck.gz` op, het eerst wat het kind nodig heeft (export.sh maakt ze); tot dan, en als dat mislukt, is er alleen tekst |
| `spel/schermen/titel/beeld`, `einde/beeld` | eigen beeld van titel en slotfeest: `gereedschap/kunst/titel/bak.sh` |
| `spel/web/` | de pagina: `shell.html`, `brug.js`, `toestel.js` (terugknop, scherm aan, de draaikaart, en een staande kolom op tablet en laptop), `waker.js` en `sw.js` (koppen, offline, versie) |
| `spel/letters/` | Leesletter (Andika, ingekort met `letters.py`) en Nunito, met hun licenties |

- **Maten:** 1 eenheid = 1 css-pixel op 360 breed. Alles moet passen op 360 x 640. Een kunstpixel is 4/3 eenheid (`PixelVak.PX`).
- **Een knop** krijgt een `name`; zo heet hij ook in speel.js. Andere tikvlakken geef je in `vlakken()`, eigen toestand in `stand()`.
- **Platen:** nieuwe png's krijgen vanzelf `fix_alpha_border=false` (project.godot); dat scheelde 2,3 MB en is bij harde pixels niet nodig.
- **Godot in de browser** is een eigen, kleine bouw zonder 3D, physics, deeltjes, RegEx en meer (`gereedschap/godot/LEESMIJ.md`). Gebruik je een klasse die er
  niet in zit, dan stopt de export en zegt welke. Fouten in functies ziet alleen een debug-export die je speelt.
- **Dieren:** elk dier in een pak heeft een eigen vel (`beeld/dieren/hond@speler.png`, `beeld/portretten/...`), geladen als het in beeld komt. Vraag ze
  met `Platen.dier()` en `Platen.portret()`; `Platen.vergeet_dieren()` ruimt op bij elke andere plek.
- **Browsers:** Chromium, Firefox en WebKit (Safari) doen het alle drie. Playwright hangt aan Firefox een debugger, en dan rekent het oor daar 5 keer te traag: meet snelheid in
  een gewone Firefox. `speler.js --browser firefox` speelt er een heel verhaal in; `knopproef.js` toetst de knop "volledig scherm" op zes maten.
- **Online zetten** eindigt met `online.js`: die probeert de echte site als een kind dat er voor het eerst komt. Alleen `ONLINE GOED` telt; proeven
  op deze pc zien niet wat het publiceren met de bestanden doet.
- **Een nieuwe versie** haalt `sw.js` eerst helemaal binnen, ook de grote bestanden. Pas daarna gaat ze in, bij het openen; tot dan speelt het kind de oude.
- **Geluid:** leg `spel/geluid/<naam>.ogg`, `spel/geluid/sfeer/<naam>.ogg` of `spel/verhaal/<id>/stemmen/<zin_id>.ogg` neer; meer hoeft niet.
- **Een plaatje bij een zin:** een zin in `aflevering.json` mag een vijfde veld hebben, een plaat uit `beeld/gemeen` (`"bewijs/afdruk_knol"`, `"tas/zwengel"`).
  In een gesprek staat die groot op een kaartje in plaats van het dier; in het tekstvak van het maatje staat hij klein naast de tekst.
- **Het feest:** een gesprek met `"licht": true` legt geen schaduw over de wereld; het gevolg `["beeld", "hoeden"|"kaas"|"vlieger"]` laat zien wat het kind riep (`ui/roepbeeld.gd`).
- **Een zin veranderen:** geef hem een nieuw id, anders spreekt de oude opname de oude tekst. Tot de stemmenmaker geweest is staat er dan alleen tekst.
- **Het oor** staat in `oor/` (zie `oor/LEESMIJ.md`); export.sh zet het met `oor/zet-klaar.sh` in `oor/` naast het spel. Wanneer een beurt om is
  (3 s stil, 1 s als de zin af is) staat in `oor/beurt.js`; de regels van de ronde staan in `lezen/ronde.gd`. Bestanden boven 0,4 MB bewaart het oor zelf.
- **Valkuilen:** `await` in een scherm: het kan intussen weg zijn. JSON-getallen zijn floats. Een autoload ken je niet in
  `run_tests.gd` zelf. Dingen in de wereld hebben een hoge `z_index`; bladen liggen daarom in een eigen laag.
