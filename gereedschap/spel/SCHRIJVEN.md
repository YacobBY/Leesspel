# Schrijven: een aflevering in de verhaaltaal
Een aflevering schrijf je in `spel/verhaal/<id>/<id>.txt`. Het spel leest `aflevering.json` in dezelfde map; die maakt het gereedschap. Nooit de json zelf veranderen. Pas met de regel `af: ja` (bij `titel`) staat de aflevering tussen de verhalen en gaat ze mee in de export voor kinderen; tot dan speel je haar met `?verhaal=<id>` in een debug-export.
```
node gereedschap/spel/schrijf.mjs --keur spel/verhaal/aflevering2/aflevering2.txt   # alleen kijken: fouten, en "let op" (te moeilijke zin, vlag die niemand gebruikt, ding dat er nog niet is)
node gereedschap/spel/schrijf.mjs spel/verhaal/aflevering2/aflevering2.txt          # maakt aflevering.json; is er een fout, dan verandert er niets
node gereedschap/spel/schrijf.mjs --terug <aflevering.json> [uit.txt]               # een json als script; ook handig om aflevering 1 te lezen
```
Daarna `verhaal.sh`: samenhang (`toets_inhoud.mjs`), loopt niemand vast (`toets_puzzels.js`), en wat over afleveringen heen gaat (`toets_seizoen.mjs --tabel`: waar komt elke keuze terug). Een heel klein verhaal waar alles in voorkomt: `spel/verhaal/proef2/proef2.txt`. `schrijf_proef.mjs` beproeft de taal, ook alle voorbeelden hieronder (samen een verhaaltje). **Wie praat er?** Kijk altijd vanuit het kind. Een knop, een kaartje en een antwoord zegt het kind zelf ("Ja, dat mag!", "Ik lees voor", "Hoor je mij?"), nooit het spel ("Ik luister mee"). Praat het spel, dan staat erbij wie: in een ballon, of met de naam ("Komma luistert naar jou."). Zegt een dier dat er iets te horen of te zien is, dan hoort of ziet het kind dat ook: `geluid ...` voor de zin, of de zin in `Geluid.HOOR`.
**Vier regels.** (1) Een blok begint links met een kopregel; wat erbij hoort springt in (spaties). (2) Achter ` | ` op dezelfde regel, of ingesprongen eronder, staan de eigenschappen, met `;` ertussen. (3) `wie gevoel: zin` is een
dierzin (geen gevoel = neutraal), `> zin` een kaartje, `- zin` een regel om te lezen. (4) ` # ` begint commentaar. De volgorde van de blokken maakt niet uit, behalve bij `woont`, `toestand`, `hint`, `start`, `tik` en `met`: de eerste die klopt telt. **Lezen is de enige weg verder.** Het kind kiest een kaartje door het voor te lezen, nooit door erop te tikken (eigenaar, 23 december 2026): schrijf dus "Lees dit kaartje", niet "Tik op de zin". Tikken in de wereld ("Tik op Bol") blijft gewoon. Elk woord dat het kind leest, ook in een ballon, wordt gespeld als het erop tikt: `haa ee tee - het`. Een nieuw woord hoort daarom een opname te krijgen (`gereedschap/stemmen/maak.sh`); tot dan zegt het toestel het.
```verhaal
formaat: 2
motor: 2
id: aflevering9
nummer: 9
titel: De trein is zoek
figuur komma: Komma | dier muis; acc sjaaltje; plaat muis@komma; portret muis@komma; stem komma; toon 1.9; volgt
  aard: Kleine muis met een groot plan.
figuur bol: Bakker Bol | dier kangoeroe; pak bakker; plaat kangoeroe@bakker; portret kangoeroe@bakker; stem bol; toon 0.7
speler hond: de hond | dier hond; vacht hond_bruin; plaat hond@speler
loting meel: takel, ruil
loting plek_pet: markt, station | als lot meel takel
afgeleid trein: weg als niet trein_terug; terug     # de eerste waarde die klopt, voor de varianten met ?
kort klaar_mee: heeft pet en (lot meel ruil of trein_terug)     # een eigen naam voor een lange voorwaarde; staat alleen in het script
```
**Voorwaarde**, achter `als`: een vlag (`trein_terug`), `niet x`, `a en b`, `a of b` (samen: haakjes), `min 2 van (a, b, c)`, `heeft pet`, `lot meel takel`, `was markt`, `altijd`; formaat 2: `dal kleur roze`, `dal kleur` (zelf gekozen), `klaar aflevering1`, `draagt speler pet`, `kleed pet`, `grapjes 5`, `grapje markt/haan`, `lintjes 3`, `hier station`; `draagt bol pan` mag ook: wat een bewoner nu op heeft. Achter een kaartje mag ook `voorop`: dat ligt altijd bovenaan, ook als het al eens gekozen is.
**Gevolg**, met `;` ertussen: `zet vlag`, `wis vlag`, `geef pet`, `neem pet`, `gesprek bol hub`, `lees rijm`, `ga strand feest` (`ga strand speler straks`: jullie zijn er nog niet te zien, want jullie komen zo aangegleden; `meteen`: net zo, zonder rondkijken, en wat er bij aankomst gezegd wordt komt als het gesprek uit is; `even`: een kort beeld van een andere plek; jullie zijn daar niet te zien, en wie dan weggaat staat weer waar hij was), `hint`, `geluid plop`, `grapje markt/haan`, `wacht 300`, `waai 0.3`, `beeld kaas`; formaat 2: `dal kleur roze`, `kleed pet aan` (`kleed deken komma`: hij trekt het aan), `staart blad_{kleur#}`,
`speel lijn`, `blad kleerkast` (ook `plakboek`, `spelletjes`), `toon markt/kar: hop 3, schuif 40 0 700, beeld kar#1 300, geluid plof, wacht 200, terug` (begint het met `mee,` dan wacht niets erop en beweegt het volgende tegelijk; `beef 5`: het hele beeld trilt en iedereen schrikt; `zonder maatje` en `met maatje`: hij is er even niet, want hij zit in het plaatje; `zit speler 97 147 juich 0`: hij rijdt mee op dit ding, met zijn voetpunt op die kunstpixel, in die houding en die kant op, en `zit speler` zet hem weer waar hij stond; `dwarrel`: het ding komt van boven uit beeld neer en landt op de neus van het maatje; `dichtbij 2`: de camera komt bij dit ding, `dichtbij 1` weer terug; `lampje 40`: het geeft vanaf nu licht in de nacht, zo ver; `vloei zee#1 700`: als `beeld`, maar het nieuwe komt door het oude heen (en was het ding er nog niet, dan uit het niets); `val 190 1100`: het dwarrelt van zo hoog naar zijn eigen plaats; `onthul links 1500`: het komt van links tevoorschijn, een draad die uitrolt; `stijgt wolk_los 54 2800 dommel`: het komt los en stijgt zoveel pixels naar dat beeld, met wie erop ligt; `emmer in` of `emmer uit`: een kikker springt in het emmertje van het maatje of eruit, met `in+hik` als er al een in zit; `krijgt komma` en `slikt weger`: er vliegt een kaartje van dat dier of ding hierheen en het blijft liggen, of het gaat erin; `noot l` (`m`, `h`, `plop`): hij zingt een noot, met een belletje; `boog speler overkant 400 16 juich`: met een boog van 16 hoog in 400 ms naar een staplek, of `boog speler 104 247 260 12` naar een punt op het beeld, waar hij blijft tot hij verder gaat; hoogte 0 is een rechte lijn, langs een touw of door het water; `los` erachter = het volgende wacht niet; `op speler` en `bij speler 0 0`: dit ding ligt op zijn kop, of blijft bij zijn poten, waar hij ook heen gaat, tot `terug`; `drijft bed_zakt 7500`: het zweeft in een vloeiende lijn langs zijn eigen beeldjes; `zweeft Stoer 1300`: die letters stijgen uit dit ding op en hangen op een rij in de lucht, en `landt S zak 900` laat er een naar dit ding vliegen (`landt woorden zak 900`: een zwermpje woorden); `valt mol`: wat hij op had valt af, en dit ding is het vanaf nu; `vult`: in een groot moment vult de plaat het hele scherm, met dit ding in het midden; nog eens `vult` bij een ander ding = de camera rijdt daarheen, `dichtbij 1` = klaar), `doe bol blij 800`, `loop bol gast` (staat hij er niet, dan komt hij aanlopen; `loop bol weg`: hij loopt de plek af; `loop bol bakkerij`: die uitgang in; `loop * bakkerij`: iedereen rent die uitgang in, op jou en het maatje na; `loop draak gast deur`: woont hij hier pas sinds net, dan komt hij van staplek `deur`), `opdracht bol spring` (ook `buk buig om zit val rol tol`, `plons`: met een boog in de dichtste plas, en `plons_samen`: iedereen in de grootste; `opdracht * spring`: iedereen die hier staat), `draag bol pet`, `weer regen 2`, `licht poollicht` (tot `tijd` iets anders zegt; ook `dag`, `avond`, `nacht`, en `gloed_1` tot `gloed_4`: het is nacht en de zon komt een trede op), `muziek vanzelf`, `wijsje put` (ook `trein`, `kikker`, `blad`), `foto 1` (`foto 1 lucht`: met het sterrenbeeld erop; `foto 1 samen`: jij en het maatje samen in het midden; `foto 1 markt/sneeuwdier`: dat ding staat er helemaal op; `foto 1 moeras/boem+piep_zit`: allebei, met wat erboven staat), `rust`, en
`als ...` / `anders` met ingesprongen gevolgen. Dierzinnen na een gevolg worden ballonnen op die plaats; onder een regel `kijk` komen ze in het tekstvak.
```verhaal
gesprek bol                                  # met een ander dier: gesprek feest | dier bol; `licht`: geen schaduw over de plek; `opzij`: het dier staat links (rechts op de plek is iets te zien); `zien put, haan`: die dingen blijven boven het vel in beeld en de pijlen zijn weg
  start eens -> hallo
  start -> hub
  met pet -> pet                             # je geeft hem de pet; meer mag: met pet, meel -> knoop
  knoop hallo
    bol sip: Ach en wee, de trein is zoek!
    ? speler hond                            # ? naam waarde: een loting, een afgeleid, speler, hoe (lees of tik) of dal.kleur; noem alle waarden, of anders
      komma: Ruik jij hem ook niet, met die neus?
    ? anders
      komma: Een hele trein. Hoe raak je die kwijt?
    -> hub
  knoop hub
    > Waar zag je de trein het laatst? | als niet trein_terug; eens
      bol: Hier. Of daar. Hij was in elk geval groot.
    > [rijm] Mag ik het bord eens lezen? | lees rijm; zet bord_gezien     # [rijm] = het id van het kaartje, mag weg
      bol blij: Ga je gang! Er staat iets geks op.
    > [kleur] Maak de deur maar roze! | als trein_terug
      bol: Roze? | tas/meel                  # met een plaatje erbij
      als niet dal kleur
        dal kleur roze; kleed pet aan
      anders
        komma: Alweer?
      toon markt/kar: hop 2, geluid plof; foto 1
      -> einde
    > Dag bakker, ik loop nog even rond. | sluit; -> einde                # zonder -> liggen dezelfde kaartjes er weer
  knoop pet | -> hub
    bol blij: Mijn pet! Kom maar gauw op mijn hoofd.
    neem pet; draag bol pet; opdracht bol spring
voorwerp pet: de pet | plaat emmer_leeg; rammelt hier station en niet trein_terug
  komma: Een pet zonder hoofd eronder.       # kijken in de tas
  pak
    komma blij: Een pet! Hij past mij als tent.
lig pet lot plek_pet | als lot meel takel       # op een verstopplek; moet het juist daar, dan eronder: json bij {"markt": "bij_put"}
woont bol markt/gast | gesprek bol      # met `slaapt droom_brood` erbij slaapt hij (muts, belletjes, een droom: een plaat uit beeld/slaap); `houding zit`, `lig` of `slaaptA`: zo zit of ligt hij daar
ding markt/put: de put
  komma: Er zit geen trein in de put. Ik heb gekeken.
  met pet; als niet trein_terug              # de pet op de put gebruiken
    komma: Nee, die pet blijft droog.
  tik als klaar_mee                          # gewoon tikken; klopt er geen, dan de zin hierboven
    speel lijn
toestand markt/vlag vlag_wappert | lus; als trein_terug
leesding rijm bord: Het rijm bij de trein
  voor
    komma: Lees jij? Ik hou de paal vast.
  - Tik op het spoor, een, twee, drie.
    geluid plop; waai 0.3                    # gebeurt als deze regel gelezen is
  na
    komma blij: Hij trilt! Het spoor trilt!
  zet rijm_gelezen
lied
  rijm_gelezen: rijm 1                       # vlag: leesding en regelnummer
hint trein | als niet trein_terug; gebied dorp; dringend     # drie treden, van vaag naar precies; hier mist er een. `; hier <voorwaarde>` erbij: klopt die, dan is trede twee de zin van `vast hier` (het kind staat er al: niet "ga naar ...")
  komma denkt: Bol weet vast meer.
  komma: Tik op Bol en vraag naar de trein.
vast weiger
  komma: Dat past niet. Leuk bedacht, maar nee.
doel trein: Zoek de trein. | klaar trein_terug
spoor bel | als bord_gezien; per meel        # per waarde: plaatje en zin
  takel bewijs/ding_bol: Een bel zonder trein.
  ruil bewijs/ding_bol: Een trein zonder bel.
lintjes markt, station
einde | als trein_terug
  - Einde van dit verhaal.
bladzij                                      # hoort in dal.json; daar komt hij met --dal
  - Mijn deur werd {kleur}.
begin | scherm vorige
  komma: Weet je nog? Ik wel. Ik schreef het op.
aankomst station | als niet trein_terug; eens
  komma schrik: Leeg! Zelfs de rook is weg.
nalezen markt | als trein_terug
  toon markt/kar: hop 2
dracht bol | plek markt; als trein_terug; stuk pet
praatje kaas | plek markt; wie komma, bol; als bord_gezien
  bol: Er zat kaas in mijn buidel.
kleedpraat bol | als draagt speler pet
  bol blij: Die pet ken ik!
spel lijn praatlijn | geeft kleur
  json in
    {"palen": 2, "dieren": ["komma", "bol"], "doet": [{"uit": "goed", "zeg": ["bol blij: Hij hoort ons!"]}], "kaartjes": [{"id": "rijd", "zin": "> Rijd maar een stukje terug!"}]}
  uit goed
    zet trein_terug
beloning | lintjes 6; kleed pet
json wereld
  {"start": {"plek": "markt", "staplek": "speler", "dan": "gesprek bol"}, "plekken": ["markt", "station"], "uitstapjes": [], "wegen": [["markt", "station"]], "tijd": [{"als": "trein_terug en niet bord_gezien", "weer": "mist"}]}
grapje markt/put: Er drijft een blad in de put.
  derde: Dag blad!
```
**Geen kerst, ook niet in de winter** (wens van de eigenaar, 24 december 2026): geen kerstmutsen (rood met wit, een witte rand, een witte bol), geen kerstboom, geen kerstman, en niemand die het erover heeft. Een wintermuts heet een bontmuts of een muts met oorflappen. Sneeuw, een slee en een lange nacht mogen gewoon.

