# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Het beeld van een plek zoals ze er nu bij ligt, zonder rond te lopen: de achtergrond, de dingen die er staan, en wat er in deze aflevering bij kwam.
## Alles op 1 kunstpixel; wat je erbij zet krijgt met `diepte` zijn plaats tussen de dingen (hoger op het beeld = verder weg).

const Dier := preload("res://schermen/wereld/dier.gd")
const Avondlicht := preload("res://schermen/wereld/avondlicht.gd")
const VOOR := 3900

var id := ""
var plek := {}
var avond := false
var jaar := ""
var dieren := {}
var _licht := "dag"
var _kleur := ""
var _verf := {}
var _dingen: Array[Dictionary] = []
var _materialen: Array[ShaderMaterial] = []
var _dier_m: ShaderMaterial
var _ding_m: ShaderMaterial
var _t := 0.0

## `weg` = dingen van de plek die er nu even niet zijn (daar komt iets van ons).
func bouw(id_: String, tijd: Dictionary, weg: Array = []) -> void:
	id = id_
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var was := Platen.jaar
	jaar = str(tijd.get("jaar", ""))
	Platen.zet_jaar(jaar)
	plek = Platen.plek(id)
	_licht = str(tijd.get("licht", "dag"))
	avond = _licht != "dag" and Platen.beeld(id, "avond") != null
	if avond:
		_ding_m = _bij(Avondlicht.materiaal(plek, true, 0.0, _licht))
		_dier_m = _bij(Avondlicht.materiaal(plek, false, 0.5, _licht))
	var achter := _plaat(Platen.beeld(id, "avond" if avond else "achter"), 0)
	_kleur = str(tijd.get("kleur", ""))
	achter.material = _blad("res://plekken/%s/achter" % id, avond)
	var weer := str(tijd.get("weer", ""))
	if _licht != "poollicht" and Weer.DEK.has(weer):                                          # hetzelfde wolkendek als wie hier rondloopt ziet
		var dek := Weer.dek(id, jaar, avond, int(plek["maat"][0]))
		if dek != null: _plaat(dek, 0).modulate.a = Weer.DEK[weer]
	var voor := Platen.beeld(id, "voor")
	if voor != null: _plaat(voor, VOOR).material = _ding_m if avond else _blad("res://plekken/%s/voor" % id)
	var toestanden: Dictionary = Verhaal.nu.afl.toestanden(id) if Verhaal.nu != null and Verhaal.nu.afl != null else {}
	var gehad := {}
	for g: Dictionary in _er_nu(plek.get("dingen", [])):
		if g["id"] in weg or gehad.has(g["id"]): continue
		gehad[g["id"]] = true
		var lijst: Array = g["beeld"] if g.get("lus", false) else [g.get("plaat", g["beeld"][0])]
		if toestanden.has(g["id"]):
			lijst = [str(toestanden[g["id"]].get("beeld", lijst[0]))]
			if lijst[0] != "" and not Platen.heeft_ding(id, lijst[0]): lijst = [lijst[0] + "#0"]      # de naam van een lus
		if lijst[0] == "" or str(lijst[0]).contains("{"): continue
		var s := Sprite2D.new()
		s.centered = false
		s.position = Platen.op_plek(plek, g["x"], g["z"], g.get("y", 0))
		s.z_index = 1 if g.get("ver", false) else Dier.laag(Platen.diepte(g["x"], g["z"], g.get("d", 0)))
		add_child(s)
		var d := {"s": s, "lijst": lijst, "ms": maxf(30.0, g.get("ms", 200)), "g": g, "nr": -1}
		_dingen.append(d)
		for nr in lijst.size(): _toon(d, lijst.size() - 1 - nr)      # alle beeldjes nu ophalen: straks is het weer het jaargetijde van de berg
	Platen.zet_jaar(was)
	if not avond and not plek.get("binnen", false): modulate = Weer.TINT.get(str(tijd.get("weer", "")), Color.WHITE)      # een grijze dag is hier ook grijs

func _er_nu(l: Array) -> Array:
	var afl: Aflevering = Verhaal.nu.afl if Verhaal.nu != null else null
	var uit := l.filter(func(q: Dictionary) -> bool: return not q.has("als") or afl != null and afl.klopt(q["als"]))
	uit.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.has("als") and not b.has("als"))      # wat er nu speciaal is gaat voor
	return uit

