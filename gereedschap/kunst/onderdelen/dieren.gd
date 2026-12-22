# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alle dieren, bijfiguren, maatjes en kleine beestjes in de wereld. `bak.sh dieren`
##   spel/beeld/dieren/<dier>[@<pak>].png + .json   een vel per dier in een pak: platen, rollen en anker van dat dier
##   spel/beeld/dieren.png + .json                  de beestjes, en de rollen van iedereen
##   platen     <dier>[@<pak>]/<houding>/<richting 0..3>  en  <beest>[@<kleur>]/<houding>/<richting>
##   rollen     naam -> {dier, pak, loop: [voxels per tik, stap, wip]}; loop: gang += voxels / (stap * 16), beeld loopA M B M
##   beestjes   naam -> {houdingen, ms (hoelang een beeldje duurt)}
##   anker      <dier>/<houding> -> {bek, rug}: per richting [x, y] in kunstpixels vanaf het voetpunt, om iets in de bek of op de rug te
##              tekenen (in richting 0 en 3 over het dier heen, in 1 en 2 erachter)
## Wie er meedoet staat in kern/gasten_rollen.gd.
const Gasten := preload("res://kern/gasten.gd")
const Rollen := preload("res://kern/gasten_rollen.gd")
const Maat := preload("res://kern/gasten_maat.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const Atlas := preload("res://kern/gasten_atlas.gd")

const MET_ANKER := ["rust", "loopA", "loopM", "loopB", "kijk", "praatA", "praatB", "draagt", "sjouw"]

static func bak(uit: String) -> void:
	var at := Atlas.new()
	var rollen := {}
	var beestjes := {}
	var anker := {}
	for r in Rollen.alles():
		rollen[r[0]] = {"dier": r[1], "pak": r[2], "loop": Maat.loop(Rollen.LOOP[r[1]])}
		for h: String in r[5]:
			for d in 4:
				if d in [1, 2] and not h in r[6]: continue
				var p := Gasten.plaat(r[1], h, d, r[2], r[3], r[4])
				at.zet("%s/%s/%d" % [r[0], h, d], p.img, p.dx, p.dy)
		for h: String in Rollen.OOK:
			for d in 4: at.ook("%s/%s/%d" % [r[0], h, d], "%s/%s/%d" % [r[0], Rollen.OOK[h], d])
	for d in Rollen.HOOFD + Rollen.MAATJE:
		for h in MET_ANKER: anker["%s/%s" % [d, h]] = Gasten.ankerpunten(d, h)
	for b: String in Beestjes.SOORTEN:
		for k: String in Beestjes.KLEUREN.get(b, [""]):
			var naam := b if k == "" else b + "@" + k
			beestjes[naam] = {"houdingen": Beestjes.SOORTEN[b], "ms": Beestjes.MS[b]}
			for h in Beestjes.SOORTEN[b]:
				for d in 4:
					if Beestjes.richting(b, d) != d: continue
					var p := Beestjes.plaat(naam, h, d)
					at.zet("%s/%s/%d" % [naam, h, d], p.img, p.dx, p.dy)
				for d in 4: at.ook("%s/%s/%d" % [naam, h, d], "%s/%s/%d" % [naam, h, Beestjes.richting(b, d)])
	at.bewaar_los(uit, "dieren", 768, beestjes.keys(), {"rollen": rollen, "beestjes": beestjes, "anker": anker})
