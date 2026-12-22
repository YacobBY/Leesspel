# Gedeelde texturen en voorwerpen

Gemaakt door `bak.sh lijst`; niet met de hand bijwerken. Plaatjes staan in `lijst/`.

## Texturen

Vel: `lijst/texturen.png`. Schrijf `naam` of `naam/soort`.

- `aarde`, `aarde/pad`, `aarde/bospad`, `aarde/akker`, `aarde/kiem`, `aarde/modder` (grond): aarde (ook de kant van een afgrond); pad = aangestampt zandpad, bospad = bruin pad met naalden en takjes, akker = omgeploegde voren (langs z), kiem = akker met jonge plantjes, modder = met plasjes
- `baksteen`, `baksteen/oven`, `baksteen/oud`, `baksteen/wit` (muur): bakstenen muur; oven = donker en beroet, oud = met afgebladderd stucwerk, wit = witgekalkt
- `behang`, `behang/streep`, `behang/bloem`, `behang/ster`, `behang/stip`, `behang/ruit`, `behang/blad` (muur): behang met stippen; streep, bloem, ster, stip (kleine stipjes), ruit en blad (ranken) zijn andere patronen (geef een kleur mee)
- `bergen`, `bergen/groen`, `bergen/hoog`, `bergen/rood` (verte): bergen met sneeuwtoppen (30 tot 60 hoog); groen = lage groene bergen, hoog = grote besneeuwde toppen dichtbij (60 tot 140 hoog), rood = warme rotsbergen
- `bos`, `bos/den`, `bos/herfst`, `bos/bloesem`, `bos/ver`, `bos/dichtbij`, `bos/dennen` (verte): bosrand van ronde kruinen; den = spitse dennen, herfst = oranje, bloesem = roze (12 tot 40 hoog); ver = lage blauwgroene bosrand aan de einder (6 tot 16 hoog), dichtbij = stammen, kruinen en struiken van dichtbij en dennen = dennenstammen van dichtbij (60 tot 150 hoog, dekt de lucht af)
- `gras`, `gras/kort`, `gras/hoog`, `gras/bloem`, `gras/wei`, `gras/bos`, `gras/nat`, `gras/herfst`, `gras/confetti` (grond): gras; kort = gemaaid met banen, hoog = hoge halmen, bloem = wei vol bloemetjes, wei = geel hooiland, bos = donker onder bomen, nat = drassig, herfst = met gevallen blad, confetti = platgelopen kermisgras met confetti
- `heuvels`, `heuvels/velden`, `heuvels/ver`, `heuvels/duin`, `heuvels/sneeuw` (verte): glooiende heuvels met struikjes; velden = lappendeken van akkers, ver = blauwgroen, duin, sneeuw
- `hooi`, `hooi/stal`, `hooi/stoppel` (grond): hooi en stro: een dikke laag; stal = houten vloer met losse halmen, stoppel = gemaaid korenveld (rijen langs z)
- `huizen`, `huizen/toren`, `huizen/daken` (verte): een dorpje: huisjes met rode daken en verlichte ramen (gloeien in de avondversie); toren = met een kerktoren (20 tot 40 hoog); daken = uitzicht over de daken van dichtbij, met schoorstenen en dakkapellen (50 tot 110 hoog)
- `licht/stralen`, `licht/vlekjes`, `licht/schijn` (verte): licht. Mooiste vorm, in bouw() met const Licht := preload("res://texturen/licht.gd"): Licht.vlekjes(self, gebied) = zon door de bladeren op de grond, Licht.schijn(self, x, z, straal) = lichtplas van een lantaarn, raam of vuur, Licht.stralen(self, x, y) = zonnestralen over alles heen; instellingen staan boven die functies. Als strook over de lucht: stralen, vlekjes, schijn (om en om pixels)
- `lucht`, `lucht/ochtend`, `lucht/avond`, `lucht/nacht`, `lucht/mist`, `lucht/winter` (verte): lucht als strook, voor een klein uitzicht, een luik of een geschilderd decor (de gewone lucht van een plek maak je met lucht()): dag met wolkjes; ochtend, avond, nacht = sterren, melkweg en maan, mist, winter. Bij een plek met avond: true alleen lucht() gebruiken
- `mos`, `mos/blad`, `mos/naald`, `mos/klaver` (grond): bosgrond van mos; blad = met gevallen blad, naald = bruine naaldenvloer onder dennen, klaver = mos met klaver en paddenstoeltjes
- `natuursteen`, `natuursteen/grijs`, `natuursteen/mos`, `natuursteen/berg` (muur): muur van onregelmatige natuursteen in warme tinten; grijs = koele veldkeien, mos = met mos in de voegen, berg = ruw gestapeld zonder voegen
- `planken`, `planken/wand`, `planken/wit`, `planken/donker`, `planken/dek`, `planken/steiger`, `planken/hut`, `planken/oud`, `planken/ringen`, `planken/molenwand`, `planken/hutwand` (grond en muur): houten vloer; donker, dek = brede scheepsplanken, steiger = verweerd grijs hout met spijkers en kieren, hut = ruwe planken met kwasten, oud = versleten vloer, ringen = doorgezaagde stam met jaarringen (midden op 34, 34: vloer van een holle boom). Muren: wand = staande planken, wit = witte planken, molenwand = liggende overlappende planken, hutwand = ruwe staande planken
- `pleister`, `pleister/oud` (muur): gladde gestuukte muur, in elke kleur te maken met de optie kleur; oud = met vlekken en barsten
- `rots`, `rots/grot`, `rots/vloer`, `rots/grotwand`, `rots/kristalwand` (grond en muur): ruwe rots, ook de kant van een klif; grot = paarsblauw voor onder de grond, vloer = platte grotvloer, grotwand = rustige grote vlakken voor een muur, kristalwand = grotwand met glinsterstenen
- `schors`, `schors/bast`, `schors/berk` (muur): de binnenkant van een holle boom: warm hout met lange vezels en knoesten; bast = ruwe schors van buiten, berk = witte berkenbast
- `sneeuw`, `sneeuw/pad`, `sneeuw/glad`, `sneeuw/ijs` (grond): verse sneeuw; pad = platgelopen, glad = blauwig ijs onder dunne sneeuw, ijs = helder ijs met barsten en schaatskrassen
- `spoor`, `spoor/dwars`, `spoor/grind` (grond): spoorbaan van bielzen en rails in kiezels, recht langs x; dwars = langs z. Het midden van het spoor ligt op de plek die je met zaad geeft: vlak(vak(-80, 80, 260, 104), 'spoor', {'zaad': 92}). grind = alleen kiezels
- `steen`, `steen/tegel`, `steen/blok`, `steen/plavei`, `steen/mos`, `steen/klinker`, `steen/kiezel` (grond en muur): keien; tegel = grote vierkante tegels, plavei = lichte straatstenen, klinker = rode klinkers in visgraat, kiezel = grind, blok = kasteelmuur van blokken, mos = blokken met mos
- `tapijt`, `tapijt/ruit`, `tapijt/streep` (grond): zacht kleed (geef een kleur mee); ruit en streep = met patroon
- `tegel`, `tegel/wand`, `tegel/ruit` (grond en muur): keukentegels in twee tinten; wand = witte wandtegels met voeg, ruit = schuin blokje
- `tent`, `tent/blauw`, `tent/geel`, `tent/groen`, `tent/doek`, `tent/nacht` (muur): tentdoek met banen en plooien: rood met wit; blauw, geel en groen net zo, doek = effen zeildoek met naden, nacht = donkerblauw met sterren (voor een waarzegster of circus)
- `veld`, `veld/zand`, `veld/sneeuw`, `veld/bloemen`, `veld/koren`, `veld/tulpen`, `veld/akker` (verte): een plat veld als strook (voor het uitzicht door een raam); zand, sneeuw en bloemen; koren = goudgeel graan, tulpen = banen bloembollen, akker = voren: deze drie lopen naar een punt aan de einder (20 tot 70 hoog)
- `water`, `water/zee`, `water/moeras`, `water/grot`, `water/beek`, `water/ijs`, `water/kroos` (grond): stil water met glans (gebruik water(), niet vlak()); zee = golfjes, moeras = groen, grot = donker, beek = stroomt, kroos = sloot met eendenkroos, ijs. Laat het bewegen met Water.beweeg(self): glinstering, golfjes en schuim langs de rand in 4 beeldjes, zie boven die functie
- `wolken`, `wolken/sluier`, `wolken/avond`, `wolken/regen`, `wolken/mist` (verte): een bank stapelwolken boven de einder (20 tot 60 hoog); sluier = dunne veegjes hoog in de lucht, avond = roze wolken, regen = grijze buienwolken met strepen regen, mist = nevelsliert om voor een bosrand of over een moeras te leggen (6 tot 20 hoog)
- `zand`, `zand/nat`, `zand/schelp`, `zand/duin`, `zand/vloed` (grond): zand met ribbels; nat = donker bij de waterlijn, schelp = met schelpjes, duin = windribbels met plukjes helm, vloed = vloedlijn met wier, takjes en schelpen
- `zee`, `zee/rustig`, `zee/zeilen`, `zee/eiland` (verte): zee tot de einder, met golfjes en glinstering; rustig = een meer, zeilen = met zeilbootjes aan de einder, eiland = met een eilandje en een baken. Laat haar bewegen met Zee.beweeg(self, voet, hoog, opties): zie boven die functie

