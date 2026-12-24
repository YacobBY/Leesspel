# SPDX-License-Identifier: GPL-3.0-or-later
extends Sprite2D
## Wat een dier op heeft, om heeft of vasthoudt: een hoed op zijn kop, een pan voor zijn neus, een kleed om zijn schouders. Een plaatje per stuk dat met elke
## houding meebeweegt; hangt als kind onder het plaatje van het dier. Jij en Komma dragen wat in de kast hangt (Kleren).
##   Dracht.is_er("pet")        kent het spel dit stuk?
##   d.volg(n)                  zet het waar het hoort bij hoe dier n (dier.gd) er nu bij staat
##   Dracht.punt("kop", n)      waar zijn kop nu zit, vanaf zijn voetpunt; ook "bek", "lijf" en "hand"
## Een stuk is een plaat "dracht/<stuk>" (met #0, #1 ... als het beweegt) in beeld/slaap, gemeen, dal of afl<nr>, of staat voor elke kijkrichting apart in
## beeld/dal_dracht.png (gemaakt door gereedschap/spel/dracht.py, dat ook opmeet waar elke kop zit). Waar het hoort staat in HOORT; een hoed hoeft daar niet in.

const KLEIN: Array[String] = ["gans", "vogel", "uil", "schildpad", "muis", "egel"]      ## met een kleine kop
const RECHTOP: Array[String] = ["gans", "kangoeroe", "beer", "wasbeer", "leeuw", "uil", "vogel", "mol", "das"]      ## een kleed hangt om hun schouders, niet over hun rug
## stuk -> [punt, hoe ver daarvandaan als hij naar rechts kijkt, laag]. Laag onder nul: achter zijn lijf als je hem op de rug ziet.
const HOORT := {
	"slaapmuts": ["kop", Vector2(0, 8), 2], "tulp": ["kop", Vector2(0, -7), 1], "mus": ["kop", Vector2(-1, -8), 3], "broek": ["kop", Vector2(-1, 5), 3],
	"sneeuwmuts": ["kop", Vector2(-1, -4), 3], "kroon": ["kop", Vector2(0, -2), 3], "glas": ["bek", Vector2(0, -5), -4], "tak": ["bek", Vector2(3, 1), -4],
	"pan_maan": ["lijf", Vector2(11, 3), -3], "steen": ["lijf", Vector2(8, 2), -3], "tandwiel": ["lijf", Vector2(9, -1), -3], "eend": ["lijf", Vector2(8, 2), -3],
	"touw": ["lijf", Vector2(0, 5), 1], "kleed": ["lijf", Vector2(-3, -3), 1], "wol": ["lijf", Vector2(-4, -1), 1], "boter": ["lijf", Vector2(9, 5), 2],
	"ballonnen": ["hand", Vector2(6, -16), 3], "pan": ["hand", Vector2(4, 12), -1], "boek": ["hand", Vector2(4, 12), -1], "brief": ["hand", Vector2(4, 12), -1],
	"stoel": ["hand", Vector2(4, -9), -2],
}
## Een slaapmuts zit bij de een wat hoger of verder naar achteren dan bij de ander: zijn dichte ogen moeten te zien blijven. "<dier>/<houding>" gaat voor "<dier>".
const MUTS := {
	"gans": Vector2(-2, 2), "gans/zit": Vector2(-1, 1), "kangoeroe": Vector2(0, 5), "kangoeroe/zit": Vector2(5, 3), "kangoeroe/slaaptA": Vector2(-1, 5), "kangoeroe/slaaptB": Vector2(-1, 5),
	"hond": Vector2(-1, 6), "vos": Vector2(-1, 5), "poes": Vector2(0, 7), "leeuw": Vector2(3, 6), "leeuw/slaaptA": Vector2(8, 4), "leeuw/slaaptB": Vector2(8, 4), "konijn": Vector2(5, 5), "hond/slaaptA": Vector2(2, 4), "hond/slaaptB": Vector2(2, 4), "vos/slaaptA": Vector2(3, 4), "vos/slaaptB": Vector2(3, 4), "wasbeer": Vector2(0, 6), "wasbeer/slaaptA": Vector2(14, 5), "wasbeer/slaaptB": Vector2(14, 5),
	"wasbeer/slaapt": Vector2(14, 5), "schaap": Vector2(0, 6),
}
## Het midden van het lijf in rust, naar rechts gekeken; en waar iets tussen de tanden zit.
const LIJF := {"gans": Vector2(-3, -19), "kangoeroe": Vector2(-1, -20), "konijn": Vector2(-3, -14), "hond": Vector2(-3, -15), "vos": Vector2(-2, -15), "poes": Vector2(-3, -15), "mol": Vector2(0, -13),
	"beer": Vector2(0, -20), "leeuw": Vector2(-2, -18), "wasbeer": Vector2(0, -16), "olifant": Vector2(-6, -20), "schaap": Vector2(-3, -16), "vogel": Vector2(0, -10)}
