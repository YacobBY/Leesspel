# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## Een tik op een woord spelt het: elke letter apart, met zijn naam, en dan het hele woord. Zie schermen/lezen/voorzeg.gd.

const ZIN := ["Het is een vlieger."]
const NAMEN := "aa bee see dee ee ef gee haa ie jee kaa el em en oo pee kuu er es tee uu vee wee iks griekse ij zet"

func _namen(w: String) -> Array:
	return Voorzeg.spel(w).map(func(l: Array) -> String: return l[1])

## Loopt het spellen af, en schrijft op wat er gevraagd wordt: de opname, of wat het toestel moet zeggen.
func _loop(s := 30.0) -> Array:
	var uit := []
	var was := ""
	for i in int(s / 0.05):
		var v := Voorzeg.nu
		if v == null: break
		var nu: String = v.stand()["fase"] + ":" + str(v.bij_letter)
		if nu != was and v.fase != "rust":
			was = nu
			uit.append("letter/" + v.stand()["letter"] if v.fase == "letters" else "woord/" + v.woord)
		v._process(0.05)
	return uit

func _tik(k: LeesKaart, woord: int, i: int, r: LeesRonde) -> void:
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = k.zin.position + k.zin.get_child(woord).position + Vector2(6, 8)
		r._op_kaart(e, i)

func test_de_letters_van_een_woord() -> void:
	gelijk(_namen("Het"), ["h", "e", "t"], "haa ee tee")
	gelijk(Voorzeg.spel("Het")[0][0], "H", "de hoofdletter staat er zoals in de zin")
	gelijk(_namen("ijsje!"), ["ij", "s", "j", "e"], "ij is een letter")
	gelijk(Voorzeg.spel("IJs")[0], ["IJ", "ij", ""], "ook met hoofdletters")
	gelijk(_namen("\"bijen,"), ["b", "ij", "e", "n"], "leestekens vallen weg")
	gelijk(_namen("één"), ["e", "e", "n"], "zonder het teken")
	gelijk(_namen("zeeën"), ["z", "e", "e", "e", "n"], "ook de trema")
	gelijk(_namen("foto's"), ["f", "o", "t", "o", "", "s"], "de apostrof staat er, en niemand zegt hem")
	gelijk(_namen("geitje-dag"), ["g", "e", "i", "t", "j", "e", "", "d", "a", "g"], "het streepje ook niet")
	gelijk(_namen("..."), [], "geen letters")
	var alle := []
	for i in 26: alle.append(Voorzeg.NAMEN[char(97 + i)])
	gelijk(" ".join(alle), NAMEN, "de namen")

## Groep 5: c, x, y en q, een letter met een teken erop, en de komma boven.
func test_de_letters_van_groep_5() -> void:
	gelijk(_namen("Circus,"), ["c", "i", "r", "c", "u", "s"], "c is altijd see")
	gelijk(_namen("taxi"), ["t", "a", "x", "i"], "iks")
	gelijk(_namen("baby"), ["b", "a", "b", "y"], "griekse ij")
	gelijk(_namen("aquarium"), ["a", "q", "u", "a", "r", "i", "u", "m"], "kuu")
	gelijk(_namen("schilder"), ["s", "c", "h", "i", "l", "d", "e", "r"], "sch letter voor letter")
	gelijk(_namen("cadeau"), ["c", "a", "d", "e", "a", "u"], "eau ook")
	gelijk(_namen("politie"), ["p", "o", "l", "i", "t", "i", "e"], "en tie")
	gelijk(_namen("minijurk"), ["m", "i", "n", "i", "j", "u", "r", "k"], "hier is ij geen ij")
	var teken := func(w: String) -> Array: return Voorzeg.spel(w).map(func(l: Array) -> String: return l[2]).filter(func(t: String) -> bool: return t != "")
	gelijk(teken.call("café"), ["e_streepje"], "een teken heeft zijn eigen naam")
	gelijk(teken.call("crème"), ["e_streepje"], "ook andersom")
	gelijk(teken.call("ruïne"), ["i_puntjes"], "puntjes")
	gelijk(teken.call("foto's"), ["komma"], "de komma boven")
	gelijk([teken.call("één"), teken.call("Hé"), teken.call("hè")], [[], [], []], "wat groep 4 al kent blijft zoals het was")
	for t: String in Voorzeg.MET_TEKEN.values(): waar(Voorzeg.ZEGT.has(t), "wat er te zeggen is bij " + t)

