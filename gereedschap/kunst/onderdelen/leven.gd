# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het vel van het kleine leven: spel/beeld/leven.png + .json, voor spel/schermen/wereld/leven.gd en weer.gd. Alles op een vel, dan tekent de telefoon het
## in een keer. Beestjes heten <beest>/<houding>/<r>: r = 0 kijkt naar rechts, 3 naar links (van achteren doen ze niet mee). De rest zonder richting:
## <ding>#k, zie kern/klein/leven_plat.gd. spoor/<soort>/<0..3> is wit: het spel geeft het de kleur van sneeuw, modder of zand.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const Klein := preload("res://kern/klein/beestjes.gd")
const Sporen := preload("res://tas/sporen.gd")
const Leven := preload("res://kern/klein/leven.gd")
const Plat := preload("res://kern/klein/leven_plat.gd")

## Van de gewone beestjes: wat het kleine leven gebruikt.
const OUD := {
	"vogeltje": ["rust", "kijk", "pik", "zingt", "hup", "vliegA", "vliegB"], "vogeltje@mees": ["rust", "kijk", "pik", "zingt", "hup", "vliegA", "vliegB"],
	"kikker": ["rust", "knipper", "kwaak", "hurkt", "sprong", "hap"], "slak": ["rust", "kruipA", "kruipB", "weg"], "eekhoorn": ["rust", "eetA", "eetB", "kijk", "loopA", "loopB"],
	"eend": ["rust", "loopA", "loopB", "kwaak"], "kuiken": ["rust", "loopA", "loopB", "piep"], "krab": ["rust", "loopA", "loopB", "knipA", "knipB"],
	"vlinder": ["vliegA", "vliegB", "vliegC", "rust"], "vlinder@geel": ["vliegA", "vliegB", "vliegC", "rust"], "vlinder@blauw": ["vliegA", "vliegB", "vliegC", "rust"],
	"bij": ["vliegA", "vliegB"], "vleermuis": ["vliegA", "vliegB"], "vuurvlieg": ["aan", "half", "uit"], "vis": ["op", "boog", "neer"],
}
## Naast een dier van 48 hoog horen deze klein te zijn: kleiner gebouwd, niet het plaatje verkleind. (In klikgrapjes blijven ze groot.)
const MAAT := {"eekhoorn": 0.74, "krab": 0.8, "slak": 0.78, "kikker": 0.82, "eend": 0.88, "kuiken": 0.9}
const SPOREN := ["poot", "zwempoot", "kangoeroe", "konijn", "muis", "vogel"]

static func platen() -> Dictionary:
	var uit := {}
	for b: String in OUD:
		var klein = Klein.new() if MAAT.has(b) else null
		if klein != null:
			klein.naam = b
			klein.groot = MAAT[b]
		for h: String in OUD[b]:
			for r in [0, 3]: uit["%s/%s/%d" % [b, h, r]] = klein.plaat(h, r) if klein != null else Beestjes.plaat(b, h, r)
	for b: String in Leven.SOORTEN:
		var m = Leven.new()
		m.naam = b.get_slice("@", 0)
		m.kleur = b.get_slice("@", 1) if "@" in b else ""
		for h: String in Leven.SOORTEN[b]:
			for r in [0, 3]: uit["%s/%s/%d" % [b, h, r]] = m.plaat(h, r)
	for h: String in ["rust", "kruipA", "kruipB"]: for r in [0, 3]: uit["slak@blauw/%s/%d" % [h, r]] = _blauw(uit["slak/%s/%d" % [h, r]])      # die met het roze huis is Haast, dit is Vlug
	uit.merge(Plat.alle())
	var leeg: Art.Plaat = uit["hoed#4"]
	for k in 2: uit["hoed#%d" % (4 + k)] = _nest(leeg, uit["mus/%s/3" % ["rust", "kijk"][k]])
	for s: String in SPOREN:
		for r in 4: uit["spoor/%s/%d" % [s, r]] = Sporen.maak(s, r, Color.WHITE)
	return uit

## Wat roze is wordt blauw.
static func _blauw(p: Art.Plaat) -> Art.Plaat:
	var img: Image = p.img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		var k := img.get_pixel(x, y)
		if k.a > 0.0 and k.h > 0.88 and k.s > 0.16: img.set_pixel(x, y, Color.from_hsv(0.61, k.s, k.v, k.a))
	return Art.Plaat.new(img, p.dx, p.dy)

## Een mus die in de omgekeerde hoed woont: alleen haar kop en rug komen boven de rand uit.
static func _nest(hoed: Art.Plaat, mus: Art.Plaat) -> Art.Plaat:
	var img := Image.create_empty(40, 40, false, Image.FORMAT_RGBA8)
	var o := Vector2i(20, 34)
	img.blit_rect(mus.img, Rect2i(0, 0, mus.img.get_width(), mus.img.get_height() - 4), o + Vector2i(mus.dx, mus.dy - 7))
	img.blend_rect(hoed.img, Rect2i(Vector2i.ZERO, hoed.img.get_size()), o + Vector2i(hoed.dx, hoed.dy))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - o.x, r.position.y - o.y)

static func bak(uit: String) -> void:
	var at := Teken.atlas(platen())
	Teken.bewaar(at[0], uit + "/leven.png")
	load("res://kern/bak.gd")._schrijf(uit + "/leven.json", {"platen": at[1]})
