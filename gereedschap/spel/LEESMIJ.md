# Het spel bouwen, testen en spelen

Nodig: Godot 4.7.2 met de webexport-sjablonen, Node, Python 3, en Playwright met Chromium. Wat bij jouw machines hoort (waar Playwright staat, namen van
andere machines) staat niet in de code maar in `~/.config/leesspel.env`; welke regels er mogen staan zegt `gereedschap/instellingen.sh`. De eerste export haalt het model van het oor op (40 MB).

    gereedschap/spel/test.sh                 # alle proeven, drie tot zes minuten, elk bestand in een eigen Godot naast elkaar; `test.sh lezen` = alleen test_lezen.gd
    gereedschap/spel/export.sh debug         # -> tmp/spel/debug: om te spelen en te testen, meldt fouten in de console
    gereedschap/spel/export.sh               # -> tmp/spel/gewoon: voor het kind, zwijgt over fouten; alleen afleveringen die af zijn
    gereedschap/spel/export.sh alles         # -> tmp/spel/alles: dezelfde, met wat nog niet af is erbij (?proef=1&verhaal=proef2)
    node gereedschap/spel/serveer.js         # http://localhost:8655/
    node gereedschap/spel/speel.js --vraag "verhaal=proef" --doe "speel; verder; ding:eend; tot blad=lezen; lees; stil; lees 3"
    gereedschap/spel/verhaal.sh --streng     # keurt de verhalen; noemt ook wat er aan plekken en platen nog mist
    gereedschap/spel/uitgave.sh tmp/spel/gewoon      # voor een uitgave: alle controles naast elkaar, een regel per controle, binnen tien minuten; UITGAVE GOED of UITGAVE FOUT
    gereedschap/spel/zet-online.sh tmp/spel/gewoon   # zet hem op de site, met een verse voorpagina (voorpagina.mjs), en probeert de echte site

Speel na elke wijziging zelf en **bekijk de foto's** (`tmp/spel/fotos/`; `vel.py` zet ze naast elkaar). Groene proeven zeggen niet
dat een kind erdoorheen komt. Alle stappen en opties staan boven in `speel.js`. Handig:

    --doe 'open lezen {"zinnen":["Ik zie een vis."]}'    een scherm of blad los bekijken, zonder verhaal
    --toestel ipadliggend                                een tablet op zijn kant: het boek. Ook ipadair, androidliggend, chromebook, en laptop en pc (met een echte muis, zonder aanraakscherm)
    --doe 'draai; wacht 400; foto anders; draai'         het toestel een kwartslag draaien, en weer terug; `vrij` = alles uitpraten tot je kunt lopen
    --toestel tabblad                                    dezelfde telefoon met de adresbalk erbij (360 x 660); een maat mag ook: 768x1024 of 412x732@2.625
    --oor echt --wav opname.wav   --oor geen   --geenmic   --rem 1100000   --opslag stand.json
    --doe 'begin hond'                                   van de titel tot de eerste zin op de markt: de film overslaan, de naam lezen
    --doe 'beurt; mee 1; lees 2'                         Verder tikken tot het kind aan de beurt is; het leest de ballon hardop mee, en dan zin 2
    --doe 'woord0_3'                                     een tik op een woord: het wordt gespeld (woord0_<nr> = in de ballon, woord<kaartje>_<nr> = op een kaartje); `houd woord0_3` doet hetzelfde
    --vraag 'mic=ja|nee|stil'                            het nep-oor vraagt om de microfoon: hij mag, mag niet (het wachtblad), of niemand antwoordt
    --vraag 'traag=30000'                                het nep-oor laadt zo lang: het speelplekje, en de ronde die wacht

    --vraag "zaad=5&lot=dader:knol,meel:ruil"            een vaste loting (in een debug-export, of met `proef=1` erbij); `stand().verhaal` zegt waar het verhaal is

Op de pagina zelf (ook voor een kind of een telefoon): `?meet=1` toont laadtijden, beeldtijd, rekentijd van het oor en geheugen in een
hoek, `?scherp=2` tekent met minder pixels, `?oor=geen` doet alsof er geen oor is: dan wacht het verhaal. In een debug-export zet `?tikken=1` spelen door te tikken weer aan (`Oor.tikken_mag`); `--oor geen` doet dat erbij.

**Elk scherm op elke maat**, ook de speelvormen: `maten.js --map tmp/x/web --uit tmp/x/maten --maten telefoons,tablets` (of `liggend`, of `390x844,768x1024`, en `--alleen wereld,gesprek`). Heeft deze pc het druk, dan laat de grafische
kaart los en meldt hij dat; op de andere machine: `ver.sh doe bash -c 'gereedschap/spel/export.sh debug tmp/x/web && node gereedschap/spel/maten.js --map tmp/x/web --uit tmp/terug/maten'`.

**Is er rechtop echt niets veranderd?** `maten.js --vraag 'bevroren=1&rust=1'` (niets beweegt vanzelf, en wie dobbelt gooit steeds hetzelfde) twee keer met de export van eerst en een keer met die van nu, en dan `gelijk.py eerst eerst2 nu --vel tmp/x/anders`: hij vergelijkt punt voor punt, en slaat over wat ook tussen de twee van eerst al anders is
(wolken, een staart). Elke foto met een verschil krijgt een regel en een plaatje.

**De automatische speler** speelt een hele aflevering uit; hij tikt in de wereld en leest de zinnen voor met het nep-oor, en vergelijkt na elke zet de vlaggen en de tas met het
puzzelscript. Alle opties staan boven in elk script; `--mac` rekent op de MacBook (echte grafische kaart), `--gl gpu` op de kaart van deze pc.

    node gereedschap/spel/speler.js --map tmp/x/web --uit tmp/x/speler --runs alles --weinig      # elke dader, geenmic (het verhaal moet blijven wachten), doof, storen (herladen, app weg, terug: het gaat verder en het scherm blijft niet leeg) ... Met de schakelaar aan: `--runs tikken`, alleen met een debug-export
    node gereedschap/spel/speler.js --map tmp/x/web --uit tmp/x/ronde --echt --mooi               # een ronde op gewone snelheid, met nette foto's
    node gereedschap/spel/speler.js ... --runs liggend,laptop,draaien --weinig                    # een iPad op zijn kant, een laptop met een muis, en vier keer draaien midden in het spel (rondlopen, ballon, voorlezen, spelletje)
    node gereedschap/spel/speler.js ... --verhaal proef2 --runs alles --weinig                   # een latere aflevering: 19 runs, met omweg, speelweg, leeg, vol en opnieuw erbij
    node gereedschap/spel/speler.js ... --seizoen aflevering1,proef2 --weinig                    # achter elkaar in een browser; kijkt of het dal alles onthoudt
    node gereedschap/spel/speler.js --url https://... --verhaal aflevering2 --runs loting1        # op de echte site; het verhaal haalt hij daar ook op (--map hoeft niet)
    node gereedschap/spel/speler.js ... --oor echt --stemmen MAP     # het echte oor, met opnames van de kindzinnen in de microfoon; --ballonnen MAP: leest ook de ballonnen hardop
    node gereedschap/spel/bezoek.js --map tmp/x/web --mbit 10 --cpu 4 --stemmen MAP     # een eerste bezoek: hoe lang tot het spel er staat, en wordt de eerste zin voorgelezen?
    node gereedschap/spel/meet.js --map tmp/x/web                    # laadtijd, plekwissels, beeldtijd en geheugen naast de grenzen; `--verhaal aflevering2` = haar plekken. Een gewone export meet alleen het laden
    node gereedschap/spel/laadproef.js --map tmp/x/web               # loopt de laadbalk door, ook bij een nieuwe versie, en zijn er intussen letters te vangen (web/letterwind.js)?
    node gereedschap/spel/versie.js --map tmp/x/web                  # een nieuwe versie, met een lijn die wegvalt, en zonder internet; ook met een gewone export
    node gereedschap/spel/overstap.js --oud tmp/x/gh/spel --map tmp/x/web [--verhaal aflevering2]      # een half verhaal uit de uitgave die nu online staat, uitgespeeld in deze
    node gereedschap/spel/bewaarproef.js --map tmp/x/web             # meer spellen, kopieren, weggooien, vol toestel, twee ramen, bestand heen en terug, twee verhalen in een spel; ook --browser firefox|webkit

