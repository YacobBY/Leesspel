# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De atlas spel/beeld/gemeen.png + .json: alles wat het spel zelf in een plek zet of in de tas toont.
##   <vondst>              zoals het in de wereld ligt (voorwerpen/vondst.gd), voetpunt op de grond
##   tas/<vondst>          32 x 32 voor de tas (tas/tas.gd); in gemeen.json staat onder "vondsten" het woord erbij: {"taart": {"woord": "de taart"}}
##   spoor/<soort>/<r>     sporen (tas/sporen.gd), spoor/kruimels/0..2
##   deeltje/<naam>#k      sterretjes, blaadjes, druppels ... en glans#0..5 om een vondst te laten flonkeren
##   schaduw/klein         onder een vondst, half doorzichtig
##   lint                  een lintje zoals het in een plek hangt (plat van voren; tas/tas.gd, strikje)
##   knop/<naam>           pictogram van 24 x 24 voor een knop, klein/<naam> van 16 x 16 (tas/knoppen.gd, daar staat de lijst)
##   molentje#k  kop/komma#k  vraagteken  bewijs/<spoor>_<dader>  einde/vlieger  strik/0..5     (tas/verhaal.gd)
##   staart/blad_<kleur>  dracht/pan#k  krasje  krasje_potlood     (tas/afl2.gd)     staart/vlok  vlokje#k     (tas/afl3.gd)
##   staart/ster     (tas/afl4.gd)     staart/drup     (tas/afl5.gd)
##   dracht/kap#k ...  bewijs/<spoor>  bewijs/bezemsteen  staart/hart  deeltje/woord#k     (tas/afl6.gd)
##   <decor>#k             wat het spel overal neer kan zetten: zie LOS. Al het andere decor bakt elke plek zelf met zet() en ding().
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Palet := preload("res://kern/palet.gd")
const Tas := preload("res://tas/tas.gd")
const Sporen := preload("res://tas/sporen.gd")
const Deeltjes := preload("res://tas/deeltjes.gd")
const Knoppen := preload("res://tas/knoppen.gd")
const Verhaal := preload("res://tas/verhaal.gd")

const LOS := {"schatkist": 3, "kaars_aan": 3, "ballon": 3, "kampvuur": 4}

static func _afl(n: int): return load("res://tas/afl%d.gd" % n)

static func platen() -> Dictionary:
	var uit := {}
	for n: String in Tas.VONDSTEN:
		if n == "lint": uit[n] = Art.Plaat.new(Tas.strikje(Palet.ROZE), -10, -17)
		elif n == "vos": uit[n] = _afl(4).plaat(n)
		elif n in ["emmer_boem", "emmer_hik", "emmer_koor", "steen_bericht"]: uit[n] = _afl(5).plaat(n)
		else: uit[n] = Art.bak(Art.model(Tas.MODEL.get(n, n)))
		uit["tas/" + n] = Art.Plaat.new(Tas.beeld(n), -16, -16)
	for n: String in LOS:
		for k in LOS[n]: uit["%s#%d" % [n, k]] = Art.bak(Art.model(n, {"beeld": k}))
	uit.merge(Sporen.alle())
	uit.merge(Deeltjes.alle())
	var kn: Dictionary = Knoppen.alle()
	for n: String in kn: uit[n] = Art.Plaat.new(kn[n], -kn[n].get_width() / 2, -kn[n].get_height() / 2)
	uit.merge(Verhaal.alle())
	for a in [2, 3, 4, 5, 6]: uit.merge(_afl(a).alle())
	var s := Image.create_empty(24, 12, false, Image.FORMAT_RGBA8)
	for y in 12:
		for x in 24:
			if Vector2((x - 11.5) / 12.0, (y - 5.5) / 6.0).length() <= 1.0: s.set_pixel(x, y, Color(Palet.GROT[5], 0.28))
	uit["schaduw/klein"] = Art.Plaat.new(s, -12, -6)
	return uit

static func bak(uit: String) -> void:
	var at := Teken.atlas(platen())
	Teken.bewaar(at[0], uit + "/gemeen.png")
	for n: String in _afl(6).SPOREN: at[1]["bewijs/%s_" % n] = at[1]["bewijs/" + n]          # het boekje plakt er de waarde van een loting achter, en die is hier leeg
	var woorden := {}
	for n: String in Tas.VONDSTEN: woorden[n] = {"woord": Tas.VONDSTEN[n]}
	load("res://kern/bak.gd")._schrijf(uit + "/gemeen.json", {"platen": at[1], "vondsten": woorden})