## Het hele woord: "zo'n" is geen "zon", en "'s" hoort bij het woord erna.
func test_het_hele_woord() -> void:
	gelijk(Voorzeg.heel_woord("Vlieger!"), ["vlieger", "vlieger"], "gewoon")
	gelijk(Voorzeg.heel_woord("\"foto's\","), ["foto_s", "foto's"], "foto's")
	gelijk(Voorzeg.heel_woord("zo'n"), ["zo_n", "zo'n"], "zo'n")
	gelijk(Voorzeg.heel_woord("zo’n"), ["zo_n", "zo'n"], "ook met de andere komma")
	gelijk(Voorzeg.heel_woord("'s", "Avonds"), ["s_avonds", "'s avonds"], "'s avonds")
	gelijk(Voorzeg.heel_woord("zee-egel."), ["zeeegel", "zeeegel"], "een streepje telt niet, zoals het was")
	gelijk(Voorzeg.heel_woord("één"), ["één", "één"], "zoals het was")
	gelijk(Voorzeg.spel("'s").map(func(l: Array) -> String: return l[0]), ["'", "s"], "de komma staat erbij")

## Een tik op een woord van een kaartje: haa, ee, tee, en dan het hele woord. Het oor is zolang dicht, en er telt niets.
func test_een_tik_spelt_het_woord() -> void:
	var h := await hoofd()
	var uit := []
	var b := h.leg_op("lezen", {"zinnen": ZIN})
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	await beelden(3)
	var r: LeesRonde = b.ronde
	oor_zegt("microfoon", [])
	oor_zegt("tussen", [[false, true, false, false]])
	var las: Array = r.stand()["raak"]
	_tik(r._kaarten[0], 0, 0, r)
	gelijk([Voorzeg.nu.woord, b.get("fase"), Oor.nu, b.stand()["kop"]], ["het", "luistert", "klaar", "Luister maar."], "het oor is even dicht")
	past(h, "spellen")
	gelijk(_loop(), ["letter/h", "letter/e", "letter/t", "woord/het"], "op volgorde")
	await beelden(2)
	gelijk([b.get("fase"), Brug.verstuurd[-1]["soort"], b.get("pogingen"), uit], ["luistert", "luister", 0, []], "daarna luistert het verder, en er is niets gebeurd")
	gelijk(r.stand()["raak"], las, "wat het kind al las blijft; spellen is geen lezen")
	gelijk(Staat.boek["dagen"][Time.get_date_string_from_system()]["hulp"], 1, "voor grote mensen: een keer hulp")
	ruim_op()

func test_wat_er_klinkt() -> void:
	var h := await hoofd()
	h.leg_op("lezen", {"zinnen": ["Zij zwoeft."]})
	await beelden(3)
	Brug.verstuurd.clear()
	h.blad().ronde.help(h.blad().ronde.kaart(0).zin, 1)
	for i in 400: if Voorzeg.nu != null: Voorzeg.nu._process(0.05)
	var gezegd := Brug.verstuurd.filter(func(m: Dictionary) -> bool: return m["soort"] == "zeg").map(func(m: Dictionary) -> String: return m["tekst"])
	var verwacht := []                    # een letter waar een opname van is vraagt het spel niet aan het toestel
	for l: String in ["z", "w", "o", "e", "f", "t"]: if not ResourceLoader.exists("res://verhaal/aflevering1/stemmen/letter/%s.ogg" % l): verwacht.append(Voorzeg.NAMEN[l])
	gelijk(gezegd, verwacht + ["zwoeft"], "zonder opname zegt het toestel de letternaam, en dan het woord")
	ruim_op()