**Een groot moment.** Speelt een knoop iets voor wat niemand mag missen, zet er dan `heel` achter (`knoop zwerm | -> lezen; heel`) en geef het gesprek een `start` die daar weer begint: wie halverwege weggaat ziet hem de volgende keer helemaal. `gesprek slot | bios` (of midden in een gesprek `doek bios` ... `doek tas`): zolang is er geen tas, geen knop en geen pijl, en gaat de grond van de plaat door tot onderin het scherm. Met `dichtbij 2` vult het ding dan het hele scherm; altijd eindigen met `dichtbij 1; doek tas`. `doek nacht` = een nacht met maan en sterren, `doek donker` = wakker, maar je ziet alleen drie lichtjes, `doek wit` = het licht van de zon, `doek dicht` = helemaal donker en jullie slapen door tot het doek opengaat, en daarna `doek gleuf` = een streep licht uit de gleuf op je bed, `doek open` = weg. Achter een dicht doek ziet het kind geen ballon: laat iemand iets zeggen voor het doek dichtgaat, nooit erachter (daar blijft het verhaal hangen). Gaat het verhaal in zo'n moment naar een andere plek, dan vloeit de ene in de andere over. `beeld prent_open` (of `prent_blad`, zonder de steen), `beeld prent_past`, `beeld prent_weg`: het maatje houdt zijn tekening groot op, de steen schuift in de hap; hij blijft liggen terwijl er gepraat en gelezen wordt (`ui/prent.gd`). Achter een dicht doek ziet het kind geen ballon: laat iemand iets zeggen voor het doek dichtgaat, nooit erachter (daar blijft het verhaal hangen). Begint het verhaal in het donker: `"start": {..., "doek": "nacht"}`. **Leesbladen.** Achter `leesding naam` staat de soort: `bord brief steen koek vlag lied korf hoorn pot brief_nat zak maan kijker` (`kijker`: een bord door de koperen ring van een kijker); `rijm4` (vier regels), `steenrij` (drie woorden per regel, elk op zijn steen), `donker` (elk woord een lampje), `rug` (er nadert iemand). Daarachter mag: `laag` (de wereld blijft in beeld), `meteen` (niemand vraagt eerst wat er staat: het kind is meteen aan de beurt, en wie net praatte blijft in beeld; voor een regel van het kind midden in een gesprek), `steen laatste` (het laatste woord op een losse steen), `ijs laatste` (daarna staat er nog een woord, onder ijs: het kind leest het niet), `leeg eerste` (de eerste regel is van het bord gekrast). Bij `rug` met `meteen` staat er niemand groot in beeld: stil lezen. Bij `rug`: `nadert bol`, of `json nadert {"figuur": "bol", "zin": "bol: Ik ben een lamp.", "van": 1, "tot": 3, "stappen": 7}`: de zin bij een tik op hem, en welke van de zeven stappen hij op dit blad doet; een volgend blad gaat verder bij `van` 3. Onder een regel mag `geluid waai weer licht toon doe wijsje`, en `beeld vlokjes`: er sneeuwt iets uit de tas. **Wie praat.** Gevoelens: `blij sip schrik denkt lacht slaap` (`slaap`: praten in je slaap; de ballon heeft een rand van belletjes; wie in de wereld slaapt, of zijn laatste zin met `slaap` zei, houdt zijn ogen dicht zolang een ander praat of het kind leest). In de naam van een figuur mag een keuze zitten: `figuur draak: {draak}`. Een figuur hoeft nergens te wonen om iets te zeggen. Praat er iemand vanuit een ding, geef hem dan `portret haven/laars`: dan staat dat ding in de ballon, en doet hij op die plek mee aan een `praatje`. Zit iemand heel diep, waar je hem niet ziet: `ver hoopje, gaatje` bij de figuur. Dan heeft hij geen portret en geen naam; na even stilte komt er uit dat ding een klein grijs ballonnetje, met een galm. De klikzin van een ding midden in het verhaal: `grapje haven/laars`; het verhaal wacht tot hij gelezen is. **Wat iemand bij zich heeft.** `dracht bol | als ...; stuk pan` zolang het klopt (`glas+pan`: twee dingen); `draag bol pan` tot je weggaat; `draag bol pan wakker` tot de vlag `wakker`, waar hij ook heen gaat. Een spel met `draagt wakker` op de kopregel geeft zo mee wat een slaper overhield.
**Een los spelletje** (`letterbord wolken mutsen stokken treinen race`) hangt achter een kaartje dat niets anders doet: `> [mutsen] Heeft jouw sla het niet koud, Knol? | als niet mutsen_uit; speel mutsen_bed; zet mutsen_uit`, en daarna een kaartje met een spel dat `vrij: ja` is. In `json in` staat alleen wat anders is dan in zijn `los.json`; is er al over gepraat, zet dan `"begin": [], "weer": [], "slot": []`. Hoogstens twee per aflevering, de eigen speelvorm telt mee, en nooit iets wat het verhaal nodig heeft. **In `in` van een spel** staat wat de speelvorm zelf bedenkt (boven in zijn `regels.gd`), op één ding na dat overal werkt: een stuk met `"mits": "voorwaarde"` krijgt de vorm alleen als die klopt op het moment dat het spel begint. Zo ligt er een steen meer in de la: `"la": ["put", {"id": "kar", "mits": "kar_op_spoor"}]`. Wat een vorm meldt met `vondsten()` (`slee/wak`) onthoudt het spel voor een vakje in het plakboek. **Klikgrapjes** (`grapje markt/put: zin`, eronder `derde: zin`): met `als <voorwaarde>` telt die zin alleen dan, anders het gewone grapje; met `uit <voorwaarde>` is er zolang niemand thuis. Met `"verhaal": true` bij een grapje in `erbij` heeft het geen eigen tikvlak en speelt het alleen als het verhaal erom vraagt (de brievenbus die ook een uitgang is). Geef een knoop nooit de naam `zin` of `regels`: zo heten velden. `blad plakboek {"waai": true}` laat de foto's van het jaar voorbij waaien. **Namen in een zin:** `{wagon}`, een deel `{wagon.2}`, en `{kleur#}` voor de waarde zelf in de naam van een plaat. Wat er bestaat staat in `spel/verhaal/dal.json`. Hoogstens een naam per kindzin; elke zin wordt met alle namen gekeurd. **Goed om te weten.** `aankomst *` = de eerste plek waar het klopt; een `aankomst` met alleen een `grapje` erin: dat ding roept iets terwijl het kind gewoon rondloopt, en een tik op dat ding opent meteen wat er onder zijn `tik` staat; `aankomst wagon` met een gesprek dat een vlag zet mag ook in een puzzel (zonder `eens`, met `als`). `woont flap,bol wagon/gast` zonder gesprek: bij elk bezoek een ander, en wie een gesprek `gast_<figuur>` heeft (`gesprek gast_flap`) zegt daarin iets. Een dalwaarde uit een eerdere aflevering mag in een puzzel (`woont ... | als dal baan ballon`), hoogstens twee; wat het kind nu kiest niet. `klaar`, `draagt`, `kleed`, `grapjes`, `lintjes` en `hier` nooit. Alle uitkomsten van een `spel` geven dezelfde vlaggen en spullen. `| echo` achter een kaartje: het dier zegt het laatste woord van die zin terug, en de toets kijkt dat na. **JSON** voor wat zich niet leent: `json <sleutel>` links, of in een blok voor een sleutel van dat blok; tussen de gevolgen `["gevolg", ...]`. Binnen JSON mogen `"als"`, `"dan"`, een dierzin en een kindzin (`"> Dag!"`) gewoon in de verhaaltaal, zoals hierboven. Wat er alleen nu bij staat komt in `json wereld erbij` (`{plek: {weg, dingen, grapjes, staan, uitgangen}}`, over te nemen uit `gereedschap/kunst/erbij*/`); wat er daarna blijft in `dal.json` (LEESMIJ, "Iets erbij op een plek"). Een `als` daarin telt bij het binnenkomen; verandert er iets waar het kind bij staat, laat hem dan weg en schrijf `toestand plek/ding "" | als ...`: met `""` is het er niet. Staat iemand ergens die daar anders als ding te zien is (de draak in zijn toren), geef dat ding dan zijn lege beeld met dezelfde voorwaarde, anders is hij er twee keer. **De kaart** (`json wereld`). Op de kaart en achter de pijlen zijn alleen de plekken van dit verhaal: `plekken` (`uitstapjes` = mag, hoeft niet), met `wegen` ertussen. Voor elke plek waar het kind nog niet was hangt een wolkje; bij wat in `bekend` staat niet. Een regel in `dicht` houdt een weg dicht tot `tenzij` klopt, en `dan` zegt waarom: `{"van": "ruine", "naar": "sneeuwtop", "tenzij": "weg_vrij", "dan": [["zeg", "komma: Daar past geen muis tussen."]]}`. Met `"weg": true` is de plek er zolang helemaal niet: geen pijl, niet op de kaart, en `"dan": []` (wie er nog staat komt er wel uit). `"thuis": "wagon"`: jouw wagon staat als "Thuis" op de kaart, nooit onder een wolkje. Is hij nog dicht, dan zegt de kaart bij een tik de zin uit `dicht`. Zolang staat er het plaatje `<plek>_vol`, op een regel met `"leeg": true` na: dan is hij al leeg, maar kun je er nog niet heen (twee regels voor dezelfde weg mag, de eerste die nog dicht is telt). Had het verhaal andere plekken toen het online kwam? `"verhuisd": {"markt": "markt_kamer", ..., "*": "markt_kamer"}`: elke oude plek en waar die nu is, en bij `*` waar je anders uitkomt. Wie halverwege was gaat daar verder, met zijn tas, zijn vlaggen en evenveel lintjes. Ook een loting die iets ouds aanwijst hoort erin (`"knol": "olifant"`). `overstap.js --verhaal aflevering2` speelt het na. Na een andere plek of weg maakt de tekenaar de kaart opnieuw (`gereedschap/kunst/LEESMIJ.md`: `bak.sh kaarten`). Een verhaal zonder eigen kaart krijgt die van het hele dal.
**Groep 5: `niveau`.** Zet boven in het script, bij `titel`, een regel `niveau: B5` (begin groep 5, aflevering 4), `niveau: M5` (midden, aflevering 5) of `niveau: E5` (eind, aflevering 6). Geen regel = E4, zoals aflevering 1 tot en met 3. De keuring neemt dat niveau, en het spel de letters en de wachttijd die erbij horen. Los proberen: `node gereedschap/spel/toets_e4.mjs --niveau M5 "Zin."` (met `--dier` voor een dier).

