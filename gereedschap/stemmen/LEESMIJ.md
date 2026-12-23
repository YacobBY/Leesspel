# De stemmen en de losse woorden

Uit zichzelf praten de dieren dierentaal (`gereedschap/geluid/taal.py`) en leest het kind zelf wat ze zeggen. Wie in "Voor grote mensen" een gewone stem kiest, hoort elke figuur zijn
zinnen zeggen. Los van die keuze is er leeshulp: het spel spelt een woord voor, letter voor letter (haa, ee, tee), en zegt dan het woord. Alles is vooraf ingesproken door een spraakmodel dat hier op
de computer draait (VoxCPM2 van OpenBMB, code en gewichten Apache-2.0). Er is geen mens opgenomen en geen bestaande stem nagedaan: elke stem is ontworpen uit een omschrijving. Er gaat geen
tekst en geen geluid naar buiten.

    gereedschap/stemmen/inrichten.sh         # een keer: Python-omgeving en modellen, ongeveer 18 GB in tmp/stemmen/werk (buiten git)
    gereedschap/stemmen/maak.sh lijst        # wat ontbreekt er, of welke tekst veranderde?
    gereedschap/stemmen/maak.sh              # maak precies dat, en zet het in spel/verhaal/aflevering1/stemmen/
    gereedschap/stemmen/maak.sh aflevering4  # hetzelfde voor een andere aflevering; meer mag ook, en `alles` = elke aflevering
    gereedschap/stemmen/maak.sh keur         # luister alles nog eens na zoals het in het spel zit; `--proef 60`: zestig zinnen per aflevering
    ... --ver                                # hetzelfde, maar rekenen op een andere machine (STEMMEN_MACHINE, een ssh-naam, in ~/.config/leesspel.env; zie ../instellingen.sh)
    ver.sh start <eenheid> herkans.py lijst.json   # op die machine: meer pogingen voor de paar zinnen die de keuring niet goed vindt
    gereedschap/stemmen/brok.sh              # haal op wat daar al klaar is en zet het vast in het spel, terwijl hij doorwerkt
    ver.sh start <eenheid> taaloor.py <map> <uitkomst.json>     # luistert of er in de dierentaal echt niets te verstaan is

Nodig: een NVIDIA-kaart met 12 GB vrij, `uv`, `ffmpeg`, `node`. Tekst veranderd? Draai `maak.sh`: elke regel heeft een kenmerk (tekst, uitspraak,
ankerstem, ankertempo), en alleen regels met een ander kenmerk worden opnieuw gemaakt. Oude bestanden ruimt hij zelf op.

Het gaat in stukken van `STEMMEN_STUK` regels, ongeveer tien minuten. Na elk stuk staat wat klaar is in het spel en is de kaart even vrij: wie op het slot wacht komt er dan tussen.
`STEMMEN_TUSSEN` is een commando dat voor elk stuk draait en mag wachten. Gestopt? Hetzelfde commando gaat verder. De teksten mogen uit een andere werkmap komen,
de opnames landen altijd hier: `STEMMEN_VERHAAL=<werkmap>/spel/verhaal gereedschap/stemmen/maak.sh --ver aflevering3`. Op een 4090 kost een zin ongeveer negen seconden (twee naast elkaar, gemiddeld vijf pogingen).

## Wat er gebeurt

