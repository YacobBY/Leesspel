# SPDX-License-Identifier: GPL-3.0-or-later
class_name Proef
extends RefCounted
## De basis van een proef. Een bestand tests/test_<iets>.gd met `extends Proef` en methoden test_<iets>() draait vanzelf mee.
## `await hoofd()` geeft het echte spel op 360 x 780 (of op een andere maat: `hoofd(Vector2i(852, 640))` is een tablet op zijn kant, het opengeslagen boek), zonder overgangen en met een oor dat klaar is; `ruim_op()` haalt het weg.

var meldingen: Array[String] = []
var verwachte_fouten := 0

func gelijk(kreeg, verwacht, wat := "") -> void:
	if str(kreeg) != str(verwacht):
		fout("%s: kreeg %s, verwacht %s" % [wat, str(kreeg), str(verwacht)])

func waar(v: bool, wat := "") -> void:
	if not v:
		fout("%s: niet waar" % wat)

func fout(melding: String) -> void:
	meldingen.append(melding)

## Deze proef laat de motor met opzet n keer een ERROR loggen: precies n, niet hoogstens.
func verwacht_fout(n := 1) -> void:
	verwachte_fouten += n

func boom() -> SceneTree:
	return Engine.get_main_loop()

func beelden(n := 1) -> void:
	for i in n: await boom().process_frame

## Oor.tikken_mag in deze proef. Het spel is voorlezen; een proef over tikken zet dit aan, voor hoofd().
var tikken_mag := false

## Wat er in een proef af is: met een verhaal is de titel anders dan met meer, en welke er af zijn verandert steeds.
var af := ["aflevering1"]

func hoofd(maat := Vector2i(360, 780), oor := "klaar") -> Hoofd:
	for a in Aflevering.lijst(true): a["af"] = a["id"] in af
	Hoofd.rust = true
	Staat.begin_opnieuw()
	Brug.verstuurd.clear()
	for v: Dictionary in Aflevering.lijst(true): if v["id"] != "aflevering1": v.erase("af")      # de proeven gaan uit van een verhaal; meer verhalen zetten ze zelf klaar (Hoofd.dwing)
	_vp = SubViewport.new()
	_vp.size = maat
	boom().root.add_child(_vp)
	var h: Hoofd = load("res://hoofd.tscn").instantiate()
	_vp.add_child(h)
	await beelden(2)
	Oor.reden = ""
	Oor.tikken_mag = tikken_mag
	Oor.mag = false
	LeesRonde.gezegd = {}
	LeesRonde._wachtte = false
	Oor.nu = oor
	return h

func ruim_op() -> void:
	_vp.free()
	Oor.nu = "uit"
	Oor.tikken_mag = false
	Stijl.niveau = "E4"
	Stijl.dwing = ""
	Hoofd.rust = false

## Wat het oor zou sturen bij de laatste beurt.
## `erbij` = per zin wat het oor verder nog zegt: {"anders": [...], "doorgelezen": false}
func oor_zegt(soort: String, raak: Array, keuze := -1, reden := "stilte", erbij := []) -> void:
	var nr := 0
	for b in Brug.verstuurd: if b["soort"] == "luister": nr = b["nr"]
	Brug.ontvang(JSON.stringify({"soort": soort, "nr": nr, "stand": "open", "keuze": keuze, "reden": reden, "sterkte": 0.4,
		"zinnen": range(raak.size()).map(func(i: int) -> Dictionary: return {"raak": raak[i]}.merged(erbij[i] if i < erbij.size() else {}))}))

## Het kind leest zin n (vanaf 0) helemaal voor; een tekst van een paar regels in een keer. Mag er getikt worden, dan is het een tik.
func lees_zin(r: LeesRonde, n: int) -> void:
	if r.fase == "tikken":
		r.tik_zin(n)
		return
	if r.fase == "klaar": r.luister()
	if Oor.nu == "opent": oor_zegt("microfoon", [])
	var rijen := []
	for i in r.teksten().size():
		var a := []
		a.resize(str(r.teksten()[i]).split(" ").size())
		a.fill(r.samen or i == n)
		if r.samen and i > 0: rijen[0].append_array(a)
		else: rijen.append(a)
	oor_zegt("uitslag", rijen, 0 if r.samen else n, "alles")

## Alles wat zichtbaar is en tekst of een knop heeft, moet binnen het scherm liggen, en in onze eigen letters staan (onder een Node2D erft iets het thema niet).
func past(h: Hoofd, wat: String) -> void:
	var alles := Rect2(Vector2.ZERO, h.size).grow(0.5)
	for c: Control in h.find_children("*", "Control", true, false):
		if c.is_visible_in_tree() and (c is Label or c is BaseButton) and not alles.encloses(c.get_global_rect()):
			fout("%s: '%s' valt buiten beeld: %s" % [wat, c.get("text"), c.get_global_rect()])
		if c.is_visible_in_tree() and c is Label and not c.get_theme_font("font") in [Stijl.LEES, Stijl.LEES_VET, Stijl.KNOP]: fout("%s: '%s' staat niet in onze letter" % [wat, c.text])

## Het toestel een kwartslag draaien, of naar een andere maat, terwijl het spel loopt.
func draai(maat: Vector2i) -> void:
	_vp.size = maat
	await beelden(4)

## Ligt een speelvorm liggend goed? Elk vlak dat hij nu heeft ligt helemaal op zijn bladzij, en is groot genoeg voor een vinger. `links` = hoe de namen beginnen van wat op het
## toneel hoort; al het andere hoort rechts. Letters en woorden mogen kleiner zijn: die tik je aan, maar je hoeft het niet.
func op_zijn_bladzij(h: Hoofd, links: Array, wat: String) -> void:
	var b := h.blad() as Speelvorm
	if b == null or not Hoofd.boek:
		fout("%s: er ligt geen vorm in het boek" % wat)
		return
	var nieuw: bool = b.strook._blad != _was_blad
	_was_blad = b.strook._blad
	if nieuw or b.strook.zegt() and not b.strook.mag_verder(): return      # wat net opengaat ligt een beeld later pas goed
	past(h, wat)
	var v := b.alle_vlakken()
	for n: String in v:
		var r := Rect2((v[n] as Rect2).position + b.global_position, v[n].size)
		var hier := Hoofd.links if links.any(func(l: String) -> bool: return n.begins_with(l)) else Hoofd.rechts
		if not hier.grow(0.6).encloses(r): fout("%s: %s ligt niet op zijn bladzij %s: %s" % [wat, n, hier, r])
		if minf(r.size.x, r.size.y) < 43.9 and not (n.begins_with("woord") and "_" in n) and not n.begins_with("pen_"): fout("%s: %s is te klein: %s" % [wat, n, r])

var _vp: SubViewport
var _was_blad: Variant = null
