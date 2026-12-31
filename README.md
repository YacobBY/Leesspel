# Leesspel

Een leesspel voor eind groep 4 en groep 5 waarin het kind zelf hardop voorleest en
het spel meeluistert, zonder internet. Dezelfde dieren als in het rekenspel
(Dierenhotel Kwispelsteeg, github.com/YacobBY/Rekenspel), maar een
ander soort spel.

**Stand 2026-12-24: alle zes afleveringen zijn af, een heel jaar rond, en te spelen op
https://yacobby.github.io/Leesspel/spel/ .** "De wind is weg" (zomer), "Wat zei je?"
(herfst), "Het sneeuwt binnen" (winter), "De zon komt later" (de langste nacht),
"Het regent post" (lente) en "De woorden zijn weg" (nazomer). Een kind doet rechtdoor
20 tot 35 minuten over een verhaal, en het dubbele als het alles leest. Zes kleine spelletjes (schrijven, tafels, de
getallenlijn, klokkijken en juichen) zitten in de verhalen en achter de knop
"Spelletjes". Sinds 31 december 2026 staan daar ook zeven spellen die in een verhaal wonen: de
praatlijn, de slee, de droom van de bakker, de droom van Knol, de slapers op de markt, het koor
en de stenen.

**De verhalen worden langzaam moeilijker** (eigenaar, 23 december 2026: "Kan je deel 4
5 en 6 op groep 5 niveau doen? Begin midden en eind groep 5"). Aflevering 1 tot en met
3 zijn voor eind groep 4 (AVI E4), aflevering 4 is voor begin groep 5 en 5 voor midden
groep 5 en 6 voor eind groep 5. Hoe je dat schrijft staat in `gereedschap/spel/SCHRIJVEN.md` ("Groep 5").

**Het kind leest vanaf de eerste zin zelf voor.** De eerste keer vraagt Komma na
"Speel" of hij mag luisteren; dat is een tik. Terwijl het oor laadt kiest het kind
een dier en kijkt het een film van een halve minuut. Dan leest het
de naam van het verhaal voor, en daarmee begint het. De dieren praten in
dierentaal, gemaakt van echte dieropnames: je hoort wie er praat en hoe hij zich
voelt, maar wat hij zegt moet het kind zelf lezen. Alleen een los woord waar het
kind op tikt is te verstaan: dat wordt gespeld, letter voor letter, en dan gezegd.
Zonder microfoon wacht het verhaal. Hoe dat zo kwam staat hieronder, bij
"Voorlezen vanaf het begin". Wie de dieren liever hoort praten kiest bij "Voor
grote mensen" de gewone stem. Die opnames (door een computer, hier gemaakt) komen
alleen dan van internet, zo'n 10 MB per verhaal, en zijn weer weg als je terugkiest
voor dierentaal.

Een eerste bezoek, nagebootst op de pc: een processor die vier keer trager is,
een lijn die alle bestanden samen delen, een kind dat de film uitkijkt en een
computerstem die voorleest (`gereedschap/spel/bezoek.js`).

| lijn | er is iets te zien | de titel staat er | het oor is wakker | het kind leest de naam van het verhaal voor |
|---|---|---|---|---|
| 40 Mbit | 0,5 s | 8 s | 18 s | na 49 s, met de stem |
| 10 Mbit | 0,4 s | 14 s | 50 s | na 54 s, met de stem |
| 10 Mbit, film overgeslagen | 0,4 s | 13 s | 50 s | na 51 s, met de stem; eerst 24 s in het speelplekje |

Door de automatische speler uitgespeeld, met het echte oor en kunstmatige
stemmen. Sinds 22 december spelen er ook echte kinderen mee; wat zij merken wordt
verwerkt. De film en de dierentaal heeft nog geen kind geprobeerd.

Voor de titel haalt een eerste bezoek 9,8 MB op, en de spraakherkenning is nog
eens 38,7 MB; een later verhaal ophalen kost 1,6 tot 6,5 MB. Op de pc gebruikt het spel hoogstens 531 MB
geheugen, met het oor 750 MB. Dat kan doordat het een eigen, kleinere bouw van Godot
gebruikt. Het werkt in Chrome, Firefox en Safari, op telefoon, tablet en computer,
met een knop voor volledig scherm (een iPhone laat dat niet toe).

Er passen acht spellen naast elkaar op een toestel, elk met een eigen naam, dier en
verhaal ("Mijn spellen"). Alles wordt vanzelf bewaard. Bij "Voor grote mensen"
gaan ze naar een bestand en op een ander toestel of in een andere browser weer
terug; daar wordt nooit iets mee overschreven, en er gaat niets naar internet.
Een spel kan ook vanaf zijn eigen blad naar een bestand: "Mijn spellen", de drie
puntjes naast het spel, "Zet in een bestand" (eigenaar, 28 december 2026: hij
zocht het bij het profiel, om van Firefox naar Chrome te gaan).

Het spel kan als app op het toestel (het beginscherm): het opent dan in zijn eigen
venster. Bij "Voor grote mensen" staat hoe, per browser: in Chrome en Edge met de
knop "Zet op dit toestel", in Safari en Firefox via het menu. De voorpagina van de
site heeft dezelfde knop (eigenaar, 28 december 2026: Baab kon hij installeren en
Leesspel niet; de voorpagina had geen manifest, alleen het spel zelf).

| map | wat |
|---|---|
| `spel/` | het spel (Godot 4.7.2), met de verhalen in `spel/verhaal/aflevering<nr>/` |
| `gereedschap/spel/` | exporteren, proeven, automatisch uitspelen, online zetten (`zet-online.sh`) |
| `gereedschap/godot/` | onze eigen, kleinere Godot voor de browser: bouwscript, wijziging in het geluid en de gebouwde sjablonen |
| `gereedschap/kunst/` | dieren, voorwerpen en plekken bakken; elke plek en elk dier heeft een eigen bestand |
| `gereedschap/geluid/` | de geluidjes, de sfeer, de muziek en de dierentaal maken; van wie de dieropnames zijn staat in `opname/HERKOMST.md` |
| `gereedschap/stemmen/` | de gewone stem van de dieren inspreken, en de losse woorden voor de hulp bij een woord |
| `oor/` | de spraakherkenning zoals het spel haar gebruikt: microfoon, woorden volgen, kiezen, en onze wijziging op tinyasr |
| `proef/` | de losse proefpagina voor de spraakherkenning |

De rest van dit bestand is het verslag van hoe de keuzes tot stand kwamen.

## Kan spraakherkenning offline in de browser, in het Nederlands?

Ja, dat kan. Of het snel genoeg is, hangt af van het apparaat van het kind.

| route | Nederlands | live | wat het kost |
|---|---|---|---|
| **Parakeet TDT 0.6b v3** via [parakeet.js](https://github.com/ysdede/parakeet.js) (MIT, onnxruntime-web) | ja, 25 Europese talen | ja, met de streaming-hulpjes van de bibliotheek | 0,6 miljard parameters: een download van ruwweg 0,65 GB (int8, eigen schatting uit het aantal parameters) tot 1,3 GB (fp16). Voor live meelezen is WebGPU nodig. |
| **Nemotron 3.5 ASR streaming 0.6b** ([modelkaart](https://huggingface.co/nvidia/nemotron-3.5-asr-streaming-0.6b)) | ja, woordfout 11,5 % bij stukjes van 1,12 s, 14 % bij 0,08 s (FLEURS, volwassenen) | ja, hiervoor gemaakt | Even groot. Er bestaan [kant-en-klare browserbestanden](https://huggingface.co/vyach-g/asr-onnx-web-builds) (WASM en WebGPU, stukjes van 1,12 s), door een derde gemaakt en alleen op Duits getest. |
| **Parakeet Unified** | het Engelse model niet; de meertalige versie [nemotron-labs-unified-asr-0.6b](https://huggingface.co/nvidia/nemotron-labs-unified-asr-0.6b) wel: woordfout 7,8 % achteraf, 9,1 % bij 1,12 s, 10,1 % bij 0,56 s, 15,2 % bij 0,16 s | ja | Nog geen browserversie. De [aanvraag bij sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx/pull/4141) staat open; als gewone app op een Pixel 8 Pro houdt het model het spreken maar net bij (0,59 tot 0,86 van de tijd). In een browser op een telefoon is dat te krap. |
| **Spraakherkenning van de browser zelf** (Chrome 139+, `processLocally`) | onbekend, niet gevonden | ja | Geen download in het spel, maar werkt niet in Firefox en Safari en het taalpakket bepaalt de browser. |

Wat dit betekent:

- Op een laptop of een recente tablet met WebGPU is live meelezen haalbaar.
- Op een goedkope Android-telefoon waarschijnlijk niet live. Daar kan het wel
  per zin: het kind leest de zin, stopt, en na een paar seconden weet het spel
  wat er gezegd is.
- De eerste keer is internet nodig voor de download van het model. Daarna
  staat het in de opslag van de browser en werkt alles offline. Het geluid
  verlaat het apparaat nooit.

### Kinderstemmen zijn moeilijker

De cijfers hierboven gaan over volwassenen. Onderzoek van de Radboud
Universiteit naar voorlezende basisschoolkinderen:

- De beste modellen maken 5 tot 10 % woordfouten bij Nederlandse kinderen
  ([Gao 2024](https://arxiv.org/pdf/2406.07060),
  [prompts, 2025](https://www.alphaxiv.org/abs/2506.11079)). Dat zijn grote
  modellen op een server, niet in een browser.
- Leesfouten aanwijzen lukt slecht: van de woorden die het systeem fout
  rekende, was ongeveer de helft echt fout gelezen (precisie 0,52).

De gevolgtrekking voor het spel: **het spel mag nooit zeggen dat het kind een
woord fout las.** De herkenning is goed genoeg om te volgen waar het kind is,
niet om te beoordelen.

## Idee: het Dierentheater

De dieren spelen een verhaal en het kind is de verteller. Wat het kind
voorleest, gebeurt.

- **Lezen laat het verhaal lopen.** Op het toneel staan een of twee zinnen op
  niveau AVI E4. Elk woord dat het spel hoort kleurt mee, en het dier doet wat
  er staat: bij "De hond springt over de sloot" springt de hond.
- **Kiezen door te lezen.** Op een keuzemoment staan er twee of drie zinnen.
  De zin die het kind voorleest bepaalt hoe het verhaal verder gaat. Het spel
  hoeft dan alleen te horen welke van de drie zinnen het was. Dat lukt ook
  met een herkenner die woorden mist.
- **Geen straf en geen rood kruis.** Een woord dat niet herkend wordt blijft
  gewoon staan. Na een stilte vraagt het dier of het kind de zin nog een keer
  wil lezen, of het verhaal gaat door.
- **Hulp op verzoek.** Een tik op een woord en het wordt voorgezegd. (Sinds 23
  december letter voor letter, zie "Een woord spellen, en niet meer tikken".)
- **Begrip zit erin.** Wie niet begrijpt wat er staat, kiest op goed geluk.
  Wie het begrijpt, stuurt het verhaal.
- **Voor ouders.** Woorden per minuut en de woorden waar het kind lang over
  deed, per verhaal. Geen opnames.

Waarom dit past bij de techniek: het spel kent de tekst al. Het hoeft niet te
verstaan wat een kind zomaar zegt, alleen te volgen hoe ver het is in een zin
die het zelf heeft neergezet.

## Eerst een proef, dan pas een spel

De herkenning is het enige onzekere deel. De eerste stap is daarom één
testpagina, geen spel. **Die pagina staat in `proef/` (2026-12-20); zie
`proef/README.md`.** Ze laadt een herkenner, laat twintig zinnen en vijf
keuzerondes voorlezen en geeft een uitslag om te kopiëren.

Wat de pagina op de ontwikkelcomputer liet zien (Chromium zonder scherm, één
Nederlandse opname van een volwassene, dus alleen een teken dat het werkt):

- **Parakeet v3, int8, op de processor:** werkt en verstaat de zin op één
  woord na letterlijk. Download 670 MB, 703 MB geheugen na het laden.
- **Parakeet Ultra, 8 bits, op WebGPU:** werkt ook in het Nederlands, 668 MB.
- **Parakeet v3, fp16, op WebGPU (1,3 GB):** start niet; het model is te groot
  voor het geheugen van de pagina (`std::bad_alloc`). De testbrowser had geen
  f16 op de chip, dus op een telefoon kan het anders uitpakken, maar reken er
  niet op. De halve versie (Ultra) is daarmee de hoofdkandidaat.
- **Vosk klein:** werkt, 40 MB, 25 MB geheugen, mist bij een zachte opname
  kleine woorden.

**Eerste meting op de S23 (2026-12-21), Parakeet Ultra op WebGPU:** laadt in
4,4 s uit de cache, maar rekent 3 tot 4,5 keer trager dan het geluid duurt.
Het rekenen zat toen nog in de pagina zelf: de knoppen bleven hangen en er
viel geluid weg (1,2 s gehoord in 9 s luisteren), dus de herkende tekst van
die meting zegt niets. Sindsdien rekent Parakeet in een eigen draad
(`proef/src/werker.js`), meet de pagina na het laden de rekensnelheid, en
kleurt ze alleen live mee als het model sneller is dan de helft van de
geluidsduur; anders rekent ze één keer na de zin. De andere drie herkenners
zijn op de S23 nog niet gemeten.

**Tweede meting op de S23 (2026-12-21), na de eigen draad:** er valt geen
geluid meer weg en Parakeet Ultra verstaat de zin (7 van 7 woorden), maar hij
rekent 5,2 s over 4 s geluid. Live kan dus niet, en per zin is het 7 s wachten
na een zin van 3 s. Parakeet van 0,6 miljard gewichten is te zwaar voor deze
telefoon in de browser.

### Onderzoek naar een lichter model (2026-12-21)

| Kandidaat | Nederlands | Live | Grootte | Oordeel |
|---|---|---|---|---|
| **tinyasr** (github.com/dkaraush/tinyasr, november 2026) | ja | ja, echt stromend | 38 MB + 1 MB wasm | hoofdkandidaat |
| Vosk klein nl | ja | ja | 40 MB | terugval; ouder en minder nauwkeurig |
| Parakeet v3 / Ultra | ja | nee | 650 MB | te traag op de S23 (gemeten) |
| Nemotron streaming | ja | ja | even zwaar als Parakeet | zelfde probleem verwacht, niet gemeten |
| Whisper tiny/base | matig | nee, alleen nagebootst | 75-150 MB | valt af |
| Moonshine v2 streaming | nee | ja | 30-250 MB | valt af: geen Nederlands |
| sherpa-onnx streaming Zipformer | geen Nederlands model gevonden | ja | 40+ MB | valt af |
| Spraak van Chrome zelf op het toestel | onbekend | ja | 0 | valt af: bestaat niet op Android |

tinyasr: een klein Zipformer-model met 4-bits gewichten, in Rust, met een
WebAssembly-bouw en een demopagina. Eén bestand dekt Nederlands plus de
Scandinavische talen. Het geeft tijdens het praten tussenstanden, heeft
ingebouwde stiltedetectie en kan gestuurd worden met tekst die het mag
verwachten (`tinyasr_session_set_context`), dus met de zinnen op het scherm.
Opgegeven fouten voor Nederlands: 11,3 % van de woorden op FLEURS, 7,2 % op
Common Voice. Op de ontwikkelcomputer geprobeerd met de eigen demopagina en
een Nederlandse opname als nepmicrofoon: de tekst liep ongeveer een halve
seconde achter de stem aan en de hele zin kwam goed. De tussenstanden
wiebelen wel (een woord verandert soms nog), en één keer begon hij met een
Engels scheldwoord; het spel moet de herkende tekst dus nooit laten zien,
alleen woorden kleuren. Nog niet gemeten: de S23 en een kinderstem.

**Licentie: de eigenaar koos op 2026-12-21 voor de GPL.** tinyasr en zijn
modellen zijn GPL-3.0-or-later; daarom staat dit project nu ook onder de
GPL-3.0-or-later (zie `LICENSE`). De broncode blijft dus openbaar.

tinyasr staat sindsdien als herkenner op de proefpagina (`proef/tinyasr-werker.js`),
met de woorden op het scherm als verwachte tekst. Op de ontwikkelcomputer: 14
van 14 woorden, 0,4 s wachten na de zin, rekentijd ongeveer de helft van de
geluidsduur. Dat laatste is krap; of de S23 het bijhoudt moet de meting
uitwijzen.

**Eerste meting van tinyasr op de S23 (2026-12-21), één zin:** laadt in
9,4 s, kleurt live mee (8 tussenstanden), 0,5 s wachten na de zin, rekentijd
de helft van de geluidsduur. De telefoon houdt het dus bij. 6 van 7 woorden:
"rent" werd "rijt". Eén zin is te weinig voor een oordeel over de kwaliteit.

**Rechtzetting (2026-12-21): de verwachte tekst deed bij die meting niets.** De
proefpagina zoekt met `beam` 1 en die stand slaat de meegegeven tekst over. Bij
een grotere `beam` gooit tinyasr gewone woorden er zelf uit ("die ken ik al").
Harder zetten helpt dus niet; er komt een eigen bouw van tinyasr waarin de
zinnen op het scherm wel meetellen. Ook zegt "rekentijd de helft van de
geluidsduur" niets over de marge: tinyasr past zijn werk aan het toestel aan.

**Keuze van de eigenaar (2026-12-21): voorlopig tinyasr.** Vervangen kan later;
het spel praat er daarom mee via een vaste aansluiting.

**Proef met echte kinderstemmen (2026-12-21).** 24 voorleesfilmpjes van
YouTube, van beginnende lezers tot groep 8, in 320 korte zinnen geknipt. De
maatstaf is Whisper large-v3: de automatische ondertiteling van YouTube zat er
bij deze oude zaalopnames vaker naast dan tinyasr. Zo doet de herkenner het
nu, dus zonder dat de zin op het scherm meetelt:

| | woorden gekleurd | goede zin gekozen uit drie | geen keuze | verkeerde zin |
|---|---|---|---|---|
| tinyasr | 70 % | 77 % | 23 % | 0 % |
| Vosk (alleen de woorden van de zin) | 60 % | 58 % | 42 % | 0 % |

Leest een kind een heel andere zin, dan kleurt tinyasr toch 5 % van de
woorden, en nooit de helft of meer van de zin. Vlotte lezers met een goede
opname halen 80 tot 100 %, een kind dat net begint 30 tot 50 %. De maatstaf
heeft zelf ook fouten, dus 100 % is niet haalbaar. De opnames blijven op de
computer van de eigenaar en komen niet in git.

**Nu telt de zin op het scherm wel mee (2026-12-22).** Er is een eigen versie van
tinyasr (`oor/tinyasr/`) en een eigen onderdeel eromheen (`oor/`). Op 149 andere
opnames van dezelfde soort, bijna niet gebruikt bij het afstellen: 93 % van de
gelezen woorden kleurt (was 76 %), 97 % goede keuzes uit drie (was 76 %), geen
verkeerde. Leest een kind iets anders, dan kiest het spel in 2 % van de gevallen
toch een zin. Dit is nagerekend op een computer; op een telefoon is het nog niet
gemeten.

**Nog te doen: tinyasr en Vosk op de S23 meten, met een kind**, op
https://yacobby.github.io/Leesspel/proef/ . De uitslag kopiëren en aan de
agent geven. Daarna kiezen: live meekleuren, of per zin.

## Het apparaat: een Android-telefoon en een tablet, moderne Chrome en Firefox

Antwoord van de eigenaar op 2026-12-20. Wat dat betekent:

- **Chrome op Android** heeft WebGPU standaard aan sinds Chrome 121, op
  Android 12 of nieuwer met een Qualcomm- of ARM-grafische chip
  ([Chrome 121](https://developer.chrome.com/blog/new-in-webgpu-121)). Sommige
  Samsung-telefoons met een Exynos-chip vallen erbuiten.
- **Firefox op Android** heeft WebGPU nog niet in de gewone versie, alleen
  achter een schakelaar in Beta en Nightly (stand november 2026, uit
  overzichten van derden, geen bron van Mozilla zelf gevonden).
- Het spel moet dus **ook zonder WebGPU werken**, op de processor alleen. De
  grote modellen (0,6 miljard parameters) zijn daar op een telefoon te zwaar.

**Keuze van de eigenaar (2026-12-20): ga uit van Chrome. Firefox is een
bonus, geen eis.** De volgorde is daarmee omgedraaid: het grote model met
WebGPU in Chrome is de hoofdroute (laag 2 hieronder), het kleine model is de
terugval voor een apparaat zonder WebGPU of met te weinig geheugen, en
daarmee ook voor Firefox.

De twee lagen:

1. **De basis, overal.** Een klein model op de processor. Kandidaat: het kleine
   Nederlandse Vosk-model (39 MB, Apache 2.0,
   [lijst](https://alphacephei.com/vosk/models)) via
   [vosk-browser](https://www.npmjs.com/package/vosk-browser). Los verstaat het
   matig (22 tot 27 % woordfouten bij volwassenen), maar het kan beperkt worden
   tot een woordenlijst: de woorden van de zin die op het toneel staat. Dat
   past precies bij een spel dat de tekst al kent. Of het bij een kind goed
   genoeg volgt, is een verwachting en moet de proef uitwijzen. Risico: de
   bibliotheek is jaren niet bijgewerkt (er is een afsplitsing van lichess).
2. **Beter waar het kan.** Parakeet v3 of Nemotron streaming met WebGPU, in
   Chrome op de tablet. Op de telefoon is het geheugen de vraag bij een model
   van 0,65 tot 1,3 GB.

De proefpagina meet eerst de hoofdroute in Chrome op de telefoon en de tablet,
daarna de terugval.

## Doel en richting (eigenaar, 2026-12-20)

- **Doel:** een middenklasse-telefoon met 6 GB geheugen. Minder is een bonus.
  De Galaxy S23 is het testtoestel, maar het spel moet op elk toestel werken.
- **Staand scherm:** de telefoon wordt gewoon vastgehouden.
- **Richting van de eigenaar:** een avonturenspel om in rond te klikken, waarin
  de speler een deel van de dialoog zelf voorleest en het dier terugpraat.
  Misschien kan de speler meerdere dialoogopties voorlezen.

Ideeën die daarbij passen (nog niets gekozen):

1. **Speurneus.** Een mysterie per aflevering ("Wie at de taart van de
   bakker?"). De speler ondervraagt de dieren door een vraag voor te lezen; de
   antwoorden bevatten aanwijzingen, die in een speurboekje komen. Aan het
   eind leest de speler voor wie het was. Per keer een andere dader.
2. **Beeldbellen.** Het staande scherm is een telefoongesprek met een dier:
   het dier groot bovenin, zijn tekstballon in het midden, de eigen zinnen
   onderin bij de duim. Ook als vorm voor idee 1 te gebruiken.
3. **Toverspreuken.** Een rijmende spreuk voorlezen laat iets gebeuren. Geeft
   een reden om hardop te lezen; bruikbaar als puzzel binnen het avontuur.
4. **Moppen en raadsels.** Een mop voorlezen aan een dier, dat erom lacht.
   Korte teksten, te verzamelen in een moppenboek.
5. **Toneelstuk.** De speler heeft een rol; de andere rollen worden gespeeld.

Spelregels die uit de techniek volgen:

- De speler kiest uit twee of drie zinnen door er een voor te lezen. Het spel
  hoeft alleen te horen welke het was. De zinnen beginnen daarom met
  verschillende woorden.
- Verstaat het spel de zin niet, dan zegt het dier "Wat zei je?". Na twee
  keer mag de speler de zin ook aantikken. Niemand zit vast. (Aantikken is
  sinds 23 december uit: na twee keer gaat het verhaal vanzelf door.)
- Alle vragen mogen na elkaar gesteld worden; een gestelde vraag wordt grijs.
  Meer voorlezen levert meer aanwijzingen op.
- Het dier praat terug met een stem en zijn tekst kleurt mee. De dialoog ligt
  vast, dus de stemmen kunnen vooraf gemaakt worden en zitten dan in het spel.
  (Zo was het tot 22 december. De eigenaar: dan luistert het kind in plaats van
  te lezen. Sindsdien praten de dieren in dierentaal.)

## Een avonturenspel met een eigen wereld (eigenaar, 2026-12-21)

Het wordt een aanwijs-en-klik-avontuur zoals die in de jaren negentig voor
kinderen gemaakt werden, met **een eigen wereld, eigen figuren en een eigen
verhaal**. Niet alleen kamers van het dierenhotel: dorp, haven, strand, bos,
molen, grot, kermis, sneeuwtop en meer. Een maatje loopt mee, spullen gaan in
een tas en zijn ergens anders nodig, op elke plek zijn dingen om zomaar aan te
tikken, en elke keer spelen loopt anders. De dialoog wordt voorgelezen.

- **Geen varkens in het spel** (eigenaar, 2026-12-22), ook niet als plaatje,
  geluid of eten. Het zesde dier is een **kangoeroe**; Bakker Bol heeft een
  buidel met zijn deegroller erin.
- **Vergevend met de spraakherkenning.** Bij twijfel kleurt een woord mee, een
  zin is af bij ongeveer 60 % van de woorden, en na twee pogingen gaat het
  verhaal hoe dan ook door. Het kind merkt nooit dat er iets fout ging.
- **Omgevingen zijn naast elkaar te maken.** Elke plek heeft een eigen map met
  bron (`gereedschap/kunst/plekken/<id>/`) en uitkomst (`spel/plekken/<id>/`);
  wie een plek maakt, raakt niets gedeelds aan.

## Een woord spellen, en niet meer tikken (eigenaar, 2026-12-23)

De eigenaar: "In Leespel Nederlandse bij het voorlezen van woorden wanneer een
gebruiker het aantikt, wil ik graag dat hij de individuele letters stuk voor stuk
highlight en voorleest, dus het woord het wordt haa ee tee - het. Ook wil ik de optie
om te spelen door te klikken voor nu in alle versies volledig uitzetten. Misschien wil
ik het later ooit terugbrengen, dus verwijder het niet volledig uit de code, maar hou
er voor nu geen rekening meer mee."

- **Een tik op een woord spelt het.** Overal waar het kind leest: een kaartje, een
  bord, de naam van het verhaal, de strook in de spelletjes en de ballon van een dier;
  ook een ballonnetje in de wereld, en de zinnen van de film aan het begin (die wacht dan
  even). Ligt er achter het woord een pijl of een ding, dan gaat het woord voor.
  Het woord staat groot boven de zin, elke letter licht op terwijl zijn naam klinkt
  (haa, ee, tee), en dan licht het hele woord op en klinkt het (het). De ij is een
  letter. Nog een tik en je hoort meteen het hele woord. In een ballon gaat een tik
  naast een woord, of op Verder, nog steeds verder.
- **Spellen is geen lezen.** Het oor is zolang dicht en gaat daarna verder waar het
  kind was; er telt niets, en het verhaal gaat er niet door verder.
- **Een zin aantikken in plaats van lezen kan niet meer.** Het vak "Als voorlezen niet
  kan" is weg uit "Voor grote mensen", en een oude keuze voor tikken telt niet. De code
  is er nog, met een schakelaar: `Oor.tikken_mag` in `spel/kern/oor.gd`.
- **Zonder microfoon wacht het verhaal.** Laadt het oor nog, dan staat er "Even
  wachten. Komma wordt wakker." met een meter. Is er geen microfoon, mag hij niet, is
  hij bezet of lukt het oor niet, dan komt het wachtblad: Komma zegt "Ik hoor jou niet.
  Vraag een groot mens om hulp.", en eronder staat voor een groot mens wat er te doen
  is. Dat geldt ook zolang het toestel de microfoon dempt, bij een telefoongesprek. De
  knop "Hoor je mij?" probeert het opnieuw, het spel probeert het zelf om de zes
  tellen, en zodra het oor het doet gaat het verhaal verder waar het was. Weglopen kan
  altijd. In een browser waarin luisteren echt niet gaat is het spel dus niet te spelen.
- **Vergevend blijft het.** Wie echt leest en twee keer niet verstaan wordt, gaat
  vanzelf door: met de zin die het meest leek op wat het oor hoorde, en anders met een
  zin die het kind nog niet koos. De knop Klaar telt als er iets van een stem te horen
  was, ook een zachte; een klap of een tik op het glas is geen stem. Klonk er niets, dan zegt Komma "Lees maar hardop. Ik luister naar
  jou." en luistert het oor door.

## Voorlezen vanaf het begin (eigenaar, 2026-12-22)

Wat hier over tikken staat geldt sinds 23 december niet meer: zie hierboven.

Op een telefoon heeft het oor bij een eerste bezoek 20 tot 50 seconden nodig, en
het kind was eerder bij zijn eerste zin. Het spel ging dan over op tikken en bleef
daarin. Zo kon een kind het hele verhaal door tikken zonder ooit voor te lezen. De
eigenaar: "Werkt het met voorlezen of moet het kind nu op alles tikken? Ik wil
vanaf het begin graag de voorleesfunctie erin hebben." Wat er gekozen is:

- **Voorlezen is het spel; tikken is geen keuze meer.** De eigenaar, later op 22
  december: "haal de tik optie weg en laat de voorlees optie standaard aan. ik wil
  de tik optie alleen als hidden optie in een menu." De twee kaarten ("Ik lees voor"
  en "Ik tik"), de wisselknop, "Liever tikken" en het handje zijn weg. Een
  volwassene vindt de schakelaar helemaal onderaan in "Voor grote mensen"; wie op
  tikken stond is een keer teruggezet. Een tik op een kaartje kiest niets: het
  wiebelt, en de eerste woorden gloeien. Een woord vasthouden geeft nog steeds hulp.
- **Nooit vast.** Is er geen microfoon, mag hij niet of doet het oor het niet, dan
  gaat het verhaal door met tikken. Komma zegt dat hij het kind niet hoort en dat
  een groot mens kan helpen, en er is een knop om het nog eens te proberen. Bij elk
  verhaal probeert het spel het zelf weer. Leest een kind en wordt het niet gehoord,
  dan staat er na twaalf tellen de knop Klaar.
- **De microfoon gaat vanzelf open** in elke ronde, als het dier uitgepraat is. Is
  het oor nog niet wakker, dan wacht de ronde vijf tellen; daarna is de zin te
  tikken tot het oor er is.
- **Het oor laadt achter een film.** ("Maak misschien een meer geanimeerde
  introductiescherm tijdens het laden van het model, zodat het niet saai lijkt.")
  Het waait in Klaverdal, het feest wordt klaargezet, in de nacht valt de wind weg,
  en 's morgens kom jij aan. Er is geen verteller, alleen vier korte zinnen. Is het
  oor dan nog niet klaar, dan komt er een speelplekje waar je aan Komma ziet hoe
  ver het is. Ook het wachtvel van de pagina laat het dal zien.
- **Dierentaal in plaats van stemmen.** ("Vervang de stem acteurs van de dieren met
  dierengeluiden die kinderen niet kunnen begrijpen dan moeten ze meer lezen.") De
  955 ingesproken zinnen zijn uit het spel. Elk dier heeft zijn eigen geluid, blij,
  sip of vragend, van hoogstens twee tellen. Wat het zegt staat meteen helemaal in
  de ballon, en niets gaat vanzelf verder. De hulp bij een los woord blijft te
  verstaan. Later die dag: "Ook graag een toggle tussen dieren geluiden of voice
  acting." Dierentaal bleef hoe het spel is; de stemmen zijn een keuze bij "Voor
  grote mensen", en wie die niet maakt haalt er niets voor op.
- **De ballon hardop meelezen telt nooit als een poging.** Het oor krijgt de tekst
  van het dier erbij, en die woorden kleuren gewoon mee. Nagerekend op 171 paren
  zinnen van echte kinderen, de ene als ballon en de andere als kaartje tussen twee
  vreemde: in 91 % meteen het goede kaartje, nooit een verkeerd, en in 4 tot 6 %
  vraagt het dier het nog eens. Op een telefoon is dit nog niet gemeten.
- **Wie niet verstaan wordt krijgt gauw antwoord.** Leest het kind iets dat bij de
  ballon noch bij een kaartje past, dan vraagt het dier het na een keer nog eens, en na
  twee keer gaat het verhaal door. Of het kind de ballon las hoort het oor aan het
  aantal woorden: van echte kinderen herkent het zo 131 van de 138 voorgelezen
  ballonnen, en houdt het 1 van de 134 andere zinnen voor de ballon.

## Een seizoen van zes verhalen (eigenaar, 22 en 23 december 2026)

Zes verhalen, een jaar rond in Klaverdal, met een groot raadsel dat pas in het
laatste verhaal oplost. Wat het kind kiest blijft in het dal staan: de kleur van de
herfst, de naam van zijn wagon, zijn dier van sneeuw.

- **Elk verhaal begint op een plek die het kind nog nooit zag.** ("Ik wil graag meer
  nieuwe plekken en ook starten op een nieuwe plek per aflevering. Ik wil drie oude
  plekken per aflevering met een vaste oude plek, maar altijd in ander thema dus het
  moet er wel in elke aflevering anders uitzien en ook andere functies hebben.") Je
  wordt nooit thuis wakker: je bed is weggewaaid (2, een reuzenheg) of weggedragen
  (3, de kas van Knol). De vaste oude plek is de markt: een lange tafel in 2, een
  huiskamer in de open lucht en daarna een ijsbaan in 3.
- **Precies drie oude plekken, streng geteld.** Ook wat in aflevering 1 alleen een
  uitstapje was is oud. Daarom kwam in 2 de grote tent in plaats van de kermis en de
  zolder, en in 3 de hut van Dot in plaats van de holle boom. De eigen wagon is thuis
  en telt niet mee. De kaart toont alleen de plekken van het verhaal.
- **Een oude plek in een ander thema is een eigen plaat** met eigen dingen om aan te
  tikken en iets wat je er nog nooit kon doen, niet dezelfde plaat met sneeuw.
- **Wat een verhaal mist is in dat verhaal te vinden.** ("wanneer benoemd wordt in
  verhalen dat er iets mist dan wil het kind het zoeken maar als het niet aanwezig is
  dan is het beter om dit onderdeel gewoon te plaatsen")
- **Een hint zegt waar, niet wat.** ("Geef een hint maar niet te specifiek bij zulke
  zaken. Dus zeg waar gezocht kan worden maar niet naar wat.") Alleen de derde hint
  van Komma mag meer zeggen.
- **Kleine spelletjes met andere vakken, hoogstens twee per verhaal.** ("het avontuur
  moet wel het hoofd thema van het spel blijven") Letters schrijven met je vinger,
  tafels, sprongen tot 100, klokkijken, en een race die sneller gaat als je de goede
  tip voorleest. Alles op het niveau van eind groep 4; een spelletje is nooit nodig om
  verder te komen, en een fout antwoord is een grap.
- **Een spel uit een verhaal kun je ook los spelen.** ("Kan ik de Bakers minigame ergens
  spelen op het menu of alleen in het spel?") Onder "Uit de verhalen" op het blad
  Spelletjes. Het spel gaat open zodra het kind er in het verhaal was, of als dat verhaal
  uit is; tot dan staat er welk verhaal eerst komt. Het echte verhaal draait er even
  omheen met een geleende stand (`Staat.leen`, `Verhaal.speel_los`): aan wat het kind aan
  het spelen was verandert niets, ook niet als de pagina midden in zo'n spel dichtgaat.
  Welke spellen het zijn staat in `spel/schermen/spelletjes/regels.gd`. Alleen vanaf de
  titel, niet uit de speelkist in de wagon.
- **Vaker spelen levert iets op.** De eerste keer dat een los spelletje uit is krijgt je dier
  iets om aan te trekken, en de derde keer nog iets, en bij een paar ook de vijfde; bij de
  spellen uit de verhalen de eerste en meestal ook de derde keer. Zo is alles wat in de kleerkast als schaduw hangt
  ook echt te krijgen: tot 31 december 2026 hingen er 22 stukken die niemand gaf. Wat
  waarbij hoort staat in `Oefening.MEER` (`spel/kern/oefening.gd`), en een proef kijkt na
  dat er geen stuk overblijft. Aan het kaartje van een spel zie je of er nog een pakje ligt.
- **Eerst de staande telefoon en de staande tablet.** Een staande tablet wordt van
  rand tot rand gevuld. Liggend kwam daarna; zie "Liggend: een opengeslagen boek".

## Het beginscherm: alle verhalen in beeld (eigenaar, 23 december 2026)

"De selector in het hoofdmenu met "andere afleveringen" is niet heel duidelijk
misschien die wat prominenter laten zien naast aflevering 1 of een menu redesign?"
Dat er meer verhalen waren zag je pas achter een knop. Gekozen is een nieuw
beginscherm:

- **Onder het dal staat een rij kaartjes, een per verhaal, met een foto en een
  nummer.** Het gekozen kaartje is groter en zit als tabblad vast aan de grote knop:
  "Speel", "Verder spelen" of "Speel nog eens". Een tik op een ander kaartje kiest
  dat verhaal; er begint nog niets, en er verandert niets aan wat bewaard is. Wie al
  bezig was speelt nog steeds met een tik verder. Is een verhaal uit, dan staat het
  volgende klaar.
- **Elke foto is een gezicht of een ding dat je in een oogopslag herkent**, ook op het
  kleinste kaartje: de vlieger, de hond van de post, de iglo, de zon. Elke maat is
  apart getekend.
- **Boven op het kaartje zie je hoe het ervoor staat:** niets is nieuw, je eigen dier
  kijkt over de rand als je bezig bent, een strik is uit, een wolkje met een pijl moet
  nog opgehaald worden, een grijs wolkje kan nu niet omdat er geen internet is.
  Niets zit op slot.
- **Het dal wisselt mee van jaargetijde**, meteen en zonder internet. Daarvoor
  verhuisden de titelplaten van herfst, winter en lente naar het eerste pakket. Een
  eerste bezoek was toen 11,0 miljoen bytes; sinds 24 december 2026 is het 9,7. De code
  van een speelvorm zit nu in het pakket van zijn verhaal, scripts gaan zonder
  commentaar mee en platen worden op volle kracht ingepakt. Er ziet niets anders uit.
- **Weinig knoppen.** "Spelletjes" en "Voor grote mensen" staan klein onderaan. Je
  dier staat linksboven, recht van voren getekend zoals zijn portret (een ander dier, of je andere spellen als er meer zijn).
  Opnieuw beginnen is het rondje in de grote knop, en vraagt eerst of dit spel
  bewaard moet worden. "Nog even rondlopen" en het eerste feest zitten achter
  "Speel nog eens".
- Een verhaal dat af is komt er vanzelf bij; zes passen er op het kleinste scherm.

## Wachten: een eerlijke laadbalk en letters in de wind (eigenaar, 24 december 2026)

"De laad balk staat heel lang op 1% en gaat daarna direct naar vol het voelt niet heel
goed op large snelheid. En voeg een minigame bij het laadscherm toe."

- **De balk stond stil bij elke nieuwe uitgave.** De pagina haalde die eerst ongemerkt op,
  en pas daarna begon de balk. Nu vertelt elke stap wat er binnen is: een nieuwe versie, de
  grote bestanden, en het starten zelf. De balk gaat nooit terug, ook niet als de pagina
  zichzelf herlaadt. Schiet een nieuwe versie op een trage lijn niet op, dan begint de oude
  meteen en komt de nieuwe onder het spelen binnen.
- **Komma's oren net zo.** Het spraakmodel is 40 MB. De klavertjes lopen nu vloeiend vol, ook
  als het model al op het toestel ligt.
- **Intussen vang je letters.** Letters waaien voorbij, en met een tik vang je ze op volgorde
  tot het woord er staat. Een andere letter wiebelt en waait door: er is geen fout en geen
  klok. De woorden komen uit Klaverdal en worden langzaam langer.
- **Je woord mag altijd af.** Is alles binnen terwijl het kind bezig is, dan wacht het verhaal
  op dat ene woord, of op de knop Verder. Speelt er niemand, dan wacht er ook niets.
- Het spelletje zit in de pagina en niet in Godot (`spel/web/letterwind.js`, 10 kB): het
  eerste wachten is juist voordat Godot er is. Op een vlugge lijn komt het niet, want dan
  is het laden zo voorbij.

## Kan het luisteren sneller? (eigenaar, 27 december 2026)

De vraag: sneller, maar niet slechter verstaan. Gemeten op 1280 beurten van echte kinderen (alleen op de machine van de eigenaar), met de regels van het spel
erachter. De uitkomst, kort; de getallen staan in `oor/LEESMIJ.md`.

- De herkenner luistert op twee manieren tegelijk: een snelle eerste gok per stukje geluid, en om de drie tienden van een seconde alles opnieuw. De eerste
  gok kost het meeste rekenwerk. Hem weglaten halveert het rekenwerk, maar levert op een telefoon maar 0,07 s per woord op en er kleurt dan een half punt
  minder van wat het kind las (bij een heel zachte stem een punt). Dat is niet gedaan.
- Vaker alles opnieuw doen maakt het 0,1 s sneller, maar dan kleurt er vaker een woord dat het kind niet las. Ook niet gedaan.
- Wel gedaan: een toestel dat de eerste gok niet bijhoudt liet hem al vallen, maar pas na een seconde en bij elke zin opnieuw. Het oor onthoudt dat nu. Op
  zo'n traag toestel kleuren woorden 0,2 tot 0,3 s eerder. Op een toestel dat het bijhoudt verandert er niets.
- Wat er verder aan wachten is, is met opzet: een lidwoord wacht 0,6 s en het laatste woord 0,4 s, omdat de herkenner die het vaakst te vroeg opschrijft.

## Het laatste woord: geel tot het is goedgekeurd (eigenaar, 28 december 2026)

De eigenaar, na het spelen: het luisteren is vlot, maar het laatste woord blijft vaak lang staan, en dan voelt het alsof het spel is vastgelopen. Zijn
voorstel: laat het woord alvast zien als gelezen, in het geel, zolang het nog wordt goedgekeurd.

Gemeten op de opnames van echte kinderen (alleen op de machine van de eigenaar) zijn er drie soorten beurten. De getallen staan in `oor/LEESMIJ.md`.

- **Het oor hoort het laatste woord** (ruim drie van de vier beurten). Het wacht dan nog 0,4 s of het woord blijft staan, en pas daarna kleurde het,
  tegelijk met het feestje. Tot dan zag het kind niets: een halve tel op een snelle pc, een hele tel op een telefoon. Nu loopt er meteen een gele balk
  over het woord, en wordt het daarna blauw. Dat scheelt 0,36 s wachten zonder beeld.
- **Het oor verstaat het laatste woord niet, maar hoort wel dat het kind doorlas** (een op de negen). De zin is dan uit na 1,7 s stilte. Ook daar
  loopt nu de gele balk, vanaf 0,4 s stilte tot de zin is goedgekeurd.
- **Het oor hoort na het voorlaatste woord niets meer dat op lezen lijkt** (een op de acht). Dan denkt het dat het kind nadenkt, en wacht het
  vijf tellen; na twee tellen gloeit het woord roze. Dit is niet veranderd. Het is een afweging: korter wachten breekt een kind af dat echt nog nadenkt
  over het laatste woord. De knop Klaar is er voor wie niet wil wachten.

Het geel is alleen beeld. Welke woorden tellen en wanneer een zin af is, is precies zoals het was; op de opnames is het verstaan gelijk gebleven. Op een
donker blad is gelezen al geel: daar komt eerst de gele streep onder het woord, en worden de letters geel als het is goedgekeurd.

**Een laadbalk (eigenaar, dezelfde avond).** Het geel stond er eerst in een keer en bleef dan stil staan. De eigenaar vroeg om een lichte animatie,
als een laadbalk die over het woord loopt van het moment dat het gelezen is tot het is goedgekeurd. Zo is het nu (`spel/ui/leeszin.gd`):

- er staat meteen een dunne gele baan over het hele woord;
- die loopt gelijkmatig vol, van links naar rechts. Als het oor het woord heeft duurt dat 0,36 s: gemeten ligt er 0,31 tot 0,40 s tussen het geel en
  het goedkeuren (negen van de tien beurten, op de pc en op telefoonsnelheid gelijk). Wacht het spel op stilte, dan duurt het 1,3 s, precies tot de
  zin uit is;
- er loopt een schuine glans over de balk, elke 0,9 s opnieuw. Ook een volle balk staat dus nooit stil;
- wordt het woord goedgekeurd, dan loopt de balk in een keer vol en gaat hij weg onder de blauwe letters.

Met `?rust=1` (zonder overgangen, voor de proeven) staat de volle balk er meteen, zonder beweging.

Wat het geel soms doet: bij een op de honderd beurten komt het voor het woord gezegd is en gaat het weer weg (een derde tel), omdat de herkenner het
woord al opschreef. Er is geen kleur voor fout; er verdwijnt alleen iets dat er net stond.

## Liggend: een opengeslagen boek (24 december 2026)

Een tablet op zijn kant en een laptop lieten eerst een smalle staande kolom zien, met
aan weerskanten twee derde van het scherm leeg. Nu is het spel daar een opengeslagen
boek: links ligt de plaat, zo hoog als het scherm, en rechts de bladzij waar het kind
leest, zo breed als een telefoon. Is het scherm breder, dan ligt het boek op een
houten tafel.

- **Wat er gebeurt zie je links, wat je leest en doet staat rechts.** Er ligt niets
  over de plaat. Terwijl het kind leest ziet het dus het hele plaatje, en de letters
  zijn even groot als op een telefoon. De tas, de kaart en het plakboek liggen ook
  rechts; een spelletje speelt links, met zijn uitleg rechts.
- **Rechtop is er niets veranderd.** Dat blijft het belangrijkste formaat: alles wat
  liggend anders is geldt alleen als het boek open ligt, en de foto's van voor en na
  de verbouwing zijn punt voor punt vergeleken.
- **Draaien mag altijd**, midden in een zin of een spelletje. Er gaat niets verloren.
- **Een muis kan alles wat een vinger kan.** Op een laptop zijn Enter en spatie de knop
  Verder (voorlezen sla je er niet mee over), en sluit Escape een blad.
- **Wie praat zie je twee keer:** groot op de bladzij, en links op de plaat, met een
  hupje en een wolkje. Is het in de plaat avond, nacht of donker, dan is de bladzij dat ook.
- Een liggende telefoon is te laag voor een boek en vraagt om hem te draaien. Een
  scherm dat bijna vierkant is houdt de staande kolom.

| scherm | plaat | bladzij | tafel aan elke kant |
|---|---|---|---|
| iPad, 1024 x 768 | 480 x 640 | 356 | 8 |
| iPad Air, 1180 x 820 | 480 x 640 | 424 | 8 |
| Android-tablet, 1280 x 800 | 480 x 640 | 456 | 44 |
| Chromebook of laptop, 1366 x 768 | 540 x 720 | 452 | 144 |

Aan elke kant is dus altijd minstens een randje kaft te zien. De maten zijn eenheden van het spel: op een telefoon is het scherm er 360 breed.

## Visuele richtingen (2026-12-20): gekozen is 5, pastel pixels

**Keuze van de eigenaar (2026-12-20): richting 5, de pastel pixelstijl van het
rekenspel.** Wat daaruit volgt:

- De dieren en meubels komen uit het rekenspel (`../rkn`, `Art.zet_stijl("pixel")`),
  gebakken tot losse PNG's met `docs/richtingen/bron/bak.gd`. Een nieuwe plek is
  vooral bestaande modellen neerzetten.
- **Techniek (keuze van de eigenaar, 2026-12-20): Godot, zoals het rekenspel.**
  De dieren, poses, kleding en meubels werken daar al, met lopen en animatie.
  De spraakherkenning draait in JavaScript in de pagina eromheen en praat met
  Godot via een brug. Geheugen is geen bezwaar: de webexport van het rekenspel
  is ongeveer 41 MB (13 MB over de lijn), het spraakmodel 650 tot 1300 MB. Hoeveel
  geheugen beide samen op de S23 gebruiken is niet gemeten.
- Nog op te lossen in deze stijl: de dieren hebben geen pratende mond en weinig
  uitdrukking. Praten moet dus anders te zien zijn (wippen, een ballon die
  meekleurt, een groter portret van het dier naast de ballon).

Zes proefplaatjes van hetzelfde spelmoment (Vos de bakker mist zijn taart,
staand, 360×780 punten) staan in `docs/richtingen/`; `overzicht.png` toont ze
naast elkaar. Het zijn schetsen, geen spel.

| nr | richting | hoe het gemaakt wordt | nieuwe plek of nieuw dier | techniek |
|---|---|---|---|---|
| 1 | Tekenfilm: dikke lijnen, felle kleuren | vectortekening (SVG) in code | het duurst van de getekende: elke kromme lijn valt op | webpagina |
| 2 | Kijkdoos van uitgeknipt papier | SVG-vormen met schaduw, papierkorrel als plaatje | goedkoop: eenvoudige vormen, lagen achter elkaar | webpagina |
| 3 | Prentenboek: waterverf en potlood | SVG met filters, vooraf omgezet naar plaatjes | plek gaat, bewegen is lastig (de verf "zwemt") | webpagina |
| 4 | Blokjes van het rekenspel | bestaande modellen, kaal gebakken tot PNG | het goedkoopst: zes dieren en ruim 150 meubels bestaan al | Godot, of de platen in een webpagina |
| 5 | Pastel pixels van het rekenspel | dezelfde modellen, andere bakstijl | als 4 | als 4 |
| 6 | Vlakke vormen: cirkels en driehoeken | SVG in code | goedkoop, maar het minst eigen | webpagina |

Wat de proef opleverde:

- De platen van het rekenspel zijn zonder export te bakken naar losse PNG's
  (`docs/richtingen/bron/bak.gd`, draaien met `godot --headless --path
  ../rkn/godot/dierenhotel --script <pad>/bak.gd`). Richting 4 en 5 kunnen dus
  ook in een gewone webpagina, zonder Godot op de telefoon.
- De dieren van het rekenspel lopen op vier poten en hebben een klein gezicht:
  geen pratende mond, weinig uitdrukking. Voor een spel dat om praten draait is
  dat het grootste nadeel van 4 en 5.
- De papierkorrel en de waterverf zijn filters die op een telefoon te zwaar
  zijn om live te rekenen. Ze moeten één keer naar een plaatje.
- De lettertypen in de plaatjes zijn wat op de computer stond, geen keuze.

**Aanbeveling: richting 2, de kijkdoos van papier, als gewone webpagina.**
Uitgeknipte vormen zijn precies wat code goed kan tekenen; een scheve rand
hoort erbij. De lagen van een kijkdoos passen bij een staand scherm en bij
rondklikken. De dieren staan rechtop met een groot gezicht, dus praten en
schrikken is te zien. En een webpagina laat het geheugen aan het spraakmodel.
Tweede keus: richting 1, die het dichtst bij een getekend avontuur uit de
jaren negentig zit, maar het meeste tekenwerk vraagt.

De bron van de plaatjes staat in `docs/richtingen/bron/` (`maak.js` bouwt de
pagina, `foto_alle.js` legt hem vast met Playwright; ze verwachten de gebakken
platen in een map `platen/` ernaast).

## Nog te beslissen

- Welke telefoon en welke tablet precies (merk, model, Android-versie)? Dat
  zegt of WebGPU er is en hoeveel geheugen er is.
