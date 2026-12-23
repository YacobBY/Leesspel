# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er na aflevering 2 aan de bosrand blijft: een paal van de praatlijn. De vierkante kuil van Kluit staat hier ook als model: in aflevering 2 graaft hij bij de heg.
const M := preload("res://erbij/_modellen.gd")
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const REGELS := {"alle": {"bomen": M.BOMEN}}
static func tabel() -> Dictionary: return M.tabel()
static func bouw(e) -> void: M.zet_paal(e, "paal_bosrand", {"links": [-24, -10], "rechts": [70, -30], "zak": 9.0}, 50, 106, false)
static func gegevens() -> Dictionary: return {}
const STANDEN := [{"naam": "wat er blijft", "kleur": "goud", "dieren": [["vos@speler", "speler"], ["muis@komma", "maatje"]]}]

## Een vierkante kuil met rechte randen en een vlaggetje op een stokje. lepel: er ligt een lepel naast.
static func kuil(p := {}) -> Array:
	var v: Array = []
	for x in range(-7, 8):
		for z in range(-7, 8):
			var a := maxi(absi(x), absi(z))
			if a == 7: Vorm.bx(v, x, 0, z, 1, 2, 1, Palet.AARDE[1 + Ruis.heel(x, z, 3) % 2])
			elif a == 6: Vorm.bx(v, x, 0, z, 1, 1, 1, Palet.AARDE[2])
			else: Vorm.bx(v, x, 0, z, 1, 1, 1, Color("#6A4E49") if x < -2 or z < -2 else (Palet.AARDE[4] if x + z > 5 else Color("#775750")))
	# het zand ernaast, net zo recht aangeklopt
	Vorm.bx(v, -7, 0, -12, 9, 3, 4, Palet.AARDE[2])
	Vorm.verf(v, -7, 1, 2, 2, -12, -9, Palet.AARDE[1])
	Vorm.bx(v, 7, 0, -7, 1, 17, 1, Palet.HOUT[4])
	var kl: Array = Palet.ROOD if p.get("vlag", 0) == 0 else Palet.BLAUW
	for j in 5: Vorm.bx(v, 8, 12 + j, -7, 7 - absi(j - 2) * 2, 1, 1, kl[2] if j != 0 else kl[3])
	if p.get("lepel", false):
		for i in 7: Vorm.bx(v, 1 + i, 0, 10 - i / 3, 1, 1, 1, Palet.STEEN[1])
		Vorm.ell(v, 9, 0.6, 7.6, 1.9, 0.9, 1.5, Palet.STEEN[1])
		Vorm.verf(v, 9, 9, 0, 1, 7, 8, Palet.STEEN[3])
	return v