`test.sh` en `export.sh` draaien `verhaal.sh` zelf: die bakt `spel/verhaal/index.json` en keurt elke aflevering (`toets_e4.mjs`,
`toets_inhoud.mjs`, `toets_puzzels.js`; alle verhalen naast elkaar, dat laatste kost samen anderhalve minuut, maar alleen voor een verhaal dat veranderde). Verandert er iets aan
de zetten, maak dan `spel/tests/paden/` opnieuw met `paden.mjs` (elk verhaal van formaat 2 doet daar vanzelf mee). `test.sh <filter>` slaat het keuren over; een debug-export gaat door als het verhaal niet goed is.

Werk je met meer agents tegelijk: geef export een eigen map en speel daaruit (`export.sh debug tmp/x/web`, `speel.js --map tmp/x/web
--uit tmp/x/fotos`). Import en export wachten vanzelf op elkaar. Is deze pc druk, dan draaien `test.sh` en `export.sh` uit zichzelf op een andere
machine (`ver.sh`; `SPEL_HIER=ja` zet dat uit). Ruim alleen je eigen browsers op: `pkill chrome` breekt ook de spelruns van een ander af.

Meldt WebKit op de titel een keer of zestien `glBlitFramebuffer: Read and write color attachments cannot be the same image`: dat is bekend (de uitgave die online staat doet het ook) en het beeld klopt.

Verwijst een stuk uitleg naar `tmp/plan/...`, `PLAN.md`, `MOTOR.md` of `STAAND.md`: dat zijn bouwplannen, die staan niet in dit project. Wat je nodig hebt om iets te veranderen staat hier, in `SCHRIJVEN.md` en boven in de scripts.

## Hoe het in elkaar zit

| waar | wat |
|---|---|
| `spel/hoofd.gd` | `Hoofd.nu.ga(naam, gegevens)`, `await Hoofd.nu.vraag(blad, gegevens)`, terugknop, stand voor speel.js |
| `spel/kern/` | autoloads `Brug`, `Staat` (het spel dat loopt), `Geluid`, `Oor`; verder `Spellen` (alle spellen op dit toestel), `Scherm` (basis), `LeesRegels` (alle drempels), `Platen` (beeld), `Aflevering` (de gegevens van een verhaal bevragen), `Verhaal` (de regie) |
| `spel/ui/` | `Stijl` (kleuren, letters, thema), `PixelVak`, `Ballon`, `LeesZin` (woorden die mee kleuren) |
| `spel/schermen/gesprek/`, `lezen/`, `leesding/` | praten, een zin kiezen door te lezen, een bord voorlezen. Alle drie draaien op `lezen/ronde.gd` (luisteren, hulp, vergeven); de gegevens staan boven in elk bestand |
| `spel/schermen/lezen/meelezer.gd` | wat het oor van de ballon hoort, en welke woorden dan nog iets over een kaartje zeggen |
| `spel/schermen/luister/` | "Mag ik luisteren als jij voorleest?": een knop, want de browser geeft de microfoon alleen na een tik. `Verhaal.speel()` legt het neer zolang hij nog niet mocht (`Oor.moet_vragen()`); `mic_gevraagd` = hij mocht hier al. Zonder microfoon is dit ook het wachtblad: het verhaal gaat pas verder als hij het doet |
| `spel/schermen/intro/` | de film van het begin (`film.gd`, 30 s, vijf beelden), het speelplekje zolang het oor laadt (`plekje.gd`), de tas met Komma (`tas.gd`) en de paardenbloemen (`bloemen.gd`). Alles hangt aan het dal van de titel (`titel/dal.gd`); `intro.gd` zet de zinnen en knoppen eromheen |
| `spel/schermen/<naam>/` | een scherm of blad per map. Een nieuwe map is genoeg, er is geen lijst; alleen een speelvorm heeft een regel in `pakketten.json` |
| `spel/verhaal/<id>/` | een aflevering: `aflevering.json`, `stemmen/<zin-id>.ogg` (de gewone stem) en `stemmen/woord/`; geen code. `proef/` is een proefje van een minuut |
| `spel/pakketten.json` | wat niet in het eerste pakket (`index.pck`) zit, en welke pakketten een aflevering nodig heeft. De enige lijst; zie "Pakketten" |
| `spel/kern/oefening.gd` | de losse spelletjes: welke er zijn, wat het kind ervan onthoudt (`Staat.boek["geoefend"]`), en de zinnen daarover bij Voor grote mensen |
| `spel/kern/pakket.gd` | haalt pakketten op en opent ze: `await Pakket.zorg(["p-dal"])`. Ook de losse woorden (als een verhaal begint), de dierentaal (`taal`, na de start) en de kleren van een dier (in een latere aflevering meteen, `Kleren.alvast`: dan krijg je je muts ook zonder internet) |
| `spel/kern/stemmen.gd` | haalt de opnames van de gewone stem, alleen als die keuze aan staat; zie "Gewone stem" |
| `spel/schermen/titel/` | het beginscherm: `titel.gd` (welk verhaal, wat een tik doet, de vakjes), `strook.gd` (tekent de kaartjes, het tabblad en de grote knop), `naambord.gd` (de naam in de lucht), `dal.gd` (Klaverdal). Zie "Het beginscherm" |
| `spel/schermen/ophalen/` | Komma die de tas inpakt zolang een verhaal binnenkomt (na 4 s met de knop `terug`). `Hoofd.start(id, "nieuw" of "verder")` haalt, zet het lopende verhaal aan de kant en begint |
| `spel/schermen/titel/beeld`, `intro/beeld`, `einde/beeld`, en het plaatje in `spel/web/shell.html` | eigen beeld van titel, film, slotfeest en wachtvel, alles van `gereedschap/kunst/titel/bak.sh` (5 s) |
| `spel/web/` | de pagina: `shell.html`, `brug.js`, `bewaar.js` (de opslag van de browser, twee ramen, bestanden), `toestel.js` (terugknop, scherm aan, de draaikaart, het boek op een liggend scherm), `waker.js` en `sw.js` (koppen, offline, versie) |
| `spel/letters/` | Leesletter (Andika, ingekort met `letters.py`) en Nunito, met hun licenties |