## Stempels voor strooi()

Vel: `lijst/stempels.png`. `spriet`, `spriet_hoog`, `pol`, `klaver`, `madelief`, `madelief_klein`, `boterbloem`, `klaproos`, `korenbloem`, `klokje`, `tulp_roze`, `tulp_geel`, `paardenbloem`, `kiezel`, `kiezels`, `kei`, `schelp`, `zeester`, `blad_oranje`, `blad_geel`, `takje`, `eikel`, `paddo`, `paddo_bruin`, `riet_stomp`, `stro`, `plas_glans`, `scheur`, `pootje`, `sneeuwpol`, `glinster`, `graspluim`, `hartjesblad`, `naald_l`, `naald_r`, `naald_plat`, `naald_donker`, `dennenappel`, `twijgje`, `steentje`, `steentje_plat`, `kroos`, `kroos_groot`, `kiem`, `plantje`, `sla`, `kiem_klein`, `halm_l`, `halm_r`, `halm_plat`, `halm_licht`, `hooi_l`, `hooi_r`, `hooi_d`, `hooi_e`, `confetti_r`, `confetti_b`, `confetti_y`, `confetti_p`, `confetti_v`, `confetti_w`, `slinger_r`, `slinger_b`, `slinger_y`, `schelp_wit`, `wier`, `wier_kort`, `helm`, `helm_kort`, `halm_kort`, `halm_kort2`, `kras`, `blad_rood`, `blad_goud`, `blad_om`, `blad_groot`, `blad_groot_y`, `pluis`, `dor`, `dor_klein`, `kei_sneeuw`, `narcis`, `krokus`, `krokus_wit`, `tulp_rood`, `druifje`, `blaadje_roze`, `blaadje_wit`