## Elke letternaam die het spel kan vragen is ingesproken: ontbreekt er een, dan hoort een kind zonder Nederlandse stem op zijn toestel daar niets.
func test_elke_letter_heeft_een_opname() -> void:
	gelijk(Voorzeg.NAMEN.size(), 27, "26 letters en de ij")
	for l: String in Voorzeg.NAMEN: waar(ResourceLoader.exists("res://verhaal/aflevering1/stemmen/letter/%s.ogg" % l), "de opname van de letter " + l)

func test_nog_een_tik_en_een_ander_woord() -> void:
	var h := await hoofd()
	var b := h.leg_op("lezen", {"zinnen": ZIN})
	await beelden(3)
	var r: LeesRonde = b.ronde
	oor_zegt("microfoon", [])
	_tik(r._kaarten[0], 3, 0, r)
	var eerste := Voorzeg.nu
	gelijk(eerste.fase, "letters", "spellen")
	_tik(r._kaarten[0], 3, 0, r)
	gelijk([Voorzeg.nu == eerste, eerste.fase], [true, "woord"], "nog een tik op hetzelfde woord: meteen het hele woord")
	_tik(r._kaarten[0], 0, 0, r)
	gelijk([Voorzeg.nu != eerste, Voorzeg.nu.woord, Voorzeg.nu.fase], [true, "het", "letters"], "een ander woord: dat woord")
	await beelden(2)
	gelijk([Oor.nu, b.get("fase"), Voorzeg.nu.woord], ["klaar", "luistert", "het"], "en het oor blijft dicht zolang dat duurt")
	gelijk(Voorzeg.nu.get_parent().get_children().filter(func(k: Node) -> bool: return k is Voorzeg).size(), 1, "er staat er maar een")
	Voorzeg.nu.queue_free()
	await beelden(2)
	gelijk(Brug.verstuurd[-1]["soort"], "luister", "dan pas weer")
	ruim_op()

## Laadt het oor nog als het kind op een woord tikt, dan wacht het luisteren op het spellen.
func test_het_oor_wordt_wakker_tijdens_het_spellen() -> void:
	var h := await hoofd(Vector2i(360, 780), "laadt")
	var b := h.leg_op("lezen", {"zinnen": ZIN})
	await beelden(3)
	_tik(b.ronde._kaarten[0], 0, 0, b.ronde)
	Brug.ontvang('{"soort":"geladen","draden":4}')
	gelijk([Oor.nu, Voorzeg.nu.woord], ["klaar", "het"], "eerst het woord")
	Voorzeg.nu.queue_free()
	await beelden(2)
	gelijk([b.get("fase"), Oor.nu], ["luistert", "opent"], "dan de beurt")
	gelijk(b.ronde._toen, [[false, false, false, false]], "een nieuwe beurt")
	ruim_op()

## Een letter duurt een halve tel, en een lang woord gaat iets vlotter. Een opname klinkt altijd helemaal.
func test_het_tempo() -> void:
	var h := await hoofd()
	var b := h.leg_op("lezen", {"zinnen": ["Het vliegerfeest begint."]})
	await beelden(3)
	for nr in 2:
		Voorzeg.stop_nu()
		var v := Voorzeg.bij(b._alles, b.ronde.kaart(0).zin, nr)
		var duur := Geluid.stem_duur()
		waar(v._over >= duur, "de letter klinkt helemaal")
		if duur > 0.0: waar(v._over <= maxf(duur, Voorzeg.PER_LETTER if nr == 0 else Voorzeg.VLOT) + 0.01, "en niet langer dan nodig: %s" % v._over)
	waar(Voorzeg.VLOT < Voorzeg.PER_LETTER, "vlotter")
	ruim_op()