- **Aflevering 2 en verder** hebben `formaat` 2 (`tmp/plan/seizoen/MOTOR.md` 3); schrijf ze in de verhaaltaal (`SCHRIJVEN.md`). `verhaal/proef2/` gebruikt elke mogelijkheid een keer en is te
  spelen met `?verhaal=proef2`. Een aflevering is af met `"af": true` in haar json (`af: ja` in de verhaaltaal): dan pas staat ze tussen de verhalen, en gaan zij en haar pakketten mee in de gewone export. Boven in `kern/aflevering.gd` staat wat er te vragen valt. Een nieuw gevolg of een nieuwe voorwaarde komt in `aflevering.gd` (`klopt`, `voer_uit`), `toets_inhoud.mjs`, `toets_puzzels.js`, `schrijf.mjs` en `proef2`; `toets_proef.mjs` keurt de toetsen.
- **Het dal** is wat over afleveringen heen blijft: `Dal.waarde("kleur")`, `Dal.zet()`, `{wagon}` in een zin. De lijst staat in `verhaal/dal.json`, nergens anders. Opnieuw spelen schrijft eerst in een klad (`Staat.verhaal["dal"]`). `toets_seizoen.mjs --tabel` laat zien waar elke keuze terugkomt.
- **Jaar, licht en kleur van een plek** (`wereld.zet_tijd`, uit `wereld.tijd` in de aflevering): `jaar`, `weer` (ook `grijs`, `sneeuw_stil`, `post`), `licht` (`dag avond nacht`) en `kleur` van blad en bloesem
  (`dof goud rood roze`). De kleur is een masker, `jaargetijden/blad/<plek>/{achter,voor,dingen}.png` (voor de lente `blad_lente/`), en een rij kleuren in `wereld/avondlicht.gd`; het rekenwerk staat in `avond.gdshader`. Het
  masker van de kaart: `kaartblad.py`, na elke nieuwe herfstkaart. `licht: nacht` geeft sterren en een lampje (`zet_lampje`); het sterrenbeeld van het kind tekent `ui/sterrenbeeld.gd`.
- **Groep 5** (eigenaar, 23 december 2026: het spel groeit mee; aflevering 4 begin, 5 midden, 6 eind groep 5). Het verhaal zegt zelf zijn niveau (`"niveau": "M5"`; niets = E4), en `Verhaal` zet het in `Stijl.niveau` zolang het
  loopt. Alles wat daaraan hangt staat achter `Stijl.niveau != "E4"`, zodat aflevering 1 tot en met 3 blijven zoals ze zijn: de lettermaten (`Stijl.MATEN`, op een telefoon; vraag ze met `maat_kind()` en `maat_dier()`, nooit met `MAAT_DIER`), een gesprek dat niet past
  krimpt tot 20 (`gesprek._pas_letters`), een brief of bord met tot acht regels ligt op een paar bladen die elk een eigen beurt zijn (`BLADEREN`, `_verdeel` en `_blader` in `leesding.gd`), en wie midden in een lange zin nadenkt krijgt 5 tot 7 tellen (`_denktijd` in
  `ronde.gd`). De keuring kent de niveaus in `GRENZEN` (`toets_e4.mjs`); daar horen de getallen bij `REGELS` in `tests/test_inhoud.gd` en `Stijl.MATEN` bij: verander ze samen. Bekijken: `maten.js --alleen groep5`, of `?niveau=E5` in het adres van een debug-export: dan
  speelt elk verhaal met de letters van dat niveau. Wat verhalen delen (`dal.json`, `vast`, `plek.json`, de losse spelletjes) blijft E4.
- **Welke plekken er in een verhaal zijn** (formaat 2) zeggen `wereld.plekken` en `uitstapjes`: een pijl naar een andere plek is er dan niet (`Aflevering.pijlen()`, `Platen.zet_mee`), op een weg na die in `dicht` staat
  (daar hangt een bord). Een oude plek met een ander thema is een eigen plek met een eigen id (`markt_kamer`); zijn tweede stand is een jaargetijde (aflevering 3: `winter`), of gewoon het licht: `nacht` = avond.png, `dag` = achter.png, met een `als` in plek.json bij wat er maar in een van de twee is (aflevering 4: `molen_deken`, `sporenveld`). Kan een plek verdwijnen, dan staat er `"weg": true`
  in zijn regel van `dicht` (`Aflevering.verdwenen()`): geen pijl, en hij ligt niet op de kaart. Met `"zolang": voorwaarde` in zo'n regel staat de pijl er alleen als die klopt (`Aflevering.geen_pijl()`: het gat in de donkere tunnel). Hoe `thuis`, `dicht`, `verhuisd` en de kaart van een verhaal werken: `SCHRIJVEN.md`, "De kaart"; hoe je die kaart maakt:
  `gereedschap/kunst/LEESMIJ.md`. In het spel: `schermen/kaart/kaart.gd`, en `_verhuis()` en `_zet_ergens()` in `kern/aflevering.gd`. `erbij.<plek>.alleen` = [{"id" of "blok", "als"}]: iets uit `plek.json` dat er maar
  even is. `gesprek gast_<figuur>`: wat iemand zegt op een plek waar hij niet woont maar met het verhaal mee naartoe liep. `wereld.vlok` = {"als": vlag, "beeld": "jouwvlokje_{vlok.1#}_{vlok.2#}"}: zolang dat klopt is bij het weer `sneeuw` een deel van de vlokken die van het kind (beeld/dal3).
- **Iets erbij op een plek** is gegevens (`erbij`): zelfde velden als `plek.json`, plus `atlas`, `als`, `van`, een eigen `blok`, `vlak` (tikvlak zonder schaduw), `loop` ([x, z]: waar je ervoor gaat staan, als het hoog zit of achter iets), bij een grapje `mond` ([x, y, breed, hoog]: waar wie er praat zit, daar hangt de ballon bij; de pad in de deur van de pot) en `ster` ([x, y]: het sterrenbeeld in een raam). Een `als` wordt bekeken
  bij het binnenkomen. Moet iets onder je neus komen of gaan: een toestand met beeld `""` (het is er niet), of `toon`. Een nieuw beeldje voor een oud ding mag in `beeld/dal` of `beeld/afl<nr>` staan; `<naam>@avond` is zijn avondplaat. Wat na een aflevering
  blijft staat twee keer: bij die aflevering zelf (`json wereld erbij` in het script, met haar vlag) en in `verhaal/dal.json` onder `erbij`, zonder vlag en met `van` (en `tot`). Is een ding dat er al was er voortaan anders bij (de hoorn staat recht), dan
  hoort dat in `dal.json` onder `toestanden`: `{"ding", "beeld", "lus", "als", "van", "tot"}`; wat een aflevering er zelf over zegt gaat voor.