func _bij(m: ShaderMaterial) -> ShaderMaterial:
	_materialen.append(m)
	return m

## Het blad in de kleur die het kind koos, op de achtergrond en op de dingen (hetzelfde als _verf() in wereld.gd). null = er zit geen blad op dit vel.
func _blad(vel: String, gebakken := false) -> ShaderMaterial:
	if _verf.has(vel): return _verf[vel]                 # ook na bouw(), als het jaargetijde weer dat van de berg is
	if _kleur == "" or not Platen.jaargetijde() in ["herfst", "lente", "binnensneeuw"] or gebakken: return null
	var masker := Platen._textuur("res://jaargetijden/blad%s/%s.png" % ["_lente" if Platen.jaargetijde() == "lente" else "", vel.trim_prefix("res://plekken/").trim_prefix("res://beeld/")])
	_verf[vel] = _bij(Avondlicht.met_blad(Avondlicht.materiaal(plek, false, 0.0, "dag"), masker, _kleur)) if masker != null else null
	return _verf[vel]

func _toon(d: Dictionary, nr: int) -> void:
	if d["nr"] == nr: return
	d["nr"] = nr
	var naam: String = d["lijst"][nr]
	var g: Dictionary = d["g"]
	var eigen: bool = avond and g.has("avond") and naam == g["beeld"][0]
	var q := Platen.ding(id, g["avond"] if eigen else naam) if not d.has(naam) else d[naam] as Platen.Plaat
	if q == null: return
	d[naam] = q                                       # zelf vasthouden: het jaargetijde gaat zo terug naar dat van de berg
	d["s"].texture = q.tex
	d["s"].offset = q.schuif
	var vel := "res://beeld/" + str(g["atlas"]) if g.has("atlas") else "res://plekken/%s/dingen" % id
	d["s"].material = null if eigen else _ding_m if avond else _blad(vel) if Platen._atlas(vel).has(naam) else null

func _plaat(t: Texture2D, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.texture = t
	s.z_index = z
	add_child(s)
	return s

## Een ding dat al op de plek staat, om mee te doen aan het einde (de tent van Knol zakt in). null = het is er niet.
func ding(id_: String) -> Sprite2D:
	for d in _dingen: if d["g"]["id"] == id_: return d["s"]
	return null

## Een ander beeldje van zo'n ding; het jaargetijde is dat van de plek.
func beeldje(id_: String, naam: String) -> void:
	var s := ding(id_)
	var was := Platen.jaar
	Platen.zet_jaar(jaar)
	var q := Platen.ding(id, naam)
	Platen.zet_jaar(was)
	if s == null or q == null: return
	s.texture = q.tex
	s.offset = q.schuif

static func laag(diepte: float) -> int: return clampi(roundi(diepte * 4.0) + 1000, 2, VOOR - 1)

## De diepte van een punt op de vloer: hoe lager op het beeld, hoe dichterbij.
func diepte(px: Vector2) -> float:
	var v := Platen.van_plek(plek, px)
	return v.x + v.y

## Zet er een ding van de slee bij. `bij` = zoveel dichterbij dan zijn voet zegt.
func zet(naam: String, waar: Vector2, bij := 0.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.position = waar
	s.z_index = laag(diepte(waar) + bij)
	s.material = _dier_m
	add_child(s)
	wissel(s, naam)
	return s

static func wissel(s: Sprite2D, naam: String) -> void:
	var q := Platen.plaat("slee", naam)
	if q == null: return
	s.texture = q.tex
	s.offset = q.schuif

func dier(wie: String, plaat: String, waar: Vector2, kijkt := 3) -> Node2D:
	var d := Dier.maak(plek, wie, plaat, Platen.van_plek(plek, waar), kijkt)
	d.zet_materiaal(_dier_m)
	add_child(d)
	dieren[wie] = d
	return d

func materiaal() -> ShaderMaterial: return _dier_m

func _process(delta: float) -> void:
	_t += delta * 1000.0
	for d in _dingen: if d["lijst"].size() > 1: _toon(d, int(_t / d["ms"]) % d["lijst"].size())
	for m in _materialen: Avondlicht.zet_neer(m, get_global_transform())
