# De eigen, kleine Godot voor het web

Het spel draait in de browser op een zelfgebouwde Godot 4.7.2: dezelfde bron als de gewone, maar zonder wat het spel niet gebruikt, en met een
kleine reparatie in het geluid. Dat scheelt de helft van het bestand en ruim 100 MB geheugen. In de editor en bij `test.sh` draait gewoon Godot.

`sjabloon/` bevat het resultaat (twee keer 4,8 MB, hoort in git). `export.sh` gebruikt het vanzelf als het er is en als de versie klopt; anders de
gewone sjablonen, en dan werkt alles ook. `LEES_SJABLOON=gewoon gereedschap/spel/export.sh` dwingt de gewone af (om te vergelijken).

    gereedschap/godot/klassen.py       # profiel.json: welke losse klassen eruit blijven (stopt als het spel er een gebruikt)
    WERK=<map> gereedschap/godot/bouw.sh        # haalt Godot en emscripten op en bouwt release en debug; 6 GB, 32 draden: 6 minuten
    node gereedschap/godot/vergelijk.js         # wat mist deze Godot, en noemt het spel daar iets van? Schrijft weg.txt

## Zegt de export "deze klassen zitten niet in onze eigen Godot"?

Dan gebruikt het spel iets nieuws. Haal de klasse uit `WEG` in `klassen.py`, of zet het onderdeel (`MODULES`, `WEG`) in `bouw.sh` weer aan, draai de drie
regels hierboven, en speel alle runs (`speler.js --runs alles`) op een **debug**-export: alleen die meldt fouten in GDScript. Een functie of eigenschap die
weg is ziet de export niet; daarvoor is `vergelijk.js`. Zo viel `SubViewport.disable_3d` op (`titel/naambord.gd` gebruikt nu `set()`). De proeven zien het ook
niet, want die draaien op de gewone Godot: met `Image.create` (verouderd, het heet nu `Image.create_empty`) waren ze goed en startte het spel niet. Dat ene houdt
`export.sh` nu tegen.

## Wat eruit is

- 3D, physics en navigatie (2D en 3D), XR, de grote bedieningselementen (Tree, TextEdit, RichTextLabel, menu's), verouderde functies, minizip, Graphite.
- Alle modules behalve `freetype gdscript ogg text_server_adv vorbis webp`. Dus ook geen RegEx, svg, jpg, mp3, video, websocket, multiplayer, mbedtls (https
  doet de browser zelf), ruis, basis_universal.
- Losse klassen: animatiespelers, deeltjes, tegelkaarten, visual shader, skeletten, licht, geluidseffecten ... (`profiel.json`).
- De uitgebreide tekstserver BLIJFT: onze letters hebben hun spatiering alleen in GPOS, en dat kan de eenvoudige tekstserver niet. Zonder zou
  elke regel anders lopen. Ook OpenSans (de noodletter van Godot) blijft.

## `patches/geluid.patch`

Godot zet in de browser elk geluid uitgepakt klaar. Dat ging zuiniger, met bit voor bit hetzelfde geluid:
1. 375 keer per seconde ging er een stukje geluid naar de geluidsdraad als *uitzicht* op een grote buffer, en dan verstuurt de browser de hele buffer:
   megabytes afval per seconde, tot er opgeruimd werd. Nu gaat alleen het stukje (`slice`). Dit was de grootste.
2. Een geluid in mono stond er als twee gelijke kanalen; nu als een, en een knooppunt maakt er bij het afspelen weer twee van.
3. Elke keer afspelen maakte een kopie van het hele geluid; een buffer mag gewoon door meer spelers gebruikt worden.
4. Het uitpakken gaat in stukjes, zodat het geheugen van Godot (dat nooit krimpt) minder ver groeit.

## Gemeten (22 december 2026, `meet.js`, debug-export, hoogste stand in MB)

| | gewone Godot, oud oor | eigen Godot, nieuw oor |
|---|---|---|
| index.wasm (release), en ingepakt | 39,5 en 10,1 | 18,2 en 4,8 |
| pc, Chromium, zonder oor | 774 | 626 (na 120 plekwissels 611) |
| pc, Chromium, met oor | 1147 | 868 |
| MacBook, Chromium, zonder oor | 644 | 559 |
| MacBook, Chromium, met oor | 835 | 735 |
| MacBook, WebKit, zonder oor | 777 | 475 |

- `meet.js` telt de hele browser mee, op deze pc 210 MB zonder dat er iets open is. De kas van het spel (wasm, pck, model) zit bij het meten ook in het
  geheugen, omdat Playwright zonder profiel op schijf werkt; in een gewone browser staat die op schijf (25 MB zonder oor, 65 MB met oor).
- Het oor hield na het laden het ingepakte en het uitgepakte model vast tot de browser ging opruimen (ruim 100 MB); dat is in `oor/tinyasr-werker.js` weg.
- "Groei door plekwissels" komt soms boven de grens van 30 MB (34 tot 41): het begin ligt nu lager en de browser ruimt later op. Het is geen lek: na 120 wissels
  is de groei 20 MB.
- Niet gemeten: een echte telefoon.

## Licentie en herkomst

Godot 4.7.2-stable, commit `ed1daf0bf001b61586d9930840f2f1394092c079`, MIT (`LICENTIE-Godot.txt`, gaat mee in de export). Wat Godot zelf meebrengt (FreeType,
HarfBuzz, ICU, libvorbis ...) staat met licenties in `COPYRIGHT.txt` van die bron. Gebouwd met emscripten 4.0.20, dezelfde als de officiele sjablonen (Godot meldt
hem in de console), zonder draden, `optimize=size`, volledige lto. De patch en de scripts hier zijn GPL-3.0-or-later. In de console heet deze Godot `4.7.2.stable.leesspel`.