- **Speelt het verhaal iets voor** (langer dan 0,9 s geen blad open), dan zijn het boekje, de kaart en de pijlen zolang weg (`paneel.wijk`, `wereld.wijk`), en loopt je dier het beeld niet uit.
- **Bewoners:** `wereld.draag("bol", "pet")` (platen in `beeld/dal_dracht`, gemaakt door `dracht.py`, dat ook elke kop opmeet: draai het na een nieuw dier; of een plaat `dracht/<stuk>` in `gemeen`), `await wereld.opdracht("bol", "spring", klein)`,
  `dier.zet_droom("droom_sok")`, `await wereld.toon("kar", stappen)`, en het wolkje van een gesprekje (`zet_gesprekje`, signaal `gesprekje_getikt`, vlak `praatje:<id>`). Alles staat in `wereld.gd` onder "voor de regie".
- **Een speelvorm** (een spelletje midden in een verhaal) is een map `schermen/<vorm>/` met een script `extends Speelvorm` (`kern/speelvorm.gd`, daar staat hoe) en `regels.gd` ernaast, en een regel in `pakketten.json` (zie "Code van een speelvorm"); `schermen/proefspel/` is het voorbeeld. De
  vorm geeft met `zet()` zelf de volgende stap van zijn oplossing: daarmee spelen `test_speelvorm.gd` en `speler.js` elk spel uit elke aflevering uit, zonder de vorm te kennen. Praten en lezen gaat via `strook` (`ui/spelstrook.gd`).
  Speelt hij IN de wereld (`dekt = false`: `slapers`, `koor`, `stenen`), gebruik dan alleen het blok "voor een speelvorm die hier speelt" van `wereld.gd` (`toneel() ding() op_scherm() zicht() beef() van_dichtbij() tik_zomaar()` ...); pijlen, omhoog schuiven
  en wie er praat doet de basis. Een proef `extends VormProef` (`tests/vormproef.gd`) opent een spel in zijn echte verhaal op zijn echte plek. In de browser: `speel.js --oor geen --doe 'aflevering aflevering4 hond@markt; doe [["speel","kring_flap_bank"]]; vorm 2 foto'`.
  Een vorm meldt met `vondsten()` wat er in het plakboek komt (`slee/wak`, plaat `wak` in `beeld/plakboek_slee`), en met `af(uit, dal, draagt)` wat iemand ophoudt.
- **De slapers** (`schermen/slapers/`, aflevering 4): waar een slaper naartoe gaat staat in `bed`: een staplek, `{"uitgang": id}`, `{"bult": ding}` (hij springt of kruipt erin en het ding krijgt beeld `<ding>_bult`; stond hij er als `<ding>_leunt`, dan is dat zolang weg) of `{"zakt": staplek, "gat": ding, "tikt": ding, "zeg": [Z]}` (het kleintje). `weg` haalt ook bewoners van `woont` even uit beeld. Jij en Komma staan op `kijk` en `kijk_maatje` (of op `"kijk": [a, b]` in het spel) en gaan opzij als er een slaper achter hen komt te staan. Waar een muts zit per dier en houding: `MUTS` in `wereld/dracht.gd`. Houdt een vorm een dier vast (`vast(true)`), dan blijft de houding van `toon()` staan tot `vast(false)`. In het stuk mag een kaartje `"duikt": true` hebben: het maatje springt dan in jouw tas voor het de laatste ballon zegt.
- **De losse spelletjes** (het blad `spelletjes`, vanaf de titel en met de speelkist bij de wagon). Een speelvorm met een `los.json` in zijn map staat er vanzelf op; er is geen lijst. `kern/oefening.gd` weet welke er zijn, haalt hun pakket
  (`p-spelletjes`: alle zes samen, beeld en code, op de achtergrond na de dierentaal), geeft een vorm mee wat dit kind al deed (`ging`, `keer`, `letters`, `zaad`) en onthoudt wat er lukt (`vondsten()`: `mutsen/4x7/zelf`, `letters/r/hoofd`). In een verhaal
  staat in `spelen` alleen wat anders is dan in los.json (`"begin": []` = niets zeggen); het kruisje brengt het kind terug bij hetzelfde kaartje. Hints gaan in elk spel hetzelfde: `bij_hint(nr)` laat op het toneel zien waar hij over gaat, `nieuwe_opgave()` begint weer vooraan. Een hint mag niet bedekken wat hij aanwijst: met `hint_los = true` staat hij in een ballon op het toneel (`leg_los()` zegt waar), en het kind kan gewoon doorgaan. `zeg_los(zin)` is zo'n los woord zonder hint. De eerste keer uit geeft een cadeau (`schermen/cadeau`). Een aflevering heeft er hoogstens twee, nooit in een doel, hint of puzzel:
  `toets_spelletjes.mjs` kijkt daarnaar. `tests/test_spelletjes.gd` rekent van elk spel tweehonderd zaden na en speelt het drie ronden uit op telefoon en tablet; `speler.js --runs spelletjes` speelt ze midden in een verhaal, de andere runs lopen eraan voorbij.
- **Een letter of getal laten schrijven:** `ui/tekenvlak.gd` (`vraag("r", "over"|"stip"|"hoofd")`, `vraag_getal(2, 42, "Hoeveel?")`, `await klaar`, `await spring(vak)`), het oordeel in `kern/schrijver.gd`, de pennenstreken in `kern/letters.json`. Een vorm die ook goed is, is daar een regel onder `anders`.
  Begin met `hoofd`, een leeg plekje: waait het spoor weg, dan komt er vanzelf meer te staan. Een getal leest het vlak pas als het kind Klaar tikt; hoe lang het nadenkt en welk cijfer het eerst schrijft maakt niets uit. Een cijfer in spiegelschrift klapt om (`omgedraaid`).
  Draai je aan het oordeel, meet dan met `tests/kinderhand.gd` (nagemaakte kinderhanden; `test_schrijver.gd` houdt 97 % goed en hoogstens 3 % fout vast). Voelen en als voorbeeld: `speel.js --doe 'ga letterproef {"letters":"rtoe","stijl":"nacht"}'`.