1. `regels.py` zoekt op wat er een opname nodig heeft: wat de figuren zeggen (`dier`, elk met zijn eigen stem), de kaartjes (`kind`, door Komma; ze klinken alleen als het kind tikt in plaats
   van leest), de klikgrapjes (`grap`, door Komma), en elk woord uit de zinnen die het kind leest los (`woord/<woord>`). Bij aflevering 1 horen ook de 27 letternamen (`letter/<letter>`). Welke woorden dat laatste zijn staat in `schermen.py`: kaartjes, leesdingen, de titel, het plakboek, en wat de
   speelvormen zelf maken (`spelzinnen()` leest de zinnen van een los te spelen spelletje uit zijn eigen bestanden); namen die het kind kiest worden met elke waarde uit `dal.json` ingevuld. Komt er een speelvorm bij die zinnen maakt, zet hem dan daar bij. `BALLON = 1`: ook alle woorden uit de
   ballonnen van de dieren, want die kan het kind ook aantikken. `GRAP = 1`: ook de woorden uit de klikgrapjes, want een ballonnetje in de wereld is net zo goed aan te tikken.
   `LOS = 1`: ook die alleen in de losse spelletjes staan, buiten een verhaal. Dat laatste staat nu uit; zonder opname zegt de Nederlandse stem van het toestel zo'n woord. Wat een speelvorm of het plakboek zelf maakt, en een bord met meer regels, krijgt wel zijn losse woorden maar geen hele zin.
   Een zin met een gekozen naam (`{wagon} vertrekt nooit.`) krijgt een opname per waarde: `<zin-id>.<waarde>.ogg`, de waarde zoals het dal hem bewaart (`.trage_slak`, `.goud`). Meer dan negen, dan
   blijft die zin dierentaal. Dat blijven ook: wie geen anker heeft, gesnurk ("Zzz"), en een grapje dat onder een voorwaarde iets anders zegt (het spel kent alleen het id).
2. `maak.py` spreekt elke zin een paar keer in. Elke poging wordt eerst afgewerkt (geen aanloop, een te lange pauze korter, volume op
   -20 LUFS) en dan teruggeluisterd door Whisper large-v3. Schoon is: elk woord terug gehoord, niet afgekapt, geen los geluid ervoor of
   erna, de stem lijkt op zijn anker, en het ritme klopt (hieronder). Uit drie schone pogingen blijft de natuurlijkste (UTMOS) met het
   beste ritme; een opname die van zichzelf goed loopt gaat voor een die ingekort moest worden. Lukt het niet, dan tot twaalf pogingen, en
   daarna de minst slechte: die staat in `gemaakt/` met `fout`, `mis` of `ritmemis`, en moet een mens beluisteren.
3. Daarna luistert tinyasr, het oor van het spel, dat de zin niet kent. Zijn eerste oordeel (`tiny1`) telt als eerlijke tweede meting; hoort
   hij iets anders, dan mag een andere schone poging het overnemen (`tiny`).
4. Losse woorden gaan in rijtjes van vier ("Wind. Kaas. Bij. Huis."), daarna geknipt op de stiltes. Helemaal alleen zegt het model een woord
   minder vast, en dan weet ook de luisteraar de taal niet (hij hoort "bay" voor bij). Vanaf het zevende rijtje staat een woord dat niet lukt alleen
   tussen duidelijke buren ("Huis. Te. Kaas."). Lukt een woord in veertien rijtjes niet, dan komt er
   geen bestand: liever geen stem dan een verkeerd woord.
5. De letternamen staan in `tekst.py`: aa bee see dee ee ef gee haa ie jee kaa el em en oo pee kuu er es tee uu vee wee iks ij zet. De losse y heet "Griekse ij", want "ij" is al de naam van de ij in "wijn"; in de
   afleveringen komt hij nu niet voor. Losse letters leest het model graag op zijn Engels ("Dee" wordt die, "Kuu" wordt koe, "Gee" wordt sjee). Daarom komt er een Nederlands woord met die klank voor: "Deur. Dee. Soep. See.",
   ook rijtjes van vier dus. Elke naam komt 24 keer langs, een zwakke 48 keer. `letters.py` keurt ze: Whisper hoort eerst een gewone zin van dezelfde stem en kiest dan uit de 27 namen en zestien lastige woorden (zee, die, koe),
   en de klinker wordt gemeten naast die van rijmwoorden uit het spel (zee, bij, wie). Zeggen die twee iets anders dan de bedoeling, dan valt de poging af. Uit de rest wint wat zeker verstaan is, natuurlijk klinkt, en even
   lang en even hoog is als de andere letters, want ze klinken achter elkaar. Alle pogingen blijven liggen in `WERK/uit/letter/keus/`: wie er een beter vindt zet die als `WERK/uit/letter/<letter>.flac` neer en draait
   `pak.py`. tinyasr schrijft bij een goede bee, dee of jee vaak "B", "Day" of "Yay": dat zegt niets. Een woord van een letter ("Het is een k.") krijgt dezelfde opname.