| | E4 | B5 | M5 | E5 |
|---|---|---|---|---|
| zin van het kind: hoogstens | 10 woorden, 50 tekens, 2 regels | 11, 62, 3 | 12, 74, 3 | 14, 82, 3 |
| ballon van een dier (alles erin): hoogstens | 12 woorden, 75 tekens, 3 regels | 14, 78, 3 | 17, 96, 4 | 20, 108, 4 |
| ... en elke zin in die ballon | | 13 woorden | 14 | 16 |
| onder in beeld (`kijk`, hint, ding, tas) | | tot 74 tekens | tot 82 | tot 88 |
| kaartje op twee regels | | tot 46 tekens | tot 50 | tot 52 |
| y, x, c als k of s, foto's, paraplu | nooit | een per zin; y, x en een c in het midden liever pas in M5 (let op) | twee per zin | drie per zin |
| cadeau, café, garage, logisch, chef, theater | nooit | nooit | nooit (wel: team, piano, radio, video, oké, station, kampioen, bibliotheek) | een per zin, twee mag |
| woorden van drie lettergrepen of meer | een per zin | twee | twee, drie mag | drie, vier mag |
| langste woord | 12 letters, 4 lettergrepen | 13, 4 | 14, 5 | 15, 6 |
| over het hele verhaal, kind / dieren: letters per woord | tot 4,1 | 3,9 / 3,85 tot 4,22 | 4,1 / 4,0 tot 4,33 | 4,2 / 4,1 tot 4,42 |
| ... lettergrepen per woord | tot 1,32 | 1,25 / 1,22 tot 1,40 | 1,33 / 1,30 tot 1,47 | 1,38 / 1,34 tot 1,52 |
| ... woorden van drie lettergrepen of meer | tot 5,5 % | 3,5 / 3 tot 8 % | 6,5 / 5,5 tot 10 % | 8 / 7 tot 11,5 % |
| ... woorden van een nieuwe soort | | 1 / 0,8 tot 4 % | 2 / 1,5 tot 9 % | 2,5 / 2 tot 9 % |
| ... woorden per kindzin / per ballon | | 6 tot 9 / 7 tot 10,5 | 6,5 tot 10 / 8 tot 12 | 7,5 tot 12 / 9 tot 13 |
| ... woorden per zin in een ballon | | vanaf 5 | vanaf 5,6 | vanaf 6,3 |

