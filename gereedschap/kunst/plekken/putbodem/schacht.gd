# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De schacht van binnen, pixel voor pixel. Je staat op de bodem en kijkt omhoog: per pixel wordt gerekend welke steen je ziet. Bovenin buigen de lagen om de
## cirkel daglicht, op ooghoogte liggen ze recht, en onderaan volgen ze de rand van het water. De lagen worden naar boven toe vanzelf kleiner.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const O := Vector2i(135, 96)
const HART := 135.0                  ## het midden van de put (x)
const TOP := 44.0                    ## de pixelrij recht boven je hoofd
const F := 108.0                     ## pixels per radiaal
const OOG := TOP + F * PI / 2.0      ## ooghoogte
const TERUG := 0.30                  ## zo ver staat het oog van het midden, in stralen
const RAND := 2.75                   ## zo hoog is de rand boven het oog
const LAAG := 0.205                  ## hoogte van een laag stenen
const RIJ := 18                      ## stenen in de rondte
const STEEN := [Color("#F3F6DC"), Color("#D7E8CB"), Color("#B5D3BE"), Color("#95BCB1"), Color("#7AA4A3"), Color("#638C93"), Color("#507583"), Color("#406071"), Color("#334D60"), Color("#293E50")]
const MOS := [Color("#B9D489"), Color("#93BA74"), Color("#739F68"), Color("#588560"), Color("#456F59"), Color("#375A50")]
const LUCHT := [Color("#FFFDF0"), Color("#FFF6CC"), Color("#FFECA8"), Color("#FFE49A"), Color("#FBD98A")]
const NACHT := [Color("#7D93DA"), Color("#6680CC"), Color("#526CB9"), Color("#425AA3"), Color("#37498A")]

## De achterkant van het water: de bovenste boog van een ovaal van 300 bij 150.
static func voet(x: float) -> float:
	return 222.0 + 75.0 * (1.0 - sqrt(maxf(0.0, 1.0 - pow((x - HART) / 152.0, 2.0))))
## De voorkant van het water; alleen in de hoeken onderaan te zien.
static func voor(x: float) -> float:
	return 297.0 + 78.0 * sqrt(maxf(0.0, 1.0 - pow((x - HART) / 152.0, 2.0)))

## Waar je de wand raakt: [hoek in radialen (0 = recht vooruit), hoogte boven het oog].
static func raak(x: float, y: float) -> Vector2:
	var onder := clampf((y - 104.0) / (voet(x) - 104.0), 0.0, 1.0)
	y -= onder * onder * (voet(x) - voet(HART))
	var a := Vector2((x - HART) / F, (OOG - y) / F)
	var h := a.length()
	var s := sin(h) / maxf(h, 0.0001)
	var r := Vector3(a.x * s, a.y * s, cos(h))
	var vlak := r.x * r.x + r.z * r.z
	var b := -TERUG * r.z
	var t := (-b + sqrt(maxf(0.0, b * b - (TERUG * TERUG - 1.0) * vlak))) / maxf(vlak, 0.000001)
	return Vector2(atan2(r.x * t, r.z * t - TERUG), r.y * t)

static func open(x: float, y: float) -> bool: return y < 120.0 and raak(x, y).y > RAND

static func trap(rij: Array, t: float) -> Color: return rij[clampi(int(t), 0, rij.size() - 1)]