6. `pak.py` maakt er Ogg Vorbis van (24 kHz, mono). Een zin die ook na twaalf pogingen niet elk woord goed heeft, afgekapt is of buiten het ritme loopt krijgt geen bestand (`geen` in `gemaakt/`): daar
   praat de figuur dierentaal. Alles wordt eerst klaargezet en dan in een keer verwisseld: wie het spel intussen bouwt treft nooit een half
   brok. In `gemaakt/<aflevering>.json` staat per regel het kenmerk en alles wat er gemeten is.
7. `keur.py` controleert de bestanden zelf nog eens, los van stap 2: ontbrekend, vorm, volume, lange stilte, afgekapt, ritme, en elke naam apart. Per letter zegt hij welke van de 27 namen er te horen is.

## Het ritme (van hele zinnen)

`ritme.py` legt de bekende tekst op het geluid (wav2vec2, Apache-2.0) en meet per grens tussen twee woorden hoe lang het stil is, en per
zinsdeel hoe vlot het gaat. `ritme_ijk.py` deed hetzelfde bij echte voorlezers (CML-TTS, 11 lezers, 623 fragmenten; FLEURS, 69 zinnen);
de uitkomst staat in `ritme.json`:

| | echte voorlezers (5 % / midden / 95 %) | regel voor ons |
|---|---|---|
| lettergrepen per seconde, zonder de pauzes | 3,6 / 5,1 / 6,5 | per figuur, zie `vlot` |
| `vlot` | 3,5 / 4,7 / 5,9 | `snel` in `figuren.json`; Roest 4,3 tot 5,2 |
| pauze na een punt | 0 / 0,43 / 1,29 s | 0,20 tot 0,47 s |
| pauze na een komma | 0 / 0,17 / 0,63 s | hoogstens 0,28 s |
| voor "en", "maar", "met" ... zonder komma | 0 / 0 / 0,22 s | hoogstens 0,17 s |
| ergens anders in de zin | 0 / 0 / 0,07 s | hoogstens 0,12 s |
| aanloop | | hoogstens 0,05 s |

`vlot` is lettergrepen per seconde zonder de pauzes, omgerekend naar een gewone zin: "geen meel, geen taart" kost elke lezer meer tijd per
lettergreep dan "wapperen niet". 4,5 is zo vlot als de gewone voorlezer. Voor een grap aan het eind ("Bijna.", "Meestal.", "Grapje.")
wacht de verteller iets langer (rond 0,5 s) dan voor het zinnetje ervoor (hoogstens 0,3 s).

Het model doet niet alleen de stem maar ook het ritme van het ankerfragment na. In het anker van Roest zaten stiltes van 0,8 tot 1 s, en
dus ook in al zijn zinnen. Daarom krijgt het model het anker zonder lange stiltes (`strak()`), en bij `ankertempo` in `figuren.json` iets
vlotter of rustiger. Praat een anker juist door zijn punten heen (Tuur, de molenaar), dan doen alle zinnen dat; `ankers.py rust <figuur>` zet daar stilte van de opname zelf tussen. De zinnen zelf worden nooit versneld of vertraagd. Wat niet hielp: een stijlomschrijving erbij (klinkt minder
natuurlijk), en rekken met `rubberband` in plaats van `atempo` (natuurlijkheid van 3,6 naar 2,6).

## Een stem kiezen of veranderen

`figuren.json` heeft per figuur een paar omschrijvingen (Engels, dat snapt het model het best), een ankerzin in zijn karakter, en de
toonhoogte en het tempo waar hij moet zitten (`tempo` voor het zoeken, `snel` voor de zinnen, zie Het ritme). `ankers.py zoek <figuur>` ontwerpt stemmen, meet ze, en laat de beste acht vijf echte zinnen
zeggen (`proefzinnen.json`). `ankers.py klank` laat de beste vier rijtjes woorden met lastige Nederlandse klanken zeggen (ij, ui, eu, g,
sch): daar kan de luisteraar niets raden, dus een stem met een vreemd accent valt door de mand. `ankers.py ritme` meet hoe die stemmen
lopen. `ankers.py kies` kiest over alle figuren heen, zo dat ze ook van elkaar verschillen; wie al een anker heeft ligt vast. Kijk zelf nog even of het klopt: een stem
met dezelfde toonhoogte als een ander is moeilijker uit elkaar te houden dan het getal zegt (daarom kregen Tinus, Schildje en Oli een andere dan de eerste keus). `kies.py` maakt
`tmp/stemmen/kies.html`: per figuur drie stemmen naast elkaar. Een andere stem gebruiken: zet zijn opname als `ankers/<figuur>.flac` neer
(48 kHz, precies de ankerzin) en draai `maak.sh`; alleen die figuur wordt opnieuw gemaakt.