const BEK := {"gans": Vector2(9, -35), "kangoeroe": Vector2(9, -34), "konijn": Vector2(17, -14), "hond": Vector2(17, -17), "vos": Vector2(18, -15), "poes": Vector2(17, -15), "mol": Vector2(10, -20)}
const MS := {"pan": 260.0, "ballonnen": 420.0}          ## hoe lang een beeldje duurt; de rest 900

static var _kop := {}

var stuk := ""
var _vel := ""
var _naam := ""
var _reeks := 1
var _t := randf() * 3000.0
var _n: Node2D
var _veer := 0.0

static func waar(stuk_: String) -> Array:
	for vel: String in ["slaap", "gemeen", "dal", "afl%d" % Dal.nummer()]:
		for n: String in ["dracht/" + stuk_, "dracht/" + stuk_ + "#0"]: if Platen.heeft(vel, n): return [vel, n]
	return ["dal_dracht", stuk_] if Platen.heeft("dal_dracht", stuk_ + "/groot/0") else []

static func is_er(stuk_: String) -> bool: return not waar(stuk_).is_empty()

## Net boven de ogen, in kunstpixels vanaf het voetpunt. Een dier dat niet opgemeten is: midden boven op zijn plaat.
static func kop(wie: String, houding: String, kijkt: int, vlak: Rect2) -> Vector2:
	if _kop.is_empty(): _kop = Platen._json("res://beeld/dal_dracht.json").get("kop", {})
	var h: Dictionary = _kop.get(wie, _kop.get(wie.get_slice("@", 0), {}))
	var r: Array = h.get(houding, h.get("rust", []))
	return Vector2(r[kijkt * 2], r[kijkt * 2 + 1]) if not r.is_empty() else Vector2(vlak.get_center().x, vlak.position.y + 8.0)

## Waar iets van dier n nu zit, vanaf zijn voetpunt (zonder een sprong die hij maakt). Bek en lijf gaan mee met hoe ver zijn kop van rust af is.
static func punt(naam: String, n: Node2D) -> Vector2:
	if naam == "hand": return Leven.bek(n)
	var vlak := Rect2(n.lijf().offset, n.lijf().texture.get_size() if n.lijf().texture != null else Vector2(40, 40))
	var hier := kop(n.atlas(), n.beeld(), n.kijkt, vlak)
	if naam == "kop": return hier
	var keer := Vector2(1 if n.kijkt in [0, 1] else -1, 1)
	var weg := hier - kop(n.atlas(), "rust", n.kijkt, vlak)
	if naam == "bek": return (BEK[n.soort] * keer if BEK.has(n.soort) else Leven.bek(n)) + (weg if n.kijkt in [0, 3] else Vector2.ZERO)
	return LIJF.get(n.soort, Vector2(0, -15)) * keer + (weg * Vector2(0.35, 0.45)).round()

func _init(stuk_: String) -> void:
	stuk = stuk_
	centered = false
	var w := waar(stuk)
	if w.is_empty(): return
	_vel = w[0]
	_naam = w[1]
	if _naam.ends_with("#0"): while Platen.heeft(_vel, _naam.replace("#0", "#%d" % _reeks)): _reeks += 1

## `veer`: zoveel px lager zit wat op zijn kop staat nu; een muts komt altijd een tel later aan.
func volg(n: Node2D, veer := 0.0) -> void:
	_n = n
	_veer = veer
	if _naam == "": return
	var links: bool = n.kijkt in [2, 3]
	var h: Array = HOORT.get(stuk, ["kop", Vector2.ZERO, 1])
	var af: Vector2 = h[1]
	if stuk == "slaapmuts": af = MUTS.get(n.soort + "/" + n.beeld(), MUTS.get(n.soort, af))
	var naam := _naam.replace("#0", "#%d" % (int(_t / MS.get(stuk, 900.0)) % _reeks))
	flip_h = links and _vel != "dal_dracht"                  # die is voor elke kant apart getekend
	if _vel == "dal_dracht": naam = "%s/%s/%d" % [_naam, "klein" if n.soort in KLEIN and Platen.heeft(_vel, _naam + "/klein/0") else "groot", n.kijkt]
	elif stuk == "kleed" and n.soort in RECHTOP:
		naam += "_hoog"
		af = Vector2(-4, 0)
	elif n.kijkt in [1, 2] and Platen.heeft(_vel, naam + "@achter"): naam += "@achter"
	if not Platen.heeft(_vel, naam): return
	var q := Platen.plaat(_vel, naam)
	texture = q.tex
	offset = Vector2(-q.schuif.x - q.maat().x, q.schuif.y) if flip_h else q.schuif
	position = (punt(h[0], n) + (Vector2(-af.x, af.y) if links else af) + Vector2(0, roundf(veer) if h[0] == "kop" else 0.0)).round()
	z_index = -1 if h[2] < 0 and n.kijkt in [1, 2] else absi(h[2])

func _process(delta: float) -> void:
	if _reeks < 2 or _n == null: return
	_t += delta * 1000.0
	volg(_n, _veer)
