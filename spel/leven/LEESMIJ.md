# Klein leven: een regel erbij zetten

`leven.json` zegt wat er op de plekken leeft als er niets gebeurt. Een regel erbij is genoeg, er komt geen code aan te pas. Het spel kiest elke 6 tot 15
seconden een regel die nu mag (hoogstens twee tegelijk, waarvan een die stilzit), en houdt zich stil bij een gesprek of het voorlezen. `test.sh leven` keurt het bestand.

```json
{"id": "egel", "soort": "egel", "vaak": 4, "nader": 36,
 "waar": {"grond": ["gras", "pad"], "gebied": ["bos", "heuvels"]},
 "wanneer": {"jaar": ["herfst"], "weer": ["droog", "blad"]},
 "doet": [["kom", "op"], ["keer", [2, 4], [["lus", ["snuffel", "rust"], 260, 1.5], ["loop", [20, 44]]]], ["loop", "uit"]],
 "schrik": [["beeld", "bol", 4], ["loop", "uit"]],
 "tik": [["beeld", "bol", 2.2], ["zeg", "Prik! Dat ben ik."]]}
```

Maten zijn kunstpixels (het beeld is 270 breed), tijden seconden, `[van, tot]` is ergens daartussen.

## De regel

| veld | wat |
|---|---|
| `id` | eigen naam; ook om op te schrijven dat het kind het zag |
| `soort` | een naam uit `soorten` (of een rijtje: dan loot het spel). Of in plaats daarvan `"wie": "maatje"` of `"speler"`: een eigen dier doet het |
| `vaak` | 1 (af en toe) tot 5 (graag) |
| `zeldzaam` | `true`: niet in de gewone rij. De kans groeit met elk bezoek zonder; de helft van de kinderen ziet zoiets binnen 45 bezoeken (een of twee afleveringen). Het begint als het kind 3 s stilstaat. Loopt het door, dan komt het op de volgende plek; wat het kind nog niet zag gaat voor |
| `rustig` | `true`: het zit of kruipt lang op een plek (slak, kat achter het raam). Daarvan is er hoogstens een, dan blijft er altijd plaats voor iets dat beweegt |
| `blijft` | `true`: het ligt er altijd, vanaf het binnenkomen, en telt niet mee (de hoed). De eerste plek waar het kind het ziet is zijn plek, voorgoed |
| `eens` | `"bezoek"`: een keer per bezoek aan de plek. `"altijd"`: tot het kind het een keer zag, en dan nooit meer |
| `samen` | `true`: alleen als je eigen dier ook vrij is, en dat doet zolang niets anders (Komma op zijn rug) |
| `nader`, `schrik` | komt je dier dichterbij dan dit, dan speelt `schrik` in plaats van de rest |
| `tik` | wat het doet als het kind het aantikt. Zonder `tik` is het niet aan te tikken. Nog een tik terwijl het bezig is geeft alleen een hartje |
| `kijk` | binnen deze afstand kijken jouw dier en Komma het na |
| `erbij` | wie erachteraan loopt of omheen vliegt: `[["kuiken", 26], ["kuiken", 41]]` |

**`waar`**: `plek`, `niet` (plekken van niet), `gebied` (`dorp heuvels bos water feest hoog diep`), `binnen` (`true` of `"ook"`), `grond` (`gras bloemen pad modder akker
zand "nat zand" water ijs sneeuw steen hout kleed rails`), `hoogte` ([van, tot], hoe laag in beeld), `rand` (`false` = ook midden in beeld), `vrij` (zo ver van een dier).
In plaats van grond: `"dwars": true` (loopt van de ene kant naar de andere, om de dieren heen), `"over": true` (waait van opzij binnen), `"lucht": true` (hoog, achter de daken langs; met
`midden` begint het in een vrij stuk lucht in beeld, met `baan` moet er zoveel verder ook lucht zijn, met `onder` achter de einder), of `"punt": "raam"` (een plek uit `punten`, zie onder; met `"daar": true` op dezelfde plek als `na`).

"Gezien" telt pas als iets 3 s echt in beeld was (korter mag, als het dan klaar is). Een beestje gaat nooit zitten voor een dier, een voorwerp, een ding van het verhaal of een pijl.

**`wanneer`**: `jaar` (`lente zomer herfst winter`), `weer` (`droog regen na_regen sneeuw mist blad`, of `alle`; staat er niets, dan blijft het thuis bij regen en
sneeuw), `avond`, `aflevering` (rijtje), `vanaf` en `tot` (nummer), `vlag` (`"kreeg_koek"`, `"!kreeg_koek"`, of een rijtje), `speler` (rijtje dieren), `wind` (`true`: niet zolang de wind
slaapt), `stil` (zoveel s heeft het kind niets gedaan), `na` (een ander `id`: pas als het kind dat zag, en op een andere plek; zo groeit een grapje door, zie de hoed).
Denk aan de winter: dan is al het gras sneeuw. Witte beesten horen op `sneeuwtop`, `ruine` en `sterrenwacht`; elders is een roodborst beter te zien.

## De stappen