- **Per woord en per regel:** `LeesRonde` heeft de signalen `woord(zin, nr, gehoord)` en `regel(nr)`; met `per_woord` kleurt een tik het volgende woord. Leesbladen kunnen meer (`laag`, `donker`, `rug`, `steen`, `leeg`, `per_regel`): boven in `leesding.gd`.
- **Het plakboek:** `["foto", 1]` maakt een foto van het toneel (`Bladzij.neem`, een tweede camera; in een proef zonder scherm is er geen foto), in `Staat.map()` + `plak/`. De zinnen staan in `dal.json`. Te zien in het slot (`schermen/uit`), op het tabje `jaar` van het Aan het slot vult de foto de breedte; past hij dan niet in de hoogte (een klein scherm, een tablet), dan staat hij een slag kleiner en heel in beeld, met een wit randje (`Bladzij.schermbreed`, `los`).
  boekje (`boekje/jaar.gd`) en in `schermen/vorige`. `schermen/blijft` vraagt na opnieuw spelen welke bladzij blijft, `schermen/rust` is het gevolg `["rust"]`.
- **Slapers, staart en beestjes:** `slaapt` bij wie ergens woont (`droom_brood`: waar hij van droomt, uit beeld/slaap); `houding` = hoe hij daar zit of ligt, en een staplek `[x, z, kijkt, y, d]` ligt hoger dan de vloer (het bed: wie daar binnenkomt wordt er wakker). `["staart", "blad_{kleur#}"]` hangt plaat `staart/blad_roze` (beeld/gemeen) aan de vlieger. Staan `beeld/plakboek_beestjes` en `beeld/plakboek_platen` er, dan krijgt het
  plakboek vanzelf een bladzij met beestjes, en een overgeslagen aflevering haar getekende plaat.
- **"En nu ..."** (schermen/vorige) laat `verhaal/<id>/nu.png` zien als die er is: 200 x 150 kunstpixels van waar het verhaal begint (aflevering 2: `nu_beeld.py`, na een nieuwe `erbij.sh`; aflevering 3, 4 en 5: `nu_beeld3.py`, `nu_beeld4.py` en `nu_beeld5.py`, ook voor hun plaatje in `kies` en de vaste foto in het plakboek). Anders het plaatje uit `beeld/kies` (`kies_beeld.py`), vergroot. Op de voorpagina staan de grote (`beeld/kies_groot`).
- **Aflevering 6** heeft `nu_beeld6.py`: `nu.png`, zijn plaatje in `kies`, en de vaste foto van het feest (jij, Komma en Stoer staan daar niet op, die tekent `ui/bladzij.gd`). Draai hem na een nieuwe `plekken/vliegers` of `plekken/molen_feest`, en dan `kies_beeld.py` en `bak.sh plakboek_platen`.
- **De kleerkast** gaat open met `["blad", "kleerkast"]` (de spiegel), en met de knop `kast` onder de kaart: die staat er even als het kind iets kreeg, of op zijn eigen dier tikt. Een plaat `"kleed/slaapmuts"` bij een zin laat het stuk groot zien; na `["kleed", ...]` gaat dat vanzelf.
- **Het beginscherm** (`schermen/titel/`): een kaartje per verhaal uit `Hoofd.verhalen()`; wordt er een af, dan staat het er vanzelf. Wat zo'n verhaal nodig heeft: `"af": true`, zijn jaargetijde (de lijst `JAAR` boven in `verhaal.sh`, dat
  zet `jaar` en `nacht` in `verhaal/index.json`), en zijn foto in vijf maten in `beeld/kies_groot` (`<id>/32`, `40`, `48`, `56`, `72`; `gereedschap/kunst/bak.sh kies_groot`). Kiezen (`kies(id)`) verandert alleen beeld; pas de grote knop roept `Hoofd.start()`. De maten staan in
  `strook.gd`, `fotomaat()`: vijf of zes verhalen op een telefoon, of een laag scherm, krijgen kleinere foto's. Alles is getekend in kunstpixels, met doorzichtige knoppen erover: `afl_<id>` (kiezen), `foto` (het gekozen kaartje), `speel`, `verder` of `nogeens` (de grote knop), `opnieuw`, `mijn_dier`.
  In `stand()`: `gekozen`, `verhalen` ({id: `""` nieuw, `bezig`, `uit`, `wolk` = nog op te halen, `geen` = en er is geen internet}) en `vakje`. Een ander jaargetijde is een nieuw `DalBeeld`; het oude ligt er nog even als plaatje overheen (`_Vorig`).
  De titelplaten van herfst, winter en lente liggen in `jaargetijden/titel/<jaar>/`, buiten de pakketten van het jaargetijde; die van aflevering 6 in `nazomer/` (alleen voor de titel: `gereedschap/kunst/titel/bak.sh nazomer`). De naam wijkt voor de knoppen in de hoeken en de vlieger, op een tablet ook voor de wieken en het licht van de vuurtoren (`_leg_naam`, `Naambord.past`). In `titel/<jaar>/nacht.png` zit geen maan: `dal.gd` hangt haar onder de naam, of laat haar weg als daar geen plaats is.
  De kop die over een kaartje kijkt (`kop/<dier>` in `kies_groot`) komt nergens voor Komma of jou op de heuvel; `test_kies.gd` gaat elke maat, elk dier en elk verhaal langs. Verander je `BOVEN_TAB`, `HOGER` of een kop, draai die dan.
- **Meer verhalen naast elkaar:** `Staat.wissel(id)` zet het lopende verhaal in `Staat.map()` + `verhaal_<id>.json` en haalt het andere terug. Wat over verhalen heen blijft staat in `Staat.boek`.
- **Maten:** 1 eenheid = 1 css-pixel op 360 breed. Alles moet passen op 360 x 640. Een kunstpixel is 4/3 eenheid (`PixelVak.PX`).
  Een telefoon is 360 eenheden breed (376 als de balken van de browser erbij staan), een staande tablet 480, 540 of 600, en altijd minstens 640 hoog (`leesSchil.leg` in `web/shell.html`, met een tabel in
  `tmp/plan/STAAND.md`). Zet dus nooit een vaste 360 neer. In elk scherm: `ruim()` = een tablet, `vel(312.0)` = zo breed wordt iets dat op een telefoon 312 is, `heel(1.5)` = de grootste vergroting waarbij
  kunstpixels hele schermpixels blijven. Op een tablet vult het toneel van de wereld het scherm en ligt de tas over de onderrand; `op_scherm()`, `zicht()` en `til()` rekenen daar al mee, dus een speelvorm hoeft niets te doen.
  Bekijk elk nieuw scherm met `maten.js`, op een telefoon en op een tablet, rechtop en liggend.
