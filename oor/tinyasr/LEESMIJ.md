# Onze wijziging op tinyasr

[tinyasr](https://github.com/dkaraush/tinyasr) (GPL-3.0-or-later) kan gestuurd worden met tekst die het mag verwachten
(`tinyasr_session_set_context`), maar dat is bedoeld voor zeldzame namen: gewone woorden gooit het er zelf uit, en bij `beam` 1 doet
het niets. Voor een leesspel moeten juist alle woorden van de zinnen op het scherm meetellen, ook "de", en op volgorde.

`verwacht.patch` (tegen commit `27a9038d667b49350b529dfcadb45c210f98be75`) voegt een functie toe:

    void tinyasr_session_set_expected(tinyasr_session *s, const char *sentences, float strength);

- `sentences`: de zinnen, met `\n` ertussen; samen hoogstens 128 woorden, de rest telt niet mee. `strength` 0 = de afgestelde sterkte.
- Een woord uit de zinnen krijgt een steuntje bij het zoeken, het woord dat aan de beurt is het meest. Andere spraak wordt nog
  steeds herkend. Hoofdletters, accenten en leestekens doen er niet toe.
- Een woord dat pas na het echte geluid zou beginnen krijgt niets: anders leest de herkenner zelf verder in de stilte.
- Zonder verwachte tekst is alles precies zoals het was (nagegaan: 596 van 596 opnames gelijk).
- Afgesteld en gemeten met `beam` 2. Het nieuwe deel staat in `src/volg.rs`, met eigen eenheidstoetsen.

| op 149 korte opnames van echte kinderen (meetbank, niet gebruikt bij het afstellen) | eerst | nu |
|---|---|---|
| gelezen woorden die kleuren | 75,8 % | 90,7 % |
| woorden die kleuren terwijl het kind iets anders leest | 4,4 % | 6,7 % |

## Opnieuw bouwen

Alleen nodig als de patch verandert; de gebouwde bestanden staan in `oor/lib/`.

    oor/tinyasr/bouw.sh             # haalt zo nodig Rust (in tmp/rust, ~1 GB) en de bron, bouwt, vervangt oor/lib/ en oor/bestanden.js
    oor/tinyasr/bouw.sh --toets     # bouwt en vergelijkt: komt er byte voor byte uit wat er in oor/lib/ staat?
    oor/tinyasr/bouw.sh --proef     # draait ook de eenheidstoetsen van tinyasr

De bouw duurt ruim een minuut en is herhaalbaar: vaste bron, vaste Rust (`nightly-2026-12-21`). De patch wijzigen: pas hem toe op een
kloon van die commit, verander de bron, en zet `git diff` weer in `verwacht.patch`.

Bronvermelding en licenties staan in `BRON.txt`; dat bestand gaat mee met elke uitgave.