Een zin die over een grens gaat is een fout; een heel verhaal dat te makkelijk of te moeilijk is geeft een `let op`, met het getal erbij. **Te makkelijk is hier ook niet goed:** de afleveringen van nu zitten rond 3,7 letters per woord, dat is halverwege groep 4, en hun ballonnen bestaan uit losse brokken van vier woorden: maak van twee stukjes een zin. Je komt hoger met het woord dat het precies zegt (verdwenen, ondersteboven, voorzichtig), met een samenstelling (keukenraam, regenpak) of een bijvoeglijk naamwoord, niet met een moeilijk woord voor iets gewoons. Trema, -ieel, q, cijfers en 't, z'n, m'n blijven weg.
**Kaartjes:** liggen er drie, maak er dan hoogstens een langer dan twee regels, anders is het dier op een kleine telefoon niet te zien. In een spelletje blijft elk kaartje op twee regels. **Een lange brief:** een `bord`, `brief`, `brief_nat`, `steen`, `vlag`, `korf`, `pot`, `koek` of `hoorn` mag in groep 5 tot acht regels hebben. Het spel verdeelt ze over bladen van zo'n acht regels op het scherm (twee tot vier zinnen), nooit midden in een zin, en `per_regel` loopt gewoon door. Tussen twee bladen zegt het maatje iets: de vaste zin `verder` (zet hem onder `vast verder`, dan krijgt hij een stem). De andere soorten bladeren niet: daar blijven drie regels (`rijm4`: vier) van hoogstens twee regels lang. **Blijft E4:** `dal.json` met de bladzij, alles onder `vast`, wat op een plek hangt waar ook een verhaal van groep 4 komt, en de losse spelletjes. Wat het oor moeilijk vindt: `tmp/plan/niveau/OOR.md`.
**Zin-id's** (de naam van de opname) maakt het gereedschap: `a9_bol_hallo_1`. Zolang de zin er woordelijk staat houdt hij zijn id, ook als je er iets tussen zet of hem verhuist. Dat leest het uit de json van de vorige keer: bewaar die samen met het script. Zelf kiezen: `bol sip [a9_bol_ach]: Ach!`, `- [a9_x] Zin`, `> [kaartje a9_x] Zin`. **Fouten** noemen de regel: `aflevering2.txt:41: FOUT: vlag "trien_terug" wordt nergens gezet (bedoel je "trein_terug"?)`.
