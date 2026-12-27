# Onze wijziging op tinyasr

[tinyasr](https://github.com/dkaraush/tinyasr) (GPL-3.0-or-later) kan gestuurd worden met tekst die het mag verwachten
(`tinyasr_session_set_context`), maar dat is bedoeld voor zeldzame namen: gewone woorden gooit het er zelf uit, en bij `beam` 1 doet
het niets. Voor een leesspel moeten juist alle woorden van de zinnen op het scherm meetellen, ook "de", en op volgorde.

`verwacht.patch` (tegen commit `27a9038d667b49350b529dfcadb45c210f98be75`) voegt een functie toe:

    void tinyasr_session_set_expected(tinyasr_session *s, const char *sentences, float strength);

- `sentences`: de zinnen, met `\n` ertussen; samen hoogstens 128 woorden, de rest telt niet mee. `strength` 0 = de afgestelde sterkte.
- Een woord uit de zinnen krijgt een steuntje bij het zoeken, het woord dat aan de beurt is het meest. Andere spraak wordt nog
  steeds herkend. Hoofdletters, accenten en leestekens doen er niet toe.
- In de zelfgemaakte stilte na het geluid krijgt een woord niets. In een stilte in de opname wel, en dan schrijft de herkenner na een paar tellen soms zelf
  het volgende woord op. Dat vangt `../beurt.js` af. In de herkenner zelf (geen steun waar de spraakmelder niemand hoort) kan ook, maar die mist korte losse
  woorden: een kind dat woord voor woord las moest dan vaker opnieuw (gemeten 22 december 2026).
- Waar een lidwoord staat (de, het, een, die, dat, dit, deze) krijgen ze alle zeven evenveel, en wie een ander leest is daarna op dezelfde plek in de
  zin. Zo beslist het geluid welk het was, en niet de verwachting. Zinnen met de andere lidwoorden erbij geven kan ook, maar dan verwacht hij na
  een verwisseling ook de rest van die andere zin, en het kost woorden van de 128.
- Zonder verwachte tekst is alles precies zoals het was (nagegaan: 596 van 596 opnames gelijk).
- Afgesteld en gemeten met `beam` 2. Het nieuwe deel staat in `src/volg.rs`, met eigen eenheidstoetsen.

| op 149 korte opnames van echte kinderen (meetbank, niet gebruikt bij het afstellen) | eerst | nu |
|---|---|---|
| gelezen woorden die kleuren | 75,8 % | 90,7 % |
| woorden die kleuren terwijl het kind iets anders leest | 4,4 % | 6,7 % |

Dat was nog zonder de gelijke lidwoorden; wat die doen staat in `../LEESMIJ.md` onder Gemeten.

## Een beurt zonder stroompas

Een sessie van tinyasr luistert op twee manieren tegelijk: een stroompas die elk stukje geluid meteen verstaat, en om de 0,32 s een volledige pas over
alles. Houdt een toestel ze niet allebei bij, dan laat de sessie de stroompas zelf vallen, maar pas na een tel geluid. Een leesbeurt is een paar tellen en
elke beurt is een nieuwe sessie: zo'n toestel liep dus bij elke zin eerst achter. De patch voegt daarom twee functies toe (27 december 2026):

    void  tinyasr_session_no_stream(tinyasr_session *s);      // voor het eerste geluid: deze sessie begint zonder stroompas
    float tinyasr_session_stream_load(tinyasr_session *s);    // wat de stroompas hier kost: 0,3 = 30 % van de tijd; oneindig = de sessie liet hem vallen; -1 = onbekend

Zonder `tinyasr_session_no_stream` doet een sessie precies wat ze deed (nagegaan op 12 opnames, 814 stukjes geluid, met verwachte tekst: elke gebeurtenis
gelijk, gewone en relaxed bouw). Wanneer het oor hem gebruikt staat in `../tinyasr-werker.js` (`STROOM_DUUR`), wat het doet in `../LEESMIJ.md`.

## Opnieuw bouwen

Alleen nodig als de patch verandert; de gebouwde bestanden staan in `oor/lib/`.

    oor/tinyasr/bouw.sh             # haalt zo nodig Rust (in tmp/rust, ~1 GB) en de bron, bouwt, vervangt oor/lib/ en oor/bestanden.js
    oor/tinyasr/bouw.sh --toets     # bouwt en vergelijkt: komt er byte voor byte uit wat er in oor/lib/ staat?
    oor/tinyasr/bouw.sh --proef     # draait ook de eenheidstoetsen van tinyasr

De bouw duurt ruim een minuut en is herhaalbaar: vaste bron, vaste Rust (`nightly-2026-12-21`). De patch wijzigen: pas hem toe op een
kloon van die commit, verander de bron, en zet `git diff` weer in `verwacht.patch`.

Bronvermelding en licenties staan in `BRON.txt`; dat bestand gaat mee met elke uitgave.
