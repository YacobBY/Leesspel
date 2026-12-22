# De stemmen van de dieren

Elke zin die een figuur zegt is vooraf ingesproken door een spraakmodel dat hier op de computer draait (VoxCPM2 van OpenBMB, code en
gewichten Apache-2.0). Er is geen mens opgenomen en geen bestaande stem nagedaan: elke stem is ontworpen uit een omschrijving. Er gaat
geen tekst en geen geluid naar buiten.

    gereedschap/stemmen/inrichten.sh         # een keer: Python-omgeving en modellen, ongeveer 18 GB in tmp/stemmen/werk (buiten git)
    gereedschap/stemmen/maak.sh lijst        # wat ontbreekt er, of welke tekst veranderde?
    gereedschap/stemmen/maak.sh              # maak precies dat, en zet het in spel/verhaal/aflevering1/stemmen/
    gereedschap/stemmen/maak.sh keur         # luister alles nog eens na zoals het in het spel zit
    ... --ver                                # hetzelfde, maar rekenen op een andere machine (STEMMEN_MACHINE, een ssh-naam)
    ver.sh start <eenheid> herkans.py lijst.json   # op die machine: meer pogingen voor de paar zinnen die de keuring niet goed vindt
    gereedschap/stemmen/brok.sh              # haal op wat daar al klaar is en zet het vast in het spel, terwijl hij doorwerkt

Nodig: een NVIDIA-kaart met 12 GB vrij, `uv`, `ffmpeg`, `node`. Tekst veranderd? Draai `maak.sh`: elke regel heeft een kenmerk (tekst,
uitspraak, ankerstem, ankertempo), en alleen regels met een ander kenmerk worden opnieuw gemaakt. Oude bestanden ruimt hij zelf op.

## Wat er gebeurt

1. `regels.py` haalt de regels op: wat de figuren zeggen en de zinnen van de klikgrapjes (`toets_inhoud.mjs --lijst`), de zinnen die het
   kind leest (door Komma, voor een getikt kaartje), de vaste zinnen uit `LeesRonde.VAST` die nog niet in de aflevering staan
   (`a1_vast_<soort>_<nr>`, door Komma), en elk woord uit de kindzinnen los (`woord/<woord>`, door Komma, voor het voorzeggen).
2. `maak.py` spreekt elke zin een paar keer in. Elke poging wordt eerst afgewerkt (geen aanloop, een te lange pauze korter, volume op
   -20 LUFS) en dan teruggeluisterd door Whisper large-v3. Schoon is: elk woord terug gehoord, niet afgekapt, geen los geluid ervoor of
   erna, de stem lijkt op zijn anker, en het ritme klopt (hieronder). Uit drie schone pogingen blijft de natuurlijkste (UTMOS) met het
   beste ritme; een opname die van zichzelf goed loopt gaat voor een die ingekort moest worden. Lukt het niet, dan tot twaalf pogingen, en
   daarna de minst slechte: die staat in `gemaakt/` met `fout`, `mis` of `ritmemis`, en moet een mens beluisteren. Een opname van voor de
   ritmeregel (zonder `ritme` in `gemaakt/`) wordt nagemeten: loopt hij goed, dan blijft hij, anders wordt de zin opnieuw ingesproken.
3. Daarna luistert tinyasr, het oor van het spel, dat de zin niet kent. Zijn eerste oordeel (`tiny1`) telt als eerlijke tweede meting; hoort
   hij iets anders, dan mag een andere schone poging het overnemen (`tiny`).
4. Losse woorden gaan in rijtjes van vier ("Wind. Kaas. Bij. Huis."), daarna geknipt op de stiltes. Helemaal alleen zegt het model een woord
   minder vast, en dan weet ook de luisteraar de taal niet (hij hoort "bay" voor bij). Lukt een woord in veertien rijtjes niet, dan komt er
   geen bestand: liever geen stem dan een verkeerd woord.
5. `pak.py` maakt er Ogg Vorbis van (24 kHz, mono) en schrijft `tijden.json`: per zin van een figuur `[[begin_ms, eind_ms], ...]`, een paar
   per woord van `tekst.split(" ")`. Alles wordt eerst klaargezet en dan in een keer verwisseld: wie het spel intussen bouwt treft nooit een half brok. In `gemaakt/<aflevering>.json` staat per regel het kenmerk en alles wat er gemeten is.
6. `keur.py` controleert de bestanden zelf nog eens, los van stap 2: ontbrekend, vorm, volume, lange stilte, afgekapt, ritme, en elke naam apart.

## Het ritme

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
vlotter of rustiger. De zinnen zelf worden nooit versneld of vertraagd. Wat niet hielp: een stijlomschrijving erbij (klinkt minder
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

- `Geluid.stem("<zin-id>")` speelt `spel/verhaal/<aflevering>/stemmen/<zin-id>.ogg`. Zo'n bestand wordt pas geladen als de zin klinkt.
- Voorzeggen: `Voorzeg.klink()` probeert eerst de woordtijd van de zin en dan `woord/<woord>`. Kindzinnen staan daarom met opzet niet in
  `tijden.json`: een woord dat uit een doorlopende zin geknipt is klinkt afgehakt, een los ingesproken woord niet.
- Aftiteling: "Stemmen gemaakt met VoxCPM2 (OpenBMB, Apache-2.0), door een computer." De makers vragen om dat laatste erbij te zeggen.

## Losse pakketten

De stemmen zitten niet in de `.pck`. `export.sh` laat `pakket.gd` er een pakket per deel van maken (`stemmen-<aflevering>-<deel>.pck.gz`), en `spel/kern/stemmen.gd`
haalt die op als het verhaal begint: eerst `begin` (het begin, de eerste plek, de vaste zinnen, de losse woorden), en pas als het kind verder loopt de plek waar het is en
`onderweg` (hints, dingen, borden). Zo blijft het eerste bezoek klein. Bij een volgend bezoek komt de rest er rustig achteraan, en dan werkt alles ook zonder internet.
Welke zin bij welke plek hoort leest `pakket.gd` uit `wonen` in `aflevering.json`; een nieuwe aflevering vraagt dus geen code. Is een deel er nog niet, of lukt het
ophalen niet, dan is er alleen tekst.

Aflevering 1 (22 december, 1314 bestanden): 13,2 MB aan losse `.ogg`, 9,6 MB aan pakketten; `begin` is 1,8 MB. Hogere Vorbis-kwaliteit is gemeten en gaf geen
beter verstaanbare zinnen, wel grotere bestanden.

## Valkuilen

- `HTTPRequest.download_file` schrijft in de browser niets (Godot 4.7.2). Vandaar dat `stemmen.gd` het antwoord zelf wegschrijft.
- `AudioStreamPlayer.get_playback_position()` loopt in de browser tot een seconde achter; het geluid zelf begint binnen 0,06 s (gemeten).
- Whisper en tinyasr schrijven soms iets anders op dan er klinkt ("Soes" wordt "Zoes"). Kijk in `gemaakt/` naar `gehoord` voor je denkt dat
  een zin fout is, en luister zelf.
- De natuurlijkheid (UTMOS) is een schatting door een model dat geen tekenfilmstemmen kent. Heel hoge kinderstemmen scoren er slecht, en
  klonken ook vaker geknepen; hou een stem onder ongeveer 400 Hz.
- Hetzelfde zaad geeft op dezelfde kaart hetzelfde geluid, op een andere kaart niet precies.