## Voorwerpen

Per groep een vel `lijst/voorwerpen-<groep>.png`. Maat = voxels x (rechtsonder) x hoog x z (linksonder); een dier is ongeveer 22 lang, 12 breed en 19 hoog.

**afl3**: `steen_binnen` 15x3x11, `doek` 15x3x11, `borden` 17x15x17, `schoormuts` 19x20x19, `brood_warm` 19x19x19, `slee_klein` 32x8x15

**bakkerij**: `bakoven` 26x34x18, `bakplaat` 14x3x10, `eierschaal` 19x4x19, `werkbank` 46x10x38, `koekbord` 13x3x13

**basis**: `boom` 29x41x25, `hok` 24x26x22, `hekx` 14x14x5, `hekz` 5x14x14, `tobbe` 11x6x11, `bal` 7x7x7, `kist` 11x9x11, `mat` 17x1x17, `startblok` 11x9x6, `poort` 3x15x19, `balie` 39x14x15, `baliez` 15x14x39, `bel` 7x8x7, `kassa` 11x14x13, `boek` 11x2x9, `prikbord` 23x19x4, `prikbordz` 4x19x23, `sleutelbord` 21x13x3, `sleutelbordz` 3x13x21, `bed` 34x13x17, `bedz` 17x13x34, `mand` 13x7x13, `kast` 27x29x12, `kastz` 12x29x27, `zak` 13x16x13, `kar` 30x22x19, `lamp` 9x15x9, `lampaan` 9x15x9, `plant` 14x22x13, `pol0` 7x6x8, `pol1` 6x6x7, `pol2` 9x6x8, `pol3` 5x6x5, `pol4` 7x5x7

