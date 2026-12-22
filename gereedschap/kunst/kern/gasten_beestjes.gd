# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Kleine bewoners van de wereld, voor klikgrapjes: ze vliegen, springen en kruipen rond. Ze staan in de dierenatlas als
## <beest>[@<kleur>]/<houding>/<richting>. Richtingen zoals bij de dieren; de vliegers hebben er maar twee (rechts en links),
## dan wijst 1 naar dezelfde plaat als 0, en 2 naar die van 3. Voetpunt: midden onder; bij vliegers het midden van het lijfje.
## In een plek te gebruiken als eigen model:  const Beestjes := preload("res://kern/gasten_beestjes.gd")
##   tabel: {"kikker": func(p := {}): return Beestjes.plaat("kikker", ["rust", "sprongA"][p.get("beeld", 0)], 3)}
## De beestjes met een lijf staan in kern/klein/beestjes.gd (gladde vormen, net als de grote dieren); wat te klein is voor een lijf is met de hand in
## pixels getekend in kern/klein/plat.gd.
const Art := preload("res://kern/art.gd")
const Plat := preload("res://kern/klein/plat.gd")

## houdingen; platen per seconde staat in MS (hoelang een beeldje duurt)
const SOORTEN := {
	"vlinder": ["vliegA", "vliegB", "vliegC", "rust"],
	"vogeltje": ["rust", "kijk", "pik", "zingt", "hup", "vliegA", "vliegB"],
	"kikker": ["rust", "knipper", "kwaak", "hurkt", "sprong", "hap"],
	"eend": ["rust", "zwemA", "zwemB", "kwaak", "duikt", "loopA", "loopB"],
	"kuiken": ["rust", "zwemA", "zwemB", "piep", "loopA", "loopB"],
	"krab": ["rust", "loopA", "loopB", "knipA", "knipB", "boos"],
	"vis": ["op", "boog", "neer"],
	"slak": ["rust", "kruipA", "kruipB", "weg"],
	"eekhoorn": ["rust", "eetA", "eetB", "kijk", "loopA", "loopB", "wuif"],
	"bij": ["vliegA", "vliegB", "rust"],
	"vleermuis": ["vliegA", "vliegB", "hangt", "kijkt"],
	"vuurvlieg": ["aan", "half", "uit"],
}
const KLEUREN := {"vlinder": ["", "geel", "blauw"], "vogeltje": ["", "mees"], "vis": ["", "blauw"]}
const MS := {"vlinder": 130, "vogeltje": 120, "kikker": 160, "eend": 260, "kuiken": 200, "krab": 150, "vis": 140, "slak": 420, "eekhoorn": 150, "bij": 70, "vleermuis": 130, "vuurvlieg": 380}
const VLAK := ["vlinder", "bij", "vleermuis", "vuurvlieg", "vis"]     ## in pixels getekend, twee richtingen

static func is_beest(naam: String) -> bool: return SOORTEN.has(naam.split("@")[0])

static func richting(naam: String, rot: int) -> int:
	return (0 if rot < 2 else 3) if naam.split("@")[0] in VLAK else rot

static var _gemaakt := {}

static func plaat(naam: String, houding: String, rot := 0) -> Art.Plaat:
	var q := naam.split("@")
	var kleur := q[1] if q.size() > 1 else ""
	if q[0] in VLAK: return Plat.plaat(q[0], houding, kleur, rot)
	if not _gemaakt.has(naam):
		_gemaakt[naam] = load("res://kern/klein/beestjes.gd").new()       # pas laden als het nodig is: een fout daar houdt niemand anders op
		_gemaakt[naam].naam = q[0]
		_gemaakt[naam].kleur = kleur
	return _gemaakt[naam].plaat(houding, rot)