static func _zet(plek, x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= plek.b or y >= plek.h: return
	plek._kl[y * plek.b + x] = Art.rgb(k)
	plek._laag[y * plek.b + x] = plek.MUUR

## Hoeveel licht hier valt: 0 = donker, 1 = vlak onder de rand.
static func licht(x: float, y: float) -> float:
	var hoog := clampf((210.0 - y) / 120.0, 0.0, 1.0)
	return hoog * hoog * 0.85

static func schilder(plek) -> void:
	var b: int = plek.b
	const H := 268
	var nr := PackedInt32Array()
	nr.resize((b + 8) * (H + 8))
	var hoogte := PackedFloat32Array()
	hoogte.resize(nr.size())
	for y in H + 8:
		for x in b + 8:
			var wx := x - 4.0 + (Ruis.vlek(x, y, 9.0, 21) - 0.5) * 3.4
			var wy := y - 4.0 + (Ruis.vlek(x, y, 9.0, 22) - 0.5) * 2.8
			var q := raak(wx, wy)
			var i := y * (b + 8) + x
			hoogte[i] = q.y
			if q.y > RAND + LAAG * 0.02: nr[i] = -1
			elif q.y > RAND - 0.20: nr[i] = 90000 + floori((q.x + PI) / TAU * 16.0)                # de deksteen
			else:
				var laag := floori(q.y / LAAG + 20.0)
				var s := (q.x + PI) / TAU * RIJ + 0.5 * (laag & 1) + Ruis.punt(laag, 3, 5) * 0.3
				# hier en daar twee stenen in plaats van een
				var steen := floori(s)
				var half_ := Ruis.heel(steen, laag, 41) % 4 == 0
				nr[i] = laag * 200 + steen * 2 + (1 if half_ and s - steen > 0.5 else 0)
	var bb := b + 8
	for x in b:
		for y in H:
			if y > voet(x) + 3.0: break
			var i := (y + 4) * bb + x + 4
			var n := nr[i]
			if n < 0:
				_zet(plek, x, y, hemel(x, y, LUCHT))
				continue
			var om := 0.24 if (x + y) % 2 else 0.0
			var deksteen := n >= 90000
			var h := Ruis.heel(n, 7, 3)
			var t := 4.35 + ((h >> 3) % 4) * 0.30 + om
			var voeg := nr[i - 1] != n or nr[i - bb] != n
			var klein := y < 128
			if deksteen: t = 0.7 + ((h >> 3) % 3) * 0.35 + om
			if voeg: t += 2.1 if not klein else 1.4
			else:
				if nr[i - 2] != n or nr[i - bb * 2] != n: t += 0.0
				if nr[i - 2 * bb] != n or nr[i + 1] != n or (not klein and (nr[i - 3 * bb] != n or nr[i + 2] != n)): t -= 0.95
				elif nr[i + bb] != n or (not klein and (nr[i + 2 * bb] != n or nr[i - 2] != n)): t += 0.75
				elif Ruis.heel(x >> 1, y, 5) % 90 == 0: t += 0.7
			t -= licht(x, y) * 3.0
			t += clampf((absf(x - HART) - 86.0) / 50.0, 0.0, 1.0) * 1.15                     # de zijkanten wat donkerder
			var nat := voet(x) - y
			if nat < 26.0: t += 0.5 if nat < 5.0 else 0.0
			if nat < 12.0 and not voeg: t += 0.45
			var c := trap(STEEN, t)
			# licht dat van het water terugkaatst: dansende lijntjes laag op de wand
			if nat < 44.0 and nat > 3.0 and not voeg:
				var g := absf(sin(x * 0.13 + sin(y * 0.24) * 1.5) * 6.0 + fposmod(y + x * 0.2, 17.0) - 8.0)
				if g < 1.0 and Ruis.vlek(x, y, 22.0, 90) > 0.48: c = c.lerp(Color("#D8F7EC"), 0.45)
			# mos: op de bovenkant van de stenen, meer onderaan en opzij
			var m := Ruis.vlek(x, y * 1.4, 24.0, 61) * 0.7 + Ruis.vlek(x, y, 6.0, 62) * 0.3
			var drempel := 0.69 - clampf((y - 90.0) / 150.0, 0.0, 1.0) * 0.09 - clampf((absf(x - HART) - 60.0) / 75.0, 0.0, 1.0) * 0.07
			if deksteen: drempel += 0.05
			if m > drempel and nat > 1.0:
				var mt := 2.5 + (t - 4.0) * 0.62 + (Ruis.punt(x / 2, y / 2, 8) - 0.5) * 1.6 - (0.8 if m > drempel + 0.05 else 0.0)
				c = trap(MOS, clampf(mt, 0.0, 5.0))
			elif m > drempel - 0.022 and not voeg and (x + y) % 2: c = trap(MOS, clampf(3.0 + (t - 4.0) * 0.6, 0.0, 5.0))
			_zet(plek, x, y, c)

## De hemel in de cirkel: licht in het midden, warm naar de rand.
static func hemel(x: int, y: int, rij: Array) -> Color:
	var d := Vector2((x - HART) / 56.0, (y - 54.0) / 42.0).length()
	return trap(rij, d * 4.4 + (0.45 if (x + y) % 2 else 0.0))

## Na de grond: donker waar wand en water elkaar raken, en een lichte lijn langs de kant.
static func naad(plek) -> void:
	for x in plek.b:
		var v := ceili(voet(x)) + 1
		for d in 13:
			var i: int = (v + d) * plek.b + x
			if v + d >= plek.h or plek._laag[i] != plek.GROND: continue
			if d == 0 or (d == 1 and Ruis.vlek(x, 0, 5.0, 4) > 0.55): plek._kl[i] = Art.rgb(Color("#C8EEE2"))
			else:
				var f := 0.70 if d < 4 else (0.80 if d < 8 or (x + d) % 2 else 0.90)
				plek._kl[i] = Art._donker(plek._kl[i], Vector3(f, minf(1.0, f + 0.04), minf(1.0, f + 0.06)))

## De bundel licht die door de put naar beneden valt.
static func bundel(plek) -> void:
	for y in range(100, 338):
		var t := (y - 100.0) / 230.0
		var links := lerpf(97.0, 92.0, t)
		var rechts := lerpf(173.0, 196.0, t)
		for x in range(int(links), int(rechts)):
			var i: int = y * plek.b + x
			var rand := minf(x - links, rechts - x)
			var s := 0.21 if rand > 14.0 else (0.13 if rand > 6.0 else 0.06)
			if y > 300: s *= 1.0 - (y - 300.0) / 40.0
			plek.punt(x, y, Color("#FFF7C8"), s)