**binnen**: `stoel` 11x23x11, `krukje` 11x11x11, `tafel` 26x12x18, `tafel_rond` 23x13x23, `leunstoel` 19x25x21, `kachel` 17x46x16, `boekenkast` 28x45x11, `boekenstapel` 13x12x10, `schatkist` 20x16x15, `meelzak` 13x19x13, `rietmand` 15x18x15, `staande_klok` 16x49x11, `staande_spiegel` 21x34x12, `lijst` 20x15x2, `kleed` 36x1x24, `gereedschapsbord` 32x19x3, `klusbank` 32x21x22, `bezem` 11x34x6, `hark` 11x30x6, `wereldbol` 14x19x13, `gordijn` 34x32x3, `hanglamp` 15x29x15, `luik` 18x2x17, `potten` 26x13x7

**bomen**: `appelboom` 31x38x29, `eik` 47x58x42, `populier` 16x69x16, `knotwilg` 21x32x21, `jongeboom` 13x29x13, `kaleboom` 27x44x23, `tulpen` 11x10x13, `zonnebloemen` 14x32x22, `lavendel` 10x10x11, `paddengroep` 19x13x20, `klaprozen` 12x10x14, `bosbes` 13x7x12

**buiten**: `zwembadpoort` 21x24x5, `rozenboog` 5x26x19, `gevelraam` 17x19x4, `gevelraamz` 4x19x17, `luifel` 16x7x6, `luifelz` 6x7x16, `deurmat` 12x1x7, `deurmatz` 7x1x12, `parasol` 16x22x16, `zwembadtrap` 7x9x5, `bloemstruik` 9x7x9

**dak**: `telescoop` 22x27x12, `ligstoel` 10x11x17

**erf**: `hekpoort` 26x18x4, `muurtje` 30x9x6, `trap` 18x15x25, `brievenbus` 16x23x12, `waslijn` 44x26x8, `fontein` 29x20x29, `vogelhuisje` 15x36x14, `bijenkast` 25x23x14, `bijenkorf` 16x16x16, `vogelverschrikker` 13x39x32, `hooibaal` 17x19x19, `tent` 37x25x36, `kampvuur` 21x16x21, `molenwiek` 7x53x53, `lantaarnpaal` 8x43x8, `waterpomp` 22x26x9, `picknicktafel` 26x13x22, `stapelhout` 27x14x14, `vlaggenmast` 23x49x7, `tuinbank` 24x16x10

**gebouwen**: `huis` 45x51x38, `schuur` 35x42x32

**hotel**: `klok` 11x11x3, `bloemen` 7x12x5, `bankje` 20x12x8, `bankjez` 8x12x20, `koffer` 8x9x4, `kapstok` 16x16x3, `poster_poot` 12x10x2, `poster_boom` 12x10x2, `voordeur` 14x28x3, `welkomsmat` 12x1x7, `voordeuromlijst` 28x40x1