- **Liggend is het spel een opengeslagen boek** (`Hoofd.boek`): 640 of 720 eenheden hoog, `Hoofd.links` = de plaat (3 bij 4, 480 of 540 breed), `Hoofd.rechts` = de bladzij waar het kind leest (356 tot 456 breed, dus nooit
  `ruim()`), en wat over is, is tafel (`ui/boek.gd` tekent die, de kaft en het papier). `leesSchil.boek` in `web/shell.html` en `Hoofd._leg_boek()` rekenen met dezelfde grens: 1,25 keer zo breed als hoog. Rechtop is `boek` false en zijn de twee leeg.
  Een scherm kiest zijn bladzij met `func bladzij() -> String`: `links` (de wereld en elke speelvorm: wat er gebeurt), `rechts` (wat het kind leest en doet), `midden`, of `heel` (dan legt het zich zelf op de twee, zoals de titel). Zonder antwoord ligt een
  blad rechts als het scherm eronder links of heel is, en staat al het andere als een losse bladzij in het midden. Het krijgt die bladzij als zijn hele `size`: wie met `size` rekent en niet met 360 hoeft verder niets te doen.
  Moet er iets anders dan rechtop, zet dat dan achter `if Hoofd.boek`: rechtop verandert er geen pixel (`gelijk.py`). Wie op de andere bladzij iets tekent of zoekt rekent met `wereld.in_beeld()` en trekt zijn eigen `global_position` eraf
  (`gesprek._hang_ballon`: een stem uit een gat hangt links bij dat gat; `leesding._plaats`: bij `rug` ligt links hoe jullie daar zitten). Een tik naast een blad komt binnen in `naast(e)`; bij een gesprek is dat verder.
  Draaien kan op elk moment: `resized` komt dan vanzelf, en anders het sein `Hoofd.nu.gedraaid` (1024 x 768 en 768 x 1024 geven links precies dezelfde maat, dus dan komt `resized` niet). Een speelvorm: `gedraaid()`, `maak_raam()` en `bladzij_rechts()` in
  `kern/speelvorm.gd`; `SpelStrook.leg_neer()` en `Paneel.leg_neer()` leggen de strook en de tas rechts.
  `tests/test_liggend.gd` gaat elk scherm langs; in een proef draait `await draai(Vector2i(852, 640))` het toestel. In de browser: de stap `draai` van `speel.js`, `maten.js --maten liggend`, en `speler.js --runs draaien`.
- **Een knop** krijgt een `name`; zo heet hij ook in speel.js. Andere tikvlakken geef je in `vlakken()` of zet je in de groep `tikbaar`, eigen toestand in `stand()`.
- **De weg van een nieuw verhaal** staat in `Verhaal.speel()`: het blad `luister` (alleen als de microfoon nog niet mocht), `kiesdier`, het scherm `intro` (de film), het blad `lezen` met de naam van het
  verhaal, en dan de markt. `Staat.verhaal["intro"]` is pas waar als die naam gelezen is; wie eerder weggaat ziet de film nog eens.
- **Een ronde begint vanzelf** (`lezen/ronde.gd`), en altijd met voorlezen. Fase `slaapt` = het oor laadt nog. De knop "Ik lees voor" is er alleen nog als de app weg was, na lang zwijgen, en als de
  browser de microfoon niet zonder tik opent (na 3 s). Een tik op een kaartje kiest niets (`wijs_aan`).
- **Een tik op een woord spelt het** (`lezen/voorzeg.gd`; eigenaar, 23 december 2026). `Voorzeg.bij(doek, zin, nr)` zet het groot boven de zin, speelt `letter/h`, `letter/e`, `letter/t` en dan
  `woord/het` (`Geluid.stem`, uit de map van de aflevering of die van aflevering 1; een é of de komma in "foto's" heeft een eigen naam zodra die is ingesproken, en `heel_woord()` houdt "zo'n" en "zon" uit elkaar; is er geen opname, dan zegt het toestel het), en ruimt zichzelf op. Er is er hoogstens een: `Voorzeg.nu`. `LeesRonde.help()` doet
  het oor eromheen dicht en weer open; een ronde die begint terwijl er gespeld wordt wacht tot het uit is. Nieuwe tekst voor het kind? Gebruik een `LeesZin` met `woord_op()`, dan kan dit daar ook. `stand().voorzeg` zegt wat er klinkt.
- **Spelen door te tikken is uit** (eigenaar, 23 december 2026). De enige schakelaar is `Oor.tikken_mag` (`kern/oor.gd`). Uit: laadt het oor nog, dan blijft de ronde in fase `slaapt`; kan er niet geluisterd worden, dan gaat ze in
  fase `wacht`, met de reden in `waarom` (`doof` = de microfoon mag niet, doet niets of het oor laadt niet; `bezet` = alleen nu), en legt het gesprek het wachtblad neer (`gesprek._wachtblad`, blad `luister` met `nee`). Dat gaat pas weg
  als het oor het weer doet; daar weglopen is weglopen uit het gesprek of het spelletje. Het blad roept om de zes tellen `Oor.probeer_zacht()`: `brug.js` opent de microfoon dan alleen als de browser er niets over hoeft te vragen, en
  meldt het ook als iemand hem bij het slotje aanzet. Komt er uit een open microfoon precies niets (`Oor.mic_nee` = `stil`), dan telt hij pas weer als er geluid is. Twee keer niet verstaan met meer kaartjes: `_gok()`. Klaar telt alleen na
  een stem (`STEM`). Aan (in een proef `tikken_mag = true` voor `hoofd()`, in een debug-export `?tikken=1`): alles als in uitgave 13, met fase `tikken`, de knop `hoorniet` en `liever_tikken` onderaan `ouder`. Wat er nu hoort te gebeuren
  staat in `test_zondertik.gd`; laat een andere proef gewoon lezen met `lees_zin(ronde, n)`.
- **De ballon leest mee.** Roep bij elke andere tekst in de ballon `ronde.zet_mee(ballon.zin())`. Het oor krijgt hem als laatste zin, met een woord erachter dat niemand zegt; de ronde haalt die rij er
  zelf weer af, en beslist dan ook zelf wanneer het kind klaar is.
- **Wat telt als een poging** staat in `_wat_was_dat()` in `lezen/ronde.gd`: de ballon voorlezen nooit, een kuch of een los woord niet, en verder alles wat lang genoeg klonk om een kaartje te
  zijn. Een keer niet verstaan is een vraag, twee keer is door. Zegt het kind niets, dan luistert het oor een paar minuten door. Een microfoon die een tik wil (`Oor.mic_mis`)
  krijgt de knop "Ik lees voor".
- **Wat een dier zegt staat er meteen helemaal**, en niets gaat vanzelf verder. Losse tekst blijft lang genoeg staan om te lezen: een woord per tel.
- **De film** kijk je na met `film.zet_tijd(s)` in een proef; `Hoofd.rust` slaat hem over. Een zin veranderen: `ZINNEN` in `intro.gd`; reken een woord per seconde en anderhalve tel (`DUUR` in `film.gd`,
  bewaakt door `test_intro.gd`). Tikken op een ding doet iets leuks; alleen de strook met de zin (`door`) gaat verder.
- **De wind** in het dal: `dal.zet_wind(0.0, 5.0)` laat hem in vijf tellen wegzakken; wolken, wieken, was, rook, bootjes, bomen, gras en golfjes doen vanzelf mee. `dal.zet_nacht(1.0, 2.0)` maakt het
  nacht. De wieken eindigen altijd als een kruis, dan steken ze niet door het naambord.