| stap | wat |
|---|---|
| `["kom", "vlieg"]` `"loop"` `"op"` | komt aanvliegen, aanlopen, of staat er zachtjes |
| `["beeld", houding, s]` | sta zo. `["lus", [houdingen], ms, s]` wisselt af |
| `["loop", px, px_per_s]` | lopen of kruipen; `"uit"` = het beeld uit. Staat er een dier in de weg, dan loopt het om of keert het |
| `["hup", px, hoog, houding]` | een sprongetje; `["spring", hoog, ms]` op zijn plaats, zonder andere houding |
| `["vlieg"]` | weg, schuin omhoog. `["vlieg", px]` landt verderop |
| `["dwaal", s, straal, hoogte]` | fladderen |
| `["zak", px, px_per_s]` | aan een draad omlaag (min = omhoog), voor een `punt` tegen het plafond |
| `["val", beeld]` | valt van waar het hangt (het derde getal bij `tak`) naar de grond |
| `["wijs", s]` | Komma wijst ernaar en je eigen dier kijkt mee: voor wat hoog of ver weg is |
| `["hoog", px]` | begint zo ver boven de grond. `["drijf", opzij, omlaag, golf, s]` zweeft; zonder s het beeld uit |
| `["volg", s]` | kijkt je na (houdingen in `volgt` van de soort) |
| `["keer", aantal, [stappen]]` `["kies", [stappen], [stappen]]` | herhalen; een van de rijtjes |
| `["wacht", s]` `["draai"]` `["kijk"]` `["schud", s, deeltjes]` `["weg"]` | |
| `["zeg", "Ik ben altijd thuis!"]` | een ballonnetje dat het kind zelf leest: hoogstens 12 woorden, E4, geen trema. `["zeg", tekst, "maatje"]`: Komma zegt het. Staat er nog een zin in het onderpaneel, dan blijft het weg |
| `["geluid", naam]` `["deeltjes", soort, aantal]` `["spat", "plonsje"]` | geluid klinkt alleen na een tik (`"geluid": "tik"` onderin; `"alles"` = ook vanzelf). Een geluid dat er nog niet is, is stil |
| `["klim", s]` `["valt", ding, "bek" of "kop", s]` `["dut", s]` | alleen voor een eigen dier: op je rug, iets landt op hem, slapen met belletjes |

## Een nieuw beestje

Teken het in `gereedschap/kunst/kern/klein/leven.gd` (met een lijf) of `leven_plat.gd` (een paar pixels), bak met `gereedschap/kunst/bak.sh leven`, en zet het bij `soorten`:
`plaat`, `loop` en `vlieg` (houdingen), `ms` en `vlieg_ms` (per beeldje), `v` (px per s), `schaduw` (0 groot, 1 klein, -1 geen), `ding` (platen heten `naam#0`), `hemel` (achter de
daken), `licht` (blijft 's avonds helder), `wip` en `deint` (hoe het wiegt).

Een beest uit de klikgrapjes is hier vaak te groot: `MAAT` in `onderdelen/leven.gd` bouwt het kleiner (de eekhoorn 0,74), zonder het plaatje te verkleinen.

## Punten

`punten` geeft per plek vaste plaatsen, in kunstpixels. Leg `raam`, `paal` en `draad` nergens op een uitgang of op iets van het verhaal; `test.sh leven` kijkt dat na. `bol` = een glazen huis waar het alleen onder het glas sneeuwt: midden x en y, half zo breed, tot boven, tot onder (de kas).

| punt | wat |
|---|---|
| `raam` | `[x, y, naam]`: een kat achter het glas. De naam staat ook in `RAMEN` in `gereedschap/kunst/kern/klein/leven_plat.gd`: `bak.sh leven` knipt de kat uit langs kozijn en roeden |
| `paal` | `[x, y]`: de bovenkant van iets waar een vogel op zit. Op de eerste van de rij kan de hoed komen |
| `lamp`, `zon`, `draad`, `tak`, `zee` | een mot vliegt eromheen; stof in de zonnestraal; een spin zakt van het plafond; `[x, y, hoogte]` sneeuw ploft naar beneden; een walvis, y = het wateroppervlak |
| `druip` | dakranden `[x0, y0, x1, y1, val]` waar na de regen druppels vallen; binnen (grot, tunnel) altijd. `"rimpel"` erachter: het valt in water |
| `ruit` | veelhoeken van glas `[x, y, x, y, ...]`: daarachter regent het als je binnen bent |
| `boog` | `[x, y]`: midden onder van de regenboog (144 breed), alleen waar een heel stuk lucht vrij is, en niet om de zon heen |

`bak.sh leven_grond` maakt de kaart van de ondergrond (`beeld/leven_grond.json`), met erbij waar in de winter echt sneeuw ligt: draai dat (met `KUNST_HIER=ja`) als de grond of de spullen
van een plek veranderen, anders loopt de eend door een muur.

## Weer

De wereld leest uit haar gegevens `"jaargetijde"` (`lente zomer herfst winter`) en `"weer"`: `""` `"regen"` `"motregen"` `"sneeuw"` `"mist"` `"blad"` `"bui_ver"` of `"buien"` (regen, zon met een
regenboog, een poos droog, en opnieuw). In latere afleveringen ook `"grijs"` (een wolkendek zonder vlok), `"sneeuw_stil"` (vlokken die blijven hangen) en `"post"` (brieven dwarrelen). Zegt niemand iets, dan geldt `weer` onderin `leven.json` voor dat jaargetijde. Midden in een verhaal: `scherm._leven.zet_weer("regen", 8.0)`.
Op plekken uit `koud` is het nooit "na de regen". Pootafdrukken in de sneeuw komen alleen als de winterplaat van de plek in beeld is.