**hout**: `brug` 44x18x23, `steiger` 36x10x14, `roeiboot` 34x11x17, `wegwijzer` 19x33x19, `hek` 29x13x2, `bord` 18x20x4, `ton` 13x16x13, `emmer` 9x7x9, `krat` 12x9x10, `ladder` 2x40x11, `vissersstok` 5x27x16, `put` 27x36x21

**jaargetijden**: `narcissen` 11x10x14, `druifjes` 10x7x11, `krokussen` 10x4x11, `heide` 11x7x10, `asterpol` 10x9x11, `bladerhoop` 23x10x23, `sneeuwpol` 10x9x10, `sneeuwhoop` 19x6x18, `dorre_zonnebloemen` 14x20x18, `bloemkrans` 34x7x34, `lentebak` 22x13x9, `bloesemkuip` 18x31x17, `bloesemboom` 31x43x30, `pompoenhoop` 21x11x22, `tulpenkisten` 14x8x10

**kas**: `moesbak` 30x10x12, `moesbakz` 12x10x30, `moesinhoud` 29x4x10, `aardbeienbak` 34x12x11, `aardbeienbakz` 11x12x34, `potkast` 18x25x6, `potkastz` 6x25x18, `zaadkist` 12x13x11, `kruiwagen` 23x10x9, `gieter` 11x9x5, `hangplant` 5x15x8, `hangplantz` 8x15x5, `zonnebloem` 11x38x10, `pompoenen` 22x8x18, `kasluifel` 16x7x7, `kasluifelz` 7x7x16, `kaspot` 5x9x5

**keuken**: `fornuis` 17x18x12, `aanrecht` 26x17x12, `koelkast` 12x26x11, `pannenrek` 19x10x3, `pottenplank` 19x9x5, `keukentafel` 17x12x17, `keukenkar` 30x22x19

**muziek**: `band_trommel` 16x17x16, `band_xylofoon` 22x5x10, `band_piano` 30x34x24, `band_standaard` 11x28x8

**natuur**: `loofboom` 40x54x39, `den` 27x58x27, `wilg` 39x50x39, `berk` 28x60x25, `struik` 20x11x20, `bramen` 20x11x20, `varen` 15x9x17, `riet` 12x16x9, `lisdodde` 11x23x10, `lelie` 9x1x9, `gras_hoog` 10x9x9, `kei` 13x6x11, `rots` 17x27x15, `stapsteen` 11x3x11, `stronk` 15x10x15, `boomstam` 34x16x9, `paddenstoel` 15x16x15, `bloempol` 10x13x10, `tak_voor` 41x18x22, `gras_voor` 31x16x31, `heg` 24x12x7, `kei_mos` 13x6x11

**post**: `vakkenkast` 84x26x11, `postkar` 22x16x15, `pakketweegschaal` 9x13x9, `zegelbalie` 15x26x30

**rijden**: `fiets` 33x20x11, `step` 25x23x12, `handkar` 37x15x22, `mijnkar` 23x15x17, `rails` 40x2x19, `zeilboot` 34x50x17, `slee` 32x8x15, `vlot` 32x5x30

**slaapkamer**: `nachtkastje` 9x18x9, `raam` 29x21x4, `raamz` 4x21x29, `schilderij` 13x12x3, `schilderijz` 3x12x13, `blokken` 8x12x8, `speelgoedkist` 13x16x10, `staande_lamp` 9x22x9, `boekenplank` 23x13x6, `dekenkist` 13x14x9

**speelzaal**: `klimrek` 16x26x40, `ballenbak` 34x12x26, `blokkentoren` 10x30x10, `kussenhoek` 24x12x22, `muziekdoos` 18x25x18, `wimpel` 38x10x1

**versiering**: `versier_kussen` 11x4x11, `versier_bloemen` 11x17x9, `versier_slinger` 15x28x11, `versier_bankje` 17x11x9, `versier_lamp` 11x27x11, `versier_schilderij` 15x13x3, `versier_kastje` 11x18x10, `versier_kist` 13x18x10, `versier_aquarium` 13x17x9