## Een woord van veertien letters past op elk scherm, en wordt niet afgekapt.
func test_een_lang_woord_past() -> void:
	for maat: Vector2i in [Vector2i(360, 640), Vector2i(480, 640), Vector2i(600, 800)]:
		var h := await hoofd(maat)
		var b := h.leg_op("lezen", {"zinnen": ["De windmolenwieken en het vliegerfeestje."]})
		await beelden(3)
		for w: Array in [["windmolenwieken", 1], ["de", 0], ["vliegerfeestje", 4]]:
			Voorzeg.stop_nu()
			var v := Voorzeg.bij(b._alles, b.ronde.kaart(0).zin, w[1])
			await beelden(2)
			gelijk(v.woord, w[0], "het woord")
			waar(Rect2(Vector2.ZERO, h.size).encloses(v.get_global_rect()), "%s past op %s: %s" % [w[0], maat, v.get_global_rect()])
			waar(v._beeld._x[-1] + v._beeld._b[-1] * 0.5 <= v._beeld.size.x, "%s: de laatste letter staat erop" % w[0])
			waar(v._beeld.maat >= 22, "%s blijft groot genoeg op %s: %d" % [w[0], maat, v._beeld.maat])
			waar(v.get_global_rect().end.y <= b.ronde.kaart(0).zin.woord_vlak(w[1]).position.y + 1.0, "boven het woord")
		ruim_op()

## Een bord: ook voor het kind aan de beurt is, terwijl het maatje nog iets zegt.
func test_een_woord_op_een_bord() -> void:
	var h := await hoofd()
	var uit := []
	var b := h.leg_op("leesding", {"soort": "bord", "regels": ["Vandaag is er feest.", "Neem je vlieger mee."]})
	b.klaar.connect(func(u: Dictionary) -> void: uit.append(u))
	await beelden(3)
	oor_zegt("microfoon", [])
	var r: LeesRonde = b.ronde
	r._kaarten[0].zin.gloei = 0              # hier zou het kind verder lezen
	_tik(r._kaarten[1], 2, 1, r)
	gelijk([Voorzeg.nu.woord, Oor.nu], ["vlieger", "klaar"], "gespeld")
	gelijk(r.stand()["gloei"], [-1, 2], "alleen dit woord licht op")
	gelijk(_loop(), ["v", "l", "i", "e", "g", "e", "r"].map(func(l: String) -> String: return "letter/" + l) + ["woord/vlieger"], "letter voor letter")
	await beelden(2)
	gelijk([b.stand()["fase"], uit, r.stand()["raak"][1].has(true)], ["luistert", [], false], "er is niets gelezen")
	ruim_op()

## Een getal heeft geen letters: dat zegt het toestel in een keer.
func test_een_getal() -> void:
	var h := await hoofd()
	var b := h.leg_op("lezen", {"zinnen": ["Er zijn 12 zwanen."]})
	await beelden(3)
	Voorzeg.bij(b._alles, b.ronde.kaart(0).zin, 2)
	gelijk([Voorzeg.nu.fase, Brug.verstuurd[-1].get("tekst")], ["woord", "12"], "twaalf")
	ruim_op()

func test_foto_s_loopt_af() -> void:
	var h := await hoofd()
	h.leg_op("lezen", {"zinnen": ["Zijn foto's zijn weg."]})
	await beelden(3)
	h.blad().ronde.help(h.blad().ronde.kaart(0).zin, 1)
	var komma: Array = ["letter/komma"] if Geluid.heeft_woord("letter/komma") else []      # ingesproken? dan klinkt hij
	gelijk(_loop(), ["letter/f", "letter/o", "letter/t", "letter/o"] + komma + ["letter/s", "woord/fotos"], "zonder opname slaat hij de komma over")
	ruim_op()