`uitspraak.json`: hoe het model een woord te lezen krijgt als het de gewone spelling verkeerd zegt ("Hihi" wordt "hie hie"), en welke
schrijfwijzen hetzelfde klinken. De tekst in beeld verandert daar niet door.

## Hoe het spel ze gebruikt

- `Geluid.stem("<zin-id>")` speelt met de gewone stem aan `spel/verhaal/<aflevering>/stemmen/<zin-id>.ogg`, en anders dierentaal. Een zin zoekt het alleen in de map van de aflevering zelf: dezelfde
  grapjes zeggen elke keer iets anders. Zo'n map is dus compleet; wat al in een andere aflevering zit wordt daar niet opnieuw voor ingesproken maar overgenomen.
- `Voorzeg.klink("woord/vlieger", "vlieger")` speelt `Geluid.stem("woord/vlieger")`: `spel/verhaal/<aflevering>/stemmen/woord/vlieger.ogg`. Is dat er niet, dan zegt een Nederlandse stem van het toestel het;
  is die er ook niet, dan lichten alleen de letters op.
- `Geluid.stem("letter/h")` speelt de naam van een letter: altijd uit de map van aflevering 1, `letter/a` tot en met `letter/z` en `letter/ij`. Er zit geen stilte voor, dus het oplichten loopt gelijk.
- Het klinkt ook als de dierengeluiden uit staan, maar niet als al het geluid uit staat.
- Aftiteling: "De gewone stem en de losse woorden: VoxCPM2 (OpenBMB, Apache-2.0), door een computer." De makers vragen om dat laatste erbij te zeggen.

## Losse pakketten

De zinnen zitten per plek in `stem-<aflevering>-<plek>.pck.gz`; `spel/kern/stemmen.gd` haalt ze alleen op als de gewone stem aan staat, en uitzetten ruimt ze op. Een opname waarvan de tekst in
`gemaakt/` niet die van het verhaal is gaat niet mee (`gereedschap/spel/toets_pakketten.mjs` zegt welke).

De woorden en de letternamen zitten niet in de `.pck`. `export.sh` maakt er een pakket van (`woorden-aflevering1.pck.gz`; `spel/pakketten.json` zegt wat waarin zit), en `spel/kern/verhaal.gd` haalt dat op als het verhaal begint (`Pakket.zorg`).
De nieuwe woorden van een latere aflevering zitten in haar eigen pakket (`p-afl2`); wat al bij aflevering 1 hoort hoeft er daar niet nog eens in, want `Geluid` zoekt ook daar.
Het zoekt niet in andere afleveringen: een woord dat in 2 en in 4 nieuw is ligt dus bij allebei (het wordt een keer ingesproken).
Daarna staat het in de opslag van de browser, dus het werkt ook zonder internet. Aflevering 1: 1089 woorden en 27 letternamen, 6,2 MB los, 2,7 MB als pakket.

## Valkuilen

- `HTTPRequest.download_file` schrijft in de browser niets (Godot 4.7.2). Vandaar dat `pakket.gd` het antwoord zelf wegschrijft.
- `AudioStreamPlayer.get_playback_position()` loopt in de browser tot een seconde achter; het geluid zelf begint binnen 0,06 s (gemeten).
- Whisper en tinyasr schrijven soms iets anders op dan er klinkt ("Soes" wordt "Zoes"). Kijk in `gemaakt/` naar `gehoord` voor je denkt dat
  een zin fout is, en luister zelf.
- De natuurlijkheid (UTMOS) is een schatting door een model dat geen tekenfilmstemmen kent. Heel hoge kinderstemmen scoren er slecht, en
  klonken ook vaker geknepen; hou een stem onder ongeveer 400 Hz.
- Hetzelfde zaad geeft op dezelfde kaart hetzelfde geluid, op een andere kaart niet precies.