- **Het wachtvel** (`#wacht` in `shell.html`) is css met een plaatje in de pagina zelf, op dezelfde plek en in dezelfde pixels als de titel, zodat het vanzelf overgaat in het spel. Verander je `_leg()` in
  `titel.gd` of de maten in `strook.gd`, pas dan `leesSchil.leg` mee aan (hoeveel verhalen er zijn vult `export.sh` in). Keuren: `node gereedschap/kunst/titel/wachtvel_proef.js` (hoogstens 20 kB, niets van buiten, past op elke maat).
- **Platen:** nieuwe png's krijgen vanzelf `fix_alpha_border=false` (project.godot); dat scheelde 2,3 MB en is bij harde pixels niet nodig.
- **Godot in de browser** is een eigen, kleine bouw zonder 3D, physics, deeltjes, RegEx en meer (`gereedschap/godot/LEESMIJ.md`). Gebruik je een klasse die er
  niet in zit, dan stopt de export en zegt welke. Fouten in functies ziet alleen een debug-export die je speelt.
- **Dieren:** elk dier in een pak heeft een eigen vel (`beeld/dieren/hond@speler.png`, `beeld/portretten/...`), geladen als het in beeld komt. Vraag ze
  met `Platen.dier()` en `Platen.portret()`; `Platen.vergeet_dieren()` ruimt op bij elke andere plek.
- **Browsers:** Chromium, Firefox en WebKit (Safari) doen het alle drie. Playwright hangt aan Firefox een debugger, en dan rekent het oor daar 5 keer te traag: meet snelheid in
  een gewone Firefox. `speler.js --browser firefox` speelt er een heel verhaal in (zonder scherm heeft Firefox geen WebGL2: `SPEEL_ZICHTBAAR=1 xvfb-run -a node ...`); `knopproef.js` toetst de knop "volledig scherm" op zes maten.
- **Geluid:** de automatische speler speelt met het geluid uit. `geluidproef.js` luistert mee aan de uitgang van de browser: microfoon open en dicht, even weg, stilgelegd.
- **Online zetten** eindigt met `online.js`: die probeert de echte site als een kind dat er voor het eerst komt, tot en met het voorlezen van de eerste zin (een computerstem, `proefzin.flac`),
  herladen, en zonder internet. Daarna opent hij elk later verhaal een keer kort (`online.js --verhaal aflevering2`): kiezen, ophalen, de eerste zin, en hij noemt een pakket dat ontbreekt. Alleen `ONLINE GOED` telt, bij elk verhaal; proeven op deze pc zien niet wat het publiceren met de bestanden doet.
- **Pakketten.** Hoort iets pas bij een latere aflevering (een dier, een plek, een vel, geluid), zet het dan in `spel/pakketten.json`; anders maakt het het eerste bezoek groter. `node gereedschap/spel/toets_pakketten.mjs`
  zegt wat een aflevering mist, wat dubbel zit en wat aflevering 1 niet gebruikt; `export.sh` draait hem, maakt `index.pck` kleiner (zie hieronder) en de pakketten erbij, en zegt hoe groot het eerste beeld is (grens 11,2 miljoen bytes door gzip; `meet.js` keurt erop. 24 december 2026, met aflevering 4: 9,66).
  In de editor en in de proeven staat alles er gewoon: speel dus ook de export. Geluid van een pakket: `geluid/geluid_afl2.json` en `taal_afl2.*`, dat vindt `Geluid.erbij()` zelf.
  Dieren zonder pak (`hond`, `vos`) zitten niet in het spel; in een debug-export haalt `ga` of `open` ze op.
- **Code van een speelvorm** zit in een pakket, met een regel onder `vormen` in `pakketten.json`: `"slee": {"pakket": "p-afl3"}`. Dan gaat alles uit `schermen/slee/` daarheen (`los.json` niet: daaruit weet het spel welke losse spelletjes er zijn). Hoort hij bij een
  verhaal, dan is dat `p-afl<nr>`; is hij los te spelen, dan `p-spelletjes`. Zijn vellen (`beeld/slee*.png`) zet je zoals altijd in de lijst van dat pakket; heet er een anders, noem hem dan in `"beeld": ["lijn"]`, dan kijkt de toets of hij erbij zit. **Een nieuwe vorm, of `koor` en `stenen`:**
  die regel is genoeg (die twee staan er al). Er is nog wel iets waar je op moet letten, en `toets_pakketten.mjs` zegt het als het mis is: buiten zijn eigen pakket wijst niets naar zijn code (`preload`, `load`, ook met een half pad als `"res://schermen/slee/%s.gd"`, `extends`), en er zit geen `class_name` in, want die kent de export
  dan niet. Gebruikt de wereld er toch een stuk van, zet dat stuk dan in `schermen/wereld/` (`spul.gd` en `droom.gd` van de slapers, `koorspul.gd` van het koor). Een vorm mag wel lenen uit `p-spelletjes` als dat bij elk verhaal van hem hoort. Andere code blijft in `index.pck`.
  Het spel zelf: `Pakket.van_vorm("slee")`, en `Oefening.haal(vorm)` voor hij opengaat; bij het begin van een verhaal is alles al binnen, en is het er toch niet, dan komt Komma met de tas (`test_vormpakket.gd`).
- **Hoe `index.pck` klein blijft** (`orden.py`, na elke export; het spel merkt er niets van). Scripts gaan als tekst mee (`script_export_mode=0`) en zonder commentaar (`kaal.py`, elke regel houdt zijn nummer): Godots eigen tokens zijn al ingepakt en wogen door gzip het dubbele, 1,15 tegen 0,35 MB; het
  spel start even snel. Platen worden op volle kracht opnieuw ingepakt, zonder verlies en per plaat nagekeken (0,5 MB; vraagt Pillow op de machine die exporteert, anders zegt hij het). Bestanden liggen per soort van klein naar groot. In de pakketten gaat alleen het commentaar eruit: hun platen
  blijven zoals ze waren, want een pakket waar een byte aan verandert haalt elk kind dat het al had opnieuw op.
- **Jaargetijden en wat er bij komt:** `Platen.zet_jaar("winter")` en `Platen.leg_erbij(plek, stuk)`, voor er iets in beeld komt; daarna geven `Platen.plek()`, `beeld()` en `ding()` vanzelf het goede. Een vel in `beeld/` mag een `_winter`-versie hebben.
- **Een eigen script voor de browser:** `besturing.js` start het spel en tikt; `naarVerhaal(spel, "aflevering2")` brengt je van de titel tot in het dal, en `titelKnop(stand, id)` zegt welke knop daar de volgende is. Allebei kennen ze ook het scherm van voor 24 december 2026 (een blad `kies` met een lijst): `overstap.js` begint in de uitgave die nu online staat.
- **In het adres, alleen in een proef:** `?verhaal=proef2` of `?verhaal=aflevering2,aflevering3` (die staan dan tussen de verhalen, ook als ze niet af zijn; Speel begint bij de eerste), `?klaar=aflevering1`, `?dal=kleur:roze,wagon:stille_sok`, `?niveau=M5` (de letters en de wachttijd van groep 5).
- **Een nieuwe versie** haalt `sw.js` eerst helemaal binnen, ook de grote bestanden en elk pakket dat al op het toestel lag. Pas daarna gaat ze in, bij het openen; tot dan speelt het kind de oude.
- **Geluid:** leg `spel/geluid/<naam>.ogg` of `spel/geluid/sfeer/<naam>.ogg` neer; meer hoeft niet.
- **Dierentaal:** `Geluid.stem(zin_id)` laat horen wie die zin zegt, zonder dat er iets te verstaan is; `Geluid.dier(wie, gevoel, woorden)` doet dat bij een tekst zonder id. Hoe een
  figuur klinkt staat in `gereedschap/geluid/taal.py`; een nieuwe zin krijgt vanzelf een geluid. `woord/<woord>` (hulp bij een woord) is wel te verstaan, en gemaakt met `gereedschap/stemmen/`.