**vondst**: `taart` 17x11x17, `taart_hap` 17x11x17, `taartpunt` 15x10x15, `leeg_bord` 15x2x15, `koek` 13x3x13, `brood` 17x7x9, `appel` 9x11x9, `wortel` 20x9x9, `honingpot` 11x16x11, `kaas` 12x6x11, `chocomunt` 11x2x11, `vergrootglas` 20x2x11, `sleutel_goud` 18x2x9, `sleutel_roest` 18x2x9, `sleutel_klein` 13x2x7, `brief` 13x2x9, `brief_open` 14x3x17, `kaartstuk1` 10x2x14, `kaartstuk2` 11x2x14, `kaartstuk3` 10x2x14, `kaart_heel` 25x2x14, `treinkaartje` 14x1x7, `verrekijker` 7x11x15, `kompas` 17x2x13, `flessenpost` 17x7x7, `zaklamp` 13x7x7, `zaklamp_aan` 18x7x8, `handlantaarn` 8x17x9, `handlantaarn_aan` 8x17x9, `kaars` 14x10x11, `kaars_aan` 14x15x11, `touw` 18x5x13, `emmer_leeg` 11x14x11, `emmer_vol` 11x14x11, `schep` 7x15x9, `tandwiel` 17x3x17, `hamer` 16x4x12, `verfpot` 9x13x11, `kwast` 17x3x6, `laddertje` 11x18x9, `visnet` 28x3x11, `hengel` 3x24x16, `zaadjes` 8x11x8, `veer` 2x12x12, `schelp` 12x5x12, `parel` 14x11x13, `glinster_blauw` 11x13x11, `glinster_roze` 4x9x9, `glinster_groen` 11x13x12, `bloem` 4x15x7, `paraplu` 17x18x17, `ballon` 11x25x11, `fluit` 18x4x3, `belletje` 11x16x11, `muziekblad` 3x10x12, `hoed` 15x13x15, `sjaal` 22x3x11, `bril` 10x6x13, `vlieger` 14x17x13, `medaille` 18x2x13, `knoop` 11x2x11, `bolwol` 16x11x12, `kussen` 15x6x15, `kroon` 11x10x11, `strandbal` 11x11x11, `tuingieter` 16x13x9, `zwengel` 20x12x7, `meel` 11x15x11, `kaartje` 14x2x10, `stopbord` 3x21x15, `steen_door` 15x3x11, `steen_buiten` 15x3x11, `blikje` 12x9x12, `glas` 15x3x15, `kussen_ster` 15x6x15, `steen_later` 15x3x11, `steen_bericht` 17x4x14, `steen_bericht_thee` 17x4x14, `brief_s` 15x2x11, `draad` 17x11x12, `groetstenen` 15x9x12, `lade` 19x6x19, `postbrief` 13x2x17

**wasserij**: `wasmachine` 12x16x13, `droogrek` 16x15x8, `droogrekz` 8x15x16, `wasmand` 11x10x9, `strijkplank` 16x12x6, `strijkplankz` 6x12x16, `zeepplank` 20x11x4

**winkels**: `hoedenkraam` 28x29x17, `sjaalkraam` 28x29x17, `schoenenkraam` 28x29x17, `souvenirkraam` 28x39x17, `luxepui` 46x37x6, `luxepuiz` 6x37x46, `vitrine` 24x9x8, `vitrinez` 8x9x24, `spiegel` 26x32x4, `spiegelz` 4x32x26, `lantaarn` 6x41x6, `winkelbord` 12x10x3, `winkelbordz` 3x10x12, `tassen` 11x10x9, `bloembak` 18x9x6, `cadeaudoos` 6x6x6, `fotohokje` 20x44x18, `waar_hoedje` 7x11x8, `waar_sjaaltje` 7x3x6, `waar_bal` 5x6x5, `waar_pet` 7x10x6, `waar_strohoed` 7x9x6, `waar_strik` 5x10x6, `waar_kroon` 7x5x7, `waar_streepsjaal` 7x3x6, `waar_das` 2x1x9, `waar_parels` 8x2x8, `waar_gympjes` 6x2x6, `waar_laarsjes` 6x4x6, `waar_sokjes` 6x4x6, `waar_slofjes` 6x2x6, `waar_zonnebril` 2x6x8, `waar_feestmuts` 5x10x6, `waar_bloem` 5x8x6, `waar_bandana` 7x3x5, `waar_belletjes` 8x3x8, `waar_zwemvliezen` 7x3x8, `waar_pantoffels` 6x2x6, `waar_regenlaarsjes` 6x4x6, `waar_tiara` 7x5x7, `waar_sterrenbril` 2x6x8, `waar_pompoen` 5x7x5, `waar_goudbal` 5x6x5