- **Gewone stem:** de keuze "Hoe praten de dieren?" in "Voor grote mensen" (instelling `gewone_stem`, van het toestel). Staat hij aan, dan speelt `Geluid.stem(zin_id)` `verhaal/<id>/stemmen/<zin_id>.ogg`; een zin met een
  zelfgekozen naam heeft een opname per waarde (`<zin_id>.<waarde>.ogg`). Is die er niet, of nog niet, dan klinkt dierentaal: een nieuwe zin werkt dus meteen. Een kaartje klinkt als het kind erop tikt, een bord niet.
  `toets_pakketten.mjs` verdeelt de opnames over `stem-<id>-begin`, `-<plek>` en `-onderweg`, en laat weg wat een andere tekst zegt dan het verhaal. `node gereedschap/spel/stemproef.js --map <debug-export>` speelt het na:
  niets van het net bij dierentaal, omzetten midden in een gesprek, zonder internet, en weer opruimen.
- **Een plaatje bij een zin:** een zin in `aflevering.json` mag een vijfde veld hebben, een plaat uit `beeld/gemeen` (`"bewijs/afdruk_knol"`, `"tas/zwengel"`).
  In een gesprek staat die groot op een kaartje in plaats van het dier; in het tekstvak van het maatje staat hij klein naast de tekst.
- **Het feest:** een gesprek met `"licht": true` legt geen schaduw over de wereld; het gevolg `["beeld", "hoeden"|"kaas"|"vlieger"]` laat zien wat het kind riep (`ui/roepbeeld.gd`).
- **Wat zo pas nog voorgespeeld wordt** verandert niet alvast (`_spaar` in `verhaal.gd`): zegt een vlag dat de kikker mee is en staat er `toon boem: emmer in` achter, dan zit hij er tot die sprong nog. Geldt voor de stappen in `SPEELT_VOOR`.
- **Een plek waar niemand loopt:** `"vast": true` in `plek.json` (`gegevens()` van de plek; je bed aan de vliegers in aflevering 6). Iedereen zit er meteen op zijn staplek (`bed`, en `kussen` voor het maatje), ook als hij van een andere plek komt.
- **Weglopen midden in iets moois:** wat er pas te zien is na een stap uit `SPEELT_VOOR` (`verhaal.gd`: `vloei drijft landt valt ...`) blijft tot die stap zoals het was, ook al staat de vlag al. Een knoop met `heel` begint na weglopen weer vooraan. Bij `ga ... even` staat in `Staat.verhaal["terug"]`
  waar het kind hoort te staan: weglopen of herladen brengt het daarheen terug. `tests/test_regie6.gd` speelt dat na.
- **De treinen van Rem op een ander perron:** `"perron": "tijd"` in `in` geeft `beeld/treinen_tijd.png` (`gereedschap/kunst/treinen/achter_tijd.gd`), een wit bord en paarse kettingen.
- **Galm:** `"galm": true` in `plek.json` (`gegevens()` van de plek): elk geluid komt twee keer zachter terug (`Geluid._galm_na`). Een plek kan in `geluid/afl<nr>.py` ook `als=[V, {"sfeer", "los"}]` hebben: zo klinkt hij zolang dat klopt.
- **De wolken van Soes in papier** (`stof: papier`) spelen op de wolk van brieven (`beeld/wolkrand`, pakket `p-afl5`); wat het kind schreef staat in `Staat.verhaal["wolken"]` (`"vis+sok+hoed"`) en hangt daarna in de lucht (`wereld/woordwolkjes.gd`).
- **Een zin die anders is voor wie tikt** (komt alleen in beeld als `Oor.tikken_mag` aan staat): `{"per": "hoe", "tik": [...], "anders": [...]}` in een lijst dierzinnen.
- **Een zin veranderen** kan gewoon. Komt er een nieuw woord bij in een zin die het kind leest, draai dan `gereedschap/stemmen/maak.sh`; tot dan zegt het toestel dat woord.
- **Het oor** staat in `oor/` (zie `oor/LEESMIJ.md`); export.sh zet het met `oor/zet-klaar.sh` in `oor/` naast het spel. Wanneer een beurt om is
  (3 s stil, 1 s als de zin af is, langer als het nadenkt) staat in `oor/beurt.js`; de regels van de ronde staan in `lezen/ronde.gd`. Bestanden boven 0,4 MB bewaart het oor zelf.
- **Bewaren:** elk spel heeft een map, `user://spellen/<id>/`; `Staat.map()` is die van het spel dat loopt. Wat een verhaal bewaart naast `spel.json` (`.json`, `.png`) leg je daar neer met
  `Spellen.schrijf(pad, tekst)` of `schrijf_bytes`: dan gaat het vanzelf mee bij wisselen, kopieren, weggooien en naar een bestand. In de browser is `true` nog geen bewijs: is het toestel vol,
  dan blijkt dat pas na de schrijfbeurt (`Spellen.vol`, of `await Spellen.zeker(id)`). Haal weg wat er dan niet in paste, anders mislukt de grote beurt elke keer weer.
  Verandert het formaat, verhoog dan `Staat.VERSIE`: een spel met een hoger nummer, of met een verhaal dat er niet is, blijft in een oudere versie ongemoeid liggen (`Spellen.hier`).
  De naam en de kopie-vlag staan in `Staat.wie`; `index.json` is alleen een overzicht en mag weg zijn. In de browser staat het spel in een eigen database, `/userfs-leesspel`: `/userfs` is
  van elk Godot-spel op hetzelfde adres, en een ander tabblad met het rekenspel zette daar oude bestanden terug. Speelt daar een raam met een oude versie nog door, dan komt dat er bij de volgende start bij.
- **Een knop die iets weggooit** vraagt het eerst: `NogEens.mag(knop, "weg_ja", "Echt weg? Tik nog eens.")` geeft pas `true` bij een tweede, losse tik.
- **Valkuilen:** `await` in een scherm: het kan intussen weg zijn. JSON-getallen zijn floats. Een autoload ken je niet in
  `run_tests.gd` zelf. Dingen in de wereld hebben een hoge `z_index`; bladen liggen daarom in een eigen laag.