## Vondsten: wat je kunt oppakken

Vel: `lijst/tas.png` (het tasplaatje; in de wereld ligt het model met dezelfde naam uit de groep vondst). Zie LEESMIJ.md.

`taart` de taart, `taart_hap` de taart met een hap eruit, `taartpunt` het stuk taart, `leeg_bord` het lege bord, `koek` de koek, `brood` het brood, `appel` de appel, `wortel` de wortel, `honingpot` de honing, `kaas` de kaas, `chocomunt` de munt van chocola, `vergrootglas` het vergrootglas, `sleutel_goud` de gouden sleutel, `sleutel_roest` de oude sleutel, `sleutel_klein` de kleine sleutel, `brief` de brief, `brief_open` de open brief, `kaartstuk1` een stuk van de kaart, `kaartstuk2` een stuk van de kaart, `kaartstuk3` een stuk van de kaart, `kaart_heel` de hele kaart, `treinkaartje` het treinkaartje, `verrekijker` de verrekijker, `kompas` het kompas, `flessenpost` de fles met een brief, `zaklamp` de zaklamp, `zaklamp_aan` de zaklamp, `handlantaarn` de lantaarn, `handlantaarn_aan` de lantaarn, `kaars` de kaars, `kaars_aan` de kaars, `touw` het touw, `emmer_leeg` de lege emmer, `emmer_vol` de emmer met water, `schep` de schep, `tandwiel` het tandwiel, `hamer` de hamer, `verfpot` de pot verf, `kwast` de kwast, `laddertje` de kleine ladder, `visnet` het net, `hengel` de hengel, `gieter` de gieter, `zaadjes` de zaadjes, `zwengel` de zwengel, `meel` de zak meel, `veer` de veer, `schelp` de schelp, `parel` de parel, `glinster_blauw` de blauwe steen, `glinster_roze` de roze steen, `glinster_groen` de groene steen, `bloem` de bloem, `paraplu` de paraplu, `ballon` de ballon, `fluit` de fluit, `belletje` de bel, `muziekblad` het blad met muziek, `hoed` de hoed, `sjaal` de sjaal, `bril` de bril, `bal` de bal, `vlieger` de vlieger, `medaille` de medaille, `knoop` de knoop, `bolwol` de bol wol, `kussen` het kussen, `kroon` de kroon, `lint` het lintje, `kaartje` het kaartje van Dons, `stopbord` het bord van Tinus, `steen_door` de steen met door, `steen_buiten` de steen met buiten, `blikje` het blikje, `doek` de doek van Krul, `borden` de borden van Krul, `schoormuts` de muts van de schoorsteen, `brood_warm` het hete brood, `slee` de slee, `steen_binnen` de steen met binnen, `vos` de knuffel Vos, `glas` het glas van de kijker, `steen_later` de steen met later, `kussen_ster` het kussen van Tuur, `steen_bericht` de steen met bericht, `steen_bericht_thee` de steen met bericht, `emmer_boem` de emmer met Boem, `emmer_hik` de emmer met Hik, `emmer_koor` de emmer met twee kikkers, `brief_s` de brief voor S, `draad` de draad, `groetstenen` de drie stenen, `lade` de la, `postbrief` de brief van Stoer
